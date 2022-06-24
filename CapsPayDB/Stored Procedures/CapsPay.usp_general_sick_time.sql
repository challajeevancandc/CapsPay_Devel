SET QUOTED_IDENTIFIER ON;
GO

CREATE PROCEDURE CapsPay.usp_general_sick_time
(
    @P_Start_Date DATE,
    @P_End_Date DATE,
    @P_Eor_Employee_Id INT

)
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
      --Audit
      INSERT INTO CapsPay.Sick_Time_Audit
                  (invoice_groups,
                   rerun_start_date,
                   rerun_end_date,
                   run_on,
				   run_by)
      VALUES      ( @P_Eor_Employee_Id,-- Invoice_Groups - nvarchar(max)
                    @P_Start_Date,-- Rerun_Start_Date - nvarchar(100)
                    @P_End_Date,-- Rerun_End_Date - nvarchar(100)
                    GETDATE(), -- Run_On - datetime
					'3' --1 for regular, 2 for hollywood, 3 for general
      );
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
           CASE
               WHEN tcg.Pay_Type NOT IN ( 'SICK', '91', '432', '328' ) THEN
                   tcg.G_Hours
               ELSE
                   0
           END AS Total_Worked_Hours,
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
                      
                       COALESCE(   LAG(tcg.Work_End_Date) OVER (PARTITION BY cl.Client_Id,
                                                                                ps.Eor_Employee_Id
                                                                   ORDER BY tcg.Timecard_Gross_Id
                                                                  ),
                                   tcg.Work_Start_Date
                               ),
							    tcg.Work_Start_Date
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
        JOIN CapsPay.Pr_Pay_Type pt
            ON pt.Pay_Type_Id = tcg.Pay_Type_Id
               AND pt.Is_Deleted = 0
               AND (pt.Is_Sicktime_Accrual = 1 OR pt.Pay_Type IN ('SICK', '91', '432', '328'))

    WHERE ig.Is_Sent_To_Accounting = 1
          AND cl.Is_Sick_Time_Accrual = 1
          AND ps.Pay_Date >= @P_Start_Date
          AND ps.Pay_Date <= @P_End_Date
          AND
          (
              @P_Eor_Employee_Id IS NULL
              OR ps.Eor_Employee_Id = @P_Eor_Employee_Id
          )
         AND cl.Client_Sick_Time_Pool_Id IS  NULL
          AND NOT EXISTS
    (
        SELECT 1
        FROM CapsPay.Sick_Time_Data std
        WHERE std.Client_Id = cl.Client_Id
              AND std.Eor_Employee_Id = ps.Eor_Employee_Id
              AND std.Timecard_Gross_Id = tcg.Timecard_Gross_Id
			  AND std.Is_Deleted=0
    );

    DROP TABLE IF EXISTS #Dayworkstart;
    SELECT sp.Client_Id,
           sp.Eor_Employee_Id,
           MIN(sp.Work_Start_Date) AS Day_Work_start
    INTO #Dayworkstart
    FROM CapsPay.Sick_Time_Data sp
        JOIN CapsPay.Cl_Client cl
            ON cl.Client_Id = sp.Client_Id
               AND cl.Is_Deleted = 0
        JOIN CapsPay.Cl_Project proj
            ON cl.Client_Id = proj.Client_Id
               AND proj.Is_Deleted = 0
        JOIN CapsPay.Pa_Batch pb
            ON pb.Project_Id = proj.Project_Id
               AND pb.Is_Deleted = 0
        JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Batch_Id = pb.Batch_Id
               AND tch.Is_Deleted = 0
        JOIN CapsPay.Tc_Timecard_Gross tcg
            ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcg.Is_Deleted = 0
        JOIN CapsPay.Ps_Pay_Sheet ps
            ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
               AND ps.Is_Deleted = 0
        JOIN CapsPay.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
               AND ig.Is_Deleted = 0
        LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
            ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcha.Is_Deleted = 0
    WHERE sp.Is_Expired = 0
          AND tcg.Timecard_Gross_Id >= sp.Timecard_Gross_Id
          AND
          (
              @P_Eor_Employee_Id IS NULL
              OR ps.Eor_Employee_Id = @P_Eor_Employee_Id
          )
    GROUP BY sp.Client_Id,
             sp.Eor_Employee_Id;

    UPDATE sp
    SET sp.Day_Work_Start = dws.Day_Work_start
    FROM CapsPay.Sick_Time_Data sp
        JOIN #Dayworkstart dws
            ON dws.Client_Id = sp.Client_Id
               AND dws.Eor_Employee_Id = sp.Eor_Employee_Id
    WHERE sp.Day_Work_Start IS NULL;

    DROP TABLE IF EXISTS #Sick_Time_Data_details;
    SELECT std.*,
           NULL AS Rule_Id,
           NULL AS Client_Sick_Time_Rule_Id,
           NULL AS Client_Employee_Sick_Time_Accrual_Id
    INTO #Sick_Time_Data_details
    FROM CapsPay.Sick_Time_Data std
    WHERE std.Is_Expired = 0
          AND std.Is_Deleted = 0
          AND std.Is_Processed = 0
          AND std.Client_Sick_Time_Pool_Id IS NULL;

    -- Client Sick Accrual
    DROP TABLE IF EXISTS #tmp_client_sick_accrual_rule;
    SELECT DISTINCT
           cl_rle.Sick_Time_Rule_Id,
           cl_rle.Client_Id,
           cl_rle.Effective_Date,
           cl_rle.Employee_Min_Work_Hours,
           cl_rle.Employee_Min_Work_Days,
           cl_rle.Employee_Min_Weekly_Work_Hours,
           cl_rle.Min_Employees_Count,
           cl_rle.Max_Employee_Count,
           cl_rle.Accrual_Min_Hours,
           cl_rle.Accrual_Rate,
           cl_rle.Max_Accrual_Per_Year,
           cl_rle.Is_Balance_Carry_Over,
           cl_rle.Is_Payout,
           cl_rle.Is_Carry_On_Rehire,
           cl_rle.Rehired_Days,
           cl_rle.Wait_Period_Days,
           cl_rle.Is_Show_On_Check_Stub,
           cl_rle.Balance_Carry_Over_Cap,
           cl_rle.Available_Balance_Cap,
           cl_rle.Front_Load_All_Employees,
           cl_rle.Is_Force_Eligibility,
           cl_rle.Client_Sick_Time_Accrual_Rule_Id
    INTO #tmp_client_sick_accrual_rule
    FROM #Sick_Time_Data_details std
        INNER JOIN CapsPay.Client_Sick_Time_Accrual_Rule cl_rle
            ON cl_rle.Client_Id = std.Client_Id
               AND cl_rle.Is_Deleted = 0
               AND cl_rle.Is_Active = 1
        JOIN #tmp_main_sick_accrual_rule sr
            ON sr.Rule_Id = cl_rle.Sick_Time_Rule_Id;

    -- Client Employee Sick Accrual
    DROP TABLE IF EXISTS #tmp_client_employee_sick_accrual_rule;
    SELECT DISTINCT
           ce_rle.Sick_Time_Rule_Id,
           ce_rle.Client_Id,
           ce_rle.Eor_Employee_Id,
           ce_rle.Max_Accrual_Per_Year,
           ce_rle.Is_Apply_Sick_Time,
           ce_rle.Available_Balance_Cap,
           ce_rle.Front_Load_Hours,
           ce_rle.Is_Force_Eligibility,
           ce_rle.Client_Employee_Sick_Time_Accrual_Id
    INTO #tmp_client_employee_sick_accrual_rule
    FROM #Sick_Time_Data_details std
        INNER JOIN CapsPay.Client_Employee_Sick_Time_Accrual ce_rle
            ON ce_rle.Client_Id = std.Client_Id
               AND ce_rle.Eor_Employee_Id = std.Eor_Employee_Id
               AND ce_rle.Is_Deleted = 0
               AND ce_rle.Is_Apply_Sick_Time = 1
        JOIN #tmp_main_sick_accrual_rule sr
            ON sr.Rule_Id = ce_rle.Sick_Time_Rule_Id;

    DROP TABLE IF EXISTS #tmp_sick_accrual_rule;
    SELECT *
    INTO #tmp_sick_accrual_rule
    FROM
    (
        SELECT DISTINCT
               Rule_Id,
               State,
               City,
               Effective_Date,
               Employee_Min_Work_Hours,
               Employee_Min_Work_Days,
               Employee_Min_Weekly_Work_Hours,
               Min_Employees_Count,
               Max_Employee_Count,
               Accrual_Min_Hours,
               Accrual_Rate,
               Max_Accrual_Per_Year,
               Is_Balance_Carry_Over,
               Is_Payout,
               Is_Carry_On_Rehire,
               Rehired_Days,
               Wait_Period_Days,
               is_show_on_check_stub,
               Balance_Carry_Over_Cap,
               Available_Balance_Cap,
               0 AS front_load_hours,
               Is_Active,
               Is_Deleted,
               NULL AS client_id,
               NULL AS eor_employee_id,
               0 AS isforceeligibility,
               NULL AS Client_Sick_Time_Rule_Id,
               NULL AS Client_Employee_Sick_Time_Accrual_Id,
               NULL AS Pool_Sick_Time_Accrual_Rule_Id,
               NULL AS Client_Sick_Time_Pool_Id,
               'Standard' AS Record_type
        FROM #tmp_main_sick_accrual_rule
        UNION ALL
        SELECT DISTINCT
               csr.Sick_Time_Rule_Id AS Rule_Id,
               sr.State AS state,
               sr.City AS city,
               csr.Effective_Date,
               csr.Employee_Min_Work_Hours,
               csr.Employee_Min_Work_Days,
               csr.Employee_Min_Weekly_Work_Hours,
               csr.Min_Employees_Count,
               csr.Max_Employee_Count,
               csr.Accrual_Min_Hours,
               csr.Accrual_Rate,
               csr.Max_Accrual_Per_Year,
               csr.Is_Balance_Carry_Over,
               csr.Is_Payout,
               csr.Is_Carry_On_Rehire,
               csr.Rehired_Days,
               csr.Wait_Period_Days,
               csr.Is_Show_On_Check_Stub,
               csr.Balance_Carry_Over_Cap,
               csr.Available_Balance_Cap,
               csr.Front_Load_All_Employees AS front_load_hours,
               1 AS is_active,
               0 AS is_deleted,
               csr.Client_Id AS client_id,
               NULL AS eor_employee_id,
               csr.Is_Force_Eligibility AS isforceeligibility,
               csr.Client_Sick_Time_Accrual_Rule_Id AS Client_Sick_Time_Rule_Id,
               NULL AS Client_Employee_Sick_Time_Accrual_Id,
               NULL AS Pool_Sick_Time_Accrual_Rule_Id,
               NULL AS Client_Sick_Time_Pool_Id,
               'Client' AS Record_type
        FROM #tmp_client_sick_accrual_rule csr
            JOIN CapsPay.Sick_Time_Accrual_Rule sr
                ON sr.Rule_Id = csr.Sick_Time_Rule_Id
                   AND sr.Is_Deleted = 0
                   AND sr.Is_Active = 1
        UNION ALL
        SELECT DISTINCT
               srle.Rule_Id,
               srle.State,
               srle.City,
               IIF(csrle.Client_Sick_Time_Accrual_Rule_Id IS NOT NULL, csrle.Effective_Date, srle.Effective_Date) AS Effective_Date,
               IIF(csrle.Client_Sick_Time_Accrual_Rule_Id IS NOT NULL,
                csrle.Employee_Min_Work_Hours,
                srle.Employee_Min_Work_Hours) AS employee_min_work_hours,
               IIF(csrle.Client_Sick_Time_Accrual_Rule_Id IS NOT NULL,
                csrle.Employee_Min_Work_Days,
                srle.Employee_Min_Work_Days) AS employee_min_work_days,
               IIF(csrle.Client_Sick_Time_Accrual_Rule_Id IS NOT NULL,
                   csrle.Employee_Min_Weekly_Work_Hours,
                   srle.Employee_Min_Weekly_Work_Hours) AS employee_min_weekly_work_hours,
               IIF(csrle.Client_Sick_Time_Accrual_Rule_Id IS NOT NULL, csrle.Min_Employees_Count, srle.Min_Employees_Count) AS min_employees_count,
               IIF(csrle.Client_Sick_Time_Accrual_Rule_Id IS NOT NULL, csrle.Max_Employee_Count, srle.Max_Employee_Count) AS max_employee_count,
               IIF(csrle.Client_Sick_Time_Accrual_Rule_Id IS NOT NULL, csrle.Accrual_Min_Hours, srle.Accrual_Min_Hours) AS accrual_min_hours,
               IIF(csrle.Client_Sick_Time_Accrual_Rule_Id IS NOT NULL, csrle.Accrual_Rate, srle.Accrual_Rate) AS accrual_rate,
               cerle.Max_Accrual_Per_Year,
               IIF(csrle.Client_Sick_Time_Accrual_Rule_Id IS NOT NULL,
                csrle.Is_Balance_Carry_Over,
                srle.Is_Balance_Carry_Over) AS is_balance_carry_over,
               IIF(csrle.Client_Sick_Time_Accrual_Rule_Id IS NOT NULL, csrle.Is_Payout, srle.Is_Payout) AS is_payout,
               IIF(csrle.Client_Sick_Time_Accrual_Rule_Id IS NOT NULL, csrle.Is_Carry_On_Rehire, srle.Is_Carry_On_Rehire) AS is_carry_on_rehire,
               IIF(csrle.Client_Sick_Time_Accrual_Rule_Id IS NOT NULL, csrle.Rehired_Days, srle.Rehired_Days) AS rehired_days,
               IIF(csrle.Client_Sick_Time_Accrual_Rule_Id IS NOT NULL, csrle.Wait_Period_Days, srle.Wait_Period_Days) AS wait_period_days,
               IIF(csrle.Client_Sick_Time_Accrual_Rule_Id IS NOT NULL,
                csrle.Is_Show_On_Check_Stub,
                srle.is_show_on_check_stub) AS is_show_on_check_stub,
               IIF(csrle.Client_Sick_Time_Accrual_Rule_Id IS NOT NULL,
                csrle.Balance_Carry_Over_Cap,
                srle.Balance_Carry_Over_Cap) AS balance_carry_over_cap,
               cerle.Available_Balance_Cap,
               cerle.Front_Load_Hours,
               cerle.Is_Apply_Sick_Time AS Is_Active,
               srle.Is_Deleted,
               cerle.Client_Id,
               cerle.Eor_Employee_Id,
               cerle.Is_Force_Eligibility,
               NULL AS Client_Sick_Time_Accrual_Rule_Id,
               cerle.Client_Employee_Sick_Time_Accrual_Id,
               NULL AS Pool_Sick_Time_Accrual_Rule_Id,
               NULL AS Client_Sick_Time_Pool_Id,
               'Client_Employee' AS Record_type
        FROM #tmp_client_employee_sick_accrual_rule cerle
            JOIN #tmp_main_sick_accrual_rule srle
                ON srle.Rule_Id = cerle.Sick_Time_Rule_Id
            LEFT JOIN #tmp_client_sick_accrual_rule csrle
                ON cerle.Sick_Time_Rule_Id = csrle.Sick_Time_Rule_Id
                   AND csrle.Client_Id = cerle.Client_Id
            LEFT JOIN #Sick_Time_Data_details STD
                ON STD.Client_Id = cerle.Client_Id
                   AND STD.Eor_Employee_Id = cerle.Eor_Employee_Id
    ) AS a;
    UPDATE sp
    SET sp.Rule_Id = sr.Rule_Id
    FROM #Sick_Time_Data_details sp
        JOIN #tmp_sick_accrual_rule sr
            ON 1 = 1
               AND sr.Record_type = 'Standard';
    UPDATE sp
    SET sp.Client_Employee_Sick_Time_Accrual_Id = sr.Client_Employee_Sick_Time_Accrual_Id
    FROM #Sick_Time_Data_details sp
        JOIN #tmp_sick_accrual_rule sr
            ON sp.Rule_Id = sr.Rule_Id
               AND sr.client_id = sp.Client_Id
               AND sr.eor_employee_id = sp.Eor_Employee_Id
               AND sr.Record_type = 'Client_Employee';

    UPDATE sp
    SET sp.Client_Sick_Time_Rule_Id = sr.Client_Sick_Time_Rule_Id
    FROM #Sick_Time_Data_details sp
        JOIN #tmp_sick_accrual_rule sr
            ON sp.Rule_Id = sr.Rule_Id
               AND sr.client_id = sp.Client_Id
               AND sr.Record_type = 'Client';

    DROP TABLE IF EXISTS #recalac_days_gap;
    SELECT std.Client_Id,
           std.Eor_Employee_Id,
               ABS( DATEDIFF(
                       DAY,
                       st.Work_Start_Date,
                       COALESCE(   LAG(st.Work_End_Date) OVER (PARTITION BY st.Client_Id,
                                                                               st.Eor_Employee_Id
                                                                  ORDER BY st.Timecard_Gross_Id 
                                                                 ),
                                   st.Work_Start_Date
                               )
                   )) AS Days_Gap,
           st.Timecard_Gross_Id
    INTO #recalac_days_gap
    FROM #Sick_Time_Data_details std
        JOIN CapsPay.Sick_Time_Data st
            ON st.Client_Id = std.Client_Id
               AND st.Eor_Employee_Id = std.Eor_Employee_Id
    WHERE st.Days_Gap = 0
          AND st.Is_Expired = 0
		  ORDER BY st.Timecard_Gross_Id desc;

    UPDATE sp
    SET sp.Days_Gap = rdg.Days_Gap
    FROM CapsPay.Sick_Time_Data sp
        JOIN #recalac_days_gap rdg
            ON rdg.Timecard_Gross_Id = sp.Timecard_Gross_Id
    WHERE sp.Days_Gap = 0
          AND sp.Is_Expired = 0;

    UPDATE sp
    SET sp.Days_Gap = rdg.Days_Gap
    FROM #Sick_Time_Data_details sp
        JOIN #recalac_days_gap rdg
            ON rdg.Timecard_Gross_Id = sp.Timecard_Gross_Id
    WHERE sp.Days_Gap = 0
          AND sp.Is_Expired = 0;


    DROP TABLE IF EXISTS #tmprehiredgrossline;
    SELECT sp.Client_Id,
           sp.Eor_Employee_Id,
           sp.Rule_Id,
           MAX(sp.Timecard_Gross_Id) AS Timecard_Gross_Id
    INTO #tmprehiredgrossline
    FROM #Sick_Time_Data_details sp
        JOIN #tmp_sick_accrual_rule sr
            ON sr.Record_type = 'Standard'
               AND sr.Rule_Id = sp.Rule_Id
        LEFT JOIN #tmp_sick_accrual_rule csr
            ON csr.Record_type = 'client'
               AND csr.Client_Sick_Time_Rule_Id = sp.Client_Sick_Time_Rule_Id
    WHERE sp.Days_Gap > COALESCE(
                                    IIF(csr.Is_Carry_On_Rehire = 1, csr.Rehired_Days, NULL),
                                    IIF(sr.Is_Carry_On_Rehire = 1, sr.Rehired_Days, 9999)
                                )
          AND sp.Is_Expired = 0
    GROUP BY sp.Client_Id,
             sp.Eor_Employee_Id,
             sp.Rule_Id;

    UPDATE sp
    SET sp.Is_Expired = 1
    FROM CapsPay.Sick_Time_Data sp
        JOIN #tmprehiredgrossline rcg
            ON rcg.Client_Id = sp.Client_Id
               AND rcg.Eor_Employee_Id = sp.Eor_Employee_Id
               AND rcg.Timecard_Gross_Id > sp.Timecard_Gross_Id;

    UPDATE sp
    SET sp.Is_Expired = 1
    FROM #Sick_Time_Data_details sp
        JOIN #tmprehiredgrossline rcg
            ON rcg.Client_Id = sp.Client_Id
               AND rcg.Eor_Employee_Id = sp.Eor_Employee_Id
               AND rcg.Timecard_Gross_Id > sp.Timecard_Gross_Id;


    UPDATE sp
    SET sp.Total_Worked_Hours = 0,
        sp.Total_Sick_Time_Availble = 0,
        sp.Total_Sick_Time_Taken = 0,
        sp.Is_Eligible = 0,
        sp.prev_year_sick_time_available = 0
    FROM CapsPay.Sick_Time_Accrual_Processed_Data sp
        JOIN #tmprehiredgrossline rcg
            ON rcg.Client_Id = sp.Client_Id
               AND rcg.Eor_Employee_Id = sp.Eor_Employee_Id
               AND rcg.Rule_Id = sp.rule_id;

    DROP TABLE IF EXISTS #Sick_Time_Data;
    SELECT std.*
    INTO #Sick_Time_Data
    FROM #Sick_Time_Data_details std
    WHERE std.Is_Expired = 0
          AND std.Is_Deleted = 0
          AND std.Is_Processed = 0
          AND std.Client_Sick_Time_Pool_Id IS NULL;

    DROP TABLE IF EXISTS #work_Dates;
    SELECT DISTINCT
           std.Client_Id,
           std.Eor_Employee_Id,
            MIN(st.Work_Start_Date)AS Work_Start_Date,
           std.Work_End_Date,
           std.Rule_Id,
           std.Client_Sick_Time_Rule_Id,
           std.Client_Employee_Sick_Time_Accrual_Id
   INTO #work_Dates
    FROM #Sick_Time_Data std LEFT JOIN CapsPay.Sick_Time_Data st ON st.Client_Id = std.Client_Id
		AND st.Eor_Employee_Id=std.Eor_Employee_Id
		 AND st.Is_Expired = 0 AND st.Is_Deleted = 0
    WHERE std.Is_Negative_Adjustment = 0
          AND std.Is_Expired = 0
          AND std.Is_Deleted = 0
		        GROUP BY std.Client_Id,
                 std.Eor_Employee_Id,
				 std.Work_End_Date,
                 std.Rule_Id,
                 std.Client_Sick_Time_Rule_Id,
                 std.Client_Employee_Sick_Time_Accrual_Id;

    DROP TABLE IF EXISTS #work_Days;
    SELECT DISTINCT
           wd.Client_Id,
           wd.Eor_Employee_Id,
           DATEDIFF(DAY, wd.Work_Start_Date, wd.Work_End_Date) + 1 AS workdays,
           wd.Rule_Id,
           wd.Client_Sick_Time_Rule_Id,
           wd.Client_Employee_Sick_Time_Accrual_Id
    INTO #work_Days
    FROM #work_Dates wd;

    DROP TABLE IF EXISTS #sum_Days;
    SELECT DISTINCT
           wd.Client_Id,
           wd.Eor_Employee_Id,
           SUM(wd.workdays) AS sumworkdays,
           wd.Rule_Id,
           wd.Client_Sick_Time_Rule_Id,
           wd.Client_Employee_Sick_Time_Accrual_Id
    INTO #sum_Days
    FROM #work_Days wd
    GROUP BY wd.Client_Id,
             wd.Eor_Employee_Id,
             wd.Rule_Id,
             wd.Client_Sick_Time_Rule_Id,
             wd.Client_Employee_Sick_Time_Accrual_Id;

    DROP TABLE IF EXISTS #mini_workdays_qualified_list;
    SELECT DISTINCT
           sd.Client_Id,
           sd.Eor_Employee_Id,
           sumworkdays,
           sd.Rule_Id,
           sd.Client_Sick_Time_Rule_Id,
           sd.Client_Employee_Sick_Time_Accrual_Id
   INTO #mini_workdays_qualified_list
    FROM #sum_Days sd
        JOIN #tmp_sick_accrual_rule sr
            ON sr.Record_type = 'Standard'
               AND sr.Rule_Id = sd.Rule_Id
        LEFT JOIN #tmp_sick_accrual_rule csr
            ON csr.Record_type = 'client'
               AND csr.Client_Sick_Time_Rule_Id = sd.Client_Sick_Time_Rule_Id
    WHERE sd.sumworkdays >= COALESCE(csr.Employee_Min_Work_Days, sr.Employee_Min_Work_Days);

    --------------------hours--------------------------------------
    DROP TABLE IF EXISTS #min_hours_qualified_list;
    SELECT DISTINCT
           a.Client_Id,
           a.Eor_Employee_Id,
           sr.Rule_Id,
           a.Client_Sick_Time_Rule_Id,
           a.Client_Employee_Sick_Time_Accrual_Id
    INTO #min_hours_qualified_list
    FROM
    (
        SELECT DISTINCT
               std.Client_Id,
               std.Eor_Employee_Id,
               SUM(st.Total_Worked_Hours) AS Total_Worked_Hours,
               std.Rule_Id,
               std.Client_Sick_Time_Rule_Id,
               std.Client_Employee_Sick_Time_Accrual_Id
        FROM #Sick_Time_Data std LEFT JOIN CapsPay.Sick_Time_Data st ON st.Client_Id = std.Client_Id
		AND st.Eor_Employee_Id=std.Eor_Employee_Id --AND st.rule_id=std.Rule_Id
		 AND st.Is_Expired = 0 AND st.Is_Deleted = 0
        WHERE std.Is_Expired = 0
              AND std.Is_Deleted = 0
        GROUP BY std.Client_Id,
                 std.Eor_Employee_Id,
                 std.Rule_Id,
                 std.Client_Sick_Time_Rule_Id,
                 std.Client_Employee_Sick_Time_Accrual_Id
    ) AS a
        JOIN #tmp_sick_accrual_rule sr
            ON sr.Record_type = 'Standard'
               AND sr.Rule_Id = a.Rule_Id
        LEFT JOIN #tmp_sick_accrual_rule csr
            ON csr.Record_type = 'client'
               AND csr.Client_Sick_Time_Rule_Id = a.Client_Sick_Time_Rule_Id
    WHERE a.Total_Worked_Hours >= COALESCE(csr.Employee_Min_Work_Hours, sr.Employee_Min_Work_Hours);

    DROP TABLE IF EXISTS #sick_hours;
    SELECT DISTINCT
           std.Client_Id,
           std.Eor_Employee_Id,
           SUM(IIF(YEAR(std.Work_Start_Date) >= YEAR(GETDATE()), std.Total_Worked_Hours, 0)) AS Total_Worked_Hours,
           SUM(IIF(YEAR(std.Work_Start_Date) >= YEAR(GETDATE()), std.Sick_Taken_Hours, 0)) AS Sick_Taken_Hours,
           SUM(IIF(YEAR(std.Work_Start_Date) < YEAR(GETDATE()), std.Sick_Taken_Hours, 0)) AS previous_Sick_Taken_Hours,
           MAX(std.Work_End_Date) AS lastworkdate,
           MAX(std.Pay_Date) AS lastpaydate,
           SUM(IIF(YEAR(std.Work_Start_Date) < YEAR(GETDATE()), std.Total_Worked_Hours, 0)) AS previous_year_Worked_Hours,
           MIN(std.Work_Start_Date) AS Day_work_start,
           std.Rule_Id,
           std.Client_Sick_Time_Rule_Id,
           std.Client_Employee_Sick_Time_Accrual_Id
    INTO #sick_hours
    FROM #Sick_Time_Data std
    WHERE std.Is_Expired = 0
          AND std.Is_Deleted = 0
    GROUP BY std.Client_Id,
             std.Eor_Employee_Id,
             std.Rule_Id,
             std.Client_Sick_Time_Rule_Id,
             std.Client_Employee_Sick_Time_Accrual_Id;

    DROP TABLE IF EXISTS #wait_period_qualified_list;
    SELECT DISTINCT
           std.Client_Id,
           std.Eor_Employee_Id,
           std.Rule_Id,
           std.Client_Sick_Time_Rule_Id,
           std.Client_Employee_Sick_Time_Accrual_Id
    INTO #wait_period_qualified_list
    FROM #work_Dates std
        JOIN #tmp_sick_accrual_rule sr
            ON sr.Record_type = 'Standard'
               AND std.Rule_Id = sr.Rule_Id
        LEFT JOIN #tmp_sick_accrual_rule csr
            ON csr.Record_type = 'client'
               AND csr.Client_Sick_Time_Rule_Id = std.Client_Sick_Time_Rule_Id
    WHERE DATEDIFF(DAY, std.Work_Start_Date, GETDATE()) >= COALESCE(csr.Wait_Period_Days, sr.Wait_Period_Days);

    DROP TABLE IF EXISTS #eligile_list;
    SELECT DISTINCT
           a.Client_Id,
           a.Eor_Employee_Id,
           a.Rule_Id,
           a.Client_Sick_Time_Rule_Id,
           a.Client_Employee_Sick_Time_Accrual_Id
    INTO #eligile_list
    FROM
    (
        SELECT DISTINCT
               Client_Id,
               Eor_Employee_Id,
               Rule_Id,
               Client_Sick_Time_Rule_Id,
               Client_Employee_Sick_Time_Accrual_Id
        FROM #wait_period_qualified_list
        UNION
        SELECT DISTINCT
               Client_Id,
               Eor_Employee_Id,
               Rule_Id,
               Client_Sick_Time_Rule_Id,
               Client_Employee_Sick_Time_Accrual_Id
        FROM #mini_workdays_qualified_list
        UNION
        SELECT DISTINCT
               Client_Id,
               Eor_Employee_Id,
               Rule_Id,
               Client_Sick_Time_Rule_Id,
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
        FROM #min_hours_qualified_list w
        WHERE w.Client_Id = a.Client_Id
              AND w.Eor_Employee_Id = a.Eor_Employee_Id
              AND w.Rule_Id = a.Rule_Id
    );

    DROP TABLE IF EXISTS #accrual_hours;
    SELECT DISTINCT
           sh.Client_Id,
           sh.Eor_Employee_Id,
           sr.Rule_Id,
           IIF(((sh.Total_Worked_Hours * COALESCE(csr.Accrual_Rate, sr.Accrual_Rate))
                / COALESCE(csr.Accrual_Min_Hours, sr.Accrual_Min_Hours)
               )  <= COALESCE(
                                 cesr.Max_Accrual_Per_Year,
                                 csr.Max_Accrual_Per_Year,
                                 sr.Max_Accrual_Per_Year
                             ),
               ((sh.Total_Worked_Hours * COALESCE(csr.Accrual_Rate, sr.Accrual_Rate))
                / COALESCE(csr.Accrual_Min_Hours, sr.Accrual_Min_Hours)
               ),
               COALESCE(cesr.Max_Accrual_Per_Year, csr.Max_Accrual_Per_Year, sr.Max_Accrual_Per_Year)) AS totalsicktimeavailable,
           ISNULL(CASE
               WHEN COALESCE(csr.Is_Balance_Carry_Over, sr.Is_Balance_Carry_Over) = 1
                    AND COALESCE(csr.Balance_Carry_Over_Cap, sr.Balance_Carry_Over_Cap) > 0 THEN
                   IIF(((sh.previous_year_Worked_Hours * COALESCE(csr.Accrual_Rate, sr.Accrual_Rate))
                        / COALESCE(csr.Accrual_Min_Hours, sr.Accrual_Min_Hours)
                       )  <= COALESCE(
                                         csr.Balance_Carry_Over_Cap,
                                         sr.Balance_Carry_Over_Cap
                                     ),
                       ((sh.previous_year_Worked_Hours * COALESCE(csr.Accrual_Rate, sr.Accrual_Rate))
                        / COALESCE(csr.Accrual_Min_Hours, sr.Accrual_Min_Hours)
                       ),
                       ISNULL(csr.Balance_Carry_Over_Cap, sr.Balance_Carry_Over_Cap))
               ELSE
                   0
           END,0) AS prevyearsicktimeavailable,
           sh.Client_Sick_Time_Rule_Id,
           sh.Client_Employee_Sick_Time_Accrual_Id
    INTO #accrual_hours
    FROM #sick_hours sh
        JOIN #tmp_sick_accrual_rule sr
            ON sr.Rule_Id = sh.Rule_Id
               AND sr.Record_type = 'Standard'
        LEFT JOIN #tmp_sick_accrual_rule csr
            ON csr.Record_type = 'client'
               AND csr.Client_Sick_Time_Rule_Id = sh.Client_Sick_Time_Rule_Id
        LEFT JOIN #tmp_sick_accrual_rule cesr
            ON cesr.Record_type = 'Client_Employee'
               AND cesr.Client_Employee_Sick_Time_Accrual_Id = sh.Client_Employee_Sick_Time_Accrual_Id;

    UPDATE sp
    SET sp.Total_Worked_Hours = sp.Total_Worked_Hours + sh.Total_Worked_Hours,
        sp.Total_Sick_Time_Availble = IIF(COALESCE(cesr.front_load_hours, csr.front_load_hours,0) > 0,
                                          COALESCE(cesr.front_load_hours, csr.front_load_hours),
                                          CASE
                                              WHEN IIF(
                                                       sp.Total_Sick_Time_Availble + ach.totalsicktimeavailable >= COALESCE(
                                                                                                                               cesr.Max_Accrual_Per_Year,
                                                                                                                               csr.Max_Accrual_Per_Year,
                                                                                                                               sr.Max_Accrual_Per_Year
                                                                                                                           ),
                                                       COALESCE(
                                                                   cesr.Max_Accrual_Per_Year,
                                                                   csr.Max_Accrual_Per_Year,
                                                                   sr.Max_Accrual_Per_Year
                                                               ),
                                                       sp.Total_Sick_Time_Availble + ach.totalsicktimeavailable) < sh.Sick_Taken_Hours THEN
                                                  0
                                              ELSE
                                                  IIF(
                                                      sp.Total_Sick_Time_Availble + ach.totalsicktimeavailable >= COALESCE(
                                                                                                                              cesr.Max_Accrual_Per_Year,
                                                                                                                              csr.Max_Accrual_Per_Year,
                                                                                                                              sr.Max_Accrual_Per_Year
                                                                                                                          ),
                                                      COALESCE(
                                                                  cesr.Max_Accrual_Per_Year,
                                                                  csr.Max_Accrual_Per_Year,
                                                                  sr.Max_Accrual_Per_Year
                                                              ),
                                                      sp.Total_Sick_Time_Availble + ach.totalsicktimeavailable)
                                                 
                                          END),
        sp.Total_Sick_Time_Taken = sp.Total_Sick_Time_Taken + sh.Sick_Taken_Hours,
        sp.Is_Eligible = IIF(
                             COALESCE(cesr.front_load_hours, csr.front_load_hours) > 0
                             OR ISNULL(cesr.isforceeligibility, csr.isforceeligibility) = 1,
                             1,
                             IIF(elig.Eor_Employee_Id IS NOT NULL, 1, 0)),
        sp.Last_Worked_Date = sh.lastworkdate,
        sp.Last_Paid_Date = sh.lastpaydate,
        sp.Last_Run_Date = GETDATE(),
        sp.prev_year_sick_time_available = ISNULL(IIF(COALESCE(cesr.front_load_hours, csr.front_load_hours,0) > 0,
                                               0,
                                               CASE
                                                   WHEN ISNULL(csr.Is_Balance_Carry_Over, sr.Is_Balance_Carry_Over) = 1
                                                        AND ISNULL(
                                                                      csr.Balance_Carry_Over_Cap,
                                                                      sr.Balance_Carry_Over_Cap
                                                                  ) > 0 THEN
                                                       IIF(((ISNULL(sp.prev_year_sick_time_available,0)
                                                             + ach.prevyearsicktimeavailable
                                                            )
                                                            - sh.previous_Sick_Taken_Hours
                                                           ) >= COALESCE(
                                                                            cesr.Available_Balance_Cap,
                                                                            csr.Balance_Carry_Over_Cap,
                                                                            sr.Balance_Carry_Over_Cap
                                                                        ),
                                                           COALESCE(
                                                                       cesr.Available_Balance_Cap,
                                                                       csr.Balance_Carry_Over_Cap,
                                                                       sr.Balance_Carry_Over_Cap
                                                                   ),
                                                          
                                                               (ISNULL(sp.prev_year_sick_time_available,0)
                                                                + ach.prevyearsicktimeavailable
                                                               )
                                                               - sh.previous_Sick_Taken_Hours)
                                               END),0)
    FROM CapsPay.Sick_Time_Accrual_Processed_Data sp
        JOIN #sick_hours sh
            ON sh.Client_Id = sp.Client_Id
               AND sh.Eor_Employee_Id = sp.Eor_Employee_Id
        JOIN #tmp_sick_accrual_rule sr
            ON sp.rule_id = sr.Rule_Id
               AND sr.Record_type = 'standard'
        LEFT JOIN #eligile_list elig
            ON elig.Client_Id = sh.Client_Id
               AND elig.Eor_Employee_Id = sh.Eor_Employee_Id
               AND elig.Rule_Id = sh.Rule_Id
        JOIN #accrual_hours ach
            ON ach.Client_Id = sh.Client_Id
               AND ach.Eor_Employee_Id = sh.Eor_Employee_Id
               AND ach.Rule_Id = sr.Rule_Id
        LEFT JOIN #tmp_sick_accrual_rule csr
            ON csr.Record_type = 'client'
               AND csr.Client_Sick_Time_Rule_Id = sh.Client_Sick_Time_Rule_Id
        LEFT JOIN #tmp_sick_accrual_rule cesr
            ON cesr.Record_type = 'Client_Employee'
               AND cesr.Client_Employee_Sick_Time_Accrual_Id = sh.Client_Employee_Sick_Time_Accrual_Id
    WHERE COALESCE(csr.Effective_Date, sr.Effective_Date) <= sh.Day_work_start
               AND sp.is_deleted=0;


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
           IIF(
               COALESCE(cesr.front_load_hours, csr.front_load_hours) > 0
               OR ISNULL(cesr.isforceeligibility, csr.isforceeligibility) = 1,
               COALESCE(cesr.front_load_hours, csr.front_load_hours),
               ISNULL(ach.totalsicktimeavailable, 0)) AS Total_Sick_Time_Available,
           sh.Sick_Taken_Hours AS Total_Sick_Time_Taken,
           sh.lastworkdate AS Last_Worked_Date,
           sh.lastpaydate AS Last_Paid_Date,
           NULL AS Rehire_Date,
           GETDATE() AS Last_Run_Date,
           NULL AS Num_Worked_Days,
           IIF(COALESCE(cesr.front_load_hours, csr.front_load_hours,0) > 0, 1, IIF(elig.Eor_Employee_Id IS NOT NULL, 1, 0)) AS Is_Eligible,
           IIF(
               (
                   COALESCE(cesr.front_load_hours, csr.front_load_hours) > 0
                   OR ach.prevyearsicktimeavailable IS NULL
               ),
               0,
               ach.prevyearsicktimeavailable - ISNULL(sh.previous_Sick_Taken_Hours, 0)) AS prev_year_sick_time_available,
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
               AND sr.Record_type = 'standard'
        LEFT JOIN #tmp_sick_accrual_rule csr
            ON csr.Record_type = 'client'
               AND csr.Client_Sick_Time_Rule_Id = sh.Client_Sick_Time_Rule_Id
        LEFT JOIN #eligile_list elig
            ON elig.Client_Id = sh.Client_Id
               AND elig.Eor_Employee_Id = sh.Eor_Employee_Id
               AND elig.Rule_Id = sh.Rule_Id
        LEFT JOIN #tmp_sick_accrual_rule cesr
            ON cesr.Record_type = 'Client_Employee'
               AND cesr.Client_Employee_Sick_Time_Accrual_Id = sh.Client_Employee_Sick_Time_Accrual_Id
        JOIN #accrual_hours ach
            ON ach.Client_Id = sh.Client_Id
               AND ach.Eor_Employee_Id = sh.Eor_Employee_Id
               AND ach.Rule_Id = sr.Rule_Id
               AND COALESCE(csr.Effective_Date, sr.Effective_Date) <= sh.Day_work_start
    WHERE NOT EXISTS
    (
        SELECT 1
        FROM CapsPay.Sick_Time_Accrual_Processed_Data sp
            JOIN #sick_hours sh
                ON sh.Client_Id = sp.Client_Id
                   AND sh.Eor_Employee_Id = sp.Eor_Employee_Id
                   AND sp.rule_id = sr.Rule_Id
				   AND sp.is_deleted=0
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
           sp.Total_Sick_Time_Availble,
           sp.Total_Sick_Time_Taken,
           sp.Last_Worked_Date,
           sp.Last_Paid_Date,
           sp.Rehire_Date,
           sp.Last_Run_Date,
           sp.Num_Worked_Days,
           sp.Is_Eligible,
           sp.prev_year_sick_time_available,
           sp.partial_hours,
           sp.rule_id,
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
        JOIN #sick_hours sh
            ON sh.Client_Id = sp.Client_Id
               AND sh.Eor_Employee_Id = sp.Eor_Employee_Id
               AND sh.Rule_Id = sp.rule_id
    WHERE sp.Last_Run_Date = CONVERT(DATE, GETDATE())
          AND sp.is_deleted = 0;

    UPDATE sp
    SET sp.Is_Processed = 1
    FROM CapsPay.Sick_Time_Data sp
        JOIN #Sick_Time_Data tsp
            ON tsp.Timecard_Gross_Id = sp.Timecard_Gross_Id;

END;
GO

SET ANSI_NULLS ON;
GO

CREATE PROCEDURE CapsPay.usp_general_sick_time
    (
        @P_Start_Date DATE,
        @P_End_Date   DATE
    )
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

        DROP TABLE IF EXISTS #tmp_main_sick_accrual_rule;
        SELECT
            sr.*
        INTO
            #tmp_main_sick_accrual_rule
        FROM
            CapsPay.Sick_Time_Accrual_Rule sr
        WHERE
            sr.Rule_Name      = 'GENERAL SICK TIME'
            AND sr.Is_Deleted = 0
            AND sr.Is_Active  = 1;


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
                    SELECT  DISTINCT
                            cl.Client_Id,
                            ps.Eor_Employee_Id,
                            tcg.Timecard_Gross_Id,
                            tcg.Work_Start_Date,
                            tcg.Work_End_Date,
                            tcg.G_Hours                            AS Total_Worked_Hours,
                            tcg.Sick_Time_Hours,
                            CASE
                                WHEN tcg.Pay_Type IN (
                                                         'SICK', '91', '432', '328'
                                                     )
                                    THEN
                                    tcg.G_Hours
                                ELSE
                                    0
                            END                                    AS Sick_Taken_Hours,
                            ISNULL(tcha.Is_Negative_Adjustment, 0) AS Is_Negative_Adjustment,
                            DATEDIFF(
                                        DAY, tcg.Work_End_Date,
                                        ISNULL(
                                                  LEAD(tcg.Work_Start_Date) OVER (PARTITION BY
                                                                                      cl.Client_Id,
                                                                                      ps.Eor_Employee_Id
                                                                                  ORDER BY
                                                                                      tcg.Timecard_Gross_Id
                                                                                 ), tcg.Work_End_Date
                                              )
                                    )                              AS Days_Gap,
                            CONVERT(DATE, NULL)                    AS Day_Work_Start,
                            0                                      AS Is_Expired,
                            ps.Pay_Date,
                            ps.Pay_Year,
                            GETDATE()                              AS Last_Run_Date,
                            0                                      AS Is_deleted,
                            0                                      AS Is_Processed,
                            cl.Client_Sick_Time_Pool_Id            AS Client_Sick_Time_Pool_Id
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
                    WHERE
                            ig.Is_Sent_To_Accounting    = 1
                            AND cl.Is_Sick_Time_Accrual = 1
                            AND ps.Pay_Date             >= @P_Start_Date
                            AND ps.Pay_Date             <= @P_End_Date
                            --AND ps.Eor_Employee_Id IN (1881478,1881479)
                            AND NOT EXISTS
                        (
                            SELECT
                                1
                            FROM
                                CapsPay.Sick_Time_Data std
                            WHERE
                                std.Client_Id             = cl.Client_Id
                                AND std.Eor_Employee_Id   = ps.Eor_Employee_Id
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
                CapsPay.Sick_Time_Data      sp
            JOIN
                #tmp_main_sick_accrual_rule sr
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
        SELECT
            *
        INTO
            #Sick_Time_Data_Details
        FROM
            CapsPay.Sick_Time_Data std
        WHERE
            std.Is_Expired       = 0
            AND std.Is_Deleted   = 0
            AND std.Is_Processed = 1
            AND std.Client_Sick_Time_Pool_Id IS NULL;


        -- Client Sick Accrual
        DROP TABLE IF EXISTS #tmp_client_sick_accrual_rule;
        SELECT  DISTINCT
                cl_rle.Sick_Time_Rule_Id,
                cl_rle.Client_Id,
                cl_rle.Effective_Date,
                cl_rle.Employee_Min_Work_Hours,
                cl_rle.Employee_Min_Work_Days,
                cl_rle.Employee_Min_Weekly_Work_Hours,
                cl_rle.Min_Employees_Count,
                cl_rle.Max_Employee_Count,
                cl_rle.Accrual_Min_Hours,
                cl_rle.Accrual_Rate,
                cl_rle.Max_Accrual_Per_Year,
                cl_rle.Is_Balance_Carry_Over,
                cl_rle.Is_Payout,
                cl_rle.Is_Carry_On_Rehire,
                cl_rle.Rehired_Days,
                cl_rle.Wait_Period_Days,
                cl_rle.Is_Show_On_Check_Stub,
                cl_rle.Balance_Carry_Over_Cap,
                cl_rle.Available_Balance_Cap,
                cl_rle.Front_Load_All_Employees,
                cl_rle.Is_Force_Eligibility,
                cl_rle.Client_Sick_Time_Accrual_Rule_Id
        INTO
                #tmp_client_sick_accrual_rule
        FROM
                #Sick_Time_Data_Details               std
            INNER JOIN
                CapsPay.Client_Sick_Time_Accrual_Rule cl_rle
                    ON cl_rle.Client_Id       = std.Client_Id
                       AND  cl_rle.Is_Deleted = 0
                       AND  cl_rle.Is_Active  = 1
            JOIN
                #tmp_main_sick_accrual_rule           sr
                    ON sr.Rule_Id             = cl_rle.Sick_Time_Rule_Id;

        -- Client Employee Sick Accrual
        DROP TABLE IF EXISTS #tmp_client_employee_sick_accrual_rule;
        SELECT  DISTINCT
                ce_rle.Sick_Time_Rule_Id,
                ce_rle.Client_Id,
                ce_rle.Eor_Employee_Id,
                ce_rle.Max_Accrual_Per_Year,
                ce_rle.Is_Apply_Sick_Time,
                ce_rle.Available_Balance_Cap,
                ce_rle.Front_Load_Hours,
                ce_rle.Is_Force_Eligibility,
                ce_rle.Client_Employee_Sick_Time_Accrual_Id
        INTO
                #tmp_client_employee_sick_accrual_rule
        FROM
                #Sick_Time_Data_Details                   std
            INNER JOIN
                CapsPay.Client_Employee_Sick_Time_Accrual ce_rle
                    ON ce_rle.Client_Id               = std.Client_Id
                       AND  ce_rle.Eor_Employee_Id    = std.Eor_Employee_Id
                       AND  ce_rle.Is_Deleted         = 0
                       AND  ce_rle.Is_Apply_Sick_Time = 1
            JOIN
                #tmp_main_sick_accrual_rule               sr
                    ON sr.Rule_Id                     = ce_rle.Sick_Time_Rule_Id;

        DROP TABLE IF EXISTS #tmp_sick_accrual_rule;
        SELECT
            *
        INTO
            #tmp_sick_accrual_rule
        FROM
            (
                SELECT  DISTINCT
                        Rule_Id,
                        State,
                        City,
                        Effective_Date,
                        Employee_Min_Work_Hours,
                        Employee_Min_Work_Days,
                        Employee_Min_Weekly_Work_Hours,
                        Min_Employees_Count,
                        Max_Employee_Count,
                        Accrual_Min_Hours,
                        Accrual_Rate,
                        Max_Accrual_Per_Year,
                        Is_Balance_Carry_Over,
                        Is_Payout,
                        Is_Carry_On_Rehire,
                        Rehired_Days,
                        Wait_Period_Days,
                        is_show_on_check_stub,
                        Balance_Carry_Over_Cap,
                        Available_Balance_Cap,
                        0                             AS front_load_hours,
                        Is_Active,
                        Is_Deleted,
                        NULL                          AS client_id,
                        NULL                          AS eor_employee_id,
                        0                             AS isforceeligibility,
                        NULL                          AS client_sick_time_rule_id,
                        NULL                          AS Client_Employee_Sick_Time_Accrual_Id,
                        NULL                          AS Pool_Sick_Time_Accrual_Rule_Id,
                        NULL                          AS Client_Sick_Time_Pool_Id,
                        'Standard'                    AS Record_type
                FROM
                        #tmp_main_sick_accrual_rule
                UNION ALL
                SELECT  DISTINCT
                        csr.Sick_Time_Rule_Id                AS Rule_Id,
                        sr.State                             AS state,
                        sr.City                              AS city,
                        csr.Effective_Date,
                        csr.Employee_Min_Work_Hours,
                        csr.Employee_Min_Work_Days,
                        csr.Employee_Min_Weekly_Work_Hours,
                        csr.Min_Employees_Count,
                        csr.Max_Employee_Count,
                        csr.Accrual_Min_Hours,
                        csr.Accrual_Rate,
                        csr.Max_Accrual_Per_Year,
                        csr.Is_Balance_Carry_Over,
                        csr.Is_Payout,
                        csr.Is_Carry_On_Rehire,
                        csr.Rehired_Days,
                        csr.Wait_Period_Days,
                        csr.Is_Show_On_Check_Stub,
                        csr.Balance_Carry_Over_Cap,
                        csr.Available_Balance_Cap,
                        csr.Front_Load_All_Employees         AS front_load_hours,
                        1                                    AS is_active,
                        0                                    AS is_deleted,
                        csr.Client_Id                        AS client_id,
                        NULL                                 AS eor_employee_id,
                        csr.Is_Force_Eligibility             AS isforceeligibility,
                        csr.Client_Sick_Time_Accrual_Rule_Id AS client_sick_time_rule_id,
                        NULL                                 AS Client_Employee_Sick_Time_Accrual_Id,
                        NULL                                 AS Pool_Sick_Time_Accrual_Rule_Id,
                        NULL                                 AS Client_Sick_Time_Pool_Id,
                        'Client'                             AS Record_type
                FROM
                        #tmp_client_sick_accrual_rule  csr
                    JOIN
                        CapsPay.Sick_Time_Accrual_Rule sr
                            ON sr.Rule_Id         = csr.Sick_Time_Rule_Id
                               AND  sr.Is_Deleted = 0
                               AND  sr.Is_Active  = 1
                UNION ALL
                SELECT  DISTINCT
                        Rule_Id,
                        State,
                        City,
                        IIF(csrle.Client_Sick_Time_Accrual_Rule_Id IS NOT NULL, csrle.Effective_Date, srle.Effective_Date) AS Effective_Date,
                        IIF(csrle.Client_Sick_Time_Accrual_Rule_Id IS NOT NULL,
                        csrle.Employee_Min_Work_Hours,
                        srle.Employee_Min_Work_Hours)                                                                      AS employee_min_work_hours,
                        IIF(csrle.Client_Sick_Time_Accrual_Rule_Id IS NOT NULL,
                        csrle.Employee_Min_Work_Days,
                        srle.Employee_Min_Work_Days)                                                                       AS employee_min_work_days,
                        IIF(csrle.Client_Sick_Time_Accrual_Rule_Id IS NOT NULL,
                            csrle.Employee_Min_Weekly_Work_Hours,
                            srle.Employee_Min_Weekly_Work_Hours)                                                           AS employee_min_weekly_work_hours,
                        IIF(csrle.Client_Sick_Time_Accrual_Rule_Id IS NOT NULL,
                        csrle.Min_Employees_Count,
                        srle.Min_Employees_Count)                                                                          AS min_employees_count,
                        IIF(csrle.Client_Sick_Time_Accrual_Rule_Id IS NOT NULL,
                        csrle.Max_Employee_Count,
                        srle.Max_Employee_Count)                                                                           AS max_employee_count,
                        IIF(csrle.Client_Sick_Time_Accrual_Rule_Id IS NOT NULL,
                        csrle.Accrual_Min_Hours,
                        srle.Accrual_Min_Hours)                                                                            AS accrual_min_hours,
                        IIF(csrle.Client_Sick_Time_Accrual_Rule_Id IS NOT NULL, csrle.Accrual_Rate, srle.Accrual_Rate)     AS accrual_rate,
                        cerle.Max_Accrual_Per_Year,
                        IIF(csrle.Client_Sick_Time_Accrual_Rule_Id IS NOT NULL,
                        csrle.Is_Balance_Carry_Over,
                        srle.Is_Balance_Carry_Over)                                                                        AS is_balance_carry_over,
                        IIF(csrle.Client_Sick_Time_Accrual_Rule_Id IS NOT NULL, csrle.Is_Payout, srle.Is_Payout)           AS is_payout,
                        IIF(csrle.Client_Sick_Time_Accrual_Rule_Id IS NOT NULL,
                        csrle.Is_Carry_On_Rehire,
                        srle.Is_Carry_On_Rehire)                                                                           AS is_carry_on_rehire,
                        IIF(csrle.Client_Sick_Time_Accrual_Rule_Id IS NOT NULL, csrle.Rehired_Days, srle.Rehired_Days)     AS rehired_days,
                        IIF(csrle.Client_Sick_Time_Accrual_Rule_Id IS NOT NULL,
                        csrle.Wait_Period_Days,
                        srle.Wait_Period_Days)                                                                             AS wait_period_days,
                        IIF(csrle.Client_Sick_Time_Accrual_Rule_Id IS NOT NULL,
                        csrle.Is_Show_On_Check_Stub,
                        srle.is_show_on_check_stub)                                                                        AS is_show_on_check_stub,
                        IIF(csrle.Client_Sick_Time_Accrual_Rule_Id IS NOT NULL,
                        csrle.Balance_Carry_Over_Cap,
                        srle.Balance_Carry_Over_Cap)                                                                       AS balance_carry_over_cap,
                        cerle.Available_Balance_Cap,
                        cerle.Front_Load_Hours,
                        cerle.Is_Apply_Sick_Time                                                                           AS Is_Active,
                        srle.Is_Deleted,
                        cerle.Client_Id,
                        cerle.Eor_Employee_Id,
                        cerle.Is_Force_Eligibility,
                        NULL                                                                                               AS Client_Sick_Time_Accrual_Rule_Id,
                        cerle.Client_Employee_Sick_Time_Accrual_Id,
                        NULL                                                                                               AS Pool_Sick_Time_Accrual_Rule_Id,
                        NULL                                                                                               AS Client_Sick_Time_Pool_Id,
                        'Client_Employee'                                                                                  AS Record_type
                FROM
                        #tmp_client_employee_sick_accrual_rule cerle
                    JOIN
                        #tmp_main_sick_accrual_rule            srle
                            ON srle.Rule_Id             = cerle.Sick_Time_Rule_Id
                    LEFT JOIN
                        #tmp_client_sick_accrual_rule          csrle
                            ON cerle.Sick_Time_Rule_Id  = csrle.Sick_Time_Rule_Id
                               AND  csrle.Client_Id     = cerle.Client_Id
                    LEFT JOIN
                        #Sick_Time_Data_Details                STD
                            ON STD.Client_Id            = cerle.Client_Id
                               AND  STD.Eor_Employee_Id = cerle.Eor_Employee_Id
            ) AS a;


        DROP TABLE IF EXISTS #Sick_Time_Data;
        SELECT  DISTINCT
                std.*,
                sr.Rule_Id,
                sr.client_sick_time_rule_id,
                sr.Client_Employee_Sick_Time_Accrual_Id
        INTO
                #Sick_Time_Data
        FROM
                #Sick_Time_Data_Details std
            JOIN
                #tmp_sick_accrual_rule  sr
                    ON sr.client_id = std.Client_Id
        WHERE
                std.Client_Sick_Time_Pool_Id IS NULL;

        DROP TABLE IF EXISTS #work_Dates;
        SELECT  DISTINCT
                std.Client_Id,
                std.Eor_Employee_Id,
                std.Work_Start_Date,
                std.Work_End_Date,
                std.Rule_Id,
                std.Sick_Time_Hours,
                std.client_sick_time_rule_id,
                std.Client_Employee_Sick_Time_Accrual_Id
        INTO
                #work_Dates
        FROM
                #Sick_Time_Data std
        WHERE
                std.Is_Negative_Adjustment = 0
                AND std.Is_Expired         = 0
                AND std.Is_Deleted         = 0;


        DROP TABLE IF EXISTS #work_Days;
        SELECT  DISTINCT
                wd.Client_Id,
                wd.Eor_Employee_Id,
                DATEDIFF(DAY, wd.Work_Start_Date, wd.Work_End_Date) + 1 AS workdays,
                wd.Rule_Id,
                wd.Sick_Time_Hours,
                wd.client_sick_time_rule_id,
                wd.Client_Employee_Sick_Time_Accrual_Id
        INTO
                #work_Days
        FROM
                #work_Dates wd;


        DROP TABLE IF EXISTS #sum_Days;
        SELECT  DISTINCT
                wd.Client_Id,
                wd.Eor_Employee_Id,
                SUM(wd.workdays) AS sumworkdays,
                wd.Rule_Id,
                wd.Sick_Time_Hours,
                wd.client_sick_time_rule_id,
                wd.Client_Employee_Sick_Time_Accrual_Id
        INTO
                #sum_Days
        FROM
                #work_Days wd
        GROUP BY
                wd.Client_Id,
                wd.Eor_Employee_Id,
                wd.Rule_Id,
                wd.Sick_Time_Hours,
                wd.client_sick_time_rule_id,
                wd.Client_Employee_Sick_Time_Accrual_Id;

        --SELECT * FROM #sum_Days
        DROP TABLE IF EXISTS #mini_workdays_qualified_list;

        SELECT  DISTINCT
                sd.Client_Id,
                sd.Eor_Employee_Id,
                sumworkdays,
                sd.Rule_Id,
                sd.Sick_Time_Hours,
                sd.client_sick_time_rule_id,
                sd.Client_Employee_Sick_Time_Accrual_Id
        INTO
                #mini_workdays_qualified_list
        FROM
                #sum_Days                     sd
            JOIN
                #tmp_sick_accrual_rule        sr
                    ON sr.Rule_Id                        = sd.Rule_Id
            JOIN
                #tmp_client_sick_accrual_rule csar
                    ON csar.Client_Id                    = sd.Client_Id
                       AND  csar.Sick_Time_Rule_Id       = sr.Rule_Id
            LEFT JOIN
                #tmp_sick_accrual_rule        csr
                    ON csr.client_sick_time_rule_id IS NOT NULL
                       AND  csr.client_sick_time_rule_id = sr.client_sick_time_rule_id
                       AND  sr.Rule_Id                   = sd.Rule_Id
        WHERE
                sd.sumworkdays >= COALESCE(csr.Employee_Min_Work_Days, sr.Employee_Min_Work_Days);

        --------------------hours--------------------------------------
        DROP TABLE IF EXISTS #min_hours_qualified_list;
        SELECT  DISTINCT
                a.Client_Id,
                a.Eor_Employee_Id,
                sr.Rule_Id,
                a.Sick_Time_Hours,
                a.client_sick_time_rule_id,
                a.Client_Employee_Sick_Time_Accrual_Id
        INTO
                #min_hours_qualified_list
        FROM
                (
                    SELECT  DISTINCT
                            std.Client_Id,
                            std.Eor_Employee_Id,
                            SUM(std.Total_Worked_Hours) AS Total_Worked_Hours,
                            std.Rule_Id,
                            std.Sick_Time_Hours,
                            std.client_sick_time_rule_id,
                            std.Client_Employee_Sick_Time_Accrual_Id
                    FROM
                            #Sick_Time_Data std
                    WHERE
                            std.Is_Expired     = 0
                            AND std.Is_Deleted = 0
                    GROUP BY
                            std.Client_Id,
                            std.Eor_Employee_Id,
                            std.Rule_Id,
                            std.Sick_Time_Hours,
                            std.client_sick_time_rule_id,
                            std.Client_Employee_Sick_Time_Accrual_Id
                )                      AS a
            JOIN
                #tmp_sick_accrual_rule sr
                    ON sr.Rule_Id                        = a.Rule_Id
            LEFT JOIN
                #tmp_sick_accrual_rule csr
                    ON csr.client_sick_time_rule_id IS NOT NULL
                       AND  csr.client_sick_time_rule_id = sr.client_sick_time_rule_id
                       AND  sr.Rule_Id                   = a.Rule_Id
        WHERE
                a.Total_Worked_Hours >= COALESCE(csr.Employee_Min_Work_Hours, sr.Employee_Min_Work_Hours);

        DROP TABLE IF EXISTS #sick_hours;
        SELECT  DISTINCT
                std.Client_Id,
                std.Eor_Employee_Id,
                SUM(IIF(YEAR(std.Work_Start_Date) >= YEAR(GETDATE()), std.Total_Worked_Hours, 0)) AS Total_Worked_Hours,
                SUM(std.Sick_Taken_Hours)                                                         AS Sick_Taken_Hours,
                MAX(std.Work_End_Date)                                                            AS lastworkdate,
                MAX(std.Pay_Date)                                                                 AS lastpaydate,
                SUM(IIF(YEAR(std.Work_Start_Date) < YEAR(GETDATE()), std.Total_Worked_Hours, 0))  AS previous_year_Worked_Hours,
                MIN(std.Work_Start_Date)                                                          AS Day_work_start,
                std.Rule_Id,
                std.Sick_Time_Hours,
                std.client_sick_time_rule_id,
                std.Client_Employee_Sick_Time_Accrual_Id
        INTO
                #sick_hours
        FROM
                #Sick_Time_Data std
        WHERE
                std.Is_Expired     = 0
                AND std.Is_Deleted = 0
        GROUP BY
                std.Client_Id,
                std.Eor_Employee_Id,
                std.Rule_Id,
                std.Sick_Time_Hours,
                std.client_sick_time_rule_id,
                std.Client_Employee_Sick_Time_Accrual_Id;



        DROP TABLE IF EXISTS #wait_period_qualified_list;
        SELECT  DISTINCT
                std.Client_Id,
                std.Eor_Employee_Id,
                std.Rule_Id,
                std.Sick_Time_Hours,
                std.client_sick_time_rule_id,
                std.Client_Employee_Sick_Time_Accrual_Id
        INTO
                #wait_period_qualified_list
        FROM
                #tmp_sick_accrual_rule sr
            JOIN
                #sick_hours            std
                    ON std.Rule_Id                       = sr.Rule_Id
            LEFT JOIN
                #tmp_sick_accrual_rule csr
                    ON csr.client_sick_time_rule_id IS NOT NULL
                       AND  csr.client_sick_time_rule_id = sr.client_sick_time_rule_id
                       AND  sr.Rule_Id                   = sr.Rule_Id
        WHERE
                DATEDIFF(DAY, std.Day_work_start, GETDATE()) >= COALESCE(csr.Wait_Period_Days, sr.Wait_Period_Days);



        DROP TABLE IF EXISTS #eligile_list;
        SELECT  DISTINCT
                a.Client_Id,
                a.Eor_Employee_Id,
                a.Rule_Id,
                a.Sick_Time_Hours,
                a.client_sick_time_rule_id,
                a.Client_Employee_Sick_Time_Accrual_Id
        INTO
                #eligile_list
        FROM
                (
                    SELECT  DISTINCT
                            Client_Id,
                            Eor_Employee_Id,
                            Rule_Id,
                            Sick_Time_Hours,
                            client_sick_time_rule_id,
                            Client_Employee_Sick_Time_Accrual_Id
                    FROM
                            #wait_period_qualified_list
                    UNION
                    SELECT  DISTINCT
                            Client_Id,
                            Eor_Employee_Id,
                            Rule_Id,
                            Sick_Time_Hours,
                            client_sick_time_rule_id,
                            Client_Employee_Sick_Time_Accrual_Id
                    FROM
                            #mini_workdays_qualified_list
                    UNION
                    SELECT  DISTINCT
                            Client_Id,
                            Eor_Employee_Id,
                            Rule_Id,
                            Sick_Time_Hours,
                            client_sick_time_rule_id,
                            Client_Employee_Sick_Time_Accrual_Id
                    FROM
                            #min_hours_qualified_list
                ) AS a
        WHERE
                EXISTS
            (
                SELECT
                    1
                FROM
                    #wait_period_qualified_list w
                WHERE
                    w.Client_Id           = a.Client_Id
                    AND w.Eor_Employee_Id = a.Eor_Employee_Id
                    AND w.Rule_Id         = a.Rule_Id
            )
                AND EXISTS
            (
                SELECT
                    1
                FROM
                    #wait_period_qualified_list w
                WHERE
                    w.Client_Id           = a.Client_Id
                    AND w.Eor_Employee_Id = a.Eor_Employee_Id
                    AND w.Rule_Id         = a.Rule_Id
            )
                AND EXISTS
            (
                SELECT
                    1
                FROM
                    #mini_workdays_qualified_list w
                WHERE
                    w.Client_Id           = a.Client_Id
                    AND w.Eor_Employee_Id = a.Eor_Employee_Id
                    AND w.Rule_Id         = a.Rule_Id
            );

        DROP TABLE IF EXISTS #accrual_hours;
        SELECT  DISTINCT
                sh.Client_Id,
                sh.Eor_Employee_Id,
                sr.Rule_Id,
                CASE
                    WHEN sh.client_sick_time_rule_id IS NOT NULL
                         AND sh.Client_Employee_Sick_Time_Accrual_Id IS NOT NULL
                         AND csr.isforceeligibility = 0
                         AND cesr.isforceeligibility = 0
                        THEN
                        IIF(((sh.Total_Worked_Hours * csr.Accrual_Rate) / csr.Accrual_Min_Hours) <= ISNULL(
                                                                                                              cesr.Max_Accrual_Per_Year,
                                                                                                              csr.Max_Accrual_Per_Year
                                                                                                          ),
                            ((sh.Total_Worked_Hours * csr.Accrual_Rate) / csr.Accrual_Min_Hours),
                            ISNULL(cesr.Max_Accrual_Per_Year, csr.Max_Accrual_Per_Year))
                    ELSE
                        IIF(((sh.Total_Worked_Hours * sr.Accrual_Rate) / sr.Accrual_Min_Hours) <= sr.Max_Accrual_Per_Year,
                            ((sh.Total_Worked_Hours * sr.Accrual_Rate) / sr.Accrual_Min_Hours),
                            sr.Max_Accrual_Per_Year)
                END AS totalsicktimeavailable,
                CASE
                    WHEN csr.Is_Balance_Carry_Over = 1
                         AND ISNULL(csr.Balance_Carry_Over_Cap, 0) > 0
                         AND csr.client_sick_time_rule_id IS NOT NULL
                        THEN
                        IIF(((sh.previous_year_Worked_Hours * csr.Accrual_Rate) / csr.Accrual_Min_Hours) <= ISNULL(
                                                                                                                      csr.Balance_Carry_Over_Cap,
                                                                                                                      csr.Balance_Carry_Over_Cap
                                                                                                                  ),
                            ((sh.previous_year_Worked_Hours * csr.Accrual_Rate) / csr.Accrual_Min_Hours),
                            ISNULL(csr.Balance_Carry_Over_Cap, csr.Balance_Carry_Over_Cap))
                    ELSE
                        0
                END AS prevyearsicktimeavailable,
                sh.Sick_Time_Hours,
                sh.client_sick_time_rule_id,
                sh.Client_Employee_Sick_Time_Accrual_Id
        INTO
                #accrual_hours
        FROM
                #sick_hours            sh
            JOIN
                #tmp_sick_accrual_rule sr
                    ON sr.Rule_Id                                     = sh.Rule_Id
            LEFT JOIN
                #tmp_sick_accrual_rule csr
                    ON csr.client_sick_time_rule_id IS NOT NULL
                       AND  csr.client_sick_time_rule_id              = sr.client_sick_time_rule_id
                       AND  sr.Rule_Id                                = sr.Rule_Id
            LEFT JOIN
                #tmp_sick_accrual_rule cesr
                    ON cesr.Client_Employee_Sick_Time_Accrual_Id IS NOT NULL
                       AND  cesr.Client_Employee_Sick_Time_Accrual_Id = sr.Client_Employee_Sick_Time_Accrual_Id
                       AND  sr.Rule_Id                                = sr.Rule_Id;



        UPDATE
                sp
        SET
                sp.Total_Worked_Hours = sh.Total_Worked_Hours,
                sp.Total_Sick_Time_Availble = CASE
                                                  WHEN csr.client_sick_time_rule_id IS NOT NULL
                                                       AND  cesr.Client_Employee_Sick_Time_Accrual_Id IS NOT NULL
                                                       AND  cesr.isforceeligibility = 0
                                                       AND  csr.isforceeligibility = 0
                                                      THEN
                                                      IIF(
                                                          sp.Total_Sick_Time_Availble + ach.totalsicktimeavailable >= COALESCE(
                                                                                                                                  cesr.Max_Accrual_Per_Year,
                                                                                                                                  csr.Max_Accrual_Per_Year,
                                                                                                                                  sr.Max_Accrual_Per_Year
                                                                                                                              ),
                                                          COALESCE(
                                                                      cesr.Max_Accrual_Per_Year, csr.Max_Accrual_Per_Year,
                                                                      sr.Max_Accrual_Per_Year
                                                                  ),
                                                          sp.Total_Sick_Time_Availble + ach.totalsicktimeavailable)
                                                  ELSE
                                                      IIF(
                                                          sp.Total_Sick_Time_Availble + ach.totalsicktimeavailable >= sr.Max_Accrual_Per_Year,
                                                          sr.Max_Accrual_Per_Year,
                                                          sp.Total_Sick_Time_Availble + ach.totalsicktimeavailable)
                                              END,
                sp.Total_Sick_Time_Taken = sh.Sick_Taken_Hours,
                sp.Is_Eligible = IIF(elig.Eor_Employee_Id IS NOT NULL, 1, 0),
                sp.Last_Worked_Date = sh.lastworkdate,
                sp.Last_Paid_Date = sh.lastpaydate,
                sp.Last_Run_Date = GETDATE(),
                sp.prev_year_sick_time_available = CASE
                                                       WHEN ISNULL(csr.Is_Balance_Carry_Over, sr.Balance_Carry_Over_Cap) = 1
                                                            AND ISNULL(csr.Balance_Carry_Over_Cap, 0) > 0
                                                            AND cesr.client_sick_time_rule_id IS NOT NULL
                                                            AND csr.client_sick_time_rule_id IS NOT NULL
                                                           THEN
                                                           IIF(((sp.prev_year_sick_time_available
                                                                 + ach.prevyearsicktimeavailable
                                                                ) - sh.Sick_Taken_Hours
                                                               ) >= ISNULL(
                                                                              COALESCE(
                                                                                          cesr.Available_Balance_Cap,
                                                                                          csr.Balance_Carry_Over_Cap,
                                                                                          sr.Balance_Carry_Over_Cap
                                                                                      ),
                                                                              0
                                                                          ),
                                                               ISNULL(csr.Balance_Carry_Over_Cap, 0),
                                                               ((sp.prev_year_sick_time_available
                                                                 + ach.prevyearsicktimeavailable
                                                                ) - sh.Sick_Taken_Hours
                                                               ))
                                                   END
        FROM
                CapsPay.Sick_Time_Accrual_Processed_Data sp
            JOIN
                #sick_hours                              sh
                    ON sh.Client_Id                                   = sp.Client_Id
                       AND  sh.Eor_Employee_Id                        = sp.Eor_Employee_Id
            JOIN
                #tmp_sick_accrual_rule                   sr
                    ON sp.rule_id                                     = sr.Rule_Id
            LEFT JOIN
                #eligile_list                            elig
                    ON elig.Client_Id                                 = sh.Client_Id
                       AND  elig.Eor_Employee_Id                      = sh.Eor_Employee_Id
                       AND  elig.Rule_Id                              = sh.Rule_Id
            JOIN
                #accrual_hours                           ach
                    ON ach.Client_Id                                  = sh.Client_Id
                       AND  ach.Eor_Employee_Id                       = sh.Eor_Employee_Id
                       AND  ach.Rule_Id                               = sr.Rule_Id
            LEFT JOIN
                #tmp_sick_accrual_rule                   csr
                    ON csr.client_sick_time_rule_id IS NOT NULL
                       AND  csr.client_sick_time_rule_id              = sr.client_sick_time_rule_id
                       AND  sr.Rule_Id                                = sr.Rule_Id
            LEFT JOIN
                #tmp_sick_accrual_rule                   cesr
                    ON cesr.Client_Employee_Sick_Time_Accrual_Id IS NOT NULL
                       AND  cesr.Client_Employee_Sick_Time_Accrual_Id = sr.Client_Employee_Sick_Time_Accrual_Id
                       AND  sr.Rule_Id                                = sr.Rule_Id;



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
                    SELECT  DISTINCT
                            sh.Client_Id,
                            sh.Eor_Employee_Id,
                            sr.State                                    AS Work_State,
                            sr.City                                     AS City,
                            sh.Total_Worked_Hours,
                            ach.totalsicktimeavailable                  AS Total_Sick_Time_Available,
                            sh.Sick_Taken_Hours                         AS Total_Sick_Time_Taken,
                            sh.lastworkdate                             AS Last_Worked_Date,
                            sh.lastpaydate                              AS Last_Paid_Date,
                            NULL                                        AS Rehire_Date,
                            GETDATE()                                   AS Last_Run_Date,
                            NULL                                        AS Num_Worked_Days,
                            IIF(elig.Eor_Employee_Id IS NOT NULL, 1, 0) AS Is_Eligible,
                            ach.prevyearsicktimeavailable               AS prev_year_sick_time_available,
                            0                                           AS Partial_Hours,
                            sr.Rule_Id,
                            0                                           AS Is_Deleted,
                            NULL                                        AS proc_week_num,
                            NULL                                        AS Tmp_Id,
                            NULL                                        AS All_Work_Hours,
                            sh.Day_work_start                           AS First_Worked_Date,
                            NULL                                        AS Am_Customer_Num,
                            0                                           AS Is_Covid_Sick_Time,
                            NULL                                        AS Pay_Type_Id,
                            NULL                                        AS Employee_Work_Type,
                            NULL                                        AS Verbiage
                    FROM
                            #sick_hours            sh
                        JOIN
                            #tmp_sick_accrual_rule sr
                                ON sr.Rule_Id                = sh.Rule_Id
                        LEFT JOIN
                            #eligile_list          elig
                                ON elig.Client_Id            = sh.Client_Id
                                   AND  elig.Eor_Employee_Id = sh.Eor_Employee_Id
                                   AND  elig.Rule_Id         = sh.Rule_Id
                        JOIN
                            #accrual_hours         ach
                                ON ach.Client_Id             = sh.Client_Id
                                   AND  ach.Eor_Employee_Id  = sh.Eor_Employee_Id
                                   AND  ach.Rule_Id          = sr.Rule_Id
                    WHERE
                            NOT EXISTS
                        (
                            SELECT
                                    1
                            FROM
                                    CapsPay.Sick_Time_Accrual_Processed_Data sp
                                JOIN
                                    #sick_hours                              sh
                                        ON sh.Client_Id            = sp.Client_Id
                                           AND  sh.Eor_Employee_Id = sp.Eor_Employee_Id
                                           AND  sp.rule_id         = sr.Rule_Id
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
                    SELECT
                            sp.Client_Id,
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
                    FROM
                            CapsPay.Sick_Time_Accrual_Processed_Data sp
                        JOIN
                            #tmp_sick_accrual_rule                   sr
                                ON sr.Rule_Id         = sp.rule_id
                                   AND  sr.Is_Deleted = 0
                    WHERE
                            sp.Last_Run_Date  = CONVERT(DATE, GETDATE())
                            AND sp.is_deleted = 0;

        UPDATE
                sp
        SET
                sp.Is_Processed = 1
        FROM
                CapsPay.Sick_Time_Data sp
            JOIN
                #Sick_Time_Data        tsp
                    ON tsp.Timecard_Gross_Id = sp.Timecard_Gross_Id;
					

    END;
