IF NOT EXISTS (SELECT 1
               FROM   CapsPay.Symmetry_Taxes_State_Parms
               WHERE  stateAbbrev = 'CA'
                      AND stateNo = '06'
                      AND internalParmName = 'TOTALALLOWANCES' )
BEGIN
INSERT [CapsPay].[Symmetry_Taxes_State_Parms]
    (
        [stateabbrev],
        [stateno],
        [description],
        [internalparmname],
        [regex],
        [regextype],
        [internaluseonly],
        [regexdescription],
        [certificatelineno],
        [taxactivationdate],
        [taxterminationdate],
        [listvalues],
        [defaultvalue],
        [sortorder],
        [helptext]
    )
VALUES
    (
        N'CA', 
		N'06', 
		N'Total Allowances', 
		N'TOTALALLOWANCES', 
		N'^([0-9]+)$', 
		1, 
		0,
        N'The total number of allowances.', 
		N'Form DE 4, Line 1', 
		CAST(N'2020-01-01' AS DATE),
        CAST(N'9999-12-31' AS DATE), 
		NULL, 
		N'0', 
		1, 
		N'The total number of allowances.'
    );
END;

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET    internalparmname = 'REDUCED_WH_AMT',
       certificatelineno = 'Form CT-W4, Number 3'
WHERE  stateabbrev = 'CT'
       AND stateno = '09'
       AND internalparmname = 'REDUCEDWITHHOLDING';

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET    taxterminationdate = '2019-12-31'
WHERE  stateabbrev = 'GU'
       AND stateno = '66'
       AND internalparmname = 'FILINGSTATUS';

IF NOT EXISTS (SELECT 1
               FROM   CapsPay.Symmetry_Taxes_State_Parms
               WHERE  stateAbbrev = 'GU'
                      AND stateNo = '66'
                      AND internalParmName = 'FILINGSTATUS' 
					  AND certificatelineno != '')
BEGIN
INSERT [CapsPay].[Symmetry_Taxes_State_Parms]
    (
        [stateAbbrev],
        [stateNo],
        [description],
        [internalParmName],
        [regex],
        [regexType],
        [internalUseOnly],
        [regexDescription],
        [certificateLineNo],
        [taxactivationdate],
        [taxTerminationDate],
        [listValues],
        [defaultValue],
        [sortOrder],
        [helpText]
    )
VALUES
    (
        N'GU', 
		N'66', 
		N'Filing Status', 
		N'FILINGSTATUS', 
		N'^(S|M|H)$', 
		2, 
		0,
        N'''S''-single, ''M''-married, or ''H''-head of household.', 
		N'Form W-4, Step 1 Box (c)',
        CAST(N'2020-01-01' AS DATE), 
		CAST(N'9999-12-31' AS DATE), 
		N'S=Single, M=Married, H=head of household', 
		N'S', 
		1,
        N'''S''-single, ''M''-married, or ''H''-head of household.'
    );
END;

IF NOT EXISTS (SELECT 1
               FROM   CapsPay.Symmetry_Taxes_State_Parms
               WHERE  stateAbbrev = 'GU'
                      AND stateNo = '66'
                      AND internalParmName IN ('2020_W4','OTHER_INCOME','DEDUCTIONS','DEPENDENTS_AMT','TWO_JOBS') )
BEGIN
INSERT [CapsPay].[Symmetry_Taxes_State_Parms]
    (
        [stateAbbrev],
        [stateNo],
        [description],
        [internalParmName],
        [regex],
        [regexType],
        [internalUseOnly],
        [regexDescription],
        [certificateLineNo],
        [taxactivationdate],
        [taxTerminationDate],
        [listValues],
        [defaultValue],
        [sortOrder],
        [helpText]
    )
