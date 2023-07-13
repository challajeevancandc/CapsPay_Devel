-------------------------------------------------------------------------------
-- includes a new tostring function that handles tables recursively
--
-- @author Danilo Tuler (tuler@ideais.com.br)
-- @author Andre Carregal (info@keplerproject.org)
-- @author Thiago Costa Ponte (thiago@ideais.com.br)
--
-- @copyright 2004-2013 Kepler Project
-- 	STE_VERSION "1.0.4"
-------------------------------------------------------------------------------

local type, table, string, _tostring, tonumber = type, table, string, tostring, tonumber
local select = select
local error = error
local format = string.format
local pairs = pairs
local ipairs = ipairs

local logging = {

-- Meta information
_COPYRIGHT = "Copyright (C) 2004-2013 Kepler Project",
_DESCRIPTION = "A simple API to use logging features in Lua",
_VERSION = "LuaLogging 1.3.0",

-- The DEBUG Level designates fine-grained instring.formational events that are most
-- useful to debug an application
DEBUG = "DEBUG",

-- The INFO level designates instring.formational messages that highlight the
-- progress of the application at coarse-grained level
INFO = "INFO",

-- The WARN level designates potentially harmful situations
WARN = "WARN",

-- The ERROR level designates error events that might still allow the
-- application to continue running
ERROR = "ERROR",

-- The FATAL level designates very severe error events that will presumably
-- lead the application to abort
FATAL = "FATAL",

-- The OFF level turns off logging
OFF = "OFF"
}

local LEVEL = {"DEBUG", "INFO", "WARN", "ERROR", "FATAL", "OFF"}
local MAX_LEVELS = #LEVEL
-- make level names to order
for i=1,MAX_LEVELS do
	LEVEL[LEVEL[i]] = i
end

-- private log function, with support for formating a complex log message.
local function LOG_MSG(self, level, fmt, ...)
	local f_type = type(fmt)
	if f_type == 'string' then
		if select('#', ...) > 0 then
			local status, msg = pcall(format, fmt, ...)
			if status then
				return self:append(level, msg)
			else
				return self:append(level, "Error formatting log message: " .. msg)
			end
		else
			-- only a single string, no formating needed.
			return self:append(level, fmt)
		end
	elseif f_type == 'function' then
		-- fmt should be a callable function which returns the message to log
		return self:append(level, fmt(...))
	end
	-- fmt is not a string and not a function, just call tostring() on it.
	return self:append(level, logging.tostring(fmt))
end

-- create the proxy functions for each log level.
local LEVEL_FUNCS = {}
for i=1,MAX_LEVELS do
	local level = LEVEL[i]
	LEVEL_FUNCS[i] = function(self, ...)
		-- no level checking needed here, this function will only be called if it's level is active.
		return LOG_MSG(self, level, ...)
	end
end

-- do nothing function for disabled levels.
local function disable_level() end

-- improved assertion function.
local function assert(exp, ...)
	-- if exp is true, we are finished so don't do any processing of the parameters
	if exp then return exp, ... end
	-- assertion failed, raise error
	error(format(...), 2)
end

local function vardump(value, depth, key, options)
  options = options or {}
  local linePrefix = ""
  local spaces = ""
  local rtnStr = ""

  -- add a line prefix if necessary...
  if key ~= nil then
    linePrefix = "["..key.."] = " 
  end
  
  -- depending on the table depth, add spaces to 
  -- the front of each line for readability
  if depth == nil then
    depth = 0
  else
    depth = depth + 1
    for i = 1, depth do
      spaces = spaces .. " "
    end
  end
  
  if type(value) == 'table' then
    tableDescription = '(table) '
    if options.metatable ~= nil then
      tableDescription = '(- metatable) '   
    end

    rtnStr = rtnStr .. spaces .. linePrefix .. tableDescription .. "\n"
    
    -- deal with the current table's metatable...
    mTable = getmetatable(value)
    if mTable ~= nil then
      rtnStr = rtnStr .. vardump(mTable, depth + 1, nil, {metatable = true})
    end
    
    -- now print out the table...
    for tableKey, tableValue in pairs(value) do
      rtnStr = rtnStr .. vardump(tableValue, depth, tableKey)
    end
    
  elseif type(value) == 'function'
      or type(value) == 'thread'
      or type(value) == 'userdata'
      or type(value) == 'nil' 
  then
    rtnStr = rtnStr .. spaces .. linePrefix .. tostring(value) .. "\n"
  else
    rtnStr = rtnStr .. spaces .. linePrefix .. "(" .. type(value) .. ") " .. tostring(value) .. "\n"
  end
  return rtnStr
end

