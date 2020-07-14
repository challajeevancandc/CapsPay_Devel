IF NOT EXISTS ( SELECT  1
                FROM    CapsPay.Symmetry_Taxes_State_Parms
                WHERE   stateabbrev = 'NM'
                        AND description = 'Other Income'
                        AND internalparmname = 'OTHER_INCOME' )
    BEGIN
        INSERT  [CapsPay].[Symmetry_Taxes_State_Parms]
                ( [stateabbrev],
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
        VALUES  ( N'NM',
                  N'35',
                  N'Other Income',
                  N'OTHER_INCOME',
                  N'^([0-9]+([.][0-9]{0,2})?)$',
                  1,
                  0,
                  N'Other Income from W4 Step 4 (b)',
                  N'Form W-4, Step 4 Box (c)',
                  CAST(N'2020-01-01' AS DATE),
                  CAST(N'9999-12-31' AS DATE),
                  NULL,
                  N'0.0',
                  5,
                  N'Other Income from W4 Step 4 (b)'
                );
    END;


UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET    regex = '^(S|M|H|MH)$',
       regexdescription = 'S-single or head of household, M-married, H-head of household, or MH-married but w/h at higher single rate.',
       listvalues = 'S=Single  or Head of household, M=Married, H=Head of Household, MH=Married but use single rate',
       helptext = 'S-single or head of household, M-married, H-head of household, or MH-married but w/h at higher single rate.'
WHERE  stateabbrev = 'NY'
       AND stateno = '36'
       AND internalparmname = 'FILINGSTATUS';