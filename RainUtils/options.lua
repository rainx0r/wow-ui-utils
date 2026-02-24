RainUtils.defaults = {
  auras = {
    buff = {
      point = "TOPRIGHT",
      x = -2,
      y = -4,
      scale = 1.3,
    },
    debuff = {
      point = "TOPRIGHT",
      x = -94,
      y = -103,
      scale = 2.4,
    },
  },
}

local function RegisterCanvas(frame)
  local cat = Settings.RegisterCanvasLayoutCategory(frame, frame.name, frame.name)
  cat.ID = frame.name
  Settings.RegisterAddOnCategory(cat)
end

function RainUtils:InitialiseOptions()
  self.panel_main = CreateFrame("Frame")
  self.panel_main.name = "RainUtils"

  RegisterCanvas(self.panel_main)
end
