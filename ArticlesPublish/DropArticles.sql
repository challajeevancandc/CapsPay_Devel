EXEC sp_changepublication
@publication = N'CAPSPAYPUB',
@property = N'allow_anonymous',
@value = 'FALSE'
GO

EXEC sp_changepublication
@publication = N'CAPSPAYPUB',
@property = N'immediate_sync',
@value = 'FALSE'
GO