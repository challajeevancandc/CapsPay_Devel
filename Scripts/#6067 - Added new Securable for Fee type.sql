IF NOT EXISTS (SELECT 1
               FROM   CapsPay.Sys_Security_Securable
               WHERE  securable_name = 'CfFeeType_Credit_Debit_Acct')
  BEGIN
      INSERT INTO CapsPay.Sys_Security_Securable
                  (securable_name,
                   description,
                   is_deleted,
                   update_count,
                   updated_on,
                   updated_by)
      VALUES      ( 'CfFeeType_Credit_Debit_Acct',-- Securable_Name - varchar(45)
                    'CfFeeType_Credit_Debit_Acct',-- Description - varchar(255)
                    0,-- Is_Deleted - bit
                    0,-- Update_Count - int
                    GETDATE(),-- Updated_On - datetime
                    15201 -- Updated_By - int
      );
  END; 
