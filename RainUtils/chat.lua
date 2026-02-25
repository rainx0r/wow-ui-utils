----------------------------------------------
-- chat frame skin
----------------------------------------------

local ipairs = ipairs
local hooksecurefunc = hooksecurefunc
local CreateFrame = CreateFrame

local chatFrameSkins = {}
local chatBackgroundAlpha = 0.35
local chatSkinHooksInitialised = false

local function setSkinAnchors(skinFrame, chatFrame)
  skinFrame:ClearAllPoints()

  if chatFrame == COMBATLOG then
    skinFrame:SetPoint("TOPLEFT", chatFrame, "TOPLEFT", -5, 30)
    skinFrame:SetPoint("TOPRIGHT", chatFrame, "TOPRIGHT", 5, 30)
  else
    skinFrame:SetPoint("TOPLEFT", chatFrame, "TOPLEFT", -5, 5)
    skinFrame:SetPoint("TOPRIGHT", chatFrame, "TOPRIGHT", 5, 5)
  end

  skinFrame:SetPoint("BOTTOMLEFT", chatFrame, "BOTTOMLEFT", -5, -10)
  skinFrame:SetPoint("BOTTOMRIGHT", chatFrame, "BOTTOMRIGHT", 5, -10)
end

local function createSkinFrame(chatFrame)
  local skinFrame = CreateFrame("Frame", nil, chatFrame, "BackdropTemplate")
  skinFrame:EnableMouse(false)

  chatFrame:SetFrameStrata("LOW")
  skinFrame:SetFrameStrata("BACKGROUND")
  skinFrame:SetFrameLevel(1)

  skinFrame:SetBackdrop({
    bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    tile = true,
    tileSize = 16,
    edgeSize = 12,
    insets = {
      left = 3,
      right = 3,
      top = 3,
      bottom = 3,
    },
  })

  skinFrame:SetBackdropColor(0, 0, 0, chatBackgroundAlpha)
  skinFrame:SetBackdropBorderColor(1, 1, 1, 1)

  setSkinAnchors(skinFrame, chatFrame)
  skinFrame:Show()

  return skinFrame
end

function RainUtils:ApplyChatFrameSkin(chatFrame)
  if not chatFrame or chatFrame == COMBATLOG then
    return
  end

  if chatFrameSkins[chatFrame] then
    setSkinAnchors(chatFrameSkins[chatFrame], chatFrame)
    return
  end

  chatFrameSkins[chatFrame] = createSkinFrame(chatFrame)
end

function RainUtils:RefreshChatFrameSkins()
  for _, chatFrameName in ipairs(CHAT_FRAMES) do
    self:ApplyChatFrameSkin(_G[chatFrameName])
  end
end

function RainUtils:HideChatScrollBar()
  for _, chatFrameName in ipairs(CHAT_FRAMES) do
    local b = _G[chatFrameName].ScrollBar
    local c = _G[chatFrameName].ScrollToBottomButton
    b:UnregisterAllEvents()
    b:SetScript("OnShow", b.Hide)
    c:SetScript("OnShow", c.Hide)
    b:Hide()
    c:Hide()
    c:SetWidth(0.1)
    b:SetWidth(0.1)
  end
end

function RainUtils:ApplyChatTweaks()
  self:RefreshChatFrameSkins()
  self:HideChatScrollBar()
end

function RainUtils:InitChatFrameSkins()
  self:ApplyChatTweaks()
end
