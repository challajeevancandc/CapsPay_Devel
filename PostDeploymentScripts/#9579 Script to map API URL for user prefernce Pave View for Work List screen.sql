IF NOT EXISTS (SELECT 1
               FROM   CapsPay.API_URLs
               WHERE  URl IN ('userPreferencePageViewController/getUserPreferenceGridColumnsView',
								'userPreferencePageViewController/saveUserPreferenceGridColumnsView',
								'userPreferencePageViewController/deleteUserPreferenceGridColumnsView'))
BEGIN
SET IDENTITY_INSERT CapsPay.API_URLs ON 
INSERT INTO CapsPay.API_URLs
(
	API_URL_Id,
    URL,
    Description,
    Is_Deleted,
    Created_On,
    Created_By,
    Updated_On,
    Updated_By
)
VALUES
(   639,
	'userPreferencePageViewController/getUserPreferenceGridColumnsView',        -- URL - varchar(1000)
    'To fetch User Preference Page View Data',        -- Description - varchar(1500)
    0,      -- Is_Deleted - bit
    GETDATE(), -- Created_On - datetime
    15201,         -- Created_By - int
    GETDATE(), -- Updated_On - datetime
    15201          -- Updated_By - int
    ),
	(   640,
	'userPreferencePageViewController/saveUserPreferenceGridColumnsView',        -- URL - varchar(1000)
    'To save User Preference Page View',        -- Description - varchar(1500)
    0,      -- Is_Deleted - bit
    GETDATE(), -- Created_On - datetime
    15201,         -- Created_By - int
    GETDATE(), -- Updated_On - datetime
    15201          -- Updated_By - int
    ),
	(   641,
	'userPreferencePageViewController/deleteUserPreferenceGridColumnsView',        -- URL - varchar(1000)
    'To delete User Preference Page View',        -- Description - varchar(1500)
    0,      -- Is_Deleted - bit
    GETDATE(), -- Created_On - datetime
    15201,         -- Created_By - int
    GETDATE(), -- Updated_On - datetime
    15201          -- Updated_By - int
    )
SET IDENTITY_INSERT CapsPay.API_URLs OFF
END;

DECLARE @Sys_Security_Securable_Id INT = (SELECT TOP 1 Security_Securable_Id
                                          FROM   CapsPay.Sys_Security_Securable
                                          WHERE  Securable_Name = 'WorkList');

IF NOT EXISTS (SELECT 1
               FROM   CapsPay.Sys_Security_Securable_API_URL
               WHERE  API_URL_Id IN (639,640,641)
					  AND Sys_Security_Securable_Id = @Sys_Security_Securable_Id)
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
(   639,         -- API_URL_Id - int
    @Sys_Security_Securable_Id,         -- Sys_Security_Securable_Id - int
    0,      -- Is_Deleted - bit
    GETDATE(), -- Created_On - datetime
    15201,         -- Created_By - int
    GETDATE(), -- Updated_On - datetime
    15201          -- Updated_By - int
    ),
	(   640,         -- API_URL_Id - int
    @Sys_Security_Securable_Id,         -- Sys_Security_Securable_Id - int
    0,      -- Is_Deleted - bit
    GETDATE(), -- Created_On - datetime
    15201,         -- Created_By - int
    GETDATE(), -- Updated_On - datetime
    15201          -- Updated_By - int
    ),
	(   641,         -- API_URL_Id - int
    @Sys_Security_Securable_Id,         -- Sys_Security_Securable_Id - int
    0,      -- Is_Deleted - bit
    GETDATE(), -- Created_On - datetime
    15201,         -- Created_By - int
    GETDATE(), -- Updated_On - datetime
    15201          -- Updated_By - int
    )
END;