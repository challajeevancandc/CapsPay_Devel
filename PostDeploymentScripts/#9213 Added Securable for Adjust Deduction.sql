IF NOT EXISTS (   SELECT 1
                  FROM   CapsPay.Sys_Security_Securable
                  WHERE  Securable_Name = 'InvoiceAdjustDeductions' )
BEGIN
    INSERT INTO CapsPay.Sys_Security_Securable ( Securable_Name,
                                                    Description,
                                                    Is_Deleted,
                                                    Update_Count,
                                                    Updated_On,
                                                    Updated_By )
    VALUES ( 'InvoiceAdjustDeductions',   -- Securable_Name - varchar(45)
                'Invoice Adjust Deductions', -- Description - varchar(255)
                0,                           -- Is_Deleted - bit
                0,                           -- Update_Count - int
                GETDATE(),                   -- Updated_On - datetime
                15201                        -- Updated_By - int
        );
END;