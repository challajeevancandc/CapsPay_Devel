UPDATE	CapsPay.Symmetry_Taxes_State_Parms
SET		regexdescription='''S''-single, ''M''-married, ''MS''-married filing separately, ''H''-head of family, or ''0'' (the number zero)'
where	stateabbrev= 'AL'
		and internalparmname= 'FILINGSTATUS'
		and taxactivationdate = '2007-01-01';