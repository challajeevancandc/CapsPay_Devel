update capspay.symmetry_taxes_state_parms
set regexdescription = '''S''-single, ''M''-married, ''MH''-married but w/h at higher single rate, or ''D''-certified disabled person., ''NMS''-Nonresident Military Spouse',
listvalues = 'S=Single, M=Married, MH=Married but use single rate,D=Certified Disabled Person, NMS=Nonresident Military Spouse',
helptext = '''S''-single, ''M''-married, ''MH''-married but w/h at higher single rate, or ''D''-certified disabled person., ''NMS''-Nonresident Military Spouse' 
where stateabbrev = 'HI' and internalparmname = 'FILINGSTATUS'
