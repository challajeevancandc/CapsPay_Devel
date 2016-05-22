IF NOT EXISTS (SELECT * FROM master.dbo.syslogins WHERE loginname = N'CAPSOP\ContinuaUser')
CREATE LOGIN [CAPSOP\ContinuaUser] FROM WINDOWS
GO
CREATE USER [CAPSOP\ContinuaUser] FOR LOGIN [CAPSOP\ContinuaUser]
GO
