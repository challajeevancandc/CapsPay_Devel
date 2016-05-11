IF NOT EXISTS (SELECT * FROM master.dbo.syslogins WHERE loginname = N'CAPSOP\pmaharatha')
CREATE LOGIN [CAPSOP\pmaharatha] FROM WINDOWS
GO
CREATE USER [CAPSOP\pmaharatha] FOR LOGIN [CAPSOP\pmaharatha]
GO
