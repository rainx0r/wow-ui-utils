-- 1. Frame Strata for typical suspects
-- Credit to https://www.reddit.com/r/wow/comments/m9dyp9/frame_strata_addon/
local frame = CreateFrame("Frame", "FramesStrataFix")
frame:RegisterEvent("ADDON_LOADED")

-- Fix layout, set keystones and rangedisplay on top
local handlers = {
  ["Blizzard_ChallengesUI"] = function()
    ChallengesKeystoneFrame:HookScript("OnShow", function()
      ChallengesKeystoneFrame:SetFrameStrata("DIALOG")
    end)
  end,
  ["RangeDisplay"] = function()
    RangeDisplayFrame_playertarget:HookScript("OnShow", function()
      RangeDisplayFrame_playertarget:SetFrameStrata("DIALOG")
    end)
  end,
}

local function FramesStrataFix_OnEventHandler(self, event, ...)
  if event == "ADDON_LOADED" then
    local name = select(1, ...)
    if handlers[name] ~= nil then
      handlers[name]()
    end
  elseif handlers[event] ~= nil then
    handlers[event]()
  end
end

frame:SetScript("OnEvent", FramesStrataFix_OnEventHandler)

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

-- 2. Flat.tga
local addon, _ = ...
local LSM = LibStub("LibSharedMedia-3.0")

LSM:Register("border", "Flat", "Interface\\AddOns\\" .. addon .. "\\media\\Flat.tga")
LSM:Register("statusbar", "Flat", "Interface\\AddOns\\" .. addon .. "\\media\\Flat.tga")
