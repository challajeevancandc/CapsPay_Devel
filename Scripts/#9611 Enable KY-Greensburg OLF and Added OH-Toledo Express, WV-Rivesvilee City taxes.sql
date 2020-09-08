UPDATE CapsPay.Pr_Tax_Type
SET    Is_Exclude_Billing = 0,
       Is_Exclude_Eor = 0
WHERE  Tax_Type = '21-000-493339-OLF-000'
       AND Description = 'Greensburg - OLF';

IF NOT EXISTS ( SELECT  1
            FROM    CapsPay.Pr_Tax_Type
            WHERE   Tax_Type = '39-000-0000-JEDD-085'
                    AND Description = 'Toledo Express Airport JEDD' )
BEGIN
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
VALUES ( '39-000-0000-JEDD-085',        -- Tax_Type - varchar(50)
         'Toledo Express Airport JEDD',        -- Description - varchar(255)
         (SELECT MAX(symmetry_id)
			FROM   CapsPay.Pr_Tax_Type
			WHERE  is_deleted = 0
				AND symmetry_id > 0)
		  + 1,         -- Symmetry_Id - bigint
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

IF NOT EXISTS ( SELECT  1
            FROM    CapsPay.Pr_Tax_Type
            WHERE   Tax_Type = '54-000-1545784-CITY-000'
                    AND Description = 'Rivesville City Service Fee' )
BEGIN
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
VALUES ( '54-000-1545784-CITY-000',        -- Tax_Type - varchar(50)
         'Rivesville City Service Fee',        -- Description - varchar(255)
         (SELECT MAX(symmetry_id)
			FROM   CapsPay.Pr_Tax_Type
			WHERE  is_deleted = 0
				AND symmetry_id > 0)
		  + 1,         -- Symmetry_Id - bigint
         NULL,        -- Overhead_Type - varchar(10)
         NULL,        -- Overhead_Type_Cc - varchar(10)
         NULL,        -- Overhead_Type_Uf - varchar(10)
         'WV',        -- State - varchar(2)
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
         '2490-WV-00',        -- Lia_Gl_Acct - varchar(30)
         NULL,        -- Mastertax_Code - varchar(30)
         NULL,        -- Wage_Base_Type - varchar(2)
         0,      -- Is_Deleted - bit
         0,         -- Update_Count - int
         GETDATE(), -- Created_On - datetime
         GETDATE(), -- Updated_On - datetime
         15201          -- Updated_By - int
    )
END;


UPDATE CapsPay.Pr_Tax_Type
SET    Is_Exclude_Billing = 0,
       Is_Exclude_Eor = 0
WHERE  Tax_Type = '06-000-0000-ER_SUTA_SC-004'
       AND Description = 'California Employment Training Tax';