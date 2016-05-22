IF NOT EXISTS (SELECT * FROM master.dbo.syslogins WHERE loginname = N'CAPSOP\tkarri')
CREATE LOGIN [CAPSOP\tkarri] FROM WINDOWS
GO
CREATE USER [CAPSOP\tkarri] FOR LOGIN [CAPSOP\tkarri]
GO
