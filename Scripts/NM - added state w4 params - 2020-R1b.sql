UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET    taxterminationdate = '2019-12-31'
WHERE  certificatelineno = ''
       AND stateabbrev = 'NM'
       AND stateno = '35'
       AND internalparmname IN ('FILINGSTATUS')
       AND taxterminationdate = '9999-12-31'

IF NOT EXISTS (SELECT 1
               FROM   CapsPay.Symmetry_Taxes_State_Parms
               WHERE  stateabbrev = 'NM'
                      AND certificatelineno = 'Form W-4, Box 3')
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
      VALUES (N'NM',
          N'35',
          N'Filing Status',
          N'FILINGSTATUS',
          N'^(S|M|MH|H)$',
          2,
          0,
          N'''S''-single, ''M''-married, ''MH''-married but w/h at higher single rate, or ''H''-head of household.',
          N'Form W-4, Box 3',
          CAST(0x90400B00 AS DATE),
          CAST(0xDAB93700 AS DATE),
          N'S=Single, M=Married, MH=Married but use single rate, H=Head of Household',
          N'S',
          0,
          N'''S''-single, ''M''-married, ''MH''-married but w/h at higher single rate, or ''H''-head of household.')
  END;

IF NOT EXISTS (SELECT 1
               FROM   CapsPay.Symmetry_Taxes_State_Parms
               WHERE  stateabbrev = 'NM'
                      AND stateno = '35'
					  AND internalparmname = '2020_W4')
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
      VALUES (N'NM',
          N'35',
          N'2020 W4',
          N'2020_W4',
          N'^(TRUE|FALSE)$',
          2,
          0,
          N'''TRUE''-using 2020 W4 or ''FALSE''',
          N'',
          CAST(0x90400B00 AS DATE),
          CAST(0xDAB93700 AS DATE),
          NULL,
          N'FALSE',
          0,
          N'''TRUE'' if employee wants to fill 2020_w4 and ''FALSE'' if employee wants to fill 2019 form')
  END; 
