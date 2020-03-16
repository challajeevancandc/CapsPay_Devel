IF NOT EXISTS ( SELECT  1
                FROM    CapsPay.Symmetry_Taxes_State_Parms
                WHERE   stateabbrev = 'MD'
                        AND stateno = '24'
                        AND internalparmname = 'PA_RESIDENT_EXEMPTION' )
    BEGIN
        INSERT  [CapsPay].[Symmetry_Taxes_State_Parms]
                ( [stateAbbrev],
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
        VALUES  ( N'MD',
                  N'24',
                  N'Maryland State Tax Exemption for PA residents',
                  N'PA_RESIDENT_EXEMPTION',
                  N'^(TRUE|FALSE)$',
                  2,
                  0,
                  N'''True'' or ''False''',
                  N'Form MW507, Line 5',
                  CAST(N'1900-01-01' AS DATE),
                  CAST(N'9999-12-31' AS DATE),
                  NULL,
                  N'FALSE',
                  0,
                  N'''True'' or ''False'''
                );
    END;

IF NOT EXISTS ( SELECT  1
                FROM    CapsPay.Symmetry_Taxes_State_Parms
                WHERE   stateabbrev = 'NM'
                        AND stateno = '35'
                        AND internalparmname = 'DEDUCTIONS' )
    BEGIN
        INSERT  [CapsPay].[Symmetry_Taxes_State_Parms]
                ( [stateAbbrev],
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
        VALUES  ( N'NM',
                  N'35',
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
                );
    END;

UPDATE  CapsPay.Symmetry_Taxes_State_Parms
SET     taxterminationdate = '2019-12-31'
WHERE   stateabbrev = 'MO'
        AND stateno = '29'
        AND internalparmname = 'FILINGSTATUS'
        AND certificatelineno = '';

IF NOT EXISTS ( SELECT  1
                FROM    CapsPay.Symmetry_Taxes_State_Parms
                WHERE   stateabbrev = 'MO'
                        AND stateno = '29'
                        AND internalparmname = 'FILINGSTATUS'
						AND certificatelineno != '' )
    BEGIN
        INSERT  [CapsPay].[Symmetry_Taxes_State_Parms]
                ( [stateAbbrev],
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
        VALUES  ( N'MO',
                  N'29',
                  N'Filing Status',
                  N'FILINGSTATUS',
                  N'^(S|M|H)$',
                  2,
                  0,
                  N'''S''-single or married spouse works or married filing separate, ''M''-married, or ''H''-head of household.',
                  N'Form MO W-4, Line 1',
                  CAST(N'2020-01-01' AS DATE),
                  CAST(N'9999-12-31' AS DATE),
                  N'S=Single or Married Spouse Works or Married Filing Separate, M=Married, H=Head of Household',
                  N'S',
                  0,
                  N'''S''-single or married spouse works or married filing separate, ''M''-married, or ''H''-head of household.'
                );
    END;