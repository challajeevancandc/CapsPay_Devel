UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET    defaultvalue = 'B'
WHERE  stateabbrev = 'NJ'
       AND stateno = '34'
       AND internalparmname IN ('RATETABLE')