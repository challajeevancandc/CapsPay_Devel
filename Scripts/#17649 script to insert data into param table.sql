IF NOT EXISTS
(
    SELECT *
    FROM CapsPay.Symmetry_Taxes_State_Parms
    WHERE uTaxID = '19-000-0000-SIT-000'
          AND internalparmname = 'TOTAL_ALLOWANCE_VALUE'
)
BEGIN
    INSERT CapsPay.Symmetry_Taxes_State_Parms
    (
        stateabbrev,
        stateno,
        description,
        internalparmname,
        regex,
        regextype,
        internaluseonly,
        regexdescription,
        certificatelineno,
        taxactivationdate,
        taxterminationdate,
        listvalues,
        defaultvalue,
        sortorder,
        helptext,
        uTaxID,
        regexoverride,
        datatype,
        isoptional,
        originalstatemiscparm
    )
    VALUES
    (   'IA',                                                          -- stateabbrev - varchar(10)
        19,                                                            -- stateno - char(2)
        'Total Allowance Amount',                                      -- description - varchar(128)
        'TOTAL_ALLOWANCE_VALUE',                                       -- internalparmname - varchar(128)
        '^([0-9]+([.][0-9]{0,2})?)$',                                  -- regex - varchar(512)
        1,                                                             -- regextype - smallint
        0,                                                             -- internaluseonly - smallint
        'The total withholding allowance dollar amount from Form W-4', -- regexdescription - varchar(512)
        'Form W-4, Line 2',                                            -- certificatelineno - varchar(128)
        '2024-01-01',                                                  -- taxactivationdate - date
        '9999-12-31',                                                  -- taxterminationdate - date
        NULL,                                                          -- listvalues - varchar(5000)
        0,                                                             -- defaultvalue - varchar(30)
        4,                                                             -- sortorder - smallint
        'The total withholding allowance dollar amount from Form W-4', -- helptext - varchar(256)
        '19-000-0000-SIT-000',                                         -- uTaxID - varchar(50)
        NULL,                                                          -- regexoverride - varchar(512)
        2,                                                             -- datatype - smallint
        0,                                                             -- isoptional - tinyint
        1                                                              -- originalstatemiscparm - tinyint
        );
END;
ELSE
BEGIN
    SELECT 'Already Exists';
END;



