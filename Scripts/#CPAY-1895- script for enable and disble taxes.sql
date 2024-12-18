UPDATE CapsPay.Pr_Tax_Type
SET Is_Exclude_Billing = 0,
    Is_Exclude_Eor = 0,
    Updated_By = 10347,
    Updated_On = GETDATE()
WHERE  Tax_Type IN ('39-000-1064461-CITY-000','39-000-1060984-CITY-000','39-000-1047633-CITY-000');
----------------------------------------------------------------------------------------------------------------------------------
IF NOT EXISTS
(
    SELECT 1
    FROM CapsPay.Pr_Tax_Type
    WHERE Tax_Type = '10-000-0000-ER_FLI-000'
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
    (   '10-000-0000-ER_FLI-000', -- Tax_Type - varchar(50)
        'Delaware Employer Paid Family and Medical Leave',   -- Description - varchar(255)
        @max_symmetry_id_1 + 1, -- Symmetry_Id - bigint
        NULL,                   -- Overhead_Type - varchar(10)
        NULL,                   -- Overhead_Type_Cc - varchar(10)
        NULL,                   -- Overhead_Type_Uf - varchar(10)
        'DE',                   -- State - varchar(2)
        1,                      -- Is_Employer - bit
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
        '2490-DE-00',           -- Lia_Gl_Acct - varchar(30)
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
    WHERE Tax_Type = '10-000-0000-FLI-000'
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
    (   '10-000-0000-FLI-000', -- Tax_Type - varchar(50)
        'Delaware Employee Paid Family and Medical Leave',   -- Description - varchar(255)
        @max_symmetry_id_2 + 1, -- Symmetry_Id - bigint
        NULL,                   -- Overhead_Type - varchar(10)
        NULL,                   -- Overhead_Type_Cc - varchar(10)
        NULL,                   -- Overhead_Type_Uf - varchar(10)
        'DE',                   -- State - varchar(2)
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
        '2490-DE-00',           -- Lia_Gl_Acct - varchar(30)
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
    WHERE Tax_Type = '23-000-0000-ER_FLI-000'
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
    (   '23-000-0000-ER_FLI-000', -- Tax_Type - varchar(50)
        'Maine Employer Paid Family and Medical Leave',   -- Description - varchar(255)
        @max_symmetry_id_3 + 1, -- Symmetry_Id - bigint
        NULL,                   -- Overhead_Type - varchar(10)
        NULL,                   -- Overhead_Type_Cc - varchar(10)
        NULL,                   -- Overhead_Type_Uf - varchar(10)
        'ME',                   -- State - varchar(2)
        1,                      -- Is_Employer - bit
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
        '2460-ME-00',           -- Lia_Gl_Acct - varchar(30)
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
---------------------------------------------------------------------------------------------------------------------------
IF NOT EXISTS
(
    SELECT 1
    FROM CapsPay.Pr_Tax_Type
    WHERE Tax_Type = '23-000-0000-FLI-000'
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
    (   '23-000-0000-FLI-000', -- Tax_Type - varchar(50)
        'Maine Employee Paid Family and Medical Leave',   -- Description - varchar(255)
        @max_symmetry_id_4 + 1, -- Symmetry_Id - bigint
        NULL,                   -- Overhead_Type - varchar(10)
        NULL,                   -- Overhead_Type_Cc - varchar(10)
        NULL,                   -- Overhead_Type_Uf - varchar(10)
        'ME',                   -- State - varchar(2)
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
        '2460-ME-00',           -- Lia_Gl_Acct - varchar(30)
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