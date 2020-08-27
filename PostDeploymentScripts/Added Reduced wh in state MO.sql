IF NOT EXISTS ( SELECT  1
                FROM    CapsPay.Symmetry_Taxes_State_Parms
                WHERE   stateabbrev = 'MO'
                        AND description = 'Reduced Withholding Amount'
                        AND internalparmname = 'REDUCED_WH_AMT' )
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
        VALUES  ( N'MO',
                  N'29',
                  N'Reduced Withholding Amount',
                  N'REDUCED_WH_AMT',
                  N'^([0-9]+([.][0-9]{0,2})?)$',
                  1,
                  0,
                  N'Reduced withholding amount for Missouri',
                  N'Form MO W-4, Line 3',
                  CAST(N'2019-01-01' AS DATE),
                  CAST(N'9999-12-31' AS DATE),
                  NULL,
                  N'0.0',
                  5,
                  N'The reduced withholding amount from line 3 of form MO W-4'
                );
    END; 


UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET    listvalues = 'S=Single  or Married Spouse Works or Married Filing Separate, M=Married, H=Head of Household'
WHERE  stateabbrev = 'MO'
       AND stateno = '29'
	   AND regex = '^(S|M|H)$'
	   AND listvalues = 'S=Single or Married Spouse Works or Married Filing Separate, M=Married, H=Head of Household'
       AND internalparmname = 'FILINGSTATUS';