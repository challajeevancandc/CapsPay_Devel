IF NOT EXISTS (SELECT 1
               FROM   CapsPay.Symmetry_Taxes_State_Parms
               WHERE  stateabbrev = 'OR'
                      AND stateno = '41'
                      AND internalparmname = 'QUARTERLY_GROSS_PAYROLL_AMT')
  BEGIN
      INSERT [CapsPay].[Symmetry_Taxes_State_Parms]
             ([stateabbrev],
              [stateno],
              [description],
              [internalparmname],
              [regex],
              [regextype],
              [internaluseonly],
              [regexdescription],
              [certificatelineno],
              [taxactivationdate],
              [taxterminationdate],
              [listvalues],
              [defaultvalue],
              [sortorder],
              [helptext],
			  [uTaxID])
      VALUES (N'OR',
              N'41',
              N'The employer Quarterly Gross Payroll Amount ',
              N'QUARTERLY_GROSS_PAYROLL_AMT',
              N'^([0-9]+([.][0-9]{0,2})?)$',
              1,
              0,
              N'The employer Quarterly Gross Payroll Amount ',
              N'Enter the Quarterly Gross Payment Amount',
              CAST(N'2021-01-01' AS DATE),
              CAST(N'9999-12-31' AS DATE),
              NULL,
              N'0',
              99,
              N'The employer quarterly gross payroll amount .',
			  '41-000-1120527-ER_CSPT-000')
  END;
  
IF NOT EXISTS(SELECT 1 FROM CapsPay.Pr_Tax_Type WHERE Tax_Type IN ('40-000-0000-ER_SUTA_SC-057',
																	'39-000-1064487-CITY-000',
																	'39-000-0000-JEDD-073',
																	'39-000-0000-JEDD-074',
																	'39-000-0000-JEDD-103',
																	'39-000-0000-JEDD-109',
																	'39-000-0000-JEDD-124',
																	'53-000-1512650-ER_POP-010'))
BEGIN
DECLARE @max_symmetry_id INT=(SELECT MAX(symmetry_id)
        FROM   CapsPay.Pr_Tax_Type)
INSERT INTO CapsPay.Pr_Tax_Type ( Tax_Type,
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
                          Updated_By )
