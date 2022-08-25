UPDATE garn SET garn.Pay_Period_Exempt_Amt= weeklygarn.Amt_Due
FROM CapsPay.Eo_Eor_Employee_Garnishment garn
JOIN CapsPay.Eo_Eor_Employee_Garnishment weeklygarn ON weeklygarn.Eor_Employee_Garnishment_Id = garn.Eor_Employee_Garnishment_Id
AND weeklygarn.Is_Deleted=0
AND weeklygarn.Garnishment_Type_Id=2

UPDATE garn SET garn.Amt_Due= NULL
FROM CapsPay.Eo_Eor_Employee_Garnishment garn
JOIN CapsPay.Eo_Eor_Employee_Garnishment weeklygarn ON weeklygarn.Eor_Employee_Garnishment_Id = garn.Eor_Employee_Garnishment_Id
AND weeklygarn.Is_Deleted=0
AND weeklygarn.Garnishment_Type_Id=2

UPDATE garn SET garn.Pay_Period_Exempt_Amt= weeklygarn.Final_Amt
FROM CapsPay.Eo_Eor_Employee_Garnishment garn
JOIN CapsPay.Eo_Eor_Employee_Garnishment weeklygarn ON weeklygarn.Eor_Employee_Garnishment_Id = garn.Eor_Employee_Garnishment_Id
AND weeklygarn.Is_Deleted=0
AND weeklygarn.Garnishment_Type_Id=1

UPDATE garn SET garn.Final_Amt= NULL
FROM CapsPay.Eo_Eor_Employee_Garnishment garn
JOIN CapsPay.Eo_Eor_Employee_Garnishment weeklygarn ON weeklygarn.Eor_Employee_Garnishment_Id = garn.Eor_Employee_Garnishment_Id
AND weeklygarn.Is_Deleted=0
AND weeklygarn.Garnishment_Type_Id=1

UPDATE garn SET garn.Pay_Period_Weekly_Amount= weeklygarn.Pay_Period_Amt
FROM CapsPay.Eo_Eor_Employee_Garnishment garn
JOIN CapsPay.Eo_Eor_Employee_Garnishment weeklygarn ON weeklygarn.Eor_Employee_Garnishment_Id = garn.Eor_Employee_Garnishment_Id
AND weeklygarn.Is_Deleted=0 AND weeklygarn.Pay_Cycle='W'

UPDATE garn SET garn.Pay_Period_Bi_Weekly_Amount= weeklygarn.Pay_Period_Amt
FROM CapsPay.Eo_Eor_Employee_Garnishment garn
JOIN CapsPay.Eo_Eor_Employee_Garnishment weeklygarn ON weeklygarn.Eor_Employee_Garnishment_Id = garn.Eor_Employee_Garnishment_Id
AND weeklygarn.Is_Deleted=0 AND weeklygarn.Pay_Cycle='BW'

UPDATE garn SET garn.Pay_Period_Semi_Monthly_Amount= weeklygarn.Pay_Period_Amt
FROM CapsPay.Eo_Eor_Employee_Garnishment garn
JOIN CapsPay.Eo_Eor_Employee_Garnishment weeklygarn ON weeklygarn.Eor_Employee_Garnishment_Id = garn.Eor_Employee_Garnishment_Id
AND weeklygarn.Is_Deleted=0 AND weeklygarn.Pay_Cycle='SM'

UPDATE garn SET garn.Pay_Period_Monthly_Amount= weeklygarn.Pay_Period_Amt
FROM CapsPay.Eo_Eor_Employee_Garnishment garn
JOIN CapsPay.Eo_Eor_Employee_Garnishment weeklygarn ON weeklygarn.Eor_Employee_Garnishment_Id = garn.Eor_Employee_Garnishment_Id
AND weeklygarn.Is_Deleted=0 AND weeklygarn.Pay_Cycle='M'