VALUES
    (
        N'GU', 
		N'66', 
		N'2020 W4', 
		N'2020_W4', 
		N'^(TRUE|FALSE)$',
		2, 
		0, 
		N'''TRUE''-using 2020 W4 or ''FALSE''',
        N'', 
		CAST(N'2020-01-01' AS DATE), 
		CAST(N'9999-12-31' AS DATE), 
		NULL, 
		N'FALSE', 
		0,
        N'''TRUE'' if employee wants to fill 2020_w4 and ''FALSE'' if employee wants to fill 2019 form'
    ),
    (
        N'GU', 
		N'66', 
		N'Other Income', 
		N'OTHER_INCOME', 
		N'^([0-9]+([.][0-9]{0,2})?)$',
		1, 
		0,
        N'Other income from W4 Step 4 (a)', 
		N'Form W-4, Step 4 Box (a)', 
		CAST(N'2020-01-01' AS DATE),
        CAST(N'9999-12-31' AS DATE), 
		NULL, 
		N'0.0', 
		4, 
		N'Other income from W4 Step 4 (a)'
    ),
    (
        N'GU', 
		N'66', 
		N'Deductions', 
		N'DEDUCTIONS', 
		N'^([0-9]+([.][0-9]{0,2})?)$', 
		1, 
		0,
        N'Deductions from W4 Step 4 (b)', 
		N'Form W-4, Step 4 Box (b)', 
		CAST(N'2020-01-01' AS DATE),
        CAST(N'9999-12-31' AS DATE), 
		NULL, 
		N'0.0', 
		5, 
		N'Deductions from W4 Step 4 (b)'
    ),
    (
        N'GU', 
		N'66', 
		N'Dependent Amount', 
		N'DEPENDENTS_AMT', 
		N'^([0-9]+([.][0-9]{0,2})?)$', 
		1, 
		0,
        N'Dependent amount from W4 Step 3', 
		N'Form W-4, Step 3', 
		CAST(N'2020-01-01' AS DATE),
        CAST(N'9999-12-31' AS DATE), 
		NULL, 
		N'0.0', 
		3, 
		N'Dependent amount from W4 Step 3'
    ),
    (
        N'GU', 
		N'66', 
		N'Two Jobs', 
		N'TWO_JOBS', 
		N'^(TRUE|FALSE)$', 
		2, 
		0, 
		N'''TRUE''-has two jobs or ''FALSE''',
        N'Form W-4, Step 2 Box (c)', 
		CAST(N'2020-01-01' AS DATE), 
		CAST(N'9999-12-31' AS DATE), 
		NULL, 
		N'FALSE', 
		2,
        N'Set to ''TRUE'' if W4 Box 2 (c) is checked.'
    );
END;

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET    taxterminationdate = '2019-12-31'
WHERE  stateabbrev = 'MP'
       AND stateno = '69'
       AND internalparmname = 'FILINGSTATUS';

IF NOT EXISTS (SELECT 1
               FROM   CapsPay.Symmetry_Taxes_State_Parms
               WHERE  stateAbbrev = 'MP'
                      AND stateNo = '69'
                      AND internalParmName = 'FILINGSTATUS' 
					  AND certificatelineno != '')
BEGIN
INSERT [CapsPay].[Symmetry_Taxes_State_Parms]
    (
        [stateAbbrev],
        [stateNo],
        [description],
        [internalParmName],
        [regex],
        [regexType],
        [internalUseOnly],
        [regexDescription],
        [certificateLineNo],
        [taxactivationdate],
        [taxTerminationDate],
        [listValues],
        [defaultValue],
        [sortOrder],
        [helpText]
    )
VALUES
    (
        N'MP', 
		N'69', 
		N'Filing Status', 
		N'FILINGSTATUS', 
		N'^(S|M|H)$', 
		2, 
		0,
        N'''S''-single, ''M''-married, or ''H''-head of household.',
        N'Form W-4, Step 1 Box (c)', 
		CAST(N'2020-01-01' AS DATE),
        CAST(N'9999-12-31' AS DATE),
        N'S=Single, M=Married, H=head of household', N'S', 
		1,
        N'''S''-single, ''M''-married, or ''H''-head of household.'
    );
END;

IF NOT EXISTS (SELECT 1
               FROM   CapsPay.Symmetry_Taxes_State_Parms
               WHERE  stateAbbrev = 'MP'
                      AND stateNo = '69'
                      AND internalParmName IN ('2020_W4','OTHER_INCOME','DEDUCTIONS','DEPENDENTS_AMT','TWO_JOBS') )
BEGIN
INSERT [CapsPay].[Symmetry_Taxes_State_Parms]
    (
        [stateAbbrev],
        [stateNo],
        [description],
        [internalParmName],
        [regex],
        [regexType],
        [internalUseOnly],
        [regexDescription],
        [certificateLineNo],
        [taxactivationdate],
        [taxTerminationDate],
        [listValues],
        [defaultValue],
        [sortOrder],
        [helpText]
    )
VALUES
    (
        N'MP', 
		N'69', 
		N'2020 W4', 
		N'2020_W4', 
		N'^(TRUE|FALSE)$', 
		2, 
		0, 
		N'''TRUE''-using 2020 W4 or ''FALSE''',
        N'', 
		CAST(N'2020-01-01' AS DATE), 
		CAST(N'9999-12-31' AS DATE), 
		NULL, 
		N'FALSE', 
		0,
        N'''TRUE'' if employee wants to fill 2020_w4 and ''FALSE'' if employee wants to fill 2019 form'
    ),
    (
        N'MP', 
		N'69', 
		N'Other Income', 
		N'OTHER_INCOME', 
		N'^([0-9]+([.][0-9]{0,2})?)$', 
		1, 
		0,
        N'Other income from W4 Step 4 (a)', 
		N'Form W-4, Step 4 Box (a)', 
		CAST(N'2020-01-01' AS DATE),
        CAST(N'9999-12-31' AS DATE), 
		NULL, 
		N'0.0', 
		4, 
		N'Other income from W4 Step 4 (a)'
    ),
    (
        N'MP', 
		N'69', 
		N'Deductions', 
		N'DEDUCTIONS', 
		N'^([0-9]+([.][0-9]{0,2})?)$', 
		1, 
		0,
        N'Deductions from W4 Step 4 (b)', 
		N'Form W-4, Step 4 Box (b)', 
		CAST(N'2020-01-01' AS DATE),
        CAST(N'9999-12-31' AS DATE), 
		NULL, 
		N'0.0', 
		5, 
		N'Deductions from W4 Step 4 (b)'
    ),
    (
        N'MP', 
		N'69', 
		N'Dependent Amount', 
		N'DEPENDENTS_AMT', 
		N'^([0-9]+([.][0-9]{0,2})?)$', 
		1, 
		0,
        N'Dependent amount from W4 Step 3', 
		N'Form W-4, Step 3', 
		CAST(N'2020-01-01' AS DATE),
        CAST(N'9999-12-31' AS DATE), 
		NULL, 
		N'0.0', 
		3, 
		N'Dependent amount from W4 Step 3'
    ),
    (
        N'MP', 
		N'69', 
		N'Two Jobs', 
		N'TWO_JOBS', 
		N'^(TRUE|FALSE)$', 
		2, 
		0, 
		N'''TRUE''-has two jobs or ''FALSE''',
        N'Form W-4, Step 2 Box (c)', 
		CAST(N'2020-01-01' AS DATE), 
		CAST(N'9999-12-31' AS DATE), 
		NULL, 
		N'FALSE', 
		2,
        N'Set to ''TRUE'' if W4 Box 2 (c) is checked.'
    );
