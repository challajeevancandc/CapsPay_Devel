IF NOT EXISTS(SELECT 1 FROM CapsPay.Pr_Tax_Type WHERE Tax_Type IN ('21-015-0000-TIF-000'))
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
VALUES ( '21-015-0000-TIF-000',        -- Tax_Type - varchar(50)
         'Boone County TIF',        -- Description - varchar(255)
         @max_symmetry_id+1,         -- Symmetry_Id - bigint
         NULL,        -- Overhead_Type - varchar(10)
         NULL,        -- Overhead_Type_Cc - varchar(10)
         NULL,        -- Overhead_Type_Uf - varchar(10)
         'US',        -- State - varchar(2)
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
         10347          -- Updated_By - int
    )	
END;

IF NOT EXISTS(SELECT 1 FROM CapsPay.Pr_Tax_Type WHERE Tax_Type IN ('21-000-506678-OLF-000'))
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
VALUES ( '21-000-506678-OLF-000',        -- Tax_Type - varchar(50)
         'Whitesburg - OLF',        -- Description - varchar(255)
         @max_symmetry_id+1,         -- Symmetry_Id - bigint
         NULL,        -- Overhead_Type - varchar(10)
         NULL,        -- Overhead_Type_Cc - varchar(10)
         NULL,        -- Overhead_Type_Uf - varchar(10)
         'US',        -- State - varchar(2)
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
         10347          -- Updated_By - int
    )	
END;

IF NOT EXISTS(SELECT 1 FROM CapsPay.Pr_Tax_Type WHERE Tax_Type IN ('25-000-0000-ER_SUTA_SC-062'))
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
VALUES ( '25-000-0000-ER_SUTA_SC-062',        -- Tax_Type - varchar(50)
         'Massachusetts COVID-19 Recovery Assessment',        -- Description - varchar(255)
         @max_symmetry_id+1,         -- Symmetry_Id - bigint
         NULL,        -- Overhead_Type - varchar(10)
         NULL,        -- Overhead_Type_Cc - varchar(10)
         NULL,        -- Overhead_Type_Uf - varchar(10)
         'US',        -- State - varchar(2)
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
         10347          -- Updated_By - int
    )	
END;

IF NOT EXISTS(SELECT 1 FROM CapsPay.Pr_Tax_Type WHERE Tax_Type IN ('25-000-0000-ER_SUTA_SC-062'))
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
VALUES ( '25-000-0000-ER_SUTA_SC-062',        -- Tax_Type - varchar(50)
         'Massachusetts COVID-19 Recovery Assessment',        -- Description - varchar(255)
         @max_symmetry_id+1,         -- Symmetry_Id - bigint
         NULL,        -- Overhead_Type - varchar(10)
         NULL,        -- Overhead_Type_Cc - varchar(10)
         NULL,        -- Overhead_Type_Uf - varchar(10)
         'US',        -- State - varchar(2)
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
         10347          -- Updated_By - int
    )	
END;

IF NOT EXISTS(SELECT 1 FROM CapsPay.Pr_Tax_Type WHERE Tax_Type IN ('39-000-1048561-CITY-000'))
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
VALUES ( '39-000-1048561-CITY-000',        -- Tax_Type - varchar(50)
         'Bryan City Tax',        -- Description - varchar(255)
         @max_symmetry_id+1,         -- Symmetry_Id - bigint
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
         10347          -- Updated_By - int
    )	
END;

IF NOT EXISTS(SELECT 1 FROM CapsPay.Pr_Tax_Type WHERE Tax_Type IN ('39-000-0000-SCHL-4102'))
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
VALUES ( '39-000-0000-SCHL-4102',        -- Tax_Type - varchar(50)
         'Edison LSD (4102) Tax',        -- Description - varchar(255)
         @max_symmetry_id+1,         -- Symmetry_Id - bigint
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
         10347          -- Updated_By - int
    )	
END;

IF NOT EXISTS(SELECT 1 FROM CapsPay.Pr_Tax_Type WHERE Tax_Type IN ('39-000-0000-JEDD-137'))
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
VALUES ( '39-000-0000-JEDD-137',        -- Tax_Type - varchar(50)
         'Jefferson Township-Whitehall JEDD',        -- Description - varchar(255)
         @max_symmetry_id+1,         -- Symmetry_Id - bigint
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
         10347          -- Updated_By - int
    )	
END;

IF NOT EXISTS(SELECT 1 FROM CapsPay.Pr_Tax_Type WHERE Tax_Type IN ('41-051-0000-SST-002'))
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
VALUES ( '41-051-0000-SST-002',        -- Tax_Type - varchar(50)
         'Metro Supportive Housing Services Income Tax',        -- Description - varchar(255)
         @max_symmetry_id+1,         -- Symmetry_Id - bigint
         NULL,        -- Overhead_Type - varchar(10)
         NULL,        -- Overhead_Type_Cc - varchar(10)
         NULL,        -- Overhead_Type_Uf - varchar(10)
         'OR',        -- State - varchar(2)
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
         10347          -- Updated_By - int
    )	
END;

IF NOT EXISTS(SELECT 1 FROM CapsPay.Pr_Tax_Type WHERE Tax_Type IN ('42-133-1217310-EIT-674603'))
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
VALUES ( '42-133-1217310-EIT-674603',        -- Tax_Type - varchar(50)
         'Washington, Township',        -- Description - varchar(255)
         @max_symmetry_id+1,         -- Symmetry_Id - bigint
         NULL,        -- Overhead_Type - varchar(10)
         NULL,        -- Overhead_Type_Cc - varchar(10)
         NULL,        -- Overhead_Type_Uf - varchar(10)
         'WA',        -- State - varchar(2)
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
         10347          -- Updated_By - int
    )	
END;