-------------------------------------------------------------------------------
-- Creates a new logger object
-- @param append Function used by the logger to append a message with a
--	log-level to the log stream.
-- @return Table representing the new logger object.
-------------------------------------------------------------------------------
function logging.new(append,finalize)
	if type(append) ~= "function" then
		return nil, "Appender must be a function."
	end
	if type(finalize) ~= "function" then
		return nil, "Appender must be a function."
	end

	local logger = {}
	logger.level = logging.OFF
	logger.active = false
	logger.append = append
	logger.suspendValue = false
  logger.finalize = finalize

	logger.setLevel = function (self, level)
		local order = LEVEL[level]
		assert(order, "undefined level `%s'", _tostring(level))
		self.level_order = order
		if self.level then
			self:log(logging.WARN, "Logger: changing loglevel from %s to %s", self.level, level)
		end
		self.level = level
		self.active = (level ~= logging.OFF) and true or false
		-- enable/disable levels
		for i=1,MAX_LEVELS do
			local name = LEVEL[i]:lower()
			if i >= order then
				self[name] = LEVEL_FUNCS[i]
			else
				self[name] = disable_level
			end
		end
	end

	logger.getLevel = function (self)
		return self.level
	end

	-- generic log function.
	logger.log = function (self, level, ...)
		local order = LEVEL[level]
		assert(order, "undefined level `%s'", _tostring(level))
		if order < self.level_order then
			return
		end
		return LOG_MSG(self, level, ...)
	end

	logger.fdebug = function (self, fnc)
		local str = debug.getinfo(2,"n").name
		if fnc == nil then fnc = "fdebug" end
		if str == nil then str = fnc .. ": " else str = str .. "(): " end
		local a = 1
	  local separator = ""
	  local entry = ""
		while true do
			local n, v = debug.getlocal(2,a)
			if not n then break end
			entry =  n .. " = " .. logging.tostring(v)
		    str = str..separator..entry
		    separator = ", "
			a = a + 1
		end
		if a==1 then str = str .. "none" end
		logger:log(logging.DEBUG, str)
	end
	
	logger.dumpvars = function(self, ...)
		local numArgs = select('#', ...)
		if numArgs ~= 0 then
			local str = "dumpvars: "
		    local separator = ""
	    	local entry = ""
			for i = 1, numArgs do
				local v = select(i, ...)
				entry = logging.tostring(v)
			    str = str..separator..entry
		    	separator = ", "
			end
			logger:log(logging.DEBUG, str)
		end
	end

	-- To suspend the logging 
	logger.suspend = function (self, flag)
		if flag==true then
			self.suspendValue = self.active
			self.active = false
			return self.suspendValue
		else
			self.active = self.suspendValue
			self.suspendValue = false
			return self.active
		end
	end


	-- initialize log level.
	logger:setLevel(logging.OFF)
	return logger
end


-------------------------------------------------------------------------------
-- Prepares the log message
-------------------------------------------------------------------------------
function logging.prepareLogMsg(pattern, dt, level, message)
	local logMsg = pattern or "%date %level %message\n"
	message = string.gsub(message, "%%", "%%%%")
	logMsg = string.gsub(logMsg, "%%date", dt)
	logMsg = string.gsub(logMsg, "%%level", level)
	logMsg = string.gsub(logMsg, "%%message", message)
	return logMsg
end

local function table_to_string(tbl)
    local result = "{"
    for k, v in pairs(tbl) do
        -- Check the key type (ignore any numerical keys - assume its an array)
        if type(k) == "string" then
            result = result.."[" .. string.format("%q", k) .. "]".."="
        end

		-- There are eight basic types in Lua: nil, boolean, number, string, function, userdata, thread, and table
		-- v cannot be nil
		if type(v) == "table" then
			result = result .. table_to_string(v)
		elseif type(v) == "boolean" then
			result = result .. _tostring(v)
		elseif type(v) == "string" then
			result = result .. string.format("%q", v)
		elseif type(v) == "number" then
			result = result .. _tostring(v)
		else -- function, userdata, or thread
			result = result .. _tostring(v)
		end
		result = result..","
    end
    -- Remove leading commas from the result
    if result ~= "{" then
        result = result:sub(1, result:len()-1)
    end
    return result.."}"
end

-------------------------------------------------------------------------------
-- Converts a Lua value to a string
--
-- Converts Table fields in alphabetical order
-------------------------------------------------------------------------------
local function tostring(value)
	local str = ''

	if (type(value) ~= 'table') then
		if (type(value) == 'string') then
			str = string.format("%q", value)
		else
			str = _tostring(value)
		end
	else
    	str = table_to_string(value)
	end
	return str
end
logging.tostring = tostring

--[[
if _VERSION ~= 'Lua 5.2' then
	-- still create 'logging' global for Lua versions < 5.2
	_G.logging = logging
end
]]--
return logging
