IF NOT EXISTS (SELECT 1
               FROM   CapsPay.Sys_Security_Securable
               WHERE  securable_name = 'PrDeductionType_W2_Code'
                      AND is_deleted = 0)
  BEGIN
      INSERT INTO CapsPay.Sys_Security_Securable
                  (securable_name,
                   description,
                   is_deleted,
                   update_count,
                   updated_on,
                   updated_by)
      VALUES      ( 'PrDeductionType_W2_Code',-- Securable_Name - varchar(45)
                    'W2 Code in deduction type screen',-- Description - varchar(255)
                    0,-- Is_Deleted - bit
                    0,-- Update_Count - int
                    GETDATE(),-- Updated_On - datetime
                    27169 -- Updated_By - int
      )
  END 