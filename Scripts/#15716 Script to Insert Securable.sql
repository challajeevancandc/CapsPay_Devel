IF NOT EXISTS
(
    SELECT 1
    FROM CapsPay.Sys_Security_Securable
    WHERE Securable_Name = 'EorEmployeeDirectDeposit'
          AND Is_Deleted = 0
)
BEGIN
    INSERT INTO CapsPay.Sys_Security_Securable
    (
        Securable_Name,
        Description,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By
    )
    VALUES
    (   'EorEmployeeDirectDeposit',                          -- Securable_Name - varchar(45)
        'Securable to Add/Update Duplicate Direct Deposits', -- Description - varchar(255)
        0,                                                   -- Is_Deleted - bit
        0,                                                   -- Update_Count - int
        GETDATE(),                                           -- Updated_On - datetime
        10347                                                -- Updated_By - int
        );
END;
 ELSE
 BEGIN
 SELECT 'Already Exists'
 END 






