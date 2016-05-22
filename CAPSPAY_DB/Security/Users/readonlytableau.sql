IF NOT EXISTS (SELECT * FROM master.dbo.syslogins WHERE loginname = N'readonlytableau')
CREATE LOGIN [readonlytableau] WITH PASSWORD = 'p@ssw0rd'
GO
CREATE USER [readonlytableau] FOR LOGIN [readonlytableau]
GO
