IF NOT EXISTS (SELECT * FROM master.dbo.syslogins WHERE loginname = N'CAPSOP\mramini')
CREATE LOGIN [CAPSOP\mramini] FROM WINDOWS
GO
CREATE USER [CAPSOP\mramini] FOR LOGIN [CAPSOP\mramini]
GO
