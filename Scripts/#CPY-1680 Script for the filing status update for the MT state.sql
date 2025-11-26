

UPDATE CapsPay.symmetry_taxes_state_parms
SET listvalues = 'S=Single, M=Married, MH=Married but use single rate, H=Head of Household',
	regexdescription= 'S-single, M-married, MH-married but w/h at higher single rate, or H-head of household',
	helptext='S-single, M-married, MH-married but w/h at higher single rate, or H-head of household'
WHERE stateabbrev ='MT' and internalparmname='FILINGSTATUS'


------------------------------------------------------------------------------------------------