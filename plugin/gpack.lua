-- load the lua module (this will search lua/gpack/init.lua)
local ok, gpack = pcall(require, "gpack")
if not ok then
  -- fail loudly so user knows something went wrong
  vim.schedule(function()
    vim.notify("GPack: failed to load module 'gpack': " .. tostring(gpack), vim.log.levels.ERROR)
  end)
  return
end

local has_notify, notify = pcall(require, "notify")
if has_notify then
  vim.notify = notify
end

-- Register global shortcut to plugin module
vim.gpack = gpack


local Command = {
  cmds = {
    add = gpack.add,
    remove = function()
      print(":GPack remove: Not yet implemented !!!")
    end,
    update = function()
      print(":GPack update: Not yet implemented !!!")
    end,
    info = function()
      print(":GPack info: Not yet implemented !!!")
    end,
    list = function()
      print(":GPack list: Not yet implemented !!!")
    end,
    upgrade = function()
      -- Self upgrade
      print(":GPack upgrade: Not yet implemented !!!")
    end,
  }
}

function Command.show_help()
  print("Available commands for :GPack:")
  for cmd_name in pairs(Command.cmds) do
    print("  - " .. cmd_name)
  end
end

-- The main function that parses arguments and dispatches to sub-commands
function Command.run(opts)
  local args = vim.split(opts.args, " ")
  local sub_cmd = args[1]

  if not sub_cmd or sub_cmd == "" or sub_cmd == "help" then
    Command.show_help()
    return
  end

  local action = Command.cmds[sub_cmd]
  if action then
    -- Pass the remaining arguments to the sub-command function
    local remaining_args = {}
    for i = 2, #args do
      table.insert(remaining_args, args[i])
    end
    action(remaining_args)
  else
    print("Unknown :GPack: command: " .. sub_cmd)
    Command.show_help()
  end
end

-- Tab completion function for sub-commands
function Command.complete(args)
  -- args is a string of arguments so far
  if args == "" then
    -- Show all sub-commands
    local commands = {}
    for cmd_name in pairs(Command.cmds) do
      table.insert(commands, cmd_name)
    end
    table.sort(commands)
    return commands
  else
    -- Filter sub-commands based on the current argument
    local completions = {}
    for cmd_name in pairs(Command.cmds) do
      if string.sub(cmd_name, 1, #args) == args then
        table.insert(completions, cmd_name)
      end
    end
    return completions
  end
end

vim.api.nvim_create_user_command(
  "GPack",
  Command.run,
  {
    desc = "A Package manager using Git-Repos as packages",
    nargs = "*",                 -- Allow any number of arguments
    complete = Command.complete, -- Set up tab completion
  }
)
