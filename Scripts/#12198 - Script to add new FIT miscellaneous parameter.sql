IF NOT EXISTS (SELECT 1
               FROM   CapsPay.Symmetry_Taxes_State_Parms
               WHERE  stateabbrev = 'FED'
			   AND internalparmname = 'JOB_PENSION_TOTAL')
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
      VALUES ('FED',
              '00',
              'Job Pension Total',
              'JOB_PENSION_TOTAL',
              '^([0-9]+([.][0-9]{0,2})?)$',
              1,
              0,
              'Total income from a job or multiple pensions/annuities from W4P Step 2 (b) (iii)',
              'Form W-4P, Step 2 (b) (iii)',
              CAST('2022-01-01' AS DATE),
              CAST('9999-12-31' AS DATE),
              NULL,
              0.0,
              4,
              'Total income from a job or multiple pensions/annuities from W4P Step 2 (b) (iii)',
			  '00-000-0000-FIT-000')
  END;