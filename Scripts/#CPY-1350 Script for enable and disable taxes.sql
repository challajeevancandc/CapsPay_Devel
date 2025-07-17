


IF NOT EXISTS
(
    SELECT 1
    FROM CapsPay.Pr_Tax_Type
    WHERE Tax_Type = '39-000-1065471-CITY-000'
)
BEGIN
    DECLARE @max_symmetry_id_1 INT =
            (
                SELECT MAX(Symmetry_Id)FROM CapsPay.Pr_Tax_Type
            );
    DECLARE @max_sort_order_1 INT =
            (
                SELECT MAX(Sort_Order)FROM CapsPay.Pr_Tax_Type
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
        Updated_By,
		Country
    )
    VALUES
    (   '39-000-1065471-CITY-000', -- Tax_Type - varchar(50)
        'North Hampton City',   -- Description - varchar(255)
        @max_symmetry_id_1 + 1, -- Symmetry_Id - bigint
        NULL,                   -- Overhead_Type - varchar(10)
        NULL,                   -- Overhead_Type_Cc - varchar(10)
        NULL,                   -- Overhead_Type_Uf - varchar(10)
        'OH',                   -- State - varchar(2)
        0,                      -- Is_Employer - bit
        0,                      -- Is_Fed - bit
        0,                      -- Is_State - bit
        1,                      -- Is_Local - bit
        1,                      -- Is_Symmetry - bit
        0,                      -- Is_Rate_Available - bit
        0,                      -- Is_Exclude_Billing - bit
        0,                      -- Is_Exclude_Eor - bit
        @max_sort_order_1 + 1,  -- Sort_Order - smallint
        '4270-00-00',           -- Rev_Gl_Acct - varchar(30)
        '5710-00-00',           -- Exp_Gl_Acct - varchar(30)
        '2470-OH-00',           -- Lia_Gl_Acct - varchar(30)
        NULL,                   -- Mastertax_Code - varchar(30)
        NULL,                   -- Wage_Base_Type - varchar(2)
        0,                      -- Is_Deleted - bit
        0,                      -- Update_Count - int
        GETDATE(),              -- Created_On - datetime
        GETDATE(),              -- Updated_On - datetime
        10347,                   -- Updated_By - int
		'US'					-- Country -varchar
        );
END;
-----------------------------------------------------------------------------------------------------------------------------------

IF NOT EXISTS
(
    SELECT 1
    FROM CapsPay.Pr_Tax_Type
    WHERE Tax_Type = '39-000-1080995-CITY-000'
)
BEGIN
    DECLARE @max_symmetry_id_2 INT =
            (
                SELECT MAX(Symmetry_Id)FROM CapsPay.Pr_Tax_Type
            );
    DECLARE @max_sort_order_2 INT =
            (
                SELECT MAX(Sort_Order)FROM CapsPay.Pr_Tax_Type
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
        Updated_By,
		Country
    )
    VALUES
    (   '39-000-1080995-CITY-000', -- Tax_Type - varchar(50)
        'Oak Hill City Tax',   -- Description - varchar(255)
        @max_symmetry_id_2 + 1, -- Symmetry_Id - bigint
        NULL,                   -- Overhead_Type - varchar(10)
        NULL,                   -- Overhead_Type_Cc - varchar(10)
        NULL,                   -- Overhead_Type_Uf - varchar(10)
        'OH',                   -- State - varchar(2)
        0,                      -- Is_Employer - bit
        0,                      -- Is_Fed - bit
        0,                      -- Is_State - bit
        1,                      -- Is_Local - bit
        1,                      -- Is_Symmetry - bit
        0,                      -- Is_Rate_Available - bit
        0,                      -- Is_Exclude_Billing - bit
        0,                      -- Is_Exclude_Eor - bit
        @max_sort_order_2 + 1,  -- Sort_Order - smallint
        '4270-00-00',           -- Rev_Gl_Acct - varchar(30)
        '5710-00-00',           -- Exp_Gl_Acct - varchar(30)
        '2470-OH-00',           -- Lia_Gl_Acct - varchar(30)
        NULL,                   -- Mastertax_Code - varchar(30)
        NULL,                   -- Wage_Base_Type - varchar(2)
        0,                      -- Is_Deleted - bit
        0,                      -- Update_Count - int
        GETDATE(),              -- Created_On - datetime
        GETDATE(),              -- Updated_On - datetime
        10347,                   -- Updated_By - int
		'US'					-- Country -varchar
        );
END;

