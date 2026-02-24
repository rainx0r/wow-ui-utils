----------------------------------------------
-- dcBuyout (ported into RainUtils)
----------------------------------------------

local dcBuyout = CreateFrame("Frame", "RainUtils_dcBuyout")
dcBuyout:SetScript("OnEvent", function(self, event, ...)
  self[event](self, event, ...)
end)
dcBuyout:RegisterEvent("ADDON_LOADED")

local GetTime = GetTime
local PlaceAuctionBid = PlaceAuctionBid
local GetSelectedAuctionItem = GetSelectedAuctionItem

local lastClickTime = nil
local lastBrowseClicked = nil

function dcBuyout:ADDON_LOADED(event, addon)
  if addon ~= "Blizzard_AuctionUI" then
    return
  end
  self:UnregisterEvent(event)
  self:Update()
end

function dcBuyout:Update()
  for i = 1, NUM_BROWSE_TO_DISPLAY do
    local browseButton = _G["BrowseButton" .. i]
    local browseButtonOnClick = browseButton:GetScript("OnClick")

    browseButton:SetScript("OnClick", function(self)
      local currentTime, browseClicked = GetTime(), self:GetID()
      if lastClickTime and (currentTime - lastClickTime) < 0.5 and lastBrowseClicked and lastBrowseClicked == browseClicked then
        PlaceAuctionBid(AuctionFrame.type, GetSelectedAuctionItem(AuctionFrame.type), AuctionFrame.buyoutPrice)

        lastBrowseClicked = nil
        lastClickTime = nil
      else
        browseButtonOnClick(self)

        lastBrowseClicked = browseClicked
        lastClickTime = currentTime
      end
    end)
  end
end
