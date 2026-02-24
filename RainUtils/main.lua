_G.RainUtils = CreateFrame("Frame")
local addon, ns = ...
local initialised, keystoneLayoutFixed, rangeDisplayFixed = false, false, false

function RainUtils:OnEvent(event, ...)
  self[event](self, event, ...)
end
RainUtils:SetScript("OnEvent", RainUtils.OnEvent)
RainUtils:RegisterEvent("ADDON_LOADED")

function RainUtils:HideChatScrollBar()
  -- From SneekeeMods, hide chat scrollbar. Also from https://wago.io/SyiBVzJEX hide everything else
  for i = 1, 10 do
    local b = _G["ChatFrame" .. i].ScrollBar
    local c = _G["ChatFrame" .. i].ScrollToBottomButton
    b:UnregisterAllEvents()
    b:SetScript("OnShow", b.Hide)
    c:SetScript("OnShow", c.Hide)
    b:Hide()
    c:Hide()
    c:SetWidth(0.1)
    b:SetWidth(0.1)
  end
end

function RainUtils:InjectLSMResources()
  -- 2. Flat.tga
  local LSM = LibStub("LibSharedMedia-3.0")

  LSM:Register("border", "Flat", "Interface\\AddOns\\" .. addon .. "\\media\\Flat.tga")
  LSM:Register("statusbar", "Flat", "Interface\\AddOns\\" .. addon .. "\\media\\Flat.tga")
end

function RainUtils:ADDON_LOADED(event, addOnName)
  if addOnName == addon then
    _G.RainUtilsDB = _G.RainUtilsDB or {}
    self.db = _G.RainUtilsDB
    for k, v in pairs(self.defaults) do
      if self.db[k] == nil then
        self.db[k] = ns:copy(v)
      end
    end

    self:HideChatScrollBar()
    self:InjectLSMResources()
    self:initAuras()
    self:InitialiseOptions()

    initialised = true
  -- Fix layout, set keystones and rangedisplay on top
  -- Credit to https://www.reddit.com/r/wow/comments/m9dyp9/frame_strata_addon/
  elseif addOnName == "Blizzard_ChallengesUI" then
    ChallengesKeystoneFrame:HookScript("OnShow", function()
      ChallengesKeystoneFrame:SetFrameStrata("DIALOG")
    end)
    keystoneLayoutFixed = true
  elseif addOnName == "RangeDisplay" then
    RangeDisplayFrame_playertarget:HookScript("OnShow", function()
      RangeDisplayFrame_playertarget:SetFrameStrata("DIALOG")
    end)
    rangeDisplayFixed = true
  end

  if initialised and keystoneLayoutFixed and rangeDisplayFixed then
    self:UnregisterEvent(event)
  end
end

_G.SLASH_RAINU1 = "/ru"
_G.SLASH_RAINU2 = "/rainutils"

SlashCmdList.RAINU = function(msg, editBox)
  if msg == "reset" then
    _G.RainUtilsDB = CopyTable(RainUtils.defaults)
    RainUtils.db = RainUtilsDB
    print("|cff00c2ffRain|rUtils settings has been reset to default")
  else
    Settings.OpenToCategory(RainUtils.settings.main.category.ID)
  end
end
