IF NOT EXISTS ( SELECT  1
                FROM    CapsPay.Pr_Gl_Acct
                WHERE   gl_acct = '460010'
                        AND description = 'Software Bundle Revenue' )
    BEGIN
        INSERT  INTO CapsPay.Pr_Gl_Acct
                ( eor_id,
                  gl_acct,
                  description,
                  overhead_type_id,
                  is_deleted,
                  update_count,
                  updated_on,
                  updated_by
                )
        VALUES  ( 1,-- Eor_Id - tinyint
                  '460010',-- Gl_Acct - varchar(30)
                  'Software Bundle Revenue',-- Description - varchar(80)
                  NULL,-- Overhead_Type_Id - smallint
                  0,-- Is_Deleted - bit
                  0,-- Update_Count - int
                  GETDATE(),-- Updated_On - datetime
                  15201 -- Updated_By - int
                );
    END;

IF NOT EXISTS ( SELECT  1
                FROM    CapsPay.Pr_Gl_Acct
                WHERE   gl_acct = '460110'
                        AND description = 'Software Bundle Offset' )
    BEGIN
        INSERT  INTO CapsPay.Pr_Gl_Acct
                ( eor_id,
                  gl_acct,
                  description,
                  overhead_type_id,
                  is_deleted,
                  update_count,
                  updated_on,
                  updated_by
                )
        VALUES  ( 1,-- Eor_Id - tinyint
                  '460110',-- Gl_Acct - varchar(30)
                  'Software Bundle Offset',-- Description - varchar(80)
                  NULL,-- Overhead_Type_Id - smallint
                  0,-- Is_Deleted - bit
                  0,-- Update_Count - int
                  GETDATE(),-- Updated_On - datetime
                  15201 -- Updated_By - int
                );
    END; 
