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

function RainUtils:CreateSlider(category, data)
  local options = Settings.CreateSliderOptions(data.min, data.max, data.step)
  options:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right, data.format)

  local setting = Settings.RegisterAddOnSetting(category, data.name, data.variable, data.table, data.varType, data.label, data.default)
  if data.callback then
    setting:SetValueChangedCallback(data.callback)
  end
  Settings.CreateSlider(category, setting, options, data.tooltip)
end

-- function RainUtils:CreateSlider(name, variable, defaultValue, minValue, maxValue, step)
--   local function GetValue()
--     return RainUtils.db.slider or defaultValue
--   end

--   local function SetValue(value)
--     MyAddOn_SavedVars.slider = value
--   end

--   local setting = Settings.RegisterProxySetting(category, variable, type(defaultValue), name, defaultValue, GetValue, SetValue)
--   setting:SetValueChangedCallback(OnSettingChanged)

--   local tooltip = "This is a tooltip for the slider."
--   local options = Settings.CreateSliderOptions(minValue, maxValue, step)
--   options:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right)
--   Settings.CreateSlider(category, setting, options, tooltip)
-- end

function RainUtils:InitialiseOptions()
  self.settings = {}
  self.settings.main = {}
  self.settings.main.panel = CreateFrame("Frame")
  self.settings.main.panel.name = "RainUtils"

  self.settings.main.category = Settings.RegisterVerticalLayoutCategory(self.settings.main.panel.name)
  Settings.RegisterAddOnCategory(self.settings.main.category)

  self.settings.auras = {}
  self.settings.auras.panel = CreateFrame("Frame")
  self.settings.auras.panel.name = "Auras"
  self.settings.auras.category = Settings.RegisterVerticalLayoutSubcategory(self.settings.main.category, self.settings.auras.panel.name)
  Settings.RegisterAddOnCategory(self.settings.auras.category)

  self.settings.auras.buffScale = {}
  self.settings.auras.buffScale.setting = Settings.RegisterAddOnSetting(
    self.settings.auras.category,
    "RAINUTILS_AURAS_BUFF_SCALE",
    "scale",
    self.db.auras.buff,
    Settings.VarType.Number,
    "Buff scale",
    self.defaults.auras.buff.scale
  )
  self.settings.auras.buffScale.setting:SetValueChangedCallback(function()
    RainUtils:ApplyAurasConfig()
  end)

  self.settings.auras.buffScale.options = Settings.CreateSliderOptions(1, 4, 0.1)
  self.settings.auras.buffScale.options:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right, function(value)
    return string.format("%.1fx", value)
  end)
  self.settings.auras.buffScale.frame =
    Settings.CreateSlider(self.settings.auras.category, self.settings.auras.buffScale.setting, self.settings.auras.buffScale.options, "Set the scale of the buff icons")

  self.settings.auras.debuffScale = {}
  self.settings.auras.debuffScale.setting = Settings.RegisterAddOnSetting(
    self.settings.auras.category,
    "RAINUTILS_AURAS_DEBUFF_SCALE",
    "scale",
    self.db.auras.debuff,
    Settings.VarType.Number,
    "Debuff scale",
    self.defaults.auras.debuff.scale
  )
  self.settings.auras.debuffScale.setting:SetValueChangedCallback(function()
    RainUtils:ApplyAurasConfig()
  end)

  self.settings.auras.debuffScale.options = Settings.CreateSliderOptions(1, 4, 0.1)
  self.settings.auras.debuffScale.options:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right, function(value)
    return string.format("%.1fx", value)
  end)
  self.settings.auras.debuffScale.frame =
    Settings.CreateSlider(self.settings.auras.category, self.settings.auras.debuffScale.setting, self.settings.auras.debuffScale.options, "Set the scale of the debuff icons")
end
