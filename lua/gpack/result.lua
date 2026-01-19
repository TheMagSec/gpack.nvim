local Cache = require("gpack.Cache")

-- Result object {{{
---@class Result
---@field exit_code integer
---@field stdout string
---@field stderr string
---@field processed boolean
local Result = {
  exit_code = 0,
  stdout = "",
  stderr = "",
  processed = false
}
Result.__index = Result -- ensures instances reference the class methods

---@param exit_code integer|nil
---@param stdout string|nil
---@param stderr string|nil
---@return Result
function Result.new(exit_code, stdout, stderr)
  local self = setmetatable({}, Result)
  self.exit_code = exit_code or Result.exit_code
  self.stdout = stdout or Result.stdout
  self.stderr = stderr or Result.stderr
  return self
end

---Check and return a cached result,
---otherwise return a new empty instance
---@param pkg Spec|Spec[]|string|string[]
---@return Result
function Result.cached(pkg)
  local res = Cache[pkg]
  if res then
    return res
  end
  return Result.new()
end

---@param self Result The instance of Result.
---@param result Result another Result to extend.
---@return Result
function Result:extend(result)
  self.exit_code = (self.exit_code or 0) + (result.exit_code or 0)

  if result.exit_code ~= 0 then
    if (self.stderr or "") ~= "" then
      self.stderr = (self.stderr or "") .. "\n" .. result.stderr
    end

    self.stderr = result.stderr or ""
  end

  if self.stdout ~= "" then
    self.stdout = (self.stdout or "") .. "\n" .. (result.stdout or "")
  end
  self.stdout = result.stdout or ""

  return self
end

return Result