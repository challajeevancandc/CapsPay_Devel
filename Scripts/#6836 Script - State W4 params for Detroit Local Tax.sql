----- line 4
IF NOT EXISTS (SELECT 1
               FROM   CapsPay.Symmetry_Taxes_State_Parms
               WHERE  stateabbrev = 'MI'
                      AND stateno = '26'
                      AND internalparmname = 'SELFEXEMPTION')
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
      VALUES (N'MI',
              N'26',
              N'Self Exemption',
              N'SELFEXEMPTION',
              N'^([0-9]+)$',
              1,
              0,
              N'The number of dependent exemptions for yourself.',
              N'Form DW-4, Line 4',
              CAST(N'1900-01-01' AS DATE),
              CAST(N'9999-12-31' AS DATE),
              NULL,
              N'0',
              99,
              N'The number of dependent exemptions for yourslef.')
  END

----- line 5
IF NOT EXISTS (SELECT 1
               FROM   CapsPay.Symmetry_Taxes_State_Parms
               WHERE  stateabbrev = 'MI'
                      AND stateno = '26'
                      AND internalparmname = 'SPOUSEEXEMPTION')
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
      VALUES (N'MI',
              N'26',
              N'Spouse Exemption',
              N'SPOUSEEXEMPTION',
              N'^([0-9]+)$',
              1,
              0,
              N'The number of dependent exemptions for spouse.',
              N'Form DW-4, Line 5',
              CAST(N'1900-01-01' AS DATE),
              CAST(N'9999-12-31' AS DATE),
              NULL,
              N'0',
              99,
              N'The number of dependent exemptions for spouse.')
  END

----- line 6
IF NOT EXISTS (SELECT 1
               FROM   CapsPay.Symmetry_Taxes_State_Parms
               WHERE  stateabbrev = 'MI'
                      AND stateno = '26'
                      AND internalparmname = 'CHILDEXEMPTION')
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
      VALUES (N'MI',
              N'26',
              N'Child Exemption',
              N'CHILDEXEMPTION',
              N'^([0-9]+)$',
              1,
              0,
              N'The number of dependent exemptions for children.',
              N'Form DW-4, Line 6',
              CAST(N'1900-01-01' AS DATE),
              CAST(N'9999-12-31' AS DATE),
              NULL,
              N'0',
              99,
              N'The number of dependent exemptions for children.')
  END

----- Line 7
IF NOT EXISTS (SELECT 1
               FROM   CapsPay.Symmetry_Taxes_State_Parms
               WHERE  stateabbrev = 'MI'
                      AND stateno = '26'
                      AND internalparmname = 'TOTALEXEMPTIONS')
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
      VALUES (N'MI',
              N'26',
              N'Total Exemption',
              N'TOTALEXEMPTIONS',
              N'^([0-9]+)$',
              1,
              0,
              N'The total number of exemptions.',
              N'Form DW-4, Line 7',
              CAST(N'1900-01-01' AS DATE),
              CAST(N'9999-12-31' AS DATE),
              NULL,
              N'0',
              99,
              N'The total number of exemptions.')
  END 
