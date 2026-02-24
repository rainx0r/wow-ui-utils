local _, ns = ...

function ns:copy(obj)
  if type(obj) ~= "table" then
    return obj
  end
  return CopyTable(obj)
end