UPDATE garn SET garn.Pay_Period_Annual_Amount= weeklygarn.Pay_Period_Amt
FROM CapsPay.Eo_Eor_Employee_Garnishment garn
JOIN CapsPay.Eo_Eor_Employee_Garnishment weeklygarn ON weeklygarn.Eor_Employee_Garnishment_Id = garn.Eor_Employee_Garnishment_Id
AND weeklygarn.Is_Deleted=0 AND weeklygarn.Pay_Cycle='A'

UPDATE garn SET garn.Pay_Period_Weekly_Exempt_Amount= weeklygarn.Pay_Period_Exempt_Amt
FROM CapsPay.Eo_Eor_Employee_Garnishment garn
JOIN CapsPay.Eo_Eor_Employee_Garnishment weeklygarn ON weeklygarn.Eor_Employee_Garnishment_Id = garn.Eor_Employee_Garnishment_Id
AND weeklygarn.Is_Deleted=0 AND weeklygarn.Pay_Cycle='W'

UPDATE garn SET garn.Pay_Period_Bi_Weekly_Exempt_Amount= weeklygarn.Pay_Period_Exempt_Amt
FROM CapsPay.Eo_Eor_Employee_Garnishment garn
JOIN CapsPay.Eo_Eor_Employee_Garnishment weeklygarn ON weeklygarn.Eor_Employee_Garnishment_Id = garn.Eor_Employee_Garnishment_Id
AND weeklygarn.Is_Deleted=0 AND weeklygarn.Pay_Cycle='BW'

UPDATE garn SET garn.Pay_Period_Semi_Monthly_Exempt_Amount= weeklygarn.Pay_Period_Exempt_Amt
FROM CapsPay.Eo_Eor_Employee_Garnishment garn
JOIN CapsPay.Eo_Eor_Employee_Garnishment weeklygarn ON weeklygarn.Eor_Employee_Garnishment_Id = garn.Eor_Employee_Garnishment_Id
AND weeklygarn.Is_Deleted=0 AND weeklygarn.Pay_Cycle='SM'

UPDATE garn SET garn.Pay_Period_Monthly_Exempt_Amount= weeklygarn.Pay_Period_Exempt_Amt
FROM CapsPay.Eo_Eor_Employee_Garnishment garn
JOIN CapsPay.Eo_Eor_Employee_Garnishment weeklygarn ON weeklygarn.Eor_Employee_Garnishment_Id = garn.Eor_Employee_Garnishment_Id
AND weeklygarn.Is_Deleted=0 AND weeklygarn.Pay_Cycle='M'

UPDATE garn SET garn.Pay_Period_Annual_Exempt_Amount= weeklygarn.Pay_Period_Exempt_Amt
FROM CapsPay.Eo_Eor_Employee_Garnishment garn
JOIN CapsPay.Eo_Eor_Employee_Garnishment weeklygarn ON weeklygarn.Eor_Employee_Garnishment_Id = garn.Eor_Employee_Garnishment_Id
AND weeklygarn.Is_Deleted=0 AND weeklygarn.Pay_Cycle='A'

UPDATE garn SET garn.Amount_Due_Weekly= weeklygarn.Amt_Due
FROM CapsPay.Eo_Eor_Employee_Garnishment garn
JOIN CapsPay.Eo_Eor_Employee_Garnishment weeklygarn ON weeklygarn.Eor_Employee_Garnishment_Id = garn.Eor_Employee_Garnishment_Id
AND weeklygarn.Is_Deleted=0 AND weeklygarn.Pay_Cycle='W'

UPDATE garn SET garn.Amount_Due_Bi_Weekly= weeklygarn.Amt_Due
FROM CapsPay.Eo_Eor_Employee_Garnishment garn
JOIN CapsPay.Eo_Eor_Employee_Garnishment weeklygarn ON weeklygarn.Eor_Employee_Garnishment_Id = garn.Eor_Employee_Garnishment_Id
AND weeklygarn.Is_Deleted=0 AND weeklygarn.Pay_Cycle='BW'

