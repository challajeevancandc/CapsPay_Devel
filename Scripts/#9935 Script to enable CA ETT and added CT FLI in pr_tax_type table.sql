UPDATE CapsPay.Pr_Tax_Type
SET    Is_Exclude_Billing = 0,
       Is_Exclude_Eor = 0
WHERE  Tax_Type_Id = 4577
       AND Tax_Type = '06-000-0000-ER_SUTA_SC-004';

IF NOT EXISTS(SELECT 1 FROM CapsPay.Pr_Tax_Type WHERE Tax_Type='09-000-0000-FLI-000')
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
VALUES ( '09-000-0000-FLI-000',        -- Tax_Type - varchar(50)
         'Connecticut Paid Leave',        -- Description - varchar(255)
         @max_symmetry_id+1,         -- Symmetry_Id - bigint
         'SUI',        -- Overhead_Type - varchar(10)
         'SUI',        -- Overhead_Type_Cc - varchar(10)
         'SUI',        -- Overhead_Type_Uf - varchar(10)
         'CT',        -- State - varchar(2)
         0,      -- Is_Employer - bit
         0,      -- Is_Fed - bit
         1,      -- Is_State - bit
         0,      -- Is_Local - bit
         1,      -- Is_Symmetry - bit
         0,      -- Is_Rate_Available - bit
         0,      -- Is_Exclude_Billing - bit
         0,      -- Is_Exclude_Eor - bit
         330,         -- Sort_Order - smallint
         '4270-00-00',        -- Rev_Gl_Acct - varchar(30)
         '5610-00-00',        -- Exp_Gl_Acct - varchar(30)
         '2470-CT-00',        -- Lia_Gl_Acct - varchar(30)
         'CTFLI-EE',        -- Mastertax_Code - varchar(30)
         'Y',        -- Wage_Base_Type - varchar(2)
         0,      -- Is_Deleted - bit
         0,         -- Update_Count - int
         GETDATE(), -- Created_On - datetime
         GETDATE(), -- Updated_On - datetime
         15201          -- Updated_By - int
    )
END;

IF NOT EXISTS(SELECT 1 FROM CapsPay.Pr_Tax_Type WHERE Tax_Type='39-000-0000-JEDD-130')
BEGIN
DECLARE @symmetry_id INT=(SELECT MAX(symmetry_id)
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
VALUES ( '39-000-0000-JEDD-130',        -- Tax_Type - varchar(50)
         'North Baltimore-Henry Township JEDD (NorthPoint)',        -- Description - varchar(255)
         @symmetry_id+2,         -- Symmetry_Id - bigint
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
    )
END;


IF NOT EXISTS (SELECT 1
               FROM   CapsPay.Symmetry_Taxes_State_Parms
               WHERE  stateabbrev = 'GA'
                      AND stateno = '13'
                      AND internalparmname = 'ANNUAL_WAGES')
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
      VALUES (N'GA',
              N'13',
              N'Total annual wages',
              N'ANNUAL_WAGES',
              N'^([0-9]+([.][0-9]{0,2})?)$',
              1,
              0,
              N'The total annual wages',
              N'',
              CAST(N'2020-01-01' AS DATE),
              CAST(N'9999-12-31' AS DATE),
              NULL,
              N'0',
              99,
              N'The total annual wage amount paid to employee. It is used to calculate supplemental rate',
			  NULL)
  END;
  
IF NOT EXISTS(SELECT 1 FROM CapsPay.Pr_Tax_Type WHERE Tax_Type IN ('41-000-1120527-CSPT-000','41-000-1120527-ER_CSPT-000') )
BEGIN
DECLARE @symmetry_id_1 INT=(SELECT MAX(symmetry_id)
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
VALUES ( '41-000-1120527-CSPT-000',        -- Tax_Type - varchar(50)
         'Eugene Community Safety Payroll Tax',        -- Description - varchar(255)
         @symmetry_id_1+3,         -- Symmetry_Id - bigint
         'OTHER',        -- Overhead_Type - varchar(10)
         'OTHER',        -- Overhead_Type_Cc - varchar(10)
         'OTHER',        -- Overhead_Type_Uf - varchar(10)
         'OR',        -- State - varchar(2)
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
         '2490-OR-00',        -- Lia_Gl_Acct - varchar(30)
         NULL,        -- Mastertax_Code - varchar(30)
         NULL,        -- Wage_Base_Type - varchar(2)
         0,      -- Is_Deleted - bit
         0,         -- Update_Count - int
         GETDATE(), -- Created_On - datetime
         GETDATE(), -- Updated_On - datetime
         15201          -- Updated_By - int
    ),
	(	 '41-000-1120527-ER_CSPT-000',        -- Tax_Type - varchar(50)
         'Eugene Community Safety Payroll Tax - Employer',        -- Description - varchar(255)
         @symmetry_id_1+4,         -- Symmetry_Id - bigint
         'OTHER',        -- Overhead_Type - varchar(10)
         'OTHER',        -- Overhead_Type_Cc - varchar(10)
         'OTHER',        -- Overhead_Type_Uf - varchar(10)
         'OR',        -- State - varchar(2)
         1,      -- Is_Employer - bit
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
         '2490-OR-00',        -- Lia_Gl_Acct - varchar(30)
         NULL,        -- Mastertax_Code - varchar(30)
         NULL,        -- Wage_Base_Type - varchar(2)
         0,      -- Is_Deleted - bit
         0,         -- Update_Count - int
         GETDATE(), -- Created_On - datetime
         GETDATE(), -- Updated_On - datetime
         15201          -- Updated_By - int
    )
END;


IF NOT EXISTS (SELECT 1
               FROM   CapsPay.Symmetry_Taxes_State_Parms
               WHERE  stateabbrev = 'OR'
                      AND stateno = '41'
                      AND internalparmname IN ('COMPANY_WAGES_YTD',
												'HOURLY_RATE',
												'NUM_EMPLOYEES'))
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
              N'The number of employees',
              N'NUM_EMPLOYEES',
              N'^([0-9]+)$',
              1,
              0,
              N'The number of employees',
              N'',
              CAST(N'2021-01-01' AS DATE),
              CAST(N'9999-12-31' AS DATE),
              NULL,
              N'0',
              99,
              N'The number of employees',
			  '41-000-1120527-ER_CSPT-000'),
			 (N'OR',
              N'41',
              N'The hourly rate',
              N'HOURLY_RATE',
              N'^([0-9]+([.][0-9]{0,2})?)$',
              1,
              0,
              N'The hourly rate',
              N'',
              CAST(N'2021-01-01' AS DATE),
              CAST(N'9999-12-31' AS DATE),
              NULL,
              N'0',
              99,
              N'The employee hourly rate',
			  '41-000-1120527-CSPT-000'),
			 (N'OR',
              N'41',
              N'The company wages YTD',
              N'COMPANY_WAGES_YTD',
              N'^([0-9]+([.][0-9]{0,2})?)$',
              1,
              0,
              N'The company wages YTD',
              N'',
              CAST(N'2021-01-01' AS DATE),
              CAST(N'9999-12-31' AS DATE),
              NULL,
              N'0',
              99,
              N'The company wages YTD',
			  '41-000-1120527-ER_CSPT-000')
  END;