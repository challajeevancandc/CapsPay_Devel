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
        Country,
        W2_Local
    )
VALUES
    (
        '17-000-0000-SIT-CORP', -- Tax_Type - varchar(50)
        'Illinois Crop Tax',    -- Description - varchar(255)
        -1,                     -- Symmetry_Id - bigint
        'OTHER',                -- Overhead_Type - varchar(10)
        'OTHER',                -- Overhead_Type_Cc - varchar(10)
        'OTHER',                -- Overhead_Type_Uf - varchar(10)
        'IL',                   -- State - varchar(2)
        0,                      -- Is_Employer - bit
        0,                      -- Is_Fed - bit
        1,                      -- Is_State - bit
        0,                      -- Is_Local - bit
        0,                      -- Is_Symmetry - bit
        0,                      -- Is_Rate_Available - bit
        1,                      -- Is_Exclude_Billing - bit
        0,                      -- Is_Exclude_Eor - bit
        580,                    -- Sort_Order - smallint
        '4270-00-00',           -- Rev_Gl_Acct - varchar(30)
        '5690-00-00',           -- Exp_Gl_Acct - varchar(30)
        '2460-IL-00',           -- Lia_Gl_Acct - varchar(30)
        'ILCORP',               -- Mastertax_Code - varchar(30)
        NULL,                   -- Wage_Base_Type - varchar(2)
        0,                      -- Is_Deleted - bit
        0,                      -- Update_Count - int
        GETDATE(),              -- Created_On - datetime
        NULL,                   -- Updated_On - datetime
        53042,                  -- Updated_By - int
        'US', NULL              -- Country - varchar(2)
    );