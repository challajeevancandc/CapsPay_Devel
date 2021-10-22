update capspay.symmetry_taxes_state_parms 
set regexdescription = 'S-single, M-married, MS-married filing separately, H-head of Family, or 0 (the number zero)',
helptext = 'S-single, M-married, MS-married filing separately, H-head of family, or 0 (the number zero)',
listvalues = 'S=Single, M=Married, MS=Married Filing Separately,H=Head of Family,0=Zero'
where stateabbrev = 'AL' AND internalparmname = 'FILINGSTATUS'

update capspay.symmetry_taxes_state_parms
set regexdescription = 'S-Single; Married but legally separated; or Spouse is a nonresident alien, M-married, or MH-married but w/h at higher single rate.',
helptext = 'S-Single; Married but legally separated; or Spouse is a nonresident alien, M-married, or MH-married but w/h at higher single rate.',
listvalues = 'S=Single; Married but legally separated; or Spouse is a nonresident alien, M=Married, MS=Married Filing Separately,H=Head of Family,0=Zero'
where stateabbrev = 'AL' AND internalparmname = 'FILINGSTATUS'

update capspay.symmetry_taxes_state_parms
set regexdescription = 'S-single, MJ-Married/Civil Union Couple Joint, MS-Married/Civil Union Partner Separate, H-head of household or QW-Qualifying Widow(er)/Surviving Civil Union Partner.',
helptext = 'S-single, MJ-Married/Civil Union Couple Joint, Married/Civil Union Partner Separate, H-head of household or QW-Qualifying Widow(er)/Surviving Civil Union Partner.',
listvalues = 'S=Single, MJ=Married/Civil Union Couple Joint, MS=Married/Civil Union Partner Separate,H=Head of Household,QW=Qualifying Widow(er)/Surviving Civil Union Partner'
where stateabbrev = 'NJ' AND internalparmname = 'FILINGSTATUS'

update capspay.symmetry_taxes_state_parms
set regexdescription = 'S-Single or Married Filing Separately, M-Married Filing Jointly or Surviving Spouse, or H-head of household.',
helptext = 'S-Single or Married Filing Separately, M-Married Filing Jointly or Surviving Spouse, or H-head of household.',
listvalues = 'S=Single or Married Filing Separately, M=Married Filing Jointly or Surviving Spouse, H=Head of Household'
where stateabbrev = 'NC' AND internalparmname = 'FILINGSTATUS'



