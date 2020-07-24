 exec sp_changepublication
 @publication = N'capspaypub',
 @property = N'allow_anonymous',
 @value = 'false'

 EXEC sp_changepublication
 @publication = N'CAPSPAYPUB',
 @property = N'immediate_sync',
 @value = 'FALSE'


-- --EXEC sys.sp_addarticle @publication = N'CAPSPAYPUB', @article = N'API_URLs', @source_owner = N'CapsPay', @source_object=N'API_URLs'
-- --EXEC sys.sp_addarticle @publication = N'CAPSPAYPUB', @article = N'Checkstub_Interval', @source_owner = N'CapsPay', @source_object=N'Checkstub_Interval'
-- --EXEC sys.sp_addarticle @publication = N'CAPSPAYPUB', @article = N'Schedule_Days', @source_owner = N'CapsPay', @source_object=N'Schedule_Days'
-- --EXEC sys.sp_addarticle @publication = N'CAPSPAYPUB', @article = N'Schedule_Interval_Mapping', @source_owner = N'CapsPay', @source_object=N'Schedule_Interval_Mapping'
-- --EXEC sys.sp_addarticle @publication = N'CAPSPAYPUB', @article = N'Schedule_Intervals', @source_owner = N'CapsPay', @source_object=N'Schedule_Intervals'
-- --EXEC sys.sp_addarticle @publication = N'CAPSPAYPUB', @article = N'Schedule_Jobs', @source_owner = N'CapsPay', @source_object=N'Schedule_Jobs'
-- --EXEC sys.sp_addarticle @publication = N'CAPSPAYPUB', @article = N'Sys_Security_Securable_API_URL', @source_owner = N'CapsPay', @source_object=N'Sys_Security_Securable_API_URL'
-- -- EXEC sys.sp_addarticle @publication = N'CAPSPAYPUB', @article = N'Ps_Payment_Status', @source_owner = N'CapsPay', @source_object=N'Ps_Payment_Status'
 EXEC sys.sp_addarticle @publication = N'CAPSPAYPUB', @article = N'Schedule_Error_Log', @source_owner = N'CapsPay', @source_object=N'Schedule_Error_Log'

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
