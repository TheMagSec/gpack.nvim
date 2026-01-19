local default = {
  group = "gpack",
  pack_directory = vim.fn.stdpath('config') .. "/pack"
}

local M = vim.deepcopy(default)
M.default = default

return M
