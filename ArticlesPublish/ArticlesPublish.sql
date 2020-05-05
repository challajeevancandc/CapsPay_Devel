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


EXEC sp_addarticle
@publication = N'CAPSPAYPUB',
@article =N'ArticlesPublish',
@source_object =N'ArticlesPublish',
@force_invalidate_snapshot=1

EXEC sp_refreshsubscriptions @publication = N'CAPSPAYPUB'

EXEC sp_startpublication_snapshot @publication = N'CAPSPAYPUB';
GO

EXEC sp_changepublication
@publication = N'CAPSPAYPUB',
@property = N'immediate_sync',
@value = 'TRUE'
GO

EXEC sp_changepublication
@publication = N'CAPSPAYPUB',
@property = N'allow_anonymous',
@value = 'TRUE'
GO