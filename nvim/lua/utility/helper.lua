-------------------------------------------------------------------------------
-- utility: helper
-------------------------------------------------------------------------------
local M = {}

-- Current operating system as one of "windows", "linux", "mac".
function M.os()
  local sysname = vim.uv.os_uname().sysname:lower()
  if sysname:find("windows") then
    return "windows"
  elseif sysname:find("darwin") then
    return "mac"
  end
  return "linux"
end

return M
