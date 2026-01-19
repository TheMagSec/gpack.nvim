local utils = require("gpack.utils")
local Cache = require("gpack.Cache")

---@param source string
---@return string
local function make_name(source)
  return (string.gsub(vim.fn.fnamemodify(source, ":t"), "%.git$", ""))
end


---Ensure that we operate on a valid git path, uri, or url
---As the api allows to pass in "<user>/<repo>", it will need to be resolved.
---@param input any
---@return string
local function ensure_git_addresse(input)
  -- Check for GitHub prefix [1.2.1]
  if string.find(input, "^gh:") then
    local repo_path = string.sub(input, 4) -- Get substring after "gh:" [1.4.1]
    return "https://github.com/" .. repo_path

    -- Check for GitLab prefix
  elseif string.find(input, "^gl:") then
    local repo_path = string.sub(input, 4)
    return "https://gitlab.com/" .. repo_path

    -- Check for local file prefix
  elseif string.find(input, "^file:") then
    -- Assuming it's a local path, just return it as is or process further.
    return input

    -- Check if <user>/<repo-name>
  elseif string.match(input, "^[^/]+/[^/]+$") ~= nil then
    return "https://github.com/" .. input

    -- If no known prefix, assume it's already a full URL or local path
  else
    return input
  end
end

local fields = { "src", "name", "version", "load" }

-- Package Specification (Spec) {{{
---@class Spec
---@field src string Source to git repo
---@field name string|nil
---@field version string|nil
---@field load "start"|"opt"|nil
---@field resolved nil|true
local Spec = {
  src = "",
  name = nil,
  version = nil,
  load = "start",
}
Spec.__index = Spec -- ensures instances reference the class methods

---@param src string|Spec : id (name, url or path) or Spec
---@return Spec
function Spec.new(src)
  if src and type(src) == "table" and src.resolved then
    return src
  end

  local self = setmetatable({}, Spec)

  if utils.is_type(src, "string") and src then
    ---@diagnostic disable-next-line: assign-type-mismatch
    self.src = src
  elseif utils.is_type(src, "table") and src.src ~= "" then
    self.src = src.src or ""
  else
    error("GPack: No package source provided!")
  end
  -- resove source t valid git address (path|uri|url)
  self.src = ensure_git_addresse(self.src)

  -- print("source: " .. tostring(self.src))
  -- print("name: " .. tostring(self.name))
  self.name = utils.is_empty(src.name) and make_name(self.src) or src.name
  -- print("name2: " .. tostring(self.name))
  local spec = Cache.specs[self.name]
  if spec then
    return spec
  end

  self.load = utils.contains({ "start", "opt" }, src.load) and src.load or Spec.load
  self.version = src.version

  self.resolved = true
  Cache.specs[self.name] = self
  return self
end

---@param x table[]|table|string|string[]|any
---@return boolean
function Spec.is_list_of_specs(x)
  -- Check if the parameter itself is a table
  if type(x) ~= "table" then
    return false
  end

  -- Iterate through the table using ipairs (for sequence-like tables)
  -- or pairs (for tables with sparse or non-numeric keys)
  local t

  for key, value in pairs(x) do
    t = type(value)
    -- Check if each element is a table or just the source string
    if t == "string" and #x == 1 then
      return false
    elseif t == "string" then
      if utils.contains(fields, key) then
        return false
      end
      goto continue
    elseif t ~= "table" then
      return false
    end
    ::continue:: -- execution jumps here
  end

  -- If all checks pass, it's a list of tables
  return true
end

return Spec
