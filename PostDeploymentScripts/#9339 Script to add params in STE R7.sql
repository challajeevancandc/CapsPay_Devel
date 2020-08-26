UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET    regexdescription = 'S-single or head of household, M-married, MH-married but w/h at higher single rate, or NRA-nonresident alien',
       listvalues = 'S=Single  or Head of Household, M=Married, MH=Married but use single rate,NRA=Nonresident Alien',
       helptext = 'S-single or head of household, M-married, MH-married but w/h at higher single rate, or NRA-nonresident alien'
WHERE  stateabbrev = 'ME'
       AND stateno = '23'
	   AND regex = '^(S|M|MH|NRA)$'
       AND internalparmname = 'FILINGSTATUS';


UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET    regex = '^(S|MJ|MDS|MS|H)$',
	   regexdescription = '''S''=Single, ''MJ''=Married or Domestic partners filing jointly, ''MDS''=Married or Domestic partners filing separately on same return, ''MS''=Married Filing Separately, ''H''=Head of Household',
       listvalues = 'S=Single, MJ=Married or Domestic partners filing jointly, MDS=Married or Domestic partners filing separately on same return, MS=Married Filing Separately, H=Head of Household',
       helptext = '''S''=Single, ''MJ''=Married or Domestic partners filing jointly, ''MDS''=Married or Domestic partners filing separately on same return, ''MS''=Married Filing Separately, ''H''=Head of Household'
WHERE  stateabbrev = 'DC'
       AND stateno = '11'
	   AND regex = '^(S|MJ|MDS|MS|H|SS)$'
       AND internalparmname = 'FILINGSTATUS';