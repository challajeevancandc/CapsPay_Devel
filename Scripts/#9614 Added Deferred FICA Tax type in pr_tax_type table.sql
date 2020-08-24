IF NOT EXISTS ( SELECT  1
            FROM    CapsPay.Pr_Tax_Type
            WHERE   Tax_Type = '00-000-0000-FICA_DEF-000'
                    AND Description = 'Deferred FICA' )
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
VALUES ( '00-000-0000-FICA_DEF-000',        -- Tax_Type - varchar(50)
         'Deferred FICA',        -- Description - varchar(255)
         (SELECT MAX(symmetry_id)
			FROM   CapsPay.Pr_Tax_Type
			WHERE  is_deleted = 0
				AND symmetry_id > 0)
		  + 1,         -- Symmetry_Id - bigint
         NULL,        -- Overhead_Type - varchar(10)
         NULL,        -- Overhead_Type_Cc - varchar(10)
         NULL,        -- Overhead_Type_Uf - varchar(10)
         '',        -- State - varchar(2)
         0,      -- Is_Employer - bit
         1,      -- Is_Fed - bit
         0,      -- Is_State - bit
         0,      -- Is_Local - bit
         1,      -- Is_Symmetry - bit
         1,      -- Is_Rate_Available - bit
         0,      -- Is_Exclude_Billing - bit
         0,      -- Is_Exclude_Eor - bit
         120,         -- Sort_Order - smallint
         '4230-00-00',        -- Rev_Gl_Acct - varchar(30)
         '5590-00-00',        -- Exp_Gl_Acct - varchar(30)
         '2420-00-00',        -- Lia_Gl_Acct - varchar(30)
         'FICADEF',        -- Mastertax_Code - varchar(30)
         'Y',        -- Wage_Base_Type - varchar(2)
         0,      -- Is_Deleted - bit
         0,         -- Update_Count - int
         GETDATE(), -- Created_On - datetime
         GETDATE(), -- Updated_On - datetime
         15201          -- Updated_By - int
    )
END;