VALUES ( '40-000-0000-ER_SUTA_SC-057',        -- Tax_Type - varchar(50)
         'Oklahoma Technology Fund Surcharge Tax',        -- Description - varchar(255)
         @max_symmetry_id+1,         -- Symmetry_Id - bigint
         'SUI',        -- Overhead_Type - varchar(10)
         'SUI',        -- Overhead_Type_Cc - varchar(10)
         'SUI',        -- Overhead_Type_Uf - varchar(10)
         'OK',        -- State - varchar(2)
         1,      -- Is_Employer - bit
         0,      -- Is_Fed - bit
         1,      -- Is_State - bit
         0,      -- Is_Local - bit
         1,      -- Is_Symmetry - bit
         0,      -- Is_Rate_Available - bit
         0,      -- Is_Exclude_Billing - bit
         0,      -- Is_Exclude_Eor - bit
         330,         -- Sort_Order - smallint
         '4250-00-00',        -- Rev_Gl_Acct - varchar(30)
         '5610-00-00',        -- Exp_Gl_Acct - varchar(30)
         '2470-OK-00',        -- Lia_Gl_Acct - varchar(30)
         'OKSUTA',        -- Mastertax_Code - varchar(30)
         'Y',        -- Wage_Base_Type - varchar(2)
         0,      -- Is_Deleted - bit
         0,         -- Update_Count - int
         GETDATE(), -- Created_On - datetime
         GETDATE(), -- Updated_On - datetime
         15201          -- Updated_By - int
    ),
	( '39-000-1064487-CITY-000',        -- Tax_Type - varchar(50)
         'Bridgeport City Tax',        -- Description - varchar(255)
         @max_symmetry_id+2,         -- Symmetry_Id - bigint
         NULL,        -- Overhead_Type - varchar(10)
         NULL,        -- Overhead_Type_Cc - varchar(10)
         NULL,        -- Overhead_Type_Uf - varchar(10)
         'OH',        -- State - varchar(2)
         0,      -- Is_Employer - bit
         0,      -- Is_Fed - bit
         0,      -- Is_State - bit
         1,      -- Is_Local - bit
         1,      -- Is_Symmetry - bit
         0,      -- Is_Rate_Available - bit
         0,      -- Is_Exclude_Billing - bit
         0,      -- Is_Exclude_Eor - bit
         520,         -- Sort_Order - smallint
         '4270-00-00',        -- Rev_Gl_Acct - varchar(30)
         '5710-00-00',        -- Exp_Gl_Acct - varchar(30)
         '2490-OH-00',        -- Lia_Gl_Acct - varchar(30)
         NULL,        -- Mastertax_Code - varchar(30)
         NULL,        -- Wage_Base_Type - varchar(2)
         0,      -- Is_Deleted - bit
         0,         -- Update_Count - int
         GETDATE(), -- Created_On - datetime
         GETDATE(), -- Updated_On - datetime
         15201          -- Updated_By - int
    ),
	( '39-000-0000-JEDD-073',        -- Tax_Type - varchar(50)
         'Green Township-Cheviot-Western Ridge JEDD District I',        -- Description - varchar(255)
         @max_symmetry_id+3,         -- Symmetry_Id - bigint
         NULL,        -- Overhead_Type - varchar(10)
         NULL,        -- Overhead_Type_Cc - varchar(10)
         NULL,        -- Overhead_Type_Uf - varchar(10)
         'OH',        -- State - varchar(2)
         0,      -- Is_Employer - bit
         0,      -- Is_Fed - bit
         0,      -- Is_State - bit
         1,      -- Is_Local - bit
         1,      -- Is_Symmetry - bit
         0,      -- Is_Rate_Available - bit
         0,      -- Is_Exclude_Billing - bit
         0,      -- Is_Exclude_Eor - bit
         580,         -- Sort_Order - smallint
         '4270-00-00',        -- Rev_Gl_Acct - varchar(30)
         '5710-00-00',        -- Exp_Gl_Acct - varchar(30)
         '2490-OH-00',        -- Lia_Gl_Acct - varchar(30)
         NULL,        -- Mastertax_Code - varchar(30)
         NULL,        -- Wage_Base_Type - varchar(2)
         0,      -- Is_Deleted - bit
         0,         -- Update_Count - int
         GETDATE(), -- Created_On - datetime
         GETDATE(), -- Updated_On - datetime
         15201          -- Updated_By - int
    ),
	( '39-000-0000-JEDD-074',        -- Tax_Type - varchar(50)
         'Green Township - Cheviot - District II JEDD',        -- Description - varchar(255)
         @max_symmetry_id+4,         -- Symmetry_Id - bigint
         NULL,        -- Overhead_Type - varchar(10)
         NULL,        -- Overhead_Type_Cc - varchar(10)
         NULL,        -- Overhead_Type_Uf - varchar(10)
         'OH',        -- State - varchar(2)
         0,      -- Is_Employer - bit
         0,      -- Is_Fed - bit
         0,      -- Is_State - bit
         1,      -- Is_Local - bit
         1,      -- Is_Symmetry - bit
         0,      -- Is_Rate_Available - bit
         0,      -- Is_Exclude_Billing - bit
         0,      -- Is_Exclude_Eor - bit
         580,         -- Sort_Order - smallint
         '4270-00-00',        -- Rev_Gl_Acct - varchar(30)
         '5710-00-00',        -- Exp_Gl_Acct - varchar(30)
         '2490-OH-00',        -- Lia_Gl_Acct - varchar(30)
         NULL,        -- Mastertax_Code - varchar(30)
         NULL,        -- Wage_Base_Type - varchar(2)
         0,      -- Is_Deleted - bit
         0,         -- Update_Count - int
         GETDATE(), -- Created_On - datetime
         GETDATE(), -- Updated_On - datetime
         15201          -- Updated_By - int
    ),
	( '39-000-0000-JEDD-103',        -- Tax_Type - varchar(50)
         'Harrison Greene District IV JEDD',        -- Description - varchar(255)
         @max_symmetry_id+5,         -- Symmetry_Id - bigint
         NULL,        -- Overhead_Type - varchar(10)
         NULL,        -- Overhead_Type_Cc - varchar(10)
         NULL,        -- Overhead_Type_Uf - varchar(10)
         'OH',        -- State - varchar(2)
         0,      -- Is_Employer - bit
         0,      -- Is_Fed - bit
         0,      -- Is_State - bit
         1,      -- Is_Local - bit
         1,      -- Is_Symmetry - bit
         0,      -- Is_Rate_Available - bit
         0,      -- Is_Exclude_Billing - bit
         0,      -- Is_Exclude_Eor - bit
         580,         -- Sort_Order - smallint
         '4270-00-00',        -- Rev_Gl_Acct - varchar(30)
         '5710-00-00',        -- Exp_Gl_Acct - varchar(30)
         '2490-OH-00',        -- Lia_Gl_Acct - varchar(30)
         NULL,        -- Mastertax_Code - varchar(30)
         NULL,        -- Wage_Base_Type - varchar(2)
         0,      -- Is_Deleted - bit
         0,         -- Update_Count - int
         GETDATE(), -- Created_On - datetime
         GETDATE(), -- Updated_On - datetime
         15201          -- Updated_By - int
    ),
	( '39-000-0000-JEDD-109',        -- Tax_Type - varchar(50)
         'Green Township - Cheviot - UDF/North Bend JEDD District V',        -- Description - varchar(255)
         @max_symmetry_id+6,         -- Symmetry_Id - bigint
         NULL,        -- Overhead_Type - varchar(10)
         NULL,        -- Overhead_Type_Cc - varchar(10)
         NULL,        -- Overhead_Type_Uf - varchar(10)
         'OH',        -- State - varchar(2)
         0,      -- Is_Employer - bit
         0,      -- Is_Fed - bit
         0,      -- Is_State - bit
         1,      -- Is_Local - bit
         1,      -- Is_Symmetry - bit
         0,      -- Is_Rate_Available - bit
         0,      -- Is_Exclude_Billing - bit
         0,      -- Is_Exclude_Eor - bit
         580,         -- Sort_Order - smallint
         '4270-00-00',        -- Rev_Gl_Acct - varchar(30)
         '5710-00-00',        -- Exp_Gl_Acct - varchar(30)
         '2490-OH-00',        -- Lia_Gl_Acct - varchar(30)
         NULL,        -- Mastertax_Code - varchar(30)
         NULL,        -- Wage_Base_Type - varchar(2)
         0,      -- Is_Deleted - bit
         0,         -- Update_Count - int
         GETDATE(), -- Created_On - datetime
         GETDATE(), -- Updated_On - datetime
         15201          -- Updated_By - int
    ),
	( '39-000-0000-JEDD-124',        -- Tax_Type - varchar(50)
         'Green Township JEDD District VI (McAlister''s)',        -- Description - varchar(255)
         @max_symmetry_id+7,         -- Symmetry_Id - bigint
         NULL,        -- Overhead_Type - varchar(10)
         NULL,        -- Overhead_Type_Cc - varchar(10)
         NULL,        -- Overhead_Type_Uf - varchar(10)
         'OH',        -- State - varchar(2)
         0,      -- Is_Employer - bit
         0,      -- Is_Fed - bit
         0,      -- Is_State - bit
         1,      -- Is_Local - bit
         1,      -- Is_Symmetry - bit
         0,      -- Is_Rate_Available - bit
         0,      -- Is_Exclude_Billing - bit
         0,      -- Is_Exclude_Eor - bit
         580,         -- Sort_Order - smallint
         '4270-00-00',        -- Rev_Gl_Acct - varchar(30)
         '5710-00-00',        -- Exp_Gl_Acct - varchar(30)
         '2490-OH-00',        -- Lia_Gl_Acct - varchar(30)
         NULL,        -- Mastertax_Code - varchar(30)
         NULL,        -- Wage_Base_Type - varchar(2)
         0,      -- Is_Deleted - bit
         0,         -- Update_Count - int
         GETDATE(), -- Created_On - datetime
         GETDATE(), -- Updated_On - datetime
         15201          -- Updated_By - int
    ),
	( '53-000-1512650-ER_POP-010',        -- Tax_Type - varchar(50)
         'Seattle Payroll Expense Tax',        -- Description - varchar(255)
         @max_symmetry_id+8,         -- Symmetry_Id - bigint
         'OTHER',        -- Overhead_Type - varchar(10)
         'OTHER',        -- Overhead_Type_Cc - varchar(10)
         'OTHER',        -- Overhead_Type_Uf - varchar(10)
         'WA',        -- State - varchar(2)
         1,      -- Is_Employer - bit
         0,      -- Is_Fed - bit
         1,      -- Is_State - bit
         0,      -- Is_Local - bit
         1,      -- Is_Symmetry - bit
         0,      -- Is_Rate_Available - bit
         0,      -- Is_Exclude_Billing - bit
         0,      -- Is_Exclude_Eor - bit
         380,         -- Sort_Order - smallint
         '4270-00-00',        -- Rev_Gl_Acct - varchar(30)
         '5610-00-00',        -- Exp_Gl_Acct - varchar(30)
         '2470-WA-00',        -- Lia_Gl_Acct - varchar(30)
         'WAPOP',        -- Mastertax_Code - varchar(30)
         NULL,        -- Wage_Base_Type - varchar(2)
         0,      -- Is_Deleted - bit
         0,         -- Update_Count - int
         GETDATE(), -- Created_On - datetime
         GETDATE(), -- Updated_On - datetime
         15201          -- Updated_By - int
    )
END;