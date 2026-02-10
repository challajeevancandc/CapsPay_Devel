SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE CapsPay.rp_vacation_accrual_balance @P_Pay_Sheet_Id BIGINT
AS
   BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
        

		DROP TABLE IF EXISTS #Vacation_Detail
		--01 Retrieve the curreny paysheet details 
				SELECT DISTINCT
				vacemp.Eor_Employee_Id,
				vacemp.Client_Id,
				ps.Pay_Sheet_Id,
				ps.Paysheet_Vacation_Accrued AS Pay_Sheet_Accrued,
				vacdata.Cap_Hours,
				CAST (0.00 AS DECIMAL(18,6)) AS Worked_Hours,
				CAST (0.00 AS DECIMAL(18,6)) AS Vaction_accrued,
				CAST (0.00 AS DECIMAL(18,6)) AS Vaction_Taken,
				vacemp.Is_Per_Pay_Period,
				CAST(0.00 AS decimal(18,2)) AS Vacation_Balance,
				vacdata.Vacation_Accrual_Processed_Data_Void_From_Id ,
				vacdata.Vacation_Accrual_Processed_Data_Id,
				tcha.Adjustment_Type
		INTO    #Vacation_Detail
		FROM
				CapsPay.Vacation_Accrual_Employee     AS vacemp WITH (NOLOCK)
            INNER JOIN CapsPay.Vacation_Accrual vac 
						ON vac.Client_Id = vacemp.Client_Id
						    AND vac.Is_Deleted=0 
                            AND vac.Is_Active=1   
			INNER JOIN
				CapsPay.Vacation_Accrual_Process_Data AS vacdata WITH (NOLOCK)
					ON vacdata.Vacation_Accrual_Employee_Id = vacemp.Vacation_Accrual_Employee_Id
					   AND vacemp.Is_Deleted = 0
					   AND vacdata.Is_Deleted = 0
					   AND vacdata.Is_Eligible = 1
			INNER JOIN
				CapsPay.Ps_Pay_Sheet                  AS ps
					ON ps.Pay_Sheet_Id = vacdata.Pay_Sheet_Id
			JOIN CapsPay.Tc_Timecard_Header tch
					ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
						AND tch.Is_Deleted = 0
			LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha 
					ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id 
						AND tcha.Is_Deleted=0
			LEFT JOIN CapsPay.Tc_Timecard_Header tcho 
					ON tcho.Timecard_Header_Id=tch.Timecard_Header_Adjusted_From_Id
						AND tcho.Is_Deleted=0
		WHERE
				vacemp.Is_Exclude_From_Calculation = 0
				AND ps.Pay_Sheet_Id = @P_Pay_Sheet_Id
				AND ps.Is_Deleted = 0;
	   


	   DROP TABLE IF EXISTS #Pay_Sheet_Detail
	   --02 Retrieve the all paysheet details for client an employee and only for finalized batches
       SELECT   DISTINCT 
				vacdet.Eor_Employee_Id,
				vacdet.Client_Id,
				vacdet.Pay_Sheet_Accrued,
				vacdet.Cap_Hours,
				/*
				0.00 AS Worked_Hours,
				0.00 AS Vaction_accrued,
				0.00 AS Vaction_Taken
				*/
				ps.Pay_Sheet_Id,
				ps.Vacation_Qualified_Hours AS Worked_Hours,
				ps.Vacation_Accrued AS Vaction_accrued,
				ps.Vacation_Taken AS Vaction_Taken,
				CAST(0.00 AS decimal(18,2)) AS Vacation_Balance
			INTO  #Pay_Sheet_Detail
       FROM 
			#Vacation_Detail vacdet
		INNER JOIN 
			CapsPay.Ps_Pay_Sheet AS ps
				ON	ps.Eor_Employee_Id	=	vacdet.Eor_Employee_Id
					AND ps.Is_Deleted		=	0
		INNER JOIN 
			CapsPay.Pr_Invoice_Group AS ig
				ON	ig.Invoice_Group_Id = ps.Invoice_Group_Id
					AND ig.Client_Id = vacdet.Client_Id
					AND ig.Is_Deleted	=	0
					AND ps.Pay_Sheet_Id<=vacdet.Pay_Sheet_Id
	   DROP TABLE IF EXISTS #Pay_Sheet_Summary

		--03 Summarize the paysheet vaction data
		SELECT psdet.Eor_Employee_Id,
				psdet.Client_Id,
				psdet.Pay_Sheet_Accrued,
				psdet.Cap_Hours,
				sum(psdet.Worked_Hours ) AS Worked_Hours,
				sum(psdet.Vaction_accrued ) AS Vaction_accrued,
				sum(psdet.Vaction_Taken ) AS Vaction_Taken
		      INTO #Pay_Sheet_Summary
        FROM 
			#Pay_Sheet_Detail psdet
		GROUP BY psdet.Eor_Employee_Id,
				psdet.Client_Id,
				psdet.Pay_Sheet_Accrued,
				psdet.Cap_Hours

	   


		-- 04 update
		UPDATE vacdet
			SET vacdet.Worked_Hours		=  pssumry.Worked_Hours  ,  
				vacdet.Vaction_accrued  =  pssumry.Vaction_accrued  ,
				vacdet.Vaction_Taken	=  pssumry.Vaction_Taken  
		FROM 
			#Vacation_Detail vacdet
		INNER JOIN 
			#Pay_Sheet_Summary pssumry
				ON	pssumry.Client_Id = vacdet.Client_Id
					AND	pssumry.Eor_Employee_Id = vacdet.Eor_Employee_Id

		 UPDATE vacd1
		SET vacd1.Vacation_Balance = CAST(pps.vacation_Balance AS DECIMAL(18,2)),
			vacd1.Vaction_Taken    = CAST(pps.vacation_taken AS DECIMAL(18,2))
		FROM 
			CapsPay.Ps_Pay_Sheet AS pps
		INNER JOIN
		 ( SELECT Eor_Employee_Id,Client_Id,MAX(Pay_Sheet_Id)  AS 'Pay_Sheet_Id'
					 FROM #Vacation_Detail vac1
					 WHERE NOT EXISTS (
									SELECT 1
									FROM #Vacation_Detail vac2
									WHERE vac2.Vacation_Accrual_Processed_Data_Void_From_Id = vac1.Vacation_Accrual_Processed_Data_Id
									   )
					 AND vac1.Vacation_Accrual_Processed_Data_Void_From_Id IS NULL
					 GROUP BY Eor_Employee_Id,Client_Id) vacd
		ON pps.Pay_Sheet_Id =vacd.Pay_Sheet_Id
		INNER JOIN #Vacation_Detail vacd1
		ON vacd1.Eor_Employee_Id = vacd.Eor_Employee_Id
		AND vacd1.Client_Id = vacd.Client_Id
		WHERE pps.is_deleted = 0
		AND vacd1.Adjustment_Type = 'CUSTOMER_VOID';

		UPDATE vacd1
		SET vacd1.Vacation_Balance  = CAST(pps.vacation_Balance AS DECIMAL(18,2)),
			vacd1.Vaction_Taken     = CAST(pps.vacation_taken AS DECIMAL(18,2))
		FROM CapsPay.Ps_Pay_Sheet AS pps
		INNER JOIN ( SELECT Eor_Employee_Id,Client_Id,MAX(Pay_Sheet_Id)  AS 'Pay_Sheet_Id'
					 FROM #Vacation_Detail GROUP BY Eor_Employee_Id,Client_Id) vacd
		ON pps.Pay_Sheet_Id =vacd.Pay_Sheet_Id
		INNER JOIN #Vacation_Detail vacd1
		ON vacd1.Eor_Employee_Id = vacd.Eor_Employee_Id
		AND vacd1.Client_Id = vacd.Client_Id
		WHERE pps.is_deleted = 0
		AND vacd1.Adjustment_Type != 'CUSTOMER_VOID'

		UPDATE vacd1
		SET vacd1.Vacation_Balance  = CAST(pps.vacation_Balance AS DECIMAL(18,2)),
			vacd1.Vaction_Taken     = CAST(pps.vacation_taken AS DECIMAL(18,2))
		FROM CapsPay.Ps_Pay_Sheet AS pps
		INNER JOIN ( SELECT Eor_Employee_Id,Client_Id,MAX(Pay_Sheet_Id)  AS 'Pay_Sheet_Id'
					 FROM #Vacation_Detail GROUP BY Eor_Employee_Id,Client_Id) vacd
		ON pps.Pay_Sheet_Id =vacd.Pay_Sheet_Id
		INNER JOIN #Vacation_Detail vacd1
		ON vacd1.Eor_Employee_Id = vacd.Eor_Employee_Id
		AND vacd1.Client_Id = vacd.Client_Id
		WHERE pps.is_deleted = 0
		AND vacd1.Adjustment_Type IS NULL
		
		/*
		SELECT
			 Vacation_Accrual_Employee_Id,
			 Eor_Employee_Id,
			 Client_Id,
			 Hire_Date,
			 Cap_Hours,
			 Is_Eligible,
			 SUM(Worked_Hours)   AS Worked_Hours,
			 CONVERT(   DECIMAL(18, 2), CASE
											   WHEN SUM(Vaction_accrued) - SUM(Vaction_Taken)  > Cap_Hours
												   THEN
												   Cap_Hours
											   ELSE
												   SUM(Vaction_accrued)
										   END) AS Vacation_Accrued,
			 SUM(Vaction_Taken)   AS Vacation_Taken
		INTO #Vacation_Summary
		FROM
			 #Vacation_Detail
		GROUP BY
			 Vacation_Accrual_Employee_Id,
			 Eor_Employee_Id,
			 Client_Id,
			 Hire_Date,
			 Cap_Hours,
			 Is_Eligible;
			 */
		-- Calculate the available vacation balance by joining relevant tables
		SELECT  DISTINCT  
				CONVERT(DECIMAL(18, 2), Worked_Hours)															AS workedHours,
				CONVERT(DECIMAL(18, 2), Pay_Sheet_Accrued)														AS vacationAccrued,
				CONVERT(DECIMAL(18, 2), Vaction_Taken)															AS vacationTaken,
				CONVERT(DECIMAL(18, 2), Vacation_Balance)														AS totalVacationAvailable
		FROM
				#Vacation_Detail                  

END;
