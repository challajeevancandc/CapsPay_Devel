IF NOT EXISTS (SELECT 1
               FROM   CapsPay.Sys_Security_Securable
               WHERE  securable_name = 'CfFeeGroup')
  BEGIN
      INSERT INTO CapsPay.Sys_Security_Securable
                  (securable_name,
                   description,
                   is_deleted,
                   update_count,
                   updated_on,
                   updated_by)
      VALUES      ( 'CfFeeGroup',-- Securable_Name - varchar(45)
                    'Fee Group',-- Description - varchar(255)
                    0,-- Is_Deleted - bit
                    0,-- Update_Count - int
                    GETDATE(),-- Updated_On - datetime
                    10347 -- Updated_By - int
      );
  END;


IF NOT EXISTS (SELECT 1
               FROM   CapsPay.Sys_Security_Securable
               WHERE  securable_name = 'CfFeeGroup_RO')
  BEGIN
      INSERT INTO CapsPay.Sys_Security_Securable
                  (securable_name,
                   description,
                   is_deleted,
                   update_count,
                   updated_on,
                   updated_by)
      VALUES      ( 'CfFeeGroup_RO',-- Securable_Name - varchar(45)
                    'Fee Group **READ ONLY**',-- Description - varchar(255)
                    0,-- Is_Deleted - bit
                    0,-- Update_Count - int
                    GETDATE(),-- Updated_On - datetime
                    10347 -- Updated_By - int
      );
  END;
