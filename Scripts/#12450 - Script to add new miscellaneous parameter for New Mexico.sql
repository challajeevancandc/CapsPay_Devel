IF NOT EXISTS (SELECT 1
               FROM   CapsPay.Symmetry_Taxes_State_Parms
               WHERE  stateabbrev = 'NM'
                      AND stateno = '35'
                      AND internalparmname = 'DISABLE_PRORATION')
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
              [helptext],
			  [uTaxID])
      VALUES ('NM',
              '35',
              'Withhold the entire quarterly tax in a single payroll',
              'DISABLE_PRORATION',
              '^(TRUE|FALSE)$',
              2,
              0,
              '''True'' or ''False''',
              '',
              CAST('1900-01-01' AS DATE),
              CAST('9999-12-31' AS DATE),
              NULL,
              'FALSE',
              0,
              'Withhold the entire quarterly tax in a single payroll',
			  '35-000-0000-WC-000')
  END;