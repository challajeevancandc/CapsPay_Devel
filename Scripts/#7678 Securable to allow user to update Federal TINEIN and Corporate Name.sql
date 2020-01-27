IF NOT EXISTS (SELECT 1
               FROM   CapsPay.Sys_Security_Securable
               WHERE  Securable_Name = 'EorEmployee_Allow_Federal_CorpName')
  BEGIN
      INSERT INTO CapsPay.Sys_Security_Securable
                  (Securable_Name,
                   Description,
                   Is_Deleted,
                   Update_Count,
                   Updated_On,
                   Updated_By)
      VALUES      ( 'EorEmployee_Allow_Federal_CorpName',-- Securable_Name - varchar(45)
                    'Changing Eor Employee Federal TIN/EIN and Corporate Name',-- Description - varchar(255)
                    0,-- Is_Deleted - bit
                    0,-- Update_Count - int
                    Getdate(),-- Updated_On - datetime
                    0 -- Updated_By - int
      )
  END