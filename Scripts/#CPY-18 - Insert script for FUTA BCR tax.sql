SELECT
    *
INTO
    #tmp
FROM
    CapsPay.Pr_Tax_Type
WHERE
    Tax_Type = '00-000-0000-ER_FUTA-SUP';


UPDATE
    #tmp
SET
    Tax_Type = '00-000-0000-ER_FUTA-SUP-BCR',
    Description = 'SUPPLEMENTAL FUTA BCR';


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
            SELECT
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
            FROM
                #tmp;