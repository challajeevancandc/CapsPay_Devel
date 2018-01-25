IF NOT EXISTS (SELECT * FROM master.dbo.syslogins WHERE loginname = N'CAPSOP\ddevarampally')
CREATE LOGIN [CAPSOP\ddevarampally] FROM WINDOWS
GO
CREATE USER [CAPSOP\ddevarampally] FOR LOGIN [CAPSOP\ddevarampally]
GO
