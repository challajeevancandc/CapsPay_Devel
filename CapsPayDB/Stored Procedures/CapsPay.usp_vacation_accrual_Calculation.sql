SET QUOTED_IDENTIFIER ON;
GO

SET ANSI_NULLS ON;
GO

CREATE PROCEDURE CapsPay.usp_vacation_accrual_calculation
    @P_Invoice_Group_Id BIGINT,  
    @P_Updated_By       INT
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
			 
	DROP TABLE IF EXISTS #tmp;
    SELECT  tch.Timecard_Header_Id,
	        tch.Eor_Employee_Id,
			ps.Pay_Sheet_Id,
			ig.Client_Id,
			ps.Pay_Period_Start_Date,
			ps.Pay_Period_End_Date,
           tcg.Pay_Type,
           IIF(ISNULL(tcg.Exempt_Hours, 0.00) = 0.00, tcg.G_Hours, tcg.Exempt_Hours) AS Units,
           ISNULL(tcha.Is_Negative_Adjustment,0) AS Is_Negative_Adjustment,
           tcho.Pay_Sheet_Id AS Void_Pay_Sheet_Id,
           isnull(pt.Is_Vacation_Accrual_Taken,0) AS Is_Vacation_Accrual_Taken
    INTO #tmp 
    FROM CapsPay.Pr_Invoice_Group ig
        JOIN CapsPay.Ps_Pay_Sheet ps
            ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
        JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        JOIN CapsPay.Pa_Batch pb 
        ON tch.Batch_Id=pb.Batch_Id
        AND   pb.Is_Deleted = 0    
        INNER JOIN CapsPay.vw_Tc_Timecard_Gross tcg
            ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcg.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Pay_Type pt
            ON pt.Pay_Type_Id = tcg.Pay_Type_Id
               AND pt.Is_Deleted = 0      
        INNER JOIN CapsPay.Cl_Project proj
            ON proj.Project_Id = pb.Project_Id
               AND proj.Is_Deleted = 0
        INNER JOIN CapsPay.Eo_Eor_Employee ee
            ON ee.Eor_Employee_Id = tch.Eor_Employee_Id
               AND ee.Is_Deleted = 0
        LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha 
            ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id 
                AND tcha.Is_Deleted=0
        LEFT JOIN CapsPay.Tc_Timecard_Header tcho 
            ON tcho.Timecard_Header_Id=tch.Timecard_Header_Adjusted_From_Id
                AND tcho.Is_Deleted=0
    WHERE ps.Is_Deleted = 0
          AND ps.Invoice_Group_Id = @P_Invoice_Group_Id
          AND ISNULL(tcg.Is_Expense, 0) = 0
          AND ISNULL(pt.Is_Exclude_From_Vacation_Accruals, 0) = 0

    DROP TABLE IF EXISTS #workedHours;
    SELECT t.Client_Id,
		   t.Eor_Employee_Id,
           t.Pay_Sheet_Id,
           t.Void_Pay_Sheet_Id,
           t.Pay_Period_Start_Date,
		   t.Pay_Period_End_Date,
           SUM(   CASE
                      WHEN t.Is_Vacation_Accrual_Taken =1  THEN
                          t.Units
                      ELSE
                          0
                  END
              ) AS vacctaken,
           CONVERT(DECIMAL(18, 6), SUM(t.Units)) AS workedHours,
           t.Is_Negative_Adjustment
    INTO #workedHours
    FROM #tmp t
    GROUP BY t.Client_Id,
			 t.Eor_Employee_Id,
             t.Pay_Sheet_Id,
             t.Pay_Period_Start_Date,
		     t.Pay_Period_End_Date,
             t.Is_Negative_Adjustment,
             t.Void_Pay_Sheet_Id

    DROP TABLE IF EXISTS #distinctemployees;

    CREATE TABLE #distinctemployees
    (
        Eor_Employee_Id INT,
        Client_Id INT
    );

    INSERT INTO #distinctemployees
    (
        Eor_Employee_Id,
        Client_Id
    )
    SELECT DISTINCT
           Eor_Employee_Id,
           Client_Id
    FROM #workedHours;

    DROP TABLE IF EXISTS #band;
    SELECT vacacc.Client_Id,
           vacemp.Eor_Employee_Id,
           CASE
               WHEN (
                        vacacc.Band5_Duration = 0
                        OR (vacacc.Band5_Duration >= DATEDIFF(DAY, vacemp.Hire_Date, GETDATE()))
                    )
                    AND vacacc.Band4_Duration < DATEDIFF(DAY, vacemp.Hire_Date, GETDATE())
                    AND ISNULL(vacacc.Band5_Accrual_Rate, 0) > 0 THEN
                   5
               WHEN (
                        vacacc.Band4_Duration = 0
                        OR (vacacc.Band4_Duration >= DATEDIFF(DAY, vacemp.Hire_Date, GETDATE()))
                    )
                    AND vacacc.Band3_Duration < DATEDIFF(DAY, vacemp.Hire_Date, GETDATE())
                    AND ISNULL(vacacc.Band4_Accrual_Rate, 0) > 0 THEN
                   4
               WHEN (
                        vacacc.Band3_Duration = 0
                        OR (vacacc.Band3_Duration >= DATEDIFF(DAY, vacemp.Hire_Date, GETDATE()))
                    )
                    AND vacacc.Band2_Duration < DATEDIFF(DAY, vacemp.Hire_Date, GETDATE())
                    AND ISNULL(vacacc.Band3_Accrual_Rate, 0) > 0 THEN
                   3
               WHEN (
        vacacc.Band2_Duration = 0
                        OR (vacacc.Band2_Duration >= DATEDIFF(DAY, vacemp.Hire_Date, GETDATE()))
                    )
                    AND vacacc.Band1_Duration < DATEDIFF(DAY, vacemp.Hire_Date, GETDATE())
                    AND ISNULL(vacacc.Band2_Accrual_Rate, 0) > 0 THEN
                   2
               WHEN (
                        vacacc.Band1_Duration = 0
                        OR (vacacc.Band1_Duration >= DATEDIFF(DAY, vacemp.Hire_Date, GETDATE()))
                    )
                    AND ISNULL(vacacc.Band1_Accrual_Rate, 0) > 0 THEN
                   1
               ELSE
                   5
           END AS band,
           vacacc.Wait_Period,
           vacemp.Hire_Date,
            vacemp.Is_Per_Pay_Period
           , vacemp.Flat_Units,
	        vacemp.Vacation_Accrual_Employee_Id
    INTO #band
    FROM #distinctemployees de
        JOIN CapsPay.Vacation_Accrual_Employee vacemp
            ON vacemp.Eor_Employee_Id = de.Eor_Employee_Id
               AND vacemp.Client_Id = de.Client_Id
        JOIN CapsPay.Vacation_Accrual vacacc
            ON vacacc.Client_Id = vacemp.Client_Id
               AND vacacc.Is_Active = 1  
               AND vacacc.Is_Deleted = 0
               AND vacemp.Is_Exclude_From_Calculation = 0;
			   
    DROP TABLE IF EXISTS #tmp_emp_pay_period_amount;
    CREATE TABLE #tmp_emp_pay_period_amount
    (
        Client_Id INT,
        Eor_Employee_Id INT
    );

    INSERT INTO #tmp_emp_pay_period_amount
    (
        Client_Id,
        Eor_Employee_Id
    )
    SELECT DISTINCT
           ig.Client_Id,
           ps.Eor_Employee_Id
    FROM #tmp t
        JOIN CapsPay.Ps_Pay_Sheet ps
            ON ps.Eor_Employee_Id = t.Eor_Employee_Id
               AND ps.Is_Deleted = 0
        JOIN CapsPay.Vacation_Accrual_Process_Data vac
		   ON vac.Pay_Sheet_Id = ps.Pay_Sheet_Id
	       	   AND vac.Is_Deleted=0
        JOIN CapsPay.Vacation_Accrual_Employee vacemp
		ON vacemp.Vacation_Accrual_Employee_Id = vac.Vacation_Accrual_Employee_Id
		AND vacemp.Client_Id = t.Client_Id
		AND vacemp.Is_Deleted=0
        JOIN CapsPay.Pr_Invoice_Group ig
            ON ig.Client_Id = t.Client_Id
               AND ig.Is_Deleted = 0
               AND ig.Is_Finalized = 1
    WHERE t.Pay_Sheet_Id != ps.Pay_Sheet_Id
          AND ((t.Pay_Period_Start_Date = ps.Pay_Period_Start_Date
          AND t.Pay_Period_End_Date = ps.Pay_Period_End_Date
		  ) OR (t.Pay_Period_Start_Date BETWEEN ps.Pay_Period_Start_Date AND ps.Pay_Period_End_Date
		  AND t.Pay_Period_End_Date BETWEEN ps.Pay_Period_Start_Date AND ps.Pay_Period_End_Date))
		  AND vac.Vacation_Accrual_Processed_Data_Void_From_Id IS NULL
          AND ps.Vacation_Accrued > 0 AND EXISTS (SELECT 1
		  FROM #workedHours t1 
		  WHERE t1.Pay_Sheet_Id=t.Pay_Sheet_Id
		  AND t1.Eor_Employee_Id=t.Eor_Employee_Id
		  AND t1.Client_Id=t.Client_Id 
		  AND t1.workedHours>0)
		  /*  
          ----removed this code for credit debit adjustments
           AND NOT EXISTS (
							SELECT 1
							FROM CapsPay.Vacation_Accrual_Process_Data v
							WHERE v.Vacation_Accrual_Processed_Data_Void_From_Id
								  = vac.Vacation_Accrual_Processed_Data_Id
                                  and v.Is_deleted=0
						  )*/
    DROP TABLE IF EXISTS #vaccdetails;
    SELECT b.Client_Id,
           b.Eor_Employee_Id,
           b.band,
           CONVERT(DECIMAL(18, 6),
                   ISNULL(   CASE
                                 WHEN b.band = 1
                                      AND vaccacc.Is_Override = 0 THEN
                                     vaccacc.Band1_Accrual_Rate
                                 WHEN b.band = 2
                                      AND vaccacc.Is_Override = 0 THEN
                                     vaccacc.Band2_Accrual_Rate
                                 WHEN b.band = 3
                                      AND vaccacc.Is_Override = 0 THEN
                                     vaccacc.Band3_Accrual_Rate
                                 WHEN b.band = 4
                                      AND vaccacc.Is_Override = 0 THEN
                                     vaccacc.Band4_Accrual_Rate
                                 WHEN b.band = 5
                                      AND vaccacc.Is_Override = 0 THEN
                                     vaccacc.Band5_Accrual_Rate
                                 WHEN b.band = 1
                                      AND vaccacc.Is_Override = 1 THEN
                                     vaccacc.Band1_Override_Accrual_Rate
                                 WHEN b.band = 2
                                      AND vaccacc.Is_Override = 1 THEN
                                     vaccacc.Band2_Override_Accrual_Rate
                                 WHEN b.band = 3
                                      AND vaccacc.Is_Override = 1 THEN
                                     vaccacc.Band3_Override_Accrual_Rate
                                 WHEN b.band = 4
                           AND vaccacc.Is_Override = 1 THEN
                                     vaccacc.Band4_Override_Accrual_Rate
                                 WHEN b.band = 5
                                      AND vaccacc.Is_Override = 1 THEN
                                     vaccacc.Band5_Override_Accrual_Rate
                             END,
                             0.0
                         )
                  ) AS AccrualRate,
           CONVERT(   DECIMAL(18, 6),
                      CASE
                          WHEN b.band = 1 THEN
                              vaccacc.Band1_Max_Accrual_Hours
                          WHEN b.band = 2 THEN
                              vaccacc.Band2_Max_Accrual_Hours
                          WHEN b.band = 3 THEN
                              vaccacc.Band3_Max_Accrual_Hours
                          WHEN b.band = 4 THEN
                              vaccacc.Band4_Max_Accrual_Hours
                          WHEN b.band = 5 THEN
                              vaccacc.Band5_Max_Accrual_Hours
                      END
                  ) AS MaxAccrualHours,
           vaccacc.Wait_Period,
           b.Hire_Date,
            b.Is_Per_Pay_Period
           , b.Flat_Units
		   ,b.Vacation_Accrual_Employee_Id
    INTO #vaccdetails
    FROM #band b
        JOIN CapsPay.Vacation_Accrual vaccacc
            ON vaccacc.Client_Id = b.Client_Id
               AND vaccacc.Is_Deleted = 0
               AND vaccacc.Is_Active = 1;

  DROP TABLE IF EXISTS #calcnumbers;
  SELECT
        wh.Eor_Employee_Id,
        wh.Client_Id,
        wh.Pay_Sheet_Id,
        wh.Pay_Period_Start_Date,
		wh.Pay_Period_End_Date,
		vs.Is_Per_Pay_Period,
        wh.workedHours,
        vs.band,
        vs.AccrualRate AS Calc_Rate ,
        vs.MaxAccrualHours AS Cap_Hours,
        CONVERT(DECIMAL(18, 6), wh.vacctaken) AS Pay_Sheet_Taken,
        CASE
            WHEN DATEDIFF(DAY, vs.Hire_Date, GETDATE()) < vs.Wait_Period
            AND vs.Is_Per_Pay_Period = 0
                THEN
                0
            ELSE
                1
        END                                   AS Is_Eligible,
       
         CONVERT(DECIMAL(18, 6), (wh.workedHours )) AS Pay_Sheet_Hours ,        
		vs.Vacation_Accrual_Employee_Id,
		 CASE WHEN ISNULL(vacemp.Is_Front_Loaded, 1) = 1
                                           AND vacemp.Front_Load_Hours > 0 THEN
                                          vacemp.Front_Load_Hours										   
            WHEN vs.Is_Per_Pay_Period = 1
                THEN CASE WHEN  NOT EXISTS
                             (
                                 SELECT
                                     1
                                 FROM
                                     #tmp_emp_pay_period_amount ta
                                 WHERE
                                     ta.Client_Id = wh.Client_Id
                                     AND ta.Eor_Employee_Id = wh.Eor_Employee_Id
                             )
                THEN
                CONVERT(DECIMAL(18, 6), ISNULL(vs.Flat_Units, 0.00))				
            ELSE
                0.00 END
				ELSE CONVERT(DECIMAL(18,6),wh.workedHours * vs.AccrualRate)  END AS Pay_Sheet_Accrued,
				CONVERT(DECIMAL(18, 6), 0.00) AS Running_Balance ,
				CONVERT(DECIMAL(18, 6), 0.00) AS Running_workedHours,
				CONVERT(DECIMAL(18, 6), 0.00) AS Running_Pay_Sheet_Taken,
                voidid.Vacation_Accrual_Processed_Data_Id AS Vacation_Accrual_Processed_Data_Void_From_Id,
                vs.Flat_Units
