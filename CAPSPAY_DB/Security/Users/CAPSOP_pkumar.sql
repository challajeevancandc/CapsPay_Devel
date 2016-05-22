IF NOT EXISTS (SELECT * FROM master.dbo.syslogins WHERE loginname = N'CAPSOP\pkumar')
CREATE LOGIN [CAPSOP\pkumar] FROM WINDOWS
GO
CREATE USER [CAPSOP\pkumar] FOR LOGIN [CAPSOP\pkumar]
GO
