IF NOT EXISTS (SELECT 1
               FROM   CapsPay.API_URLs
               WHERE  URl IN ('messageQueueController/purgeAll'))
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
(   646,
	'messageQueueController/purgeAll',        -- URL - varchar(1000)
    'To purge all queues Data',        -- Description - varchar(1500)
    0,      -- Is_Deleted - bit
    GETDATE(), -- Created_On - datetime
    27169,         -- Created_By - int
    GETDATE(), -- Updated_On - datetime
    27169          -- Updated_By - int
    )
SET IDENTITY_INSERT CapsPay.API_URLs OFF
END;
