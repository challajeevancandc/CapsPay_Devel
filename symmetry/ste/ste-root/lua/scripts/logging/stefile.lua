-------------------------------------------------------------------------------
-- $Id: file.lua,v 1.2 2006/02/20 18:07:49 tuler Exp $
--
-- Saves logging information in a file
--
-- Authors:
--   Thiago Costa Ponte (thiago@ideais.com.br)
--
-- Copyright (c) 2004-2006 Kepler Project
-- 	STE_VERSION "1.0.0.1"
-------------------------------------------------------------------------------

local logging = require"logging"

local lastFileName
local lastFileHandler

local openFileLogger = function (filename, datePattern)
--  local filename = string.format(filename, os.date(datePattern))
  if (lastFileName ~= filename) then
    local f = io.open(filename, "a")
    if (f) then
      f:setvbuf ("line")
      lastFileName = filename
      lastFileHandler = f
      return f
    else
      return nil, string.format("file `%s' could not be opened for writing", filename)
    end
  else
    return lastFileHandler
  end
end

function logging.stefile(filename, datePattern, logPattern)
  if type(filename) ~= "string" then
    filename = "ste"
  end

  local unique_id = tostring( {} ):sub(8) -- extracts the "address" part
  filename = filename .. '-' .. os.date(datePattern) .. '-' .. unique_id .. '.log'

  return logging.new( function(self, level, message)
    local f, msg = openFileLogger(filename, datePattern)
    if not f then
      return nil, msg
    end
    local errorNo = string.match(message,"^(%d+)|")
    if errorNo ~= nil then
      msg = string.match(message,"^%d+|(.*)")
      if msg == nil then msg = "" end
      message = "# " .. errorNo .. " " .. get_strerrno(tonumber(errorNo)).. " " .. msg
    end
    local s = logging.prepareLogMsg(logPattern, os.date(), level, message)
    f:write(s)
    f:flush()
    return true
  end,
  function(self)
    if lastFileHandler then 
      lastFileHandler:close()
      lastFileHandler = nil
      lastFileName = nil
    end
  end)
end

return logging
