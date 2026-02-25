----------------------------------------------
-- auras
----------------------------------------------

local _ = ""
local max = max
local floor = floor
local abs = math.abs
local hooksecurefunc = hooksecurefunc
local collectgarbage = collectgarbage
local GetTime = GetTime
local InCombatLockdown = InCombatLockdown
local UnitName = UnitName
local UnitClass = UnitClass
local UnitIsPlayer = UnitIsPlayer
local UnitInVehicle = UnitInVehicle
local GetWeaponEnchantInfo = GetWeaponEnchantInfo
local GetInventorySlotInfo = GetInventorySlotInfo
local GetInventoryItemTexture = GetInventoryItemTexture
local BuffFrame = BuffFrame
local DebuffFrame = DebuffFrame

local Masque = LibStub("Masque", true)
local MasqueGroup = {}

-- init secure aura headers
local buffHeader = CreateFrame("Frame", "RainUtils_AurasBuffs", UIParent, "SecureAuraHeaderTemplate")
local debuffHeader = CreateFrame("Frame", "RainUtils_AurasDebuffs", UIParent, "SecureAuraHeaderTemplate")
local auraStateHandler = CreateFrame("Frame", nil, nil, "SecureHandlerStateTemplate")
auraStateHandler:SetAttribute(
  "_onstate-aurastate",
  [[
local buffs = self:GetFrameRef("RainUtils_AurasBuffs")
local debuffs = self:GetFrameRef("RainUtils_AurasDebuffs")
local state = newstate == "invehicle" and "vehicle" or "player"
buffs:SetAttribute("unit", state)
debuffs:SetAttribute("unit", state)
]]
)

auraStateHandler:SetFrameRef("RainUtils_AurasBuffs", buffHeader)
auraStateHandler:SetFrameRef("RainUtils_AurasDebuffs", debuffHeader)
RegisterStateDriver(auraStateHandler, "aurastate", "[vehicleui] invehicle; notinvehicle")

local buffMover, debuffMover
local auraIconDimension = 28
local blizzardAurasHooked = false

local function hideBlizzardAuras()
  BuffFrame:Hide()
  DebuffFrame:Hide()
  BuffFrame:UnregisterAllEvents()
  DebuffFrame:UnregisterAllEvents()
end

local function enforceBlizzardAurasHidden()
  if blizzardAurasHooked then
    return
  end
  BuffFrame:HookScript("OnShow", function(self)
    self:Hide()
  end)
  DebuffFrame:HookScript("OnShow", function(self)
    self:Hide()
  end)
  blizzardAurasHooked = true
end

local function setMoverPositionFromConfig(mover, cfg)
  mover:ClearAllPoints()
  mover:SetPoint(cfg.point, UIParent, cfg.point, cfg.x, cfg.y)
end

local function setConfigOffsetsFromMoverPosition(mover, cfg)
  local function getPointCoordinates(frame, point)
    local left, right, top, bottom = frame:GetLeft(), frame:GetRight(), frame:GetTop(), frame:GetBottom()
    local centerX, centerY = frame:GetCenter()

    if point == "TOPLEFT" then
      return left, top
    elseif point == "TOP" then
      return centerX, top
    elseif point == "TOPRIGHT" then
      return right, top
    elseif point == "LEFT" then
      return left, centerY
    elseif point == "RIGHT" then
      return right, centerY
    elseif point == "BOTTOMLEFT" then
      return left, bottom
    elseif point == "BOTTOM" then
      return centerX, bottom
    elseif point == "BOTTOMRIGHT" then
      return right, bottom
    else
      return centerX, centerY
    end
  end

  local refX, refY = getPointCoordinates(UIParent, cfg.point)
  local moverX, moverY = getPointCoordinates(mover, cfg.point)
  if refX and refY and moverX and moverY then
    cfg.x = moverX - refX
    cfg.y = moverY - refY
  end
end

