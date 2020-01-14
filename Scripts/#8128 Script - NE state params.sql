UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET    taxterminationdate = '2019-12-31'
WHERE  certificatelineno = ''
       AND stateabbrev = 'NE'
       AND stateno = '31'
       AND internalparmname IN ('FILINGSTATUS', 'TOTALALLOWANCES')
       AND taxterminationdate = '9999-12-31'

IF NOT EXISTS (SELECT 1
               FROM   CapsPay.Symmetry_Taxes_State_Parms
               WHERE  stateabbrev = 'NE'
                      AND certificatelineno = 'Form W-4N, Filing Status Box')
  BEGIN
      INSERT [CapsPay].[Symmetry_Taxes_State_Parms]
             ([stateabbrev],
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
              [helptext])
      VALUES (N'NE',
              N'31',
              N'Filing Status',
              N'FILINGSTATUS',
              N'^(S|M|MH)$',
              2,
              0,
              N'''S''-single, ''M''-married, or ''MH''-married but w/h at higher single rate.',
              N'Form W-4N, Filing Status Box',
              CAST(N'2020-01-01' AS DATE),
              CAST(N'9999-12-31' AS DATE),
              N'S=Single, M=Married, MH=Married but use single rate',
              N'S',
              0,
              N'''S''-single, ''M''-married, or ''MH''-married but w/h at higher single rate.')
  END;

IF NOT EXISTS (SELECT 1
               FROM   CapsPay.Symmetry_Taxes_State_Parms
               WHERE  stateabbrev = 'NE'
                      AND certificatelineno = 'Form W-4N, Line 1')
  BEGIN
      INSERT [CapsPay].[Symmetry_Taxes_State_Parms]
             ([stateabbrev],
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
              [helptext])
      VALUES (N'NE',
              N'31',
              N'Total Allowances',
              N'TOTALALLOWANCES',
              N'^([0-9]+)$',
              1,
              0,
              N'The total number of allowances.',
              N'Form W-4N, Line 1',
              CAST(N'2020-01-01' AS DATE),
              CAST(N'9999-12-31' AS DATE),
              NULL,
              N'0',
              1,
              N'The total number of allowances.')
  END; 