END;

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET    taxterminationdate = '2019-12-31'
WHERE  stateabbrev = 'VT'
       AND stateno = '50'
       AND internalparmname = 'FILINGSTATUS';

IF NOT EXISTS (SELECT 1
               FROM   CapsPay.Symmetry_Taxes_State_Parms
               WHERE  stateAbbrev = 'VT'
                      AND stateNo = '50'
                      AND internalParmName = 'FILINGSTATUS'
					  AND certificatelineno != '')
BEGIN
INSERT [CapsPay].[Symmetry_Taxes_State_Parms]
    (
        [stateAbbrev],
        [stateNo],
        [description],
        [internalParmName],
        [regex],
        [regexType],
        [internalUseOnly],
        [regexDescription],
        [certificateLineNo],
        [taxactivationdate],
        [taxTerminationDate],
        [listValues],
        [defaultValue],
        [sortOrder],
        [helpText]
    )
VALUES
    (
        N'VT', 
		N'50', 
		N'Filing Status', 
		N'FILINGSTATUS', 
		N'^(S|MJ|MS|MH)$', 
		2, 
		0,
        N'''S''-single, ''MJ''-married/civil union filing jointly, ''MS''-married/civil union filing separately, ''MH''-married, but w/h at higher single rate.',
        N'Form W-4VT, Filing Status', 
		CAST(N'2020-01-01' AS DATE), 
		CAST(N'9999-12-31' AS DATE),
        N'S=Single, MJ=Married/Civil Union filing jointly, MS=Married/Civil Union filing separately, MH=Married but use single rate',
        N'S', 
		1,
        N'''S''-single, ''MJ''-married/civil union filing jointly, ''MS''-married/civil union filing separately, ''MH''-married, but w/h at higher single rate.'
    );
END;


UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET    taxterminationdate = '2019-12-31'
WHERE  stateabbrev = 'VI'
       AND stateno = '78'
       AND internalparmname = 'FILINGSTATUS';

IF NOT EXISTS (SELECT 1
               FROM   CapsPay.Symmetry_Taxes_State_Parms
               WHERE  stateAbbrev = 'VI'
                      AND stateNo = '78'
                      AND internalParmName = 'FILINGSTATUS'
					  AND certificatelineno != '')
