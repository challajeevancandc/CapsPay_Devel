IF NOT EXISTS
(
    SELECT 1
    FROM CapsPay.Pr_Tax_Type
    WHERE Tax_Type = '39-000-0000-JEDD-160'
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
    (   '39-000-0000-JEDD-160', -- Tax_Type - varchar(50)
        'Bainbridge Twp. Aurora JEDD',   -- Description - varchar(255)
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
        '2490-OH-00',           -- Lia_Gl_Acct - varchar(30)
        NULL,                   -- Mastertax_Code - varchar(30)
        NULL,                   -- Wage_Base_Type - varchar(2)
        0,                      -- Is_Deleted - bit
        0,                      -- Update_Count - int
        GETDATE(),              -- Created_On - datetime
        GETDATE(),              -- Updated_On - datetime
        10347,                   -- Updated_By - int
    'US'          -- Country -varchar
        );
END;
-----------------------------------------------------------------------------------------------------------------------------------
IF NOT EXISTS
(
    SELECT 1
    FROM CapsPay.Pr_Tax_Type
    WHERE Tax_Type = '39-000-1084103-CITY-000'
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
    (   '39-000-1084103-CITY-000', -- Tax_Type - varchar(50)
        'Pitsburg City Tax',   -- Description - varchar(255)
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
        '2490-OH-00',           -- Lia_Gl_Acct - varchar(30)
        NULL,                   -- Mastertax_Code - varchar(30)
        NULL,                   -- Wage_Base_Type - varchar(2)
        0,                      -- Is_Deleted - bit
        0,                      -- Update_Count - int
        GETDATE(),              -- Created_On - datetime
        GETDATE(),              -- Updated_On - datetime
        10347,                   -- Updated_By - int
    'US'          -- Country -varchar
        );
END;
-----------------------------------------------------------------------------------------------------------------------------------
 UPDATE CapsPay.Pr_Tax_Type
SET Is_Exclude_Billing = 0,
    Is_Exclude_Eor = 0,
    Updated_By = 10347,
    Updated_On = GETDATE()
WHERE  Tax_Type IN ('39-000-1061521-CITY-000','01-000-153101-CITY-000','42-075-1216673-LST-385003','42-071-1216635-LST-365203','42-049-1216419-LST-253903','42-001-1215790-LST-013753',
'42-001-1215790-LST-015203','42-041-1215152-LST-219002','42-079-1216730-LST-401403','42-097-1216928-LST-496503','42-029-1215078-LST-467303','42-025-1215051-LST-136603',
'42-123-1217398-LST-628302','42-003-1214841-LST-026002','42-003-1214841-LST-656502');