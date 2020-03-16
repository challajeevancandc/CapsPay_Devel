IF NOT EXISTS (SELECT 1
               FROM   CapsPay.Symmetry_Taxes_State_Parms
               WHERE  stateabbrev = 'CO'
                      AND stateno = '08'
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
      VALUES (N'CO',
          N'08',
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