local function createAuraMover(name, dbKey)
  local mover = CreateFrame("Frame", name, UIParent)
  mover:SetSize(16, 16)
  mover:SetFrameStrata("DIALOG")
  mover:SetMovable(true)
  mover:EnableMouse(true)
  mover:RegisterForDrag("LeftButton")
  mover:SetClampedToScreen(false)
  mover.dbKey = dbKey

  local moverColorR, moverColorG, moverColorB = 0, 0.7608, 1
  local baseFillAlpha, hoverFillAlpha = 0.22, 0.36
  local baseBorderAlpha, hoverBorderAlpha = 0.7, 1

  local bg = mover:CreateTexture(nil, "BACKGROUND")
  bg:SetAllPoints()
  bg:SetColorTexture(moverColorR, moverColorG, moverColorB, baseFillAlpha)

  local label = mover:CreateFontString(nil, "OVERLAY")
  label:SetPoint("CENTER")
  label:SetFont(STANDARD_TEXT_FONT, 16, "OUTLINE")
  label:SetText(dbKey == "buff" and "Buffs" or "Debuffs")
  label:SetTextColor(moverColorR, moverColorG, moverColorB, 0.95)

  local function setMoverHoverState(hovered)
    bg:SetColorTexture(moverColorR, moverColorG, moverColorB, hovered and hoverFillAlpha or baseFillAlpha)
    label:SetTextColor(moverColorR, moverColorG, moverColorB, hovered and 1 or 0.95)
  end

  mover:SetScript("OnEnter", function()
    setMoverHoverState(true)
  end)
  mover:SetScript("OnLeave", function()
    setMoverHoverState(false)
  end)

  mover:SetScript("OnDragStart", function(self)
    if InCombatLockdown() then
      print("|cff00c2ffRain|rUtils aura anchors cannot be moved in combat")
      return
    end
    self:StartMoving()
    self:SetScript("OnUpdate", function(frame)
      if InCombatLockdown() then
        return
      end
      setConfigOffsetsFromMoverPosition(frame, RainUtils.db.auras[frame.dbKey])
      RainUtils:ApplyAurasConfig(true)
    end)
  end)
  mover:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    self:SetScript("OnUpdate", nil)
    local cfg = RainUtils.db.auras[self.dbKey]
    if InCombatLockdown() then
      setMoverPositionFromConfig(self, cfg)
      print("|cff00c2ffRain|rUtils aura anchors cannot be moved in combat")
      return
    end
    setConfigOffsetsFromMoverPosition(self, cfg)
    RainUtils:ApplyAurasConfig()
  end)

  return mover
end

local function setMoverState(mover, header, cfg, unlocked)
  local columns = max(header:GetAttribute("wrapAfter") or 1, 1)
  local rows = max((header:GetAttribute("maxWraps") or 0) + 1, 1)
  local xStep = abs(header:GetAttribute("xOffset") or 0)
  local yStep = abs(header:GetAttribute("wrapYOffset") or 0)
  local width = (auraIconDimension + (columns - 1) * xStep) * cfg.scale
  local height = (auraIconDimension + (rows - 1) * yStep) * cfg.scale
  mover:SetSize(width, height)

  setMoverPositionFromConfig(mover, cfg)
  if unlocked then
    mover:Show()
  else
    mover:Hide()
  end
end

local function initMovers()
  buffMover = createAuraMover("RainUtils_BuffAuraMover", "buff")
  debuffMover = createAuraMover("RainUtils_DebuffAuraMover", "debuff")
end

do
  local child
  local function btn_iterator(self, i)
    i = i + 1
    child = self:GetAttribute("child" .. i)
    if child and child:IsShown() then
      return i, child, child:GetAttribute("index")
    end
  end
  function buffHeader:ActiveButtons()
    return btn_iterator, self, 0
  end

  function debuffHeader:ActiveButtons()
    return btn_iterator, self, 0
  end
end

