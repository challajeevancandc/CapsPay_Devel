IF NOT EXISTS (SELECT * FROM master.dbo.syslogins WHERE loginname = N'CAPSOP\apuppala')
CREATE LOGIN [CAPSOP\apuppala] FROM WINDOWS
GO
CREATE USER [CAPSOP\apuppala] FOR LOGIN [CAPSOP\apuppala]
GO
