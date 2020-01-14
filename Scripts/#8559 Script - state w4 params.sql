UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET    taxterminationdate = '2019-12-31'
WHERE  certificatelineno = ''
       AND stateabbrev = 'CO'
       AND stateno = '08'
       AND internalparmname IN ('FILINGSTATUS')
       AND taxterminationdate = '9999-12-31'

IF NOT EXISTS (SELECT 1
               FROM   CapsPay.Symmetry_Taxes_State_Parms
               WHERE  stateabbrev = 'CO'
                      AND stateno = '08'
                      AND certificatelineno = 'Form W-4, Step 1, Box (c)')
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
      VALUES (N'CO',
              N'08',
              N'Filing Status',
              N'FILINGSTATUS',
              N'^(S|M|MH|H)$',
              2,
              0,
              N'''S''-single, ''M''-married, ''MH''-married but w/h at higher single rate, or ''H''-head of household',
              N'Form W-4, Step 1, Box (c)',
              CAST(N'2020-01-01' AS DATE),
              CAST(N'9999-12-31' AS DATE),
              N'S=Single, M=Married, MH=Married but use single rate, H=head of household',
              N'S',
              0,
              N'''S''-Single or Married filing separately, ''M''-Married filing jointly, ''MH''-married but w/h at higher single rate, or ''H''-head of household.')
  END;

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET    taxterminationdate = '2019-12-31'
WHERE  certificatelineno = ''
       AND stateabbrev = 'ND'
       AND stateno = '38'
       AND internalparmname IN ('FILINGSTATUS')
       AND taxterminationdate = '9999-12-31'

IF NOT EXISTS (SELECT 1
               FROM   CapsPay.Symmetry_Taxes_State_Parms
               WHERE  stateabbrev = 'ND'
                      AND stateno = '38'
                      AND certificatelineno = 'Form W-4, Step 1 Box (c)')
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
      VALUES (N'ND',
              N'38',
              N'Filing Status',
              N'FILINGSTATUS',
              N'^(S|M|MH|H)$',
              2,
              0,
              N'''S''-single, ''M''-married,  ''MH''-married but w/h at higher single rate, or ''H''=head of household',
              N'Form W-4, Step 1 Box (c)',
              CAST(N'2020-01-01' AS DATE),
              CAST(N'9999-12-31' AS DATE),
              N'S=Single, M=Married, MH=Married but use single rate,H=head of household',
              N'S',
              1,
              N'''S''-single, ''M''-married,  ''MH''-married but w/h at higher single rate, or ''H''=head of household')
  END;

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET    taxterminationdate = '2019-12-31'
WHERE  certificatelineno = ''
       AND stateabbrev = 'SC'
       AND stateno = '45'
       AND internalparmname IN ('TOTALALLOWANCES')
       AND taxterminationdate = '9999-12-31'

IF NOT EXISTS (SELECT 1
               FROM   CapsPay.Symmetry_Taxes_State_Parms
               WHERE  stateabbrev = 'SC'
                      AND stateno = '45'
                      AND certificatelineno = 'Form SC W-4, Line 5')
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
      VALUES (N'SC',
              N'45',
              N'Total Allowances',
              N'TOTALALLOWANCES',
              N'^([0-9]+)$',
              1,
              0,
              N'The total number of allowances.',
              N'Form SC W-4, Line 5',
              CAST(N'2020-01-01' AS DATE),
              CAST(N'9999-12-31' AS DATE),
              NULL,
              N'0',
              1,
              N'The total number of allowances.')
  END; 
