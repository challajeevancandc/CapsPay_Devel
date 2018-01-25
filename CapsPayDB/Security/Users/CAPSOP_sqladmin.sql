IF NOT EXISTS (SELECT * FROM master.dbo.syslogins WHERE loginname = N'CAPSOP\sqladmin')
CREATE LOGIN [CAPSOP\sqladmin] FROM WINDOWS
GO
CREATE USER [CAPSOP\sqladmin] FOR LOGIN [CAPSOP\sqladmin]
GO
