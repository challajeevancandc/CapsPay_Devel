
-- CPY3940

/*
	1. Update Pay_Sheet_Hours, Pay_Sheet_Accrued, and Pay_Sheet_Taken in CapsPay.Ps_Pay_Sheet for each pay sheet using data from CapsPay.Vacation_Accrual_Employee.

	2. Insert all existing Last_Pay_Sheet_ID values from CapsPay.Vacation_Accrual_Employee into CapsPay.Vacation_Accrual_Process_Data.

	3. Calculate and update Cap_Hours, Accrual_Rate, and Band in CapsPay.Vacation_Accrual_Process_Data based on Client, EOR_Employee_ID, and Hire_Date.

*/
--=========================================================================================
--		1. Update vaation accrual details to exting paysheets in CapsPay.ps_pay_sheet.

--=========================================================================================

		UPDATE
				ps
		SET
				ps.Vacation_Accrued = vac.Paysheet_Accrued,
				ps.Vacation_Taken = vac.Paysheet_Taken,
				ps.Vacation_Qualified_Hours = vac.Paysheet_Hours,
				ps.vacation_balance = vac.Vacation_Accrued,
				ps.Updated_On = GETDATE(),
				ps.Updated_By = 10342

-- SELECT DISTINCT vac.Eor_Employee_Id , ps.Eor_Employee_Id , ps.Pay_Sheet_Id,  vac.Last_Paysheet_Id,  vac.Paysheet_Hours, vac.Paysheet_Accrued,vac.Paysheet_Taken ,ps.Vacation_Qualified_Hours, ps.Vacation_Accrued, ps.Vacation_Taken
		FROM
				CapsPay.Vacation_Accrual_Employee vac
			JOIN
				CapsPay.Ps_Pay_Sheet              ps
					ON ps.Eor_Employee_Id = vac.Eor_Employee_Id
					   AND ps.Pay_Sheet_Id = vac.Last_Paysheet_Id
					   AND ps.Is_Deleted = 0
					   AND vac.Is_Deleted = 0
			JOIN
				CapsPay.Pr_Invoice_Group          AS pig
					ON pig.Invoice_Group_Id = ps.Invoice_Group_Id
					   AND pig.Client_Id = vac.Client_Id
					   AND pig.Is_Deleted = 0
		WHERE
				vac.Is_Deleted = 0
				AND ps.Is_Deleted = 0
				AND vac.Client_Id = 16133;

		UPDATE
				ps
		SET
				ps.Vacation_Accrued = vac.Paysheet_Accrued,
				ps.Vacation_Taken = vac.Paysheet_Taken,
				ps.Vacation_Qualified_Hours = vac.Paysheet_Hours,
				ps.vacation_balance = vac.Vacation_Accrued,
				ps.Updated_On = GETDATE(),
				ps.Updated_By = 10342

-- SELECT DISTINCT vac.Eor_Employee_Id , ps.Eor_Employee_Id , ps.Pay_Sheet_Id,  vac.Last_Paysheet_Id,  vac.Paysheet_Accrued,vac.Paysheet_Taken,ps.Vacation_Qualified_Hours, ps.Vacation_Accrued, ps.Vacation_Taken
		FROM
				HIST.Vacation_Accrual_Employee vac
			JOIN
				CapsPay.Ps_Pay_Sheet           ps
					ON ps.Eor_Employee_Id = vac.Eor_Employee_Id
					   AND ps.Pay_Sheet_Id = vac.Last_Paysheet_Id
					   AND ps.Is_Deleted = 0
					   AND vac.Is_Deleted = 0
			JOIN
				CapsPay.Pr_Invoice_Group       AS pig
					ON pig.Invoice_Group_Id = ps.Invoice_Group_Id
					   AND pig.Client_Id = vac.Client_Id
					   AND pig.Is_Deleted = 0
		WHERE
				vac.Is_Deleted = 0
				AND ps.Is_Deleted = 0
				AND vac.Client_Id = 16133;

--=========================================================================================
--		2. Insert pay_sheet_id's in CapsPay.Vacation_Accrual_Process_Data

