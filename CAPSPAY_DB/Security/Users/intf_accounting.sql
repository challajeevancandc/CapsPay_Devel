IF NOT EXISTS (SELECT * FROM master.dbo.syslogins WHERE loginname = N'intf_accounting')
CREATE LOGIN [intf_accounting] WITH PASSWORD = 'p@ssw0rd'
GO
CREATE USER [intf_accounting] FOR LOGIN [intf_accounting] WITH DEFAULT_SCHEMA=[CapsPay]
GO