-------------------------------------------------------------------------------------------------------------------------------------
IF NOT EXISTS
(
    SELECT 1
    FROM CapsPay.Pr_Tax_Type
    WHERE Tax_Type = '54-000-1560581-CITY-000'
)
BEGIN
    DECLARE @max_symmetry_id_3 INT =
            (
                SELECT MAX(Symmetry_Id)FROM CapsPay.Pr_Tax_Type
            );
    DECLARE @max_sort_order_3 INT =
            (
                SELECT MAX(Sort_Order)FROM CapsPay.Pr_Tax_Type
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
        Updated_By,
		Country
    )
    VALUES
    (   '54-000-1560581-CITY-000', -- Tax_Type - varchar(50)
        'Fairmont City Tax',   -- Description - varchar(255)
        @max_symmetry_id_3 + 1, -- Symmetry_Id - bigint
        NULL,                   -- Overhead_Type - varchar(10)
        NULL,                   -- Overhead_Type_Cc - varchar(10)
        NULL,                   -- Overhead_Type_Uf - varchar(10)
        'WV',                   -- State - varchar(2)
        0,                      -- Is_Employer - bit
        0,                      -- Is_Fed - bit
        0,                      -- Is_State - bit
        1,                      -- Is_Local - bit
        1,                      -- Is_Symmetry - bit
        0,                      -- Is_Rate_Available - bit
        0,                      -- Is_Exclude_Billing - bit
        0,                      -- Is_Exclude_Eor - bit
        @max_sort_order_3 + 1,  -- Sort_Order - smallint
        '4270-00-00',           -- Rev_Gl_Acct - varchar(30)
        '5710-00-00',           -- Exp_Gl_Acct - varchar(30)
        '2470-WV-00',           -- Lia_Gl_Acct - varchar(30)
        NULL,                   -- Mastertax_Code - varchar(30)
        NULL,                   -- Wage_Base_Type - varchar(2)
        0,                      -- Is_Deleted - bit
        0,                      -- Update_Count - int
        GETDATE(),              -- Created_On - datetime
        GETDATE(),              -- Updated_On - datetime
        10347,                   -- Updated_By - int
		'US'					-- Country -varchar
        );
END;

-------------------------------------------------------------------------------------------------------------------------------------
IF NOT EXISTS
(
    SELECT 1
    FROM CapsPay.Pr_Tax_Type
    WHERE Tax_Type = '54-000-1555154-CITY-000'
)
BEGIN
    DECLARE @max_symmetry_id_4 INT =
            (
                SELECT MAX(Symmetry_Id)FROM CapsPay.Pr_Tax_Type
            );
    DECLARE @max_sort_order_4 INT =
            (
                SELECT MAX(Sort_Order)FROM CapsPay.Pr_Tax_Type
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
        Updated_By,
		Country
    )
    VALUES
    (   '54-000-1555154-CITY-000', -- Tax_Type - varchar(50)
        'Montgomery City Tax',   -- Description - varchar(255)
        @max_symmetry_id_4 + 1, -- Symmetry_Id - bigint
        NULL,                   -- Overhead_Type - varchar(10)
        NULL,                   -- Overhead_Type_Cc - varchar(10)
        NULL,                   -- Overhead_Type_Uf - varchar(10)
        'WV',                   -- State - varchar(2)
        0,                      -- Is_Employer - bit
        0,                      -- Is_Fed - bit
        0,                      -- Is_State - bit
        1,                      -- Is_Local - bit
        1,                      -- Is_Symmetry - bit
        0,                      -- Is_Rate_Available - bit
        0,                      -- Is_Exclude_Billing - bit
        0,                      -- Is_Exclude_Eor - bit
        @max_sort_order_4 + 1,  -- Sort_Order - smallint
        '4270-00-00',           -- Rev_Gl_Acct - varchar(30)
        '5710-00-00',           -- Exp_Gl_Acct - varchar(30)
        '2470-WV-00',           -- Lia_Gl_Acct - varchar(30)
        NULL,                   -- Mastertax_Code - varchar(30)
        NULL,                   -- Wage_Base_Type - varchar(2)
        0,                      -- Is_Deleted - bit
        0,                      -- Update_Count - int
        GETDATE(),              -- Created_On - datetime
        GETDATE(),              -- Updated_On - datetime
        10347,                   -- Updated_By - int
		'US'					-- Country -varchar
        );
END;
-------------------------------------------------------------------------------------------------------------------------------------
IF NOT EXISTS
(
    SELECT 1
    FROM CapsPay.Pr_Tax_Type
    WHERE Tax_Type = '54-000-1560582-CITY-000'
)
BEGIN
    DECLARE @max_symmetry_id_5 INT =
            (
                SELECT MAX(Symmetry_Id)FROM CapsPay.Pr_Tax_Type
            );
    DECLARE @max_sort_order_5 INT =
            (
                SELECT MAX(Sort_Order)FROM CapsPay.Pr_Tax_Type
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
        Updated_By,
		Country
    )
    VALUES
    (   '54-000-1560582-CITY-000', -- Tax_Type - varchar(50)
        'Romney City Tax',   -- Description - varchar(255)
        @max_symmetry_id_5 + 1, -- Symmetry_Id - bigint
        NULL,                   -- Overhead_Type - varchar(10)
        NULL,                   -- Overhead_Type_Cc - varchar(10)
        NULL,                   -- Overhead_Type_Uf - varchar(10)
        'WV',                   -- State - varchar(2)
        0,                      -- Is_Employer - bit
        0,                      -- Is_Fed - bit
        0,                      -- Is_State - bit
        1,                      -- Is_Local - bit
        1,                      -- Is_Symmetry - bit
        0,                      -- Is_Rate_Available - bit
        0,                      -- Is_Exclude_Billing - bit
        0,                      -- Is_Exclude_Eor - bit
        @max_sort_order_5 + 1,  -- Sort_Order - smallint
        '4270-00-00',           -- Rev_Gl_Acct - varchar(30)
        '5710-00-00',           -- Exp_Gl_Acct - varchar(30)
        '2470-WV-00',           -- Lia_Gl_Acct - varchar(30)
        NULL,                   -- Mastertax_Code - varchar(30)
        NULL,                   -- Wage_Base_Type - varchar(2)
        0,                      -- Is_Deleted - bit
        0,                      -- Update_Count - int
        GETDATE(),              -- Created_On - datetime
        GETDATE(),              -- Updated_On - datetime
        10347,                   -- Updated_By - int
		'US'					-- Country -varchar
        );
