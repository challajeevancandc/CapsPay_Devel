IF NOT EXISTS (SELECT 1
               FROM   CapsPay.Pr_Tax_States
               WHERE  state_code = 'NYM')
  BEGIN
      INSERT INTO CapsPay.Pr_Tax_States
                  (state_num,
                   state_code,
                   is_default_fed_w4,
                   state_name,
                   is_deleted,
                   created_on,
                   updated_on,
                   updated_by)
      VALUES      ( '36',-- State_Num - varchar(2)
                    'NYM',-- State_Code - varchar(3)
                    1,-- Is_Default_Fed_W4 - bit
                    'NewYork Marshall',-- State_Name - varchar(25)
                    0,-- Is_Deleted - bit
                    GETDATE(),-- Created_On - datetime
                    GETDATE(),-- Updated_On - datetime
                    6737 -- Updated_By - int
      )
  END 

