IF NOT EXISTS (SELECT 1
               FROM   CapsPay.API_URLs
               WHERE  URl IN ('workListController/getWorkListDetails',
								'workListController/updateWorkListDetailsInBatch',
								'workListController/getWorkListExportExcel',
								'batchController/getWorkListBatchComboList',
								'clientCoordinatorController/getClientCoordinatorComboWorkList'))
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
(   633,
	'workListController/getWorkListDetails',        -- URL - varchar(1000)
    'To fetch Work List Data',        -- Description - varchar(1500)
    0,      -- Is_Deleted - bit
    GETDATE(), -- Created_On - datetime
    15201,         -- Created_By - int
    GETDATE(), -- Updated_On - datetime
    15201          -- Updated_By - int
    ),
	(   634,
	'workListController/updateWorkListDetailsInBatch',        -- URL - varchar(1000)
    'To update work list data in batch',        -- Description - varchar(1500)
    0,      -- Is_Deleted - bit
    GETDATE(), -- Created_On - datetime
    15201,         -- Created_By - int
    GETDATE(), -- Updated_On - datetime
    15201          -- Updated_By - int
    ),
	(   635,
	'workListController/getWorkListExportExcel',        -- URL - varchar(1000)
    'To export work list data in excel',        -- Description - varchar(1500)
    0,      -- Is_Deleted - bit
    GETDATE(), -- Created_On - datetime
    15201,         -- Created_By - int
    GETDATE(), -- Updated_On - datetime
    15201          -- Updated_By - int
    ),
	(   636,
	'batchController/getWorkListBatchComboList',        -- URL - varchar(1000)
    'To fetch all opened batches',        -- Description - varchar(1500)
    0,      -- Is_Deleted - bit
    GETDATE(), -- Created_On - datetime
    15201,         -- Created_By - int
    GETDATE(), -- Updated_On - datetime
    15201          -- Updated_By - int
    ),
	(   637,
	'clientCoordinatorController/getClientCoordinatorComboWorkList',        -- URL - varchar(1000)
    'To fetch client coordinators list',        -- Description - varchar(1500)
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
               WHERE  API_URL_Id IN (633,634,635,636,637)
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
(   633,         -- API_URL_Id - int
    @Sys_Security_Securable_Id,         -- Sys_Security_Securable_Id - int
    0,      -- Is_Deleted - bit
    GETDATE(), -- Created_On - datetime
    15201,         -- Created_By - int
    GETDATE(), -- Updated_On - datetime
    15201          -- Updated_By - int
    ),
	(   634,         -- API_URL_Id - int
    @Sys_Security_Securable_Id,         -- Sys_Security_Securable_Id - int
    0,      -- Is_Deleted - bit
    GETDATE(), -- Created_On - datetime
    15201,         -- Created_By - int
    GETDATE(), -- Updated_On - datetime
    15201          -- Updated_By - int
    ),
	(   635,         -- API_URL_Id - int
    @Sys_Security_Securable_Id,         -- Sys_Security_Securable_Id - int
    0,      -- Is_Deleted - bit
    GETDATE(), -- Created_On - datetime
    15201,         -- Created_By - int
    GETDATE(), -- Updated_On - datetime
    15201          -- Updated_By - int
    ),
	(   636,         -- API_URL_Id - int
    @Sys_Security_Securable_Id,         -- Sys_Security_Securable_Id - int
    0,      -- Is_Deleted - bit
    GETDATE(), -- Created_On - datetime
    15201,         -- Created_By - int
    GETDATE(), -- Updated_On - datetime
    15201          -- Updated_By - int
    ),
	(   637,         -- API_URL_Id - int
    @Sys_Security_Securable_Id,         -- Sys_Security_Securable_Id - int
    0,      -- Is_Deleted - bit
    GETDATE(), -- Created_On - datetime
    15201,         -- Created_By - int
    GETDATE(), -- Updated_On - datetime
    15201          -- Updated_By - int
    ),
	(   60,         -- API_URL_Id - int
    @Sys_Security_Securable_Id,         -- Sys_Security_Securable_Id - int
    0,      -- Is_Deleted - bit
    GETDATE(), -- Created_On - datetime
    15201,         -- Created_By - int
    GETDATE(), -- Updated_On - datetime
    15201          -- Updated_By - int
    ),
	(   317,         -- API_URL_Id - int
    @Sys_Security_Securable_Id,         -- Sys_Security_Securable_Id - int
    0,      -- Is_Deleted - bit
    GETDATE(), -- Created_On - datetime
    15201,         -- Created_By - int
    GETDATE(), -- Updated_On - datetime
    15201          -- Updated_By - int
    ),
	(   496,         -- API_URL_Id - int
    @Sys_Security_Securable_Id,         -- Sys_Security_Securable_Id - int
    0,      -- Is_Deleted - bit
    GETDATE(), -- Created_On - datetime
    15201,         -- Created_By - int
    GETDATE(), -- Updated_On - datetime
    15201          -- Updated_By - int
    ),
	(   546,         -- API_URL_Id - int
    @Sys_Security_Securable_Id,         -- Sys_Security_Securable_Id - int
    0,      -- Is_Deleted - bit
    GETDATE(), -- Created_On - datetime
    15201,         -- Created_By - int
    GETDATE(), -- Updated_On - datetime
    15201          -- Updated_By - int
    )
END;