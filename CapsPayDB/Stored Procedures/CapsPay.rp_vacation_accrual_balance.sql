SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE CapsPay.rp_vacation_accrual_balance @P_Pay_Sheet_Id BIGINT
AS
   BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
		
		-- Retrieve the necessary details and insert into the temporary table #Vacation_Details
				SELECT
				vae.Eor_Employee_Id,
				vae.Client_Id,
				vae.Hire_Date,
				vapd.Pay_Sheet_Hours,
				vapd.Pay_Sheet_Accrued,
				vapd.Pay_Sheet_Taken,
				vapd.Cap_Hours,
				vapd.Is_Eligible,
				vapsd.Vacation_Accrual_Employee_Id
		INTO    #Vacation_Details
		FROM
				CapsPay.Vacation_Accrual_Employee     AS vae WITH (NOLOCK)
			INNER JOIN
				CapsPay.Vacation_Accrual_Process_Data AS vapd WITH (NOLOCK)
					ON vapd.Vacation_Accrual_Employee_Id = vae.Vacation_Accrual_Employee_Id
					   AND vae.Is_Deleted = 0
					   AND vapd.Is_Deleted = 0
			INNER JOIN
				CapsPay.Ps_Pay_Sheet                  AS ps
					ON ps.Pay_Sheet_Id = vacemp.Last_Paysheet_Id
					   AND ps.Is_Deleted = 0
		WHERE
				vae.Is_Exclude_From_Calculation = 0
				AND vae.Is_Active = 1
				AND vapd.Is_Eligible = 0
				AND ps.Pay_Sheet_Id = @P_Pay_Sheet_Id
				AND ps.Is_Deleted = 0;

		-- Summarize the vacation data and insert into #Vacation_Summary
		SELECT
			 Vacation_Accrual_Employee_Id,
			 Eor_Employee_Id,
			 Client_Id,
			 vd.Hire_Date,
			 vd.Cap_Hours,
			 vd.Is_Eligible,
			 SUM(vd.Pay_Sheet_Hours)   AS Worked_Hours,
			 SUM(vd.Pay_Sheet_Accrued) AS Vacation_Accrued,
			 SUM(vd.Pay_Sheet_Taken)   AS Vacation_Taken
		INTO #Vacation_Summary
		FROM
			 #Vacation_Details AS vd
		GROUP BY
			 Vacation_Accrual_Employee_Id,
			 Eor_Employee_Id,
			 Client_Id,
			 vd.Hire_Date,
			 vd.Cap_Hours,
			 vd.Is_Eligible;

		-- Calculate the available vacation balance by joining relevant tables
		SELECT
				CONVERT(DECIMAL(18, 2), vapd.Pay_Sheet_Hours)                                                AS Worked_Hours,
				CONVERT(DECIMAL(18, 2), vapd.Pay_Sheet_Accrued)                                              AS Vacation_Accrued,
				CONVERT(DECIMAL(18, 2), vs.Vacation_Taken)                                                   AS Vacation_Taken,
				CONVERT(DECIMAL(18, 2), ISNULL(vs.Vacation_Accrued, 0.00) - ISNULL(vs.Vacation_Taken, 0.00)) AS Total_Vacation_Available
		FROM
				#Vacation_Summary                     AS vs
			INNER JOIN
				CapsPay.Vacation_Accrual_Process_Data AS vapd WITH (NOLOCK)
					ON vs.Vacation_Accrual_Employee_Id = vapd.Vacation_Accrual_Employee_Id
			INNER JOIN
				CapsPay.Ps_Pay_Sheet                  AS ps
					ON ps.Pay_Sheet_Id = vapd.Last_Paysheet_Id
					   AND ps.Is_Deleted = 0
			INNER JOIN
				CapsPay.Vacation_Accrual_Employee     AS vacemp
					ON vacemp.Vacation_Accrual_Employee_Id = vapd.Vacation_Accrual_Employee_Id
					   AND vacemp.Is_Deleted = 0
			INNER JOIN
				CapsPay.Vacation_Accrual              AS vac
					ON vac.Client_Id = vacemp.Client_Id
					   AND vac.Is_Deleted = 0
					   AND vac.Is_Active = 1
		WHERE
				vacemp.Is_Exclude_From_Calculation = 0
				AND vacemp.Is_Eligible = 1
				AND ps.Pay_Sheet_Id = @P_Pay_Sheet_Id
				AND ps.Is_Deleted = 0;
END;