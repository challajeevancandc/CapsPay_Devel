INSERT INTO CapsPay.Symmetry_Taxes_State_Parms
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
    Is_Current_State_W4,
    uTaxID
)
VALUES
(   'CA',        -- stateabbrev - varchar(10)
    '06',   -- stateno - char(2)
    'Exempt Expriry',        -- description - varchar(128)
    'EXEMPTEXPIRY',        -- internalparmname - varchar(128)
    '^\d{4}\-(0?[1-9]|1[012])\-(0?[1-9]|[12][0-9]|3[01])$',        -- regex - varchar(512)
    1,   -- regextype - smallint
    1,   -- internaluseonly - smallint
    '',        -- regexdescription - varchar(512)
    '',        -- certificatelineno - varchar(128)
    GETDATE(), -- taxactivationdate - date
    '9999-12-31', -- taxterminationdate - date
    NULL,   -- listvalues - varchar(5000)
    NULL,   -- defaultvalue - varchar(30)
    0,   -- sortorder - smallint
    '',   -- helptext - varchar(256)
    1,   -- Is_Current_State_W4 - bit
    NULL    -- uTaxID - varchar(50)
    )