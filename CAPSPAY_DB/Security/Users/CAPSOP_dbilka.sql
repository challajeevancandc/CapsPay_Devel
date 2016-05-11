IF NOT EXISTS (SELECT * FROM master.dbo.syslogins WHERE loginname = N'CAPSOP\dbilka')
CREATE LOGIN [CAPSOP\dbilka] FROM WINDOWS
GO
CREATE USER [CAPSOP\dbilka] FOR LOGIN [CAPSOP\dbilka]
GO
