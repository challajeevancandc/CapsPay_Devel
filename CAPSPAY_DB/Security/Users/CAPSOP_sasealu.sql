IF NOT EXISTS (SELECT * FROM master.dbo.syslogins WHERE loginname = N'CAPSOP\sasealu')
CREATE LOGIN [CAPSOP\sasealu] FROM WINDOWS
GO
CREATE USER [CAPSOP\sasealu] FOR LOGIN [CAPSOP\sasealu]
GO
