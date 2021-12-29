update	CapsPay.Symmetry_Taxes_State_Parms
set		listvalues='S=Single, MJ=Joint',
		helptext='''S''-single or ''MJ''-joint',
		regexdescription='''S''-single or ''MJ''-joint',
		certificatelineno='Form K-4, Line 3'
where	stateabbrev= 'KS'
		and internalparmname= 'FILINGSTATUS'
		and taxactivationdate = '2019-01-01';

update	CapsPay.Symmetry_Taxes_State_Parms
set		certificatelineno='Form G-4, Line 7, Letter Used'
where	stateabbrev= 'GA'
		and internalparmname= 'FILINGSTATUS'

update	CapsPay.Symmetry_Taxes_State_Parms
set		certificatelineno='Form G-4, Line 3'
where	stateabbrev= 'GA'
		and internalparmname= 'PERSONALALLOWANCES'

update	CapsPay.Symmetry_Taxes_State_Parms
set		certificatelineno='Form G-4, Line 4'
where	stateabbrev= 'GA'
		and internalparmname= 'DEPENDENTALLOWANCES'