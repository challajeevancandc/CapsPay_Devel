CREATE ROLE [db_executor]
AUTHORIZATION [dbo]
GO
EXEC sp_addrolemember N'db_executor', N'CAPSOP\bpatil'
GO
EXEC sp_addrolemember N'db_executor', N'CAPSOP\ContinuaUser'
GO
EXEC sp_addrolemember N'db_executor', N'CAPSOP\dbilka'
GO
EXEC sp_addrolemember N'db_executor', N'CAPSOP\dlee'
GO
EXEC sp_addrolemember N'db_executor', N'CAPSOP\pmaharatha'
GO
EXEC sp_addrolemember N'db_executor', N'CAPSOP\sasealu'
GO
