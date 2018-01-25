IF NOT EXISTS (SELECT * FROM master.dbo.syslogins WHERE loginname = N'CAPSOP\breddy')
CREATE LOGIN [CAPSOP\breddy] FROM WINDOWS
GO
CREATE USER [CAPSOP\breddy] FOR LOGIN [CAPSOP\breddy]
GO