BEGIN
INSERT [CapsPay].[Symmetry_Taxes_State_Parms]
    (
        [stateAbbrev],
        [stateNo],
        [description],
        [internalParmName],
        [regex],
        [regexType],
        [internalUseOnly],
        [regexDescription],
        [certificateLineNo],
        [taxactivationdate],
        [taxTerminationDate],
        [listValues],
        [defaultValue],
        [sortOrder],
        [helpText]
    )
VALUES
    (
        N'VI', 
		N'78', 
		N'Filing Status', 
		N'FILINGSTATUS', 
		N'^(S|M|H)$',
		2, 
		0,
		N'''S''-single, ''M''-married, or ''H''-head of household.',
		N'Form W-4, Step 1 Box (c)',
		CAST(N'2020-01-01' AS DATE),
		CAST(N'9999-12-31' AS DATE),
		N'S=Single, M=Married, H=head of household', 
		N'S', 
		1,
		N'''S''-single, ''M''-married, or ''H''-head of household.'
    );
END;

IF NOT EXISTS (SELECT 1
               FROM   CapsPay.Symmetry_Taxes_State_Parms
               WHERE  stateAbbrev = 'VI'
                      AND stateNo = '78'
                      AND internalParmName IN ('2020_W4','OTHER_INCOME','DEDUCTIONS','DEPENDENTS_AMT','TWO_JOBS') )
BEGIN
INSERT [CapsPay].[Symmetry_Taxes_State_Parms]
    (
        [stateAbbrev],
        [stateNo],
        [description],
        [internalParmName],
        [regex],
        [regexType],
        [internalUseOnly],
        [regexDescription],
        [certificateLineNo],
        [taxactivationdate],
        [taxTerminationDate],
        [listValues],
        [defaultValue],
        [sortOrder],
        [helpText]
    )
VALUES
    (
        N'VI', 
		N'78', 
		N'2020 W4', 
		N'2020_W4', 
		N'^(TRUE|FALSE)$', 
		2, 
		0, 
		N'''TRUE''-using 2020 W4 or ''FALSE''',
        N'', 
		CAST(N'2020-01-01' AS DATE), 
		CAST(N'9999-12-31' AS DATE), 
		NULL, 
		N'FALSE', 
		0,
        N'''TRUE'' if employee wants to fill 2020_w4 and ''FALSE'' if employee wants to fill 2019 form'
    ),
    (
        N'VI', 
		N'78', 
		N'Other Income', 
		N'OTHER_INCOME', 
		N'^([0-9]+([.][0-9]{0,2})?)$', 
		1, 
		0,
        N'Other income from W4 Step 4 (a)', N'Form W-4, Step 4 Box (a)', 
		CAST(N'2020-01-01' AS DATE),
        CAST(N'9999-12-31' AS DATE), 
		NULL, 
		N'0.0', 
		4, 
		N'Other income from W4 Step 4 (a)'
    ),
    (
        N'VI', 
		N'78', 
		N'Deductions', 
		N'DEDUCTIONS', 
		N'^([0-9]+([.][0-9]{0,2})?)$', 
		1, 
		0,
        N'Deductions from W4 Step 4 (b)', 
		N'Form W-4, Step 4 Box (b)', 
		CAST(N'2020-01-01' AS DATE),
        CAST(N'9999-12-31' AS DATE), 
		NULL, 
		N'0.0', 
		5, 
		N'Deductions from W4 Step 4 (b)'
    ),
    (
        N'VI',
		N'78', 
		N'Dependent Amount', 
		N'DEPENDENTS_AMT', 
		N'^([0-9]+([.][0-9]{0,2})?)$', 
		1, 
		0,
        N'Dependent amount from W4 Step 3', 
		N'Form W-4, Step 3', 
		CAST(N'2020-01-01' AS DATE),
        CAST(N'9999-12-31' AS DATE), 
		NULL, 
		N'0.0', 
		3, 
		N'Dependent amount from W4 Step 3'
    ),
    (
        N'VI', 
		N'78', 
		N'Two Jobs', 
		N'TWO_JOBS', 
		N'^(TRUE|FALSE)$', 
		2, 
		0, 
		N'''TRUE''-has two jobs or ''FALSE''',
        N'Form W-4, Step 2 Box (c)', 
		CAST(N'2020-01-01' AS DATE), 
		CAST(N'9999-12-31' AS DATE), 
		NULL, 
		N'FALSE', 
		2,
        N'Set to ''TRUE'' if W4 Box 2 (c) is checked.'
    );
END;