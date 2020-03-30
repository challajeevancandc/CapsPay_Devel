UPDATE  CapsPay.Symmetry_Taxes_State_Parms
SET     taxterminationdate = '2014-12-31'
WHERE   stateabbrev = 'DC'
        AND stateno = '11'
        AND internalparmname = 'FILINGSTATUS'
        AND certificatelineno = '';

IF NOT EXISTS ( SELECT  1
                FROM    CapsPay.Symmetry_Taxes_State_Parms
                WHERE   stateabbrev = 'DC'
                        AND stateno = '11'
                        AND internalparmname = 'FILINGSTATUS'
						AND certificatelineno != '' )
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
	(N'DC', 
	N'11', 
	N'Filing Status', 
	N'FILINGSTATUS', 
	N'^(S|MJ|MDS|MS|H|SS)$', 
	2, 
	0,
	N'''S''=Single, ''MJ''=Married or Domestic partners filing jointly, ''MDS''=Married or Domestic partners filing separately on same return, ''MS''=Married Filing Separately, ''H''=Head of Household, ''SS''=Surviving Spouse',
	N'Form D-4, Number 1', 
	CAST(N'2015-01-01' AS DATE), 
	CAST(N'9999-12-31' AS DATE),
	N'S=Single, MJ=Married or Domestic partners filing jointly, MDS=Married or Domestic partners filing separately on same return, MS=Married Filing Separately, H=Head of Household, SS=Surviving Spouse',
	N'S', 
	0,
	N'''S''=Single, ''MJ''=Married or Domestic partners filing jointly, ''MDS''=Married or Domestic partners filing separately on same return, ''MS''=Married Filing Separately, ''H''=Head of Household, ''SS''=Surviving Spouse'
)
END;