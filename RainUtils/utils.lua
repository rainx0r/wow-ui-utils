local _, ns = ...

function ns:copy(obj)
  if type(obj) ~= "table" then
    return obj
  end
  return CopyTable(obj)
end

function ns:applyDefaults(target, defaults)
  for k, v in pairs(defaults) do
    if target[k] == nil then
      target[k] = self:copy(v)
    elseif type(target[k]) == "table" and type(v) == "table" then
      self:applyDefaults(target[k], v)
    end
  end
end