local function createAuraButton(btn, filter)
  local ic, tx, bd, vf, dr, st

  -- subframe for icon and border
  ic = CreateFrame("Button", nil, btn)
  ic:SetAllPoints(btn)
  ic:SetFrameLevel(1)
  ic:EnableMouse(false)
  btn.icon = ic

  -- icon texture
  tx = ic:CreateTexture(nil, "ARTWORK")
  tx:SetPoint("TOPLEFT", 3, -3)
  tx:SetPoint("BOTTOMRIGHT", -3, 3)
  btn.icon.tex = tx

  -- buttonfacade border
  bd = ic:CreateTexture(nil, "OVERLAY")
  bd:SetAllPoints(btn)
  if filter == "HARMFUL" then
    bd:SetVertexColor(1, 0, 0, 1)
  else
    bd:SetVertexColor(0, 0, 0, 1)
  end
  btn.MSQborder = bd

  -- subframe for value texts
  vf = CreateFrame("Frame", nil, btn)
  vf:SetAllPoints(btn)
  vf:SetFrameLevel(20)
  btn.vFrame = vf

  -- duration text
  dr = vf:CreateFontString(nil, "OVERLAY")
  dr:SetPoint("TOP", ic, "BOTTOM", 0, 2)
  if filter == "HARMFUL" then
    dr:SetFont(STANDARD_TEXT_FONT, 7.5, "OUTLINE")
  else
    dr:SetTextColor(1, 0.82, 0)
    dr:SetFont(STANDARD_TEXT_FONT, 9, "OUTLINE")
  end
  btn.text = dr

  -- stack count
  st = vf:CreateFontString(nil, "OVERLAY")
  st:SetPoint("BOTTOMRIGHT", ic, "BOTTOMRIGHT", -5, 4)
  st:SetTextColor(1, 1, 1)
  st:SetFont(STANDARD_TEXT_FONT, 8, "OUTLINE")
  btn.stacks = st

  -- buttonfacade
  MasqueGroup:AddButton(btn.icon, { Icon = btn.icon.tex, Border = btn.MSQborder })

  btn.lastUpdate = 0
  btn.filter = filter
  btn.created = true
  --btn.cAlpha = 1
end

local formatTimeRemaining
do
  formatTimeRemaining = function(timeLeft)
    local hours, minutes, seconds = floor((timeLeft % 86400) / 3600), floor((timeLeft % 3600) / 60), timeLeft % 60
    if hours ~= 0 then
      return ("%d:%.2d:%.2d"):format(hours, minutes, seconds)
    else
      return ("%d:%.2d"):format(minutes, seconds)
    end
  end
end

--[[local formatTimeRemaining
do
	formatTimeRemaining = function(timeLeft)
		local days, hours, minutes, seconds = floor(timeLeft / 86400), floor((timeLeft % 86400) / 3600), floor((timeLeft % 3600) / 60), timeLeft % 60
		if days ~= 0 then
			return ("%d:%.2d:%.2d:%.2d"):format(days, hours, minutes, seconds)
		elseif hours ~= 0 then
			return ("%d:%.2d:%.2d"):format(hours, minutes, seconds)
		elseif minutes ~= 0 then
			return ("%d:%.2d"):format(minutes, seconds)
		else
			return ("%d"):format(seconds)
		end
	end
end]]

--[[local function updateBlink(btn)
	if btn.cAlpha >= 1 then btn.increasing = false elseif btn.cAlpha <= 0.15 then btn.increasing = true end
	btn.cAlpha = btn.cAlpha + (btn.increasing and 0.05 or -0.05)
	btn:SetAlpha(btn.cAlpha)
end]]

local UpdateAuraButtonCD
do
  local aurainfo, msecs

  UpdateAuraButtonCD = function(btn, elapsed)
    if btn.lastUpdate < btn.freq then
      btn.lastUpdate = btn.lastUpdate + elapsed
      return
    end
    btn.lastUpdate = 0

    aurainfo = C_UnitAuras.GetAuraDataByIndex(
      ---@diagnostic disable-next-line: param-type-mismatch
      UnitInVehicle("player") and "vehicle" or "player",
      btn:GetID(),
      btn.filter
    )
    if aurainfo then
      if aurainfo.name and aurainfo.duration > 0 then
        msecs = max(aurainfo.expirationTime - GetTime(), 0)
        btn.text:SetText(formatTimeRemaining(msecs))

        btn.rTime = msecs
        --if btn.rTime < 12 then btn.freq = .05 end
        --if btn.rTime <= 10.9 then updateBlink(btn) end
      end
    end
  end
end