INTO    #calcnumbers
FROM
        #workedHours wh
    JOIN
        #vaccdetails vs
            ON vs.Client_Id = wh.Client_Id
               AND vs.Eor_Employee_Id = wh.Eor_Employee_Id
			     INNER JOIN CapsPay.Vacation_Accrual_Employee vacemp
						ON vs.Client_Id = vacemp.Client_Id
						    AND vs.Eor_Employee_Id = vacemp.Eor_Employee_Id
                LEFT JOIN CapsPay.Vacation_Accrual_Process_Data voidid 
                        ON wh.Void_Pay_Sheet_Id=voidid.Pay_Sheet_Id
                            AND voidid.is_deleted = 0
	WHERE vacemp.Is_Exclude_From_Calculation = 0;


	UPDATE c
SET c.Pay_Sheet_Accrued = CASE
                              WHEN c.Is_Per_Pay_Period = 1
                                   AND c.workedHours < 0 THEN
                                  - (c.Flat_Units)
                              ELSE
                                  c.Pay_Sheet_Accrued
                          END
FROM #calcnumbers c
    JOIN CapsPay.Vacation_Accrual_Process_Data va
        ON va.Vacation_Accrual_Processed_Data_Id = c.Vacation_Accrual_Processed_Data_Void_From_Id
           AND va.Is_Deleted = 0
    JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id = va.Pay_Sheet_Id
           AND ps.Is_Deleted = 0
