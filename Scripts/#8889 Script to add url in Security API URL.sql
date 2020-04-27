IF NOT EXISTS (SELECT 1
               FROM   CapsPay.API_URLs
               WHERE  URl = 'eorEmployeeController/checkDirectDepositBankAccountExistOrNot')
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
(   619,
	'eorEmployeeController/checkDirectDepositBankAccountExistOrNot',        -- URL - varchar(1000)
    'To Check Bank Account Exists',        -- Description - varchar(1500)
    0,      -- Is_Deleted - bit
    GETDATE(), -- Created_On - datetime
    15201,         -- Created_By - int
    GETDATE(), -- Updated_On - datetime
    15201          -- Updated_By - int
    )
SET IDENTITY_INSERT CapsPay.API_URLs OFF
END;

IF NOT EXISTS (SELECT 1
               FROM   CapsPay.Sys_Security_Securable_API_URL
               WHERE  API_URL_Id = 619)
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
(   619,         -- API_URL_Id - int
    111,         -- Sys_Security_Securable_Id - int
    0,      -- Is_Deleted - bit
    GETDATE(), -- Created_On - datetime
    15201,         -- Created_By - int
    GETDATE(), -- Updated_On - datetime
    15201          -- Updated_By - int
    ),
	(   619,         -- API_URL_Id - int
    113,         -- Sys_Security_Securable_Id - int
    0,      -- Is_Deleted - bit
    GETDATE(), -- Created_On - datetime
    15201,         -- Created_By - int
    GETDATE(), -- Updated_On - datetime
    15201          -- Updated_By - int
    )
END;