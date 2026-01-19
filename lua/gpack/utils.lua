local M = {}

---Check if a list contains a specific entry
---@param list any list to check for entry
---@param value any entry to look for
---@return boolean true if entry was found, false otherwise
function M.contains(list, value)
  local is_valid = false
  for _, color in ipairs(list) do
    if value == color then return true end
  end
  return false
end

---Check if a given value matches the requested type
---@param value any the Value to check is type matches
---@param t string the name of the type to check for
---@return boolean true if type matches value-type, false otherwise
function M.is_type(value, t)
  return type(value) == t
end

---Check if a vlue is nil or an empty string
---@param value any check if value is nil or an empty string
---@return boolean true if empty, false otherwise
function M.is_empty(value)
  return value == nil or value == ""
end

---Check if value is a string with content
---@param value any
---@return boolean
function M.is_string(value)
  return M.is_type(value, "string") and value ~= ""
end

return M