local UpdateWeaponEnchantButtonCD
do
  local mh, oh, rTime

  UpdateWeaponEnchantButtonCD = function(btn, elapsed)
    if btn.lastUpdate < btn.freq then
      btn.lastUpdate = btn.lastUpdate + elapsed
      return
    end
    btn.lastUpdate = 0

    _, mh, _, _, _, oh = GetWeaponEnchantInfo()
    rTime = (btn.slotID == 16) and mh or oh

    btn.rTime = rTime / 1000
    btn.text:SetText(formatTimeRemaining(btn.rTime))

    --if btn.rTime < 12 then btn.freq = .05 end
    --if btn.rTime <= 10.9 then updateBlink(btn) end
  end
end

local updateAuraButtonStyle
do
  local aurainfo

  updateAuraButtonStyle = function(btn, filter)
    if not btn.created then
      createAuraButton(btn, filter)
    end
    aurainfo = C_UnitAuras.GetAuraDataByIndex(
      ---@diagnostic disable-next-line: param-type-mismatch
      UnitInVehicle("player") and "vehicle" or "player",
      btn:GetID(),
      filter
    )
    if aurainfo then
      btn.icon.tex:SetTexture(aurainfo.icon)
      if aurainfo.duration > 0 then
        btn.rTime = aurainfo.expirationTime - GetTime()
        btn.freq = 1
        --btn.cAlpha = 1
        btn:SetScript("OnUpdate", UpdateAuraButtonCD)
        UpdateAuraButtonCD(btn, 5)
      else
        btn.text:SetText("")
        btn:SetScript("OnUpdate", nil)
      end
      --btn:SetAlpha(1)
      btn.stacks:SetText(aurainfo.applications ~= nil and ((aurainfo.applications > 1) and aurainfo.applications or "") or "")
    else
      btn.text:SetText("")
      btn.stacks:SetText("")
      btn:SetScript("OnUpdate", nil)
    end
  end
end

local updateWeaponEnchantButtonStyle
do
  local icon

  updateWeaponEnchantButtonStyle = function(btn, slot, hasEnchant, rTime)
    if not btn.created then
      createAuraButton(btn)
    end
    if hasEnchant then
      btn.slotID = GetInventorySlotInfo(slot)
      icon = GetInventoryItemTexture("player", btn.slotID)
      btn.icon.tex:SetTexture(icon)
      btn.rTime = rTime / 1000
      btn.freq = 1
      --btn.cAlpha = 1
      btn.duration = 1800
      --btn:SetAlpha(1)
      btn:SetScript("OnUpdate", UpdateWeaponEnchantButtonCD)
      UpdateWeaponEnchantButtonCD(btn, 5)
    else
      btn.text:SetText("")
      btn:SetScript("OnUpdate", nil)
    end
  end
end

local updateStyle
do
  local hasMHe, MHrTime, hasOHe, OHrTime, wEnch1, wEnch2

  updateStyle = function(header, event, unit)
    if event == "PET_BATTLE_CLOSE" then
      header:Show()
    elseif event == "PET_BATTLE_OPENING_DONE" then
      header:Hide()
    end
    if event == "UNIT_AURA" and unit ~= "player" and unit ~= "vehicle" then
      return
    end
    for _, btn in header:ActiveButtons() do
      updateAuraButtonStyle(btn, header.filter)
    end
    if header.filter == "HELPFUL" then
      hasMHe, MHrTime, _, _, hasOHe, OHrTime = GetWeaponEnchantInfo()
      wEnch1 = buffHeader:GetAttribute("tempEnchant1")
      wEnch2 = buffHeader:GetAttribute("tempEnchant2")

      if wEnch1 and hasMHe then
        updateWeaponEnchantButtonStyle(wEnch1, "MainHandSlot", hasMHe, MHrTime)
      end
      if wEnch2 and hasOHe then
        updateWeaponEnchantButtonStyle(wEnch2, "SecondaryHandSlot", hasOHe, OHrTime)
      end
    end
  end
end