END;
-------------------------------------------------------------------------------------------------------------------------------------



UPDATE CapsPay.Pr_Tax_Type
SET Is_Exclude_Billing = 0,
    Is_Exclude_Eor = 0,
    Updated_By = 10347,
    Updated_On = GETDATE()
WHERE  Tax_Type IN ('39-000-1066324-CITY-000','39-000-1060860-CITY-000','39-000-1061115-CITY-000','39-000-1056446-CITY-000','39-000-1065370-CITY-000','39-000-1064966-CITY-000','39-000-1061427-CITY-000','54-000-1555932-CITY-000','54-000-1544587-CITY-000','42-129-1217318-LST-657103')
AND Is_Deleted=0;

--------------------------------------------------------------------------------------------------------------------------------------------



UPDATE CapsPay.Pr_Tax_Type
SET Description = 'Howard County IN Tax',
	Updated_By = 10347,
    Updated_On = GETDATE()
where Tax_Type='18-067-0000-CNTY-000'
AND Is_Deleted=0


UPDATE CapsPay.Pr_Tax_Type
SET Description = 'Jefferson County IN Tax',
	Updated_By = 10347,
    Updated_On = GETDATE()
where Tax_Type='18-077-0000-CNTY-000'
AND Is_Deleted=0


UPDATE CapsPay.Pr_Tax_Type
SET Description = 'Montgomery County IN Tax',
	Updated_By = 10347,
    Updated_On = GETDATE()
where Tax_Type='18-107-0000-CNTY-000'
AND Is_Deleted=0



UPDATE CapsPay.Pr_Tax_Type
SET Description = 'Washington County MD Tax',
	Updated_By = 10347,
    Updated_On = GETDATE()
where Tax_Type='24-043-0000-CNTY-000'
AND Is_Deleted=0


UPDATE CapsPay.Pr_Tax_Type
SET Description = 'New York Waterfront Payroll Tax',
	Updated_By = 10347,
    Updated_On = GETDATE()
where Tax_Type='36-000-0000-ER_POP-001'
AND Is_Deleted=0


UPDATE CapsPay.Pr_Tax_Type
SET Description = 'Alexander LSD (0501)',
	Updated_By = 10347,
    Updated_On = GETDATE()
where Tax_Type='39-000-0000-SCHL-0501'
AND Is_Deleted=0



UPDATE CapsPay.Pr_Tax_Type
SET Description = 'Wilmington CSD (1404)',
	Updated_By = 10347,
    Updated_On = GETDATE()
where Tax_Type='39-000-0000-SCHL-1404'
AND Is_Deleted=0


UPDATE CapsPay.Pr_Tax_Type
SET Description = 'Jackson OH City Tax',
	Updated_By = 10347,
    Updated_On = GETDATE()
where Tax_Type='39-000-1061427-CITY-000'
AND Is_Deleted=0



UPDATE CapsPay.Pr_Tax_Type
SET Description = 'Wilmington, Township of - LST - Wilmington Area S D (378003) (073)',
	Updated_By = 10347,
    Updated_On = GETDATE()
where Tax_Type='42-073-1216669-LST-378003'
AND Is_Deleted=0




UPDATE CapsPay.Pr_Tax_Type
SET Description = 'American Samoa Wage Tax',
	Updated_By = 10347,
    Updated_On = GETDATE()
where Tax_Type='60-000-0000-SIT-000'
AND Is_Deleted=0



UPDATE CapsPay.Pr_Tax_Type
SET Description = 'Trafford, Borough of - LST - Penn-Trafford S D (657103) (003)',
	Updated_By = 10347,
    Updated_On = GETDATE()
where Tax_Type='42-003-1217318-LST-657103'
AND Is_Deleted=0



UPDATE CapsPay.Pr_Tax_Type
SET Description = 'Trafford, Borough of - LST - Penn-Trafford S D (657103) (129)',
	Updated_By = 10347,
    Updated_On = GETDATE()
where Tax_Type='42-129-1217318-LST-657103'
AND Is_Deleted=0




-------------------------------------------------------------------------------------------------------------------END-------------


