IF NOT EXISTS (SELECT * FROM master.dbo.syslogins WHERE loginname = N'intf_vi_upload')
CREATE LOGIN [intf_vi_upload] WITH PASSWORD = 'p@ssw0rd'
GO
CREATE USER [intf_vi_upload] FOR LOGIN [intf_vi_upload] WITH DEFAULT_SCHEMA=[CapsPay]
GO
