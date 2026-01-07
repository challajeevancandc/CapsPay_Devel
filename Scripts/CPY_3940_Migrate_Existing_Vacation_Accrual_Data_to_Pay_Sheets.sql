

/*

11712			RED CAT SERVICES, INC.
16133			PICROW INC. DBA PICTURES IN A ROW


*/

-- 1.  Update 

	UPDATE
			ps
	SET
			ps.Vacation_Accrued = vac.Vacation_Accrued,
			ps.Vacation_Taken = vac.Vacation_Taken,
			ps.Vacation_Qualified_Hours = vac.Worked_Hours,
			ps.Vacation_Balance = vac.Vacation_Accrued - vac.Vacation_Taken,
			ps.Updated_On = GETDATE(),
			ps.Updated_By = 10347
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
			AND pig.Client_Id IN ( 11712 ,16133, 8648 ) ;


-- 2. Insert 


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
						CapsPay.Vacation_Accrual_Employee vac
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


