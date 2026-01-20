
-- CPY-3940
-- Migrate existing vacation accrual data to CapsPay.Ps_Pay_Sheet

DROP TABLE IF EXISTS #cur;
CREATE TABLE #cur
(
Vacation_Accrual_Employee_Id  INT,
Eor_Employee_Id INT,
Client_Id INT,
Last_Paysheet_Id  BIGINT,
Worked_Hours   DECIMAL(18,6),
Vacation_Accrued DECIMAL(18,6),
Vacation_Taken DECIMAL(18,6),
vac_balance DECIMAL(18,6),
Flat_Units DECIMAL(18,6),
Is_Eligible bit,
Is_Deleted bit,
Updated_By int,
Updated_On DATETIME
)

DROP TABLE IF EXISTS #hist;
CREATE TABLE #hist
(
Vacation_Accrual_Employee_Id  INT,
Client_Id INT,
Eor_Employee_Id INT,
Last_Paysheet_Id  BIGINT,
Record_Inserted_Date DATETIME,
Flat_Units DECIMAL(18,6),
Is_Eligible bit,
Is_Deleted bit,
Updated_By int,
Updated_On DATETIME
)

INSERT INTO #cur
SELECT vacemp.Vacation_Accrual_Employee_Id,
	   vacemp.Eor_Employee_Id,
       vacemp.Client_Id,
       vacemp.Last_Paysheet_Id,
       vacemp.Worked_Hours,
       vacemp.Vacation_Accrued,
       vacemp.Vacation_Taken,
       (vacemp.Vacation_Accrued - vacemp.Vacation_Taken) AS vac_balance,

		Flat_Units ,
		Is_Eligible ,
		Is_Deleted ,
		Updated_By ,
		Updated_On
FROM CapsPay.Vacation_Accrual_Employee vacemp
WHERE vacemp.Is_Deleted = 0;


INSERT INTO #hist
        (
		Vacation_Accrual_Employee_Id  ,
		Client_Id ,
		Eor_Employee_Id ,
		Last_Paysheet_Id  ,
		Record_Inserted_Date 
		)
SELECT vacemp.Vacation_Accrual_Employee_Id,
	   vacemp.Client_Id,
       vacemp.Eor_Employee_Id,
       vacemp.Last_Paysheet_Id,
       MAX(vacemp.Record_Inserted_Date) AS Record_Inserted_Date
FROM HIST.Vacation_Accrual_Employee vacemp
WHERE NOT EXISTS
(
    SELECT * FROM #cur c WHERE c.Last_Paysheet_Id = vacemp.Last_Paysheet_Id
)
      AND vacemp.Is_Deleted = 0
GROUP BY vacemp.Vacation_Accrual_Employee_Id,
		 vacemp.Client_Id,
         vacemp.Eor_Employee_Id,
         vacemp.Last_Paysheet_Id;

INSERT INTO #cur
(
	Vacation_Accrual_Employee_Id,
    Eor_Employee_Id,
    Client_Id,
    Last_Paysheet_Id,
    Worked_Hours,
    Vacation_Accrued,
    Vacation_Taken,
    vac_balance,

		Flat_Units ,
		Is_Eligible ,
		Is_Deleted ,
		Updated_By ,
		Updated_On
)
SELECT vacemp.Vacation_Accrual_Employee_Id,
	   vacemp.Eor_Employee_Id,
       vacemp.Client_Id,
       vacemp.Last_Paysheet_Id,
       vacemp.Worked_Hours,
       vacemp.Vacation_Accrued,
       vacemp.Vacation_Taken,
       (vacemp.Vacation_Accrued - vacemp.Vacation_Taken) AS vac_balance,
	   	vacemp.Flat_Units ,
		vacemp.Is_Eligible ,
		vacemp.Is_Deleted ,
		vacemp.Updated_By ,
		vacemp.Updated_On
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
       ps.Vacation_Qualified_Hours AS 'Vacation_Qualified_Hours_1',
       ps.Vacation_Accrued  AS 'Vacation_Accrued_1',
       ps.Vacation_Taken  AS 'Vacation_Taken_1',
       ps.Vacation_Balance  AS 'Vacation_Balance_1',
	   CASE WHEN c.Worked_Hours		=  ps.Vacation_Qualified_Hours  THEN 'Y' ELSE 'N'  END AS 'Vacation_Qualified_Hours_Y_N',
	   CASE WHEN c.Vacation_Accrued =  ps.Vacation_Accrued THEN 'Y' ELSE 'N'  END AS 'Vacation_Accrued_Y_N',
	   CASE WHEN c.Vacation_Taken	=  ps.Vacation_Taken THEN 'Y' ELSE 'N'  END AS 'Vacation_Taken_Y_N',
	   CASE WHEN c.vac_balance		=  ps.Vacation_Balance THEN 'Y' ELSE 'N'  END AS 'Vacation_Balance_Y_N'
	   INTO #Result
