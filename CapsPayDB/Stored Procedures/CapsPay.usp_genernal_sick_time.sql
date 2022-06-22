SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE CapsPay.usp_genernal_sick_time
(
    @P_Start_Date DATE,
    @P_End_Date DATE
)
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    DROP TABLE IF EXISTS #tmp_main_sick_accrual_rule;
    SELECT sr.*
    INTO #tmp_main_sick_accrual_rule
    FROM CapsPay.Sick_Time_Accrual_Rule sr
    WHERE sr.Rule_Name = 'GENERAL SICK TIME'
          AND sr.Is_Deleted = 0
          AND sr.Is_Active = 1;

	
    INSERT INTO CapsPay.Sick_Time_Data
    (
        Client_Id,
        Eor_Employee_Id,
        Timecard_Gross_Id,
        Work_Start_Date,
        Work_End_Date,
        Total_Worked_Hours,
        Sick_Time_Hours,
        Sick_Taken_Hours,
        Is_Negative_Adjustment,
        Days_Gap,
        Day_Work_Start,
        Is_Expired,
        Pay_Date,
        Pay_Year,
        Last_Run_Date,
        Is_Deleted,
        Is_Processed,
	    Client_Sick_Time_Pool_Id
    )
    SELECT DISTINCT
           cl.Client_Id,
           ps.Eor_Employee_Id,
           tcg.Timecard_Gross_Id,
           tcg.Work_Start_Date,
           tcg.Work_End_Date,
           tcg.G_Hours AS Total_Worked_Hours,
           tcg.Sick_Time_Hours,
           CASE
               WHEN tcg.Pay_Type IN ( 'SICK', '91', '432', '328' ) THEN
                   tcg.G_Hours
               ELSE
                   0
           END AS Sick_Taken_Hours,
           ISNULL(tcha.Is_Negative_Adjustment, 0) AS Is_Negative_Adjustment,
           DATEDIFF(
                       DAY,
                       tcg.Work_End_Date,
                       ISNULL(   LEAD(tcg.Work_Start_Date) OVER (PARTITION BY cl.Client_Id,
                                                                              ps.Eor_Employee_Id
                                                                 ORDER BY tcg.Timecard_Gross_Id
                                                                ),
                                 tcg.Work_End_Date
                             )
                   ) AS Days_Gap,
           CONVERT(DATE, NULL) AS Day_Work_Start,
           0 AS Is_Expired,
           ps.Pay_Date,
           ps.Pay_Year,
           GETDATE() AS Last_Run_Date,
           0 AS Is_deleted,
           0 AS Is_Processed,
		   cl.Client_Sick_Time_Pool_Id AS Client_Sick_Time_Pool_Id
    FROM CapsPay.Pr_Invoice_Group ig
        JOIN CapsPay.Ps_Pay_Sheet ps
            ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
               AND ps.Is_Deleted = 0
        JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        JOIN CapsPay.Pa_Batch pb
            ON pb.Batch_Id = tch.Batch_Id
               AND pb.Is_Deleted = 0
        JOIN CapsPay.Cl_Project proj
            ON proj.Project_Id = pb.Project_Id
               AND proj.Is_Deleted = 0
        JOIN CapsPay.Cl_Client cl
            ON cl.Client_Id = proj.Client_Id
               AND cl.Is_Deleted = 0
        JOIN CapsPay.Tc_Timecard_Gross tcg
            ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcg.Is_Deleted = 0
        LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
            ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcha.Is_Deleted = 0
    WHERE ig.Is_Sent_To_Accounting = 1
          AND cl.Is_Sick_Time_Accrual = 1
          AND ps.Pay_Date >= @P_Start_Date
		  AND ps.Pay_Date <= @P_End_Date
		  --AND ps.Eor_Employee_Id IN (1881478,1881479)
          AND NOT EXISTS
    (
        SELECT 1
        FROM CapsPay.Sick_Time_Data std
        WHERE std.Client_Id = cl.Client_Id
              AND std.Eor_Employee_Id = ps.Eor_Employee_Id
              AND std.Timecard_Gross_Id = tcg.Timecard_Gross_Id
    );

DROP TABLE IF EXISTS #tmprehiredgrossline;
SELECT
        sp.Client_Id,
        sp.Eor_Employee_Id,
        MAX(sp.Timecard_Gross_Id) AS Timecard_Gross_Id
INTO
        #tmprehiredgrossline
FROM
        CapsPay.Sick_Time_Data sp
    JOIN
        #tmp_main_sick_accrual_rule        sr
            ON 1 = 1
WHERE
        sp.Days_Gap       > sr.Rehired_Days
        AND sp.Is_Expired = 0
GROUP BY
        sp.Client_Id,
        sp.Eor_Employee_Id;

UPDATE
        sp
SET
        sp.Is_Expired = 1
FROM
        CapsPay.Sick_Time_Data sp
    JOIN
        #tmprehiredgrossline   rcg
            ON rcg.Client_Id              = sp.Client_Id
               AND  rcg.Eor_Employee_Id   = sp.Eor_Employee_Id
               AND  rcg.Timecard_Gross_Id >= sp.Timecard_Gross_Id;

