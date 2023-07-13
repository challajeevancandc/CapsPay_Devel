--[[

	Symmetry Tax Engine
	
	Base script - everything starts here!
	This script should provide enough context so the remaining scripts may be loaded from the database
	Copyright (C) 2005-2020, Symmetry Software
	
	STE_VERSION "1.0.0.2"
]]

luasql = require "luasql.sqlite"
logging = require "logging.stefile"
base64 = require "lbase64"
md5 = require "lmd5"
rex = require "lrex"
lfs = require "lfs"

gLogger = logging.stefile( STE_LOG_FILE_DIRECTORY .. "ste", "%Y-%m-%d")

gLogger:setLevel (STE_LOGGING_LEVEL)

function ste_log_error( err, severe, msg )
	if severe then
		gLogger:fatal(tostring(err) .. "|" .. msg)
	else
		gLogger:info(msg)
	end
end

gEnvSQL = assert (luasql.sqlite())
gConSQL = assert ( gEnvSQL:connect(STE_DB_PATH,30000) )

function load_lua_module( module_name )
	local cursor = assert (gConSQL:execute("SELECT code from lua_modules where name = '" .. module_name .. "'") )
	local row = cursor:fetch ({}, "a")
	cursor:close();
	if row then
		local script
		if STE_DB_BASE64 == true then
			script = base64.decode(row.code)
		else
			script = row.code
		end
		local ff = assert(load(script))
	  	local module = ff()
	  	return module
	end
	return nil
end

local functionCache = {}
local chman
--setmetatable(functionCache, {__mode = "kv"})  -- make values weak

function loadTaxID( taxID )
	local key = taxID .. g_payroll_run_parms.PayDate
	if functionCache[key] then return functionCache[key]
	else
		local cursor = assert (gConSQL:execute("SELECT taxCode from tax_code where taxID = '" .. taxID .. "' AND '" .. g_payroll_run_parms.PayDate .. "' >= tax_code.taxEffectiveDate ORDER BY tax_code.taxEffectiveDate DESC LIMIT 1") )
		local row = cursor:fetch ({}, "a")
		if row then
		  if ( row.taxCode ~= nil) then
		  	local script = ""
		  	if STE_DB_BASE64 == true then
		  		script = base64.decode(row.taxCode)
		  	else
		  		script = row.taxCode
		  	end
			assert(load(script))()
			functionCache[key] = _G[ taxID ]
		  else
			gLogger:error("30|" .. tostring(taxID))
		  end
		else
			gLogger:error("30|" .. tostring(taxID))
		end
		cursor:close();
	end
	return functionCache[key]
end

-- Used to retrieve Lua functions stored in tax_locals
function loadTaxLocalsID( taxID )
	local retf = nil
	local key = taxID .. g_payroll_run_parms.PayDate
	if functionCache[key] then return functionCache[key]
	else
		local cursor = assert (gConSQL:execute("SELECT lua from tax_locals where uTaxID = '" .. taxID .. "' AND '" .. g_payroll_run_parms.PayDate .. "' >= tax_locals.taxEffectiveDate ORDER BY tax_locals.taxEffectiveDate DESC LIMIT 1") )
		local row = cursor:fetch ({}, "a")
		if row then
		  if ( row.lua ~= nil) then  -- no error logging necessary if nil since most tax_locals record will not have a lua function
		  	local script = ""
		  	if STE_DB_BASE64 == true then
		  		script = base64.decode(row.lua)
		  	else
		  		script = row.lua
		  	end
			retf = assert(load(script))()
			functionCache[key] = retf
		  end
		else
			gLogger:error("30|" .. tostring(taxID))
		end
		cursor:close();
	end
	return functionCache[key]
end

local cursor = assert (gConSQL:execute( "SELECT * from scripts order by load_order" ))
local row = cursor:fetch ({}, "a")
while(row) do
	if ( row.script_code ~= nil) then
		local script = ""
		if STE_DB_BASE64 == true then
			script = base64.decode(row.script_code)
		else
			script = row.script_code
		end
		local s = assert(load(script))()
		if row.script_name == "cacheManager" then chman = s end
	end
	row = cursor:fetch (row, "a")
end
cursor:close()

local functionCacheMan = {}
--setmetatable(functionCacheMan, {__mode = "kv"})  -- make values weak
local cacheMan = chman.newCacheManager()

function loadTaxIDMan( taxID )
	local retf
	local key = taxID .. g_payroll_run_parms.PayDate
	if functionCacheMan[key] then return functionCacheMan[key]
	else
		cursor = assert (gConSQL:execute("SELECT taxCode from tax_code where taxID = '" .. taxID .. "' AND '" .. g_payroll_run_parms.PayDate .. "' >= tax_code.taxEffectiveDate ORDER BY tax_code.taxEffectiveDate DESC LIMIT 1") )
		local row = cursor:fetch ({}, "a")
		if row then
		  if ( row.taxCode ~= nil) then
		  	local script = ""
		  	if STE_DB_BASE64 == true then
		  		script = base64.decode(row.taxCode)
		  	else
		  		script = row.taxCode
		  	end
			retf = assert(load(script))()
			cacheMan.addFunction(retf)
			functionCacheMan[key] = retf
		  end
		end
		cursor:close();
	end
	return functionCacheMan[key]
end
