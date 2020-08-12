IF NOT EXISTS ( SELECT  1
                FROM    CapsPay.Symmetry_Taxes_State_Parms
                WHERE   stateabbrev = 'PR'
                        AND internalparmname = 'YOUTH_EXEMPTION' )
    BEGIN
INSERT [CapsPay].[Symmetry_Taxes_State_Parms]
(
  [stateAbbrev],
  [stateNo],
  [description],
  [internalParmName],
  [regex],
  [regexType],
  [internalUseOnly],
  [regexDescription],
  [certificateLineNo],
  [taxactivationdate],
  [taxTerminationDate],
  [listValues],
  [defaultValue],
  [sortOrder],
  [helpText],
  [Is_Current_State_W4]
)
VALUES
(N'PR',
 N'72',
 N'Young individual whose age is between 16 and 26',
 N'YOUTH_EXEMPTION',
 N'^(TRUE|FALSE)$',
 2,
 0,
 N'''True'' or ''False''',
 N'Form 499 R-4.1 Claiming the youth exemption',
 CAST(0x493C0B00 AS DATE),
 CAST(0xDAB93700 AS DATE),
 NULL,
 N'FALSE',
 9,
 N'''True'' or ''False''',
 0)
 END;

 IF NOT EXISTS ( SELECT  1
                FROM    CapsPay.Pr_Tax_Type
                WHERE   Tax_Type = '46-000-0000-ER_SUTA_SC-058'
                        AND Description = 'South Dakota Administrative Fee' )
    BEGIN
INSERT INTO CapsPay.Pr_Tax_Type
(
  Tax_Type,
  Description,
  Symmetry_Id,
  Overhead_Type,
  Overhead_Type_Cc,
  Overhead_Type_Uf,
  State,
  Is_Employer,
  Is_Fed,
  Is_State,
  Is_Local,
  Is_Symmetry,
  Is_Rate_Available,
  Is_Exclude_Billing,
  Is_Exclude_Eor,
  Sort_Order,
  Rev_Gl_Acct,
  Exp_Gl_Acct,
  Lia_Gl_Acct,
  Mastertax_Code,
  Wage_Base_Type,
  Is_Deleted,
  Update_Count,
  Created_On,
  Updated_On,
  Updated_By
)
VALUES
( '46-000-0000-ER_SUTA_SC-058',        -- Tax_Type - varchar(50)
  'South Dakota Administrative Fee',        -- Description - varchar(255)
  (SELECT MAX(symmetry_id)
    FROM   CapsPay.Pr_Tax_Type
    WHERE  is_deleted = 0
        AND symmetry_id > 0)
  + 1,         -- Symmetry_Id - bigint
  'SUI',        -- Overhead_Type - varchar(10)
  'SUI',        -- Overhead_Type_Cc - varchar(10)
  'SUI',        -- Overhead_Type_Uf - varchar(10)
  'SD',        -- State - varchar(2)
  1,      -- Is_Employer - bit
  0,      -- Is_Fed - bit
  1,      -- Is_State - bit
  0,      -- Is_Local - bit
  1,      -- Is_Symmetry - bit
  1,      -- Is_Rate_Available - bit
  1,      -- Is_Exclude_Billing - bit
  0,      -- Is_Exclude_Eor - bit
  330,         -- Sort_Order - smallint
  '4270-00-00',        -- Rev_Gl_Acct - varchar(30)
  '5610-00-00',        -- Exp_Gl_Acct - varchar(30)
  '2470-SD-00',        -- Lia_Gl_Acct - varchar(30)
  'SD AF',        -- Mastertax_Code - varchar(30)
  'Y',        -- Wage_Base_Type - varchar(2)
  0,      -- Is_Deleted - bit
  0,         -- Update_Count - int
  GETDATE(), -- Created_On - datetime
  GETDATE(), -- Updated_On - datetime
  0          -- Updated_By - int
  )
END;