

-- CPY-3940
-- Migrate existing vacation accrual data to CapsPay.Ps_Pay_Sheet


DROP TABLE IF EXISTS #cur;
SELECT vacemp.Eor_Employee_Id,
       vacemp.Client_Id,
       vacemp.Last_Paysheet_Id,
       vacemp.Worked_Hours,
       vacemp.Vacation_Accrued,
       vacemp.Vacation_Taken,
       (vacemp.Vacation_Accrued - vacemp.Vacation_Taken) AS vac_balance
INTO #cur
FROM CapsPay.Vacation_Accrual_Employee vacemp
WHERE vacemp.Is_Deleted = 0;


DROP TABLE IF EXISTS #hist;
SELECT vacemp.Client_Id,
       vacemp.Eor_Employee_Id,
       vacemp.Last_Paysheet_Id,
       MAX(vacemp.Record_Inserted_Date) AS Record_Inserted_Date
INTO #hist
FROM HIST.Vacation_Accrual_Employee vacemp
WHERE NOT EXISTS
(
    SELECT * FROM #cur c WHERE c.Last_Paysheet_Id = vacemp.Last_Paysheet_Id
)
      AND vacemp.Is_Deleted = 0
GROUP BY vacemp.Client_Id,
         vacemp.Eor_Employee_Id,
         vacemp.Last_Paysheet_Id;


INSERT INTO #cur
(
    Eor_Employee_Id,
    Client_Id,
    Last_Paysheet_Id,
    Worked_Hours,
    Vacation_Accrued,
    Vacation_Taken,
    vac_balance
)
SELECT vacemp.Eor_Employee_Id,
       vacemp.Client_Id,
       vacemp.Last_Paysheet_Id,
       vacemp.Worked_Hours,
       vacemp.Vacation_Accrued,
       vacemp.Vacation_Taken,
       (vacemp.Vacation_Accrued - vacemp.Vacation_Taken) AS vac_balance
FROM #hist h
    JOIN HIST.Vacation_Accrual_Employee vacemp
        ON vacemp.Record_Inserted_Date = h.Record_Inserted_Date
           AND vacemp.Eor_Employee_Id = h.Eor_Employee_Id
           AND vacemp.Client_Id = h.Client_Id
           AND vacemp.Last_Paysheet_Id = h.Last_Paysheet_Id
WHERE vacemp.Is_Deleted = 0;


DELETE FROM #cur
WHERE Last_Paysheet_Id = 0;

/*
SELECT c.Eor_Employee_Id,
       c.Client_Id,
       c.Last_Paysheet_Id,
       c.Worked_Hours,
       c.Vacation_Accrued,
       c.Vacation_Taken,
       c.vac_balance,
       ps.Vacation_Qualified_Hours,
       ps.Vacation_Accrued,
       ps.Vacation_Taken,
       ps.Vacation_Balance
FROM #cur c
JOIN CapsPay.Ps_Pay_Sheet ps ON c.Last_Paysheet_Id=ps.Pay_Sheet_Id
WHERE c.Client_Id=16133 AND c.Eor_Employee_Id=1959527 
ORDER BY c.Eor_Employee_Id ASC,ps.Pay_Date DESC
*/


UPDATE ps
SET ps.Vacation_Qualified_Hours = c.Worked_Hours,
    ps.Vacation_Accrued			= c.Vacation_Accrued,
    ps.Vacation_Taken			= c.Vacation_Taken,
    ps.Vacation_Balance			= c.vac_balance,
    ps.Updated_On				= GETDATE(),
    ps.Updated_By				= 10347 
FROM CapsPay.Ps_Pay_Sheet AS ps
    INNER JOIN #cur c
        ON ps.Pay_Sheet_Id = c.Last_Paysheet_Id
           AND ps.Eor_Employee_Id = c.Eor_Employee_Id
WHERE ps.Is_Deleted = 0
AND ps.Vacation_Qualified_Hours = 0.00
AND	ps.Vacation_Accrued	= 0.00	
AND	ps.Vacation_Taken = 0.00			
AND	ps.Vacation_Balance	= 0.00