DROP TABLE IF EXISTS #Dayworkstart;
SELECT
        sp.Client_Id,
        sp.Eor_Employee_Id,
        MIN(sp.Work_Start_Date) AS Day_Work_start
INTO
        #Dayworkstart
FROM
        CapsPay.Pr_Invoice_Group              ig
    JOIN
        CapsPay.Ps_Pay_Sheet                  ps
            ON ps.Invoice_Group_Id     = ig.Invoice_Group_Id
               AND  ps.Is_Deleted      = 0
    JOIN
        CapsPay.Tc_Timecard_Header            tch
            ON tch.Pay_Sheet_Id        = ps.Pay_Sheet_Id
               AND  tch.Is_Deleted     = 0
    JOIN
        CapsPay.Pa_Batch                      pb
            ON pb.Batch_Id             = tch.Batch_Id
               AND  pb.Is_Deleted      = 0
    JOIN
        CapsPay.Cl_Project                    proj
            ON proj.Project_Id         = pb.Project_Id
               AND  proj.Is_Deleted    = 0
    JOIN
        CapsPay.Cl_Client                     cl
            ON cl.Client_Id            = proj.Client_Id
               AND  cl.Is_Deleted      = 0
    JOIN
        CapsPay.Tc_Timecard_Gross             tcg
            ON tcg.Timecard_Header_Id  = tch.Timecard_Header_Id
               AND  tcg.Is_Deleted     = 0
    LEFT JOIN
        CapsPay.Tc_Timecard_Header_Adjustment tcha
            ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
               AND  tcha.Is_Deleted    = 0
    JOIN
        CapsPay.Sick_Time_Data                sp
            ON sp.Client_Id            = cl.Client_Id
               AND  sp.Eor_Employee_Id = ps.Eor_Employee_Id
WHERE
        sp.Is_Expired             = 0
        AND tcg.Timecard_Gross_Id >= sp.Timecard_Gross_Id
--				  AND ps.Eor_Employee_Id IN (1881478,1881479)

GROUP BY
        sp.Client_Id,
        sp.Eor_Employee_Id;


UPDATE
        sp
SET
        sp.Day_Work_Start = dws.Day_Work_start
FROM
        CapsPay.Sick_Time_Data sp
    JOIN
        #Dayworkstart          dws
            ON dws.Client_Id            = sp.Client_Id
               AND  dws.Eor_Employee_Id = sp.Eor_Employee_Id
