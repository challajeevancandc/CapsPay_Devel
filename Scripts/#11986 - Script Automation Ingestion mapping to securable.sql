IF NOT EXISTS (SELECT 1
               FROM   CapsPay.API_URLs
               WHERE  URl IN ('timecardController/getPayrollBatchUrl',
								'timecardController/automationIngestionReport'))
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
(   652,
	'timecardController/getPayrollBatchUrl',        -- URL - varchar(1000)
    'To Get Payroll Batch Pre-Signed URL',        -- Description - varchar(1500)
    0,      -- Is_Deleted - bit
    GETDATE(), -- Created_On - datetime
    10347,         -- Created_By - int
    GETDATE(), -- Updated_On - datetime
    10347          -- Updated_By - int
    ),
	(653,
	'timecardController/automationIngestionReport',        -- URL - varchar(1000)
    'To get Automation Ingestion Report',        -- Description - varchar(1500)
    0,      -- Is_Deleted - bit
    GETDATE(), -- Created_On - datetime
    10347,         -- Created_By - int
    GETDATE(), -- Updated_On - datetime
    10347          -- Updated_By - int
    )
SET IDENTITY_INSERT CapsPay.API_URLs OFF
END;

DECLARE @Sys_Security_Securable_Id INT = (SELECT TOP 1 Security_Securable_Id
                                          FROM   CapsPay.Sys_Security_Securable
                                          WHERE  Securable_Name = 'AutomationIngestion');

IF NOT EXISTS (SELECT 1
               FROM   CapsPay.Sys_Security_Securable_API_URL
               WHERE  API_URL_Id IN (652,653)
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
(   652,         -- API_URL_Id - int
    @Sys_Security_Securable_Id,         -- Sys_Security_Securable_Id - int
    0,      -- Is_Deleted - bit
    GETDATE(), -- Created_On - datetime
    15201,         -- Created_By - int
    GETDATE(), -- Updated_On - datetime
    10347          -- Updated_By - int
    ),
	(653,         -- API_URL_Id - int
    @Sys_Security_Securable_Id,         -- Sys_Security_Securable_Id - int
    0,      -- Is_Deleted - bit
    GETDATE(), -- Created_On - datetime
    15201,         -- Created_By - int
    GETDATE(), -- Updated_On - datetime
    15201          -- Updated_By - int
    )
END;