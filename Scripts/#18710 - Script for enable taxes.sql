IF NOT EXISTS
    (
        SELECT
            1
        FROM
            CapsPay.Pr_Tax_Type
        WHERE
            Tax_Type IN (
                            '39-000-1038105-CITY-000','39-000-1060986-CITY-000','39-000-1064731-CITY-000',
							'39-000-1064852-CITY-000','54-000-1547007-CITY-000'
                        )
    )
    BEGIN
        DECLARE @max_symmetry_id INT =
                    (
                        SELECT
                            MAX(Symmetry_Id)
                        FROM
                            CapsPay.Pr_Tax_Type
                    );
        DECLARE @max_Sort_Order INT =
                    (
                        SELECT
                            MAX(Sort_Order)
                        FROM
                            CapsPay.Pr_Tax_Type
                    );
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
            (
                '39-000-1038105-CITY-000',    -- Tax_Type - varchar(50)
                'Blanchester City Tax',          -- Description - varchar(255)
                @max_symmetry_id + 1,       -- Symmetry_Id - bigint
                NULL,                       -- Overhead_Type - varchar(10)
                NULL,                       -- Overhead_Type_Cc - varchar(10)
                NULL,                       -- Overhead_Type_Uf - varchar(10)
                'OH',                       -- State - varchar(2)
                0,                          -- Is_Employer - bit
                0,                          -- Is_Fed - bit
                0,                          -- Is_State - bit
                1,                          -- Is_Local - bit
                1,                          -- Is_Symmetry - bit
                0,                          -- Is_Rate_Available - bit
                0,                          -- Is_Exclude_Billing - bit
                0,                          -- Is_Exclude_Eor - bit
                @max_Sort_Order + 1,        -- Sort_Order - smallint
                '4270-00-00',               -- Rev_Gl_Acct - varchar(30)
                '5710-00-00',               -- Exp_Gl_Acct - varchar(30)
                '2470-OH-00',               -- Lia_Gl_Acct - varchar(30)
                NULL,                       -- Mastertax_Code - varchar(30)
                NULL,                       -- Wage_Base_Type - varchar(2)
                0,                          -- Is_Deleted - bit
                0,                          -- Update_Count - int
                GETDATE(),                  -- Created_On - datetime
                GETDATE(),                  -- Updated_On - datetime
                10347                       -- Updated_By - int
            ),(
                '39-000-1060986-CITY-000',    -- Tax_Type - varchar(50)
                'College Corner City Tax',          -- Description - varchar(255)
                @max_symmetry_id + 2,       -- Symmetry_Id - bigint
                NULL,                       -- Overhead_Type - varchar(10)
                NULL,                       -- Overhead_Type_Cc - varchar(10)
                NULL,                       -- Overhead_Type_Uf - varchar(10)
                'OH',                       -- State - varchar(2)
                0,                          -- Is_Employer - bit
                0,                          -- Is_Fed - bit
                0,                          -- Is_State - bit
                1,                          -- Is_Local - bit
                1,                          -- Is_Symmetry - bit
                0,                          -- Is_Rate_Available - bit
                0,                          -- Is_Exclude_Billing - bit
                0,                          -- Is_Exclude_Eor - bit
                @max_Sort_Order + 2,        -- Sort_Order - smallint
                '4270-00-00',               -- Rev_Gl_Acct - varchar(30)
                '5710-00-00',               -- Exp_Gl_Acct - varchar(30)
                '2470-OH-00',               -- Lia_Gl_Acct - varchar(30)
                NULL,                       -- Mastertax_Code - varchar(30)
                NULL,                       -- Wage_Base_Type - varchar(2)
                0,                          -- Is_Deleted - bit
                0,                          -- Update_Count - int
                GETDATE(),                  -- Created_On - datetime
                GETDATE(),                  -- Updated_On - datetime
                10347                       -- Updated_By - int
            ),(
				 '39-000-1064731-CITY-000',    -- Tax_Type - varchar(50)
                'Glenmont City Tax',          -- Description - varchar(255)
                @max_symmetry_id + 3,       -- Symmetry_Id - bigint
                NULL,                       -- Overhead_Type - varchar(10)
                NULL,                       -- Overhead_Type_Cc - varchar(10)
                NULL,                       -- Overhead_Type_Uf - varchar(10)
                'OH',                       -- State - varchar(2)
                0,                          -- Is_Employer - bit
                0,                          -- Is_Fed - bit
                0,                          -- Is_State - bit
                1,                          -- Is_Local - bit
                1,                          -- Is_Symmetry - bit
                0,                          -- Is_Rate_Available - bit
                0,                          -- Is_Exclude_Billing - bit
                0,                          -- Is_Exclude_Eor - bit
                @max_Sort_Order + 3,        -- Sort_Order - smallint
                '4270-00-00',               -- Rev_Gl_Acct - varchar(30)
                '5710-00-00',               -- Exp_Gl_Acct - varchar(30)
                '2470-OH-00',               -- Lia_Gl_Acct - varchar(30)
                NULL,                       -- Mastertax_Code - varchar(30)
                NULL,                       -- Wage_Base_Type - varchar(2)
                0,                          -- Is_Deleted - bit
                0,                          -- Update_Count - int
                GETDATE(),                  -- Created_On - datetime
                GETDATE(),                  -- Updated_On - datetime
                10347                       -- Updated_By - int
			),(
				'39-000-1064852-CITY-000',    -- Tax_Type - varchar(50)
                'Holmesville City Tax',          -- Description - varchar(255)
                @max_symmetry_id + 4,       -- Symmetry_Id - bigint
                NULL,                       -- Overhead_Type - varchar(10)
                NULL,                       -- Overhead_Type_Cc - varchar(10)
                NULL,                       -- Overhead_Type_Uf - varchar(10)
                'OH',                       -- State - varchar(2)
                0,                          -- Is_Employer - bit
                0,                          -- Is_Fed - bit
                0,                          -- Is_State - bit
                1,                          -- Is_Local - bit
                1,                          -- Is_Symmetry - bit
                0,                          -- Is_Rate_Available - bit
                0,                          -- Is_Exclude_Billing - bit
                0,                          -- Is_Exclude_Eor - bit
                @max_Sort_Order + 4,        -- Sort_Order - smallint
                '4270-00-00',               -- Rev_Gl_Acct - varchar(30)
                '5710-00-00',               -- Exp_Gl_Acct - varchar(30)
                '2470-OH-00',               -- Lia_Gl_Acct - varchar(30)
                NULL,                       -- Mastertax_Code - varchar(30)
                NULL,                       -- Wage_Base_Type - varchar(2)
                0,                          -- Is_Deleted - bit
                0,                          -- Update_Count - int
                GETDATE(),                  -- Created_On - datetime
                GETDATE(),                  -- Updated_On - datetime
                10347    					-- Updated_By - int
			),(
				'54-000-1547007-CITY-000',    -- Tax_Type - varchar(50)
                'Smithers City Service Fee',          -- Description - varchar(255)
                @max_symmetry_id + 5,       -- Symmetry_Id - bigint
                NULL,                       -- Overhead_Type - varchar(10)
                NULL,                       -- Overhead_Type_Cc - varchar(10)
                NULL,                       -- Overhead_Type_Uf - varchar(10)
                'WV',                       -- State - varchar(2)
                0,                          -- Is_Employer - bit
                0,                          -- Is_Fed - bit
                0,                          -- Is_State - bit
                1,                          -- Is_Local - bit
                1,                          -- Is_Symmetry - bit
                0,                          -- Is_Rate_Available - bit
                0,                          -- Is_Exclude_Billing - bit
                0,                          -- Is_Exclude_Eor - bit
                @max_Sort_Order + 5,        -- Sort_Order - smallint
                '4270-00-00',               -- Rev_Gl_Acct - varchar(30)
                '5710-00-00',               -- Exp_Gl_Acct - varchar(30)
                '2490-WV-00',               -- Lia_Gl_Acct - varchar(30)
                NULL,                       -- Mastertax_Code - varchar(30)
                NULL,                       -- Wage_Base_Type - varchar(2)
                0,                          -- Is_Deleted - bit
                0,                          -- Update_Count - int
                GETDATE(),                  -- Created_On - datetime
                GETDATE(),                  -- Updated_On - datetime
                10347    					-- Updated_By - int
				);
    END;
ELSE
    BEGIN
        SELECT
            'Already Exist' AS Result;
    END
	
	
---------------------------------------------------------------------------------------------------------------------------


UPDATE
    CapsPay.Pr_Tax_Type
SET
    Is_Exclude_Billing = 0,
    Is_Exclude_Eor = 0,
    Updated_By = 10347,
    Updated_On = GETDATE()
WHERE
    Tax_Type IN (
                    '39-000-1061447-CITY-000', '21-017-0000-OLF-000','21-000-492237-OLF-000','42-059-1216486-LST-306503',
					'42-061-1216512-LST-312503','42-061-1216517-LST-312503','42-019-1214999-LST-103603'
                );


----------------------------------------------------------------------------------------------------------------------------