WHERE
        sp.Day_Work_Start IS NULL;


		 DROP TABLE IF EXISTS #Sick_Time_Data_Details;
    SELECT *
    INTO #Sick_Time_Data_Details
    FROM CapsPay.Sick_Time_Data std
    WHERE std.Is_Expired = 0
          AND std.Is_Deleted = 0
          AND std.Is_Processed = 1
		  AND std.Client_Sick_Time_Pool_Id IS NULL

	
			  -- Client Sick Accrual
		  DROP TABLE IF EXISTS #tmp_client_sick_accrual_rule
          SELECT  DISTINCT   cl_rle.sick_time_rule_id,
                     cl_rle.client_id,
                     cl_rle.effective_date,
                     cl_rle.employee_min_work_hours,
                     cl_rle.employee_min_work_days,
                     cl_rle.employee_min_weekly_work_hours,
                     cl_rle.min_employees_count,
                     cl_rle.max_employee_count,
                     cl_rle.accrual_min_hours,
                     cl_rle.accrual_rate,
                     cl_rle.max_accrual_per_year,
                     cl_rle.is_balance_carry_over,
                     cl_rle.is_payout,
                     cl_rle.is_carry_on_rehire,
                     cl_rle.rehired_days,
                     cl_rle.wait_period_days,
                     cl_rle.is_show_on_check_stub,
                     cl_rle.balance_carry_over_cap,
                     cl_rle.available_balance_cap,
                     cl_rle.front_load_all_employees,
                     cl_rle.is_force_eligibility,
                     cl_rle.client_sick_time_accrual_rule_id
          INTO       #tmp_client_sick_accrual_rule
          FROM       #Sick_Time_Data_Details std
          INNER JOIN CapsPay.Client_Sick_Time_Accrual_Rule cl_rle ON cl_rle.client_id = std.client_id
                                                                     AND cl_rle.is_deleted = 0
                                                                     AND cl_rle.is_active = 1
		JOIN #tmp_main_sick_accrual_rule sr ON sr.Rule_Id = cl_rle.Sick_Time_Rule_Id

          -- Client Employee Sick Accrual
		  DROP TABLE IF EXISTS #tmp_client_employee_sick_accrual_rule
          SELECT DISTINCT     ce_rle.sick_time_rule_id,
                     ce_rle.client_id,
                     ce_rle.eor_employee_id,
                     ce_rle.max_accrual_per_year,
                     ce_rle.is_apply_sick_time,
                     ce_rle.available_balance_cap,
                     ce_rle.front_load_hours,
                     ce_rle.is_force_eligibility,
                     ce_rle.client_employee_sick_time_accrual_id
          INTO       #tmp_client_employee_sick_accrual_rule
          FROM        #Sick_Time_Data_Details std
		   INNER JOIN  CapsPay.Client_Employee_Sick_Time_Accrual ce_rle ON ce_rle.client_id = std.client_id
                                                                         AND ce_rle.eor_employee_id = std.eor_employee_id
                                                                         AND   ce_rle.is_deleted = 0
                                                                         AND ce_rle.is_apply_sick_time = 1
			JOIN #tmp_main_sick_accrual_rule sr ON sr.Rule_Id = ce_rle.Sick_Time_Rule_Id
		
			DROP TABLE IF EXISTS #tmp_sick_accrual_rule
		   SELECT *
          INTO   #tmp_sick_accrual_rule
          FROM   (
		  SELECT DISTINCT rule_id,
                         state,
                         city,
                         effective_date,
                         employee_min_work_hours,
                         employee_min_work_days,
                         employee_min_weekly_work_hours,
                         min_employees_count,
                         max_employee_count,
                         accrual_min_hours,
                         accrual_rate,
                         max_accrual_per_year,
                         is_balance_carry_over,
                         is_payout,
                         is_carry_on_rehire,
                         rehired_days,
                         wait_period_days,
                         is_show_on_check_stub,
                         balance_carry_over_cap,
                         available_balance_cap,
                         0 AS front_load_hours,
                         is_active,
                         is_deleted,
                         NULL AS client_id,
                         NULL AS eor_employee_id,
                         0  AS isforceeligibility,
                         NULL AS client_sick_time_rule_id,
                         NULL AS Client_Employee_Sick_Time_Accrual_Id,
                         NULL AS Pool_Sick_Time_Accrual_Rule_Id,
                         NULL AS Client_Sick_Time_Pool_Id,
                         'Standard' AS Record_type
                  FROM   #tmp_main_sick_accrual_rule
                  UNION ALL
                  SELECT DISTINCT 
				  csr.sick_time_rule_id AS Rule_Id,
                         sr.state AS state,
                         sr.city AS city,
                         csr.effective_date,
                         csr.employee_min_work_hours,
                         csr.employee_min_work_days,
                         csr.employee_min_weekly_work_hours,
                         csr.min_employees_count,
                         csr.max_employee_count,
                         csr.accrual_min_hours,
                         csr.accrual_rate,
                         csr.max_accrual_per_year,
                         csr.is_balance_carry_over,
                         csr.is_payout,
                         csr.is_carry_on_rehire,
                         csr.rehired_days,
                         csr.wait_period_days,
                         csr.is_show_on_check_stub,
                         csr.balance_carry_over_cap,
                         csr.available_balance_cap,
                         csr.front_load_all_employees AS front_load_hours,
                         1 AS is_active,
                         0 AS is_deleted,
                         csr.client_id AS client_id,
                         NULL AS eor_employee_id,
                         csr.is_force_eligibility AS isforceeligibility,
                         csr.client_sick_time_accrual_rule_id AS client_sick_time_rule_id,
                         NULL AS Client_Employee_Sick_Time_Accrual_Id,
                         NULL AS Pool_Sick_Time_Accrual_Rule_Id,
                         NULL AS Client_Sick_Time_Pool_Id,
                         'Client' AS Record_type
                  FROM   #tmp_client_sick_accrual_rule csr
                  JOIN   CapsPay.Sick_Time_Accrual_Rule sr ON sr.rule_id = csr.sick_time_rule_id
                                                              AND sr.is_deleted = 0
                                                              AND sr.is_active = 1				 
                  UNION ALL
                  SELECT   DISTINCT rule_id,
                            state,
                            city,
                            IIF(csrle.client_sick_time_accrual_rule_id IS NOT NULL, csrle.effective_date, srle.effective_date) AS Effective_Date,
                            IIF(csrle.client_sick_time_accrual_rule_id IS NOT NULL, csrle.employee_min_work_hours, srle.employee_min_work_hours) AS employee_min_work_hours,
                            IIF(csrle.client_sick_time_accrual_rule_id IS NOT NULL, csrle.employee_min_work_days, srle.employee_min_work_days) AS employee_min_work_days,
                            IIF(csrle.client_sick_time_accrual_rule_id IS NOT NULL, csrle.employee_min_weekly_work_hours, srle.employee_min_weekly_work_hours) AS employee_min_weekly_work_hours,
                            IIF(csrle.client_sick_time_accrual_rule_id IS NOT NULL, csrle.min_employees_count, srle.min_employees_count) AS min_employees_count,
                            IIF(csrle.client_sick_time_accrual_rule_id IS NOT NULL, csrle.max_employee_count, srle.max_employee_count) AS max_employee_count,
                            IIF(csrle.client_sick_time_accrual_rule_id IS NOT NULL, csrle.accrual_min_hours, srle.accrual_min_hours) AS accrual_min_hours,
                            IIF(csrle.client_sick_time_accrual_rule_id IS NOT NULL, csrle.accrual_rate, srle.accrual_rate) AS accrual_rate,
                            cerle.max_accrual_per_year,
                            IIF(csrle.client_sick_time_accrual_rule_id IS NOT NULL, csrle.is_balance_carry_over, srle.is_balance_carry_over) AS is_balance_carry_over,
                            IIF(csrle.client_sick_time_accrual_rule_id IS NOT NULL, csrle.is_payout, srle.is_payout) AS is_payout,
                            IIF(csrle.client_sick_time_accrual_rule_id IS NOT NULL, csrle.is_carry_on_rehire, srle.is_carry_on_rehire) AS is_carry_on_rehire,
                            IIF(csrle.client_sick_time_accrual_rule_id IS NOT NULL, csrle.rehired_days, srle.rehired_days) AS rehired_days,
                            IIF(csrle.client_sick_time_accrual_rule_id IS NOT NULL, csrle.wait_period_days, srle.wait_period_days) AS wait_period_days,
                            IIF(csrle.client_sick_time_accrual_rule_id IS NOT NULL, csrle.is_show_on_check_stub, srle.is_show_on_check_stub) AS is_show_on_check_stub,
                            IIF(csrle.client_sick_time_accrual_rule_id IS NOT NULL, csrle.balance_carry_over_cap, srle.balance_carry_over_cap) AS balance_carry_over_cap,
                            cerle.available_balance_cap,
                            cerle.front_load_hours,
                            cerle.is_apply_sick_time AS Is_Active,
                            srle.is_deleted,
                            cerle.client_id,
                            cerle.eor_employee_id,
                            cerle.is_force_eligibility,
                            NULL AS Client_Sick_Time_Accrual_Rule_Id,
                            cerle.client_employee_sick_time_accrual_id,
                            NULL AS Pool_Sick_Time_Accrual_Rule_Id,
                            NULL AS Client_Sick_Time_Pool_Id,
                            'Client_Employee' AS Record_type
                  FROM      #tmp_client_employee_sick_accrual_rule cerle
                  JOIN      #tmp_main_sick_accrual_rule srle ON srle.rule_id = cerle.sick_time_rule_id
                  LEFT JOIN #tmp_client_sick_accrual_rule csrle ON cerle.sick_time_rule_id = csrle.sick_time_rule_id
				  AND csrle.Client_Id = cerle.Client_Id 
				 LEFT  JOIN #Sick_Time_Data_Details STD ON  STD.Client_Id = cerle.Client_Id AND STD.Eor_Employee_Id = cerle.Eor_Employee_Id
				  ) AS a
				  

