IF NOT EXISTS (SELECT * FROM master.dbo.syslogins WHERE loginname = N'CAPSOP\olozano')
CREATE LOGIN [CAPSOP\olozano] FROM WINDOWS
GO
CREATE USER [CAPSOP\olozano] FOR LOGIN [CAPSOP\olozano]
GO
