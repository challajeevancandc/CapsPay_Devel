IF NOT EXISTS (   SELECT 1
                    FROM CapsPay.Symmetry_Taxes_State_Parms
                   WHERE stateabbrev      = 'KY'
                     AND stateno          = '21'
                     AND internalparmname = 'EXEMPT')
BEGIN
    INSERT INTO CapsPay.Symmetry_Taxes_State_Parms (stateabbrev,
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
                                                    helptext)
    VALUES ('KY', -- stateAbbrev - varchar(10)
            '21', -- stateNo - char(2)
            'Exempt', -- description - varchar(128)
            'EXEMPT', -- internalParmName - varchar(128)
            '^(TRUE|FALSE)$', -- regex - varchar(512)
            2, -- regexType - smallint
            0, -- internalUseOnly - smallint
            'True or False', -- regexDescription - varchar(256)
            '', -- certificateLineNo - varchar(128)
            '1900-01-01', -- taxEffectiveDate - date
            '2099-12-31', -- taxTerminationDate - date
            NULL, -- listValues - varchar(512)
            'FALSE', -- defaultValue - varchar(30)
            99, -- sortOrder - smallint
            'True or False' -- helpText - varchar(256)
        );
END;

IF NOT EXISTS (   SELECT 1
                    FROM SymmetryTaxes..jurisdiction_parms
                   WHERE stateAbbrev      = 'KY'
                     AND stateNo          = '21'
                     AND internalParmName = 'EXEMPT')
BEGIN
    INSERT INTO SymmetryTaxes..jurisdiction_parms (stateAbbrev,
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
                                                   originalStateMiscParm)
    VALUES ('KY', -- stateAbbrev - varchar(10)
            '21', -- stateNo - char(2)
            'Exempt', -- description - varchar(128)
            'EXEMPT', -- internalParmName - varchar(128)
            '^(TRUE|FALSE)$', -- regex - varchar(512)
            NULL, -- regexOverride - varchar(512)
            2, -- regexType - smallint
            0, -- internalUseOnly - smallint
            'True or False', -- regexDescription - varchar(256)
            '', -- certificateLineNo - varchar(128)
            '1900-01-01', -- taxEffectiveDate - date
            '2099-12-31', -- taxTerminationDate - date
            NULL, -- listValues - varchar(512)
            'FALSE', -- defaultValue - varchar(30)
            99, -- sortOrder - smallint
            'True or False', -- helpText - varchar(256)
            '21-000-0000-SIT-000', -- uTaxID - varchar(30)
            2, -- dataType - smallint
            0, -- isOptional - smallint
            1 -- originalStateMiscParm - smallint
        );
END;
IF NOT EXISTS (   SELECT 1
                    FROM SymmetryTaxes..jurisdiction_parms
                   WHERE stateAbbrev      = 'HI'
                     AND stateNo          = '15'
                     AND internalParmName = 'EXEMPT')
BEGIN
    INSERT INTO SymmetryTaxes..jurisdiction_parms (stateAbbrev,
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
                                                   originalStateMiscParm)
    VALUES ('HI', -- stateAbbrev - varchar(10)
            '15', -- stateNo - char(2)
            'Military Exempt', -- description - varchar(128)
            'EXEMPT', -- internalParmName - varchar(128)
            '^(TRUE|FALSE)$', -- regex - varchar(512)
            NULL, -- regexOverride - varchar(512)
            2, -- regexType - smallint
            0, -- internalUseOnly - smallint
            'True or False', -- regexDescription - varchar(256)
            '', -- certificateLineNo - varchar(128)
            '2010-01-01', -- taxEffectiveDate - date
            '2099-12-31', -- taxTerminationDate - date
            NULL, -- listValues - varchar(512)
            'FALSE', -- defaultValue - varchar(30)
            99, -- sortOrder - smallint
            'True or False', -- helpText - varchar(256)
            '15-000-0000-SIT-000', -- uTaxID - varchar(30)
            3, -- dataType - smallint
            0, -- isOptional - smallint
            1 -- originalStateMiscParm - smallint
        );
END;

IF NOT EXISTS (   SELECT 1
                    FROM SymmetryTaxes..jurisdiction_parms
                   WHERE stateAbbrev      = 'HI'
                     AND stateNo          = '15'
                     AND internalParmName = 'NONRESCERTIFICATE')
BEGIN
    INSERT INTO SymmetryTaxes..jurisdiction_parms (stateAbbrev,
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
                                                   originalStateMiscParm)
    VALUES ('HI',        -- stateAbbrev - varchar(10)
			'15',        -- stateNo - char(2)
			'Non Resident Certificate',        -- description - varchar(128)
			'NONRESCERTIFICATE',        -- internalParmName - varchar(128)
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
			'15-000-0000-SIT-000',        -- uTaxID - varchar(30)
			3,         -- dataType - smallint
			0,         -- isOptional - smallint
			1         -- originalStateMiscParm - smallint
        );
END;