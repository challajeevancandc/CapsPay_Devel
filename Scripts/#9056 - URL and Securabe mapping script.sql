
SET IDENTITY_INSERT [CapsPay].[API_URLs] ON 
GO

IF NOT EXISTS (SELECT 1
               FROM   [CapsPay].[Api_Urls]
               WHERE  URL IN ('fmsController/saveEorEmployeeDraftData'))
BEGIN
INSERT INTO [CapsPay].[API_URLs]
           ([Api_Url_Id]
		   ,[URL]
           ,[Description]
           ,[Is_Deleted]
           ,[Created_On]
           ,[Created_By]
           ,[Updated_On]
           ,[Updated_By])
     VALUES
           (629
		   ,'fmsController/saveEorEmployeeDraftData'
           ,'Save Eor Employee Draft Data'
           ,0
           ,GETDATE()
           ,27169
           ,GETDATE()
           ,27169)
END;
GO


IF NOT EXISTS (SELECT 1
               FROM   [CapsPay].[Api_Urls]
               WHERE  URL IN ('projectAccruedController/exportProjectAccruedData'))
BEGIN
INSERT INTO [CapsPay].[API_URLs]
           ([Api_Url_Id]
		   ,[URL]
           ,[Description]
           ,[Is_Deleted]
           ,[Created_On]
           ,[Created_By]
           ,[Updated_On]
           ,[Updated_By])
     VALUES
           (621
		   ,'projectAccruedController/exportProjectAccruedData'
           ,'Export Project Accrued Data'
           ,0
           ,GETDATE()
           ,27169
           ,GETDATE()
           ,27169)
END;
GO

SET IDENTITY_INSERT [CapsPay].[API_URLs] OFF 
GO
IF NOT EXISTS (SELECT 1
               FROM   CapsPay.Sys_Security_Securable_API_URL
               WHERE  API_URL_Id = 621)
BEGIN

INSERT INTO CapsPay.Sys_Security_Securable_API_URL
(
    API_URL_Id,
    Sys_Security_Securable_Id,
    Is_Deleted,
    Created_On,
    Created_By,
    Updated_On,
    Updated_By
)
VALUES
( 621,         -- API_URL_Id - int
    85,         -- Sys_Security_Securable_Id - int
    0,      -- Is_Deleted - bit
    GETDATE(), -- Created_On - datetime
    27169,         -- Created_By - int
    GETDATE(), -- Updated_On - datetime
    27169          -- Updated_By - int
    ),
	( 621,         -- API_URL_Id - int
    95,         -- Sys_Security_Securable_Id - int
    0,      -- Is_Deleted - bit
    GETDATE(), -- Created_On - datetime
    27169,         -- Created_By - int
    GETDATE(), -- Updated_On - datetime
    27169          -- Updated_By - int
    )
END;