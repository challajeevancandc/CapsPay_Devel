IF NOT EXISTS ( SELECT  1
                FROM    CapsPay.Symmetry_Taxes_State_Parms
                WHERE   stateabbrev = 'ND'
                        AND description = '2020 W4'
                        AND internalparmname = '2020_W4' )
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
        VALUES  ( N'ND',
                  N'38',
                  N'2020 W4',
                  N'2020_W4',
                  N'^(TRUE|FALSE)$',
                  2,
                  0,
                  N'''TRUE''-using 2020 W4 or ''FALSE''',
                  N'',
                  CAST(N'2020-01-01' AS DATE),
                  CAST(N'9999-12-31' AS DATE),
                  NULL,
                  N'FALSE',
                  0,
                  N'''TRUE'' if employee wants to fill 2020_w4 and ''FALSE'' if employee wants to fill 2019 form'
                );
    END; 
