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

IF NOT EXISTS (SELECT 1
               FROM   SymmetryTaxes..jurisdiction_parms
               WHERE  stateAbbrev = 'CA'
                      AND stateNo = '06'
                      AND internalParmName = 'TOTALALLOWANCES' )
BEGIN
INSERT [SymmetryTaxes]..[jurisdiction_parms]
(
    [stateAbbrev],
    [stateNo],
    [description],
    [internalParmName],
    [regex],
    [regexOverride],
    [regexType],
    [internalUseOnly],
    [regexDescription],
    [certificateLineNo],
    [taxEffectiveDate],
    [taxTerminationDate],
    [listValues],
    [defaultValue],
    [sortOrder],
    [helpText],
    [uTaxID],
    [dataType],
    [isOptional],
    [originalStateMiscParm]
)
VALUES
(
	N'CA', 
	N'06', 
	N'Total Allowances', 
	N'TOTALALLOWANCES', 
	N'^([0-9]+)$', 
	NULL, 
	1, 
	0, 
	N'The total number of allowances.',
	N'Form DE 4, Line 1', 
	CAST(N'2020-01-01' AS DATE), 
	CAST(N'9999-12-31' AS DATE), 
	NULL, 
	N'0', 
	1, 
	N'The total number of allowances.', 
	N'06-000-0000-SIT-000', 
	1, 
	0, 
	1
);
END;