IF NOT EXISTS (   SELECT 1
                    FROM SymmetryTaxes..jurisdiction_parms
                   WHERE stateAbbrev      = 'MD'
                     AND stateNo          = '24'
                     AND internalParmName = 'EXEMPT')
BEGIN
INSERT INTO SymmetryTaxes..jurisdiction_parms
(
    stateAbbrev,
    stateNo,
    description,
    internalParmName,
    regex,
    regexOverride,
    regexType,
    internalUseOnly,
    regexDescription,
    certificateLineNo,
    taxEffectiveDate,
    taxTerminationDate,
    listValues,
    defaultValue,
    sortOrder,
    helpText,
    uTaxID,
    dataType,
    isOptional,
    originalStateMiscParm
)
VALUES
(   'MD',        -- stateAbbrev - varchar(10)
    '24',        -- stateNo - char(2)
    'Exempt',        -- description - varchar(128)
    'EXEMPT',        -- internalParmName - varchar(128)
    '^(TRUE|FALSE)$',        -- regex - varchar(512)
    NULL,        -- regexOverride - varchar(512)
    2,         -- regexType - smallint
    0,         -- internalUseOnly - smallint
    'True or False',        -- regexDescription - varchar(256)
    '',        -- certificateLineNo - varchar(128)
    '2010-01-01', -- taxEffectiveDate - date
    '2099-12-31', -- taxTerminationDate - date
    NULL,        -- listValues - varchar(512)
    'FALSE',        -- defaultValue - varchar(30)
    99,         -- sortOrder - smallint
    'True or False',        -- helpText - varchar(256)
    '24-000-0000-SIT-000',        -- uTaxID - varchar(30)
    3,         -- dataType - smallint
    0,         -- isOptional - smallint
    1         -- originalStateMiscParm - smallint
    )
END;