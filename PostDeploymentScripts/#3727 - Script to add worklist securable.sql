IF NOT EXISTS (   SELECT 1
                  FROM   CapsPay.Sys_Security_Securable
                  WHERE  Securable_Name = 'WorkList' )
BEGIN
    INSERT INTO CapsPay.Sys_Security_Securable ( Securable_Name,
                                                    Description,
                                                    Is_Deleted,
                                                    Update_Count,
                                                    Updated_On,
                                                    Updated_By )
    VALUES ( 'WorkList',  -- Securable_Name - varchar(45)
             'Work List', -- Description - varchar(255)
             0,           -- Is_Deleted - bit
             0,           -- Update_Count - int
             GETDATE(),   -- Updated_On - datetime
             15201        -- Updated_By - int
    );
END;