DROP TABLE IF EXISTS #Sick_Time_Data
    SELECT DISTINCT std.*,
           sr.Rule_Id,
		   sr.client_sick_time_rule_id,
		   sr.Client_Employee_Sick_Time_Accrual_Id
		     INTO #Sick_Time_Data
    FROM #Sick_Time_Data_Details std
        JOIN #tmp_sick_accrual_rule sr
            ON sr.client_id = std.Client_Id
			WHERE std.Client_Sick_Time_Pool_Id IS null; 
			
    DROP TABLE IF EXISTS #work_Dates;
    SELECT DISTINCT
           std.Client_Id,
           std.Eor_Employee_Id,
           std.Work_Start_Date,
           std.Work_End_Date,
           std.Rule_Id,std.Sick_Time_Hours,
		   std.client_sick_time_rule_id,
		   std.Client_Employee_Sick_Time_Accrual_Id
	    INTO #work_Dates
    FROM #Sick_Time_Data std
    WHERE std.Is_Negative_Adjustment = 0
          AND std.Is_Expired = 0
          AND std.Is_Deleted = 0;


    DROP TABLE IF EXISTS #work_Days;
    SELECT DISTINCT
           wd.Client_Id,
           wd.Eor_Employee_Id,
           DATEDIFF(DAY, wd.Work_Start_Date, wd.Work_End_Date) + 1 AS workdays,
           wd.Rule_Id,
		   wd.Sick_Time_Hours,
		   wd.client_sick_time_rule_id,
		   wd.Client_Employee_Sick_Time_Accrual_Id
    INTO #work_Days
    FROM #work_Dates wd;


    DROP TABLE IF EXISTS #sum_Days;
    SELECT DISTINCT
           wd.Client_Id,
           wd.Eor_Employee_Id,
           SUM(wd.workdays) AS sumworkdays,
           wd.Rule_Id,
		   wd.Sick_Time_Hours,
		   wd.client_sick_time_rule_id,
		   wd.Client_Employee_Sick_Time_Accrual_Id
    INTO #sum_Days
    FROM #work_Days wd
    GROUP BY wd.Client_Id,
             wd.Eor_Employee_Id,
             wd.Rule_Id,
			 wd.Sick_Time_Hours,
			 wd.client_sick_time_rule_id,
		   wd.Client_Employee_Sick_Time_Accrual_Id ;

			 --SELECT * FROM #sum_Days
    DROP TABLE IF EXISTS #mini_workdays_qualified_list;
 
 SELECT DISTINCT
           sd.Client_Id,
           sd.Eor_Employee_Id,
           sumworkdays,
           sd.Rule_Id,
		  sd.Sick_Time_Hours,
		  sd.client_sick_time_rule_id,
		  sd.Client_Employee_Sick_Time_Accrual_Id
	    INTO #mini_workdays_qualified_list
    FROM #sum_Days sd
        JOIN #tmp_sick_accrual_rule sr
            ON sr.Rule_Id = sd.Rule_Id
        JOIN #tmp_client_sick_accrual_rule csar ON csar.Client_Id = sd.Client_Id 
		AND csar.Sick_Time_Rule_Id=sr.Rule_Id
	LEFT JOIN #tmp_sick_accrual_rule csr  ON csr.Client_Sick_Time_Rule_Id IS NOT NULL AND  csr.Client_Sick_Time_Rule_Id = sr.Client_Sick_Time_Rule_Id
            and sr.Rule_Id = sd.Rule_Id
    WHERE sd.sumworkdays >= COALESCE(csr.Employee_Min_Work_Days,sr.Employee_Min_Work_Days);

    --------------------hours--------------------------------------
    DROP TABLE IF EXISTS #min_hours_qualified_list;
    SELECT DISTINCT
           a.Client_Id,
           a.Eor_Employee_Id,
           sr.Rule_Id,
		  a.Sick_Time_Hours,
		  a.client_sick_time_rule_id,
		  a.Client_Employee_Sick_Time_Accrual_Id
        INTO #min_hours_qualified_list
    FROM
    (
        SELECT DISTINCT std.Client_Id,
               std.Eor_Employee_Id,
               SUM(std.Total_Worked_Hours) AS Total_Worked_Hours,
               std.Rule_Id,
		  std.Sick_Time_Hours,
		  std.client_sick_time_rule_id,
		  std.Client_Employee_Sick_Time_Accrual_Id
           FROM #Sick_Time_Data std
        WHERE std.Is_Expired = 0
              AND std.Is_Deleted = 0
        GROUP BY std.Client_Id,
                 std.Eor_Employee_Id,
                 std.Rule_Id,
				 STD.Sick_Time_Hours,
		         STD.client_sick_time_rule_id,
		         STD.Client_Employee_Sick_Time_Accrual_Id
    ) AS a
        JOIN #tmp_sick_accrual_rule sr
            ON sr.Rule_Id = a.Rule_Id
		LEFT JOIN #tmp_sick_accrual_rule csr  ON csr.client_sick_time_rule_id IS NOT NULL AND  csr.Client_Sick_Time_Rule_Id = sr.Client_Sick_Time_Rule_Id
            and sr.Rule_Id = a.Rule_Id
    WHERE a.Total_Worked_Hours >= COALESCE(csr.Employee_Min_Work_Hours,sr.Employee_Min_Work_Hours);

    DROP TABLE IF EXISTS #sick_hours;
    SELECT DISTINCT
           std.Client_Id,
           std.Eor_Employee_Id,
           SUM(IIF(YEAR(std.Work_Start_Date) >= YEAR(GETDATE()), std.Total_Worked_Hours, 0)) AS Total_Worked_Hours,
           SUM(std.Sick_Taken_Hours) AS Sick_Taken_Hours,
           MAX(std.Work_End_Date) AS lastworkdate,
           MAX(std.Pay_Date) AS lastpaydate,
           SUM(IIF(YEAR(std.Work_Start_Date) < YEAR(GETDATE()), std.Total_Worked_Hours, 0)) AS previous_year_Worked_Hours,
           MIN(std.Work_Start_Date) AS Day_work_start,
           std.Rule_Id,
		   std.Sick_Time_Hours,
		   std.client_sick_time_rule_id,
		   std.Client_Employee_Sick_Time_Accrual_Id
       INTO #sick_hours
    FROM #Sick_Time_Data std
    WHERE std.Is_Expired = 0
          AND std.Is_Deleted = 0
    GROUP BY std.Client_Id,
             std.Eor_Employee_Id,
             std.Rule_Id,
		   std.Sick_Time_Hours,
		   std.client_sick_time_rule_id,
		   std.Client_Employee_Sick_Time_Accrual_Id;



    DROP TABLE IF EXISTS #wait_period_qualified_list;
    SELECT DISTINCT std.Client_Id,
           std.Eor_Employee_Id,
           std.Rule_Id,
		   std.Sick_Time_Hours,
		   std.client_sick_time_rule_id,
		   std.Client_Employee_Sick_Time_Accrual_Id
     INTO #wait_period_qualified_list
    FROM #tmp_sick_accrual_rule sr
        JOIN #sick_hours std
            ON std.Rule_Id = sr.Rule_Id		
		LEFT JOIN #tmp_sick_accrual_rule csr  ON csr.client_sick_time_rule_id IS NOT NULL AND  csr.Client_Sick_Time_Rule_Id = sr.Client_Sick_Time_Rule_Id
            and sr.Rule_Id = sr.Rule_Id
    WHERE DATEDIFF(DAY, std.Day_work_start, GETDATE()) >= COALESCE(csr.Wait_Period_Days,sr.Wait_Period_Days);



    DROP TABLE IF EXISTS #eligile_list;
    SELECT DISTINCT
           a.Client_Id,
           a.Eor_Employee_Id,
           a.Rule_Id,
		  a.Sick_Time_Hours,
		  a.client_sick_time_rule_id,
		  a.Client_Employee_Sick_Time_Accrual_Id
	       INTO #eligile_list
    FROM
    (
        SELECT DISTINCT
               Client_Id,
               Eor_Employee_Id,
               Rule_Id,
		       Sick_Time_Hours,
		       client_sick_time_rule_id,
		       Client_Employee_Sick_Time_Accrual_Id
		        FROM #wait_period_qualified_list
        UNION
        SELECT DISTINCT
               Client_Id,
               Eor_Employee_Id,
               Rule_Id,
		       Sick_Time_Hours,
		       client_sick_time_rule_id,
		       Client_Employee_Sick_Time_Accrual_Id
		        FROM #mini_workdays_qualified_list
        UNION
        SELECT DISTINCT
               Client_Id,
               Eor_Employee_Id,
               Rule_Id,
		       Sick_Time_Hours,
		       client_sick_time_rule_id,
		       Client_Employee_Sick_Time_Accrual_Id
        FROM #min_hours_qualified_list
    ) AS a
    WHERE EXISTS
    (
        SELECT 1
        FROM #wait_period_qualified_list w
        WHERE w.Client_Id = a.Client_Id
              AND w.Eor_Employee_Id = a.Eor_Employee_Id
              AND w.Rule_Id = a.Rule_Id
    )
          AND EXISTS
    (
        SELECT 1
        FROM #wait_period_qualified_list w
        WHERE w.Client_Id = a.Client_Id
              AND w.Eor_Employee_Id = a.Eor_Employee_Id
              AND w.Rule_Id = a.Rule_Id
    )
          AND EXISTS
    (
        SELECT 1
        FROM #mini_workdays_qualified_list w
        WHERE w.Client_Id = a.Client_Id
              AND w.Eor_Employee_Id = a.Eor_Employee_Id
              AND w.Rule_Id = a.Rule_Id
    );

    DROP TABLE IF EXISTS #accrual_hours;
    SELECT DISTINCT sh.Client_Id,
           sh.Eor_Employee_Id,
           sr.Rule_Id,
		   CASE    WHEN  sh.client_sick_time_rule_id IS NOT NULL AND   sh.Client_Employee_Sick_Time_Accrual_Id IS NOT NULL
		                         AND csr.IsForceEligibility =0 AND  cesr.IsForceEligibility =0
			  THEN    IIF(((sh.Total_Worked_Hours * csr.Accrual_Rate) / csr.Accrual_Min_Hours) <= ISNULL(cesr.Max_Accrual_Per_Year,csr.Max_Accrual_Per_Year),
               ((sh.Total_Worked_Hours * csr.Accrual_Rate) / csr.Accrual_Min_Hours),
              ISNULL(cesr.Max_Accrual_Per_Year,csr.Max_Accrual_Per_Year))
			   ELSE
			    IIF(((sh.Total_Worked_Hours * sr.Accrual_Rate) / sr.Accrual_Min_Hours) <= sr.Max_Accrual_Per_Year,
               ((sh.Total_Worked_Hours * sr.Accrual_Rate) / sr.Accrual_Min_Hours),
               sr.Max_Accrual_Per_Year)
			   END 
			   AS totalsicktimeavailable,
           CASE
		       WHEN csr.Is_Balance_Carry_Over = 1
                    AND ISNULL(csr.Balance_Carry_Over_Cap, 0) > 0 AND csr.client_sick_time_rule_id IS NOT NULL THEN
                   IIF(((sh.previous_year_Worked_Hours * csr.Accrual_Rate) / csr.Accrual_Min_Hours) <= ISNULL(csr.Balance_Carry_Over_Cap,csr.Balance_Carry_Over_Cap),
                       ((sh.previous_year_Worked_Hours * csr.Accrual_Rate) / csr.Accrual_Min_Hours),
                       ISNULL(csr.Balance_Carry_Over_Cap,csr.Balance_Carry_Over_Cap))
                ELSE
                   0
           END AS prevyearsicktimeavailable,
		       sh.Sick_Time_Hours,
		       sh.client_sick_time_rule_id,
		       sh.Client_Employee_Sick_Time_Accrual_Id
    INTO #accrual_hours
    FROM #sick_hours sh
        JOIN #tmp_sick_accrual_rule sr
            ON sr.Rule_Id = sh.Rule_Id 
			LEFT JOIN #tmp_sick_accrual_rule csr  ON csr.client_sick_time_rule_id IS NOT NULL AND  csr.Client_Sick_Time_Rule_Id = sr.Client_Sick_Time_Rule_Id
            and sr.Rule_Id = sr.Rule_Id
					LEFT JOIN #tmp_sick_accrual_rule cesr  ON cesr.Client_Employee_Sick_Time_Accrual_Id IS NOT NULL AND  cesr.Client_Employee_Sick_Time_Accrual_Id = sr.Client_Employee_Sick_Time_Accrual_Id
            and sr.Rule_Id = sr.Rule_Id;



    UPDATE sp
    SET sp.Total_Worked_Hours = sh.Total_Worked_Hours,
        sp.Total_Sick_Time_Availble =  CASE    WHEN  csr.client_sick_time_rule_id IS NOT NULL AND   cesr.Client_Employee_Sick_Time_Accrual_Id IS NOT NULL
		                         AND cesr.IsForceEligibility =0 AND csr.IsForceEligibility =0
								 THEN IIF(
                                          sp.Total_Sick_Time_Availble + ach.totalsicktimeavailable >= COALESCE(cesr.Max_Accrual_Per_Year,csr.Max_Accrual_Per_Year,sr.Max_Accrual_Per_Year),
                                          COALESCE(cesr.Max_Accrual_Per_Year,csr.Max_Accrual_Per_Year,sr.Max_Accrual_Per_Year),
                                          sp.Total_Sick_Time_Availble + ach.totalsicktimeavailable)
										 ELSE
										  IIF(
                                          sp.Total_Sick_Time_Availble + ach.totalsicktimeavailable >= sr.Max_Accrual_Per_Year,
                                          sr.Max_Accrual_Per_Year,
                                          sp.Total_Sick_Time_Availble + ach.totalsicktimeavailable) END ,
        sp.Total_Sick_Time_Taken = sh.Sick_Taken_Hours,
        sp.Is_Eligible = IIF(elig.Eor_Employee_Id IS NOT NULL, 1, 0),
        sp.Last_Worked_Date = sh.lastworkdate,
        sp.Last_Paid_Date = sh.lastpaydate,
        sp.Last_Run_Date = GETDATE(),
        sp.prev_year_sick_time_available = CASE
                                               WHEN ISNULL(csr.Is_Balance_Carry_Over,sr.Balance_Carry_Over_Cap) = 1
                                                    AND ISNULL(csr.Balance_Carry_Over_Cap, 0) > 0 AND cesr.client_sick_time_rule_id IS NOT NULL  AND csr.client_sick_time_rule_id IS NOT NULL
													THEN
                                                   IIF(((sp.prev_year_sick_time_available
                                                         + ach.prevyearsicktimeavailable
                                                        ) - sh.Sick_Taken_Hours
                                                       ) >= ISNULL(
                                                                      COALESCE(cesr.Available_Balance_Cap,csr.Balance_Carry_Over_Cap,sr.Balance_Carry_Over_Cap),
                                                                      0
                                                                  ),
                                                       ISNULL(csr.Balance_Carry_Over_Cap, 0),
                                                       ((sp.prev_year_sick_time_available
                                                         + ach.prevyearsicktimeavailable
                                                        ) - sh.Sick_Taken_Hours
                                                       ))
							
                                           END
    FROM CapsPay.Sick_Time_Accrual_Processed_Data sp
        JOIN #sick_hours sh
            ON sh.Client_Id = sp.Client_Id
               AND sh.Eor_Employee_Id = sp.Eor_Employee_Id
        JOIN #tmp_sick_accrual_rule sr
            ON sp.rule_id = sr.Rule_Id
        LEFT JOIN #eligile_list elig
            ON elig.Client_Id = sh.Client_Id
               AND elig.Eor_Employee_Id = sh.Eor_Employee_Id
               AND elig.Rule_Id = sh.Rule_Id
        JOIN #accrual_hours ach
            ON ach.Client_Id = sh.Client_Id
               AND ach.Eor_Employee_Id = sh.Eor_Employee_Id
               AND ach.Rule_Id = sr.Rule_Id 
					LEFT JOIN #tmp_sick_accrual_rule csr  ON csr.client_sick_time_rule_id IS NOT NULL AND  csr.Client_Sick_Time_Rule_Id = sr.Client_Sick_Time_Rule_Id
            and sr.Rule_Id = sr.Rule_Id
					LEFT JOIN #tmp_sick_accrual_rule cesr  ON cesr.Client_Employee_Sick_Time_Accrual_Id IS NOT NULL AND  cesr.Client_Employee_Sick_Time_Accrual_Id = sr.Client_Employee_Sick_Time_Accrual_Id
            and sr.Rule_Id = sr.Rule_Id;


			  
    INSERT INTO CapsPay.Sick_Time_Accrual_Processed_Data
    (
        Client_Id,
        Eor_Employee_Id,
        Work_State,
        City,
        Total_Worked_Hours,
        Total_Sick_Time_Availble,
        Total_Sick_Time_Taken,
        Last_Worked_Date,
        Last_Paid_Date,
        Rehire_Date,
        Last_Run_Date,
        Num_Worked_Days,
        Is_Eligible,
        prev_year_sick_time_available,
        partial_hours,
        rule_id,
        is_deleted,
        processed_week_number,
        tmp_id,
        All_Years_Worked_Hours,
        First_Worked_Date,
        Am_Customer_Num,
        Is_Covid_Sick_Time,
        Pay_Type_Id,
        Employee_Work_Type,
        Verbiage
    )
    SELECT DISTINCT
           sh.Client_Id,
           sh.Eor_Employee_Id,
           sr.State AS Work_State,
           sr.City AS City,
           sh.Total_Worked_Hours,
           ach.totalsicktimeavailable AS Total_Sick_Time_Available,
           sh.Sick_Taken_Hours AS Total_Sick_Time_Taken,
           sh.lastworkdate AS Last_Worked_Date,
           sh.lastpaydate AS Last_Paid_Date,
           null AS Rehire_Date,
           GETDATE() AS Last_Run_Date,
           NULL AS Num_Worked_Days,
           IIF(elig.Eor_Employee_Id IS NOT NULL, 1, 0) AS Is_Eligible,
           ach.prevyearsicktimeavailable AS prev_year_sick_time_available,
           0 AS Partial_Hours,
           sr.Rule_Id,
           0 AS Is_Deleted,
           NULL AS proc_week_num,
           NULL AS Tmp_Id,
           NULL AS All_Work_Hours,
           sh.Day_work_start AS First_Worked_Date,
           NULL AS Am_Customer_Num,
           0 AS Is_Covid_Sick_Time,
           NULL AS Pay_Type_Id,
           NULL AS Employee_Work_Type,
           NULL AS Verbiage
    FROM #sick_hours sh
        JOIN #tmp_sick_accrual_rule sr
            ON sr.Rule_Id = sh.Rule_Id

        LEFT JOIN #eligile_list elig
            ON elig.Client_Id = sh.Client_Id
               AND elig.Eor_Employee_Id = sh.Eor_Employee_Id
               AND elig.Rule_Id = sh.Rule_Id
        JOIN #accrual_hours ach
            ON ach.Client_Id = sh.Client_Id
               AND ach.Eor_Employee_Id = sh.Eor_Employee_Id
               AND ach.Rule_Id = sr.Rule_Id
			    
    WHERE NOT EXISTS
    (
        SELECT 1
        FROM CapsPay.Sick_Time_Accrual_Processed_Data sp
            JOIN #sick_hours sh
                ON sh.Client_Id = sp.Client_Id
                   AND sh.Eor_Employee_Id = sp.Eor_Employee_Id
                   AND sp.rule_id = sr.Rule_Id
    );

    INSERT INTO CapsPay.Sick_Time_Accrual_Processed_History_Data
    (
        Client_Id,
        Eor_Employee_Id,
        Work_State,
        City,
        Total_Worked_Hours,
        Total_Sick_Time_Availble,
        Total_Sick_Time_Taken,
        Last_Worked_Date,
        Last_Paid_Date,
        Rehire_Date,
        Last_Run_Date,
        Num_Worked_Days,
        Is_Eligible,
        prev_year_sick_time_available,
        partial_hours,
        rule_id,
        is_deleted,
        processed_week_number,
        All_Years_Worked_Hours,
        First_Worked_Date,
        Am_Customer_Num,
        Is_Covid_Sick_Time,
        Pay_Type_Id,
        Employee_Work_Type,
        Verbiage
    )
    SELECT sp.Client_Id,
           sp.Eor_Employee_Id,
           sp.Work_State,
           sp.City,
           sp.Total_Worked_Hours,
           +sp.Total_Sick_Time_Availble,
           sp.Total_Sick_Time_Taken,
           sp.Last_Worked_Date,
           sp.Last_Paid_Date,
           sp.Rehire_Date,
           sp.Last_Run_Date,
           sp.Num_Worked_Days,
           sp.Is_Eligible,
           sp.prev_year_sick_time_available,
           sp.partial_hours,
           sr.Rule_Id,
           sp.is_deleted,
           sp.processed_week_number,
           sp.All_Years_Worked_Hours,
           sp.First_Worked_Date,
           sp.Am_Customer_Num,
           sp.Is_Covid_Sick_Time,
           sp.Pay_Type_Id,
           sp.Employee_Work_Type,
           sp.Verbiage
    FROM CapsPay.Sick_Time_Accrual_Processed_Data sp
        JOIN #tmp_sick_accrual_rule sr
            ON sr.Rule_Id = sp.rule_id
               AND sr.Is_Deleted = 0
    WHERE sp.Last_Run_Date = CONVERT(DATE, GETDATE())
          AND sp.is_deleted = 0;

    UPDATE sp
    SET sp.Is_Processed = 1
    FROM CapsPay.Sick_Time_Data sp
        JOIN #Sick_Time_Data tsp
            ON tsp.Timecard_Gross_Id = sp.Timecard_Gross_Id;

END;
