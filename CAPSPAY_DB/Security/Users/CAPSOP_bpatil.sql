IF NOT EXISTS (SELECT * FROM master.dbo.syslogins WHERE loginname = N'CAPSOP\bpatil')
CREATE LOGIN [CAPSOP\bpatil] FROM WINDOWS
GO
CREATE USER [CAPSOP\bpatil] FOR LOGIN [CAPSOP\bpatil]
GO
