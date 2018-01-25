IF NOT EXISTS (SELECT * FROM master.dbo.syslogins WHERE loginname = N'CAPSOP\sjasthi')
CREATE LOGIN [CAPSOP\sjasthi] FROM WINDOWS
GO
CREATE USER [CAPSOP\sjasthi] FOR LOGIN [CAPSOP\sjasthi]
GO
