EXEC sp_changepublication
@publication = N'CAPSPAYPUB',
@property = N'allow_anonymous',
@value = 'FALSE'

EXEC sp_changepublication
@publication = N'CAPSPAYPUB',
@property = N'immediate_sync',
@value = 'FALSE'


EXEC sys.sp_addarticle @publication = N'CAPSPAYPUB', @article = N'Aa_Tank', @source_owner = N'CapsPay', @source_object=N'Aa_Tank'
--EXEC sys.sp_addarticle @publication = N'CAPSPAYPUB', @article = N'API_URLs', @source_owner = N'CapsPay', @source_object=N'API_URLs'
--EXEC sys.sp_addarticle @publication = N'CAPSPAYPUB', @article = N'Checkstub_Interval', @source_owner = N'CapsPay', @source_object=N'Checkstub_Interval'
--EXEC sys.sp_addarticle @publication = N'CAPSPAYPUB', @article = N'Schedule_Days', @source_owner = N'CapsPay', @source_object=N'Schedule_Days'
--EXEC sys.sp_addarticle @publication = N'CAPSPAYPUB', @article = N'Schedule_Interval_Mapping', @source_owner = N'CapsPay', @source_object=N'Schedule_Interval_Mapping'
--EXEC sys.sp_addarticle @publication = N'CAPSPAYPUB', @article = N'Schedule_Intervals', @source_owner = N'CapsPay', @source_object=N'Schedule_Intervals'
--EXEC sys.sp_addarticle @publication = N'CAPSPAYPUB', @article = N'Schedule_Jobs', @source_owner = N'CapsPay', @source_object=N'Schedule_Jobs'
--EXEC sys.sp_addarticle @publication = N'CAPSPAYPUB', @article = N'Sys_Security_Securable_API_URL', @source_owner = N'CapsPay', @source_object=N'Sys_Security_Securable_API_URL'

EXEC sp_refreshsubscriptions @publication = N'CAPSPAYPUB'

EXEC sp_startpublication_snapshot @publication = N'CAPSPAYPUB';


EXEC sp_changepublication
@publication = N'CAPSPAYPUB',
@property = N'immediate_sync',
@value = 'TRUE'


EXEC sp_changepublication
@publication = N'CAPSPAYPUB',
@property = N'allow_anonymous',
@value = 'TRUE'
