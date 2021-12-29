UPDATE	CapsPay.Symmetry_Taxes_State_Parms
SET		listvalues='S=Single, M=Married, MS=Married Filing Separately,H=Head of Family,0=Zero',
		helptext='''S''-single, ''M''-married, ''MS''-married filing separately, ''H''-head of family, or ''0'' (the number zero)',
		regexdescription='''S''-single, ''M''-married, ''MS''-married filing separately, ''H''-head of family, or ''0'' (the number zero)',
		certificatelineno='Form A4, Line 1, 2 and 3'
where	stateabbrev= 'AL'
		and internalparmname= 'FILINGSTATUS'
		and taxactivationdate = '2007-01-01';

UPDATE	CapsPay.Symmetry_Taxes_State_Parms
set		certificatelineno='Form AR4EC, Line 3'
where	stateabbrev= 'AR'
		and internalparmname= 'TOTALALLOWANCES'

update	CapsPay.Symmetry_Taxes_State_Parms
set		certificatelineno='Form W-4, Line 4'
where	stateabbrev= 'DE'
		and internalparmname= 'TOTALALLOWANCES';

update	CapsPay.Symmetry_Taxes_State_Parms
set		listvalues='''S''-single; married, but legally separated; or spouse is a nonresident alien, ''M''-married, or ''MH''-married but w/h at higher single rate.',
		helptext='''S''-single; married, but legally separated; or spouse is a nonresident alien, ''M''-married, or ''MH''-married but w/h at higher single rate.',
		regexdescription='''S''-single; married, but legally separated; or spouse is a nonresident alien, ''M''-married, or ''MH''-married but w/h at higher single rate.'
where	stateabbrev= 'MN'
		and internalparmname= 'FILINGSTATUS'
		and taxactivationdate = '1900-01-01';

update	CapsPay.Symmetry_Taxes_State_Parms
set		listvalues='S=Single,M1=Married (Spouse NOT employed),M2=Married (Spouse IS employed),H=Head of Family',
		helptext='''S''-single, ''M1''-married (spouse not employed), or ''M2''-married (spouse is employed), or ''H''-head of family.',
		regexdescription='''S''-single, ''M1''-married (spouse not employed), or ''M2''-married (spouse is employed), or ''H''-head of family.',
		certificatelineno='Form 89-350, Lines 1, 2, and 3'
where	stateabbrev= 'MS'
		and internalparmname= 'FILINGSTATUS'
		and taxactivationdate = '1900-01-01';

update	CapsPay.Symmetry_Taxes_State_Parms
set		certificatelineno='Form 89-350, Line 6'
where	stateabbrev= 'MS'
		and internalparmname= 'TOTALEXEMPTIONAMT';

update	CapsPay.Symmetry_Taxes_State_Parms
set		listvalues='S=Single or Married Spouse Works or Married Filing Separate, M=Married (spouse does not work), H=Head of Household',
		helptext='''S''-single or married spouse works or married filing separate, ''M''-married (spouse does not work), or ''H''-head of household.',
		regexdescription='''S''-single or married spouse works or married filing separate, ''M''-married (spouse does not work), or ''H''-head of household.'
where	stateabbrev= 'MO'
		and internalparmname= 'FILINGSTATUS'
		and taxactivationdate = '2020-01-01';

update	CapsPay.Symmetry_Taxes_State_Parms
set		listvalues='S=Single, MJ=Married/Civil Union Couple Joint, MS=Married/Civil Union Partner Separate,H=Head of Household,QW=Qualifying Widow(er)/Surviving Civil Union Partner',
		helptext='''S''-single, ''MJ''-married/civil union couple joint, ''MS''-married/civil union partner separate, ''H''-head of household or ''QW''-qualifying widow(er)/surviving civil union partner.',
		regexdescription='''S''-single, ''MJ''-married/civil union couple joint, ''MS''-married/civil union partner separate, ''H''-head of household or ''QW''-qualifying widow(er)/surviving civil union partner.'
where	stateabbrev= 'NJ'
		and internalparmname= 'FILINGSTATUS'
		and taxactivationdate = '1900-01-01';

update	CapsPay.Symmetry_Taxes_State_Parms
set		listvalues='S=Single or Married Filing Separately, M=Married Filing Jointly or Surviving Spouse, H=Head of Household',
		helptext='''S''-single or married filing separately, ''M''-married filing jointly or surviving spouse, or ''H''-head of household.',
		regexdescription='''S''-single or married filing separately, ''M''-married filing jointly or surviving spouse, or ''H''-head of household.'
where	stateabbrev= 'NC'
		and internalparmname= 'FILINGSTATUS'
		and taxactivationdate = '1900-01-01';
