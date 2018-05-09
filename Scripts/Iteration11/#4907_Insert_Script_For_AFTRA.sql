IF NOT EXISTS(SELECT *
              FROM   CapsPay.Cc_Benefit_Group
              WHERE  benefit_group = 'AFTRA'
                     AND is_deleted = 0)
  BEGIN
      INSERT INTO CapsPay.Cc_Benefit_Group
                  (benefit_group,
                   description,
                   addr_line_1,
                   addr_line_2,
                   city,
                   state,
                   zip,
                   country,
                   phone1,
                   email,
                   is_deleted,
                   update_count,
                   updated_on,
                   updated_by)
      VALUES      ( 'AFTRA',-- Benefit_Group - varchar(10)
                    'AMERICAN FEDERATION OF TV&RADIO ARTISTS',-- Description - varchar(40)
                    '',-- Addr_Line_1 - varchar(50)
                    '',-- Addr_Line_2 - varchar(40)
                    '',-- City - varchar(50)
                    '',-- State - varchar(15)
                    '',-- Zip - varchar(10)
                    '',-- Country - varchar(25)
                    '',-- Phone1 - varchar(20)
                    '',-- Email - varchar(90)
                    0,-- Is_Deleted - bit
                    0,-- Update_Count - int
                    GETDATE(),-- Updated_On - datetime
                    6737 -- Updated_By - int
      )
  END 
