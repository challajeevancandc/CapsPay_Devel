
-- CPY-3940
-- Migrate Raw vacation accrual data to CapsPay.Ps_Pay_Sheet

BEGIN tran


		DROP TABLE IF EXISTS #cur;
		CREATE TABLE #cur
		(
		Vacation_Accrual_Employee_Id  INT,
		Eor_Employee_Id INT,
		Client_Id INT,
		Last_Paysheet_Id  BIGINT,
		Band INT,
		Hire_Date DATE,
		Calc_Rate DECIMAL(18,6),
		Worked_Hours   DECIMAL(18,6),
		Vacation_Accrued DECIMAL(18,6),
		Vacation_Taken DECIMAL(18,6),
		vac_balance DECIMAL(18,6),
		Paysheet_Hours DECIMAL(18,6),
		Paysheet_Accrued DECIMAL(18,6),
		Paysheet_Taken DECIMAL(18,6),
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
		(
			Vacation_Accrual_Employee_Id,
			Eor_Employee_Id,
			Client_Id,
			Last_Paysheet_Id,
			Hire_Date,
			Worked_Hours,
			Vacation_Accrued,
			Vacation_Taken,
			vac_balance,
			Paysheet_Hours,
			Paysheet_Accrued,
			Paysheet_Taken,
			Flat_Units,
			Is_Eligible,
			Is_Deleted,
			Updated_By,
			Updated_On
		)
		SELECT vacacc.Vacation_Accrual_Employee_Id,
			   vacacc.Eor_Employee_Id,
			   vacacc.Client_Id,
			   vacacc.Last_Paysheet_Id,
			   vacacc.Hire_Date,
			   vacacc.Worked_Hours,
			   vacacc.Vacation_Accrued,
			   vacacc.Vacation_Taken,
			   (vacacc.Vacation_Accrued - vacacc.Vacation_Taken) AS vac_balance,
			   vacacc.Paysheet_Hours,
			   vacacc.Paysheet_Accrued,
			   vacacc.Paysheet_Taken,
				Flat_Units ,
				Is_Eligible ,
				Is_Deleted ,
				Updated_By ,
				Updated_On
		FROM CapsPay.Vacation_Accrual_Employee vacacc
		WHERE vacacc.Is_Deleted = 0;


		INSERT INTO #hist
				(
				Vacation_Accrual_Employee_Id  ,
				Client_Id ,
				Eor_Employee_Id ,
				Last_Paysheet_Id  ,
				Record_Inserted_Date 
				)
		SELECT vacacc.Vacation_Accrual_Employee_Id,
			   vacacc.Client_Id,
			   vacacc.Eor_Employee_Id,
			   vacacc.Last_Paysheet_Id,
			   MAX(vacacc.Record_Inserted_Date) AS Record_Inserted_Date
		FROM HIST.Vacation_Accrual_Employee vacacc
		WHERE NOT EXISTS
		(
			SELECT * FROM #cur c WHERE c.Last_Paysheet_Id = vacacc.Last_Paysheet_Id
		)
			  AND vacacc.Is_Deleted = 0
		GROUP BY vacacc.Vacation_Accrual_Employee_Id,
				 vacacc.Client_Id,
				 vacacc.Eor_Employee_Id,
				 vacacc.Last_Paysheet_Id;

		INSERT INTO #cur
		(
			Vacation_Accrual_Employee_Id,
			Eor_Employee_Id,
			Client_Id,
			Last_Paysheet_Id,
			Hire_Date,
			Worked_Hours,
			Vacation_Accrued,
			Vacation_Taken,
			vac_balance,
			Paysheet_Hours,
			Paysheet_Accrued,
			Paysheet_Taken,
				Flat_Units ,
				Is_Eligible ,
				Is_Deleted ,
				Updated_By ,
				Updated_On
		)
		SELECT vacacc.Vacation_Accrual_Employee_Id,
			   vacacc.Eor_Employee_Id,
			   vacacc.Client_Id,
			   vacacc.Last_Paysheet_Id,
			   vacacc.Hire_Date,
			   vacacc.Worked_Hours,
			   vacacc.Vacation_Accrued,
			   vacacc.Vacation_Taken,
			   (vacacc.Vacation_Accrued - vacacc.Vacation_Taken) AS vac_balance,
			   vacacc.Paysheet_Hours,
			vacacc.Paysheet_Accrued,
			vacacc.Paysheet_Taken,
	   			vacacc.Flat_Units ,
				vacacc.Is_Eligible ,
				vacacc.Is_Deleted ,
				vacacc.Updated_By ,
				vacacc.Updated_On
		FROM #hist h
			JOIN HIST.Vacation_Accrual_Employee vacacc
				ON vacacc.Record_Inserted_Date = h.Record_Inserted_Date
				   AND vacacc.Eor_Employee_Id = h.Eor_Employee_Id
				   AND vacacc.Client_Id = h.Client_Id
				   AND vacacc.Last_Paysheet_Id = h.Last_Paysheet_Id
		WHERE vacacc.Is_Deleted = 0;

		DELETE FROM #cur
		WHERE Last_Paysheet_Id = 0;


		 DROP TABLE IF EXISTS #tmp
		 SELECT a.Vacation_Accrual_Id,
				a.Client_Id,
				a.Wait_Period,
				a.Band1_Duration,
				a.Band1_Accrual_Hours,
				a.Band1_Max_Accrual_Hours,
				a.Band1_Accrual_Rate,
				a.Band2_Duration,
				a.Band2_Accrual_Hours,
				a.Band2_Max_Accrual_Hours,
				a.Band2_Accrual_Rate,
				a.Band3_Duration,
				a.Band3_Accrual_Hours,
				a.Band3_Max_Accrual_Hours,
				a.Band3_Accrual_Rate,
				a.Band4_Duration,
				a.Band4_Accrual_Hours,
				a.Band4_Max_Accrual_Hours,
				a.Band4_Accrual_Rate,
				a.Is_Active,
				a.Is_Deleted,
				a.Valid_From,
				a.Valid_To,
				a.Band5_Duration,
				a.Band5_Accrual_Hours,
				a.Band5_Max_Accrual_Hours,
				a.Band5_Accrual_Rate,
				a.Is_Override,
				a.Band1_Override_Accrual_Rate,
				a.Band2_Override_Accrual_Rate,
				a.Band3_Override_Accrual_Rate,
				a.Band4_Override_Accrual_Rate,
				a.Band5_Override_Accrual_Rate
				INTO #tmp
		 FROM (
		 SELECT 'cur' AS category, Vacation_Accrual_Id,
								  Client_Id,
								  Wait_Period,
								  Band1_Duration,
								  Band1_Accrual_Hours,
								  Band1_Max_Accrual_Hours,
								  Band1_Accrual_Rate,
								  Band2_Duration,
								  Band2_Accrual_Hours,
								  Band2_Max_Accrual_Hours,
								  Band2_Accrual_Rate,
								  Band3_Duration,
								  Band3_Accrual_Hours,
								  Band3_Max_Accrual_Hours,
								  Band3_Accrual_Rate,
								  Band4_Duration,
								  Band4_Accrual_Hours,
								  Band4_Max_Accrual_Hours,
								  Band4_Accrual_Rate,
								  Is_Active,
								  Is_Deleted,
								  Valid_From,
								  Valid_To,
								  Band5_Duration,
								  Band5_Accrual_Hours,
								  Band5_Max_Accrual_Hours,
								  Band5_Accrual_Rate,
								  Is_Override,
								  Band1_Override_Accrual_Rate,
								  Band2_Override_Accrual_Rate,
								  Band3_Override_Accrual_Rate,
								  Band4_Override_Accrual_Rate,
								  Band5_Override_Accrual_Rate FROM CapsPay.Vacation_Accrual
		   WHERE vacation_accrual_id IN (2,9,10) AND Is_Deleted=0
		   UNION ALL
		  SELECT 'hist',Vacation_Accrual_Id,
								  Client_Id,
								  Wait_Period,
								  Band1_Duration,
								  Band1_Accrual_Hours,
								  Band1_Max_Accrual_Hours,
								  Band1_Accrual_Rate,
								  Band2_Duration,
								  Band2_Accrual_Hours,
								  Band2_Max_Accrual_Hours,
								  Band2_Accrual_Rate,
								  Band3_Duration,
								  Band3_Accrual_Hours,
								  Band3_Max_Accrual_Hours,
								  Band3_Accrual_Rate,
								  Band4_Duration,
								  Band4_Accrual_Hours,
								  Band4_Max_Accrual_Hours,
								  Band4_Accrual_Rate,
								  Is_Active,
								  Is_Deleted,
								  Valid_From,
								  Valid_To,
								  Band5_Duration,
								  Band5_Accrual_Hours,
								  Band5_Max_Accrual_Hours,
								  Band5_Accrual_Rate,
								  Is_Override,
								  Band1_Override_Accrual_Rate,
								  Band2_Override_Accrual_Rate,
								  Band3_Override_Accrual_Rate,
								  Band4_Override_Accrual_Rate,
								  Band5_Override_Accrual_Rate FROM hist.Vacation_Accrual
		  WHERE vacation_accrual_id IN (2,9,10) AND is_deleted=0) AS a


		   DROP TABLE IF EXISTS #vacruleseff
		 SELECT ps.Eor_Employee_Id,c.Client_Id,c.Last_Paysheet_Id,ps.Pay_Date,MAX(t.Valid_From) AS effective_date
		 INTO #vacruleseff
		 FROM #cur c
		 JOIN CapsPay.Ps_Pay_Sheet ps ON c.Last_Paysheet_Id=ps.Pay_Sheet_Id
		 AND ps.Is_Deleted=0
		 JOIN #tmp t ON t.Client_Id = c.Client_Id
		 AND CONVERT(DATE,t.Valid_From)<=ps.Pay_Date
		 GROUP BY ps.Eor_Employee_Id,c.Client_Id,c.Last_Paysheet_Id,ps.Pay_Date


		 DROP TABLE IF EXISTS #final
		 SELECT DISTINCT t.Vacation_Accrual_Id,
						 t.Client_Id,
						 t.Wait_Period,
						 t.Band1_Duration,
						 t.Band1_Accrual_Hours,
						 t.Band1_Max_Accrual_Hours,
						 t.Band1_Accrual_Rate,
						 t.Band2_Duration,
						 t.Band2_Accrual_Hours,
						 t.Band2_Max_Accrual_Hours,
						 t.Band2_Accrual_Rate,
						 t.Band3_Duration,
						 t.Band3_Accrual_Hours,
						 t.Band3_Max_Accrual_Hours,
						 t.Band3_Accrual_Rate,
						 t.Band4_Duration,
						 t.Band4_Accrual_Hours,
						 t.Band4_Max_Accrual_Hours,
						 t.Band4_Accrual_Rate,
						 t.Is_Active,
						 t.Is_Deleted,
						 t.Band5_Duration,
						 t.Band5_Accrual_Hours,
						 t.Band5_Max_Accrual_Hours,
						 t.Band5_Accrual_Rate,
						 t.Is_Override,
						 t.Band1_Override_Accrual_Rate,
						 t.Band2_Override_Accrual_Rate,
						 t.Band3_Override_Accrual_Rate,
						 t.Band4_Override_Accrual_Rate,
						 t.Band5_Override_Accrual_Rate,
						 c.Vacation_Accrual_Employee_Id,
						 c.Eor_Employee_Id,      
						 c.Last_Paysheet_Id,
						 vacr.Pay_Date,
						 c.Band,
						 c.Hire_Date,
						 c.Calc_Rate,
						 c.Worked_Hours,
						 c.Vacation_Accrued,
						 c.Vacation_Taken,
						 c.vac_balance,
						 c.Paysheet_Hours,
						 c.Paysheet_Accrued,
						 c.Paysheet_Taken,
						 c.Flat_Units,
						 c.Is_Eligible
						 INTO #final
		 FROM #cur c
		 JOIN #vacruleseff vacr ON vacr.Client_Id = c.Client_Id
		 AND vacr.Eor_Employee_Id = c.Eor_Employee_Id
		 AND vacr.Last_Paysheet_Id = c.Last_Paysheet_Id
		 JOIN #tmp t ON t.Client_Id = vacr.Client_Id
		 AND vacr.effective_date=t.Valid_From
		 ORDER BY t.Vacation_Accrual_Id


		UPDATE vacacc SET vacacc.band=  CASE
					   WHEN (
								vacacc.Band5_Duration = 0
								OR (vacacc.Band5_Duration >= DATEDIFF(DAY, vacacc.Hire_Date, ps.Pay_Date))
							)
							AND vacacc.Band4_Duration < DATEDIFF(DAY, vacacc.Hire_Date, ps.Pay_Date)
							AND ISNULL(vacacc.Band5_Accrual_Rate, 0) > 0 THEN
						   5
					   WHEN (
								vacacc.Band4_Duration = 0
								OR (vacacc.Band4_Duration >= DATEDIFF(DAY, vacacc.Hire_Date, ps.Pay_Date))
							)
							AND vacacc.Band3_Duration < DATEDIFF(DAY, vacacc.Hire_Date, ps.Pay_Date)
							AND ISNULL(vacacc.Band4_Accrual_Rate, 0) > 0 THEN
						   4
					   WHEN (
								vacacc.Band3_Duration = 0
								OR (vacacc.Band3_Duration >= DATEDIFF(DAY, vacacc.Hire_Date, ps.Pay_Date))
							)
							AND vacacc.Band2_Duration < DATEDIFF(DAY, vacacc.Hire_Date, ps.Pay_Date)
							AND ISNULL(vacacc.Band3_Accrual_Rate, 0) > 0 THEN
						   3
					   WHEN (
				vacacc.Band2_Duration = 0
								OR (vacacc.Band2_Duration >= DATEDIFF(DAY, vacacc.Hire_Date, ps.Pay_Date))
							)
							AND vacacc.Band1_Duration < DATEDIFF(DAY, vacacc.Hire_Date, ps.Pay_Date)
							AND ISNULL(vacacc.Band2_Accrual_Rate, 0) > 0 THEN
						   2
					   WHEN (
								vacacc.Band1_Duration = 0
								OR (vacacc.Band1_Duration >= DATEDIFF(DAY, vacacc.Hire_Date, ps.Pay_Date))
							)
							AND ISNULL(vacacc.Band1_Accrual_Rate, 0) > 0 THEN
						   1
					   ELSE
						   5
				   END
		 FROM #final vacacc
		 JOIN CapsPay.Ps_Pay_Sheet ps ON vacacc.Last_Paysheet_Id=ps.Pay_Sheet_Id


		UPDATE f SET f.Calc_Rate=CASE band 
		WHEN 1 THEN Band1_Accrual_Rate
		WHEN 2 THEN Band2_Accrual_Rate
		WHEN 3 THEN Band3_Accrual_Rate
		WHEN 4 THEN Band4_Accrual_Rate
		ELSE Band5_Accrual_Rate END
		FROM #final f


	/*
		SELECT 
			   Vacation_Accrual_Employee_Id,
			   Eor_Employee_Id,
			   Last_Paysheet_Id,
			   Pay_Date,
			   Band,
			   Hire_Date,
			   Calc_Rate,
			   Worked_Hours,
			   Vacation_Accrued,
			   Vacation_Taken,
			   vac_balance,
			   Paysheet_Hours,
			   Paysheet_Accrued,
			   Paysheet_Taken,
			   Flat_Units,
			   Is_Eligible,
			   Paysheet_Hours*Calc_Rate
		FROM #final
		WHERE CONVERT(DECIMAL(18,4),Paysheet_Hours*Calc_Rate)!=Paysheet_Accrued
		ORDER BY Pay_Date

	*/


		UPDATE ps
		SET		ps.Paysheet_Vacation_Hours		= fn.Paysheet_Hours,
				ps.Paysheet_Vacation_Accrued	= fn.Paysheet_Accrued,
				ps.Paysheet_Vacation_Taken		= fn.Paysheet_Taken,
				ps.Updated_On                   = GETDATE(),
				ps.Updated_By                   = 10347
		FROM  
			CapsPay.Ps_Pay_Sheet ps
		INNER JOIN #final fn
		ON fn.Eor_Employee_Id = ps.Eor_Employee_Id
		AND fn.Last_Paysheet_Id  = ps.Pay_Sheet_Id
		WHERE ps.Is_Deleted = 0 

-- Commit tran



(91 rows affected)

(742 rows affected)

(742 rows affected)

(8 rows affected)

(9 rows affected)

(701 rows affected)

(701 rows affected)

(701 rows affected)

(701 rows affected)

(701 rows affected)

Completion time: 2026-01-13T22:47:48.9584599+05:30
