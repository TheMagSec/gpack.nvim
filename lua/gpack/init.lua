local git = require("gpack.git")
local Spec = require("gpack.Spec")
local Result = require("gpack.Result")
local Cache = require("gpack.Cache")
local config = require("gpack.config")

local M = {
  version = "0.5.0",
  config = config,
  Spec = Spec
}

local cleanup = {
  files = {},
  dirs = {},
  file_pattern = {}
}

---@param pkg Spec|string
---@return Result
local function add_pkg(pkg)
  pkg = Spec.new(pkg)

  local result = Result.cached(pkg)
  if result.processed then return result end

  if not git.exists(pkg) then
    result = git.clone(pkg)
    if result.exit_code == 0 then
      result = git.checkout(pkg)
      if result.exit_code == 0 then
        ---@diagnostic disable-next-line: undefined-field
        vim.cmd.packadd(pkg.name)
      end
    end
    result.processed = true
  end

  if result.processed and result.exit_code == 0 then
    vim.notify("Sucessfully installed: " .. pkg.name, "info", { title = "GPack" })
  end

  Cache[pkg] = result
  return result
end

---Add a git package
---@param pkg Spec|Spec[]|string|string[] : either options-table or git-repo address (see pkg.src).
---@return Result
function M.add(pkg)
  local result = Result.cached(pkg)
  if result.processed then return result end

  if type(pkg) == 'string' then
    -- print("pkg is string: " .. pkg)
    result = add_pkg(Spec.new(pkg))
  elseif Spec.is_list_of_specs(pkg) then
    -- print("pkg is list of packages: " .. tostring(pkg))
    for _, _pkg in pairs(pkg) do
      result.extend(result, add_pkg(_pkg))
    end
  elseif type(pkg) ~= 'table' then
    result.exit_code = 1
    result.stderr = "GPack: Can't run installation on spec!"
  else
    -- print("pkg is Spec: " .. tostring(pkg.name or pkg))
    result = add_pkg(pkg)
  end

  if result.exit_code ~= 0 then
    local err_msg = (result.stderr or "Unknown error while installing package!")
    vim.notify(result.stderr, vim.log.levels.ERROR, { title = "GPack", timeout = 2000 })
    -- TODO: make throw error optional
    -- vim.api.nvim_err_writeln("GPack: " .. err_msg)
    error("!GPack: " .. err_msg)
  end

  return result
end

function M.setup(opts)
  if opts.pack_directory then
    M.pack_directory = opts.pack_directory
  end
  return M
end

return M
