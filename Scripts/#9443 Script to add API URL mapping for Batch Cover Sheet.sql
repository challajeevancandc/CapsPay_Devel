IF NOT EXISTS (SELECT 1
               FROM   CapsPay.Sys_Security_Securable 
               WHERE  Securable_Name = 'BatchCoverSheet')
BEGIN
INSERT INTO CapsPay.Sys_Security_Securable ( Securable_Name,
                                             Description,
                                             Is_Deleted,
                                             Update_Count,
                                             Updated_On,
                                             Updated_By )
VALUES ( 'BatchCoverSheet',        -- Securable_Name - varchar(45)
         'Batch Cover Sheet',        -- Description - varchar(255)
         0,      -- Is_Deleted - bit
         0,         -- Update_Count - int
         GETDATE(), -- Updated_On - datetime
         0          -- Updated_By - int
    )
END;

IF NOT EXISTS (SELECT 1
               FROM   CapsPay.API_URLs
               WHERE  URl IN ('workListController/getBatchCoverSheetDataByBatchId',
							  'workListController/updateBatchCoverSheetDetails',
							  'submitReportController/batchCoverSheetReport'))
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
(   643,
	'workListController/getBatchCoverSheetDataByBatchId',        -- URL - varchar(1000)
    'To fetch batch cover sheet data',        -- Description - varchar(1500)
    0,      -- Is_Deleted - bit
    GETDATE(), -- Created_On - datetime
    15201,         -- Created_By - int
    GETDATE(), -- Updated_On - datetime
    15201          -- Updated_By - int
    ),
	(   644,
	'workListController/updateBatchCoverSheetDetails',        -- URL - varchar(1000)
    'To Update batch cover sheet data',        -- Description - varchar(1500)
    0,      -- Is_Deleted - bit
    GETDATE(), -- Created_On - datetime
    15201,         -- Created_By - int
    GETDATE(), -- Updated_On - datetime
    15201          -- Updated_By - int
    ),
	(   645,
	'submitReportController/batchCoverSheetReport',        -- URL - varchar(1000)
    'To generate batch cover sheet report',        -- Description - varchar(1500)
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
                                          WHERE  Securable_Name = 'BatchCoverSheet');

IF NOT EXISTS (SELECT 1
               FROM   CapsPay.Sys_Security_Securable_API_URL
               WHERE  API_URL_Id IN (643,644,645)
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
(   643,         -- API_URL_Id - int
    @Sys_Security_Securable_Id,         -- Sys_Security_Securable_Id - int
    0,      -- Is_Deleted - bit
    GETDATE(), -- Created_On - datetime
    15201,         -- Created_By - int
    GETDATE(), -- Updated_On - datetime
    15201          -- Updated_By - int
    ),
	(   644,         -- API_URL_Id - int
    @Sys_Security_Securable_Id,         -- Sys_Security_Securable_Id - int
    0,      -- Is_Deleted - bit
    GETDATE(), -- Created_On - datetime
    15201,         -- Created_By - int
    GETDATE(), -- Updated_On - datetime
    15201          -- Updated_By - int
    ),
	(   645,         -- API_URL_Id - int
    @Sys_Security_Securable_Id,         -- Sys_Security_Securable_Id - int
    0,      -- Is_Deleted - bit
    GETDATE(), -- Created_On - datetime
    15201,         -- Created_By - int
    GETDATE(), -- Updated_On - datetime
    15201          -- Updated_By - int
    )
END;