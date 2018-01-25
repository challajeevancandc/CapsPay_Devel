IF NOT EXISTS (SELECT * FROM master.dbo.syslogins WHERE loginname = N'CAPSOP\nextgenwebclient')
CREATE LOGIN [CAPSOP\nextgenwebclient] FROM WINDOWS
GO
CREATE USER [CAPSOP\NextGenWebClient] FOR LOGIN [CAPSOP\nextgenwebclient]
GO
