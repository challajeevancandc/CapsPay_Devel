update capspay.symmetry_taxes_state_parms 
set regexdescription = 'S-single, M-married, MS-married filing separately, H-head of Family, or 0 (the number zero)',
helptext = 'S-single, M-married, MS-married filing separately, H-head of family, or 0 (the number zero)',
listvalues = 'S=Single, M=Married, MS=Married Filing Separately,H=Head of Family,0=Zero'
where stateabbrev = 'AL' AND internalparmname = 'FILINGSTATUS'

update capspay.symmetry_taxes_state_parms
set regexdescription = 'S-Single; Married but legally separated; or Spouse is a nonresident alien, M-married, or MH-married but w/h at higher single rate.',
helptext = 'S-Single; Married but legally separated; or Spouse is a nonresident alien, M-married, or MH-married but w/h at higher single rate.',
listvalues = 'S=Single; Married but legally separated; or Spouse is a nonresident alien, M=Married, MS=Married Filing Separately,H=Head of Family,0=Zero'
where stateabbrev = 'MN' AND internalparmname = 'FILINGSTATUS'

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

update capspay.symmetry_taxes_state_parms
set regexdescription = '''S''-single or married spouse works or married filing separate, ''M''-Married (Spouse does not work), or ''H''-head of household.',
listvalues = 'S=Single  or Married Spouse Works or Married Filing Separate, M=Married (Spouse does not work), H=Head of Household',
helptext = '''S''-single or married spouse works or married filing separate, ''M''-Married (Spouse does not work), or ''H''-head of household.' 
where stateabbrev = 'MO' and internalparmname = 'FILINGSTATUS'


INSERT INTO capspay.symmetry_taxes_state_parms (stateabbrev, stateno, description,	internalparmname,	regex,	regextype,	internaluseonly,
regexdescription,	certificatelineno,	taxactivationdate,	taxterminationdate,	listvalues,	defaultvalue,	sortorder,	helptext,	Is_Current_State_W4, uTaxID)
VALUES ('MS', 28, 'Filing Status', 'FILINGSTATUS', '^(S|M1|M2|H)$', 2, 0, 
'''S''-single, ''M1''-married one spouse working, or ''M2''-married both spouses working, or ''H''-head of household.',
'Form 89-350-18-8-1-000, Lines 1, 2 and 3','1900-01-01', '9999-12-31', 'S=Single,M1=Married one income,M2=Married two incomes,H=Head of Household', 'S', 0,
'''S''-single, ''M1''-married one spouse working, or ''M2''-married both spouses working, or ''H''-head of household.', 0,'28-000-0000-SIT-000');

update capspay.symmetry_taxes_state_parms
set regexdescription = '''S''-single, ''M1''-married (Spouse NOT employed), or ''M2''-married (Spouse IS employed), or ''H''-head of family.',
listvalues = 'S=Single,M1=Married one income,M2=Married two incomes,H=Head of Family',
helptext = '''S''-single, ''M1''-married (Spouse NOT employed), or ''M2''-married (Spouse IS employed), or ''H''-head of family.' 
where stateabbrev = 'MS' and internalparmname = 'FILINGSTATUS'







