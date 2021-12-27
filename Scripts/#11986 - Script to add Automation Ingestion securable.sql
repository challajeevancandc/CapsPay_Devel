IF NOT EXISTS (   SELECT 1
                  FROM   CapsPay.Sys_Security_Securable
                  WHERE  Securable_Name = 'AutomationIngestion' )
BEGIN
    INSERT INTO CapsPay.Sys_Security_Securable ( Securable_Name,
                                                    Description,
                                                    Is_Deleted,
                                                    Update_Count,
                                                    Updated_On,
                                                    Updated_By )
    VALUES ( 'AutomationIngestion',  -- Securable_Name - varchar(45)
             'Automation Ingestion', -- Description - varchar(255)
             0,           -- Is_Deleted - bit
             0,           -- Update_Count - int
             GETDATE(),   -- Updated_On - datetime
             10347        -- Updated_By - int
    );
END;