--=========================================================================================


		INSERT INTO CapsPay.Vacation_Accrual_Process_Data
			(
				Vacation_Accrual_Employee_Id,
				Pay_Sheet_Id,
				Pay_Sheet_Hours,
				Pay_Sheet_Accrued,
				Pay_Sheet_Taken,
				Calc_Rate,
				Band,
				Cap_Hours,
				Flat_Units,
				Pay_Period,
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
							ps.Pay_Sheet_Hours,
							vac.Paysheet_Hours,
							vac.Paysheet_Accrued,
							vac.Paysheet_Taken,
							NULL,
							NULL,
							NULL,
							vac.Flat_Units,
							NULL,
							vac.Is_Eligible,
							vac.Is_Deleted,
							vac.Updated_On,
							vac.Updated_By,
							NULL,
							NULL
					FROM
							CapsPay.Vacation_Accrual_Employee vac
						JOIN
							CapsPay.Ps_Pay_Sheet              ps
								ON ps.Eor_Employee_Id = vac.Eor_Employee_Id
								   AND ps.Pay_Sheet_Id = vac.Last_Paysheet_Id
						JOIN
							CapsPay.Pr_Invoice_Group          AS pig
								ON pig.Invoice_Group_Id = ps.Invoice_Group_Id
								   AND pig.Client_Id = vac.Client_Id
								   AND pig.Is_Deleted = 0
					WHERE
							vac.Is_Deleted = 0
							AND ps.Is_Deleted = 0
							--AND vac.Client_Id = 16133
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
						)
					UNION
					SELECT
							vac.Vacation_Accrual_Employee_Id,
							vac.Last_Paysheet_Id,
							ps.Pay_Sheet_Hours,
							vac.Paysheet_Hours,
							vac.Paysheet_Accrued,
							vac.Paysheet_Taken,
							NULL,
							NULL,
							NULL,
							vac.Flat_Units,
							NULL,
							vac.Is_Eligible,
							vac.Is_Deleted,
							vac.Updated_On,
							vac.Updated_By,
							NULL,
							NULL
					FROM
							HIST.Vacation_Accrual_Employee vac
						JOIN
							CapsPay.Ps_Pay_Sheet           ps
								ON ps.Eor_Employee_Id = vac.Eor_Employee_Id
								   AND ps.Pay_Sheet_Id = vac.Last_Paysheet_Id
						JOIN
							CapsPay.Pr_Invoice_Group       AS pig
								ON pig.Invoice_Group_Id = ps.Invoice_Group_Id
								   AND pig.Client_Id = vac.Client_Id
								   AND pig.Is_Deleted = 0
					WHERE
							vac.Is_Deleted = 0
							AND ps.Is_Deleted = 0
							--AND vac.Client_Id = 16133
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

-- validation

		/*

		SELECT TOP 10 *
		FROM CapsPay.Vacation_Accrual_Employee AS vae
		WHERE vae.Client_Id = 16133

		SELECT *
		FROM CapsPay.Vacation_Accrual_Process_Data vpd
		WHERE vpd.Pay_Sheet_Id IN ( SELECT DISTINCT vae.Last_Paysheet_Id
									FROM CapsPay.Vacation_Accrual_Employee AS vae
									WHERE vae.Client_Id = 16133
									)

		*/

---===================================================

-- 3. update caps hours , accrual rate and band to the paysheets in CapsPay.Vacation_Accrual_Process_Data 

