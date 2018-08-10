IF NOT EXISTS (SELECT 1
               FROM   CapsPay.Pr_Tax_Type
               WHERE  tax_type = '41-000-0000-TRANS-000')
  BEGIN
      INSERT INTO CapsPay.Pr_Tax_Type
                  (tax_type,
                   description,
                   symmetry_id,
                   overhead_type,
                   overhead_type_cc,
                   overhead_type_uf,
                   state,
                   is_employer,
                   is_fed,
                   is_state,
                   is_local,
                   is_symmetry,
                   is_rate_available,
                   is_exclude_billing,
                   is_exclude_eor,
                   sort_order,
                   rev_gl_acct,
                   exp_gl_acct,
                   lia_gl_acct,
                   mastertax_code,
                   wage_base_type,
                   is_deleted,
                   update_count,
                   created_on,
                   updated_on,
                   updated_by)
      VALUES      ( '41-000-0000-TRANS-000',-- Tax_Type - varchar(50)
                    'Oregon Transit Tax',-- Description - varchar(255)
                    36370002,-- Symmetry_Id - bigint
                    'OTHER',-- Overhead_Type - varchar(10)
                    'OTHER',-- Overhead_Type_Cc - varchar(10)
                    'OTHER',-- Overhead_Type_Uf - varchar(10)
                    'OR',-- State - varchar(2)
                    0,-- Is_Employer - bit
                    0,-- Is_Fed - bit
                    0,-- Is_State - bit
                    1,-- Is_Local - bit
                    1,-- Is_Symmetry - bit
                    0,-- Is_Rate_Available - bit
                    0,-- Is_Exclude_Billing - bit
                    0,-- Is_Exclude_Eor - bit
                    580,-- Sort_Order - smallint
                    '4270-00-00',-- Rev_Gl_Acct - varchar(30)
                    '5690-00-00',-- Exp_Gl_Acct - varchar(30)
                    '2490-OR-00',-- Lia_Gl_Acct - varchar(30)
                    'ORSTATE_TRANS',-- Mastertax_Code - varchar(30)
                    NULL,-- Wage_Base_Type - varchar(2)
                    0,-- Is_Deleted - bit
                    0,-- Update_Count - int
                    GETDATE(),-- Created_On - datetime
                    GETDATE(),-- Updated_On - datetime
                    6737 -- Updated_By - int
      )
  END 
