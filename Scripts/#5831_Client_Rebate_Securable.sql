IF NOT EXISTS (SELECT 1
               FROM   CapsPay.Sys_Security_Securable
               WHERE  securable_name = 'ClClientRebates'
                      AND is_deleted = 0)
  BEGIN
      INSERT INTO CapsPay.Sys_Security_Securable
                  (securable_name,
                   description,
                   is_deleted,
                   update_count,
                   updated_on,
                   updated_by)
      VALUES      ( 'ClClientRebates',-- Securable_Name - varchar(45)
                    'ClientRebates **WRITE**',-- Description - varchar(255)
                    0,-- Is_Deleted - bit
                    0,-- Update_Count - int
                    GETDATE(),-- Updated_On - datetime
                    6737 -- Updated_By - int
      )
  END 