--===================================================

		DROP TABLE IF EXISTS #band;
		SELECT
				vacacc.Client_Id,
				vacemp.Eor_Employee_Id,
				CASE
					WHEN (
							 vacacc.Band5_Duration = 0
							 OR (vacacc.Band5_Duration >= DATEDIFF(DAY, vacemp.Hire_Date, GETDATE()))
						 )
						 AND vacacc.Band4_Duration < DATEDIFF(DAY, vacemp.Hire_Date, GETDATE())
						 AND ISNULL(vacacc.Band5_Accrual_Rate, 0) > 0
						THEN
						5
					WHEN (
							 vacacc.Band4_Duration = 0
							 OR (vacacc.Band4_Duration >= DATEDIFF(DAY, vacemp.Hire_Date, GETDATE()))
						 )
						 AND vacacc.Band3_Duration < DATEDIFF(DAY, vacemp.Hire_Date, GETDATE())
						 AND ISNULL(vacacc.Band4_Accrual_Rate, 0) > 0
						THEN
						4
					WHEN (
							 vacacc.Band3_Duration = 0
							 OR (vacacc.Band3_Duration >= DATEDIFF(DAY, vacemp.Hire_Date, GETDATE()))
						 )
						 AND vacacc.Band2_Duration < DATEDIFF(DAY, vacemp.Hire_Date, GETDATE())
						 AND ISNULL(vacacc.Band3_Accrual_Rate, 0) > 0
						THEN
						3
					WHEN (
							 vacacc.Band2_Duration = 0
							 OR (vacacc.Band2_Duration >= DATEDIFF(DAY, vacemp.Hire_Date, GETDATE()))
						 )
						 AND vacacc.Band1_Duration < DATEDIFF(DAY, vacemp.Hire_Date, GETDATE())
						 AND ISNULL(vacacc.Band2_Accrual_Rate, 0) > 0
						THEN
						2
					WHEN (
							 vacacc.Band1_Duration = 0
							 OR (vacacc.Band1_Duration >= DATEDIFF(DAY, vacemp.Hire_Date, GETDATE()))
						 )
						 AND ISNULL(vacacc.Band1_Accrual_Rate, 0) > 0
						THEN
						1
					ELSE
						5
				END   AS band,
				vacacc.Wait_Period,
				vacemp.Hire_Date,
				vacemp.Is_Per_Pay_Period,
				vacemp.Flat_Units,
				vacemp.Vacation_Accrual_Employee_Id
		INTO    #band
		FROM
				CapsPay.Vacation_Accrual_Employee vacemp
			JOIN
				CapsPay.Vacation_Accrual          vacacc
					ON vacacc.Client_Id = vacemp.Client_Id
					   AND vacacc.Is_Active = 1
					   AND vacacc.Is_Deleted = 0
					   AND vacemp.Is_Exclude_From_Calculation = 0;

		DROP TABLE IF EXISTS #vaccdetails;
		SELECT
				b.Client_Id,
				b.Eor_Employee_Id,
				b.band,
				CONVERT(DECIMAL(18, 6), ISNULL(   CASE
													  WHEN b.band = 1
														   AND vaccacc.Is_Override = 0
														  THEN
														  vaccacc.Band1_Accrual_Rate
													  WHEN b.band = 2
														   AND vaccacc.Is_Override = 0
														  THEN
														  vaccacc.Band2_Accrual_Rate
													  WHEN b.band = 3
														   AND vaccacc.Is_Override = 0
														  THEN
														  vaccacc.Band3_Accrual_Rate
													  WHEN b.band = 4
														   AND vaccacc.Is_Override = 0
														  THEN
														  vaccacc.Band4_Accrual_Rate
													  WHEN b.band = 5
														   AND vaccacc.Is_Override = 0
														  THEN
														  vaccacc.Band5_Accrual_Rate
													  WHEN b.band = 1
														   AND vaccacc.Is_Override = 1
														  THEN
														  vaccacc.Band1_Override_Accrual_Rate
													  WHEN b.band = 2
														   AND vaccacc.Is_Override = 1
														  THEN
														  vaccacc.Band2_Override_Accrual_Rate
													  WHEN b.band = 3
														   AND vaccacc.Is_Override = 1
														  THEN
														  vaccacc.Band3_Override_Accrual_Rate
													  WHEN b.band = 4
														   AND vaccacc.Is_Override = 1
														  THEN
														  vaccacc.Band4_Override_Accrual_Rate
													  WHEN b.band = 5
														   AND vaccacc.Is_Override = 1
														  THEN
														  vaccacc.Band5_Override_Accrual_Rate
												  END, 0.0
											  )
					   ) AS AccrualRate,
				CONVERT(   DECIMAL(18, 6), CASE
											   WHEN b.band = 1
												   THEN
												   vaccacc.Band1_Max_Accrual_Hours
											   WHEN b.band = 2
												   THEN
												   vaccacc.Band2_Max_Accrual_Hours
											   WHEN b.band = 3
												   THEN
												   vaccacc.Band3_Max_Accrual_Hours
											   WHEN b.band = 4
												   THEN
												   vaccacc.Band4_Max_Accrual_Hours
											   WHEN b.band = 5
												   THEN
												   vaccacc.Band5_Max_Accrual_Hours
										   END
					   ) AS MaxAccrualHours,
				vaccacc.Wait_Period,
				b.Hire_Date,
				b.Is_Per_Pay_Period,
				b.Flat_Units,
				b.Vacation_Accrual_Employee_Id
		INTO    #vaccdetails
		FROM
				#band                    b
			JOIN
				CapsPay.Vacation_Accrual vaccacc
					ON vaccacc.Client_Id = b.Client_Id
					   AND vaccacc.Is_Deleted = 0
					   AND vaccacc.Is_Active = 1;
		UPDATE
				vpd
		SET
				vpd.Calc_Rate = vs.AccrualRate,
				vpd.Band = vs.band,
				vpd.Cap_Hours = vs.MaxAccrualHours

-- SELECT *
		FROM
				CapsPay.Vacation_Accrual_Process_Data vpd
			INNER JOIN
				CapsPay.Vacation_Accrual_Employee     AS vae
					ON vpd.Vacation_Accrual_Employee_Id = vac.Vacation_Accrual_Employee_Id
					   AND vpd.Is_Deleted = 0
					   AND vpd.Is_Deleted = 0
			INNER JOIN
				#vaccdetails                          vs
					ON vs.Client_Id = vae.Client_Id
					   AND vs.Eor_Employee_Id = vae.Eor_Employee_Id
			INNER JOIN
				CapsPay.Vacation_Accrual_Employee     vacemp
					ON vs.Client_Id = vacemp.Client_Id
					   AND vs.Eor_Employee_Id = vacemp.Eor_Employee_Id
		WHERE
				vacemp.Is_Exclude_From_Calculation = 0;

