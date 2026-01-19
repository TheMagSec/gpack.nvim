local Result = require("gpack.Result")

local M = {}

---@class Job
---@field id number|nil
---@field stdout string
---@field stderr string
local Job = { id = nil, stdout = "", stderr = "" }
Job.__index = Job -- ensures instances reference the class methods

---Create a new job object
---@param id any
---@return table
function Job.new(id)
  local self = setmetatable({}, Job)
  self.id = id
  self.stdout = ""
  self.stderr = ""
  return self
end

---Wait for the job to finish end retrieve the result
---@return Result
function Job:result()
  return Result.new(
    vim.fn.jobwait({ self.id })[1],
    self.stdout,
    self.stderr
  )
end

---Run a command in the background
---@param cmd string[]
---@return Job
function M.popen(cmd)
  local job = Job.new()

  local function on_stdout(_, data)
    if data and #data > 0 then
      -- remove trailing empty line that jobstart often includes
      if data[#data] == "" then data[#data] = nil end
      job.stdout = job.stdout .. table.concat(data, "\n")
    end
  end

  local function on_stderr(_, data)
    if data and #data > 0 then
      if data[#data] == "" then data[#data] = nil end
      job.stderr = job.stderr .. table.concat(data, "\n")
    end
  end

  -- Run command in background and capture output
  job.id = vim.fn.jobstart(cmd, {
    on_stdout = on_stdout,
    on_stderr = on_stderr,
    stdout_buffered = true,
    stderr_buffered = true,
  })

  return job
end

M.Job = Job
return M
