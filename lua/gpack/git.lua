local process = require("gpack.process")
local Spec = require("gpack.Spec")
local popen = process.popen
local config = require("gpack.config")
local M = {}


---@param git_dir string path to git-bar config dir
local function cleanup_git_dir(git_dir)
  vim.fn.delete(git_dir .. "/hooks", "rf")
  vim.fn.delete(git_dir .. "/info", "rf")
  vim.fn.delete(git_dir .. "/refs", "rf")
end

local function delete_files(dir, pattern)
end

local function repo_dir_cleanup(repo_dir)
  vim.fn.delete(repo_dir .. "/.github", "rf")
  vim.fn.delete(repo_dir .. "/tests/", "rf")
  vim.fn.delete(repo_dir .. "/contrib", "rf")
  vim.fn.delete(repo_dir .. "/scripts", "rf")
  delete_files(repo_dir, "\\.*")
  os.remove(repo_dir .. "/.gitignore")
  os.remove(repo_dir .. "/Makefile")
  os.remove(repo_dir .. "/stylua.toml")
  os.remove(repo_dir .. "/Dockerfile")
end

function M.repo_root(pkg)
  pkg = Spec.new(pkg)
  return config.pack_directory .. "/" .. config.group .. "/" .. pkg.load .. "/" .. pkg.name
end

function M.bare_conf(pkg)
  pkg = Spec.new(pkg)
  return M.repo_root(pkg) .. "/.git-bare"
end

---Clone a repository as bare git-repo
---@param pkg any
---@return Result
function M.clone(pkg)
  pkg = Spec.new(pkg)

  local repo_root = M.repo_root(pkg)
  vim.fn.delete(repo_root, "rf")
  vim.fn.mkdir(repo_root, "p")

  print(repo_root)
  local bare_conf = M.bare_conf(pkg)
  local result = popen({ "git", "clone", "--bare", pkg.src, bare_conf }):result()
  if result.exit_code ~= 0 then
    vim.fn.delete(bare_conf, "rf")
  end

  return result
end

function M.checkout(pkg)
  pkg = Spec.new(pkg)
  local result = popen({
    "git", "--git-dir=" .. M.bare_conf(pkg), "--work-tree=" .. M.repo_root(pkg) .. "/", "checkout"
  }):result()
  if result.exit_code == 0 then
    -- Do some cleanup
    cleanup_git_dir(M.bare_conf(pkg))
  end
  return result
end

function M.exists(pkg)
  local spec = Spec.new(pkg)
  if vim.fn.isdirectory(M.bare_conf(spec)) == 0 then
    -- print("GPack: git bare-conf for '" .. spec.name .. "' does not exist!")
    return false
  end
  -- print("GPack: git bare-conf discovered for '" .. spec.name .. "'!")
  return true
end

return M