local function setHeaderAttributes(header, template, isBuff, cfg)
  local s = function(...)
    header:SetAttribute(...)
  end

  s("unit", UnitInVehicle("player") and "vehicle" or "player")
  s("filter", isBuff and "HELPFUL" or "HARMFUL")
  s("template", template)
  s("separateOwn", 0)
  s("minWidth", 100)
  s("minHeight", 100)

  s("point", "TOPRIGHT")
  s("xOffset", -25.5)
  s("yOffset", 0)
  s("wrapAfter", 13)
  s("wrapXOffset", 0)
  s("wrapYOffset", -32)
  s("maxWraps", 2)

  s("sortMethod", "TIME")
  s("sortDirection", "-")

  if isBuff then
    s("includeWeapons", 1)
    s("weaponTemplate", "RainUtils_BuffButtonTemplate")
    header:SetScale(cfg.buff.scale)
  else
    header:SetScale(cfg.debuff.scale)
  end

  header.filter = isBuff and "HELPFUL" or "HARMFUL"

  header:RegisterEvent("PLAYER_ENTERING_WORLD")
  header:RegisterEvent("GROUP_ROSTER_UPDATE")
  header:RegisterEvent("GROUP_JOINED")
  header:RegisterEvent("PET_BATTLE_CLOSE")
  header:RegisterEvent("PET_BATTLE_OPENING_DONE")
  header:HookScript("OnEvent", updateStyle)
end

function RainUtils:ApplyAurasConfig(skipMoverUpdate)
  local aurasConfig = self.db.auras
  local unlocked = EditModeManagerFrame and EditModeManagerFrame.IsEditModeActive and EditModeManagerFrame:IsEditModeActive() or false

  buffHeader:SetScale(aurasConfig.buff.scale)
  buffHeader:ClearAllPoints()
  buffHeader:SetPoint(aurasConfig.buff.point, aurasConfig.buff.x / aurasConfig.buff.scale, aurasConfig.buff.y / aurasConfig.buff.scale)

  debuffHeader:SetScale(aurasConfig.debuff.scale)
  debuffHeader:ClearAllPoints()
  debuffHeader:SetPoint(aurasConfig.debuff.point, aurasConfig.debuff.x / aurasConfig.debuff.scale, aurasConfig.debuff.y / aurasConfig.debuff.scale)

  if not skipMoverUpdate and buffMover and debuffMover then
    setMoverState(buffMover, buffHeader, aurasConfig.buff, unlocked)
    setMoverState(debuffMover, debuffHeader, aurasConfig.debuff, unlocked)
  end
end

function RainUtils:initAuras()
  if self.db.auras.enabled == false then
    return
  end

  local aurasConfig = self.db.auras

  -- hide blizz auras
  hideBlizzardAuras()
  enforceBlizzardAurasHidden()

  -- buttonfacade
  MasqueGroup = Masque:Group("RainUtils Auras")

  -- init headers
  setHeaderAttributes(buffHeader, "RainUtils_BuffButtonTemplate", true, aurasConfig)
  setHeaderAttributes(debuffHeader, "RainUtils_DebuffButtonTemplate", false, aurasConfig)

  if EventRegistry then
    EventRegistry:RegisterCallback("EditMode.Enter", function()
      hideBlizzardAuras()
      RainUtils:ApplyAurasConfig()
    end, "RainUtils_auras")
    EventRegistry:RegisterCallback("EditMode.Exit", function()
      hideBlizzardAuras()
      RainUtils:ApplyAurasConfig()
    end, "RainUtils_auras")
  end

  initMovers()
  self:ApplyAurasConfig()
  buffHeader:Show()
  debuffHeader:Show()

  -- tidy up
  collectgarbage("collect") -- not sure how good of an idea this is, in case someone logs back mid combat
end

--might theoretically cause taint on CancelUnitBuff, let's keep an eye out.
hooksecurefunc(GameTooltip, "SetUnitAura", function(self, unit, index, filter)
  if filter ~= "HELPFUL" or not UnitIsPlayer(unit) then
    return
  end
  local aurainfo = C_UnitAuras.GetAuraDataByIndex(unit, index, filter)
  if aurainfo then
    local name = aurainfo.sourceUnit and UnitName(aurainfo.sourceUnit)
    if name then
      local _, class = UnitClass(aurainfo.sourceUnit)
      local color = RAID_CLASS_COLORS[class]
      self:AddLine(" ")
      self:AddLine(name, color.r, color.g, color.b)
      self:Show()
    end
  end
end)