FROM #cur c
JOIN CapsPay.Ps_Pay_Sheet ps ON c.Last_Paysheet_Id=ps.Pay_Sheet_Id
WHERE c.Client_Id=16133 AND c.Eor_Employee_Id=1959527 
ORDER BY c.Eor_Employee_Id ASC,ps.Pay_Date DESC


SELECT * FROM #Result
WHERE ( Vacation_Qualified_Hours_Y_N = 'N' OR Vacation_Accrued_Y_N  = 'N'  OR Vacation_Taken_Y_N = 'N'  OR Vacation_Balance_Y_N  = 'N' )


select * from CapsPay.Vacation_Accrual_Employee AS vae  WHERE vae.Last_Paysheet_Id = 14418655 AND vae.Is_Deleted = 0

select * from hist.Vacation_Accrual_Employee AS vae  WHERE vae.Last_Paysheet_Id = 14418655 AND vae.Is_Deleted = 0

select * from CapsPay.ps_pay_sheet AS vae  WHERE vae.Pay_Sheet_Id IN 
(
14418655,
14679103
)
AND vae.Is_Deleted = 0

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


INSERT INTO CapsPay.Vacation_Accrual_Process_Data
		(
			Vacation_Accrual_Employee_Id,
			Pay_Sheet_Id,
			Calc_Rate,
			Band,
			Cap_Hours,
			Flat_Units,
			Is_Eligible,
			Is_Deleted,
			Created_By,
			Created_On,
			Updated_By,
			Updated_On
		)
				SELECT
						vac.Vacation_Accrual_Employee_Id,
						vac.Last_Paysheet_Id,
						NULL,
						NULL,
						NULL,
						vac.Flat_Units,
						vac.Is_Eligible,
						vac.Is_Deleted,
						vac.Updated_By,
						vac.Updated_On,
						10347,
						GETDATE()
				FROM
						#cur vac
					JOIN
						CapsPay.Ps_Pay_Sheet              ps
							ON ps.Eor_Employee_Id = vac.Eor_Employee_Id
							   AND ps.Pay_Sheet_Id = vac.Last_Paysheet_Id
							   AND vac.Is_Deleted = 0
					JOIN
						CapsPay.Pr_Invoice_Group          AS pig
							ON pig.Invoice_Group_Id = ps.Invoice_Group_Id
							   AND pig.Client_Id = vac.Client_Id
							   AND pig.Is_Deleted = 0
				WHERE
						vac.Is_Deleted = 0
						AND ps.Is_Deleted = 0
						AND pig.Client_Id IN ( 11712 ,16133,8648 ) 
						AND NOT EXISTS
					(
						SELECT
							1
						FROM
							CapsPay.Vacation_Accrual_Process_Data vpd
						WHERE
							vpd.Vacation_Accrual_Employee_Id = vac.Vacation_Accrual_Employee_Id
							AND vpd.Pay_Sheet_Id = vac.Last_Paysheet_Id
							AND vpd.Is_Deleted = 0
					);


				