WHERE c.Is_Per_Pay_Period = 1
      AND c.Pay_Sheet_Accrued > 0
      AND ps.Paysheet_Vacation_Accrued > 0

    ;WITH cte
AS (   SELECT
           Pay_Sheet_Id,
           ROW_NUMBER() OVER (PARTITION BY
                                  Client_Id,
                                  Eor_Employee_Id,
                                  Pay_Period_Start_Date,
                                  Pay_Period_End_Date
                              ORDER BY
                                  Pay_Sheet_Id ASC  
                             ) AS rn
       FROM
           #calcnumbers)
UPDATE
        c
SET
        c.Pay_Sheet_Accrued = CASE
                                  WHEN cte.rn = 1
                                      THEN
                                      c.Pay_Sheet_Accrued
                                  ELSE
                                      0.00
                              END
FROM
        #calcnumbers c
    JOIN
        cte
            ON cte.Pay_Sheet_Id = c.Pay_Sheet_Id
WHERE
        Is_Per_Pay_Period = 1
        AND Pay_Sheet_Accrued > 0;

	DROP TABLE IF EXISTS #maxVacation_Accrual_Employee;
	SELECT
			vacdata.Vacation_Accrual_Employee_Id,
			MAX(vacdata.Created_On) AS Record_Inserted_Date
	INTO    #maxVacation_Accrual_Employee
	FROM
		   #tmp  t
		INNER JOIN 
			CapsPay.Pr_Invoice_Group AS ig 
				ON ig.Client_Id = t.Client_Id	
					AND ig.Is_Deleted = 0
		JOIN
			CapsPay.Ps_Pay_Sheet                  ps
				ON ps.Eor_Employee_Id = t.Eor_Employee_Id
				   AND ps.Is_Deleted = 0

		JOIN
			CapsPay.Vacation_Accrual_Process_Data AS vacdata
				   on vacdata.Pay_Sheet_Id = ps.Pay_Sheet_Id
				   AND vacdata.Is_Deleted = 0
				   AND ps.Is_Deleted = 0
				 /*  AND NOT EXISTS (
							SELECT 1
							FROM CapsPay.Vacation_Accrual_Process_Data v
							WHERE v.Vacation_Accrual_Processed_Data_Void_From_Id
								  = vacdata.Vacation_Accrual_Processed_Data_Id
						  )*/
				AND vacdata.Vacation_Accrual_Processed_Data_Void_From_Id IS NULL
           WHERE ig.Is_Finalized = 1
	GROUP BY
			 vacdata.Vacation_Accrual_Employee_Id;


	DROP TABLE IF EXISTS #histVacation_Accrual_Employee;
	SELECT
			vapd.Vacation_Accrual_Employee_Id,
			vapd.Pay_sheet_Id,
			pps.Vacation_Balance,
			pps.Vacation_Qualified_Hours,
			pps.Vacation_Accrued,
			pps.Vacation_Taken
	INTO    #histVacation_Accrual_Employee
	FROM
			#maxVacation_Accrual_Employee  ps
		JOIN
		   CapsPay.Vacation_Accrual_Process_Data AS vapd
				   ON  vapd.Created_On = ps.Record_Inserted_Date
				   AND vapd.Vacation_Accrual_Employee_Id = ps.Vacation_Accrual_Employee_Id
				   AND vapd.Is_Deleted = 0
		JOIN
			CapsPay.Ps_Pay_Sheet                  pps
				ON pps.Pay_Sheet_Id = vapd.Pay_Sheet_Id
				   AND pps.Is_Deleted = 0

	INSERT INTO CapsPay.Vacation_Accrual_Process_Data
	(
	    Vacation_Accrual_Employee_Id,
	    Pay_Sheet_Id,
	    Vacation_Accrual_Processed_Data_Void_From_Id,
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
        cal.Vacation_Accrual_Employee_Id,
        cal.Pay_Sheet_Id,
        cal.Vacation_Accrual_Processed_Data_Void_From_Id,
        cal.Calc_Rate,
        cal.band,
        cal.Cap_Hours,
        cal.Flat_Units,
        cal.Is_Eligible,
        0 AS Is_Deleted,
        @P_Updated_By,
        GETDATE(),
        NULL,
        NULL
	FROM #calcnumbers cal


    	UPDATE
			ps
	SET
			ps.Paysheet_Vacation_Hours	  = cal.Pay_Sheet_Hours,
			ps.Paysheet_Vacation_Accrued  = ISNULL(cal.Pay_Sheet_Accrued, 0),
			ps.Paysheet_Vacation_Taken	  = cal.Pay_Sheet_Taken
	FROM
			CapsPay.Ps_Pay_Sheet ps
		JOIN
			#calcnumbers         cal
				ON cal.Pay_Sheet_Id = ps.Pay_Sheet_Id
					   AND ps.Is_Deleted = 0
					   --AND cal.Pay_Sheet_Accrued >= 0.00
					   --AND cal.workedHours>=0.00

					  
				DROP TABLE IF EXISTS #runningBalance;

			SELECT
				 c.Eor_Employee_Id,
				 c.Client_Id,
				 c.Pay_Sheet_Id,
				 SUM(c.Pay_Sheet_Accrued) OVER (PARTITION BY
																		c.Client_Id,
																		c.Eor_Employee_Id
																	ORDER BY
																		c.Pay_Sheet_Id
																   ) AS Running_Balance,


				SUM(c.workedHours) OVER (PARTITION BY
																		c.Client_Id,
																		c.Eor_Employee_Id
																	ORDER BY
																		c.Pay_Sheet_Id
																   ) AS Running_workedHours,

				SUM(c.Pay_Sheet_Taken) OVER (PARTITION BY
																		c.Client_Id,
																		c.Eor_Employee_Id
																	ORDER BY
																		c.Pay_Sheet_Id
																   ) AS Running_Pay_Sheet_Taken

			INTO #runningBalance
			FROM
				 #calcnumbers c
		    --where c.Pay_Sheet_Accrued >= 0.00
			      --AND c.workedHours>=0.00

						UPDATE
					t
			SET
					t.Running_Balance = CONVERT(DECIMAL(18, 2), rb.Running_Balance),
					t.Running_workedHours = 			CONVERT(DECIMAL(18, 6),rb.Running_workedHours),
				    t.Running_Pay_Sheet_Taken  = CONVERT(DECIMAL(18, 6),rb.Running_Pay_Sheet_Taken) 
			FROM
					#calcnumbers    t
				JOIN
					#runningBalance rb
						ON rb.Pay_Sheet_Id = t.Pay_Sheet_Id;

                        
	UPDATE
			ps
	SET
			ps.Vacation_Balance = CONVERT(
											   DECIMAL(18, 2),
											   CASE
												   WHEN (ISNULL(histemp.Vacation_Accrued,0.00) + cal.Running_Balance) - ( ISNULL(histemp.Vacation_Taken,0.00) + cal.Running_Pay_Sheet_Taken ) > vapd.Cap_Hours
														AND vapd.Cap_Hours > 0
													   THEN
													   vapd.Cap_Hours
												   ELSE
											   (ISNULL(histemp.Vacation_Accrued,0.00) + cal.Running_Balance) - (ISNULL(histemp.Vacation_Taken,0.00) + cal.Running_Pay_Sheet_Taken )
											   END
										   ),
			ps.Vacation_Qualified_Hours = ISNULL(histemp.Vacation_Qualified_Hours,0.00) +ISNULL(cal.Running_workedHours,0.00),
			ps.Vacation_Taken           = ISNULL(histemp.Vacation_Taken,0.00)  +ISNULL(cal.Running_Pay_Sheet_Taken, 0),
			ps.Vacation_Accrued         = CONVERT(
											   DECIMAL(18, 2),
											   CASE
												   WHEN (ISNULL(histemp.Vacation_Accrued,0.00) + cal.Running_Balance) - ( ISNULL(histemp.Vacation_Taken,0.00) + cal.Running_Pay_Sheet_Taken ) > vapd.Cap_Hours
														AND vapd.Cap_Hours > 0
													   THEN
													   vapd.Cap_Hours + (ISNULL(histemp.Vacation_Taken,0.00) + cal.Running_Pay_Sheet_Taken)
												   ELSE
											   (ISNULL(histemp.Vacation_Accrued,0.00) + ISNULL(cal.Running_Balance,0.00)) 
											   END
										   )


	FROM
			CapsPay.Vacation_Accrual_Process_Data AS vapd
		
		JOIN
			#calcnumbers cal
					ON cal.Pay_Sheet_Id = vapd.Pay_Sheet_Id
		JOIN 
			CapsPay.Ps_Pay_Sheet AS ps
				ON ps.Pay_Sheet_Id = vapd.Pay_Sheet_Id
					AND ps.Is_Deleted = 0
		LEFT  JOIN
			#histVacation_Accrual_Employee         histemp
				ON histemp.Vacation_Accrual_Employee_Id = vapd.Vacation_Accrual_Employee_Id
				   AND vapd.Is_Deleted =0
        WHERE ps.Vacation_Balance  = 0.00
		--AND   cal.Pay_Sheet_Accrued >= 0.00
		--AND cal.workedHours>=0.00
        

			
			
    

		IF  ( SELECT COUNT(ps.Pay_Sheet_Id)
			  FROM
					CapsPay.Ps_Pay_Sheet ps
				JOIN
					#calcnumbers         cal
						ON cal.Eor_Employee_Id = ps.Eor_Employee_Id
							   AND ps.Is_Deleted = 0
				INNER   JOIN CapsPay.Vacation_Accrual_Employee AS vae
						ON vae.Client_Id = cal.Client_Id
						   AND vae.Eor_Employee_Id = cal.Eor_Employee_Id
						   AND vae.Last_Paysheet_Id = 0 
						   AND vae.Vacation_Accrued > 0.00 ) = 1
           BEGIN 
			UPDATE
					ps
			SET
					
					ps.Vacation_Accrued			= cal.Running_Balance	+ISNULL(vae.Vacation_Accrued, 0),
					ps.Vacation_Balance			= cal.Running_Balance   +ISNULL(vae.Vacation_Accrued, 0)
			FROM
					CapsPay.Ps_Pay_Sheet ps
				JOIN
					#calcnumbers         cal
						ON cal.Pay_Sheet_Id = ps.Pay_Sheet_Id
							   AND ps.Is_Deleted = 0
				INNER   JOIN CapsPay.Vacation_Accrual_Employee AS vae
						ON vae.Client_Id = cal.Client_Id
						   AND vae.Eor_Employee_Id = cal.Eor_Employee_Id
						   AND vae.Vacation_Accrued > 0.00
				 WHERE   vae.Last_Paysheet_Id = 0  
				 AND ps.Vacation_Balance < cal.Running_Balance   +ISNULL(vae.Vacation_Accrued, 0)

	     END 


	
END;
GO