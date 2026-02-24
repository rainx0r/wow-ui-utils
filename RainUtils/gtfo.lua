----------------------------------------------
-- gtfo (ported into RainUtils)
----------------------------------------------

local gtfo = CreateFrame("Frame", "RainUtils_gtfo")
gtfo:SetScript("OnEvent", function(self, event, ...)
  self[event](self, event, ...)
end)

gtfo:RegisterEvent("PLAYER_ENTERING_WORLD")
gtfo:RegisterEvent("GARRISON_TALENT_COMPLETE")
gtfo:RegisterEvent("GARRISON_MISSION_FINISHED")
gtfo:RegisterEvent("GARRISON_BUILDING_ACTIVATABLE")
gtfo:RegisterEvent("TALKINGHEAD_REQUESTED")

-- Talking Head
if UIParent then
  UIParent:UnregisterEvent("TALKINGHEAD_REQUESTED")
end

function gtfo:PLAYER_ENTERING_WORLD()
  if GarrisonMissionAlertFrame then
    GarrisonMissionAlertFrame:SetAlpha(0)
    GarrisonMissionAlertFrame:SetScale(0.01)
  end
  if GarrisonShipMissionAlertFrame then
    GarrisonShipMissionAlertFrame:SetAlpha(0)
    GarrisonShipMissionAlertFrame:SetScale(0.01)
  end
  if GarrisonBuildingAlertFrame then
    GarrisonBuildingAlertFrame:SetAlpha(0)
    GarrisonBuildingAlertFrame:SetScale(0.01)
  end
  if GarrisonTalentAlertFrame then
    GarrisonTalentAlertFrame:SetAlpha(0)
    GarrisonTalentAlertFrame:SetScale(0.01)
  end
end

function gtfo:GARRISON_TALENT_COMPLETE(_, garrisonType)
  local talentId = C_Garrison and C_Garrison.GetCompleteTalent and C_Garrison.GetCompleteTalent(garrisonType)
  local talent = talentId and C_Garrison and C_Garrison.GetTalent and C_Garrison.GetTalent(talentId)
  if talent and talent.name then
    print("|cff3399FFOrder Hall:|r " .. talent.name)
  end
end

function gtfo:GARRISON_MISSION_FINISHED(_, _, missionId)
  local missionInfo = C_Garrison and C_Garrison.GetBasicMissionInfo and C_Garrison.GetBasicMissionInfo(missionId)
  if missionInfo and missionInfo.name then
    print("|cff3399FFMission:|r " .. missionInfo.name)
  end
end

function gtfo:GARRISON_BUILDING_ACTIVATABLE(_, buildingName)
  if buildingName then
    print("|cff3399FFBuilding:|r " .. buildingName)
  end
end

function gtfo:TALKINGHEAD_REQUESTED()
  if not (C_TalkingHead and C_TalkingHead.GetCurrentLineInfo) then
    return
  end
  local _, _, _, _, _, _, name, text = C_TalkingHead.GetCurrentLineInfo()
  if name and text then
    print("|cff3399FF" .. name .. ":|r " .. text)
  end
end
