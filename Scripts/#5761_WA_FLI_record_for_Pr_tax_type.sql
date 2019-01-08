IF NOT EXISTS (SELECT 1
               FROM   CapsPay.Pr_Tax_Type
               WHERE  tax_type = '53-000-0000-ER_FLI-000'
                      AND is_deleted = 0)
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
      VALUES      ( '53-000-0000-ER_FLI-000',-- Tax_Type - varchar(50)
                    'Washington Employer Family and Medical Leave Insurance Tax',-- Description - varchar(255)
                    (SELECT MAX(symmetry_id)
                     FROM   CapsPay.Pr_Tax_Type
                     WHERE  is_deleted = 0
                            AND symmetry_id > 0)
                    + 1,-- Symmetry_Id - bigint
                    'SUI',-- Overhead_Type - varchar(10)
                    'SUI',-- Overhead_Type_Cc - varchar(10)
                    'SUI',-- Overhead_Type_Uf - varchar(10)
                    'WA',-- State - varchar(2)
                    1,-- Is_Employer - bit
                    0,-- Is_Fed - bit
                    1,-- Is_State - bit
                    0,-- Is_Local - bit
                    1,-- Is_Symmetry - bit
                    0,-- Is_Rate_Available - bit
                    0,-- Is_Exclude_Billing - bit
                    0,-- Is_Exclude_Eor - bit
                    330,-- Sort_Order - smallint
                    '4270-00-00',-- Rev_Gl_Acct - varchar(30)
                    '5610-00-00',-- Exp_Gl_Acct - varchar(30)
                    '2470-WA-00',-- Lia_Gl_Acct - varchar(30)
                    'WAFLI',-- Mastertax_Code - varchar(30)
                    'Y',-- Wage_Base_Type - varchar(2)
                    0,-- Is_Deleted - bit
                    0,-- Update_Count - int
                    GETDATE(),-- Created_On - datetime
                    GETDATE(),-- Updated_On - datetime
                    6737 -- Updated_By - int
      )
  END

IF NOT EXISTS (SELECT 1
               FROM   CapsPay.Pr_Tax_Type
               WHERE  tax_type = '53-000-0000-FLI-000'
                      AND is_deleted = 0)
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
      VALUES      ( '53-000-0000-FLI-000',-- Tax_Type - varchar(50)
                    'Washington Family and Medical Leave Insurance Tax',-- Description - varchar(255)
                    (SELECT MAX(symmetry_id)
                     FROM   CapsPay.Pr_Tax_Type
                     WHERE  is_deleted = 0
                            AND symmetry_id > 0)
                    + 1,-- Symmetry_Id - bigint
                    'SUI',-- Overhead_Type - varchar(10)
                    'SUI',-- Overhead_Type_Cc - varchar(10)
                    'SUI',-- Overhead_Type_Uf - varchar(10)
                    'WA',-- State - varchar(2)
                    0,-- Is_Employer - bit
                    0,-- Is_Fed - bit
                    1,-- Is_State - bit
                    0,-- Is_Local - bit
                    1,-- Is_Symmetry - bit
                    0,-- Is_Rate_Available - bit
                    0,-- Is_Exclude_Billing - bit
                    0,-- Is_Exclude_Eor - bit
                    330,-- Sort_Order - smallint
                    '4270-00-00',-- Rev_Gl_Acct - varchar(30)
                    '5610-00-00',-- Exp_Gl_Acct - varchar(30)
                    '2470-WA-00',-- Lia_Gl_Acct - varchar(30)
                    'WAFLI',-- Mastertax_Code - varchar(30)
                    'Y',-- Wage_Base_Type - varchar(2)
                    0,-- Is_Deleted - bit
                    0,-- Update_Count - int
                    GETDATE(),-- Created_On - datetime
                    GETDATE(),-- Updated_On - datetime
                    6737 -- Updated_By - int
      )
  END

IF NOT EXISTS (SELECT 1
               FROM   CapsPay.Pr_Tax_Type
               WHERE  tax_type = '36-000-0000-ECET-000'
                      AND is_deleted = 0)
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
      VALUES      ( '36-000-0000-ECET-000',-- Tax_Type - varchar(50)
                    'New York Employer Compensation Expense Tax',-- Description - varchar(255)
                    (SELECT MAX(symmetry_id)
                     FROM   CapsPay.Pr_Tax_Type
                     WHERE  is_deleted = 0
                            AND symmetry_id > 0)
                    + 1,-- Symmetry_Id - bigint
                    'OTHER',-- Overhead_Type - varchar(10)
                    'OTHER',-- Overhead_Type_Cc - varchar(10)
                    'OTHER',-- Overhead_Type_Uf - varchar(10)
                    'NY',-- State - varchar(2)
                    1,-- Is_Employer - bit
                    0,-- Is_Fed - bit
                    1,-- Is_State - bit
                    0,-- Is_Local - bit
                    1,-- Is_Symmetry - bit
                    0,-- Is_Rate_Available - bit
                    0,-- Is_Exclude_Billing - bit
                    0,-- Is_Exclude_Eor - bit
                    380,-- Sort_Order - smallint
                    '4270-00-00',-- Rev_Gl_Acct - varchar(30)
                    '5610-00-00',-- Exp_Gl_Acct - varchar(30)
                    '2470-NY-00',-- Lia_Gl_Acct - varchar(30)
                    'NYNYY',-- Mastertax_Code - varchar(30)
                    'Y',-- Wage_Base_Type - varchar(2)
                    0,-- Is_Deleted - bit
                    0,-- Update_Count - int
                    GETDATE(),-- Created_On - datetime
                    GETDATE(),-- Updated_On - datetime
                    6737 -- Updated_By - int
      )
  END 
