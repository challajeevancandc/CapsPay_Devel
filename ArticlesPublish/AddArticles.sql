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

-- --drop commands
-- EXEC sp_dropsubscription @publication=N'CAPSPAYPUB', @article=N'ArticlesPublish', @subscriber=N'all'

--add commands
--DECLARE @artid INT;
EXEC sys.sp_addarticle 
@publication = N'CAPSPAYPUB',                  -- sysname
@article = N'Aa_Tank',                      -- sysname
@source_table = N'Aa_Tank',                  -- nvarchar(386)
--@destination_table = NULL,            -- sysname
--@vertical_partition = N'',            -- nchar(5)
--@type = NULL,                         -- sysname
--@filter = N'',                        -- nvarchar(386)
--@sync_object = N'',                   -- nvarchar(386)
--@ins_cmd = N'',                       -- nvarchar(255)
--@del_cmd = N'',                       -- nvarchar(255)
--@upd_cmd = N'',                       -- nvarchar(255)
--@creation_script = N'',               -- nvarchar(255)
--@description = N'',                   -- nvarchar(255)
--@pre_creation_cmd = N'',              -- nvarchar(10)
--@filter_clause = N'',                 -- nvarchar(max)
--@schema_option = NULL,                -- varbinary(8)
--@destination_owner = NULL,            -- sysname
--@status = 0,                          -- tinyint
@source_owner = N'CapsPay'--,                 -- sysname
--@sync_object_owner = NULL,            -- sysname
--@filter_owner = NULL,                 -- sysname
--@source_object = NULL,                -- sysname
--@artid = @artid OUTPUT,               -- int
--@auto_identity_range = N'',           -- nvarchar(5)
--@pub_identity_range = 0,              -- bigint
--@identity_range = 0,                  -- bigint
--@threshold = 0,                       -- int
--@force_invalidate_snapshot = NULL,    -- bit
--@use_default_datatypes = NULL,        -- bit
--@identityrangemanagementoption = N'', -- nvarchar(10)
--@publisher = NULL,                    -- sysname
--@fire_triggers_on_snapshot = N''      -- nvarchar(5)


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