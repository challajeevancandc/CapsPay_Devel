IF NOT EXISTS (SELECT 1
               FROM   CapsPay.Symmetry_Taxes_State_Parms
               WHERE  stateabbrev = 'PA'
                      AND stateno = '42'
                      AND internalparmname = 'PRIMARY_EIT')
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
      VALUES ('PA',
              '42',
              'Primary work location EIT',
              'PRIMARY_EIT',
              '^(TRUE|FALSE)$',
              2,
              0,
              '''True''-this is the primary work EIT or ''False''',
              '',
              CAST('1900-01-01' AS DATE),
              CAST('9999-12-31' AS DATE),
              NULL,
              'FALSE',
              0,
              '''True'' if this is the primary work EIT to compare to the resident EIT or else ''False'' if not. There can only be one primary EIT set.',
			  '42-133-1217313-EIT-671603')
  END;