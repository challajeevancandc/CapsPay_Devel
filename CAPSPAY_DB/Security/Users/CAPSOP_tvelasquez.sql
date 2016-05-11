IF NOT EXISTS (SELECT * FROM master.dbo.syslogins WHERE loginname = N'CAPSOP\tvelasquez')
CREATE LOGIN [CAPSOP\tvelasquez] FROM WINDOWS
GO
CREATE USER [CAPSOP\tvelasquez] FOR LOGIN [CAPSOP\tvelasquez]
GO