UPDATE garn SET garn.Amount_Due_Semi_Monthly= weeklygarn.Amt_Due
FROM CapsPay.Eo_Eor_Employee_Garnishment garn
JOIN CapsPay.Eo_Eor_Employee_Garnishment weeklygarn ON weeklygarn.Eor_Employee_Garnishment_Id = garn.Eor_Employee_Garnishment_Id
AND weeklygarn.Is_Deleted=0 AND weeklygarn.Pay_Cycle='SM'

UPDATE garn SET garn.Amount_Due_Monthly= weeklygarn.Amt_Due
FROM CapsPay.Eo_Eor_Employee_Garnishment garn
JOIN CapsPay.Eo_Eor_Employee_Garnishment weeklygarn ON weeklygarn.Eor_Employee_Garnishment_Id = garn.Eor_Employee_Garnishment_Id
AND weeklygarn.Is_Deleted=0 AND weeklygarn.Pay_Cycle='M'

UPDATE garn SET garn.Amount_Due_Annual= weeklygarn.Amt_Due
FROM CapsPay.Eo_Eor_Employee_Garnishment garn
JOIN CapsPay.Eo_Eor_Employee_Garnishment weeklygarn ON weeklygarn.Eor_Employee_Garnishment_Id = garn.Eor_Employee_Garnishment_Id
AND weeklygarn.Is_Deleted=0 AND weeklygarn.Pay_Cycle='A'

UPDATE garn SET garn.Minimum_Wage_Multiplier_Weekly= weeklygarn.Min_Wage_Multiplier
FROM CapsPay.Eo_Eor_Employee_Garnishment garn
JOIN CapsPay.Eo_Eor_Employee_Garnishment weeklygarn ON weeklygarn.Eor_Employee_Garnishment_Id = garn.Eor_Employee_Garnishment_Id
AND weeklygarn.Is_Deleted=0 AND weeklygarn.Pay_Cycle='W'

UPDATE garn SET garn.Minimum_Wage_Multiplier_Bi_Weekly= weeklygarn.Min_Wage_Multiplier
FROM CapsPay.Eo_Eor_Employee_Garnishment garn
JOIN CapsPay.Eo_Eor_Employee_Garnishment weeklygarn ON weeklygarn.Eor_Employee_Garnishment_Id = garn.Eor_Employee_Garnishment_Id
AND weeklygarn.Is_Deleted=0 AND weeklygarn.Pay_Cycle='BW'

UPDATE garn SET garn.Minimum_Wage_Multiplier_Semi_Monthly= weeklygarn.Min_Wage_Multiplier
FROM CapsPay.Eo_Eor_Employee_Garnishment garn
JOIN CapsPay.Eo_Eor_Employee_Garnishment weeklygarn ON weeklygarn.Eor_Employee_Garnishment_Id = garn.Eor_Employee_Garnishment_Id
AND weeklygarn.Is_Deleted=0 AND weeklygarn.Pay_Cycle='SM'

UPDATE garn SET garn.Minimum_Wage_Multiplier_Monthly= weeklygarn.Min_Wage_Multiplier
FROM CapsPay.Eo_Eor_Employee_Garnishment garn
JOIN CapsPay.Eo_Eor_Employee_Garnishment weeklygarn ON weeklygarn.Eor_Employee_Garnishment_Id = garn.Eor_Employee_Garnishment_Id
AND weeklygarn.Is_Deleted=0 AND weeklygarn.Pay_Cycle='M'

UPDATE garn SET garn.Minimum_Wage_Multiplier_Annual= weeklygarn.Min_Wage_Multiplier
FROM CapsPay.Eo_Eor_Employee_Garnishment garn
JOIN CapsPay.Eo_Eor_Employee_Garnishment weeklygarn ON weeklygarn.Eor_Employee_Garnishment_Id = garn.Eor_Employee_Garnishment_Id
AND weeklygarn.Is_Deleted=0 AND weeklygarn.Pay_Cycle='A'