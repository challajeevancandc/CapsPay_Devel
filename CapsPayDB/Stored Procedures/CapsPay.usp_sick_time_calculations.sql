<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
SET QUOTED_IDENTIFIER ON
<<<<<<< HEAD

<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
||||||| parent of f661d13f88... re #3711 changes For Client Sick time Rule to CapspayDb Folder
SET QUOTED_IDENTIFIER ON
=======
SET ANSI_NULLS ON;

>>>>>>> f661d13f88... re #3711 changes For Client Sick time Rule to CapspayDb Folder
||||||| parent of effb16187e... re #3711 changes For Client Sick time Rule to CapspayDb Folder
SET QUOTED_IDENTIFIER ON
=======
SET ANSI_NULLS ON;

>>>>>>> effb16187e... re #3711 changes For Client Sick time Rule to CapspayDb Folder
GO
<<<<<<< HEAD
<<<<<<< HEAD

SET ANSI_NULLS ON

||||||| parent of f661d13f88... re #3711 changes For Client Sick time Rule to CapspayDb Folder
SET ANSI_NULLS ON
=======

SET QUOTED_IDENTIFIER ON;

>>>>>>> f661d13f88... re #3711 changes For Client Sick time Rule to CapspayDb Folder
||||||| parent of effb16187e... re #3711 changes For Client Sick time Rule to CapspayDb Folder
SET ANSI_NULLS ON
=======

SET QUOTED_IDENTIFIER ON;
||||||| parent of 7bdd599a7c... re #3714 #3711 Reverted Changes
SET ANSI_NULLS ON;

GO

SET QUOTED_IDENTIFIER ON;
=======
SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
>>>>>>> 7bdd599a7c... re #3714 #3711 Reverted Changes
||||||| parent of 74fb353597... re #3714 #3711 Reverted Changes
SET ANSI_NULLS ON;

||||||| parent of 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time

=======
>>>>>>> 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time
||||||| parent of 16b1677131... revert 3714
=======

>>>>>>> 16b1677131... revert 3714
||||||| parent of f751487e55... 3714 updated changes

=======
>>>>>>> f751487e55... 3714 updated changes
GO

SET QUOTED_IDENTIFIER ON;
=======
SET QUOTED_IDENTIFIER ON
||||||| parent of 34a61e413f... re #3714 Fixed Front load hours

GO

=======
>>>>>>> 34a61e413f... re #3714 Fixed Front load hours
SET ANSI_NULLS ON
>>>>>>> 74fb353597... re #3714 #3711 Reverted Changes

>>>>>>> effb16187e... re #3711 changes For Client Sick time Rule to CapspayDb Folder
GO

CREATE PROCEDURE [CapsPay].[usp_sick_time_calculations] @P_Invoice_Group_Ids VARCHAR(MAX),
                                                       @P_Rerun_Start_Date  VARCHAR(100),
                                                       @P_Rerun_End_Date    VARCHAR(100)
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

<<<<<<< HEAD
<<<<<<< HEAD
  BEGIN
<<<<<<< HEAD
||||||| parent of 5a82e4faf2... re #3714 Changes for Client Employee sick time

=======
      IF OBJECT_ID('tempdb..#tmp_cesrle') IS NOT NULL
        DROP TABLE #tmp_cesrle;

>>>>>>> 5a82e4faf2... re #3714 Changes for Client Employee sick time
      -- Update Rehire days gap from weekly data
      IF EXISTS (SELECT    1
                 FROM      #tmp_paysheet ps
<<<<<<< HEAD
                 JOIN      CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sw ON sw.client_id = ps.client_id
                                                                            AND sw.eor_employee_id = ps.eor_employee_id
                 JOIN      #tmp_sick_accrual_rule sr ON sr.state = sw.work_state
                                                        AND (sw.client_id = sr.clientid
                                                              OR sr.clientid = 0)
                                                        AND (sw.eor_employee_id = sr.eoremployeeid
                                                              OR sr.eoremployeeid = 0)
                                                        AND sr.city = sw.city
                                                        AND sr.is_deleted = 0
                                                        AND sr.is_active = 1
||||||| parent of 5a82e4faf2... re #3714 Changes for Client Employee sick time
				 JOIN CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sw ON sw.Client_Id=ps.client_id
				 AND sw.Eor_Employee_Id=ps.eor_employee_id
				 JOIN #tmp_sick_accrual_rule sr ON sr.State=sw.Work_State AND sr.City=sw.City AND sr.Is_Deleted=0 AND sr.Is_Active=1
=======
                 JOIN      CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sw ON sw.client_id = ps.client_id
                                                                            AND sw.eor_employee_id = ps.eor_employee_id
                 JOIN      #tmp_sick_accrual_rule sr ON sr.state = sw.work_state
                                                        AND ((sw.eor_employee_id = sr.eoremployeeid
                                                              AND sw.client_id = sr.clientid
                                                              AND sr.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
                                                              OR (sw.client_id = sr.clientid
                                                                  AND sr.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
                                                              OR (sr.eoremployeeid IS NULL
                                                                  AND sr.clientid IS NULL))-- Standard sick rule
                                                        AND sr.city = sw.city
                                                        AND sr.is_deleted = 0
                                                        AND sr.is_active = 1
>>>>>>> 5a82e4faf2... re #3714 Changes for Client Employee sick time
                 LEFT JOIN #tmp_for_rehiregapcheck rg ON rg.client_id = ps.client_id
                                                         AND rg.eor_employee_id = ps.eor_employee_id
                                                         AND rg.rule_id = sr.rule_id
                 WHERE     rg.eor_employee_id IS NULL)
        BEGIN
            SELECT    DISTINCT
                      ps.client_id,
                      ps.eor_employee_id
            INTO      #tmp_first_time_working_employees
<<<<<<< HEAD
            FROM      #tmp_paysheet ps
            JOIN      CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sw ON sw.client_id = ps.client_id
                                                                       AND sw.eor_employee_id = ps.eor_employee_id
            JOIN      #tmp_sick_accrual_rule sr ON sr.state = sw.work_state
                                                   AND sr.city = sw.city
                                                   AND sr.is_deleted = 0
                                                   AND sr.is_active = 1
                                                   AND (sw.client_id = sr.clientid
                                                         OR sr.clientid = 0)
                                                   AND (sw.eor_employee_id = sr.eoremployeeid
                                                         OR sr.eoremployeeid = 0)
            LEFT JOIN #tmp_for_rehiregapcheck rg ON rg.client_id = ps.client_id
                                                    AND rg.eor_employee_id = ps.eor_employee_id
                                                    AND rg.rule_id = sr.rule_id
            WHERE     rg.eor_employee_id IS NULL;
||||||| parent of 5a82e4faf2... re #3714 Changes for Client Employee sick time
                 FROM      #tmp_paysheet ps
				 JOIN CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sw ON sw.Client_Id=ps.client_id
				 AND sw.Eor_Employee_Id=ps.eor_employee_id
				 JOIN #tmp_sick_accrual_rule sr ON sr.State=sw.Work_State AND sr.City=sw.City AND sr.Is_Deleted=0 AND sr.Is_Active=1
                 LEFT JOIN #tmp_for_rehiregapcheck rg ON rg.client_id = ps.client_id
                                                         AND rg.eor_employee_id = ps.eor_employee_id AND rg.rule_id=sr.Rule_Id
                 WHERE     rg.eor_employee_id IS NULL;
=======
            FROM      #tmp_paysheet ps
            JOIN      CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sw ON sw.client_id = ps.client_id
                                                                       AND sw.eor_employee_id = ps.eor_employee_id
            JOIN      #tmp_sick_accrual_rule sr ON sr.state = sw.work_state
                                                   AND sr.city = sw.city
                                                   AND sr.is_deleted = 0
                                                   AND sr.is_active = 1
                                                   AND ((sw.eor_employee_id = sr.eoremployeeid
                                                         AND sw.client_id = sr.clientid
                                                         AND sr.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
                                                         OR (sw.client_id = sr.clientid
                                                             AND sr.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
                                                         OR (sr.eoremployeeid IS NULL
                                                             AND sr.clientid IS NULL))-- Standard sick rule
            LEFT JOIN #tmp_for_rehiregapcheck rg ON rg.client_id = ps.client_id
                                                    AND rg.eor_employee_id = ps.eor_employee_id
                                                    AND rg.rule_id = sr.rule_id
            WHERE     rg.eor_employee_id IS NULL;
>>>>>>> 5a82e4faf2... re #3714 Changes for Client Employee sick time

            INSERT INTO #tmp_for_rehiregapcheck
            SELECT a.client_id,
                   a.eor_employee_id,
                   MIN(a.first_start_date) AS first_start_date,
                   MAX(a.last_worked_date) AS last_worked_date,
                   a.rule_id,
                   0 AS dg,
                   1 AS is_new
            FROM   (SELECT ISNULL(cur.client_id, hist.client_id) AS Client_Id,
                           ISNULL(cur.eor_employee_id, hist.eor_employee_id) AS Eor_Employee_Id,
                           ISNULL(cur.first_start_date, CONVERT(DATE, GETDATE())) AS first_start_date,
                           hist.last_worked_date,
                           cur.rule_id,
                           ISNULL(DATEDIFF(DAY, hist.last_worked_date, ISNULL(cur.first_start_date, CONVERT(DATE, GETDATE()))), 0) AS dg
                    FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data AS hist
                    JOIN   #tmp_first_time_working_employees ftwe ON ftwe.client_id = hist.client_id
                                                                     AND ftwe.eor_employee_id = hist.eor_employee_id
                    JOIN   #tmp_sick_accrual_rule swsr ON swsr.city = hist.city
                                                          AND hist.work_state = swsr.state
<<<<<<< HEAD
                                                          AND swsr.is_deleted = 0
                                                          AND swsr.is_active = 1
                                                          AND (hist.client_id = swsr.clientid
                                                                OR swsr.clientid = 0)
                                                          AND (hist.eor_employee_id = swsr.eoremployeeid
                                                                OR swsr.eoremployeeid = 0)
                    JOIN   (SELECT     ig.client_id,
                                       ps.eor_employee_id,
                                       sickRule.rule_id,
                                       MIN(tcg.work_start_date) AS first_start_date
                            FROM       CapsPay.Ps_Pay_Sheet ps
                            JOIN       #tmp_paysheet sheet ON ps.pay_sheet_id = sheet.pay_sheet_id
                            JOIN       CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                                      AND ig.is_deleted = 0
                            JOIN       #tmp_first_time_working_employees ftwe ON ftwe.client_id = ig.client_id
                                                                                 AND ftwe.eor_employee_id = sheet.eor_employee_id
                            JOIN       CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                                         AND tch.is_deleted = 0
                            JOIN       CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                        AND tcg.is_deleted = 0
                            LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                                     AND tcha.is_deleted = 0
                            INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                              AND pb.is_deleted = 0
                            INNER JOIN CapsPay.Cl_Project cpl ON cpl.project_id = pb.project_id
                                                                 AND cpl.is_deleted = 0
                            INNER JOIN CapsPay.Em_Project_Employee epe ON epe.project_employee_id = tch.project_employee_id
                                                                          AND epe.is_deleted = 0
                            INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.project_id = epe.project_id
                                                                                          AND loc.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
                                                                                          AND loc.is_deleted = 0
                            LEFT JOIN  CapsPay.Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.state = loc.state
                                                                                                      AND loc.zip BETWEEN map.zip_from AND map.zip_to
                                                                                                      AND (tcg.work_start_date >= map.effective_date)
                            LEFT JOIN  #tmp_sick_accrual_rule sickRule ON sickRule.state = tcg.work_state
                                                                          AND sickRule.is_deleted = 0
                                                                          AND sickrule.is_active = 1
                                                                          AND (sheet.client_id = sickRule.clientid
                                                                                OR sickRule.clientid = 0)
                                                                          AND (sheet.eor_employee_id = sickRule.eoremployeeid
                                                                                OR sickRule.eoremployeeid = 0)
                                                                          AND (ISNULL(sickRule.city, '') = ISNULL(map.city, '')
                                                                                OR ISNULL(sickRule.city, '') = '')
                            WHERE      ps.is_deleted = 0
                                       AND ig.is_sent_to_accounting = 1
                                       AND ISNULL(tcha.is_negative_adjustment, 0) = 0
                            GROUP      BY
                             ig.client_id,
                             ps.eor_employee_id,
                             sickRule.rule_id) cur ON cur.client_id = hist.client_id
                                                      AND cur.eor_employee_id = hist.eor_employee_id
                                                      AND cur.rule_id = swsr.rule_id) AS a
            WHERE  NOT EXISTS(SELECT 1
                              FROM   #tmp_for_rehiregapcheck nrg
                              WHERE  a.client_id = nrg.client_id
                                     AND a.eor_employee_id = nrg.eor_employee_id
                                     AND a.rule_id = nrg.rule_id)
            GROUP  BY
              a.client_id,
              a.eor_employee_id,
              a.rule_id;

            UPDATE #tmp_for_rehiregapcheck
            SET    dg = ISNULL(DATEDIFF(DAY, last_worked_date, first_start_date), 1)
            WHERE  is_new = 1
||||||| parent of 5a82e4faf2... re #3714 Changes for Client Employee sick time
														  AND swsr.Is_Deleted=0 AND swsr.Is_Active=1
            JOIN   (SELECT     ig.client_id,
                               ps.eor_employee_id,
                               sickRule.rule_id,
                               MIN(tcg.work_start_date) AS first_start_date
                    FROM       CapsPay.Ps_Pay_Sheet ps
                    JOIN       #tmp_paysheet sheet ON ps.pay_sheet_id = sheet.pay_sheet_id
                    JOIN       CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                              AND ig.is_deleted = 0
                    JOIN       #tmp_first_time_working_employees ftwe ON ftwe.client_id = ig.client_id
                                                                         AND ftwe.eor_employee_id = sheet.eor_employee_id
                    JOIN       CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                                 AND tch.is_deleted = 0
                    JOIN       CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                AND tcg.is_deleted = 0
			        LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id AND tcha.Is_Deleted=0
                    INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                      AND pb.is_deleted = 0
                    INNER JOIN CapsPay.Cl_Project cpl ON cpl.project_id = pb.project_id
                                                         AND cpl.is_deleted = 0
                    INNER JOIN CapsPay.Em_Project_Employee epe ON epe.project_employee_id = tch.project_employee_id
                                                                  AND epe.is_deleted = 0
                    INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.project_id = epe.project_id
                                                                                  AND loc.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
                                                                                  AND loc.is_deleted = 0
                    LEFT JOIN  CapsPay.Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.state = loc.state
                                                                                              AND loc.zip BETWEEN map.zip_from AND map.zip_to
                                                                                              AND (tcg.work_start_date >= map.effective_date)
                    LEFT JOIN  #tmp_sick_accrual_rule sickRule ON sickRule.state = tcg.work_state
                                                                          AND sickRule.is_deleted = 0 AND sickrule.Is_Active=1
                                                                          AND (ISNULL(sickRule.city, '') = ISNULL(map.city, '')
                                                                                OR ISNULL(sickRule.city, '') = '')
                    WHERE      ps.is_deleted = 0
                               AND ig.is_sent_to_accounting = 1 AND ISNULL(tcha.Is_Negative_Adjustment,0)=0
                    GROUP      BY
                     ig.client_id,
                     ps.eor_employee_id,
                     sickRule.rule_id) cur ON cur.client_id = hist.client_id
                                              AND cur.eor_employee_id = hist.eor_employee_id
                                              AND cur.rule_id = swsr.rule_id) AS a
											  WHERE NOT EXISTS(SELECT 1
											  FROM #tmp_for_rehiregapcheck nrg
											  WHERE a.Client_Id=nrg.client_id
											  AND a.Eor_Employee_Id=nrg.eor_employee_id
											  AND a.Rule_Id=nrg.rule_id)
											  GROUP BY a.Client_Id,
                   a.Eor_Employee_Id,
                   a.rule_id;
				   UPDATE #tmp_for_rehiregapcheck SET dg=ISNULL(DATEDIFF(DAY,last_worked_date,first_start_date),1) WHERE is_new=1
=======
                                                          AND swsr.is_deleted = 0
                                                          AND swsr.is_active = 1
                                                          AND ((hist.eor_employee_id = swsr.eoremployeeid
                                                                AND hist.client_id = swsr.clientid
                                                                AND swsr.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
                                                                OR (hist.client_id = swsr.clientid
                                                                    AND swsr.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
                                                                OR (swsr.eoremployeeid IS NULL
                                                                    AND swsr.clientid IS NULL))-- Standard sick rule
                    JOIN   (SELECT     ig.client_id,
                                       ps.eor_employee_id,
                                       sickRule.rule_id,
                                       MIN(tcg.work_start_date) AS first_start_date
                            FROM       CapsPay.Ps_Pay_Sheet ps
                            JOIN       #tmp_paysheet sheet ON ps.pay_sheet_id = sheet.pay_sheet_id
                            JOIN       CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                                      AND ig.is_deleted = 0
                            JOIN       #tmp_first_time_working_employees ftwe ON ftwe.client_id = ig.client_id
                                                                                 AND ftwe.eor_employee_id = sheet.eor_employee_id
                            JOIN       CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                                         AND tch.is_deleted = 0
                            JOIN       CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                        AND tcg.is_deleted = 0
                            LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                                     AND tcha.is_deleted = 0
                            INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                              AND pb.is_deleted = 0
                            INNER JOIN CapsPay.Cl_Project cpl ON cpl.project_id = pb.project_id
                                                                 AND cpl.is_deleted = 0
                            INNER JOIN CapsPay.Em_Project_Employee epe ON epe.project_employee_id = tch.project_employee_id
                                                                          AND epe.is_deleted = 0
                            INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.project_id = epe.project_id
                                                                                          AND loc.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
                                                                                          AND loc.is_deleted = 0
                            LEFT JOIN  CapsPay.Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.state = loc.state
                                                                                                      AND loc.zip BETWEEN map.zip_from AND map.zip_to
                                                                                                      AND (tcg.work_start_date >= map.effective_date)
                            LEFT JOIN  #tmp_sick_accrual_rule sickRule ON sickRule.state = tcg.work_state
                                                                          AND sickRule.is_deleted = 0
                                                                          AND sickrule.is_active = 1
                                                                          AND ((sheet.eor_employee_id = sickRule.eoremployeeid
                                                                                AND sheet.client_id = sickRule.clientid
                                                                                AND sickRule.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
                                                                                OR (sheet.client_id = sickRule.clientid
                                                                                    AND sickRule.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
                                                                                OR (sickRule.eoremployeeid IS NULL
                                                                                    AND sickRule.clientid IS NULL))-- Standard sick rule
                            WHERE      ps.is_deleted = 0
                                       AND ig.is_sent_to_accounting = 1
                                       AND ISNULL(tcha.is_negative_adjustment, 0) = 0
                            GROUP      BY
                             ig.client_id,
                             ps.eor_employee_id,
                             sickRule.rule_id) cur ON cur.client_id = hist.client_id
                                                      AND cur.eor_employee_id = hist.eor_employee_id
                                                      AND cur.rule_id = swsr.rule_id) AS a
            WHERE  NOT EXISTS(SELECT 1
                              FROM   #tmp_for_rehiregapcheck nrg
                              WHERE  a.client_id = nrg.client_id
                                     AND a.eor_employee_id = nrg.eor_employee_id
                                     AND a.rule_id = nrg.rule_id)
            GROUP  BY
              a.client_id,
              a.eor_employee_id,
              a.rule_id;

            UPDATE #tmp_for_rehiregapcheck
            SET    dg = ISNULL(DATEDIFF(DAY, last_worked_date, first_start_date), 1)
            WHERE  is_new = 1
>>>>>>> 5a82e4faf2... re #3714 Changes for Client Employee sick time
        END;

<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
				SELECT   a.client_id ,
						 a.eor_employee_id ,
						 a.Work_State ,
						 a.City ,
						 a.Rule_Id ,
						 a.Rehired_Days ,
						 a.Is_Carry_On_Rehire ,
						 MIN(a.minworkstartdate) AS minworkstartdate ,
						 MAX(a.Prev_Work_End_Date) AS Prev_Work_End_Date
				INTO     #tmp_emp_min_prev_date
				FROM     (   SELECT empd.client_id ,
									empd.eor_employee_id ,
									empd.Work_State ,
									empd.City ,
									sr.Rule_Id ,
									sr.Rehired_Days ,
									sr.Is_Carry_On_Rehire ,
									empd.Work_Start_Date AS minworkstartdate ,
									ISNULL(empd.Prev_Work_End_Date,empd.Work_End_Date) AS Prev_Work_End_Date
							 FROM   #employee_work_days_final empd
							 JOIN #tmp_sick_accrual_rule sr ON empd.work_state=sr.State AND empd.city=sr.City
							 AND sr.Is_Deleted=0 AND sr.Is_Active=1 AND empd.is_deleted=0
							 WHERE  YEAR(Work_Start_Date) = (   SELECT DISTINCT curyear
																FROM   #tmpyear
																WHERE  iteration = 2
															)
									AND sr.Is_Carry_On_Rehire = 1
									AND DATEDIFF(
													DAY ,
													empd.Prev_Work_End_Date,
													empd.Work_Start_Date
												) > sr.Rehired_Days
						 ) AS a
				GROUP BY a.client_id ,
						 a.eor_employee_id ,
						 a.Work_State ,
						 a.City ,
						 a.Rule_Id ,
						 a.Rehired_Days ,
						 a.Is_Carry_On_Rehire;
								 
||||||| parent of e73c9ea113... re #3714 3711 Changes for Client Employee and client sick time work hours
				SELECT   a.client_id ,
						 a.eor_employee_id ,
						 a.Work_State ,
						 a.City ,
						 a.Rule_Id ,
						 a.Rehired_Days ,
						 a.Is_Carry_On_Rehire ,
						 MIN(a.minworkstartdate) AS minworkstartdate ,
						 MAX(a.Prev_Work_End_Date) AS Prev_Work_End_Date
				INTO     #tmp_emp_min_prev_date
				FROM     (   SELECT empd.client_id ,
									empd.eor_employee_id ,
									empd.Work_State ,
									empd.City ,
									sr.Rule_Id ,
									sr.Rehired_Days ,
									sr.Is_Carry_On_Rehire ,
									empd.Work_Start_Date AS minworkstartdate ,
									ISNULL(empd.Prev_Work_End_Date,empd.Work_End_Date) AS Prev_Work_End_Date
							 FROM   #employee_work_days_final empd
							 JOIN #tmp_sick_accrual_rule sr ON empd.work_state=sr.State AND empd.city=sr.City
							 AND sr.Is_Deleted=0 AND sr.Is_Active=1 AND empd.is_deleted=0
							 WHERE  YEAR(Work_Start_Date) = (   SELECT DISTINCT curyear
																FROM   #tmpyear
																WHERE  iteration = 2
															)
									AND sr.Is_Carry_On_Rehire = 1
									AND DATEDIFF(
													DAY ,
													empd.Prev_Work_End_Date,
													empd.Work_Start_Date
												) > sr.Rehired_Days
						 ) AS a
				GROUP BY a.client_id ,
						 a.eor_employee_id ,
						 a.Work_State ,
						 a.City ,
						 a.Rule_Id ,
						 a.Rehired_Days ,
						 a.Is_Carry_On_Rehire;
								 
=======
      SELECT a.client_id,
             a.eor_employee_id,
             a.work_state,
             a.city,
             a.rule_id,
             a.rehired_days,
             a.is_carry_on_rehire,
             MIN(a.minworkstartdate) AS minworkstartdate,
             MAX(a.prev_work_end_date) AS Prev_Work_End_Date
      INTO   #tmp_emp_min_prev_date
      FROM   (SELECT empd.client_id,
                     empd.eor_employee_id,
                     empd.work_state,
                     empd.city,
                     sr.rule_id,
                     sr.rehired_days,
                     sr.is_carry_on_rehire,
                     empd.work_start_date AS minworkstartdate,
                     ISNULL(empd.prev_work_end_date, empd.work_end_date) AS Prev_Work_End_Date
              FROM   #employee_work_days_final empd
              JOIN   #tmp_sick_accrual_rule sr ON empd.work_state = sr.state
                                                  AND empd.city = sr.city
                                                  AND (empd.client_id = sr.clientid
                                                        OR sr.clientid = 0)
                                                  AND (empd.eor_employee_id = sr.eoremployeeid
                                                        OR sr.eoremployeeid = 0)
                                                  AND sr.is_deleted = 0
                                                  AND sr.is_active = 1
                                                  AND empd.is_deleted = 0
              WHERE  YEAR(work_start_date) = (SELECT DISTINCT
                                                     curyear
                                              FROM   #tmpyear
                                              WHERE  iteration = 2)
                     AND sr.is_carry_on_rehire = 1
                     AND DATEDIFF(DAY, empd.prev_work_end_date, empd.work_start_date) > sr.rehired_days) AS a
      GROUP  BY
        a.client_id,
        a.eor_employee_id,
        a.work_state,
        a.city,
        a.rule_id,
        a.rehired_days,
        a.is_carry_on_rehire;
>>>>>>> e73c9ea113... re #3714 3711 Changes for Client Employee and client sick time work hours
||||||| parent of f751487e55... 3714 updated changes
				SELECT   a.client_id ,
						 a.eor_employee_id ,
						 a.Work_State ,
						 a.City ,
						 a.Rule_Id ,
						 a.Rehired_Days ,
						 a.Is_Carry_On_Rehire ,
						 MIN(a.minworkstartdate) AS minworkstartdate ,
						 MAX(a.Prev_Work_End_Date) AS Prev_Work_End_Date
				INTO     #tmp_emp_min_prev_date
				FROM     (   SELECT empd.client_id ,
									empd.eor_employee_id ,
									empd.Work_State ,
									empd.City ,
									sr.Rule_Id ,
									sr.Rehired_Days ,
									sr.Is_Carry_On_Rehire ,
									empd.Work_Start_Date AS minworkstartdate ,
									ISNULL(empd.Prev_Work_End_Date,empd.Work_End_Date) AS Prev_Work_End_Date
							 FROM   #employee_work_days_final empd
							 JOIN #tmp_sick_accrual_rule sr ON empd.work_state=sr.State AND empd.city=sr.City
							 AND sr.Is_Deleted=0 AND sr.Is_Active=1 AND empd.is_deleted=0
							 WHERE  YEAR(Work_Start_Date) = (   SELECT DISTINCT curyear
																FROM   #tmpyear
																WHERE  iteration = 2
															)
									AND sr.Is_Carry_On_Rehire = 1
									AND DATEDIFF(
													DAY ,
													empd.Prev_Work_End_Date,
													empd.Work_Start_Date
												) > sr.Rehired_Days
						 ) AS a
				GROUP BY a.client_id ,
						 a.eor_employee_id ,
						 a.Work_State ,
						 a.City ,
						 a.Rule_Id ,
						 a.Rehired_Days ,
						 a.Is_Carry_On_Rehire;
								 
=======
      SELECT a.client_id,
             a.eor_employee_id,
             a.work_state,
             a.city,
             a.rule_id,
             a.rehired_days,
             a.is_carry_on_rehire,
             MIN(a.minworkstartdate) AS minworkstartdate,
             MAX(a.prev_work_end_date) AS Prev_Work_End_Date
      INTO   #tmp_emp_min_prev_date
      FROM   (SELECT empd.client_id,
                     empd.eor_employee_id,
                     empd.work_state,
                     empd.city,
                     sr.rule_id,
                     sr.rehired_days,
                     sr.is_carry_on_rehire,
                     empd.work_start_date AS minworkstartdate,
                     ISNULL(empd.prev_work_end_date, empd.work_end_date) AS Prev_Work_End_Date
              FROM   #employee_work_days_final empd
              JOIN   #tmp_sick_accrual_rule sr ON empd.work_state = sr.state
                                                  AND empd.city = sr.city
                                                  AND (empd.client_id = sr.clientid
                                                        OR sr.clientid = 0)
                                                  AND (empd.eor_employee_id = sr.eoremployeeid
                                                        OR sr.eoremployeeid = 0)
                                                  AND sr.is_deleted = 0
                                                  AND sr.is_active = 1
                                                  AND empd.is_deleted = 0
              WHERE  YEAR(work_start_date) = (SELECT DISTINCT
                                                     curyear
                                              FROM   #tmpyear
                                              WHERE  iteration = 2)
                     AND sr.is_carry_on_rehire = 1
                     AND DATEDIFF(DAY, empd.prev_work_end_date, empd.work_start_date) > sr.rehired_days) AS a
      GROUP  BY
        a.client_id,
        a.eor_employee_id,
        a.work_state,
        a.city,
        a.rule_id,
        a.rehired_days,
        a.is_carry_on_rehire;
>>>>>>> f751487e55... 3714 updated changes
||||||| parent of 5a82e4faf2... re #3714 Changes for Client Employee sick time
				SELECT   a.client_id ,
						 a.eor_employee_id ,
						 a.Work_State ,
						 a.City ,
						 a.Rule_Id ,
						 a.Rehired_Days ,
						 a.Is_Carry_On_Rehire ,
						 MIN(a.minworkstartdate) AS minworkstartdate ,
						 MAX(a.Prev_Work_End_Date) AS Prev_Work_End_Date
				INTO     #tmp_emp_min_prev_date
				FROM     (   SELECT empd.client_id ,
									empd.eor_employee_id ,
									empd.Work_State ,
									empd.City ,
									sr.Rule_Id ,
									sr.Rehired_Days ,
									sr.Is_Carry_On_Rehire ,
									empd.Work_Start_Date AS minworkstartdate ,
									ISNULL(empd.Prev_Work_End_Date,empd.Work_End_Date) AS Prev_Work_End_Date
							 FROM   #employee_work_days_final empd
							 JOIN #tmp_sick_accrual_rule sr ON empd.work_state=sr.State AND empd.city=sr.City
							 AND sr.Is_Deleted=0 AND sr.Is_Active=1 AND empd.is_deleted=0
							 WHERE  YEAR(Work_Start_Date) = (   SELECT DISTINCT curyear
																FROM   #tmpyear
																WHERE  iteration = 2
															)
									AND sr.Is_Carry_On_Rehire = 1
									AND DATEDIFF(
													DAY ,
													empd.Prev_Work_End_Date,
													empd.Work_Start_Date
												) > sr.Rehired_Days
						 ) AS a
				GROUP BY a.client_id ,
						 a.eor_employee_id ,
						 a.Work_State ,
						 a.City ,
						 a.Rule_Id ,
						 a.Rehired_Days ,
						 a.Is_Carry_On_Rehire;
								 
=======
      SELECT a.client_id,
             a.eor_employee_id,
             a.work_state,
             a.city,
             a.rule_id,
             a.rehired_days,
             a.is_carry_on_rehire,
             MIN(a.minworkstartdate) AS minworkstartdate,
             MAX(a.prev_work_end_date) AS Prev_Work_End_Date
      INTO   #tmp_emp_min_prev_date
      FROM   (SELECT empd.client_id,
                     empd.eor_employee_id,
                     empd.work_state,
                     empd.city,
                     sr.rule_id,
                     sr.rehired_days,
                     sr.is_carry_on_rehire,
                     empd.work_start_date AS minworkstartdate,
                     ISNULL(empd.prev_work_end_date, empd.work_end_date) AS Prev_Work_End_Date
              FROM   #employee_work_days_final empd
              JOIN   #tmp_sick_accrual_rule sr ON empd.work_state = sr.state
                                                  AND empd.city = sr.city
                                                  AND ((empd.eor_employee_id = sr.eoremployeeid
                                                        AND empd.client_id = sr.clientid
                                                        AND sr.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
                                                        OR (empd.client_id = sr.clientid
                                                            AND sr.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
                                                        OR (sr.eoremployeeid IS NULL
                                                            AND sr.clientid IS NULL))-- Standard sick rule
                                                  AND sr.is_deleted = 0
                                                  AND sr.is_active = 1
                                                  AND empd.is_deleted = 0
              WHERE  YEAR(work_start_date) = (SELECT DISTINCT
                                                     curyear
                                              FROM   #tmpyear
                                              WHERE  iteration = 2)
                     AND sr.is_carry_on_rehire = 1
                     AND DATEDIFF(DAY, empd.prev_work_end_date, empd.work_start_date) > sr.rehired_days) AS a
      GROUP  BY
        a.client_id,
        a.eor_employee_id,
        a.work_state,
        a.city,
        a.rule_id,
        a.rehired_days,
        a.is_carry_on_rehire;
>>>>>>> 5a82e4faf2... re #3714 Changes for Client Employee sick time

<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
		UPDATE rg
		SET    rg.first_start_date = a.minworkstartdate ,
			   dg = DATEDIFF(DAY, a.Prev_Work_End_Date, a.minworkstartdate) ,
			   rg.last_worked_date = a.Prev_Work_End_Date
		FROM   #tmp_for_rehiregapcheck rg
			   JOIN #tmp_emp_min_prev_date AS a ON a.Rule_Id = rg.rule_id
							  AND a.client_id = rg.client_id
							  AND a.eor_employee_id = rg.eor_employee_id
							  /*AND rg.is_new = 1*/
							  AND (   rg.first_start_date != a.minworkstartdate
									  OR rg.last_worked_date != a.Prev_Work_End_Date
								  );
||||||| parent of e73c9ea113... re #3714 3711 Changes for Client Employee and client sick time work hours
		UPDATE rg
		SET    rg.first_start_date = a.minworkstartdate ,
			   dg = DATEDIFF(DAY, a.Prev_Work_End_Date, a.minworkstartdate) ,
			   rg.last_worked_date = a.Prev_Work_End_Date
		FROM   #tmp_for_rehiregapcheck rg
			   JOIN #tmp_emp_min_prev_date AS a ON a.Rule_Id = rg.rule_id
							  AND a.client_id = rg.client_id
							  AND a.eor_employee_id = rg.eor_employee_id
							  AND rg.is_new = 1
							  AND (   rg.first_start_date != a.minworkstartdate
									  OR rg.last_worked_date != a.Prev_Work_End_Date
								  );
=======
      UPDATE Rg
      SET    rg.first_start_date = a.minworkstartdate,
             dg = DATEDIFF(DAY, a.prev_work_end_date, a.minworkstartdate),
             rg.last_worked_date = a.prev_work_end_date
      FROM   #tmp_for_rehiregapcheck rg
             JOIN #tmp_emp_min_prev_date AS a ON a.rule_id = rg.rule_id
                                                 AND a.client_id = rg.client_id
                                                 AND a.eor_employee_id = rg.eor_employee_id
                                                 AND rg.is_new = 1
                                                 AND (rg.first_start_date != a.minworkstartdate
                                                       OR rg.last_worked_date != a.prev_work_end_date);
>>>>>>> e73c9ea113... re #3714 3711 Changes for Client Employee and client sick time work hours
||||||| parent of f751487e55... 3714 updated changes
		UPDATE rg
		SET    rg.first_start_date = a.minworkstartdate ,
			   dg = DATEDIFF(DAY, a.Prev_Work_End_Date, a.minworkstartdate) ,
			   rg.last_worked_date = a.Prev_Work_End_Date
		FROM   #tmp_for_rehiregapcheck rg
			   JOIN #tmp_emp_min_prev_date AS a ON a.Rule_Id = rg.rule_id
							  AND a.client_id = rg.client_id
							  AND a.eor_employee_id = rg.eor_employee_id
							  AND rg.is_new = 1
							  AND (   rg.first_start_date != a.minworkstartdate
									  OR rg.last_worked_date != a.Prev_Work_End_Date
								  );
=======
      UPDATE Rg
      SET    rg.first_start_date = a.minworkstartdate,
             dg = DATEDIFF(DAY, a.prev_work_end_date, a.minworkstartdate),
             rg.last_worked_date = a.prev_work_end_date
      FROM   #tmp_for_rehiregapcheck rg
             JOIN #tmp_emp_min_prev_date AS a ON a.rule_id = rg.rule_id
                                                 AND a.client_id = rg.client_id
                                                 AND a.eor_employee_id = rg.eor_employee_id
                                                 /*AND rg.is_new = 1*/
                                                 AND (rg.first_start_date != a.minworkstartdate
                                                       OR rg.last_worked_date != a.prev_work_end_date);
>>>>>>> f751487e55... 3714 updated changes
||||||| parent of 5a82e4faf2... re #3714 Changes for Client Employee sick time
		UPDATE rg
		SET    rg.first_start_date = a.minworkstartdate ,
			   dg = DATEDIFF(DAY, a.Prev_Work_End_Date, a.minworkstartdate) ,
			   rg.last_worked_date = a.Prev_Work_End_Date
		FROM   #tmp_for_rehiregapcheck rg
			   JOIN #tmp_emp_min_prev_date AS a ON a.Rule_Id = rg.rule_id
							  AND a.client_id = rg.client_id
							  AND a.eor_employee_id = rg.eor_employee_id
							  /*AND rg.is_new = 1*/
							  AND (   rg.first_start_date != a.minworkstartdate
									  OR rg.last_worked_date != a.Prev_Work_End_Date
								  );
=======
      UPDATE Rg
      SET    rg.first_start_date = a.minworkstartdate,
             dg = DATEDIFF(DAY, a.prev_work_end_date, a.minworkstartdate),
             rg.last_worked_date = a.prev_work_end_date
      FROM   #tmp_for_rehiregapcheck rg
             JOIN #tmp_emp_min_prev_date AS a ON a.rule_id = rg.rule_id
                                                 AND a.client_id = rg.client_id
                                                 AND a.eor_employee_id = rg.eor_employee_id
                                                 /*AND rg.is_new = 1*/
                                                 AND (rg.first_start_date != a.minworkstartdate
                                                       OR rg.last_worked_date != a.prev_work_end_date);
>>>>>>> 5a82e4faf2... re #3714 Changes for Client Employee sick time

<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
		UPDATE osw
		SET    osw.Total_Worked_Days = osw.Employee_Work_Days ,
			   osw.first_worked_date = ISNULL(mp.minworkstartdate,osw.first_worked_date) ,
			   osw.Rehire_Date = ISNULL(mp.minworkstartdate,osw.Rehire_Date)
		FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data osw
			   JOIN (   SELECT   sw.Client_Id ,
								 sw.Eor_Employee_Id ,
								 sr.Rule_Id ,
								 MAX(sw.Accrual_Data_Id) AS Accrual_Data_Id ,
								 MAX(   CASE WHEN (   ( sr.Is_Carry_On_Rehire = 1 )
													  AND rg.dg > sr.Rehired_Days
												  ) THEN 1
											 ELSE 0
										END
									) is_rehire
						FROM     #tmp_for_rehiregapcheck rg
								 JOIN CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sw ON sw.Client_Id = rg.Client_Id
																					   AND sw.Eor_Employee_Id = rg.Eor_Employee_Id
								 JOIN #tmp_sick_accrual_rule sr ON sr.State = sw.Work_State
																		   AND sr.City = sw.City AND sr.rule_id=rg.rule_id
																		   AND sr.Is_Deleted = 0
																		   AND sr.Is_Active = 1
						GROUP BY sw.Client_Id ,
								 sw.Eor_Employee_Id ,
								 sr.Rule_Id
					) AS a ON a.Accrual_Data_Id = osw.Accrual_Data_Id
			   LEFT JOIN #tmp_emp_min_prev_date mp ON mp.Work_State = osw.Work_State
													  AND mp.City = osw.City
													  AND mp.Client_Id = osw.Client_Id
													  AND mp.Eor_Employee_Id = osw.Eor_Employee_Id
		WHERE  a.is_rehire = 1;
||||||| parent of 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time
				SELECT   a.client_id ,
						 a.eor_employee_id ,
						 a.Work_State ,
						 a.City ,
						 a.Rule_Id ,
						 a.Rehired_Days ,
						 a.Is_Carry_On_Rehire ,
						 MIN(a.minworkstartdate) AS minworkstartdate ,
						 MAX(a.Prev_Work_End_Date) AS Prev_Work_End_Date
				INTO     #tmp_emp_min_prev_date
				FROM     (   SELECT empd.client_id ,
									empd.eor_employee_id ,
									empd.Work_State ,
									empd.City ,
									sr.Rule_Id ,
									sr.Rehired_Days ,
									sr.Is_Carry_On_Rehire ,
									empd.Work_Start_Date AS minworkstartdate ,
									ISNULL(empd.Prev_Work_End_Date,empd.Work_End_Date) AS Prev_Work_End_Date
							 FROM   #employee_work_days_final empd
							 JOIN #tmp_sick_accrual_rule sr ON empd.work_state=sr.State AND empd.city=sr.City
							 AND sr.Is_Deleted=0 AND sr.Is_Active=1 AND empd.is_deleted=0
							 WHERE  YEAR(Work_Start_Date) = (   SELECT DISTINCT curyear
																FROM   #tmpyear
																WHERE  iteration = 2
															)
									AND sr.Is_Carry_On_Rehire = 1
									AND DATEDIFF(
													DAY ,
													empd.Prev_Work_End_Date,
													empd.Work_Start_Date
												) > sr.Rehired_Days
						 ) AS a
				GROUP BY a.client_id ,
						 a.eor_employee_id ,
						 a.Work_State ,
						 a.City ,
						 a.Rule_Id ,
						 a.Rehired_Days ,
						 a.Is_Carry_On_Rehire;
								 
--SELECT 1, * FROM #tmp_for_rehiregapcheck
		UPDATE rg
		SET    rg.first_start_date = a.minworkstartdate ,
			   dg = DATEDIFF(DAY, a.Prev_Work_End_Date, a.minworkstartdate) ,
			   rg.last_worked_date = a.Prev_Work_End_Date
		FROM   #tmp_for_rehiregapcheck rg
			   JOIN #tmp_emp_min_prev_date AS a ON a.Rule_Id = rg.rule_id
							  AND a.client_id = rg.client_id
							  AND a.eor_employee_id = rg.eor_employee_id
							  AND rg.is_new = 1
							  AND (   rg.first_start_date != a.minworkstartdate
									  OR rg.last_worked_date != a.Prev_Work_End_Date
								  );
--SELECT 2, * FROM #tmp_for_rehiregapcheck
		UPDATE osw
		SET    osw.Total_Worked_Days = osw.Employee_Work_Days ,
			   osw.first_worked_date = mp.minworkstartdate ,
			   osw.Rehire_Date = mp.minworkstartdate
		FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data osw
			   JOIN (   SELECT   sw.Client_Id ,
								 sw.Eor_Employee_Id ,
								 sr.Rule_Id ,
								 MAX(sw.Accrual_Data_Id) AS Accrual_Data_Id ,
								 MAX(   CASE WHEN (   ( sr.Is_Carry_On_Rehire = 1 )
													  AND rg.dg > sr.Rehired_Days
												  ) THEN 1
											 ELSE 0
										END
									) is_rehire
						FROM     #tmp_for_rehiregapcheck rg
								 JOIN CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sw ON sw.Client_Id = rg.Client_Id
																					   AND sw.Eor_Employee_Id = rg.Eor_Employee_Id
								 JOIN #tmp_sick_accrual_rule sr ON sr.State = sw.Work_State
																		   AND sr.City = sw.City
																		   AND sr.Is_Deleted = 0
																		   AND sr.Is_Active = 1
						GROUP BY sw.Client_Id ,
								 sw.Eor_Employee_Id ,
								 sr.Rule_Id
					) AS a ON a.Accrual_Data_Id = osw.Accrual_Data_Id
			   LEFT JOIN #tmp_emp_min_prev_date mp ON mp.Work_State = osw.Work_State
													  AND mp.City = osw.City
													  AND mp.Client_Id = osw.Client_Id
													  AND mp.Eor_Employee_Id = osw.Eor_Employee_Id
		WHERE  a.is_rehire = 1;
=======
      SELECT a.client_id,
             a.eor_employee_id,
             a.work_state,
             a.city,
             a.rule_id,
             a.rehired_days,
             a.is_carry_on_rehire,
             MIN(a.minworkstartdate) AS minworkstartdate,
             MAX(a.prev_work_end_date) AS Prev_Work_End_Date
      INTO   #tmp_emp_min_prev_date
      FROM   (SELECT empd.client_id,
                     empd.eor_employee_id,
                     empd.work_state,
                     empd.city,
                     sr.rule_id,
                     sr.rehired_days,
                     sr.is_carry_on_rehire,
                     empd.work_start_date AS minworkstartdate,
                     ISNULL(empd.prev_work_end_date, empd.work_end_date) AS Prev_Work_End_Date
              FROM   #employee_work_days_final empd
              JOIN   #tmp_sick_accrual_rule sr ON empd.work_state = sr.state
                                                  AND empd.city = sr.city
                                                  AND sr.is_deleted = 0
                                                  AND sr.is_active = 1
                                                  AND empd.is_deleted = 0
              WHERE  YEAR(work_start_date) = (SELECT DISTINCT
                                                     curyear
                                              FROM   #tmpyear
                                              WHERE  iteration = 2)
                     AND sr.is_carry_on_rehire = 1
                     AND DATEDIFF(DAY, empd.prev_work_end_date, empd.work_start_date) > sr.rehired_days) AS a
      GROUP  BY
        a.client_id,
        a.eor_employee_id,
        a.work_state,
        a.city,
        a.rule_id,
        a.rehired_days,
        a.is_carry_on_rehire;
||||||| parent of 16b1677131... revert 3714
      SELECT a.client_id,
             a.eor_employee_id,
             a.work_state,
             a.city,
             a.rule_id,
             a.rehired_days,
             a.is_carry_on_rehire,
             MIN(a.minworkstartdate) AS minworkstartdate,
             MAX(a.prev_work_end_date) AS Prev_Work_End_Date
      INTO   #tmp_emp_min_prev_date
      FROM   (SELECT empd.client_id,
                     empd.eor_employee_id,
                     empd.work_state,
                     empd.city,
                     sr.rule_id,
                     sr.rehired_days,
                     sr.is_carry_on_rehire,
                     empd.work_start_date AS minworkstartdate,
                     ISNULL(empd.prev_work_end_date, empd.work_end_date) AS Prev_Work_End_Date
              FROM   #employee_work_days_final empd
              JOIN   #tmp_sick_accrual_rule sr ON empd.work_state = sr.state
                                                  AND empd.city = sr.city
                                                  AND (empd.client_id = sr.clientid
                                                        OR sr.clientid = 0)
                                                  AND (empd.eor_employee_id = sr.eoremployeeid
                                                        OR sr.eoremployeeid = 0)
                                                  AND sr.is_deleted = 0
                                                  AND sr.is_active = 1
                                                  AND empd.is_deleted = 0
              WHERE  YEAR(work_start_date) = (SELECT DISTINCT
                                                     curyear
                                              FROM   #tmpyear
                                              WHERE  iteration = 2)
                     AND sr.is_carry_on_rehire = 1
                     AND DATEDIFF(DAY, empd.prev_work_end_date, empd.work_start_date) > sr.rehired_days) AS a
      GROUP  BY
        a.client_id,
        a.eor_employee_id,
        a.work_state,
        a.city,
        a.rule_id,
        a.rehired_days,
        a.is_carry_on_rehire;
=======
				SELECT   a.client_id ,
						 a.eor_employee_id ,
						 a.Work_State ,
						 a.City ,
						 a.Rule_Id ,
						 a.Rehired_Days ,
						 a.Is_Carry_On_Rehire ,
						 MIN(a.minworkstartdate) AS minworkstartdate ,
						 MAX(a.Prev_Work_End_Date) AS Prev_Work_End_Date
				INTO     #tmp_emp_min_prev_date
				FROM     (   SELECT empd.client_id ,
									empd.eor_employee_id ,
									empd.Work_State ,
									empd.City ,
									sr.Rule_Id ,
									sr.Rehired_Days ,
									sr.Is_Carry_On_Rehire ,
									empd.Work_Start_Date AS minworkstartdate ,
									ISNULL(empd.Prev_Work_End_Date,empd.Work_End_Date) AS Prev_Work_End_Date
							 FROM   #employee_work_days_final empd
							 JOIN #tmp_sick_accrual_rule sr ON empd.work_state=sr.State AND empd.city=sr.City
							 AND sr.Is_Deleted=0 AND sr.Is_Active=1 AND empd.is_deleted=0
							 WHERE  YEAR(Work_Start_Date) = (   SELECT DISTINCT curyear
																FROM   #tmpyear
																WHERE  iteration = 2
															)
									AND sr.Is_Carry_On_Rehire = 1
									AND DATEDIFF(
													DAY ,
													empd.Prev_Work_End_Date,
													empd.Work_Start_Date
												) > sr.Rehired_Days
						 ) AS a
				GROUP BY a.client_id ,
						 a.eor_employee_id ,
						 a.Work_State ,
						 a.City ,
						 a.Rule_Id ,
						 a.Rehired_Days ,
						 a.Is_Carry_On_Rehire;
								 
>>>>>>> 16b1677131... revert 3714
||||||| parent of f751487e55... 3714 updated changes
		UPDATE osw
		SET    osw.Total_Worked_Days = osw.Employee_Work_Days ,
			   osw.first_worked_date = ISNULL(mp.minworkstartdate,osw.first_worked_date) ,
			   osw.Rehire_Date = ISNULL(mp.minworkstartdate,osw.Rehire_Date)
		FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data osw
			   JOIN (   SELECT   sw.Client_Id ,
								 sw.Eor_Employee_Id ,
								 sr.Rule_Id ,
								 MAX(sw.Accrual_Data_Id) AS Accrual_Data_Id ,
								 MAX(   CASE WHEN (   ( sr.Is_Carry_On_Rehire = 1 )
													  AND rg.dg > sr.Rehired_Days
												  ) THEN 1
											 ELSE 0
										END
									) is_rehire
						FROM     #tmp_for_rehiregapcheck rg
								 JOIN CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sw ON sw.Client_Id = rg.Client_Id
																					   AND sw.Eor_Employee_Id = rg.Eor_Employee_Id
								 JOIN #tmp_sick_accrual_rule sr ON sr.State = sw.Work_State
																		   AND sr.City = sw.City AND sr.rule_id=rg.rule_id
																		   AND sr.Is_Deleted = 0
																		   AND sr.Is_Active = 1
						GROUP BY sw.Client_Id ,
								 sw.Eor_Employee_Id ,
								 sr.Rule_Id
					) AS a ON a.Accrual_Data_Id = osw.Accrual_Data_Id
			   LEFT JOIN #tmp_emp_min_prev_date mp ON mp.Work_State = osw.Work_State
													  AND mp.City = osw.City
													  AND mp.Client_Id = osw.Client_Id
													  AND mp.Eor_Employee_Id = osw.Eor_Employee_Id
		WHERE  a.is_rehire = 1;
=======
      UPDATE osw
      SET    osw.Total_Worked_Days = osw.employee_work_days,
             osw.first_worked_date = ISNULL(mp.minworkstartdate, osw.first_worked_date),
             osw.Rehire_Date = ISNULL(mp.minworkstartdate, osw.rehire_date)
      FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data osw
             JOIN (SELECT sw.client_id,
                          sw.eor_employee_id,
                          sr.rule_id,
                          MAX(sw.accrual_data_id) AS Accrual_Data_Id,
                          MAX(CASE
                                WHEN ((sr.is_carry_on_rehire = 1)
                                      AND rg.dg > sr.rehired_days) THEN
                                  1
                                ELSE
                                  0
                              END) is_rehire
                   FROM   #tmp_for_rehiregapcheck rg
                   JOIN   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sw ON sw.client_id = rg.client_id
                                                                           AND sw.eor_employee_id = rg.eor_employee_id
                   JOIN   #tmp_sick_accrual_rule sr ON sr.state = sw.work_state
                                                       AND sr.city = sw.city
                                                       AND sr.rule_id = rg.rule_id
                                                       AND sr.is_deleted = 0
                                                       AND sr.is_active = 1
                                                       AND (sw.client_id = sr.clientid
                                                             OR sr.clientid = 0)
                                                       AND (sw.eor_employee_id = sr.eoremployeeid
                                                             OR sr.eoremployeeid = 0)
                   GROUP  BY
                    sw.client_id,
                    sw.eor_employee_id,
                    sr.rule_id) AS a ON a.accrual_data_id = osw.accrual_data_id
             LEFT JOIN #tmp_emp_min_prev_date mp ON mp.work_state = osw.work_state
                                                    AND mp.city = osw.city
                                                    AND mp.client_id = osw.client_id
                                                    AND mp.eor_employee_id = osw.eor_employee_id
      WHERE  a.is_rehire = 1;
>>>>>>> f751487e55... 3714 updated changes

<<<<<<< HEAD
<<<<<<< HEAD
      --SELECT 1, * FROM #tmp_for_rehiregapcheck
||||||| parent of e0eee788f1... re #3711 changes for Front load hours
      
=======
>>>>>>> e0eee788f1... re #3711 changes for Front load hours
      UPDATE Rg
      SET    rg.first_start_date = a.minworkstartdate,
             dg = DATEDIFF(DAY, a.prev_work_end_date, a.minworkstartdate),
             rg.last_worked_date = a.prev_work_end_date
      FROM   #tmp_for_rehiregapcheck rg
             JOIN #tmp_emp_min_prev_date AS a ON a.rule_id = rg.rule_id
                                                 AND a.client_id = rg.client_id
                                                 AND a.eor_employee_id = rg.eor_employee_id
                                                 AND rg.is_new = 1
                                                 AND (rg.first_start_date != a.minworkstartdate
                                                       OR rg.last_worked_date != a.prev_work_end_date);
||||||| parent of 16b1677131... revert 3714
      UPDATE Rg
      SET    rg.first_start_date = a.minworkstartdate,
             dg = DATEDIFF(DAY, a.prev_work_end_date, a.minworkstartdate),
             rg.last_worked_date = a.prev_work_end_date
      FROM   #tmp_for_rehiregapcheck rg
             JOIN #tmp_emp_min_prev_date AS a ON a.rule_id = rg.rule_id
                                                 AND a.client_id = rg.client_id
                                                 AND a.eor_employee_id = rg.eor_employee_id
                                                 /*AND rg.is_new = 1*/
                                                 AND (rg.first_start_date != a.minworkstartdate
                                                       OR rg.last_worked_date != a.prev_work_end_date);
=======
		UPDATE rg
		SET    rg.first_start_date = a.minworkstartdate ,
			   dg = DATEDIFF(DAY, a.Prev_Work_End_Date, a.minworkstartdate) ,
			   rg.last_worked_date = a.Prev_Work_End_Date
		FROM   #tmp_for_rehiregapcheck rg
			   JOIN #tmp_emp_min_prev_date AS a ON a.Rule_Id = rg.rule_id
							  AND a.client_id = rg.client_id
							  AND a.eor_employee_id = rg.eor_employee_id
							  AND rg.is_new = 1
							  AND (   rg.first_start_date != a.minworkstartdate
									  OR rg.last_worked_date != a.Prev_Work_End_Date
								  );
>>>>>>> 16b1677131... revert 3714

<<<<<<< HEAD
<<<<<<< HEAD
      --SELECT 2, * FROM #tmp_for_rehiregapcheck
      UPDATE osw
      SET    osw.Total_Worked_Days = osw.employee_work_days,
             osw.first_worked_date = mp.minworkstartdate,
             osw.Rehire_Date = mp.minworkstartdate
      FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data osw
             JOIN (SELECT sw.client_id,
                          sw.eor_employee_id,
                          sr.rule_id,
                          MAX(sw.accrual_data_id) AS Accrual_Data_Id,
                          MAX(CASE
                                WHEN ((sr.is_carry_on_rehire = 1)
                                      AND rg.dg > sr.rehired_days) THEN
                                  1
                                ELSE
                                  0
                              END) is_rehire
                   FROM   #tmp_for_rehiregapcheck rg
                   JOIN   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sw ON sw.client_id = rg.client_id
                                                                           AND sw.eor_employee_id = rg.eor_employee_id
                   JOIN   #tmp_sick_accrual_rule sr ON sr.state = sw.work_state
                                                       AND sr.city = sw.city
                                                       AND sr.is_deleted = 0
                                                       AND sr.is_active = 1
                   GROUP  BY
                    sw.client_id,
                    sw.eor_employee_id,
                    sr.rule_id) AS a ON a.accrual_data_id = osw.accrual_data_id
             LEFT JOIN #tmp_emp_min_prev_date mp ON mp.work_state = osw.work_state
                                                    AND mp.city = osw.city
                                                    AND mp.client_id = osw.client_id
                                                    AND mp.eor_employee_id = osw.eor_employee_id
      WHERE  a.is_rehire = 1;
>>>>>>> 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time
||||||| parent of e73c9ea113... re #3714 3711 Changes for Client Employee and client sick time work hours
		UPDATE osw
		SET    osw.Total_Worked_Days = osw.Employee_Work_Days ,
			   osw.first_worked_date = ISNULL(mp.minworkstartdate,osw.first_worked_date) ,
			   osw.Rehire_Date = ISNULL(mp.minworkstartdate,osw.Rehire_Date)
		FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data osw
			   JOIN (   SELECT   sw.Client_Id ,
								 sw.Eor_Employee_Id ,
								 sr.Rule_Id ,
								 MAX(sw.Accrual_Data_Id) AS Accrual_Data_Id ,
								 MAX(   CASE WHEN (   ( sr.Is_Carry_On_Rehire = 1 )
													  AND rg.dg > sr.Rehired_Days
												  ) THEN 1
											 ELSE 0
										END
									) is_rehire
						FROM     #tmp_for_rehiregapcheck rg
								 JOIN CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sw ON sw.Client_Id = rg.Client_Id
																					   AND sw.Eor_Employee_Id = rg.Eor_Employee_Id
								 JOIN #tmp_sick_accrual_rule sr ON sr.State = sw.Work_State
																		   AND sr.City = sw.City AND sr.rule_id=rg.rule_id
																		   AND sr.Is_Deleted = 0
																		   AND sr.Is_Active = 1
						GROUP BY sw.Client_Id ,
								 sw.Eor_Employee_Id ,
								 sr.Rule_Id
					) AS a ON a.Accrual_Data_Id = osw.Accrual_Data_Id
			   LEFT JOIN #tmp_emp_min_prev_date mp ON mp.Work_State = osw.Work_State
													  AND mp.City = osw.City
													  AND mp.Client_Id = osw.Client_Id
													  AND mp.Eor_Employee_Id = osw.Eor_Employee_Id
		WHERE  a.is_rehire = 1;
=======
      UPDATE osw
      SET    osw.Total_Worked_Days = osw.employee_work_days,
             osw.first_worked_date = ISNULL(mp.minworkstartdate, osw.first_worked_date),
             osw.Rehire_Date = ISNULL(mp.minworkstartdate, osw.rehire_date)
      FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data osw
             JOIN (SELECT sw.client_id,
                          sw.eor_employee_id,
                          sr.rule_id,
                          MAX(sw.accrual_data_id) AS Accrual_Data_Id,
                          MAX(CASE
                                WHEN ((sr.is_carry_on_rehire = 1)
                                      AND rg.dg > sr.rehired_days) THEN
                                  1
                                ELSE
                                  0
                              END) is_rehire
                   FROM   #tmp_for_rehiregapcheck rg
                   JOIN   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sw ON sw.client_id = rg.client_id
                                                                           AND sw.eor_employee_id = rg.eor_employee_id
                   JOIN   #tmp_sick_accrual_rule sr ON sr.state = sw.work_state
                                                       AND sr.city = sw.city
                                                       AND sr.rule_id = rg.rule_id
                                                       AND sr.is_deleted = 0
                                                       AND sr.is_active = 1
                                                       AND (sw.client_id = sr.clientid
                                                             OR sr.clientid = 0)
                                                       AND (sw.eor_employee_id = sr.eoremployeeid
                                                             OR sr.eoremployeeid = 0)
                   GROUP  BY
                    sw.client_id,
                    sw.eor_employee_id,
                    sr.rule_id) AS a ON a.accrual_data_id = osw.accrual_data_id
             LEFT JOIN #tmp_emp_min_prev_date mp ON mp.work_state = osw.work_state
                                                    AND mp.city = osw.city
                                                    AND mp.client_id = osw.client_id
                                                    AND mp.eor_employee_id = osw.eor_employee_id
      WHERE  a.is_rehire = 1;
>>>>>>> e73c9ea113... re #3714 3711 Changes for Client Employee and client sick time work hours
||||||| parent of 16b1677131... revert 3714
      UPDATE osw
      SET    osw.Total_Worked_Days = osw.employee_work_days,
             osw.first_worked_date = ISNULL(mp.minworkstartdate, osw.first_worked_date),
             osw.Rehire_Date = ISNULL(mp.minworkstartdate, osw.rehire_date)
      FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data osw
             JOIN (SELECT sw.client_id,
                          sw.eor_employee_id,
                          sr.rule_id,
                          MAX(sw.accrual_data_id) AS Accrual_Data_Id,
                          MAX(CASE
                                WHEN ((sr.is_carry_on_rehire = 1)
                                      AND rg.dg > sr.rehired_days) THEN
                                  1
                                ELSE
                                  0
                              END) is_rehire
                   FROM   #tmp_for_rehiregapcheck rg
                   JOIN   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sw ON sw.client_id = rg.client_id
                                                                           AND sw.eor_employee_id = rg.eor_employee_id
                   JOIN   #tmp_sick_accrual_rule sr ON sr.state = sw.work_state
                                                       AND sr.city = sw.city
                                                       AND sr.rule_id = rg.rule_id
                                                       AND sr.is_deleted = 0
                                                       AND sr.is_active = 1
                                                       AND (sw.client_id = sr.clientid
                                                             OR sr.clientid = 0)
                                                       AND (sw.eor_employee_id = sr.eoremployeeid
                                                             OR sr.eoremployeeid = 0)
                   GROUP  BY
                    sw.client_id,
                    sw.eor_employee_id,
                    sr.rule_id) AS a ON a.accrual_data_id = osw.accrual_data_id
             LEFT JOIN #tmp_emp_min_prev_date mp ON mp.work_state = osw.work_state
                                                    AND mp.city = osw.city
                                                    AND mp.client_id = osw.client_id
                                                    AND mp.eor_employee_id = osw.eor_employee_id
      WHERE  a.is_rehire = 1;
=======
		UPDATE osw
		SET    osw.Total_Worked_Days = osw.Employee_Work_Days ,
			   osw.first_worked_date = ISNULL(mp.minworkstartdate,osw.first_worked_date) ,
			   osw.Rehire_Date = ISNULL(mp.minworkstartdate,osw.Rehire_Date)
		FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data osw
			   JOIN (   SELECT   sw.Client_Id ,
								 sw.Eor_Employee_Id ,
								 sr.Rule_Id ,
								 MAX(sw.Accrual_Data_Id) AS Accrual_Data_Id ,
								 MAX(   CASE WHEN (   ( sr.Is_Carry_On_Rehire = 1 )
													  AND rg.dg > sr.Rehired_Days
												  ) THEN 1
											 ELSE 0
										END
									) is_rehire
						FROM     #tmp_for_rehiregapcheck rg
								 JOIN CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sw ON sw.Client_Id = rg.Client_Id
																					   AND sw.Eor_Employee_Id = rg.Eor_Employee_Id
								 JOIN #tmp_sick_accrual_rule sr ON sr.State = sw.Work_State
																		   AND sr.City = sw.City AND sr.rule_id=rg.rule_id
																		   AND sr.Is_Deleted = 0
																		   AND sr.Is_Active = 1
						GROUP BY sw.Client_Id ,
								 sw.Eor_Employee_Id ,
								 sr.Rule_Id
					) AS a ON a.Accrual_Data_Id = osw.Accrual_Data_Id
			   LEFT JOIN #tmp_emp_min_prev_date mp ON mp.Work_State = osw.Work_State
													  AND mp.City = osw.City
													  AND mp.Client_Id = osw.Client_Id
													  AND mp.Eor_Employee_Id = osw.Eor_Employee_Id
		WHERE  a.is_rehire = 1;
>>>>>>> 16b1677131... revert 3714

      DECLARE @V_Row_Count INT = 0;
      DECLARE @V_Week_number INT = 0;

      IF OBJECT_ID('tempdb..#tmp_int_data') IS NOT NULL
        TRUNCATE TABLE #tmp_int_data;

      -- Get Employee Weekly Work Details
<<<<<<< HEAD
<<<<<<< HEAD
      SELECT    DISTINCT
                t1.client_id clientId,
                t1.eor_employee_id AS eorEmployeeId,
                t1.work_state AS workState,
                ISNULL(CASE
                  WHEN ISNULL(t2.city, '') = ''
                       AND t1.city IS NOT NULL THEN
                    t1.city
                  WHEN t2.city IS NOT NULL THEN
                    t2.city
                  ELSE
                    t1.city
                END,'') AS city,
                CONVERT(DECIMAL(18, 6), t1.worked_hours) AS workedHours,
                CONVERT(DECIMAL(18, 6), t1.total_worked_hours) AS empTotalWorkedHrs,
                CONVERT(DECIMAL(18, 6), t1.sick_time_applied_hours) AS sickTimeAppliedHours,
                t1.last_worked_date AS lastWorkedDate,
                t1.first_worked_date AS firstWorkedDate,
                t1.last_paid_date AS lastPaidDate,
                t1.hire_date AS hireDate,
                t1.rehire_date AS rehireDate,
                t1.client_employee_count AS clientEmployeeCount,
                (t1.employee_work_days
                 + ISNULL(t2.num_worked_days, 0)) AS employeeWorkDays,
                t2.employee_accrual_id employeeAccrualId,
                t2.last_worked_date AS previousWorkedDate,
                CASE
                  WHEN t1.work_state IS NOT NULL
                       AND ISNULL(t2.city, '') = ISNULL(t1.city, '') THEN
                    COALESCE(t2.total_worked_hours, 0)
                  ELSE
                    0
                END AS totalWorkedHours,
                COALESCE(t2.total_sick_time_availble, 0) AS totalSickTimeAvailable,
                COALESCE(t2.total_sick_time_taken, 0) AS totalSickTimeTaken,
                COALESCE(t2.prev_year_sick_time_available, 0) AS prevYearSickTimeAvailable,
                COALESCE(t2.partial_hours, 0) AS partialHours,
                COALESCE(t4.max_accrual_per_year, t3.max_accrual_per_year, 0) AS clientmax_accrual_per_year,
                t1.processed_week_number AS Processed_Week_Number,
                t1.employee_work_days AS currentWorkDays,
||||||| parent of f751487e55... 3714 updated changes
      -- Get Employee Weekly Work Details
      SELECT    DISTINCT
                t1.client_id clientId,
                t1.eor_employee_id AS eorEmployeeId,
                t1.work_state AS workState,
                CASE
                  WHEN ISNULL(t2.city, '') = ''
                       AND t1.city IS NOT NULL THEN
                    t1.city
                  WHEN t2.city IS NOT NULL THEN
                    t2.city
                  ELSE
                    t1.city
                END AS city,
                CONVERT(DECIMAL(18, 6), t1.worked_hours) AS workedHours,
                CONVERT(DECIMAL(18, 6), t1.total_worked_hours) AS empTotalWorkedHrs,
                CONVERT(DECIMAL(18, 6), t1.sick_time_applied_hours) AS sickTimeAppliedHours,
                t1.last_worked_date AS lastWorkedDate,
                t1.first_worked_date AS firstWorkedDate,
                t1.last_paid_date AS lastPaidDate,
                t1.hire_date AS hireDate,
                t1.rehire_date AS rehireDate,
                t1.client_employee_count AS clientEmployeeCount,
                (t1.employee_work_days
                 + ISNULL(t2.num_worked_days, 0)) AS employeeWorkDays,
                t2.employee_accrual_id employeeAccrualId,
                t2.last_worked_date AS previousWorkedDate,
                CASE
                  WHEN t1.work_state IS NOT NULL
                       AND ISNULL(t2.city, '') = ISNULL(t1.city, '') THEN
                    COALESCE(t2.total_worked_hours, 0)
                  ELSE
                    0
                END AS totalWorkedHours,
                COALESCE(t2.total_sick_time_availble, 0) AS totalSickTimeAvailable,
                COALESCE(t2.total_sick_time_taken, 0) AS totalSickTimeTaken,
                COALESCE(t2.prev_year_sick_time_available, 0) AS prevYearSickTimeAvailable,
                COALESCE(t2.partial_hours, 0) AS partialHours,
                COALESCE(t4.max_accrual_per_year, t3.max_accrual_per_year, 0) AS clientmax_accrual_per_year,
                t1.processed_week_number AS Processed_Week_Number,
                t1.employee_work_days AS currentWorkDays,
=======
      -- Get Employee Weekly Work Details
      SELECT    DISTINCT
                t1.client_id clientId,
                t1.eor_employee_id AS eorEmployeeId,
                t1.work_state AS workState,
                CASE
                  WHEN ISNULL(t2.city, '') = ''
                       AND t1.city IS NOT NULL THEN
                    t1.city
                  WHEN t2.city IS NOT NULL THEN
                    t2.city
                  ELSE
                    t1.city
                END AS city,
                CONVERT(DECIMAL(18, 6), t1.worked_hours) AS workedHours,
                CONVERT(DECIMAL(18, 6), t1.total_worked_hours) AS empTotalWorkedHrs,
                CONVERT(DECIMAL(18, 6), t1.sick_time_applied_hours) AS sickTimeAppliedHours,
                t1.last_worked_date AS lastWorkedDate,
                t1.first_worked_date AS firstWorkedDate,
                t1.last_paid_date AS lastPaidDate,
                t1.hire_date AS hireDate,
                t1.rehire_date AS rehireDate,
                t1.client_employee_count AS clientEmployeeCount,
                (t1.employee_work_days
                 + ISNULL(t2.num_worked_days, 0)) AS employeeWorkDays,
                t2.employee_accrual_id employeeAccrualId,
                t2.last_worked_date AS previousWorkedDate,
                CASE
                  WHEN t1.work_state IS NOT NULL
                       AND ISNULL(t2.city, '') = ISNULL(t1.city, '') THEN
                    COALESCE(t2.total_worked_hours, 0)
                  ELSE
                    0
                END AS totalWorkedHours,
                COALESCE(t2.total_sick_time_availble, 0) AS totalSickTimeAvailable,
                COALESCE(t2.total_sick_time_taken, 0) AS totalSickTimeTaken,
                COALESCE(t2.prev_year_sick_time_available, 0) AS prevYearSickTimeAvailable,
                COALESCE(t2.partial_hours, 0) AS partialHours,
                --COALESCE(t4.max_accrual_per_year, t3.max_accrual_per_year, 0) AS clientmax_accrual_per_year,
                t1.processed_week_number AS Processed_Week_Number,
                t1.employee_work_days AS currentWorkDays,
>>>>>>> f751487e55... 3714 updated changes
                ROW_NUMBER()
                  OVER (
                    ORDER BY t1.eor_employee_id, t1.client_id ) AS rowNumber,
<<<<<<< HEAD
<<<<<<< HEAD
                t1.total_worked_days AS Total_Worked_Days,t1.rule_id,t1.Client_Sick_Time_Rule_Id,t1.Client_Employee_Sick_Time_Accrual_Id
||||||| parent of 16b1677131... revert 3714
                t1.total_worked_days AS Total_Worked_Days
=======
					t1.Total_Worked_Days AS Total_Worked_Days
>>>>>>> 16b1677131... revert 3714
||||||| parent of f751487e55... 3714 updated changes
					t1.Total_Worked_Days AS Total_Worked_Days
=======
                t1.total_worked_days AS Total_Worked_Days
>>>>>>> f751487e55... 3714 updated changes
      INTO      #tmp_int_data
      FROM      CapsPay.Sick_Time_Accrual_Caps_Weekly_Data t1
      /*LEFT JOIN CapsPay.Client_Sick_Time_Accrual_Rule t3 ON t1.client_id = t3.client_id
                                                            AND t3.is_deleted = 0
      LEFT JOIN CapsPay.Client_Employee_Sick_Time_Accrual t4 ON t4.client_id = t1.client_id
                                                                AND t4.eor_employee_id = t1.eor_employee_id*/
      LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data t2 ON t1.client_id = t2.client_id
                                                               AND t2.is_deleted = 0
                                                               AND t1.eor_employee_id = t2.eor_employee_id
                                                               AND t1.work_state = t2.work_state
                                                               AND COALESCE(t1.city, '') = COALESCE(t2.city, '')
                                                               AND t2.last_run_date = (SELECT MAX(t4.last_run_date)
                                                                                       FROM   CapsPay.Sick_Time_Accrual_Processed_Data t4
                                                                                       WHERE  t4.client_id = t2.client_id
                                                                                              AND t4.eor_employee_id = t2.eor_employee_id
                                                                                              AND t4.work_state = t2.work_state
                                                                                              AND COALESCE(t4.city, '') = COALESCE(t2.city, '')
                                                                                              AND t4.is_deleted = 0)
      WHERE     t1.is_processed = 0
                AND t1.is_deleted = 0
                AND YEAR(t1.last_worked_date) = (SELECT CASE
                                                          WHEN iteration = 1
                                                               AND prev_data = 1 THEN
                                                            preyear
                                                          ELSE
                                                            curyear
                                                        END
                                                 FROM   #tmpyear)
      ORDER     BY
        t1.eor_employee_id;
<<<<<<< HEAD
		
      SELECT    intdata.clientid,
                intdata.eoremployeeid,
                intdata.rule_id,
                intdata.workstate,
                intdata.city
      INTO      #tmp_no_prev_list
      FROM      #tmp_int_data intdata
      LEFT JOIN #tmp_prev_hours prev ON intdata.clientid = prev.client_id
                                        AND intdata.eoremployeeid = prev.eor_employee_id
                                        AND intdata.rule_id = prev.rule_id
      WHERE     prev.eor_employee_id IS NULL;
	  
      CREATE TABLE #tmp_new_employee_work_hours
        (
           client_id       BIGINT,
           eor_employee_id BIGINT,
           work_state      VARCHAR(100),
           city            VARCHAR(100),
           worked_hours    DECIMAL(18, 6),
           accrual_data_id BIGINT,
           rule_id         INT
        );
||||||| parent of 16b1677131... revert 3714

      SELECT    intdata.clientid,
                intdata.eoremployeeid,
                sickrule.rule_id,
                intdata.workstate,
                intdata.city
      INTO      #tmp_no_prev_list
      FROM      #tmp_int_data intdata
      JOIN      CapsPay.Sick_Time_Accrual_Rule sickrule ON sickrule.city = intdata.city
                                                           AND sickrule.state = intdata.workstate
      LEFT JOIN #tmp_prev_hours prev ON intdata.clientid = prev.client_id
                                        AND intdata.eoremployeeid = prev.eor_employee_id
                                        AND sickrule.rule_id = prev.rule_id
      WHERE     prev.eor_employee_id IS NULL;

      CREATE TABLE #tmp_new_employee_work_hours
        (
           client_id       BIGINT,
           eor_employee_id BIGINT,
           work_state      VARCHAR(100),
           city            VARCHAR(100),
           worked_hours    DECIMAL(18, 6),
           accrual_data_id BIGINT,
           rule_id         INT
        );
=======

      SELECT    intdata.clientid,
                intdata.eoremployeeid,
                sickrule.rule_id,
                intdata.workstate,
                intdata.city
      INTO      #tmp_no_prev_list
      FROM      #tmp_int_data intdata
      JOIN      CapsPay.Sick_Time_Accrual_Rule sickrule ON sickrule.city = intdata.city
                                                           AND sickrule.state = intdata.workstate
      LEFT JOIN #tmp_prev_hours prev ON intdata.clientid = prev.client_id
                                        AND intdata.eoremployeeid = prev.eor_employee_id
                                        AND sickrule.rule_id = prev.rule_id
      WHERE     prev.eor_employee_id IS NULL;

<<<<<<< HEAD
	CREATE TABLE #tmp_new_employee_work_hours
		(
			Client_Id BIGINT ,
			Eor_Employee_Id BIGINT ,
			Work_State VARCHAR(100) ,
			City VARCHAR(100) ,
			Worked_Hours DECIMAL(18, 6) ,
			Accrual_Data_Id BIGINT ,
			Rule_Id INT
		);
>>>>>>> 16b1677131... revert 3714
||||||| parent of f751487e55... 3714 updated changes
	CREATE TABLE #tmp_new_employee_work_hours
		(
			Client_Id BIGINT ,
			Eor_Employee_Id BIGINT ,
			Work_State VARCHAR(100) ,
			City VARCHAR(100) ,
			Worked_Hours DECIMAL(18, 6) ,
			Accrual_Data_Id BIGINT ,
			Rule_Id INT
		);
=======
      CREATE TABLE #tmp_new_employee_work_hours
        (
           client_id       BIGINT,
           eor_employee_id BIGINT,
           work_state      VARCHAR(100),
           city            VARCHAR(100),
           worked_hours    DECIMAL(18, 6),
           accrual_data_id BIGINT,
           rule_id         INT
        );
>>>>>>> f751487e55... 3714 updated changes

<<<<<<< HEAD
<<<<<<< HEAD
      INSERT INTO #tmp_new_employee_work_hours
      SELECT sw.client_id,
             sw.eor_employee_id,
             sw.work_state,
             sw.city,
             sw.worked_hours,
             sw.accrual_data_id,
             #tmp_no_prev_list.rule_id
      FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sw
      JOIN   #tmp_no_prev_list ON #tmp_No_Prev_List.city = sw.city
                                  AND sw.work_state = sw.work_state
                                  AND sw.client_id = clientid
                                  AND eoremployeeid = sw.eor_employee_id
      WHERE  NOT EXISTS (SELECT 1
                         FROM   #tmp_new_employee_work_hours nsw
                         WHERE  nsw.accrual_data_id = sw.accrual_data_id);
||||||| parent of 16b1677131... revert 3714
      INSERT INTO #tmp_new_employee_work_hours
      SELECT sw.client_id,
             sw.eor_employee_id,
             sw.work_state,
             sw.city,
             sw.worked_hours,
             sw.accrual_data_id,
             rule_id
      FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sw
      JOIN   #tmp_no_prev_list ON #tmp_No_Prev_List.city = sw.city
                                  AND sw.work_state = sw.work_state
                                  AND sw.client_id = clientid
                                  AND eoremployeeid = sw.eor_employee_id
      WHERE  NOT EXISTS (SELECT 1
                         FROM   #tmp_new_employee_work_hours nsw
                         WHERE  nsw.accrual_data_id = sw.accrual_data_id);
=======
	INSERT INTO #tmp_new_employee_work_hours
				SELECT sw.Client_Id ,
					   sw.Eor_Employee_Id ,
					   sw.Work_State ,
					   sw.City ,
					   sw.Worked_Hours ,
					   sw.Accrual_Data_Id ,
					   Rule_Id
				FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sw
					   JOIN #tmp_no_prev_list ON #tmp_no_prev_list.city = sw.City
												 AND sw.Work_State = sw.Work_State
												 AND sw.Client_Id = clientId
												 AND eorEmployeeId = sw.Eor_Employee_Id
				WHERE  NOT EXISTS (   SELECT 1
									  FROM   #tmp_new_employee_work_hours nsw
									  WHERE  nsw.Accrual_Data_Id = sw.Accrual_Data_Id
								  );
>>>>>>> 16b1677131... revert 3714
||||||| parent of f751487e55... 3714 updated changes
	INSERT INTO #tmp_new_employee_work_hours
				SELECT sw.Client_Id ,
					   sw.Eor_Employee_Id ,
					   sw.Work_State ,
					   sw.City ,
					   sw.Worked_Hours ,
					   sw.Accrual_Data_Id ,
					   Rule_Id
				FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sw
					   JOIN #tmp_no_prev_list ON #tmp_no_prev_list.city = sw.City
												 AND sw.Work_State = sw.Work_State
												 AND sw.Client_Id = clientId
												 AND eorEmployeeId = sw.Eor_Employee_Id
				WHERE  NOT EXISTS (   SELECT 1
									  FROM   #tmp_new_employee_work_hours nsw
									  WHERE  nsw.Accrual_Data_Id = sw.Accrual_Data_Id
								  );
=======
      INSERT INTO #tmp_new_employee_work_hours
      SELECT sw.client_id,
             sw.eor_employee_id,
             sw.work_state,
             sw.city,
             sw.worked_hours,
             sw.accrual_data_id,
             rule_id
      FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sw
      JOIN   #tmp_no_prev_list ON #tmp_No_Prev_List.city = sw.city
                                  AND sw.work_state = sw.work_state
                                  AND sw.client_id = clientid
                                  AND eoremployeeid = sw.eor_employee_id
      WHERE  NOT EXISTS (SELECT 1
                         FROM   #tmp_new_employee_work_hours nsw
                         WHERE  nsw.accrual_data_id = sw.accrual_data_id);
>>>>>>> f751487e55... 3714 updated changes

<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
	DELETE FROM #tmp_prev_hours
	WHERE EXISTS (   SELECT 1
					 FROM   #tmp_new_employee_work_hours new
					 WHERE  new.Eor_Employee_Id = #tmp_prev_hours.Eor_Employee_Id
							AND new.Client_Id = #tmp_prev_hours.Client_Id
							AND new.Rule_Id = #tmp_prev_hours.Rule_Id
				 );
	INSERT INTO #tmp_prev_hours
				SELECT   Client_Id ,
						 Rule_Id ,
						 Eor_Employee_Id ,
						 SUM(Worked_Hours) AS Worked_Hours
				FROM     #tmp_new_employee_work_hours
				GROUP BY Client_Id ,
						 Rule_Id ,
						 Eor_Employee_Id;
		
||||||| parent of 7bdd599a7c... re #3714 #3711 Reverted Changes
      SELECT *,
             ROW_NUMBER()
               OVER (
                 ORDER BY a.eoremployeeid, a.clientid ) AS rowNumber
      INTO   #tmp_int_data
      FROM   (SELECT     DISTINCT
                         t1.client_id clientId,
                         t1.eor_employee_id AS eorEmployeeId,
                         t1.work_state AS workState,
                         CASE
                           WHEN ISNULL(t2.city, '') = ''
                                AND t1.city IS NOT NULL THEN
                             t1.city
                           WHEN t2.city IS NOT NULL THEN
                             t2.city
                           ELSE
                             t1.city
                         END AS city,
                         CONVERT(DECIMAL(18, 6), t1.worked_hours) AS workedHours,
                         CONVERT(DECIMAL(18, 6), t1.total_worked_hours) AS empTotalWorkedHrs,
                         CONVERT(DECIMAL(18, 6), t1.sick_time_applied_hours) AS sickTimeAppliedHours,
                         t1.last_worked_date AS lastWorkedDate,
                         t1.first_worked_date AS firstWorkedDate,
                         t1.last_paid_date AS lastPaidDate,
                         t1.hire_date AS hireDate,
                         t1.rehire_date AS rehireDate,
                         t1.client_employee_count AS clientEmployeeCount,
                         (t1.employee_work_days
                          + ISNULL(t2.num_worked_days, 0)) AS employeeWorkDays,
                         t2.employee_accrual_id employeeAccrualId,
                         t2.last_worked_date AS previousWorkedDate,
                         CASE
                           WHEN t1.work_state IS NOT NULL
                                AND ISNULL(t2.city, '') = ISNULL(t1.city, '') THEN
                             COALESCE(t2.total_worked_hours, 0)
                           ELSE
                             0
                         END AS totalWorkedHours,
                         COALESCE(t2.total_sick_time_availble, 0) AS totalSickTimeAvailable,
                         COALESCE(t2.total_sick_time_taken, 0) AS totalSickTimeTaken,
                         COALESCE(t2.prev_year_sick_time_available, 0) AS prevYearSickTimeAvailable,
                         COALESCE(t2.partial_hours, 0) AS partialHours,
                         COALESCE(t4.max_accrual_per_year, t3.max_accrual_per_year, 0) AS max_accrual_per_year,
                         t1.processed_week_number AS Processed_Week_Number,
                         t1.employee_work_days AS currentWorkDays
              FROM       CapsPay.Sick_Time_Accrual_Caps_Weekly_Data t1
              INNER JOIN CapsPay.Sick_Time_Accrual_Rule srle ON t1.work_state = srle.state
                                                                AND COALESCE(t1.city, '') = COALESCE(srle.city, '')
                                                                AND srle.is_deleted = 0
                                                                AND srle.is_active = 1
              LEFT JOIN  CapsPay.Client_Sick_Time_Accrual_Rule t3 ON t1.client_id = t3.client_id
                                                                     AND srle.rule_id = t3.sick_time_rule_id
                                                                     AND t3.is_deleted = 0
                                                                     AND t3.is_active = 1
              LEFT JOIN  CapsPay.Client_Employee_Sick_Time_Accrual t4 ON t4.client_id = t1.client_id
                                                                         AND t4.eor_employee_id = t1.eor_employee_id
                                                                         AND srle.rule_id = t4.sick_time_rule_id
                                                                         AND t4.is_apply_sick_time = 1
                                                                         AND t4.is_deleted = 0
              LEFT JOIN  CapsPay.Sick_Time_Accrual_Processed_Data t2 ON t1.client_id = t2.client_id
                                                                        AND t2.is_deleted = 0
                                                                        AND t1.eor_employee_id = t2.eor_employee_id
                                                                        AND t1.work_state = t2.work_state
                                                                        AND COALESCE(t1.city, '') = COALESCE(t2.city, '')
                                                                        AND t2.last_run_date = (SELECT MAX(t4.last_run_date)
                                                                                                FROM   CapsPay.Sick_Time_Accrual_Processed_Data t4
                                                                                                WHERE  t4.client_id = t2.client_id
                                                                                                       AND t4.eor_employee_id = t2.eor_employee_id
                                                                                                       AND t4.work_state = t2.work_state
                                                                                                       AND COALESCE(t4.city, '') = COALESCE(t2.city, '')
                                                                                                       AND t4.is_deleted = 0)
              WHERE      t1.is_processed = 0
                         AND t1.is_deleted = 0
                         AND YEAR(t1.last_worked_date) = (SELECT CASE
                                                                   WHEN iteration = 1
                                                                        AND prev_data = 1 THEN
                                                                     preyear
                                                                   ELSE
                                                                     curyear
                                                                 END
                                                          FROM   #tmpyear)) AS a;
=======
||||||| parent of f751487e55... 3714 updated changes
	DELETE FROM #tmp_prev_hours
	WHERE EXISTS (   SELECT 1
					 FROM   #tmp_new_employee_work_hours new
					 WHERE  new.Eor_Employee_Id = #tmp_prev_hours.Eor_Employee_Id
							AND new.Client_Id = #tmp_prev_hours.Client_Id
							AND new.Rule_Id = #tmp_prev_hours.Rule_Id
				 );
	INSERT INTO #tmp_prev_hours
				SELECT   Client_Id ,
						 Rule_Id ,
						 Eor_Employee_Id ,
						 SUM(Worked_Hours) AS Worked_Hours
				FROM     #tmp_new_employee_work_hours
				GROUP BY Client_Id ,
						 Rule_Id ,
						 Eor_Employee_Id;
		

      SET @V_Week_number = (SELECT MIN(processed_week_number)
                            FROM   #tmp_int_data);

      IF OBJECT_ID('tempdb..#tmp_sick_data') IS NOT NULL
        TRUNCATE TABLE #tmp_sick_data;

      SELECT eoremployeeid,
             clientid,
             workstate,
             city,
             MAX(totalsicktimetaken) AS totalSickTimeTaken,
             SUM(CONVERT(DECIMAL(18, 6), workedhours)) AS workedHours,
             SUM(CONVERT(DECIMAL(18, 6), emptotalworkedhrs)) AS empTotalWorkedHrs,
             SUM(CONVERT(DECIMAL(18, 6), sicktimeappliedhours)) AS sickTimeAppliedHours,
             MAX(Total_Worked_Days) AS employeeWorkDays,
             MAX(CONVERT(DECIMAL(18, 6), totalworkedhours)) AS totalWorkedHours,
             MAX(CONVERT(DECIMAL(18, 6), totalsicktimeavailable)) AS totalSickTimeAvailable,
             MAX(CONVERT(DECIMAL(18, 6), prevyearsicktimeavailable)) AS prevYearSickTimeAvailable,
             SUM(currentworkdays) AS currentWorkDays,
             MAX(rownumber) AS rowNumber,
             MIN(firstworkeddate) AS firstWorkedDate
      INTO   #tmp_sick_data
      FROM   #tmp_int_data
      GROUP  BY
        eoremployeeid,
        clientid,
        workstate,
        city;

		UPDATE pws SET pws.firstWorkedDate=fempwd.Work_Start_Date
		FROM #first_work_date_empwd fempwd
		JOIN #tmp_sick_data pws ON fempwd.client_id=pws.clientid AND fempwd.eor_employee_id=pws.eoremployeeid AND fempwd.Work_State=pws.workstate AND fempwd.city=pws.city
		WHERE pws.firstWorkedDate!=fempwd.Work_Start_Date

      IF OBJECT_ID('tempdb..#tmp_emp_weekly_work_details') IS NOT NULL
        TRUNCATE TABLE #tmp_emp_weekly_work_details;

      SELECT t1.clientid,
             t1.eoremployeeid,
             t1.workstate,
             t1.city,
             CONVERT(DECIMAL(18, 6), t2.workedhours) AS workedHours,
             CONVERT(DECIMAL(18, 6), t2.emptotalworkedhrs) AS empTotalWorkedHrs,
             CONVERT(DECIMAL(18, 6), t2.sicktimeappliedhours) AS sickTimeAppliedHours,
             t1.lastworkeddate,
             t2.firstworkeddate,
             t1.lastpaiddate,
             t1.hiredate,
             t1.rehiredate,
             t1.clientemployeecount,
             t2.employeeworkdays,
             t1.employeeaccrualid,
             t1.previousworkeddate,
             CONVERT(DECIMAL(18, 6), t2.totalworkedhours) AS totalWorkedHours,
             CONVERT(DECIMAL(18, 6), t2.totalsicktimeavailable) AS totalSickTimeAvailable,
             CONVERT(DECIMAL(18, 6), t2.totalsicktimetaken) AS totalSickTimeTaken,
             CONVERT(DECIMAL(18, 6), t2.prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
             CONVERT(DECIMAL(18, 6), t1.partialhours) AS partialHours,
             t1.clientmax_accrual_per_year,
             t1.processed_week_number,
             t2.currentworkdays,
             t1.rownumber
      INTO   #tmp_emp_weekly_work_details
      FROM   #tmp_int_data t1
      JOIN   #tmp_sick_data t2 ON t2.rownumber = t1.rownumber
                                  AND t2.eoremployeeid = t1.eoremployeeid
                                  AND t2.clientid = t1.clientid
                                  AND t2.workstate = t1.workstate
                                  AND t2.city = t1.city;

      UPDATE Empwd
      SET    empwd.lastworkeddate = a.lastworkeddate
      FROM   (SELECT intdata.clientid,
                     intdata.eoremployeeid,
                     intdata.workstate,
                     intdata.city,
                     MAX(intdata.lastworkeddate) AS lastWorkedDate
              FROM   #tmp_int_data intdata
              GROUP  BY
               intdata.clientid,
               intdata.eoremployeeid,
               intdata.workstate,
               intdata.city) AS a
             JOIN #tmp_emp_weekly_work_details empwd ON empwd.clientid = a.clientid
                                                        AND empwd.eoremployeeid = a.eoremployeeid
                                                        AND empwd.workstate = a.workstate
                                                        AND empwd.city = a.city
      WHERE  Empwd.lastworkeddate != a.lastworkeddate

      IF OBJECT_ID('tempdb..#tmp_sick_time_details') IS NOT NULL
        DROP TABLE #tmp_sick_time_details;

      SELECT /*CONVERT(DECIMAL(18,6),empDetail.totalWorkedHours) +*/ CONVERT(DECIMAL(18, 6), empDetail.workedhours) AS workedhours,
                                                                     CONVERT(DECIMAL(18, 6), empDetail.partialhours) AS partialHours,
                                                                     sick.accrual_rate,
                                                                     sick.accrual_min_hours,
                                                                     CONVERT(DECIMAL(18, 6), empDetail.totalsicktimeavailable) AS totalSickTimeAvailable,
                                                                     CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
                                                                     empDetail.clientmax_accrual_per_year,
                                                                     ISNULL(warncap.max_accrual_per_year,sick.max_accrual_per_year) AS max_accrual_per_year,
                                                                     sick.rule_id,
                                                                     empDetail.eoremployeeid,
                                                                     empDetail.clientid,
                                                                     empDetail.workstate,
                                                                     sick.city,
                                                                     CONVERT(DECIMAL(18, 6), empDetail.emptotalworkedhrs) AS empTotalWorkedHrs,
                                                                     empDetail.currentworkdays AS currentWorkDays
      INTO   #tmp_sick_time_details
      FROM   #tmp_sick_accrual_rule sick
      JOIN   #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
	  LEFT JOIN #tmp_client_cap warncap ON empDetail.clientId=warncap.client_id AND empDetail.workState=warncap.work_state AND empDetail.city=warncap.city
      WHERE  empDetail.workstate = sick.state
             AND empDetail.city = sick.city
             AND sick.is_deleted = 0
             AND sick.is_active = 1
             AND sick.effective_date <= GETDATE();

      SELECT (CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) / CONVERT(DECIMAL(18, 6), IIF(MAX(ISNULL(warncap.accrual_min_hours,t1.accrual_min_hours)) = 0, 1, MAX(ISNULL(warncap.accrual_min_hours,t1.accrual_min_hours))))) * CONVERT(DECIMAL(18, 6), MAX(t1.accrual_rate))
             AS
             Calculated_Sick_Time,
             CONVERT(DECIMAL(18, 6), MAX(t1.totalsicktimeavailable))
             + CONVERT(DECIMAL(18, 6), MAX(t1.prevyearsicktimeavailable)) AS Current_Total,
             IIF(t1.clientmax_accrual_per_year > 0, t1.clientmax_accrual_per_year, t1.max_accrual_per_year) AS max_accrual_per_year,
             t1.rule_id,
             t1.eoremployeeid,
             CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) AS workedhours,
             t1.clientid,
             t1.workstate,
             t1.city,
             CONVERT(DECIMAL(18, 6), SUM(t1.emptotalworkedhrs)) AS empTotalWorkedHrs,
             MAX(t1.currentworkdays) AS currentWorkDays
      INTO   #tmp_variables
      FROM   #tmp_sick_time_details t1
	  LEFT JOIN #tmp_client_cap warncap ON t1.workState=warncap.work_state AND t1.city=warncap.city AND t1.clientId=warncap.client_id
      GROUP  BY
        t1.eoremployeeid,
        t1.clientid,
        t1.clientmax_accrual_per_year,
        t1.rule_id,
        t1.max_accrual_per_year,
        t1.workstate,
        t1.city;

=======
      DELETE FROM #tmp_prev_hours
      WHERE  EXISTS (SELECT 1
                     FROM   #tmp_new_employee_work_hours new
                     WHERE  new.eor_employee_id = #tmp_Prev_Hours.eor_employee_id
                            AND new.client_id = #tmp_Prev_Hours.client_id
                            AND new.rule_id = #tmp_Prev_Hours.rule_id);

      INSERT INTO #tmp_prev_hours
      SELECT client_id,
             rule_id,
             eor_employee_id,
             SUM(worked_hours) AS Worked_Hours
      FROM   #tmp_new_employee_work_hours
      GROUP  BY
        client_id,
        rule_id,
        eor_employee_id;

      SET @V_Week_number = (SELECT MIN(processed_week_number)
                            FROM   #tmp_int_data);

      IF OBJECT_ID('tempdb..#tmp_sick_data') IS NOT NULL
        TRUNCATE TABLE #tmp_sick_data;

      SELECT eoremployeeid,
             clientid,
             workstate,
             city,
             MAX(totalsicktimetaken) AS totalSickTimeTaken,
             SUM(CONVERT(DECIMAL(18, 6), workedhours)) AS workedHours,
             SUM(CONVERT(DECIMAL(18, 6), emptotalworkedhrs)) AS empTotalWorkedHrs,
             SUM(CONVERT(DECIMAL(18, 6), sicktimeappliedhours)) AS sickTimeAppliedHours,
             MAX(total_worked_days) AS employeeWorkDays,
             MAX(CONVERT(DECIMAL(18, 6), totalworkedhours)) AS totalWorkedHours,
             MAX(CONVERT(DECIMAL(18, 6), totalsicktimeavailable)) AS totalSickTimeAvailable,
             MAX(CONVERT(DECIMAL(18, 6), prevyearsicktimeavailable)) AS prevYearSickTimeAvailable,
             SUM(currentworkdays) AS currentWorkDays,
             MAX(rownumber) AS rowNumber,
             MIN(firstworkeddate) AS firstWorkedDate
      INTO   #tmp_sick_data
      FROM   #tmp_int_data
      GROUP  BY
        eoremployeeid,
        clientid,
        workstate,
        city;

      UPDATE Pws
      SET    pws.firstworkeddate = fempwd.work_start_date
      FROM   #first_work_date_empwd fempwd
             JOIN #tmp_sick_data pws ON fempwd.client_id = pws.clientid
                                        AND fempwd.eor_employee_id = pws.eoremployeeid
                                        AND fempwd.work_state = pws.workstate
                                        AND fempwd.city = pws.city
      WHERE  Pws.firstworkeddate != fempwd.work_start_date

      IF OBJECT_ID('tempdb..#tmp_emp_weekly_work_details') IS NOT NULL
        TRUNCATE TABLE #tmp_emp_weekly_work_details;

      SELECT t1.clientid,
             t1.eoremployeeid,
             t1.workstate,
             t1.city,
             CONVERT(DECIMAL(18, 6), t2.workedhours) AS workedHours,
             CONVERT(DECIMAL(18, 6), t2.emptotalworkedhrs) AS empTotalWorkedHrs,
             CONVERT(DECIMAL(18, 6), t2.sicktimeappliedhours) AS sickTimeAppliedHours,
             t1.lastworkeddate,
             t2.firstworkeddate,
             t1.lastpaiddate,
             t1.hiredate,
             t1.rehiredate,
             t1.clientemployeecount,
             t2.employeeworkdays,
             t1.employeeaccrualid,
             t1.previousworkeddate,
             CONVERT(DECIMAL(18, 6), t2.totalworkedhours) AS totalWorkedHours,
             CONVERT(DECIMAL(18, 6), t2.totalsicktimeavailable) AS totalSickTimeAvailable,
             CONVERT(DECIMAL(18, 6), t2.totalsicktimetaken) AS totalSickTimeTaken,
             CONVERT(DECIMAL(18, 6), t2.prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
             CONVERT(DECIMAL(18, 6), t1.partialhours) AS partialHours,
             -- t1.clientmax_accrual_per_year,
             t1.processed_week_number,
             t2.currentworkdays,
             t1.rownumber
      INTO   #tmp_emp_weekly_work_details
      FROM   #tmp_int_data t1
      JOIN   #tmp_sick_data t2 ON t2.rownumber = t1.rownumber
                                  AND t2.eoremployeeid = t1.eoremployeeid
                                  AND t2.clientid = t1.clientid
                                  AND t2.workstate = t1.workstate
                                  AND t2.city = t1.city;

      UPDATE Empwd
      SET    empwd.lastworkeddate = a.lastworkeddate
      FROM   (SELECT intdata.clientid,
                     intdata.eoremployeeid,
                     intdata.workstate,
                     intdata.city,
                     MAX(intdata.lastworkeddate) AS lastWorkedDate
              FROM   #tmp_int_data intdata
              GROUP  BY
               intdata.clientid,
               intdata.eoremployeeid,
               intdata.workstate,
               intdata.city) AS a
             JOIN #tmp_emp_weekly_work_details empwd ON empwd.clientid = a.clientid
                                                        AND empwd.eoremployeeid = a.eoremployeeid
                                                        AND empwd.workstate = a.workstate
                                                        AND empwd.city = a.city
      WHERE  Empwd.lastworkeddate != a.lastworkeddate

      IF OBJECT_ID('tempdb..#tmp_sick_time_details') IS NOT NULL
        DROP TABLE #tmp_sick_time_details;

      SELECT    /*CONVERT(DECIMAL(18,6),empDetail.totalWorkedHours) +*/ CONVERT(DECIMAL(18, 6), empDetail.workedhours) AS workedhours,
                                                                        CONVERT(DECIMAL(18, 6), empDetail.partialhours) AS partialHours,
                                                                        sick.accrual_rate,
                                                                        sick.accrual_min_hours,
                                                                        CONVERT(DECIMAL(18, 6), empDetail.totalsicktimeavailable) AS totalSickTimeAvailable,
                                                                        CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
                                                                        -- sick.clientmax_accrual_per_year,
                                                                        ISNULL(warncap.max_accrual_per_year, sick.max_accrual_per_year) AS max_accrual_per_year,
                                                                        sick.rule_id,
                                                                        empDetail.eoremployeeid,
                                                                        empDetail.clientid,
                                                                        empDetail.workstate,
                                                                        sick.city,
                                                                        CONVERT(DECIMAL(18, 6), empDetail.emptotalworkedhrs) AS empTotalWorkedHrs,
                                                                        empDetail.currentworkdays AS currentWorkDays
      INTO      #tmp_sick_time_details
      FROM      #tmp_sick_accrual_rule sick
      JOIN      #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
      LEFT JOIN #tmp_client_cap warncap ON empDetail.clientid = warncap.client_id
                                           AND empDetail.workstate = warncap.work_state
                                           AND empDetail.city = warncap.city
      WHERE     empDetail.workstate = sick.state
                AND empDetail.city = sick.city
                AND sick.is_deleted = 0
                AND sick.is_active = 1
                AND sick.effective_date <= GETDATE()
                AND (empDetail.clientid = sick.clientid
                      OR sick.clientid = 0)
                AND (empDetail.eoremployeeid = sick.eoremployeeid
                      OR sick.eoremployeeid = 0);

      SELECT    (CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) / CONVERT(DECIMAL(18, 6), IIF(MAX(ISNULL(warncap.accrual_min_hours, t1.accrual_min_hours)) = 0, 1, MAX(
                                                                                                  ISNULL(warncap.accrual_min_hours, t1.accrual_min_hours))))) *
                CONVERT(DECIMAL(18, 6), MAX(t1.accrual_rate))
                AS
                Calculated_Sick_Time,
                CONVERT(DECIMAL(18, 6), MAX(t1.totalsicktimeavailable))
                + CONVERT(DECIMAL(18, 6), MAX(t1.prevyearsicktimeavailable)) AS Current_Total,
                t1.rule_id,
                t1.eoremployeeid,
                CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) AS workedhours,
                t1.clientid,
                t1.workstate,
                t1.city,
                CONVERT(DECIMAL(18, 6), SUM(t1.emptotalworkedhrs)) AS empTotalWorkedHrs,
                MAX(t1.currentworkdays) AS currentWorkDays
      INTO      #tmp_variables
      FROM      #tmp_sick_time_details t1
      LEFT JOIN #tmp_client_cap warncap ON t1.workstate = warncap.work_state
                                           AND t1.city = warncap.city
                                           AND t1.clientid = warncap.client_id
      GROUP     BY
        t1.eoremployeeid,
        t1.clientid,
        -- t1.clientmax_accrual_per_year,
        t1.rule_id,
        t1.max_accrual_per_year,
        t1.workstate,
        t1.city;

>>>>>>> f751487e55... 3714 updated changes
      SELECT    DISTINCT
                t1.client_id clientId,
                t1.eor_employee_id AS eorEmployeeId,
                t1.work_state AS workState,
                CASE
                  WHEN ISNULL(t2.city, '') = ''
                       AND t1.city IS NOT NULL THEN
                    t1.city
                  WHEN t2.city IS NOT NULL THEN
                    t2.city
                  ELSE
                    t1.city
                END AS city,
                CONVERT(DECIMAL(18, 6), t1.worked_hours) AS workedHours,
                CONVERT(DECIMAL(18, 6), t1.total_worked_hours) AS empTotalWorkedHrs,
                CONVERT(DECIMAL(18, 6), t1.sick_time_applied_hours) AS sickTimeAppliedHours,
                t1.last_worked_date AS lastWorkedDate,
                t1.first_worked_date AS firstWorkedDate,
                t1.last_paid_date AS lastPaidDate,
                t1.hire_date AS hireDate,
                t1.rehire_date AS rehireDate,
                t1.client_employee_count AS clientEmployeeCount,
                (t1.employee_work_days
                 + ISNULL(t2.num_worked_days, 0)) AS employeeWorkDays,
                t2.employee_accrual_id employeeAccrualId,
                t2.last_worked_date AS previousWorkedDate,
                CASE
                  WHEN t1.work_state IS NOT NULL
                       AND ISNULL(t2.city, '') = ISNULL(t1.city, '') THEN
                    COALESCE(t2.total_worked_hours, 0)
                  ELSE
                    0
                END AS totalWorkedHours,
                COALESCE(t2.total_sick_time_availble, 0) AS totalSickTimeAvailable,
                COALESCE(t2.total_sick_time_taken, 0) AS totalSickTimeTaken,
                COALESCE(t2.prev_year_sick_time_available, 0) AS prevYearSickTimeAvailable,
                COALESCE(t2.partial_hours, 0) AS partialHours,
                COALESCE(t4.max_accrual_per_year, t3.max_accrual_per_year, 0) AS clientmax_accrual_per_year,
                t1.processed_week_number AS Processed_Week_Number,
                t1.employee_work_days AS currentWorkDays,
                ROW_NUMBER()
                  OVER (
                    ORDER BY t1.eor_employee_id, t1.client_id ) AS rowNumber
      INTO      #tmp_int_data
      FROM      CapsPay.Sick_Time_Accrual_Caps_Weekly_Data t1
      LEFT JOIN CapsPay.Client_Sick_Time_Accrual_Rule t3 ON t1.client_id = t3.client_id
                                                            AND t3.is_deleted = 0
      LEFT JOIN CapsPay.Client_Employee_Sick_Time_Accrual t4 ON t4.client_id = t1.client_id
                                                                AND t4.eor_employee_id = t1.eor_employee_id
      LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data t2 ON t1.client_id = t2.client_id
                                                               AND t2.is_deleted = 0
                                                               AND t1.eor_employee_id = t2.eor_employee_id
                                                               AND t1.work_state = t2.work_state
                                                               AND COALESCE(t1.city, '') = COALESCE(t2.city, '')
                                                               AND t2.last_run_date = (SELECT MAX(t4.last_run_date)
                                                                                       FROM   CapsPay.Sick_Time_Accrual_Processed_Data t4
                                                                                       WHERE  t4.client_id = t2.client_id
                                                                                              AND t4.eor_employee_id = t2.eor_employee_id
                                                                                              AND t4.work_state = t2.work_state
                                                                                              AND COALESCE(t4.city, '') = COALESCE(t2.city, '')
                                                                                              AND t4.is_deleted = 0)
      WHERE     t1.is_processed = 0
                AND t1.is_deleted = 0
                AND YEAR(t1.last_worked_date) = (SELECT CASE
                                                          WHEN iteration = 1
                                                               AND prev_data = 1 THEN
                                                            preyear
                                                          ELSE
                                                            curyear
                                                        END
                                                 FROM   #tmpyear)
      ORDER     BY
        t1.eor_employee_id;
>>>>>>> 7bdd599a7c... re #3714 #3711 Reverted Changes
||||||| parent of 74fb353597... re #3714 #3711 Reverted Changes
      SELECT *,
             ROW_NUMBER()
               OVER (
                 ORDER BY a.eoremployeeid, a.clientid ) AS rowNumber
      INTO   #tmp_int_data
      FROM   (SELECT     DISTINCT
                         t1.client_id clientId,
                         t1.eor_employee_id AS eorEmployeeId,
                         t1.work_state AS workState,
                         CASE
                           WHEN ISNULL(t2.city, '') = ''
                                AND t1.city IS NOT NULL THEN
                             t1.city
                           WHEN t2.city IS NOT NULL THEN
                             t2.city
                           ELSE
                             t1.city
                         END AS city,
                         CONVERT(DECIMAL(18, 6), t1.worked_hours) AS workedHours,
                         CONVERT(DECIMAL(18, 6), t1.total_worked_hours) AS empTotalWorkedHrs,
                         CONVERT(DECIMAL(18, 6), t1.sick_time_applied_hours) AS sickTimeAppliedHours,
                         t1.last_worked_date AS lastWorkedDate,
                         t1.first_worked_date AS firstWorkedDate,
                         t1.last_paid_date AS lastPaidDate,
                         t1.hire_date AS hireDate,
                         t1.rehire_date AS rehireDate,
                         t1.client_employee_count AS clientEmployeeCount,
                         (t1.employee_work_days
                          + ISNULL(t2.num_worked_days, 0)) AS employeeWorkDays,
                         t2.employee_accrual_id employeeAccrualId,
                         t2.last_worked_date AS previousWorkedDate,
                         CASE
                           WHEN t1.work_state IS NOT NULL
                                AND ISNULL(t2.city, '') = ISNULL(t1.city, '') THEN
                             COALESCE(t2.total_worked_hours, 0)
                           ELSE
                             0
                         END AS totalWorkedHours,
                         COALESCE(t2.total_sick_time_availble, 0) AS totalSickTimeAvailable,
                         COALESCE(t2.total_sick_time_taken, 0) AS totalSickTimeTaken,
                         COALESCE(t2.prev_year_sick_time_available, 0) AS prevYearSickTimeAvailable,
                         COALESCE(t2.partial_hours, 0) AS partialHours,
                         COALESCE(t4.max_accrual_per_year, t3.max_accrual_per_year, 0) AS max_accrual_per_year,
                         t1.processed_week_number AS Processed_Week_Number,
                         t1.employee_work_days AS currentWorkDays
              FROM       CapsPay.Sick_Time_Accrual_Caps_Weekly_Data t1
              INNER JOIN CapsPay.Sick_Time_Accrual_Rule srle ON t1.work_state = srle.state
                                                                AND COALESCE(t1.city, '') = COALESCE(srle.city, '')
                                                                AND srle.is_deleted = 0
                                                                AND srle.is_active = 1
              LEFT JOIN  CapsPay.Client_Sick_Time_Accrual_Rule t3 ON t1.client_id = t3.client_id
                                                                     AND srle.rule_id = t3.sick_time_rule_id
                                                                     AND t3.is_deleted = 0
                                                                     AND t3.is_active = 1
              LEFT JOIN  CapsPay.Client_Employee_Sick_Time_Accrual t4 ON t4.client_id = t1.client_id
                                                                         AND t4.eor_employee_id = t1.eor_employee_id
                                                                         AND srle.rule_id = t4.sick_time_rule_id
                                                                         AND t4.is_apply_sick_time = 1
                                                                         AND t4.is_deleted = 0
              LEFT JOIN  CapsPay.Sick_Time_Accrual_Processed_Data t2 ON t1.client_id = t2.client_id
                                                                        AND t2.is_deleted = 0
                                                                        AND t1.eor_employee_id = t2.eor_employee_id
                                                                        AND t1.work_state = t2.work_state
                                                                        AND COALESCE(t1.city, '') = COALESCE(t2.city, '')
                                                                        AND t2.last_run_date = (SELECT MAX(t4.last_run_date)
                                                                                                FROM   CapsPay.Sick_Time_Accrual_Processed_Data t4
                                                                                                WHERE  t4.client_id = t2.client_id
                                                                                                       AND t4.eor_employee_id = t2.eor_employee_id
                                                                                                       AND t4.work_state = t2.work_state
                                                                                                       AND COALESCE(t4.city, '') = COALESCE(t2.city, '')
                                                                                                       AND t4.is_deleted = 0)
              WHERE      t1.is_processed = 0
                         AND t1.is_deleted = 0
                         AND YEAR(t1.last_worked_date) = (SELECT CASE
                                                                   WHEN iteration = 1
                                                                        AND prev_data = 1 THEN
                                                                     preyear
                                                                   ELSE
                                                                     curyear
                                                                 END
                                                          FROM   #tmpyear)) AS a;
=======
      SELECT    DISTINCT
                t1.client_id clientId,
                t1.eor_employee_id AS eorEmployeeId,
                t1.work_state AS workState,
                CASE
                  WHEN ISNULL(t2.city, '') = ''
                       AND t1.city IS NOT NULL THEN
                    t1.city
                  WHEN t2.city IS NOT NULL THEN
                    t2.city
                  ELSE
                    t1.city
                END AS city,
                CONVERT(DECIMAL(18, 6), t1.worked_hours) AS workedHours,
                CONVERT(DECIMAL(18, 6), t1.total_worked_hours) AS empTotalWorkedHrs,
                CONVERT(DECIMAL(18, 6), t1.sick_time_applied_hours) AS sickTimeAppliedHours,
                t1.last_worked_date AS lastWorkedDate,
                t1.first_worked_date AS firstWorkedDate,
                t1.last_paid_date AS lastPaidDate,
                t1.hire_date AS hireDate,
                t1.rehire_date AS rehireDate,
                t1.client_employee_count AS clientEmployeeCount,
                (t1.employee_work_days
                 + ISNULL(t2.num_worked_days, 0)) AS employeeWorkDays,
                t2.employee_accrual_id employeeAccrualId,
                t2.last_worked_date AS previousWorkedDate,
                CASE
                  WHEN t1.work_state IS NOT NULL
                       AND ISNULL(t2.city, '') = ISNULL(t1.city, '') THEN
                    COALESCE(t2.total_worked_hours, 0)
                  ELSE
                    0
                END AS totalWorkedHours,
                COALESCE(t2.total_sick_time_availble, 0) AS totalSickTimeAvailable,
                COALESCE(t2.total_sick_time_taken, 0) AS totalSickTimeTaken,
                COALESCE(t2.prev_year_sick_time_available, 0) AS prevYearSickTimeAvailable,
                COALESCE(t2.partial_hours, 0) AS partialHours,
                COALESCE(t4.max_accrual_per_year, t3.max_accrual_per_year, 0) AS clientmax_accrual_per_year,
                t1.processed_week_number AS Processed_Week_Number,
                t1.employee_work_days AS currentWorkDays,
                ROW_NUMBER()
                  OVER (
                    ORDER BY t1.eor_employee_id, t1.client_id ) AS rowNumber
      INTO      #tmp_int_data
      FROM      CapsPay.Sick_Time_Accrual_Caps_Weekly_Data t1
      LEFT JOIN CapsPay.Client_Sick_Time_Accrual_Rule t3 ON t1.client_id = t3.client_id
                                                            AND t3.is_deleted = 0
      LEFT JOIN CapsPay.Client_Employee_Sick_Time_Accrual t4 ON t4.client_id = t1.client_id
                                                                AND t4.eor_employee_id = t1.eor_employee_id
      LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data t2 ON t1.client_id = t2.client_id
                                                               AND t2.is_deleted = 0
                                                               AND t1.eor_employee_id = t2.eor_employee_id
                                                               AND t1.work_state = t2.work_state
                                                               AND COALESCE(t1.city, '') = COALESCE(t2.city, '')
                                                               AND t2.last_run_date = (SELECT MAX(t4.last_run_date)
                                                                                       FROM   CapsPay.Sick_Time_Accrual_Processed_Data t4
                                                                                       WHERE  t4.client_id = t2.client_id
                                                                                              AND t4.eor_employee_id = t2.eor_employee_id
                                                                                              AND t4.work_state = t2.work_state
                                                                                              AND COALESCE(t4.city, '') = COALESCE(t2.city, '')
                                                                                              AND t4.is_deleted = 0)
      WHERE     t1.is_processed = 0
                AND t1.is_deleted = 0
                AND YEAR(t1.last_worked_date) = (SELECT CASE
                                                          WHEN iteration = 1
                                                               AND prev_data = 1 THEN
                                                            preyear
                                                          ELSE
                                                            curyear
                                                        END
                                                 FROM   #tmpyear)
      ORDER     BY
        t1.eor_employee_id;
>>>>>>> 74fb353597... re #3714 #3711 Reverted Changes
||||||| parent of 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time
	DELETE FROM #tmp_prev_hours
	WHERE EXISTS (   SELECT 1
					 FROM   #tmp_new_employee_work_hours new
					 WHERE  new.Eor_Employee_Id = #tmp_prev_hours.Eor_Employee_Id
							AND new.Client_Id = #tmp_prev_hours.Client_Id
							AND new.Rule_Id = #tmp_prev_hours.Rule_Id
				 );
	INSERT INTO #tmp_prev_hours
				SELECT   Client_Id ,
						 Rule_Id ,
						 Eor_Employee_Id ,
						 SUM(Worked_Hours) AS Worked_Hours
				FROM     #tmp_new_employee_work_hours
				GROUP BY Client_Id ,
						 Rule_Id ,
						 Eor_Employee_Id;
		
=======
      DELETE FROM #tmp_prev_hours
      WHERE  EXISTS (SELECT 1
                     FROM   #tmp_new_employee_work_hours new
                     WHERE  new.eor_employee_id = #tmp_Prev_Hours.eor_employee_id
                            AND new.client_id = #tmp_Prev_Hours.client_id
                            AND new.rule_id = #tmp_Prev_Hours.rule_id);

      INSERT INTO #tmp_prev_hours
      SELECT client_id,
             rule_id,
             eor_employee_id,
             SUM(worked_hours) AS Worked_Hours
      FROM   #tmp_new_employee_work_hours
	  WHERE EXISTS(SELECT 1 FROM #tmpyear WHERE prev_data=1)
      GROUP  BY
        client_id,
        rule_id,
        eor_employee_id;
>>>>>>> 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time
||||||| parent of 16b1677131... revert 3714
      DELETE FROM #tmp_prev_hours
      WHERE  EXISTS (SELECT 1
                     FROM   #tmp_new_employee_work_hours new
                     WHERE  new.eor_employee_id = #tmp_Prev_Hours.eor_employee_id
                            AND new.client_id = #tmp_Prev_Hours.client_id
                            AND new.rule_id = #tmp_Prev_Hours.rule_id);

      INSERT INTO #tmp_prev_hours
      SELECT client_id,
             rule_id,
             eor_employee_id,
             SUM(worked_hours) AS Worked_Hours
      FROM   #tmp_new_employee_work_hours
      GROUP  BY
        client_id,
        rule_id,
        eor_employee_id;
=======
	DELETE FROM #tmp_prev_hours
	WHERE EXISTS (   SELECT 1
					 FROM   #tmp_new_employee_work_hours new
					 WHERE  new.Eor_Employee_Id = #tmp_prev_hours.Eor_Employee_Id
							AND new.Client_Id = #tmp_prev_hours.Client_Id
							AND new.Rule_Id = #tmp_prev_hours.Rule_Id
				 );
	INSERT INTO #tmp_prev_hours
				SELECT   Client_Id ,
						 Rule_Id ,
						 Eor_Employee_Id ,
						 SUM(Worked_Hours) AS Worked_Hours
				FROM     #tmp_new_employee_work_hours
				GROUP BY Client_Id ,
						 Rule_Id ,
						 Eor_Employee_Id;
		
>>>>>>> 16b1677131... revert 3714

      SET @V_Week_number = (SELECT MIN(processed_week_number)
                            FROM   #tmp_int_data);

      IF OBJECT_ID('tempdb..#tmp_sick_data') IS NOT NULL
        TRUNCATE TABLE #tmp_sick_data;

      SELECT eoremployeeid,
             clientid,
             workstate,
             city,Rule_Id,Client_Sick_Time_Rule_Id,Client_Employee_Sick_Time_Accrual_Id,
             MAX(totalsicktimetaken) AS totalSickTimeTaken,
             SUM(CONVERT(DECIMAL(18, 6), workedhours)) AS workedHours,
             SUM(CONVERT(DECIMAL(18, 6), emptotalworkedhrs)) AS empTotalWorkedHrs,
             SUM(CONVERT(DECIMAL(18, 6), sicktimeappliedhours)) AS sickTimeAppliedHours,
             MAX(Total_Worked_Days) AS employeeWorkDays,
             MAX(CONVERT(DECIMAL(18, 6), totalworkedhours)) AS totalWorkedHours,
             MAX(CONVERT(DECIMAL(18, 6), totalsicktimeavailable)) AS totalSickTimeAvailable,
             MAX(CONVERT(DECIMAL(18, 6), prevyearsicktimeavailable)) AS prevYearSickTimeAvailable,
             SUM(currentworkdays) AS currentWorkDays,
             MAX(rownumber) AS rowNumber,
             MIN(firstworkeddate) AS firstWorkedDate
      INTO   #tmp_sick_data
      FROM   #tmp_int_data
      GROUP  BY
        eoremployeeid,
        clientid,
        workstate,
<<<<<<< HEAD
        city,Rule_Id,Client_Sick_Time_Rule_Id,Client_Employee_Sick_Time_Accrual_Id;
		
      UPDATE Pws
      SET    pws.firstworkeddate = fempwd.work_start_date
      FROM   #first_work_date_empwd fempwd
             JOIN #tmp_sick_data pws ON fempwd.client_id = pws.clientid
                                        AND fempwd.eor_employee_id = pws.eoremployeeid
                                        AND fempwd.work_state = pws.workstate
                                        AND fempwd.city = pws.city
      WHERE  Pws.firstworkeddate != fempwd.work_start_date
||||||| parent of 16b1677131... revert 3714
        city;

      UPDATE Pws
      SET    pws.firstworkeddate = fempwd.work_start_date
      FROM   #first_work_date_empwd fempwd
             JOIN #tmp_sick_data pws ON fempwd.client_id = pws.clientid
                                        AND fempwd.eor_employee_id = pws.eoremployeeid
                                        AND fempwd.work_state = pws.workstate
                                        AND fempwd.city = pws.city
      WHERE  Pws.firstworkeddate != fempwd.work_start_date
=======
        city;

		UPDATE pws SET pws.firstWorkedDate=fempwd.Work_Start_Date
		FROM #first_work_date_empwd fempwd
		JOIN #tmp_sick_data pws ON fempwd.client_id=pws.clientid AND fempwd.eor_employee_id=pws.eoremployeeid AND fempwd.Work_State=pws.workstate AND fempwd.city=pws.city
		WHERE pws.firstWorkedDate!=fempwd.Work_Start_Date
>>>>>>> 16b1677131... revert 3714

      IF OBJECT_ID('tempdb..#tmp_emp_weekly_work_details') IS NOT NULL
        TRUNCATE TABLE #tmp_emp_weekly_work_details;

      SELECT t1.clientid,
             t1.eoremployeeid,
             t1.workstate,
             t1.city,
             CONVERT(DECIMAL(18, 6), t2.workedhours) AS workedHours,
             CONVERT(DECIMAL(18, 6), t2.emptotalworkedhrs) AS empTotalWorkedHrs,
             CONVERT(DECIMAL(18, 6), t2.sicktimeappliedhours) AS sickTimeAppliedHours,
             t1.lastworkeddate,
             t2.firstworkeddate,
             t1.lastpaiddate,
             t1.hiredate,
             t1.rehiredate,
             t1.clientemployeecount,
             t2.employeeworkdays,
             t1.employeeaccrualid,
             t1.previousworkeddate,
             CONVERT(DECIMAL(18, 6), t2.totalworkedhours) AS totalWorkedHours,
             CONVERT(DECIMAL(18, 6), t2.totalsicktimeavailable) AS totalSickTimeAvailable,
             CONVERT(DECIMAL(18, 6), t2.totalsicktimetaken) AS totalSickTimeTaken,
             CONVERT(DECIMAL(18, 6), t2.prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
             CONVERT(DECIMAL(18, 6), t1.partialhours) AS partialHours,
             t1.clientmax_accrual_per_year,
             t1.processed_week_number,
             t2.currentworkdays,
             t1.rownumber,t2.Rule_Id,t2.Client_Sick_Time_Rule_Id,t2.Client_Employee_Sick_Time_Accrual_Id
      INTO   #tmp_emp_weekly_work_details
      FROM   #tmp_int_data t1
      JOIN   #tmp_sick_data t2 ON t2.rownumber = t1.rownumber
                                  AND t2.eoremployeeid = t1.eoremployeeid
                                  AND t2.clientid = t1.clientid
                                  AND t2.workstate = t1.workstate
                                  AND t2.city = t1.city;

      UPDATE Empwd
      SET    empwd.lastworkeddate = a.lastworkeddate
      FROM   (SELECT intdata.clientid,
                     intdata.eoremployeeid,
                     intdata.workstate,
                     intdata.city,
                     MAX(intdata.lastworkeddate) AS lastWorkedDate
              FROM   #tmp_int_data intdata
              GROUP  BY
               intdata.clientid,
               intdata.eoremployeeid,
               intdata.workstate,
               intdata.city) AS a
             JOIN #tmp_emp_weekly_work_details empwd ON empwd.clientid = a.clientid
                                                        AND empwd.eoremployeeid = a.eoremployeeid
                                                        AND empwd.workstate = a.workstate
                                                        AND empwd.city = a.city
      WHERE  Empwd.lastworkeddate != a.lastworkeddate

      IF OBJECT_ID('tempdb..#tmp_sick_time_details') IS NOT NULL
        DROP TABLE #tmp_sick_time_details;

<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
      SELECT /*CONVERT(DECIMAL(18,6),empDetail.totalWorkedHours) +*/ CONVERT(DECIMAL(18, 6), empDetail.workedhours) AS workedhours,
                                                                     CONVERT(DECIMAL(18, 6), empDetail.partialhours) AS partialHours,
                                                                     sick.accrual_rate,
                                                                     sick.accrual_min_hours,
                                                                     CONVERT(DECIMAL(18, 6), empDetail.totalsicktimeavailable) AS totalSickTimeAvailable,
                                                                     CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
                                                                     empDetail.clientmax_accrual_per_year,
                                                                     ISNULL(warncap.max_accrual_per_year,sick.max_accrual_per_year) AS max_accrual_per_year,
                                                                     sick.rule_id,
                                                                     empDetail.eoremployeeid,
                                                                     empDetail.clientid,
                                                                     empDetail.workstate,
                                                                     sick.city,
                                                                     CONVERT(DECIMAL(18, 6), empDetail.emptotalworkedhrs) AS empTotalWorkedHrs,
                                                                     empDetail.currentworkdays AS currentWorkDays
      INTO   #tmp_sick_time_details
      FROM   #tmp_sick_accrual_rule sick
      JOIN   #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
	  LEFT JOIN #tmp_client_cap warncap ON empDetail.clientId=warncap.client_id AND empDetail.workState=warncap.work_state AND empDetail.city=warncap.city
      WHERE  empDetail.workstate = sick.state
             AND empDetail.city = sick.city
             AND sick.is_deleted = 0
             AND sick.is_active = 1
             AND sick.effective_date <= GETDATE();
||||||| parent of 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time
      SELECT /*CONVERT(DECIMAL(18,6),empDetail.totalWorkedHours) +*/ CONVERT(DECIMAL(18, 6), empDetail.workedhours) AS workedhours,
                                                                     CONVERT(DECIMAL(18, 6), empDetail.partialhours) AS partialHours,
                                                                     sick.accrual_rate,
                                                                     sick.accrual_min_hours,
                                                                     CONVERT(DECIMAL(18, 6), empDetail.totalsicktimeavailable) AS totalSickTimeAvailable,
                                                                     CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
                                                                     empDetail.clientmax_accrual_per_year,
                                                                     ISNULL(warncap.max_accrual_per_year,sick.max_accrual_per_year) AS max_accrual_per_year,
                                                                     sick.rule_id,
                                                                     empDetail.eoremployeeid,
                                                                     empDetail.clientid,
                                                                     empDetail.workstate,
                                                                     sick.city,
                                                                     CONVERT(DECIMAL(18, 6), empDetail.emptotalworkedhrs) AS empTotalWorkedHrs,
                                                                     empDetail.currentworkdays AS currentWorkDays
||||||| parent of 8a282d614a... 3711 effective date scenario
      SELECT DISTINCT /*CONVERT(DECIMAL(18,6),empDetail.totalWorkedHours) +*/
             CONVERT(DECIMAL(18, 6), empDetail.workedhours) AS workedhours,
             CONVERT(DECIMAL(18, 6), empDetail.partialhours) AS partialHours,
<<<<<<< HEAD
             sick.accrual_rate,
             sick.accrual_min_hours,
||||||| parent of d4c0d7e95d... 3711 client sick time effective date changes
             NULL AS accrual_rate,
             NULL AS accrual_min_hours,
=======
             CONVERT(DECIMAL(18,6),NULL) AS accrual_rate,
             CONVERT(DECIMAL(18,6),NULL) AS accrual_min_hours,
>>>>>>> d4c0d7e95d... 3711 client sick time effective date changes
             CONVERT(DECIMAL(18, 6), empDetail.totalsicktimeavailable) AS totalSickTimeAvailable,
             CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
             sick.max_accrual_per_year AS max_accrual_per_year,
             sick.rule_id,
             empDetail.eoremployeeid,
             empDetail.clientid,
             empDetail.workstate,
             sick.city,
             CONVERT(DECIMAL(18, 6), empDetail.emptotalworkedhrs) AS empTotalWorkedHrs,
             empDetail.currentworkdays AS currentWorkDays,
             sick.client_sick_time_rule_id,
             ISNULL(client_employee_sick_time_accrual_id, 0) AS client_employee_sick_time_accrual_id
      INTO   #tmp_sick_rls
      FROM   #tmp_sick_accrual_rule sick
      JOIN   #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
      WHERE  empDetail.workstate = sick.state
             AND empDetail.city = sick.city
             AND sick.is_deleted = 0
             AND sick.is_active = 1
             AND sick.effective_date <= GETDATE()
             AND (IIF(empDetail.eoremployeeid = sick.eoremployeeid
                      AND empDetail.clientid = sick.clientid
                      AND sick.client_employee_sick_time_accrual_id IS NOT NULL, 1, IIF(empDetail.clientid = sick.clientid
                                                                                        AND sick.client_sick_time_rule_id IS NOT NULL, 1, IIF(sick.eoremployeeid IS NULL
                                                                                                                                              AND sick.clientid IS NULL, 1, 0)))) = 1
             AND ((empDetail.eoremployeeid = sick.eoremployeeid
                   AND empDetail.clientid = sick.clientid
                   AND sick.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
                   OR (empDetail.clientid = sick.clientid
                       AND sick.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
                   OR (sick.eoremployeeid IS NULL
                       AND sick.clientid IS NULL));

      SELECT DISTINCT /*CONVERT(DECIMAL(18,6),empDetail.totalWorkedHours) +*/
             sick.workedhours,
             sick.partialhours,
             sick.accrual_rate,
             sick.accrual_min_hours,
             sick.totalsicktimeavailable,
             sick.prevyearsicktimeavailable,
             sick.max_accrual_per_year AS max_accrual_per_year,
             sick.rule_id,
             sick.eoremployeeid,
             sick.clientid,
             sick.workstate,
             sick.city,
             sick.emptotalworkedhrs,
             sick.currentworkdays,
             sick.client_sick_time_rule_id,
             sick.client_employee_sick_time_accrual_id,
             ROW_NUMBER()
               OVER (
                 ORDER BY sick.client_employee_sick_time_accrual_id DESC) AS row_num
=======
      SELECT DISTINCT 
             CONVERT(DECIMAL(18, 6), empDetail.workedhours) AS workedhours,
             CONVERT(DECIMAL(18, 6), empDetail.partialhours) AS partialHours,
             NULL AS accrual_rate,
             NULL AS accrual_min_hours,
             CONVERT(DECIMAL(18, 6), empDetail.totalsicktimeavailable) AS totalSickTimeAvailable,
             CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
             NULL AS max_accrual_per_year,
             empDetail.rule_id,
             empDetail.eoremployeeid,
             empDetail.clientid,
             empDetail.workstate,
             empDetail.city,
             CONVERT(DECIMAL(18, 6), empDetail.emptotalworkedhrs) AS empTotalWorkedHrs,
             empDetail.currentworkdays AS currentWorkDays,
             empDetail.Client_Sick_Time_Rule_Id AS client_sick_time_rule_id,
             ISNULL(client_employee_sick_time_accrual_id, 0) AS client_employee_sick_time_accrual_id
      INTO   #tmp_sick_rls
      FROM   #tmp_emp_weekly_work_details empDetail
	  
	  UPDATE srls SET srls.max_accrual_per_year=CASE WHEN srls.max_accrual_per_year IS NULL THEN sr.max_accrual_per_year ELSE srls.max_accrual_per_year END
	  FROM #tmp_sick_rls srls
	  INNER JOIN #tmp_sick_accrual_rule sr ON srls.client_employee_sick_time_accrual_id=sr.client_employee_sick_time_accrual_id
	  
	  UPDATE srls SET srls.max_accrual_per_year=CASE WHEN srls.max_accrual_per_year IS NULL THEN sr.max_accrual_per_year ELSE srls.max_accrual_per_year END,
	  srls.accrual_rate=CASE WHEN srls.accrual_rate IS NULL THEN sr.accrual_rate ELSE srls.accrual_rate END,
	  srls.accrual_min_hours=CASE WHEN srls.accrual_min_hours IS NULL THEN sr.accrual_min_hours ELSE srls.accrual_min_hours END
	  FROM #tmp_sick_rls srls
	  INNER JOIN #tmp_sick_accrual_rule sr ON srls.client_sick_time_rule_id=sr.client_sick_time_rule_id

	  UPDATE srls SET srls.max_accrual_per_year=CASE WHEN srls.max_accrual_per_year IS NULL THEN sr.max_accrual_per_year ELSE srls.max_accrual_per_year END,
	  srls.accrual_rate=CASE WHEN srls.accrual_rate IS NULL THEN sr.accrual_rate ELSE srls.accrual_rate END,
	  srls.accrual_min_hours=CASE WHEN srls.accrual_min_hours IS NULL THEN sr.accrual_min_hours ELSE srls.accrual_min_hours END
	  FROM #tmp_sick_rls srls
	  INNER JOIN #tmp_sick_accrual_rule sr ON srls.Rule_Id=sr.rule_id
<<<<<<< HEAD
	  

||||||| parent of d4c0d7e95d... 3711 client sick time effective date changes


=======
	  
>>>>>>> d4c0d7e95d... 3711 client sick time effective date changes
      SELECT DISTINCT /*CONVERT(DECIMAL(18,6),empDetail.totalWorkedHours) +*/
             sick.workedhours,
             sick.partialhours,
             sick.accrual_rate,
             sick.accrual_min_hours,
             sick.totalsicktimeavailable,
             sick.prevyearsicktimeavailable,
             sick.max_accrual_per_year AS max_accrual_per_year,
             sick.rule_id,
             sick.eoremployeeid,
             sick.clientid,
             sick.workstate,
             sick.city,
             sick.emptotalworkedhrs,
             sick.currentworkdays,
             sick.client_sick_time_rule_id,
             sick.client_employee_sick_time_accrual_id,
             ROW_NUMBER()
               OVER (
                 ORDER BY sick.client_employee_sick_time_accrual_id DESC) AS row_num
>>>>>>> 8a282d614a... 3711 effective date scenario
      INTO   #tmp_sick_time_details
<<<<<<< HEAD
      FROM   #tmp_sick_accrual_rule sick
      JOIN   #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
	  LEFT JOIN #tmp_client_cap warncap ON empDetail.clientId=warncap.client_id AND empDetail.workState=warncap.work_state AND empDetail.city=warncap.city
      WHERE  empDetail.workstate = sick.state
             AND empDetail.city = sick.city
             AND sick.is_deleted = 0
             AND sick.is_active = 1
             AND sick.effective_date <= GETDATE();
=======
      SELECT    /*CONVERT(DECIMAL(18,6),empDetail.totalWorkedHours) +*/ CONVERT(DECIMAL(18, 6), empDetail.workedhours) AS workedhours,
                                                                        CONVERT(DECIMAL(18, 6), empDetail.partialhours) AS partialHours,
                                                                        sick.accrual_rate,
                                                                        sick.accrual_min_hours,
                                                                        CONVERT(DECIMAL(18, 6), empDetail.totalsicktimeavailable) AS totalSickTimeAvailable,
                                                                        CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
                                                                        -- sick.clientmax_accrual_per_year,
                                                                        ISNULL(warncap.max_accrual_per_year, sick.max_accrual_per_year) AS max_accrual_per_year,
                                                                        sick.rule_id,
                                                                        empDetail.eoremployeeid,
                                                                        empDetail.clientid,
                                                                        empDetail.workstate,
                                                                        sick.city,
                                                                        CONVERT(DECIMAL(18, 6), empDetail.emptotalworkedhrs) AS empTotalWorkedHrs,
                                                                        empDetail.currentworkdays AS currentWorkDays
      INTO      #tmp_sick_time_details
      FROM      #tmp_sick_accrual_rule sick
      JOIN      #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
      LEFT JOIN #tmp_client_cap warncap ON empDetail.clientid = warncap.client_id
                                           AND empDetail.workstate = warncap.work_state
                                           AND empDetail.city = warncap.city
      WHERE     empDetail.workstate = sick.state
                AND empDetail.city = sick.city
                AND sick.is_deleted = 0
                AND sick.is_active = 1
<<<<<<< HEAD
                AND sick.effective_date <= GETDATE();
>>>>>>> 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time
||||||| parent of e73c9ea113... re #3714 3711 Changes for Client Employee and client sick time work hours
                AND sick.effective_date <= GETDATE();
=======
                AND sick.effective_date <= GETDATE()
                AND (empDetail.clientid = sick.clientid
                      OR sick.clientid = 0)
                AND (empDetail.eoremployeeid = sick.eoremployeeid
                      OR sick.eoremployeeid = 0);
>>>>>>> e73c9ea113... re #3714 3711 Changes for Client Employee and client sick time work hours
||||||| parent of d4c0d7e95d... 3711 client sick time effective date changes
      FROM   #tmp_sick_rls sick

      DELETE FROM #tmp_sick_time_details
      WHERE  row_num IN (SELECT     a.row_num
                         FROM       #tmp_sick_time_details a
                         INNER JOIN (SELECT MIN(row_num) AS row_num,
                                            eoremployeeid,
                                            clientid,
                                            rule_id
                                     FROM   #tmp_sick_time_details
                                     GROUP  BY
                                      eoremployeeid,
                                      clientid,
                                      rule_id
                                     HAVING
                                      COUNT(rule_id) > 1) b ON a.row_num > b.row_num
                                                               AND a.rule_id = b.rule_id
                                                               AND a.clientid = b.clientid
                                                               AND b.eoremployeeid = a.eoremployeeid)
=======
      FROM   #tmp_sick_rls sick
	  
      --DELETE FROM #tmp_sick_time_details
      --WHERE  row_num IN (SELECT     a.row_num
      --                   FROM       #tmp_sick_time_details a
      --                   INNER JOIN (SELECT MIN(row_num) AS row_num,
      --                                      eoremployeeid,
      --                                      clientid,
      --                                      rule_id
      --                               FROM   #tmp_sick_time_details
      --                               GROUP  BY
      --                                eoremployeeid,
      --                                clientid,
      --                                rule_id
      --                               HAVING
      --                                COUNT(rule_id) > 1) b ON a.row_num > b.row_num
      --                                                         AND a.rule_id = b.rule_id
      --                                                         AND a.clientid = b.clientid
      --                                                         AND b.eoremployeeid = a.eoremployeeid)
>>>>>>> d4c0d7e95d... 3711 client sick time effective date changes

<<<<<<< HEAD
      SELECT (CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) / CONVERT(DECIMAL(18, 6), IIF(MAX(ISNULL(warncap.accrual_min_hours,t1.accrual_min_hours)) = 0, 1, MAX(ISNULL(warncap.accrual_min_hours,t1.accrual_min_hours))))) * CONVERT(DECIMAL(18, 6), MAX(t1.accrual_rate))
             AS
             Calculated_Sick_Time,
             CONVERT(DECIMAL(18, 6), MAX(t1.totalsicktimeavailable))
             + CONVERT(DECIMAL(18, 6), MAX(t1.prevyearsicktimeavailable)) AS Current_Total,
<<<<<<< HEAD
<<<<<<< HEAD
             IIF(t1.clientmax_accrual_per_year > 0, t1.clientmax_accrual_per_year, t1.max_accrual_per_year) AS max_accrual_per_year,
||||||| parent of e132a1ddf5... re #3711 Eligibility Changes
             IIF(t1.max_accrual_per_year > 0, t1.max_accrual_per_year, t1.max_accrual_per_year) AS max_accrual_per_year,
=======
             t1.max_accrual_per_year AS max_accrual_per_year,
>>>>>>> e132a1ddf5... re #3711 Eligibility Changes
||||||| parent of 1ba0eb5625... re #3711 Eligibility Changes
             IIF(t1.max_accrual_per_year > 0, t1.max_accrual_per_year, t1.max_accrual_per_year) AS max_accrual_per_year,
=======
             t1.max_accrual_per_year AS max_accrual_per_year,
>>>>>>> 1ba0eb5625... re #3711 Eligibility Changes
             t1.rule_id,
             t1.eoremployeeid,
             CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) AS workedhours,
             t1.clientid,
             t1.workstate,
             t1.city,
             CONVERT(DECIMAL(18, 6), SUM(t1.emptotalworkedhrs)) AS empTotalWorkedHrs,
             MAX(t1.currentworkdays) AS currentWorkDays
||||||| parent of 7bdd599a7c... re #3714 #3711 Reverted Changes
      SELECT    CONVERT(DECIMAL(18, 6), empDetail.workedhours) AS workedhours,
                CONVERT(DECIMAL(18, 6), empDetail.partialhours) AS partialHours,
                ISNULL(clsick.accrual_rate, sick.accrual_rate) AS accrual_rate,
                ISNULL(clsick.accrual_min_hours, sick.accrual_min_hours) AS accrual_min_hours,
                CONVERT(DECIMAL(18, 6), empDetail.totalsicktimeavailable) AS totalSickTimeAvailable,
                CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
                COALESCE(empSick.max_accrual_per_year, clsick.max_accrual_per_year, sick.max_accrual_per_year) AS max_accrual_per_year,
                --  sick.Max_Accrual_Per_Year ,
||||||| parent of 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time
      SELECT (CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) / CONVERT(DECIMAL(18, 6), IIF(MAX(ISNULL(warncap.accrual_min_hours,t1.accrual_min_hours)) = 0, 1, MAX(ISNULL(warncap.accrual_min_hours,t1.accrual_min_hours))))) * CONVERT(DECIMAL(18, 6), MAX(t1.accrual_rate))
             AS
             Calculated_Sick_Time,
             CONVERT(DECIMAL(18, 6), MAX(t1.totalsicktimeavailable))
             + CONVERT(DECIMAL(18, 6), MAX(t1.prevyearsicktimeavailable)) AS Current_Total,
<<<<<<< HEAD
             IIF(t1.clientmax_accrual_per_year > 0, t1.clientmax_accrual_per_year, t1.max_accrual_per_year) AS max_accrual_per_year,
             t1.rule_id,
             t1.eoremployeeid,
             CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) AS workedhours,
             t1.clientid,
             t1.workstate,
             t1.city,
             CONVERT(DECIMAL(18, 6), SUM(t1.emptotalworkedhrs)) AS empTotalWorkedHrs,
             MAX(t1.currentworkdays) AS currentWorkDays
      INTO   #tmp_variables
      FROM   #tmp_sick_time_details t1
	  LEFT JOIN #tmp_client_cap warncap ON t1.workState=warncap.work_state AND t1.city=warncap.city AND t1.clientId=warncap.client_id
      GROUP  BY
        t1.eoremployeeid,
        t1.clientid,
        t1.clientmax_accrual_per_year,
        t1.rule_id,
        t1.max_accrual_per_year,
        t1.workstate,
        t1.city;
||||||| parent of 16b1677131... revert 3714
      SELECT    /*CONVERT(DECIMAL(18,6),empDetail.totalWorkedHours) +*/ CONVERT(DECIMAL(18, 6), empDetail.workedhours) AS workedhours,
                                                                        CONVERT(DECIMAL(18, 6), empDetail.partialhours) AS partialHours,
                                                                        sick.accrual_rate,
                                                                        sick.accrual_min_hours,
                                                                        CONVERT(DECIMAL(18, 6), empDetail.totalsicktimeavailable) AS totalSickTimeAvailable,
                                                                        CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
                                                                        -- sick.clientmax_accrual_per_year,
                                                                        ISNULL(warncap.max_accrual_per_year, sick.max_accrual_per_year) AS max_accrual_per_year,
                                                                        sick.rule_id,
                                                                        empDetail.eoremployeeid,
                                                                        empDetail.clientid,
                                                                        empDetail.workstate,
                                                                        sick.city,
                                                                        CONVERT(DECIMAL(18, 6), empDetail.emptotalworkedhrs) AS empTotalWorkedHrs,
                                                                        empDetail.currentworkdays AS currentWorkDays
      INTO      #tmp_sick_time_details
      FROM      #tmp_sick_accrual_rule sick
      JOIN      #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
      LEFT JOIN #tmp_client_cap warncap ON empDetail.clientid = warncap.client_id
                                           AND empDetail.workstate = warncap.work_state
                                           AND empDetail.city = warncap.city
      WHERE     empDetail.workstate = sick.state
                AND empDetail.city = sick.city
                AND sick.is_deleted = 0
                AND sick.is_active = 1
                AND sick.effective_date <= GETDATE()
                AND (empDetail.clientid = sick.clientid
                      OR sick.clientid = 0)
                AND (empDetail.eoremployeeid = sick.eoremployeeid
                      OR sick.eoremployeeid = 0);
=======
      SELECT /*CONVERT(DECIMAL(18,6),empDetail.totalWorkedHours) +*/ CONVERT(DECIMAL(18, 6), empDetail.workedhours) AS workedhours,
                                                                     CONVERT(DECIMAL(18, 6), empDetail.partialhours) AS partialHours,
                                                                     sick.accrual_rate,
                                                                     sick.accrual_min_hours,
                                                                     CONVERT(DECIMAL(18, 6), empDetail.totalsicktimeavailable) AS totalSickTimeAvailable,
                                                                     CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
                                                                     empDetail.clientmax_accrual_per_year,
                                                                     ISNULL(warncap.max_accrual_per_year,sick.max_accrual_per_year) AS max_accrual_per_year,
                                                                     sick.rule_id,
                                                                     empDetail.eoremployeeid,
                                                                     empDetail.clientid,
                                                                     empDetail.workstate,
                                                                     sick.city,
                                                                     CONVERT(DECIMAL(18, 6), empDetail.emptotalworkedhrs) AS empTotalWorkedHrs,
                                                                     empDetail.currentworkdays AS currentWorkDays
      INTO   #tmp_sick_time_details
      FROM   #tmp_sick_accrual_rule sick
      JOIN   #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
	  LEFT JOIN #tmp_client_cap warncap ON empDetail.clientId=warncap.client_id AND empDetail.workState=warncap.work_state AND empDetail.city=warncap.city
      WHERE  empDetail.workstate = sick.state
             AND empDetail.city = sick.city
             AND sick.is_deleted = 0
             AND sick.is_active = 1
             AND sick.effective_date <= GETDATE();
>>>>>>> 16b1677131... revert 3714

<<<<<<< HEAD
      SELECT    DISTINCT
=======
      SELECT    (CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) / CONVERT(DECIMAL(18, 6), IIF(MAX(ISNULL(warncap.accrual_min_hours, t1.accrual_min_hours)) = 0, 1, MAX(
                                                                                                  ISNULL(warncap.accrual_min_hours, t1.accrual_min_hours))))) *
                CONVERT(DECIMAL(18, 6), MAX(t1.accrual_rate))
                AS
                Calculated_Sick_Time,
                CONVERT(DECIMAL(18, 6), MAX(t1.totalsicktimeavailable))
                + CONVERT(DECIMAL(18, 6), MAX(t1.prevyearsicktimeavailable)) AS Current_Total,
                t1.rule_id,
                t1.eoremployeeid,
                CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) AS workedhours,
                t1.clientid,
                t1.workstate,
                t1.city,
                CONVERT(DECIMAL(18, 6), SUM(t1.emptotalworkedhrs)) AS empTotalWorkedHrs,
                MAX(t1.currentworkdays) AS currentWorkDays
      INTO      #tmp_variables
      FROM      #tmp_sick_time_details t1
      LEFT JOIN #tmp_client_cap warncap ON t1.workstate = warncap.work_state
                                           AND t1.city = warncap.city
                                           AND t1.clientid = warncap.client_id
      GROUP     BY
||||||| parent of 16b1677131... revert 3714
      SELECT    (CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) / CONVERT(DECIMAL(18, 6), IIF(MAX(ISNULL(warncap.accrual_min_hours, t1.accrual_min_hours)) = 0, 1, MAX(
                                                                                                  ISNULL(warncap.accrual_min_hours, t1.accrual_min_hours))))) *
                CONVERT(DECIMAL(18, 6), MAX(t1.accrual_rate))
                AS
                Calculated_Sick_Time,
                CONVERT(DECIMAL(18, 6), MAX(t1.totalsicktimeavailable))
                + CONVERT(DECIMAL(18, 6), MAX(t1.prevyearsicktimeavailable)) AS Current_Total,
                t1.rule_id,
                t1.eoremployeeid,
                CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) AS workedhours,
                t1.clientid,
                t1.workstate,
                t1.city,
                CONVERT(DECIMAL(18, 6), SUM(t1.emptotalworkedhrs)) AS empTotalWorkedHrs,
                MAX(t1.currentworkdays) AS currentWorkDays
      INTO      #tmp_variables
      FROM      #tmp_sick_time_details t1
      LEFT JOIN #tmp_client_cap warncap ON t1.workstate = warncap.work_state
                                           AND t1.city = warncap.city
                                           AND t1.clientid = warncap.client_id
      GROUP     BY
=======
      SELECT (CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) / CONVERT(DECIMAL(18, 6), IIF(MAX(ISNULL(warncap.accrual_min_hours,t1.accrual_min_hours)) = 0, 1, MAX(ISNULL(warncap.accrual_min_hours,t1.accrual_min_hours))))) * CONVERT(DECIMAL(18, 6), MAX(t1.accrual_rate))
             AS
             Calculated_Sick_Time,
             CONVERT(DECIMAL(18, 6), MAX(t1.totalsicktimeavailable))
             + CONVERT(DECIMAL(18, 6), MAX(t1.prevyearsicktimeavailable)) AS Current_Total,
             IIF(t1.clientmax_accrual_per_year > 0, t1.clientmax_accrual_per_year, t1.max_accrual_per_year) AS max_accrual_per_year,
             t1.rule_id,
             t1.eoremployeeid,
             CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) AS workedhours,
             t1.clientid,
             t1.workstate,
             t1.city,
             CONVERT(DECIMAL(18, 6), SUM(t1.emptotalworkedhrs)) AS empTotalWorkedHrs,
             MAX(t1.currentworkdays) AS currentWorkDays
      INTO   #tmp_variables
      FROM   #tmp_sick_time_details t1
	  LEFT JOIN #tmp_client_cap warncap ON t1.workState=warncap.work_state AND t1.city=warncap.city AND t1.clientId=warncap.client_id
      GROUP  BY
>>>>>>> 16b1677131... revert 3714
        t1.eoremployeeid,
        t1.clientid,
        t1.clientmax_accrual_per_year,
        t1.rule_id,
        t1.max_accrual_per_year,
        t1.workstate,
        t1.city;

      SELECT    DISTINCT
>>>>>>> 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time
                sick.rule_id,
                empDetail.eoremployeeid,
                empDetail.clientid,
                empDetail.workstate,
                sick.city,
                CONVERT(DECIMAL(18, 6), empDetail.emptotalworkedhrs) AS empTotalWorkedHrs,
<<<<<<< HEAD
                empDetail.currentworkdays AS currentWorkDays,
                ISNULL(clsick.is_carry_on_rehire, sick.is_carry_on_rehire) AS is_carry_on_rehire,
                ISNULL(clsick.rehired_days, sick.rehired_days) AS rehired_days,
                ISNULL(clsick.employee_min_work_hours, sick.employee_min_work_hours) AS employee_min_work_hours,
                ISNULL(clsick.employee_min_work_days, sick.employee_min_work_days) AS employee_min_work_days,
                ISNULL(clsick.wait_period_days, sick.wait_period_days) AS wait_period_days,
                CASE
                  WHEN EXISTS (SELECT 1
                               FROM   #tmpyear
                               WHERE  iteration = 1
                                      AND prev_data = 1)
                        OR YEAR(empDetail.lastworkeddate) != YEAR(GETDATE()) THEN
                    0
                  ELSE
                    COALESCE(empSick.front_load_hours, clsick.front_load_all_employees, 0)
                END AS Front_Load_Hours
      INTO      #tmp_sick_time_details
      FROM      CapsPay.Sick_Time_Accrual_Rule sick
||||||| parent of 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time
                CONVERT(DECIMAL(18, 6), prev.total_worked_hours) AS prevHours,
                CONVERT(DECIMAL(18, 6), empDetail.sicktimeappliedhours) AS currentSickTimeTaken,
				empDetail.rehireDate
      INTO      #tmp_sick_details
      FROM      #tmp_sick_accrual_rule sick
=======
                CONVERT(DECIMAL(18, 6), prev.total_worked_hours) AS prevHours,
                CONVERT(DECIMAL(18, 6), empDetail.sicktimeappliedhours) AS currentSickTimeTaken,
                empDetail.rehiredate
      INTO      #tmp_sick_details
      FROM      #tmp_sick_accrual_rule sick
>>>>>>> 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time
      JOIN      #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
                                                          AND sick.is_deleted = 0
                                                          AND sick.is_active = 1
      LEFT JOIN CapsPay.Client_Sick_Time_Accrual_Rule clsick ON clsick.client_id = empDetail.clientid
                                                                AND clsick.sick_time_rule_id = sick.rule_id
                                                                AND clsick.is_active = 1
                                                                AND clsick.is_deleted = 0
                                                                AND clsick.effective_date <= empDetail.lastworkeddate
      LEFT JOIN CapsPay.Client_Employee_Sick_Time_Accrual empSick ON empSick.eor_employee_id = empDetail.eoremployeeid
                                                                     AND empSick.client_id = empDetail.clientid
                                                                     AND sick.rule_id = empSick.sick_time_rule_id
                                                                     AND empSick.is_apply_sick_time = 1
                                                                     AND empSick.is_deleted = 0
      WHERE     empDetail.workstate = sick.state
                AND empDetail.city = sick.city
                AND sick.is_deleted = 0
                AND sick.is_active = 1
                AND sick.effective_date <= GETDATE();

<<<<<<< HEAD
      SELECT CASE
               WHEN MAX(t1.accrual_min_hours) > 0 THEN
                 (CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) / CONVERT(DECIMAL(18, 6), MAX(t1.accrual_min_hours))) * CONVERT(DECIMAL(18, 6), MAX(t1.accrual_rate))
               ELSE
                 0
             END AS Calculated_Sick_Time,
             CONVERT(DECIMAL(18, 6), MAX(t1.totalsicktimeavailable))
             + CONVERT(DECIMAL(18, 6), MAX(t1.prevyearsicktimeavailable)) AS Current_Total,
             t1.max_accrual_per_year AS max_accrual_per_year,
             t1.rule_id,
             t1.eoremployeeid,
             CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) AS workedhours,
             t1.clientid,
             t1.workstate,
             t1.city,
             CONVERT(DECIMAL(18, 6), SUM(t1.emptotalworkedhrs)) AS empTotalWorkedHrs,
             MAX(t1.currentworkdays) AS currentWorkDays
=======
      SELECT /*CONVERT(DECIMAL(18,6),empDetail.totalWorkedHours) +*/ CONVERT(DECIMAL(18, 6), empDetail.workedhours) AS workedhours,
                                                                     CONVERT(DECIMAL(18, 6), empDetail.partialhours) AS partialHours,
                                                                     sick.accrual_rate,
                                                                     sick.accrual_min_hours,
                                                                     CONVERT(DECIMAL(18, 6), empDetail.totalsicktimeavailable) AS totalSickTimeAvailable,
                                                                     CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
                                                                     empDetail.clientmax_accrual_per_year,
                                                                     sick.max_accrual_per_year,
                                                                     sick.rule_id,
                                                                     empDetail.eoremployeeid,
                                                                     empDetail.clientid,
                                                                     empDetail.workstate,
                                                                     sick.city,
                                                                     CONVERT(DECIMAL(18, 6), empDetail.emptotalworkedhrs) AS empTotalWorkedHrs,
                                                                     empDetail.currentworkdays AS currentWorkDays
      INTO   #tmp_sick_time_details
      FROM   CapsPay.Sick_Time_Accrual_Rule sick
      JOIN   #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
      WHERE  empDetail.workstate = sick.state
             AND empDetail.city = sick.city
             AND sick.is_deleted = 0
             AND sick.is_active = 1
             AND sick.effective_date <= GETDATE();

      SELECT /*CASE WHEN CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) >= CONVERT(
                                                                                                                                                                                                              DECIMAL(18, 6) ,
                                                                                                                                                                                                              MAX(t1.Accrual_Min_Hours)
                                                                                                                                                                                                          ) THEN
                                                                                                                                    ( CONVERT(DECIMAL(18, 6), SUM(t1.workedhours))
                                                                                                                                      / CONVERT(DECIMAL(18, 6), MAX(t1.Accrual_Min_Hours))
                                                                                                                                    )
                                                                                                                                    * CONVERT(DECIMAL(18, 6), MAX(t1.Accrual_Rate))
                                                                                                                                              ELSE 0
                                                                                                                                         END AS Calculated_Sick_Time ,*/
      (CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) / CONVERT(DECIMAL(18, 6), MAX(t1.accrual_min_hours))) * CONVERT(DECIMAL(18, 6), MAX(t1.accrual_rate)) AS Calculated_Sick_Time,
      CONVERT(DECIMAL(18, 6), MAX(t1.totalsicktimeavailable))
      + CONVERT(DECIMAL(18, 6), MAX(t1.prevyearsicktimeavailable)) AS Current_Total,
      IIF(t1.clientmax_accrual_per_year > 0, t1.clientmax_accrual_per_year, t1.max_accrual_per_year) AS max_accrual_per_year,
      t1.rule_id,
      t1.eoremployeeid,
      CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) AS workedhours,
      t1.clientid,
      t1.workstate,
      t1.city,
      CONVERT(DECIMAL(18, 6), SUM(t1.emptotalworkedhrs)) AS empTotalWorkedHrs,
      MAX(t1.currentworkdays) AS currentWorkDays
>>>>>>> 7bdd599a7c... re #3714 #3711 Reverted Changes
||||||| parent of 74fb353597... re #3714 #3711 Reverted Changes
      SELECT    CONVERT(DECIMAL(18, 6), empDetail.workedhours) AS workedhours,
                CONVERT(DECIMAL(18, 6), empDetail.partialhours) AS partialHours,
                ISNULL(clsick.accrual_rate, sick.accrual_rate) AS accrual_rate,
                ISNULL(clsick.accrual_min_hours, sick.accrual_min_hours) AS accrual_min_hours,
                CONVERT(DECIMAL(18, 6), empDetail.totalsicktimeavailable) AS totalSickTimeAvailable,
                CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
                COALESCE(empSick.max_accrual_per_year, clsick.max_accrual_per_year, sick.max_accrual_per_year) AS max_accrual_per_year,
                --  sick.Max_Accrual_Per_Year ,
                sick.rule_id,
                empDetail.eoremployeeid,
                empDetail.clientid,
                empDetail.workstate,
                sick.city,
                CONVERT(DECIMAL(18, 6), empDetail.emptotalworkedhrs) AS empTotalWorkedHrs,
<<<<<<< HEAD
<<<<<<< HEAD
                empDetail.currentworkdays AS currentWorkDays,
                ISNULL(clsick.is_carry_on_rehire, sick.is_carry_on_rehire) AS is_carry_on_rehire,
                ISNULL(clsick.rehired_days, sick.rehired_days) AS rehired_days,
                ISNULL(clsick.employee_min_work_hours, sick.employee_min_work_hours) AS employee_min_work_hours,
                ISNULL(clsick.employee_min_work_days, sick.employee_min_work_days) AS employee_min_work_days,
                ISNULL(clsick.wait_period_days, sick.wait_period_days) AS wait_period_days,
                CASE
                  WHEN EXISTS (SELECT 1
                               FROM   #tmpyear
                               WHERE  iteration = 1
                                      AND prev_data = 1)
                        OR YEAR(empDetail.lastworkeddate) != YEAR(GETDATE()) THEN
                    0
                  ELSE
                    COALESCE(empSick.front_load_hours, clsick.front_load_all_employees, 0)
                END AS Front_Load_Hours
      INTO      #tmp_sick_time_details
      FROM      CapsPay.Sick_Time_Accrual_Rule sick
      JOIN      #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
                                                          AND sick.is_deleted = 0
                                                          AND sick.is_active = 1
      LEFT JOIN CapsPay.Client_Sick_Time_Accrual_Rule clsick ON clsick.client_id = empDetail.clientid
                                                                AND clsick.sick_time_rule_id = sick.rule_id
                                                                AND clsick.is_active = 1
                                                                AND clsick.is_deleted = 0
                                                                AND clsick.effective_date <= empDetail.lastworkeddate
      LEFT JOIN CapsPay.Client_Employee_Sick_Time_Accrual empSick ON empSick.eor_employee_id = empDetail.eoremployeeid
                                                                     AND empSick.client_id = empDetail.clientid
                                                                     AND sick.rule_id = empSick.sick_time_rule_id
                                                                     AND empSick.is_apply_sick_time = 1
                                                                     AND empSick.is_deleted = 0
      WHERE     empDetail.workstate = sick.state
                AND empDetail.city = sick.city
||||||| parent of a02213c5d9... re 3714 sick Time Changes Moved to red gate folder
                CONVERT(DECIMAL(18, 6), empDetail.totalworkedhours) AS prevHours,
                CONVERT(DECIMAL(18, 6), empDetail.sicktimeappliedhours) AS currentSickTimeTaken
      INTO      #tmp_sick_details
      FROM      CapsPay.Sick_Time_Accrual_Rule sick
      JOIN      #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
                                                          AND sick.is_deleted = 0
                                                          AND sick.is_active = 1
      LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data pData ON pData.rule_id = sick.rule_id
                                                                  AND empDetail.eoremployeeid = pData.eor_employee_id
                                                                  AND empDetail.clientid = pData.client_id
                                                                  AND pData.is_deleted = 0
      WHERE     (empDetail.workstate = sick.state
                 AND (empDetail.city = sick.city))
=======
                CONVERT(DECIMAL(18, 6), prev.total_worked_hours) AS prevHours,
                CONVERT(DECIMAL(18, 6), empDetail.sicktimeappliedhours) AS currentSickTimeTaken
      INTO      #tmp_sick_details
      FROM      CapsPay.Sick_Time_Accrual_Rule sick
      JOIN      #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
                                                          AND sick.is_deleted = 0
                                                          AND sick.is_active = 1
      LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data pData ON pData.rule_id = sick.rule_id
                                                                  AND empDetail.eoremployeeid = pData.eor_employee_id
                                                                  AND empDetail.clientid = pData.client_id
                                                                  AND pData.is_deleted = 0
      LEFT JOIN #tmp_prev_hours prev ON prev.rule_id = sick.rule_id
                                        AND empDetail.eoremployeeid = prev.eor_employee_id
                                        AND empDetail.clientid = prev.client_id
      WHERE     (empDetail.workstate = sick.state
||||||| parent of 65b7af96a5... re 3714 sick Time Changes Moved to red gate folder
                CONVERT(DECIMAL(18, 6), empDetail.totalworkedhours) AS prevHours,
                CONVERT(DECIMAL(18, 6), empDetail.sicktimeappliedhours) AS currentSickTimeTaken
      INTO      #tmp_sick_details
      FROM      CapsPay.Sick_Time_Accrual_Rule sick
      JOIN      #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
                                                          AND sick.is_deleted = 0
                                                          AND sick.is_active = 1
      LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data pData ON pData.rule_id = sick.rule_id
                                                                  AND empDetail.eoremployeeid = pData.eor_employee_id
                                                                  AND empDetail.clientid = pData.client_id
                                                                  AND pData.is_deleted = 0
      WHERE     (empDetail.workstate = sick.state
=======
                CONVERT(DECIMAL(18, 6), prev.total_worked_hours) AS prevHours,
                CONVERT(DECIMAL(18, 6), empDetail.sicktimeappliedhours) AS currentSickTimeTaken
      INTO      #tmp_sick_details
      FROM      CapsPay.Sick_Time_Accrual_Rule sick
      JOIN      #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
                                                          AND sick.is_deleted = 0
                                                          AND sick.is_active = 1
      LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data pData ON pData.rule_id = sick.rule_id
                                                                  AND empDetail.eoremployeeid = pData.eor_employee_id
                                                                  AND empDetail.clientid = pData.client_id
                                                                  AND pData.is_deleted = 0
      LEFT JOIN #tmp_prev_hours prev ON prev.rule_id = sick.rule_id
                                        AND empDetail.eoremployeeid = prev.eor_employee_id
                                        AND empDetail.clientid = prev.client_id
      WHERE     (empDetail.workstate = sick.state
>>>>>>> 65b7af96a5... re 3714 sick Time Changes Moved to red gate folder
                 AND (empDetail.city = sick.city))
>>>>>>> a02213c5d9... re 3714 sick Time Changes Moved to red gate folder
                AND sick.is_deleted = 0
                AND sick.is_active = 1
                AND sick.effective_date <= GETDATE();

      SELECT CASE
               WHEN MAX(t1.accrual_min_hours) > 0 THEN
                 (CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) / CONVERT(DECIMAL(18, 6), MAX(t1.accrual_min_hours))) * CONVERT(DECIMAL(18, 6), MAX(t1.accrual_rate))
               ELSE
                 0
             END AS Calculated_Sick_Time,
             CONVERT(DECIMAL(18, 6), MAX(t1.totalsicktimeavailable))
             + CONVERT(DECIMAL(18, 6), MAX(t1.prevyearsicktimeavailable)) AS Current_Total,
             t1.max_accrual_per_year AS max_accrual_per_year,
             t1.rule_id,
||||||| parent of d4c0d7e95d... 3711 client sick time effective date changes
             t1.rule_id,
=======
             t1.rule_id,t1.client_sick_time_rule_id,t1.client_employee_sick_time_accrual_id,
>>>>>>> d4c0d7e95d... 3711 client sick time effective date changes
             t1.eoremployeeid,
             CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) AS workedhours,
             t1.clientid,
             t1.workstate,
             t1.city,
             CONVERT(DECIMAL(18, 6), SUM(t1.emptotalworkedhrs)) AS empTotalWorkedHrs,
             MAX(t1.currentworkdays) AS currentWorkDays
=======
      SELECT /*CONVERT(DECIMAL(18,6),empDetail.totalWorkedHours) +*/ CONVERT(DECIMAL(18, 6), empDetail.workedhours) AS workedhours,
                                                                     CONVERT(DECIMAL(18, 6), empDetail.partialhours) AS partialHours,
                                                                     sick.accrual_rate,
                                                                     sick.accrual_min_hours,
                                                                     CONVERT(DECIMAL(18, 6), empDetail.totalsicktimeavailable) AS totalSickTimeAvailable,
                                                                     CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
                                                                     empDetail.clientmax_accrual_per_year,
                                                                     sick.max_accrual_per_year,
                                                                     sick.rule_id,
                                                                     empDetail.eoremployeeid,
                                                                     empDetail.clientid,
                                                                     empDetail.workstate,
                                                                     sick.city,
                                                                     CONVERT(DECIMAL(18, 6), empDetail.emptotalworkedhrs) AS empTotalWorkedHrs,
                                                                     empDetail.currentworkdays AS currentWorkDays
      INTO   #tmp_sick_time_details
      FROM   CapsPay.Sick_Time_Accrual_Rule sick
      JOIN   #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
      WHERE  empDetail.workstate = sick.state
             AND empDetail.city = sick.city
             AND sick.is_deleted = 0
             AND sick.is_active = 1
             AND sick.effective_date <= GETDATE();

      SELECT /*CASE WHEN CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) >= CONVERT(
                                                                                                                                                                                                              DECIMAL(18, 6) ,
                                                                                                                                                                                                              MAX(t1.Accrual_Min_Hours)
                                                                                                                                                                                                          ) THEN
                                                                                                                                    ( CONVERT(DECIMAL(18, 6), SUM(t1.workedhours))
                                                                                                                                      / CONVERT(DECIMAL(18, 6), MAX(t1.Accrual_Min_Hours))
                                                                                                                                    )
                                                                                                                                    * CONVERT(DECIMAL(18, 6), MAX(t1.Accrual_Rate))
                                                                                                                                              ELSE 0
                                                                                                                                         END AS Calculated_Sick_Time ,*/
      (CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) / CONVERT(DECIMAL(18, 6), MAX(t1.accrual_min_hours))) * CONVERT(DECIMAL(18, 6), MAX(t1.accrual_rate)) AS Calculated_Sick_Time,
      CONVERT(DECIMAL(18, 6), MAX(t1.totalsicktimeavailable))
      + CONVERT(DECIMAL(18, 6), MAX(t1.prevyearsicktimeavailable)) AS Current_Total,
      IIF(t1.clientmax_accrual_per_year > 0, t1.clientmax_accrual_per_year, t1.max_accrual_per_year) AS max_accrual_per_year,
      t1.rule_id,
      t1.eoremployeeid,
      CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) AS workedhours,
      t1.clientid,
      t1.workstate,
      t1.city,
      CONVERT(DECIMAL(18, 6), SUM(t1.emptotalworkedhrs)) AS empTotalWorkedHrs,
      MAX(t1.currentworkdays) AS currentWorkDays
>>>>>>> 74fb353597... re #3714 #3711 Reverted Changes
      INTO   #tmp_variables
      FROM   #tmp_sick_time_details t1
	  LEFT JOIN #tmp_client_cap warncap ON t1.workState=warncap.work_state AND t1.city=warncap.city AND t1.clientId=warncap.client_id
      GROUP  BY
        t1.eoremployeeid,
        t1.clientid,
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
        t1.clientmax_accrual_per_year,
||||||| parent of e132a1ddf5... re #3711 Eligibility Changes
        IIF(t1.max_accrual_per_year > 0, t1.max_accrual_per_year, t1.max_accrual_per_year),
=======
        t1.max_accrual_per_year,
>>>>>>> e132a1ddf5... re #3711 Eligibility Changes
||||||| parent of 1ba0eb5625... re #3711 Eligibility Changes
        IIF(t1.max_accrual_per_year > 0, t1.max_accrual_per_year, t1.max_accrual_per_year),
=======
        t1.max_accrual_per_year,
>>>>>>> 1ba0eb5625... re #3711 Eligibility Changes
||||||| parent of 7bdd599a7c... re #3714 #3711 Reverted Changes
        t1.max_accrual_per_year,
=======
        t1.clientmax_accrual_per_year,
>>>>>>> 7bdd599a7c... re #3714 #3711 Reverted Changes
||||||| parent of 74fb353597... re #3714 #3711 Reverted Changes
        t1.max_accrual_per_year,
=======
        t1.clientmax_accrual_per_year,
>>>>>>> 74fb353597... re #3714 #3711 Reverted Changes
        t1.rule_id,
||||||| parent of d4c0d7e95d... 3711 client sick time effective date changes
        t1.rule_id,
=======
        t1.rule_id,t1.client_sick_time_rule_id,t1.client_employee_sick_time_accrual_id,
>>>>>>> d4c0d7e95d... 3711 client sick time effective date changes
        t1.max_accrual_per_year,
        t1.workstate,
        t1.city;
		
      SELECT    DISTINCT
                empDetail.rule_id,empDetail.Client_Sick_Time_Rule_Id,empDetail.Client_Employee_Sick_Time_Accrual_Id,
                empDetail.city,
                CONVERT(DECIMAL(18, 6), empDetail.totalsicktimeavailable)
                + CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS currentTotal,--Check for maximum accruals per year
<<<<<<< HEAD
<<<<<<< HEAD
                (
                /*CONVERT(DECIMAL(18, 6), empDetail.totalSickTimeTaken)
                                                                                                                                                                                                          +*/
                CONVERT(DECIMAL(18, 6), empDetail.sicktimeappliedhours)) AS totalSickTimeTaken,
||||||| parent of 7bdd599a7c... re #3714 #3711 Reverted Changes
                (/*CONVERT(DECIMAL(18, 6), empDetail.totalsicktimetaken) +*/ CONVERT(DECIMAL(18, 6), empDetail.sicktimeappliedhours)) AS totalSickTimeTaken,
=======
                (/*CONVERT(DECIMAL(18, 6), empDetail.totalSickTimeTaken)
                                                                                                                                                                                          +*/
                CONVERT(DECIMAL(18, 6), empDetail.sicktimeappliedhours)) AS totalSickTimeTaken,
>>>>>>> 7bdd599a7c... re #3714 #3711 Reverted Changes
||||||| parent of 74fb353597... re #3714 #3711 Reverted Changes
                (/*CONVERT(DECIMAL(18, 6), empDetail.totalsicktimetaken) +*/ CONVERT(DECIMAL(18, 6), empDetail.sicktimeappliedhours)) AS totalSickTimeTaken,
=======
                (/*CONVERT(DECIMAL(18, 6), empDetail.totalSickTimeTaken)
                                                                                                                                                                                          +*/
                CONVERT(DECIMAL(18, 6), empDetail.sicktimeappliedhours)) AS totalSickTimeTaken,
>>>>>>> 74fb353597... re #3714 #3711 Reverted Changes
                CONVERT(DECIMAL(18, 6), empDetail.workedhours) AS workedHours,
                empDetail.eoremployeeid,
                pData.employee_accrual_id AS employeeaccrualid,
                empDetail.lastworkeddate,
                empDetail.lastpaiddate,
                empDetail.employeeworkdays,
                empDetail.workstate,
                ISNULL(pData.last_worked_date, empDetail.lastworkeddate) AS prevWorkedDate,
                CONVERT(INT, pData.is_eligible) AS prevIs_Eligible,
                CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
                empDetail.clientid,
                empDetail.firstworkeddate AS firstWorkedDate,
                CONVERT(DECIMAL(18, 6), empDetail.emptotalworkedhrs) AS empTotalWorkedHrs,
                CONVERT(DECIMAL(18, 6), prev.total_worked_hours) AS prevHours,
                CONVERT(DECIMAL(18, 6), empDetail.sicktimeappliedhours) AS currentSickTimeTaken,
				empDetail.rehireDate
      INTO      #tmp_sick_details
      FROM      #tmp_emp_weekly_work_details empDetail 
      LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data pData ON pData.rule_id = empDetail.rule_id
                                                                  AND empDetail.eoremployeeid = pData.eor_employee_id
                                                                  AND empDetail.clientid = pData.client_id
                                                                  AND pData.is_deleted = 0
      LEFT JOIN #tmp_prev_hours prev ON prev.rule_id = empDetail.rule_id
                                        AND empDetail.eoremployeeid = prev.eor_employee_id
                                        AND empDetail.clientid = prev.client_id
<<<<<<< HEAD
      LEFT JOIN #tmp_emp_min_prev_date empdaysprevdate ON empdaysprevdate.rule_id = empDetail.rule_id
                                                          AND empdaysprevdate.eor_employee_id = empDetail.eoremployeeid
                                                          AND empdaysprevdate.client_id = empDetail.clientid
                                                          AND empdaysprevdate.work_state = empDetail.workstate
                                                          AND empdaysprevdate.city = empDetail.city
<<<<<<< HEAD
||||||| parent of 16b1677131... revert 3714
      LEFT JOIN #tmp_emp_min_prev_date empdaysprevdate ON empdaysprevdate.rule_id = sick.rule_id
                                                          AND empdaysprevdate.eor_employee_id = empDetail.eoremployeeid
                                                          AND empdaysprevdate.client_id = empDetail.clientid
                                                          AND empdaysprevdate.work_state = empDetail.workstate
                                                          AND empdaysprevdate.city = empDetail.city
=======
>>>>>>> 16b1677131... revert 3714
      WHERE     (empDetail.workstate = sick.state
                 AND (empDetail.city = sick.city))
                AND sick.is_deleted = 0
                AND sick.is_active = 1
<<<<<<< HEAD
                AND sick.effective_date <= GETDATE()
                AND (empDetail.clientid = sick.clientid
                      OR sick.clientid = 0)
                AND (empDetail.eoremployeeid = sick.eoremployeeid
                      OR sick.eoremployeeid = 0);
||||||| parent of 8a282d614a... 3711 effective date scenario
      WHERE     (empDetail.workstate = sick.state
                 AND (empDetail.city = sick.city))
                AND sick.is_deleted = 0
                AND sick.is_active = 1
                AND sick.effective_date <= GETDATE()
                AND (empDetail.clientid = sick.clientid
                      OR sick.clientid IS NULL)
                AND (empDetail.eoremployeeid = sick.eoremployeeid
                      OR (sick.eoremployeeid IS NULL));
=======
      --WHERE     (empDetail.workstate = sick.state
      --           AND (empDetail.city = sick.city))
      --          AND sick.is_deleted = 0
      --          AND sick.is_active = 1
      --          AND sick.effective_date <= GETDATE()
      --          AND (empDetail.clientid = sick.clientid
      --                OR sick.clientid IS NULL)
      --          AND (empDetail.eoremployeeid = sick.eoremployeeid
      --                OR (sick.eoremployeeid IS NULL));
>>>>>>> 8a282d614a... 3711 effective date scenario

      SELECT sick.eoremployeeid,
             sick.clientid,
             sick.rule_id,sick.client_sick_time_rule_id,sick.client_employee_sick_time_accrual_id,
             sick.workstate,
             sick.city,
             SUM(sick.workedhours) AS totalWorkedHours,
             MAX(tmp.calculated_sick_time) AS totalSickTimeAvailable,
             SUM(sick.employeeworkdays) AS employeeWorkDays,
             MAX(sick.lastworkeddate) AS lastWorkedDate,
             MAX(sick.lastpaiddate) AS lastPaidDate,
             SUM(sick.totalsicktimetaken) AS totalSickTimeTaken,
             MAX(tmp.calculated_sick_time) AS Calculated_Sick_Time,
             MAX(tmp.max_accrual_per_year) AS max_accrual_per_year,
             MAX(tmp.current_total) AS currentTotal,
             MAX(sick.employeeaccrualid) AS employeeaccrualid,
             MAX(ISNULL(sick.prevyearsicktimeavailable, 0)) AS prevyearsicktimeavailable,
             MAX(ISNULL(sick.previs_eligible, 0)) AS prevIs_Eligible,
             MIN(sick.firstworkeddate) AS firstWorkedDate,
             MIN(sick.prevworkeddate) AS prevWorkedDate,
             SUM(sick.emptotalworkedhrs) AS empTotalWorkedHrs,
             MAX(tmp.currentworkdays) AS currentWorkDays,
             MAX(sick.currentsicktimetaken) AS currentSickTimeTaken,
             MAX(sick.prevhours) AS prevHours,
			 MAX(sick.rehireDate) AS rehireDate
      INTO   #tmp_aagrt
      FROM   #tmp_sick_details sick
      JOIN   #tmp_variables tmp ON tmp.eoremployeeid = sick.eoremployeeid
                                   AND tmp.rule_id = sick.rule_id
                                   AND tmp.clientid = sick.clientid
<<<<<<< HEAD
      GROUP  BY
        sick.eoremployeeid,
        sick.clientId,
        sick.rule_id,
        sick.workstate,
        sick.city;
||||||| parent of 16b1677131... revert 3714
                AND sick.effective_date <= GETDATE()
                AND (empDetail.clientid = sick.clientid
                      OR sick.clientid = 0)
                AND (empDetail.eoremployeeid = sick.eoremployeeid
                      OR sick.eoremployeeid = 0);
=======
                AND sick.effective_date <= GETDATE();
>>>>>>> 16b1677131... revert 3714

<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
      SELECT    aggr.employeeaccrualid,
                aggr.eoremployeeid,
                aggr.clientId,
||||||| parent of 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time
      SELECT sick.eoremployeeid,
             sick.clientid,
             sick.rule_id,
             sick.workstate,
             sick.city,
             SUM(sick.workedhours) AS totalWorkedHours,
             MAX(tmp.calculated_sick_time) AS totalSickTimeAvailable,
             SUM(sick.employeeworkdays) AS employeeWorkDays,
             MAX(sick.lastworkeddate) AS lastWorkedDate,
             MAX(sick.lastpaiddate) AS lastPaidDate,
             SUM(sick.totalsicktimetaken) AS totalSickTimeTaken,
             MAX(tmp.calculated_sick_time) AS Calculated_Sick_Time,
<<<<<<< HEAD
             MAX(tmp.max_accrual_per_year) AS max_accrual_per_year,
             MAX(tmp.current_total) AS currentTotal,
             MAX(sick.employeeaccrualid) AS employeeaccrualid,
             MAX(ISNULL(sick.prevyearsicktimeavailable, 0)) AS prevyearsicktimeavailable,
             MAX(ISNULL(sick.previs_eligible, 0)) AS prevIs_Eligible,
             MIN(sick.firstworkeddate) AS firstWorkedDate,
             MIN(sick.prevworkeddate) AS prevWorkedDate,
             SUM(sick.emptotalworkedhrs) AS empTotalWorkedHrs,
             MAX(tmp.currentworkdays) AS currentWorkDays,
             MAX(sick.currentsicktimetaken) AS currentSickTimeTaken,
             MAX(sick.prevhours) AS prevHours,
			 MAX(sick.rehireDate) AS rehireDate
      INTO   #tmp_aagrt
      FROM   #tmp_sick_details sick
<<<<<<< HEAD
||||||| parent of d4c0d7e95d... 3711 client sick time effective date changes
      JOIN   #tmp_sick_time_details std ON std.clientid = sick.clientid
                                           AND std.eoremployeeid = sick.eoremployeeid
                                           AND std.workstate = sick.workstate
                                           AND std.city = sick.city
                                           AND sick.rule_id = std.rule_id
=======
      JOIN   #tmp_sick_time_details std ON std.clientid = sick.clientid
                                           AND std.eoremployeeid = sick.eoremployeeid
                                           AND std.workstate = sick.workstate
                                           AND std.city = sick.city
                                           AND sick.rule_id = std.rule_id 
										   AND ISNULL(std.client_sick_time_rule_id,0) = ISNULL(sick.Client_Sick_Time_Rule_Id,0) 
										   AND ISNULL(std.client_employee_sick_time_accrual_id,0) = ISNULL(sick.Client_Employee_Sick_Time_Accrual_Id,0)
>>>>>>> d4c0d7e95d... 3711 client sick time effective date changes
      JOIN   #tmp_variables tmp ON tmp.eoremployeeid = sick.eoremployeeid
                                   AND tmp.rule_id = sick.rule_id
                                   AND tmp.clientid = sick.clientid
<<<<<<< HEAD
      GROUP  BY
        sick.eoremployeeid,
        sick.clientId,
        sick.rule_id,
        sick.workstate,
        sick.city;

      SELECT    aggr.employeeaccrualid,
                aggr.eoremployeeid,
                aggr.clientId,
=======
||||||| parent of 8a282d614a... 3711 effective date scenario
      JOIN   #tmp_sick_accrual_rule rle ON rle.rule_id = sick.rule_id
                                           AND ((sick.eoremployeeid = rle.eoremployeeid
                                                 AND sick.clientid = rle.clientid
                                                 AND rle.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
                                                 OR (sick.clientid = rle.clientid
                                                     AND rle.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
                                                 OR (rle.eoremployeeid IS NULL
                                                     AND rle.clientid IS NULL))-- Standard sick rule
=======
      --JOIN   #tmp_sick_accrual_rule rle ON rle.rule_id = sick.rule_id
      --                                     AND ((sick.eoremployeeid = rle.eoremployeeid
      --                                           AND sick.clientid = rle.clientid
      --                                           AND rle.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
      --                                           OR (sick.clientid = rle.clientid
      --                                               AND rle.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
      --                                           OR (rle.eoremployeeid IS NULL
      --                                               AND rle.clientid IS NULL))-- Standard sick rule
>>>>>>> 8a282d614a... 3711 effective date scenario
||||||| parent of d4c0d7e95d... 3711 client sick time effective date changes
=======
								   AND ISNULL(tmp.client_sick_time_rule_id,0) = ISNULL(sick.Client_Sick_Time_Rule_Id,0)
								   AND ISNULL(tmp.Client_Employee_Sick_Time_Accrual_Id,0) = ISNULL(sick.Client_Employee_Sick_Time_Accrual_Id,0)

>>>>>>> d4c0d7e95d... 3711 client sick time effective date changes
      SELECT sick.eoremployeeid,
             sick.clientid,
             sick.rule_id,sick.Client_Sick_Time_Rule_Id,sick.client_employee_sick_time_accrual_id,
             sick.workstate,
             sick.city,
             SUM(sick.workedhours) AS totalWorkedHours,
             MAX(tmp.calculated_sick_time) AS totalSickTimeAvailable,
             SUM(sick.employeeworkdays) AS employeeWorkDays,
             MAX(sick.lastworkeddate) AS lastWorkedDate,
             MAX(sick.lastpaiddate) AS lastPaidDate,
             SUM(sick.totalsicktimetaken) AS totalSickTimeTaken,
             MAX(tmp.calculated_sick_time) AS Calculated_Sick_Time,
             MAX(rle.max_accrual_per_year) AS max_accrual_per_year,
||||||| parent of 16b1677131... revert 3714
             MAX(rle.max_accrual_per_year) AS max_accrual_per_year,
=======
             MAX(tmp.max_accrual_per_year) AS max_accrual_per_year,
>>>>>>> 16b1677131... revert 3714
             MAX(tmp.current_total) AS currentTotal,
             MAX(sick.employeeaccrualid) AS employeeaccrualid,
             MAX(ISNULL(sick.prevyearsicktimeavailable, 0)) AS prevyearsicktimeavailable,
             MAX(ISNULL(sick.previs_eligible, 0)) AS prevIs_Eligible,
             MIN(sick.firstworkeddate) AS firstWorkedDate,
             MIN(sick.prevworkeddate) AS prevWorkedDate,
             SUM(sick.emptotalworkedhrs) AS empTotalWorkedHrs,
             MAX(tmp.currentworkdays) AS currentWorkDays,
             MAX(sick.currentsicktimetaken) AS currentSickTimeTaken,
             MAX(sick.prevhours) AS prevHours,
<<<<<<< HEAD
             MAX(sick.rehiredate) AS rehireDate,
			 NULL as is_carry_on_rehire,
             NULL as rehired_days,
             NULL as front_load_hours,
             CONVERT(DECIMAL(18,6),NULL) as employee_min_work_hours,
             NULL as employee_min_work_days,
             NULL as wait_period_days,
             NULL as isforceeligibility,
             NULL as is_balance_carry_over,
             NULL as balance_carry_over_cap,
             CONVERT(DECIMAL(18,6),NULL) AS employee_min_weekly_work_hours,
             NULL AS min_employees_count,
             NULL AS max_employee_count,
             CONVERT(DECIMAL(18,6),NULL) AS accrual_min_hours,
             CONVERT(DECIMAL(18,6),NULL) AS accrual_rate,
             NULL AS is_payout,
             NULL AS is_show_on_check_stub,
             NULL AS available_balance_cap
||||||| parent of 16b1677131... revert 3714
             MAX(sick.rehiredate) AS rehireDate
=======
			 MAX(sick.rehireDate) AS rehireDate
>>>>>>> 16b1677131... revert 3714
      INTO   #tmp_aagrt
      FROM   #tmp_sick_details sick
      JOIN   #tmp_variables tmp ON tmp.eoremployeeid = sick.eoremployeeid
                                   AND tmp.rule_id = sick.rule_id
                                   AND tmp.clientid = sick.clientid
      GROUP  BY
        sick.eoremployeeid,
        sick.clientId,
        sick.rule_id,
        sick.workstate,
        sick.city,sick.Client_Sick_Time_Rule_Id,sick.client_employee_sick_time_accrual_id
		
		
		UPDATE aggr SET aggr.is_carry_on_rehire=CASE WHEN aggr.is_carry_on_rehire IS NULL THEN sickrule.is_carry_on_rehire ELSE aggr.is_carry_on_rehire END,
		aggr.rehired_days=CASE WHEN aggr.rehired_days IS NULL THEN sickrule.rehired_days ELSE aggr.rehired_days END,
		aggr.front_load_hours=CASE WHEN aggr.front_load_hours IS NULL THEN sickrule.front_load_hours ELSE aggr.front_load_hours END,
		aggr.max_accrual_per_year=CASE WHEN aggr.max_accrual_per_year IS NULL THEN sickrule.max_accrual_per_year ELSE aggr.max_accrual_per_year END,
		aggr.employee_min_work_hours=CASE WHEN aggr.employee_min_work_hours IS NULL THEN sickrule.employee_min_work_hours ELSE aggr.employee_min_work_hours END,
		aggr.employee_min_work_days=CASE WHEN aggr.employee_min_work_days IS NULL THEN sickrule.employee_min_work_days ELSE aggr.employee_min_work_days END,
		aggr.wait_period_days=CASE WHEN aggr.wait_period_days IS NULL THEN sickrule.wait_period_days ELSE aggr.wait_period_days END,
		aggr.isforceeligibility=CASE WHEN aggr.isforceeligibility IS NULL THEN sickrule.isforceeligibility ELSE aggr.isforceeligibility END,
		aggr.is_balance_carry_over=CASE WHEN aggr.is_balance_carry_over IS NULL THEN sickrule.is_balance_carry_over ELSE aggr.is_balance_carry_over END,
		aggr.balance_carry_over_cap=CASE WHEN aggr.balance_carry_over_cap IS NULL THEN sickrule.balance_carry_over_cap ELSE aggr.balance_carry_over_cap END,
		aggr.employee_min_weekly_work_hours= CASE WHEN aggr.employee_min_weekly_work_hours IS NULL THEN sickrule.employee_min_weekly_work_hours ELSE aggr.employee_min_weekly_work_hours END,
		aggr.min_employees_count=CASE WHEN aggr.min_employees_count IS NULL THEN sickrule.min_employees_count ELSE aggr.min_employees_count END,
		aggr.max_employee_count=CASE WHEN aggr.max_employee_count IS NULL THEN sickrule.max_employee_count ELSE aggr.max_employee_count END,
		aggr.accrual_min_hours=CASE WHEN aggr.accrual_min_hours IS NULL THEN sickrule.accrual_min_hours ELSE aggr.accrual_min_hours END,
		aggr.accrual_rate=CASE WHEN aggr.accrual_rate IS NULL THEN sickrule.accrual_rate ELSE aggr.accrual_rate END,
		aggr.is_payout=CASE WHEN aggr.is_payout IS NULL THEN sickrule.is_payout ELSE aggr.is_payout END,
		aggr.is_show_on_check_stub=CASE WHEN aggr.is_show_on_check_stub IS NULL THEN sickrule.is_show_on_check_stub ELSE aggr.is_show_on_check_stub END,
		aggr.available_balance_cap=CASE WHEN aggr.available_balance_cap IS NULL THEN sickrule.available_balance_cap ELSE aggr.available_balance_cap END
		FROM #tmp_aagrt aggr
		JOIN #tmp_sick_accrual_rule sickrule ON aggr.Client_Employee_Sick_Time_Accrual_Id=sickrule.Client_Employee_Sick_Time_Accrual_Id
		WHERE sickrule.is_deleted=0 AND sickrule.is_active=1 AND sickrule.record_type='Client_Employee'
		AND (
		aggr.is_carry_on_rehire IS NULL OR
		aggr.rehired_days IS NULL OR
		aggr.front_load_hours IS NULL OR
		aggr.max_accrual_per_year IS NULL OR
		aggr.employee_min_work_hours IS NULL OR
		aggr.employee_min_work_days IS NULL OR
		aggr.wait_period_days IS NULL OR
		aggr.isforceeligibility IS NULL OR
		aggr.is_balance_carry_over IS NULL OR
		aggr.balance_carry_over_cap IS NULL OR
		aggr.employee_min_weekly_work_hours IS NULL OR
		aggr.min_employees_count IS NULL OR
		aggr.max_employee_count IS NULL OR
		aggr.accrual_min_hours IS NULL OR
		aggr.accrual_rate IS NULL OR
		aggr.is_payout IS NULL OR
		aggr.is_show_on_check_stub IS NULL OR
        aggr.available_balance_cap IS NULL
		)
		
		UPDATE aggr SET aggr.is_carry_on_rehire=CASE WHEN aggr.is_carry_on_rehire IS NULL THEN sickrule.is_carry_on_rehire ELSE aggr.is_carry_on_rehire END,
		aggr.rehired_days=CASE WHEN aggr.rehired_days IS NULL THEN sickrule.rehired_days ELSE aggr.rehired_days END,
		aggr.front_load_hours=CASE WHEN aggr.front_load_hours IS NULL THEN sickrule.front_load_hours ELSE aggr.front_load_hours END,
		aggr.max_accrual_per_year=CASE WHEN aggr.max_accrual_per_year IS NULL THEN sickrule.max_accrual_per_year ELSE aggr.max_accrual_per_year END,
		aggr.employee_min_work_hours=CASE WHEN aggr.employee_min_work_hours IS NULL THEN sickrule.employee_min_work_hours ELSE aggr.employee_min_work_hours END,
		aggr.employee_min_work_days=CASE WHEN aggr.employee_min_work_days IS NULL THEN sickrule.employee_min_work_days ELSE aggr.employee_min_work_days END,
		aggr.wait_period_days=CASE WHEN aggr.wait_period_days IS NULL THEN sickrule.wait_period_days ELSE aggr.wait_period_days END,
		aggr.isforceeligibility=CASE WHEN aggr.isforceeligibility IS NULL THEN sickrule.isforceeligibility ELSE aggr.isforceeligibility END,
		aggr.is_balance_carry_over=CASE WHEN aggr.is_balance_carry_over IS NULL THEN sickrule.is_balance_carry_over ELSE aggr.is_balance_carry_over END,
		aggr.balance_carry_over_cap=CASE WHEN aggr.balance_carry_over_cap IS NULL THEN sickrule.balance_carry_over_cap ELSE aggr.balance_carry_over_cap END,
		aggr.employee_min_weekly_work_hours= CASE WHEN aggr.employee_min_weekly_work_hours IS NULL THEN sickrule.employee_min_weekly_work_hours ELSE aggr.employee_min_weekly_work_hours END,
		aggr.min_employees_count=CASE WHEN aggr.min_employees_count IS NULL THEN sickrule.min_employees_count ELSE aggr.min_employees_count END,
		aggr.max_employee_count=CASE WHEN aggr.max_employee_count IS NULL THEN sickrule.max_employee_count ELSE aggr.max_employee_count END,
		aggr.accrual_min_hours=CASE WHEN aggr.accrual_min_hours IS NULL THEN sickrule.accrual_min_hours ELSE aggr.accrual_min_hours END,
		aggr.accrual_rate=CASE WHEN aggr.accrual_rate IS NULL THEN sickrule.accrual_rate ELSE aggr.accrual_rate END,
		aggr.is_payout=CASE WHEN aggr.is_payout IS NULL THEN sickrule.is_payout ELSE aggr.is_payout END,
		aggr.is_show_on_check_stub=CASE WHEN aggr.is_show_on_check_stub IS NULL THEN sickrule.is_show_on_check_stub ELSE aggr.is_show_on_check_stub END,
		aggr.available_balance_cap=CASE WHEN aggr.available_balance_cap IS NULL THEN sickrule.available_balance_cap ELSE aggr.available_balance_cap END
		FROM #tmp_aagrt aggr
		JOIN #tmp_sick_accrual_rule sickrule ON aggr.Client_Sick_Time_Rule_Id=sickrule.Client_Sick_Time_Rule_Id
		WHERE sickrule.is_deleted=0 AND sickrule.is_active=1 AND sickrule.record_type='Client'
		AND (
		aggr.is_carry_on_rehire IS NULL OR
		aggr.rehired_days IS NULL OR
		aggr.front_load_hours IS NULL OR
		aggr.max_accrual_per_year IS NULL OR
		aggr.employee_min_work_hours IS NULL OR
		aggr.employee_min_work_days IS NULL OR
		aggr.wait_period_days IS NULL OR
		aggr.isforceeligibility IS NULL OR
		aggr.is_balance_carry_over IS NULL OR
		aggr.balance_carry_over_cap IS NULL OR
		aggr.employee_min_weekly_work_hours IS NULL OR
		aggr.min_employees_count IS NULL OR
		aggr.max_employee_count IS NULL OR
		aggr.accrual_min_hours IS NULL OR
		aggr.accrual_rate IS NULL OR
		aggr.is_payout IS NULL OR
		aggr.is_show_on_check_stub IS NULL OR
        aggr.available_balance_cap IS NULL
		)
		
		UPDATE aggr SET aggr.is_carry_on_rehire=CASE WHEN aggr.is_carry_on_rehire IS NULL THEN sickrule.is_carry_on_rehire ELSE aggr.is_carry_on_rehire END,
		aggr.rehired_days=CASE WHEN aggr.rehired_days IS NULL THEN sickrule.rehired_days ELSE aggr.rehired_days END,
		aggr.front_load_hours=CASE WHEN aggr.front_load_hours IS NULL THEN sickrule.front_load_hours ELSE aggr.front_load_hours END,
		aggr.max_accrual_per_year=CASE WHEN aggr.max_accrual_per_year IS NULL THEN sickrule.max_accrual_per_year ELSE aggr.max_accrual_per_year END,
		aggr.employee_min_work_hours=CASE WHEN aggr.employee_min_work_hours IS NULL THEN sickrule.employee_min_work_hours ELSE aggr.employee_min_work_hours END,
		aggr.employee_min_work_days=CASE WHEN aggr.employee_min_work_days IS NULL THEN sickrule.employee_min_work_days ELSE aggr.employee_min_work_days END,
		aggr.wait_period_days=CASE WHEN aggr.wait_period_days IS NULL THEN sickrule.wait_period_days ELSE aggr.wait_period_days END,
		aggr.isforceeligibility=CASE WHEN aggr.isforceeligibility IS NULL THEN sickrule.isforceeligibility ELSE aggr.isforceeligibility END,
		aggr.is_balance_carry_over=CASE WHEN aggr.is_balance_carry_over IS NULL THEN sickrule.is_balance_carry_over ELSE aggr.is_balance_carry_over END,
		aggr.balance_carry_over_cap=CASE WHEN aggr.balance_carry_over_cap IS NULL THEN sickrule.balance_carry_over_cap ELSE aggr.balance_carry_over_cap END,
		aggr.employee_min_weekly_work_hours= CASE WHEN aggr.employee_min_weekly_work_hours IS NULL THEN sickrule.employee_min_weekly_work_hours ELSE aggr.employee_min_weekly_work_hours END,
		aggr.min_employees_count=CASE WHEN aggr.min_employees_count IS NULL THEN sickrule.min_employees_count ELSE aggr.min_employees_count END,
		aggr.max_employee_count=CASE WHEN aggr.max_employee_count IS NULL THEN sickrule.max_employee_count ELSE aggr.max_employee_count END,
		aggr.accrual_min_hours=CASE WHEN aggr.accrual_min_hours IS NULL THEN sickrule.accrual_min_hours ELSE aggr.accrual_min_hours END,
		aggr.accrual_rate=CASE WHEN aggr.accrual_rate IS NULL THEN sickrule.accrual_rate ELSE aggr.accrual_rate END,
		aggr.is_payout=CASE WHEN aggr.is_payout IS NULL THEN sickrule.is_payout ELSE aggr.is_payout END,
		aggr.is_show_on_check_stub=CASE WHEN aggr.is_show_on_check_stub IS NULL THEN sickrule.is_show_on_check_stub ELSE aggr.is_show_on_check_stub END,
		aggr.available_balance_cap=CASE WHEN aggr.available_balance_cap IS NULL THEN sickrule.available_balance_cap ELSE aggr.available_balance_cap END
		FROM #tmp_aagrt aggr
		JOIN #tmp_sick_accrual_rule sickrule ON aggr.Rule_Id=sickrule.Rule_Id
		WHERE sickrule.is_deleted=0 AND sickrule.is_active=1 AND sickrule.record_type='Standard'
		AND (
		aggr.is_carry_on_rehire IS NULL OR
		aggr.rehired_days IS NULL OR
		aggr.front_load_hours IS NULL OR
		aggr.max_accrual_per_year IS NULL OR
		aggr.employee_min_work_hours IS NULL OR
		aggr.employee_min_work_days IS NULL OR
		aggr.wait_period_days IS NULL OR
		aggr.isforceeligibility IS NULL OR
		aggr.is_balance_carry_over IS NULL OR
		aggr.balance_carry_over_cap IS NULL OR
		aggr.employee_min_weekly_work_hours IS NULL OR
		aggr.min_employees_count IS NULL OR
		aggr.max_employee_count IS NULL OR
		aggr.accrual_min_hours IS NULL OR
		aggr.accrual_rate IS NULL OR
		aggr.is_payout IS NULL OR
		aggr.is_show_on_check_stub IS NULL OR
        aggr.available_balance_cap IS NULL
		)
<<<<<<< HEAD
        

      SELECT    aggr.employeeaccrualid,
||||||| parent of d4c0d7e95d... 3711 client sick time effective date changes
        
		SELECT * FROM #tmp_for_rehiregapcheck
		SELECT * FROM #tmp_aagrt
      SELECT    DISTINCT
                aggr.employeeaccrualid,
=======

      SELECT    DISTINCT
                aggr.employeeaccrualid,
>>>>>>> d4c0d7e95d... 3711 client sick time effective date changes
                aggr.eoremployeeid,
<<<<<<< HEAD
                aggr.clientid,
<<<<<<< HEAD
>>>>>>> 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time
                aggr.rule_id,
||||||| parent of 8a282d614a... 3711 effective date scenario
||||||| parent of 16b1677131... revert 3714
                aggr.clientid,
=======
                aggr.clientId,
>>>>>>> 16b1677131... revert 3714
                aggr.rule_id,
=======
                aggr.rule_id,aggr.Client_Sick_Time_Rule_Id,aggr.Client_Employee_Sick_Time_Accrual_Id,
>>>>>>> 8a282d614a... 3711 effective date scenario
                aggr.workstate,
                aggr.city,
                CASE
                  WHEN (aggr.is_carry_on_rehire = 1
                        AND DATEDIFF(DAY, aggr.prevworkeddate, aggr.lastworkeddate) > aggr.rehired_days) THEN
                    CAST(aggr.emptotalworkedhrs AS DECIMAL(10, 2))
                  ELSE
                    aggr.totalworkedhours
                END AS totalworkedhours,
<<<<<<< HEAD
<<<<<<< HEAD
                CONVERT(DECIMAL(18, 6), IIF(rle.front_load_hours > 0, rle.front_load_hours, CASE
                                                                                              WHEN (rle.is_carry_on_rehire = 1
                                                                                                    AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, lastworkeddate)) >
                                                                                                        rle.rehired_days)
                                                                                            THEN
                                                                                                IIF(aggr.calculated_sick_time > COALESCE(maxreachedemp.max_accrual_per_year,
                                                                                                                                warncap.max_accrual_per_year,
                                                                                                                                rle.max_accrual_per_year)
                                                                                                    AND COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,
                                                                                                        rle.max_accrual_per_year) >
                                                                                                        0,
                                                                                                  COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year, rle.max_accrual_per_year),
                                                                                                aggr.calculated_sick_time)
                                                                                              WHEN COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year, rle.max_accrual_per_year)
                                                                                                   >
                                                                                                   0
                                                                                                   AND (maxreachedemp.total_sick_time_availble
                                                                                                        + IIF(/*this is for reduced work hours in adjustment batches*/aggr.calculated_sick_time<0,
                                                                                                        aggr.calculated_sick_time, 0) +
                                                                                                        + IIF( maxreachedemp.prev_year_sick_time_available < 0, 0,
                                                                                                        maxreachedemp.prev_year_sick_time_available) >=
                                                                                                            COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,
                                                                                                            rle.max_accrual_per_year)) THEN
                                                                                                0
                                                                                              ELSE
                                                                                                CASE
                                                                                                  WHEN COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,
                                                                                                       rle.max_accrual_per_year) >
                                                                                                       0
                                                                                                       AND (aggr.prevyearsicktimeavailable >= COALESCE(maxreachedemp.max_accrual_per_year,
                                                                                                                                              warncap.max_accrual_per_year,
                                                                                                                                              rle.max_accrual_per_year)) THEN
                                                                                                    0
                                                                                                  WHEN COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,
                                                                                                       rle.max_accrual_per_year) >
                                                                                                       0
                                                                                                       AND (aggr.calculated_sick_time
                                                                                                            + aggr.prevyearsicktimeavailable >= COALESCE(maxreachedemp.max_accrual_per_year,
                                                                                                                                                warncap.max_accrual_per_year,
                                                                                                                                                rle.max_accrual_per_year)) THEN
                                                                                                    IIF(COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,
                                                                                                        rle.max_accrual_per_year) >
                                                                                                        aggr.prevyearsicktimeavailable,
                                                                                                    IIF(
                                                                                                    aggr.prevyearsicktimeavailable < 0,
                                                                                                      COALESCE(
                                                                                                      maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year, rle.max_accrual_per_year),
                                                                                                    COALESCE(maxreachedemp.max_accrual_per_year,
                                                                                                    warncap.max_accrual_per_year, rle.max_accrual_per_year) - (ISNULL(aggr.prevyearsicktimeavailable, 0)
                                                                                                    + ISNULL(sprocess.total_sick_time_availble, 0))), 0)
                                                                                                  ELSE
                                                                                                    aggr.calculated_sick_time
                                                                                                END
                                                                                            END)) AS totalsicktimeavailable,
||||||| parent of 16b1677131... revert 3714
                CONVERT(DECIMAL(18, 6), IIF(rle.front_load_hours > 0, rle.front_load_hours, CASE
                                                                                              WHEN (rle.is_carry_on_rehire = 1
                                                                                                    AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, lastworkeddate)) >
                                                                                                        rle.rehired_days)
                                                                                            THEN
                                                                                                IIF(aggr.calculated_sick_time > COALESCE(maxreachedemp.max_accrual_per_year,
                                                                                                                                warncap.max_accrual_per_year,
                                                                                                                                rle.max_accrual_per_year)
                                                                                                    AND COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,
                                                                                                        rle.max_accrual_per_year) >
                                                                                                        0,
                                                                                                  COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year, rle.max_accrual_per_year),
                                                                                                aggr.calculated_sick_time)
                                                                                              WHEN COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year, rle.max_accrual_per_year)
                                                                                                   >
                                                                                                   0
                                                                                                   AND (maxreachedemp.total_sick_time_availble
                                                                                                        + IIF(/*this is for reduced work hours in adjustment batches*/aggr.calculated_sick_time<0,
                                                                                                        aggr.calculated_sick_time, 0) +
                                                                                                        + IIF( maxreachedemp.prev_year_sick_time_available < 0, 0,
                                                                                                        maxreachedemp.prev_year_sick_time_available) >=
                                                                                                            COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,
                                                                                                            rle.max_accrual_per_year)) THEN
                                                                                                0
                                                                                              ELSE
                                                                                                CASE
                                                                                                  WHEN COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,
                                                                                                       rle.max_accrual_per_year) >
                                                                                                       0
                                                                                                       AND (aggr.prevyearsicktimeavailable >= COALESCE(maxreachedemp.max_accrual_per_year,
                                                                                                                                              warncap.max_accrual_per_year,
                                                                                                                                              rle.max_accrual_per_year)) THEN
                                                                                                    0
                                                                                                  WHEN COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,
                                                                                                       rle.max_accrual_per_year) >
                                                                                                       0
                                                                                                       AND (aggr.calculated_sick_time
                                                                                                            + aggr.prevyearsicktimeavailable >= COALESCE(maxreachedemp.max_accrual_per_year,
                                                                                                                                                warncap.max_accrual_per_year,
                                                                                                                                                rle.max_accrual_per_year)) THEN
                                                                                                    IIF(COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,
                                                                                                        rle.max_accrual_per_year) >
                                                                                                        aggr.prevyearsicktimeavailable,
                                                                                                    IIF(
                                                                                                    aggr.prevyearsicktimeavailable < 0,
                                                                                                      COALESCE(
                                                                                                      maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year, rle.max_accrual_per_year),
                                                                                                    COALESCE(maxreachedemp.max_accrual_per_year,
                                                                                                    warncap.max_accrual_per_year, rle.max_accrual_per_year) - (ISNULL(aggr.prevyearsicktimeavailable, 0)
                                                                                                    + ISNULL(sprocess.total_sick_time_availble, 0))), 0)
                                                                                                  ELSE
                                                                                                    aggr.calculated_sick_time
                                                                                                END
                                                                                            END)) AS totalsicktimeavailable,
=======
                CONVERT(DECIMAL(18, 6), CASE
                                          WHEN (rle.is_carry_on_rehire = 1
                                                AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, lastworkeddate)) > rle.rehired_days) THEN
                                            IIF(aggr.calculated_sick_time > COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,rle.max_accrual_per_year)
                                                AND COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,rle.max_accrual_per_year) > 0, COALESCE(maxreachedemp.max_accrual_per_year,warncap.max_accrual_per_year, rle.max_accrual_per_year),
                                            aggr.calculated_sick_time)

                                          WHEN COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,rle.max_accrual_per_year) > 0
                                               AND (maxreachedemp.total_sick_time_availble+IIF(/*this is for reduced work hours in adjustment batches*/aggr.Calculated_Sick_Time<0,aggr.Calculated_Sick_Time,0)+
                                                    + IIF( maxreachedemp.prev_year_sick_time_available < 0, 0, maxreachedemp.prev_year_sick_time_available) >=
                                                    COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,rle.max_accrual_per_year)) THEN
                                            0
                                          ELSE
                                            CASE
                                              WHEN COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,rle.max_accrual_per_year) > 0
                                                   AND (aggr.prevyearsicktimeavailable >= COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,rle.max_accrual_per_year)) THEN
                                                0
                                              WHEN COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,rle.max_accrual_per_year) > 0
                                                   AND (aggr.calculated_sick_time
                                                        + aggr.prevyearsicktimeavailable >= COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,rle.max_accrual_per_year)) THEN
                                                IIF(COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,rle.max_accrual_per_year) > aggr.prevyearsicktimeavailable,
                                                IIF(aggr.prevyearsicktimeavailable < 0, COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,rle.max_accrual_per_year),
                                                COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,rle.max_accrual_per_year) - (ISNULL(aggr.prevyearsicktimeavailable,0)
                                                +
                                                ISNULL(sprocess.total_sick_time_availble, 0))), 0)
                                              ELSE
                                                aggr.calculated_sick_time
                                            END
                                        END) AS totalsicktimeavailable,
>>>>>>> 16b1677131... revert 3714
                CASE
<<<<<<< HEAD
<<<<<<< HEAD
||||||| parent of bb0cd4f550... re 3711 changes for hot fixes
      SELECT     aggr.employeeaccrualid,
                 aggr.eoremployeeid,
                 aggr.clientid,
                 aggr.rule_id,
                 aggr.workstate,
                 aggr.city,
                 CASE
                   WHEN (sickRule.is_carry_on_rehire = 1
                         AND DATEDIFF(DAY, aggr.prevworkeddate, aggr.lastworkeddate) > sickRule.rehired_days) THEN
                     CAST(aggr.emptotalworkedhrs AS DECIMAL(10, 2))
                   ELSE
                     aggr.totalworkedhours
                 END AS totalworkedhours,
                 CONVERT(DECIMAL(18, 6), CASE
<<<<<<< HEAD
<<<<<<< HEAD
                                           WHEN (sickRule.is_carry_on_rehire = 1
                                                 AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, lastworkeddate)) > sickRule.rehired_days) THEN
                                             IIF(aggr.calculated_sick_time > aggr.max_accrual_per_year
                                                 AND aggr.max_accrual_per_year > 0, aggr.max_accrual_per_year, aggr.calculated_sick_time)
                                           WHEN aggr.max_accrual_per_year > 0
                                                AND (maxreachedemp.total_sick_time_availble
                                                     + IIF( maxreachedemp.prev_year_sick_time_available < 0, 0, maxreachedemp.prev_year_sick_time_available) >= aggr.max_accrual_per_year) THEN
||||||| parent of a02213c5d9... re 3714 sick Time Changes Moved to red gate folder
                                           WHEN CASE WHEN (sickRule.is_carry_on_rehire = 1 AND rgp.dg > sickRule.rehired_days) THEN 0 ELSE maxreachedemp.total_sick_time_availble END + IIF( CASE WHEN
                                                (sickRule.is_carry_on_rehire = 1 AND
                                                rgp.dg >
                                                sickRule.rehired_days) THEN 0 ELSE maxreachedemp.prev_year_sick_time_available END < 0, 0, CASE WHEN (sickRule.is_carry_on_rehire = 1 AND rgp.dg >
                                                sickRule.rehired_days)
                                                THEN 0 ELSE
                                                maxreachedemp.prev_year_sick_time_available END) >= maxreachedemp.max_accrual_per_year THEN
=======
                                           WHEN (sickRule.is_carry_on_rehire = 1
                                                 AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, lastworkeddate)) > sickRule.rehired_days) THEN
                                             IIF(aggr.calculated_sick_time > aggr.max_accrual_per_year
                                                 AND aggr.max_accrual_per_year > 0, aggr.max_accrual_per_year, aggr.calculated_sick_time)
                                           WHEN aggr.max_accrual_per_year > 0
                                                AND (maxreachedemp.total_sick_time_availble
                                                     + IIF( maxreachedemp.prev_year_sick_time_available < 0, 0, maxreachedemp.prev_year_sick_time_available) >= maxreachedemp.max_accrual_per_year) THEN
>>>>>>> a02213c5d9... re 3714 sick Time Changes Moved to red gate folder
||||||| parent of 65b7af96a5... re 3714 sick Time Changes Moved to red gate folder
                                           WHEN CASE WHEN (sickRule.is_carry_on_rehire = 1 AND rgp.dg > sickRule.rehired_days) THEN 0 ELSE maxreachedemp.total_sick_time_availble END + IIF( CASE WHEN
                                                (sickRule.is_carry_on_rehire = 1 AND
                                                rgp.dg >
                                                sickRule.rehired_days) THEN 0 ELSE maxreachedemp.prev_year_sick_time_available END < 0, 0, CASE WHEN (sickRule.is_carry_on_rehire = 1 AND rgp.dg >
                                                sickRule.rehired_days)
                                                THEN 0 ELSE
                                                maxreachedemp.prev_year_sick_time_available END) >= maxreachedemp.max_accrual_per_year THEN
=======
                                           WHEN (sickRule.is_carry_on_rehire = 1
                                                 AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, lastworkeddate)) > sickRule.rehired_days) THEN
                                             IIF(aggr.calculated_sick_time > aggr.max_accrual_per_year
                                                 AND aggr.max_accrual_per_year > 0, aggr.max_accrual_per_year, aggr.calculated_sick_time)
                                           WHEN aggr.max_accrual_per_year > 0
                                                AND (maxreachedemp.total_sick_time_availble
                                                     + IIF( maxreachedemp.prev_year_sick_time_available < 0, 0, maxreachedemp.prev_year_sick_time_available) >= maxreachedemp.max_accrual_per_year) THEN
>>>>>>> 65b7af96a5... re 3714 sick Time Changes Moved to red gate folder
                                             0
                                           ELSE
                                             CASE
                                               WHEN aggr.max_accrual_per_year > 0
                                                    AND (aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year) THEN
                                                 0
<<<<<<< HEAD
<<<<<<< HEAD
                                               WHEN sickRule.front_load_hours > 0
                                                    AND sickRule.front_load_hours < aggr.max_accrual_per_year THEN
                                                 IIF(aggr.prevyearsicktimeavailable > 0, (sickRule.front_load_hours - aggr.prevyearsicktimeavailable), sickRule.front_load_hours)
                                               WHEN aggr.max_accrual_per_year > 0
                                                    AND IIF(sickRule.front_load_hours > 0, sickRule.front_load_hours, aggr.calculated_sick_time)
                                                        + aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
||||||| parent of a02213c5d9... re 3714 sick Time Changes Moved to red gate folder
                                               WHEN sickRule.front_load_hours > 0
                                                    AND sickRule.front_load_hours < aggr.max_accrual_per_year THEN
                                                 IIF(aggr.prevyearsicktimeavailable > 0, (sickRule.front_load_hours - aggr.prevyearsicktimeavailable), sickRule.front_load_hours)
                                               WHEN IIF(sickRule.front_load_hours > 0, sickRule.front_load_hours, aggr.calculated_sick_time)
                                                    + aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
=======
                                               WHEN aggr.max_accrual_per_year > 0
                                                    AND (aggr.calculated_sick_time
                                                         + aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year) THEN
>>>>>>> a02213c5d9... re 3714 sick Time Changes Moved to red gate folder
||||||| parent of 65b7af96a5... re 3714 sick Time Changes Moved to red gate folder
                                               WHEN sickRule.front_load_hours > 0
                                                    AND sickRule.front_load_hours < aggr.max_accrual_per_year THEN
                                                 IIF(aggr.prevyearsicktimeavailable > 0, (sickRule.front_load_hours - aggr.prevyearsicktimeavailable), sickRule.front_load_hours)
                                               WHEN IIF(sickRule.front_load_hours > 0, sickRule.front_load_hours, aggr.calculated_sick_time)
                                                    + aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
=======
                                               WHEN aggr.max_accrual_per_year > 0
                                                    AND (aggr.calculated_sick_time
                                                         + aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year) THEN
>>>>>>> 65b7af96a5... re 3714 sick Time Changes Moved to red gate folder
                                                 IIF(aggr.max_accrual_per_year > aggr.prevyearsicktimeavailable, IIF(aggr.prevyearsicktimeavailable < 0, aggr.max_accrual_per_year,
                                                                                                                 aggr.max_accrual_per_year - aggr.prevyearsicktimeavailable),
                                                 0)
                                               ELSE
                                                 aggr.calculated_sick_time
                                             END
                                         END) AS totalsicktimeavailable,
                 /* CONVERT(DECIMAL(18, 6), CASE
                                            WHEN CASE WHEN (sickRule.is_carry_on_rehire = 1 AND rgp.dg > sickRule.rehired_days) THEN 0 ELSE maxreachedemp.total_sick_time_availble END + IIF( CASE WHEN
                                                 (sickRule.is_carry_on_rehire = 1 AND
                                                 rgp.dg >
                                                 sickRule.rehired_days) THEN 0 ELSE maxreachedemp.prev_year_sick_time_available END < 0, 0, CASE WHEN (sickRule.is_carry_on_rehire = 1 AND rgp.dg >
                                                 sickRule.rehired_days)
                                                 THEN 0 ELSE
                                                 maxreachedemp.prev_year_sick_time_available END) >= maxreachedemp.max_accrual_per_year THEN
                                              0
                                            ELSE
                                              CASE
                                                WHEN aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
                                                  0
                                                WHEN sickRule.front_load_hours > 0
                                                     AND sickRule.front_load_hours < aggr.max_accrual_per_year THEN
                                                  IIF(aggr.prevyearsicktimeavailable > 0, (sickRule.front_load_hours - aggr.prevyearsicktimeavailable), sickRule.front_load_hours)
                                                WHEN IIF(sickRule.front_load_hours > 0, sickRule.front_load_hours, aggr.calculated_sick_time)
                                                     + aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
                                                  IIF(aggr.max_accrual_per_year > aggr.prevyearsicktimeavailable, IIF(aggr.prevyearsicktimeavailable < 0, aggr.max_accrual_per_year,
                                                                                                                  aggr.max_accrual_per_year - aggr.prevyearsicktimeavailable),
                                                  0)
                                                ELSE
                                                  IIF(sickRule.front_load_hours > 0, sickRule.front_load_hours, aggr.calculated_sick_time)
                                              END
                                          END) AS totalsicktimeavailable,*/
                 CASE
                   WHEN (sickRule.is_carry_on_rehire = 1
                         AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > sickRule.rehired_days) THEN
                     aggr.currentworkdays
                   ELSE
                     aggr.employeeworkdays
                 END AS employeeworkdays,
                 aggr.lastworkeddate,
                 aggr.lastpaiddate,
                 CONVERT(DECIMAL(18, 6), CASE
                                           WHEN (sickRule.is_carry_on_rehire = 1
                                                 AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > sickRule.rehired_days) THEN
                                             currentsicktimetaken
                                           ELSE
                                             totalsicktimetaken
                                         END) AS totalsicktimetaken,
                 sickRule.max_accrual_per_year,
                 currenttotal,
                 CONVERT(DECIMAL(18, 6), CASE
                                           WHEN (sickRule.is_carry_on_rehire = 1
                                                 AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > sickRule.rehired_days) THEN
                                             0
                                           ELSE
                                             aggr.prevyearsicktimeavailable
                                         END) AS prevyearsicktimeavailable,
                 CASE
<<<<<<< HEAD
<<<<<<< HEAD
                   WHEN ISNULL(sickRule.front_load_hours, 0) > 0 THEN -- Front Load hours
                     1
                   WHEN ((sickRule.employee_min_work_hours > 0
                          AND aggr.totalworkedhours + aggr.prevhours < sickRule.employee_min_work_hours) -- min work hours
                          OR (sickRule.employee_min_work_days > 0
                              AND aggr.employeeworkdays < sickRule.employee_min_work_days) -- min work Days
                          OR (sickRule.wait_period_days > 0
                              AND DATEDIFF(DAY, aggr.firstworkeddate, GETDATE()) < sickRule.wait_period_days)--Wait period
                        )
||||||| parent of a02213c5d9... re 3714 sick Time Changes Moved to red gate folder
                   WHEN ((aggr.totalworkedhours + aggr.prevhours < sickRule.employee_min_work_hours -- min work hours
                           OR aggr.employeeworkdays < sickRule.employee_min_work_days -- min work Days
                           OR DATEDIFF(DAY, aggr.firstworkeddate, GETDATE()) < sickRule.wait_period_days--Wait period
                         )
                         AND aggr.previs_eligible = 0)
=======
                   WHEN ISNULL(sickRule.front_load_hours, 0) > 0 THEN -- Front Load hours
                     1
                   WHEN (aggr.totalworkedhours + aggr.prevhours < sickRule.employee_min_work_hours -- min work hours
                          OR aggr.employeeworkdays < sickRule.employee_min_work_days -- min work Days
                          OR DATEDIFF(DAY, aggr.firstworkeddate, GETDATE()) < sickRule.wait_period_days--Wait period
                        )
>>>>>>> a02213c5d9... re 3714 sick Time Changes Moved to red gate folder
||||||| parent of 65b7af96a5... re 3714 sick Time Changes Moved to red gate folder
                   WHEN ((aggr.totalworkedhours + aggr.prevhours < sickRule.employee_min_work_hours -- min work hours
                           OR aggr.employeeworkdays < sickRule.employee_min_work_days -- min work Days
                           OR DATEDIFF(DAY, aggr.firstworkeddate, GETDATE()) < sickRule.wait_period_days--Wait period
                         )
                         AND aggr.previs_eligible = 0)
=======
                   WHEN ISNULL(sickRule.front_load_hours, 0) > 0 THEN -- Front Load hours
                     1
                   WHEN (aggr.totalworkedhours + aggr.prevhours < sickRule.employee_min_work_hours -- min work hours
                          OR aggr.employeeworkdays < sickRule.employee_min_work_days -- min work Days
                          OR DATEDIFF(DAY, aggr.firstworkeddate, GETDATE()) < sickRule.wait_period_days--Wait period
                        )
>>>>>>> 65b7af96a5... re 3714 sick Time Changes Moved to red gate folder
                         OR ((sickRule.is_carry_on_rehire = 1)
                             AND rgp.dg > sickRule.rehired_days) THEN -- Rehire days
                     0
                   ELSE
                     1
                 END AS isEligible,
                 0 AS partialHours,
                 CASE
                   WHEN (sickRule.is_carry_on_rehire = 1
                         AND rgp.dg > sickRule.rehired_days) THEN
                     1
                   ELSE
                     0
                 END AS isRehire
      INTO       #tmp_final_data
      FROM       #tmp_aagrt aggr
      JOIN       CapsPay.Sick_Time_Accrual_Rule rle ON rle.rule_id = aggr.rule_id
                                                       AND rle.is_deleted = 0
                                                       AND rle.is_deleted = 0
                                                       AND rle.is_active = 1
      LEFT JOIN  #tmp_for_rehiregapcheck rgp ON aggr.eoremployeeid = rgp.eor_employee_id
                                                AND rgp.client_id = aggr.clientid
                                                AND aggr.rule_id = rgp.rule_id
      INNER JOIN #tmp_sick_time_details sickRule ON sickRule.clientid = aggr.clientid
                                                    AND sickRule.eoremployeeid = aggr.eoremployeeid
                                                    AND sickRule.workstate = aggr.workstate
                                                    AND sickRule.city = aggr.city
      LEFT JOIN  (SELECT DISTINCT
                         sp.client_id,
                         sp.eor_employee_id,
                         sp.rule_id,
                         sp.total_sick_time_availble,
                         sp.total_sick_time_taken,
                         sp.prev_year_sick_time_available,
                         sr.max_accrual_per_year
                  FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data sp
                  JOIN   (SELECT sph.client_id,
                                 sph.eor_employee_id,
                                 sph.rule_id,
                                 MAX(sph.processeed_history_id) AS Processeed_History_Id
                          FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data sph
                          WHERE  YEAR(sph.last_worked_date) = (SELECT CASE
                                                                        WHEN iteration = 1
                                                                             AND prev_data = 1 THEN
                                                                          preyear
                                                                        ELSE
                                                                          curyear
                                                                      END
                                                               FROM   #tmpyear)
                          GROUP  BY
                           sph.client_id,
                           sph.eor_employee_id,
                           sph.rule_id) AS a ON a.processeed_history_id = sp.processeed_history_id
                  JOIN   CapsPay.Sick_Time_Accrual_Rule sr ON sr.rule_id = sp.rule_id
                                                              AND sr.is_deleted = 0
                                                              AND sr.is_active = 1) AS maxreachedemp ON maxreachedemp.client_id = aggr.clientid
                                                                                                        AND maxreachedemp.eor_employee_id = aggr.eoremployeeid
                                                                                                        AND maxreachedemp.rule_id = aggr.rule_id;
=======
      SELECT     aggr.employeeaccrualid,
                 aggr.eoremployeeid,
                 aggr.clientid,
                 aggr.rule_id,
                 aggr.workstate,
                 aggr.city,
                 CASE
                   WHEN (sickRule.is_carry_on_rehire = 1
                         AND DATEDIFF(DAY, aggr.prevworkeddate, aggr.lastworkeddate) > sickRule.rehired_days) THEN
                     CAST(aggr.emptotalworkedhrs AS DECIMAL(10, 2))
                   ELSE
                     aggr.totalworkedhours
                 END AS totalworkedhours,
                 CONVERT(DECIMAL(18, 6), CASE
                                           WHEN (sickRule.is_carry_on_rehire = 1
                                                 AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, lastworkeddate)) > sickRule.rehired_days) THEN
                                             IIF(aggr.calculated_sick_time > aggr.max_accrual_per_year
                                                 AND aggr.max_accrual_per_year > 0, aggr.max_accrual_per_year, aggr.calculated_sick_time)
                                           WHEN aggr.max_accrual_per_year > 0
                                                AND (maxreachedemp.total_sick_time_availble
                                                     + IIF( maxreachedemp.prev_year_sick_time_available < 0, 0, maxreachedemp.prev_year_sick_time_available) >= maxreachedemp.max_accrual_per_year) THEN
                                             0
                                           ELSE
                                             CASE
                                               WHEN aggr.max_accrual_per_year > 0
                                                    AND (aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year) THEN
                                                 0
                                               WHEN sickRule.front_load_hours > 0
                                                    AND sickRule.front_load_hours < aggr.max_accrual_per_year THEN
                                                 IIF(aggr.prevyearsicktimeavailable > 0, (sickRule.front_load_hours - aggr.prevyearsicktimeavailable), sickRule.front_load_hours)
                                               WHEN aggr.max_accrual_per_year > 0
                                                    AND IIF(sickRule.front_load_hours > 0, sickRule.front_load_hours, aggr.calculated_sick_time)
                                                        + aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
                                                 IIF(aggr.max_accrual_per_year > aggr.prevyearsicktimeavailable, IIF(aggr.prevyearsicktimeavailable < 0, aggr.max_accrual_per_year,
                                                                                                                 aggr.max_accrual_per_year - aggr.prevyearsicktimeavailable),
                                                 0)
                                               ELSE
                                                 IIF(sickRule.front_load_hours > 0, sickRule.front_load_hours, aggr.calculated_sick_time)
                                             END
                                         END) AS totalsicktimeavailable,
                 /* CONVERT(DECIMAL(18, 6), CASE
                                            WHEN CASE WHEN (sickRule.is_carry_on_rehire = 1 AND rgp.dg > sickRule.rehired_days) THEN 0 ELSE maxreachedemp.total_sick_time_availble END + IIF( CASE WHEN
                                                 (sickRule.is_carry_on_rehire = 1 AND
                                                 rgp.dg >
                                                 sickRule.rehired_days) THEN 0 ELSE maxreachedemp.prev_year_sick_time_available END < 0, 0, CASE WHEN (sickRule.is_carry_on_rehire = 1 AND rgp.dg >
                                                 sickRule.rehired_days)
                                                 THEN 0 ELSE
                                                 maxreachedemp.prev_year_sick_time_available END) >= maxreachedemp.max_accrual_per_year THEN
                                              0
                                            ELSE
                                              CASE
                                                WHEN aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
                                                  0
                                                WHEN sickRule.front_load_hours > 0
                                                     AND sickRule.front_load_hours < aggr.max_accrual_per_year THEN
                                                  IIF(aggr.prevyearsicktimeavailable > 0, (sickRule.front_load_hours - aggr.prevyearsicktimeavailable), sickRule.front_load_hours)
                                                WHEN IIF(sickRule.front_load_hours > 0, sickRule.front_load_hours, aggr.calculated_sick_time)
                                                     + aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
                                                  IIF(aggr.max_accrual_per_year > aggr.prevyearsicktimeavailable, IIF(aggr.prevyearsicktimeavailable < 0, aggr.max_accrual_per_year,
                                                                                                                  aggr.max_accrual_per_year - aggr.prevyearsicktimeavailable),
                                                  0)
                                                ELSE
                                                  IIF(sickRule.front_load_hours > 0, sickRule.front_load_hours, aggr.calculated_sick_time)
                                              END
                                          END) AS totalsicktimeavailable,*/
                 CASE
                   WHEN (sickRule.is_carry_on_rehire = 1
                         AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > sickRule.rehired_days) THEN
                     aggr.currentworkdays
                   ELSE
                     aggr.employeeworkdays
                 END AS employeeworkdays,
                 aggr.lastworkeddate,
                 aggr.lastpaiddate,
                 CONVERT(DECIMAL(18, 6), CASE
                                           WHEN (sickRule.is_carry_on_rehire = 1
                                                 AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > sickRule.rehired_days) THEN
                                             currentsicktimetaken
                                           ELSE
                                             totalsicktimetaken
                                         END) AS totalsicktimetaken,
                 sickRule.max_accrual_per_year,
                 currenttotal,
                 CONVERT(DECIMAL(18, 6), CASE
                                           WHEN (sickRule.is_carry_on_rehire = 1
                                                 AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > sickRule.rehired_days) THEN
                                             0
                                           ELSE
                                             aggr.prevyearsicktimeavailable
                                         END) AS prevyearsicktimeavailable,
                 CASE
                   WHEN ISNULL(sickRule.front_load_hours, 0) > 0 THEN -- Front Load hours
                     1
                   WHEN (aggr.totalworkedhours + aggr.prevhours < sickRule.employee_min_work_hours -- min work hours
                          OR aggr.employeeworkdays < sickRule.employee_min_work_days -- min work Days
                          OR DATEDIFF(DAY, aggr.firstworkeddate, GETDATE()) < sickRule.wait_period_days--Wait period
                        )
                         OR ((sickRule.is_carry_on_rehire = 1)
                             AND rgp.dg > sickRule.rehired_days) THEN -- Rehire days
                     0
                   ELSE
                     1
                 END AS isEligible,
                 0 AS partialHours,
                 CASE
                   WHEN (sickRule.is_carry_on_rehire = 1
                         AND rgp.dg > sickRule.rehired_days) THEN
                     1
                   ELSE
                     0
                 END AS isRehire
      INTO       #tmp_final_data
      FROM       #tmp_aagrt aggr
      JOIN       CapsPay.Sick_Time_Accrual_Rule rle ON rle.rule_id = aggr.rule_id
                                                       AND rle.is_deleted = 0
                                                       AND rle.is_deleted = 0
                                                       AND rle.is_active = 1
      LEFT JOIN  #tmp_for_rehiregapcheck rgp ON aggr.eoremployeeid = rgp.eor_employee_id
                                                AND rgp.client_id = aggr.clientid
                                                AND aggr.rule_id = rgp.rule_id
      INNER JOIN #tmp_sick_time_details sickRule ON sickRule.clientid = aggr.clientid
                                                    AND sickRule.eoremployeeid = aggr.eoremployeeid
                                                    AND sickRule.workstate = aggr.workstate
                                                    AND sickRule.city = aggr.city
      LEFT JOIN  (SELECT DISTINCT
                         sp.client_id,
                         sp.eor_employee_id,
                         sp.rule_id,
                         sp.total_sick_time_availble,
                         sp.total_sick_time_taken,
                         sp.prev_year_sick_time_available,
                         sr.max_accrual_per_year
                  FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data sp
                  JOIN   (SELECT sph.client_id,
                                 sph.eor_employee_id,
                                 sph.rule_id,
                                 MAX(sph.processeed_history_id) AS Processeed_History_Id
                          FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data sph
                          WHERE  YEAR(sph.last_worked_date) = (SELECT CASE
                                                                        WHEN iteration = 1
                                                                             AND prev_data = 1 THEN
                                                                          preyear
                                                                        ELSE
                                                                          curyear
                                                                      END
                                                               FROM   #tmpyear)
                          GROUP  BY
                           sph.client_id,
                           sph.eor_employee_id,
                           sph.rule_id) AS a ON a.processeed_history_id = sp.processeed_history_id
                  JOIN   CapsPay.Sick_Time_Accrual_Rule sr ON sr.rule_id = sp.rule_id
                                                              AND sr.is_deleted = 0
                                                              AND sr.is_active = 1) AS maxreachedemp ON maxreachedemp.client_id = aggr.clientid
                                                                                                        AND maxreachedemp.eor_employee_id = aggr.eoremployeeid
                                                                                                        AND maxreachedemp.rule_id = aggr.rule_id;
>>>>>>> bb0cd4f550... re 3711 changes for hot fixes
||||||| parent of 74fb353597... re #3714 #3711 Reverted Changes
      SELECT     aggr.employeeaccrualid,
                 aggr.eoremployeeid,
                 aggr.clientid,
                 aggr.rule_id,
                 aggr.workstate,
                 aggr.city,
                 CASE
                   WHEN (sickRule.is_carry_on_rehire = 1
                         AND DATEDIFF(DAY, aggr.prevworkeddate, aggr.lastworkeddate) > sickRule.rehired_days) THEN
                     CAST(aggr.emptotalworkedhrs AS DECIMAL(10, 2))
                   ELSE
                     aggr.totalworkedhours
                 END AS totalworkedhours,
                 CONVERT(DECIMAL(18, 6), CASE
                                           WHEN (sickRule.is_carry_on_rehire = 1
                                                 AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, lastworkeddate)) > sickRule.rehired_days) THEN
                                             IIF(aggr.calculated_sick_time > aggr.max_accrual_per_year
                                                 AND aggr.max_accrual_per_year > 0, aggr.max_accrual_per_year, aggr.calculated_sick_time)
                                           WHEN aggr.max_accrual_per_year > 0
                                                AND (maxreachedemp.total_sick_time_availble
                                                     + IIF( maxreachedemp.prev_year_sick_time_available < 0, 0, maxreachedemp.prev_year_sick_time_available) >= aggr.max_accrual_per_year) THEN
                                             0
                                           ELSE
                                             CASE
                                               WHEN aggr.max_accrual_per_year > 0
                                                    AND (aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year) THEN
                                                 0
                                               WHEN sickRule.front_load_hours > 0
                                                    AND sickRule.front_load_hours < aggr.max_accrual_per_year THEN
                                                 IIF(aggr.prevyearsicktimeavailable > 0, (sickRule.front_load_hours - aggr.prevyearsicktimeavailable), sickRule.front_load_hours)
                                               WHEN aggr.max_accrual_per_year > 0
                                                    AND IIF(sickRule.front_load_hours > 0, sickRule.front_load_hours, aggr.calculated_sick_time)
                                                        + aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
                                                 IIF(aggr.max_accrual_per_year > aggr.prevyearsicktimeavailable, IIF(aggr.prevyearsicktimeavailable < 0, aggr.max_accrual_per_year,
                                                                                                                 aggr.max_accrual_per_year - aggr.prevyearsicktimeavailable),
                                                 0)
                                               ELSE
                                                 IIF(sickRule.front_load_hours > 0, sickRule.front_load_hours, aggr.calculated_sick_time)
                                             END
                                         END) AS totalsicktimeavailable,
                 /* CONVERT(DECIMAL(18, 6), CASE
                                            WHEN CASE WHEN (sickRule.is_carry_on_rehire = 1 AND rgp.dg > sickRule.rehired_days) THEN 0 ELSE maxreachedemp.total_sick_time_availble END + IIF( CASE WHEN
                                                 (sickRule.is_carry_on_rehire = 1 AND
                                                 rgp.dg >
                                                 sickRule.rehired_days) THEN 0 ELSE maxreachedemp.prev_year_sick_time_available END < 0, 0, CASE WHEN (sickRule.is_carry_on_rehire = 1 AND rgp.dg >
                                                 sickRule.rehired_days)
                                                 THEN 0 ELSE
                                                 maxreachedemp.prev_year_sick_time_available END) >= maxreachedemp.max_accrual_per_year THEN
                                              0
                                            ELSE
                                              CASE
                                                WHEN aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
                                                  0
                                                WHEN sickRule.front_load_hours > 0
                                                     AND sickRule.front_load_hours < aggr.max_accrual_per_year THEN
                                                  IIF(aggr.prevyearsicktimeavailable > 0, (sickRule.front_load_hours - aggr.prevyearsicktimeavailable), sickRule.front_load_hours)
                                                WHEN IIF(sickRule.front_load_hours > 0, sickRule.front_load_hours, aggr.calculated_sick_time)
                                                     + aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
                                                  IIF(aggr.max_accrual_per_year > aggr.prevyearsicktimeavailable, IIF(aggr.prevyearsicktimeavailable < 0, aggr.max_accrual_per_year,
                                                                                                                  aggr.max_accrual_per_year - aggr.prevyearsicktimeavailable),
                                                  0)
                                                ELSE
                                                  IIF(sickRule.front_load_hours > 0, sickRule.front_load_hours, aggr.calculated_sick_time)
                                              END
                                          END) AS totalsicktimeavailable,*/
                 CASE
                   WHEN (sickRule.is_carry_on_rehire = 1
                         AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > sickRule.rehired_days) THEN
                     aggr.currentworkdays
                   ELSE
                     aggr.employeeworkdays
                 END AS employeeworkdays,
                 aggr.lastworkeddate,
                 aggr.lastpaiddate,
                 CONVERT(DECIMAL(18, 6), CASE
                                           WHEN (sickRule.is_carry_on_rehire = 1
                                                 AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > sickRule.rehired_days) THEN
                                             currentsicktimetaken
                                           ELSE
                                             totalsicktimetaken
                                         END) AS totalsicktimetaken,
                 sickRule.max_accrual_per_year,
                 currenttotal,
                 CONVERT(DECIMAL(18, 6), CASE
                                           WHEN (sickRule.is_carry_on_rehire = 1
                                                 AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > sickRule.rehired_days) THEN
                                             0
                                           ELSE
                                             aggr.prevyearsicktimeavailable
                                         END) AS prevyearsicktimeavailable,
                 CASE
                   WHEN ISNULL(sickRule.front_load_hours, 0) > 0 THEN -- Front Load hours
                     1
                   WHEN ((sickRule.employee_min_work_hours > 0
                          AND aggr.totalworkedhours + aggr.prevhours < sickRule.employee_min_work_hours) -- min work hours
                          OR (sickRule.employee_min_work_days > 0
                              AND aggr.employeeworkdays < sickRule.employee_min_work_days) -- min work Days
                          OR (sickRule.wait_period_days > 0
                              AND DATEDIFF(DAY, aggr.firstworkeddate, GETDATE()) < sickRule.wait_period_days)--Wait period
                        )
                         OR ((sickRule.is_carry_on_rehire = 1)
                             AND rgp.dg > sickRule.rehired_days) THEN -- Rehire days
                     0
                   ELSE
                     1
                 END AS isEligible,
                 0 AS partialHours,
                 CASE
                   WHEN (sickRule.is_carry_on_rehire = 1
                         AND rgp.dg > sickRule.rehired_days) THEN
                     1
                   ELSE
                     0
                 END AS isRehire
      INTO       #tmp_final_data
      FROM       #tmp_aagrt aggr
      JOIN       CapsPay.Sick_Time_Accrual_Rule rle ON rle.rule_id = aggr.rule_id
                                                       AND rle.is_deleted = 0
                                                       AND rle.is_deleted = 0
                                                       AND rle.is_active = 1
      LEFT JOIN  #tmp_for_rehiregapcheck rgp ON aggr.eoremployeeid = rgp.eor_employee_id
                                                AND rgp.client_id = aggr.clientid
                                                AND aggr.rule_id = rgp.rule_id
      INNER JOIN #tmp_sick_time_details sickRule ON sickRule.clientid = aggr.clientid
                                                    AND sickRule.eoremployeeid = aggr.eoremployeeid
                                                    AND sickRule.workstate = aggr.workstate
                                                    AND sickRule.city = aggr.city
      LEFT JOIN  (SELECT DISTINCT
                         sp.client_id,
                         sp.eor_employee_id,
                         sp.rule_id,
                         sp.total_sick_time_availble,
                         sp.total_sick_time_taken,
                         sp.prev_year_sick_time_available,
                         sr.max_accrual_per_year
                  FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data sp
                  JOIN   (SELECT sph.client_id,
                                 sph.eor_employee_id,
                                 sph.rule_id,
                                 MAX(sph.processeed_history_id) AS Processeed_History_Id
                          FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data sph
                          WHERE  YEAR(sph.last_worked_date) = (SELECT CASE
                                                                        WHEN iteration = 1
                                                                             AND prev_data = 1 THEN
                                                                          preyear
                                                                        ELSE
                                                                          curyear
                                                                      END
                                                               FROM   #tmpyear)
                          GROUP  BY
                           sph.client_id,
                           sph.eor_employee_id,
                           sph.rule_id) AS a ON a.processeed_history_id = sp.processeed_history_id
                  JOIN   CapsPay.Sick_Time_Accrual_Rule sr ON sr.rule_id = sp.rule_id
                                                              AND sr.is_deleted = 0
                                                              AND sr.is_active = 1) AS maxreachedemp ON maxreachedemp.client_id = aggr.clientid
                                                                                                        AND maxreachedemp.eor_employee_id = aggr.eoremployeeid
                                                                                                        AND maxreachedemp.rule_id = aggr.rule_id;
=======
      SELECT    aggr.employeeaccrualid,
                eoremployeeid,
                clientid,
                aggr.rule_id,
                workstate,
                aggr.city,
                CASE
                  WHEN (rle.is_carry_on_rehire = 1
                        AND DATEDIFF(DAY, aggr.prevworkeddate, aggr.lastworkeddate) > rle.rehired_days) THEN
                    CAST(aggr.emptotalworkedhrs AS DECIMAL(10, 2))
                  ELSE
                    aggr.totalworkedhours
                END AS totalworkedhours,
                CONVERT(DECIMAL(18, 6), CASE
                                          WHEN aggr.max_accrual_per_year > 0
                                               AND (maxreachedemp.total_sick_time_availble
                                                    + IIF( maxreachedemp.prev_year_sick_time_available < 0, 0, maxreachedemp.prev_year_sick_time_available) >= maxreachedemp.max_accrual_per_year) THEN
                                            0
                                          ELSE
                                            CASE
                                              WHEN aggr.max_accrual_per_year > 0
                                                   AND (aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year) THEN
                                                0
                                              WHEN aggr.max_accrual_per_year > 0
                                                   AND (aggr.calculated_sick_time
                                                        + aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year) THEN
                                                IIF(aggr.max_accrual_per_year > aggr.prevyearsicktimeavailable, IIF(aggr.prevyearsicktimeavailable < 0, aggr.max_accrual_per_year,
                                                                                                                aggr.max_accrual_per_year - aggr.prevyearsicktimeavailable),
                                                0)
                                              ELSE
                                                aggr.calculated_sick_time
                                            END
                                        END) AS totalsicktimeavailable,
||||||| parent of 8a282d614a... 3711 effective date scenario
                CONVERT(DECIMAL(18, 6), IIF(rle.front_load_hours > 0, (CASE
                                                                         WHEN COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year) > 0
                                                                              AND rle.front_load_hours >= COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year) THEN
                                                                           COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year)
                                                                         ELSE
                                                                           rle.front_load_hours
                                                                       END), CASE
                                                                               WHEN (rle.is_carry_on_rehire = 1
                                                                                     AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > rle.rehired_days) THEN
                                                                                 IIF(aggr.calculated_sick_time > COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year)
                                                                                     AND COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year) > 0,
                                                                                 COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year),
                                                                                 aggr.calculated_sick_time)
                                                                               WHEN COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year) > 0
                                                                                    AND (maxreachedemp.total_sick_time_availble
                                                                                         + IIF(/*this is for reduced work hours in adjustment batches*/aggr.calculated_sick_time<0,
                                                                                         aggr.calculated_sick_time,
                                                                                         0) +
                                                                                         + IIF( maxreachedemp.prev_year_sick_time_available < 0, 0, maxreachedemp.prev_year_sick_time_available) >=
                                                                                         COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year)) THEN
                                                                                 0
                                                                               ELSE
                                                                                 CASE
                                                                                   WHEN COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year) > 0
                                                                                        AND (aggr.prevyearsicktimeavailable >= COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year))
                                                                                 THEN
                                                                                     0
                                                                                   WHEN COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year) > 0
                                                                                        AND (aggr.calculated_sick_time
                                                                                             + aggr.prevyearsicktimeavailable >= COALESCE(maxreachedemp.max_accrual_per_year,
                                                                                            aggr.max_accrual_per_year))
                                                                                 THEN
                                                                                     IIF(COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year) > aggr.prevyearsicktimeavailable,
                                                                                     IIF(aggr.prevyearsicktimeavailable < 0, COALESCE(
                                                                                     maxreachedemp.max_accrual_per_year,
                                                                                     aggr.max_accrual_per_year), COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year) - (
                                                                                     ISNULL(aggr.prevyearsicktimeavailable, 0)
                                                                                     + ISNULL(
                                                                                     sprocess.total_sick_time_availble, 0))), 0)
                                                                                   ELSE
                                                                                     aggr.calculated_sick_time
                                                                                 END
                                                                             END)) AS totalsicktimeavailable,
=======
                CONVERT(DECIMAL(18, 6), IIF(aggr.front_load_hours > 0, (CASE
                                                                         WHEN COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year) > 0
                                                                              AND aggr.front_load_hours >= COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year) THEN
                                                                           COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year)
                                                                         ELSE
                                                                           aggr.front_load_hours
                                                                       END), CASE
                                                                               WHEN (aggr.is_carry_on_rehire = 1
                                                                                     AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > aggr.rehired_days) THEN
                                                                                 IIF(aggr.calculated_sick_time > COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year)
                                                                                     AND COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year) > 0,
                                                                                 COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year),
                                                                                 aggr.calculated_sick_time)
                                                                               WHEN COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year) > 0
                                                                                    AND (maxreachedemp.total_sick_time_availble
                                                                                         + IIF(/*this is for reduced work hours in adjustment batches*/aggr.calculated_sick_time<0,
                                                                                         aggr.calculated_sick_time,
                                                                                         0) +
                                                                                         + IIF( maxreachedemp.prev_year_sick_time_available < 0, 0, maxreachedemp.prev_year_sick_time_available) >=
                                                                                         COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year)) THEN
                                                                                 0
                                                                               ELSE
                                                                                 CASE
                                                                                   WHEN COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year) > 0
                                                                                        AND (aggr.prevyearsicktimeavailable >= COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year))
                                                                                 THEN
                                                                                     0
                                                                                   WHEN COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year) > 0
                                                                                        AND (aggr.calculated_sick_time
                                                                                             + aggr.prevyearsicktimeavailable >= COALESCE(maxreachedemp.max_accrual_per_year,
                                                                                            aggr.max_accrual_per_year))
                                                                                 THEN
                                                                                     IIF(COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year) > aggr.prevyearsicktimeavailable,
                                                                                     IIF(aggr.prevyearsicktimeavailable < 0, COALESCE(
                                                                                     maxreachedemp.max_accrual_per_year,
                                                                                     aggr.max_accrual_per_year), COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year) - (
                                                                                     ISNULL(aggr.prevyearsicktimeavailable, 0)
                                                                                     + ISNULL(
                                                                                     sprocess.total_sick_time_availble, 0))), 0)
                                                                                   ELSE
                                                                                     aggr.calculated_sick_time
                                                                                 END
                                                                             END)) AS totalsicktimeavailable,
>>>>>>> 8a282d614a... 3711 effective date scenario
                CASE
<<<<<<< HEAD
                  WHEN (rle.is_carry_on_rehire = 1
                        AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, lastworkeddate)) > rle.rehired_days) THEN
||||||| parent of 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time

                  WHEN ((rle.is_carry_on_rehire = 1)
                                 AND rgp.dg > rle.rehired_days) THEN
=======
||||||| parent of 16b1677131... revert 3714
=======

>>>>>>> 16b1677131... revert 3714
                  WHEN ((rle.is_carry_on_rehire = 1)
<<<<<<< HEAD
                        AND rgp.dg > rle.rehired_days) THEN
>>>>>>> 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time
||||||| parent of 16b1677131... revert 3714
                        AND rgp.dg > rle.rehired_days) THEN
=======
                                 AND rgp.dg > rle.rehired_days) THEN
>>>>>>> 16b1677131... revert 3714
                    currentworkdays
||||||| parent of 8a282d614a... 3711 effective date scenario
                  WHEN ((rle.is_carry_on_rehire = 1)
                        AND rgp.dg > rle.rehired_days) THEN
                    aggr.currentworkdays
=======
                  WHEN ((aggr.is_carry_on_rehire = 1)
                        AND rgp.dg > aggr.rehired_days) THEN
                    aggr.currentworkdays
>>>>>>> 8a282d614a... 3711 effective date scenario
                  ELSE
                    employeeworkdays
                END AS employeeworkdays,
                lastworkeddate,
                lastpaiddate,
                CONVERT(DECIMAL(18, 6), CASE
<<<<<<< HEAD
                                          WHEN (rle.is_carry_on_rehire = 1
                                                AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, lastworkeddate)) > rle.rehired_days) THEN
                                            currentsicktimetaken
||||||| parent of 8a282d614a... 3711 effective date scenario
                                          WHEN (rle.is_carry_on_rehire = 1
                                                AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > rle.rehired_days) THEN
                                            aggr.currentsicktimetaken
=======
                                          WHEN (aggr.is_carry_on_rehire = 1
                                                AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > aggr.rehired_days) THEN
                                            aggr.currentsicktimetaken
>>>>>>> 8a282d614a... 3711 effective date scenario
                                          ELSE
                                            totalsicktimetaken
                                        END) AS totalsicktimetaken,
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
                rle.max_accrual_per_year,
||||||| parent of 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time
                COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,rle.max_accrual_per_year) AS max_accrual_per_year,
=======
                COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year, rle.max_accrual_per_year) AS max_accrual_per_year,
>>>>>>> 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time
||||||| parent of 16b1677131... revert 3714
                COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year, rle.max_accrual_per_year) AS max_accrual_per_year,
=======
                COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,rle.max_accrual_per_year) AS max_accrual_per_year,
>>>>>>> 16b1677131... revert 3714
                currenttotal,
<<<<<<< HEAD
                CONVERT(DECIMAL(18, 6), IIF(rle.front_load_hours > 0, 0, (CASE
                                                                            WHEN (rle.is_carry_on_rehire = 1
                                                                                  AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, lastworkeddate)) > rle.rehired_days) THEN
||||||| parent of 8a282d614a... 3711 effective date scenario
                COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year) AS max_accrual_per_year,
                aggr.currenttotal,
                CONVERT(DECIMAL(18, 6), IIF(rle.front_load_hours > 0, 0, (CASE
                                                                            WHEN (rle.is_carry_on_rehire = 1
                                                                                  AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > rle.rehired_days) THEN
=======
                COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year) AS max_accrual_per_year,
                aggr.currenttotal,
                CONVERT(DECIMAL(18, 6), IIF(aggr.front_load_hours > 0, 0, (CASE
                                                                            WHEN (aggr.is_carry_on_rehire = 1
                                                                                  AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > aggr.rehired_days) THEN
>>>>>>> 8a282d614a... 3711 effective date scenario
                                                                              0
                                                                            ELSE
                                                                              aggr.prevyearsicktimeavailable
                                                                          END))) AS prevyearsicktimeavailable,
||||||| parent of 16b1677131... revert 3714
                CONVERT(DECIMAL(18, 6), IIF(rle.front_load_hours > 0, 0, (CASE
                                                                            WHEN (rle.is_carry_on_rehire = 1
                                                                                  AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, lastworkeddate)) > rle.rehired_days) THEN
                                                                              0
                                                                            ELSE
                                                                              aggr.prevyearsicktimeavailable
                                                                          END))) AS prevyearsicktimeavailable,
=======
                CONVERT(DECIMAL(18, 6), CASE
                                          WHEN (rle.is_carry_on_rehire = 1
                                                AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, lastworkeddate)) > rle.rehired_days) THEN
                                            0
                                          ELSE
                                            aggr.prevyearsicktimeavailable
                                        END) AS prevyearsicktimeavailable,
>>>>>>> 16b1677131... revert 3714
                CASE
<<<<<<< HEAD
<<<<<<< HEAD
                  WHEN (aggr.totalworkedhours + aggr.prevhours < rle.employee_min_work_hours -- min work hours
                         OR aggr.employeeworkdays < rle.employee_min_work_days -- min work Days
                         OR DATEDIFF(DAY, aggr.firstworkeddate, GETDATE()) < rle.wait_period_days--Wait period
                       )
                        OR ((rle.is_carry_on_rehire = 1)
                            AND rgp.dg > rle.rehired_days) THEN -- Rehire days
||||||| parent of 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time
                  WHEN (rle.employee_min_work_hours > 0
                         OR rle.employee_min_work_days > 0
                         OR rle.wait_period_days > 0)
                       AND (((ISNULL(aggr.totalworkedhours,0) + ISNULL(aggr.prevhours,0) < rle.employee_min_work_hours) -- min work hours
                              OR (ISNULL(aggr.employeeworkdays,0) < rle.employee_min_work_days) -- min work Days
                              OR (DATEDIFF(DAY, aggr.firstworkeddate, GETDATE()) < rle.wait_period_days)--Wait period
                            )) THEN -- Rehire days
=======
                  WHEN (rle.employee_min_work_hours > 0
                         OR rle.employee_min_work_days > 0
                         OR rle.wait_period_days > 0)
||||||| parent of 8a282d614a... 3711 effective date scenario
                  WHEN (rle.employee_min_work_hours > 0
                         OR rle.employee_min_work_days > 0
                         OR rle.wait_period_days > 0)
<<<<<<< HEAD
=======
                  WHEN (aggr.employee_min_work_hours > 0
                         OR aggr.employee_min_work_days > 0
                         OR aggr.wait_period_days > 0)
>>>>>>> 8a282d614a... 3711 effective date scenario
                       AND ((ISNULL(aggr.totalworkedhours, 0)
                             + ISNULL(aggr.prevhours, 0) < aggr.employee_min_work_hours) -- min work hours
                             OR (ISNULL(aggr.employeeworkdays, 0) < aggr.employee_min_work_days) -- min work Days
                             OR (DATEDIFF(DAY, aggr.firstworkeddate, GETDATE()) < aggr.wait_period_days)--Wait period					   
                           )
<<<<<<< HEAD
<<<<<<< HEAD
                       AND (rle.front_load_hours IS NULL
                            AND rle.front_load_hours <= 0) THEN -- Rehire days
>>>>>>> 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time
||||||| parent of ba6c61e465... re #3714 #3711 Implemneted Front load hours
                       AND (rle.front_load_hours IS NULL
                            AND rle.front_load_hours <= 0) THEN -- Rehire days
=======
                       AND (rle.isforceeligibility = 0) THEN -- Rehire days
>>>>>>> ba6c61e465... re #3714 #3711 Implemneted Front load hours
||||||| parent of 8a282d614a... 3711 effective date scenario
                       AND (rle.isforceeligibility = 0) THEN -- Rehire days
=======
                       AND (aggr.isforceeligibility = 0) THEN -- Rehire days
>>>>>>> 8a282d614a... 3711 effective date scenario
||||||| parent of 16b1677131... revert 3714
                       AND ((ISNULL(aggr.totalworkedhours, 0)
                             + ISNULL(aggr.prevhours, 0) < rle.employee_min_work_hours) -- min work hours
                             OR (ISNULL(aggr.employeeworkdays, 0) < rle.employee_min_work_days) -- min work Days
                             OR (DATEDIFF(DAY, aggr.firstworkeddate, GETDATE()) < rle.wait_period_days)--Wait period					   
                           )
                       AND (rle.isforceeligibility = 0) THEN -- Rehire days
=======
                       AND (((ISNULL(aggr.totalworkedhours,0) + ISNULL(aggr.prevhours,0) < rle.employee_min_work_hours) -- min work hours
                              OR (ISNULL(aggr.employeeworkdays,0) < rle.employee_min_work_days) -- min work Days
                              OR (DATEDIFF(DAY, aggr.firstworkeddate, GETDATE()) < rle.wait_period_days)--Wait period
                            )) THEN -- Rehire days
>>>>>>> 16b1677131... revert 3714
                    0
                  ELSE
                    1
                END AS isEligible,
                0 AS partialHours,
<<<<<<< HEAD
<<<<<<< HEAD
                CASE
                  WHEN (rle.is_carry_on_rehire = 1
                        AND rgp.dg > rle.rehired_days) THEN
                    1
                  ELSE
                    0
                END AS isRehire
||||||| parent of 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time
               CASE WHEN (   rle.Is_Carry_On_Rehire = 1
                             AND DATEDIFF(
                                             DAY ,
                                             aggr.prevWorkedDate,
                                             ISNULL(
                                                       rgp.first_start_date ,
                                                       lastWorkedDate
                                                   )
                                         ) > rle.Rehired_Days
                         ) THEN 1
                    ELSE 0
               END AS isRehire,
			                  CASE WHEN ((rle.is_carry_on_rehire = 1)
                                 AND rgp.dg > rle.rehired_days
                         ) THEN aggr.rehireDate ELSE NULL END AS rehireDate
=======
                CASE
<<<<<<< HEAD
                  WHEN (rle.is_carry_on_rehire = 1
                        AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, lastworkeddate)) > rle.rehired_days) THEN
||||||| parent of 8a282d614a... 3711 effective date scenario
                  WHEN (rle.is_carry_on_rehire = 1
                        AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > rle.rehired_days) THEN
=======
                  WHEN (aggr.is_carry_on_rehire = 1
                        AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > aggr.rehired_days) THEN
>>>>>>> 8a282d614a... 3711 effective date scenario
                    1
                  ELSE
                    0
                END AS isRehire,
                CASE
                  WHEN ((aggr.is_carry_on_rehire = 1)
                        AND rgp.dg > aggr.rehired_days) THEN
                    aggr.rehiredate
                  ELSE
                    NULL
<<<<<<< HEAD
                END AS rehireDate
>>>>>>> 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time
||||||| parent of 16b1677131... revert 3714
                CASE
                  WHEN (rle.is_carry_on_rehire = 1
                        AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, lastworkeddate)) > rle.rehired_days) THEN
                    1
                  ELSE
                    0
                END AS isRehire,
                CASE
                  WHEN ((rle.is_carry_on_rehire = 1)
                        AND rgp.dg > rle.rehired_days) THEN
                    aggr.rehiredate
                  ELSE
                    NULL
                END AS rehireDate
=======
               CASE WHEN (   rle.Is_Carry_On_Rehire = 1
                             AND DATEDIFF(
                                             DAY ,
                                             aggr.prevWorkedDate,
                                             ISNULL(
                                                       rgp.first_start_date ,
                                                       lastWorkedDate
                                                   )
                                         ) > rle.Rehired_Days
                         ) THEN 1
                    ELSE 0
               END AS isRehire,
			                  CASE WHEN ((rle.is_carry_on_rehire = 1)
                                 AND rgp.dg > rle.rehired_days
                         ) THEN aggr.rehireDate ELSE NULL END AS rehireDate
>>>>>>> 16b1677131... revert 3714
      INTO      #tmp_final_data
||||||| parent of 8a282d614a... 3711 effective date scenario
                END AS rehireDate,
                rle.is_balance_carry_over,
                rle.balance_carry_over_cap
      INTO      #tmp_f_data
=======
                END AS rehireDate,
                aggr.is_balance_carry_over,
                aggr.balance_carry_over_cap,
				aggr.employee_min_work_hours,
				aggr.employee_min_work_days,
				aggr.is_carry_on_rehire,
				aggr.rehired_days,
				aggr.wait_period_days,
				aggr.front_load_hours,
				aggr.isforceeligibility,
             aggr.employee_min_weekly_work_hours,
             aggr.min_employees_count,
             aggr.max_employee_count,
             aggr.accrual_min_hours,
             aggr.accrual_rate,
             aggr.is_payout,
             aggr.is_show_on_check_stub,
             aggr.available_balance_cap
      INTO      #tmp_f_data
>>>>>>> 8a282d614a... 3711 effective date scenario
      FROM      #tmp_aagrt aggr
<<<<<<< HEAD
<<<<<<< HEAD
      JOIN      CapsPay.Sick_Time_Accrual_Rule rle ON rle.rule_id = aggr.rule_id
                                                      AND rle.is_deleted = 0
||||||| parent of 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time
      JOIN      #tmp_sick_accrual_rule rle ON rle.rule_id = aggr.rule_id
                                                      AND rle.is_deleted = 0 AND rle.Is_Active=1
      LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data sprocess ON aggr.clientid = sprocess.client_id
                                                                     AND aggr.eoremployeeid = sprocess.eor_employee_id
                                                                     AND sprocess.rule_id = aggr.rule_id
=======
      JOIN      #tmp_sick_accrual_rule rle ON rle.rule_id = aggr.rule_id
<<<<<<< HEAD
                                              AND rle.is_deleted = 0
                                              AND rle.is_active = 1
                                              AND (aggr.clientid = rle.clientid
                                                    OR rle.clientid = 0)
                                              AND (aggr.eoremployeeid = rle.eoremployeeid
                                                    OR rle.eoremployeeid = 0)
||||||| parent of 8a282d614a... 3711 effective date scenario
      JOIN      #tmp_sick_accrual_rule rle ON rle.rule_id = aggr.rule_id
                                              AND rle.is_deleted = 0
                                              AND rle.is_active = 1
                                              AND ((aggr.eoremployeeid = rle.eoremployeeid
                                                    AND aggr.clientid = rle.clientid
                                                    AND rle.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp aggr rule
                                                    OR (aggr.clientid = rle.clientid
                                                        AND rle.client_sick_time_rule_id IS NOT NULL) -- Client aggr rule
                                                    OR (rle.eoremployeeid IS NULL
                                                        AND rle.clientid IS NULL))-- Standard aggr rule
=======
      --JOIN      #tmp_sick_accrual_rule rle ON rle.rule_id = aggr.rule_id
      --                                        AND rle.is_deleted = 0
      --                                        AND rle.is_active = 1
      --                                        AND ((aggr.eoremployeeid = rle.eoremployeeid
      --                                              AND aggr.clientid = rle.clientid
      --                                              AND rle.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp aggr rule
      --                                              OR (aggr.clientid = rle.clientid
      --                                                  AND rle.client_sick_time_rule_id IS NOT NULL) -- Client aggr rule
      --                                              OR (rle.eoremployeeid IS NULL
      --                                                  AND rle.clientid IS NULL))-- Standard aggr rule
>>>>>>> 8a282d614a... 3711 effective date scenario
      LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data sprocess ON aggr.clientid = sprocess.client_id
                                                                     AND aggr.eoremployeeid = sprocess.eor_employee_id
                                                                     AND sprocess.rule_id = aggr.rule_id
>>>>>>> 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time
      LEFT JOIN #tmp_for_rehiregapcheck rgp ON aggr.eoremployeeid = rgp.eor_employee_id
                                               AND rgp.client_id = aggr.clientid
                                               AND aggr.rule_id = rgp.rule_id
<<<<<<< HEAD
      LEFT JOIN (SELECT DISTINCT
                        sp.client_id,
                        sp.eor_employee_id,
                        sp.rule_id,
                        sp.total_sick_time_availble,
                        sp.total_sick_time_taken,
                        sp.prev_year_sick_time_available,
                        sr.max_accrual_per_year
                 FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data sp
                 JOIN   (SELECT sph.client_id,
                                sph.eor_employee_id,
                                sph.rule_id,
                                MAX(sph.processeed_history_id) AS Processeed_History_Id
                         FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data sph
                         WHERE  YEAR(sph.last_worked_date) = (SELECT CASE
                                                                       WHEN iteration = 1
                                                                            AND prev_data = 1 THEN
                                                                         preyear
                                                                       ELSE
                                                                         curyear
                                                                     END
                                                              FROM   #tmpyear)
                         GROUP  BY
                          sph.client_id,
                          sph.eor_employee_id,
                          sph.rule_id) AS a ON a.processeed_history_id = sp.processeed_history_id
<<<<<<< HEAD
                 JOIN   CapsPay.Sick_Time_Accrual_Rule sr ON sr.rule_id = sp.rule_id) AS maxreachedemp ON maxreachedemp.client_id = aggr.clientid
                                                                                                          AND maxreachedemp.eor_employee_id = aggr.eoremployeeid
                                                                                                          AND maxreachedemp.rule_id = aggr.rule_id;
>>>>>>> 74fb353597... re #3714 #3711 Reverted Changes
||||||| parent of 8a282d614a... 3711 effective date scenario
                 JOIN   #tmp_aagrt aggrt ON aggrt.rule_id = sp.rule_id
                                            AND aggrt.city = sp.city
                                            AND aggrt.workstate = sp.work_state
                                            AND aggrt.eoremployeeid = sp.eor_employee_id
                                            AND aggrt.clientid = sp.client_id
                 JOIN   #tmp_sick_accrual_rule sr ON sr.rule_id = sp.rule_id
                                                     AND sr.is_deleted = 0
                                                     AND sr.is_active = 1
                                                     AND ((a.eor_employee_id = sr.eoremployeeid
                                                           AND a.client_id = sr.clientid
                                                           AND sr.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp a rule
                                                           OR (a.client_id = sr.clientid
                                                               AND sr.client_sick_time_rule_id IS NOT NULL) -- Client a rule
                                                           OR (sr.eoremployeeid IS NULL
                                                               AND sr.clientid IS NULL))-- Standard a rule
                ) AS maxreachedemp ON maxreachedemp.client_id = aggr.clientid
                                      AND maxreachedemp.eor_employee_id = aggr.eoremployeeid
                                      AND maxreachedemp.rule_id = aggr.rule_id;

      SELECT fdt.*,
             ROW_NUMBER()
               OVER (
                 ORDER BY ISNULL(client_employee_sick_time_accrual_id, 0) DESC,ISNULL(client_sick_time_rule_id, 0) DESC,ISNULL(Rule_Id, 0) DESC) AS row_num
      INTO   #tmp_pre_final_data
      FROM   #tmp_f_data fdt


	  SELECT MAX(COALESCE(f.Client_Employee_Sick_Time_Accrual_Id,f.Client_Sick_Time_Rule_Id,0)) AS hrule_id,f.Rule_Id,f.clientId,f.eorEmployeeId,
	  SUM(f.totalworkedhours) AS totalworkedhours,SUM(f.totalsicktimeavailable) AS totalsicktimeavailable,SUM(f.totalsicktimetaken) AS totalsicktimetaken,
	  NULL AS available_balance_cap,
	  NULL AS is_show_on_check_stub,
	  NULL AS is_payout,
	  CONVERT(DECIMAL(18,6),NULL) AS accrual_rate,
	  CONVERT(DECIMAL(18,6),NULL) AS accrual_min_hours,
	  NULL AS max_employee_count,
	  NULL AS min_employees_count,
	  CONVERT(DECIMAL(18,6),NULL) AS employee_min_weekly_work_hours,
	  NULL AS isforceeligibility,
	  CONVERT(DECIMAL(18,6),NULL) AS front_load_hours,
	  CONVERT(DECIMAL(18,6),NULL) AS wait_period_days,
	  NULL AS rehired_days,
	  NULL AS is_carry_on_rehire,
	  NULL AS employee_min_work_days,
	  CONVERT(DECIMAL(18,6),NULL) AS employee_min_work_hours,
	  CONVERT(DECIMAL(18,6),NULL) AS balance_carry_over_cap,
	  NULL AS is_balance_carry_over,
	  CONVERT(DATE, NULL) AS rehireDate,
	  NULL AS isRehire,
	  CONVERT(DECIMAL(18,6),NULL) AS partialHours,
	  NULL AS isEligible,
	  CONVERT(DECIMAL(18,6),NULL) AS prevyearsicktimeavailable,
	  CONVERT(DECIMAL(18,6),NULL) AS currentTotal,
	  NULL AS max_accrual_per_year,
	  CONVERT(DATE, NULL) AS lastPaidDate,
	  CONVERT(DATE,NULL) AS lastWorkedDate,
	  NULL AS employeeworkdays,
	  CONVERT(VARCHAR(50),NULL) as city,
	  CONVERT(VARCHAR(50),NULL) AS workState,
	  NULL AS employeeaccrualid
	  INTO #tmp_final_data
	  FROM #tmp_pre_final_data f
	  GROUP BY --COALESCE(f.Client_Employee_Sick_Time_Accrual_Id,f.Client_Sick_Time_Rule_Id,0),
	  f.Rule_Id,f.clientId,f.eorEmployeeId


		UPDATE ft SET 
		  ft.available_balance_cap=pft.available_balance_cap,
		  ft.is_show_on_check_stub=pft.is_show_on_check_stub,
		  ft.is_payout=pft.is_payout,
		  ft.accrual_rate=pft.accrual_rate,
		  ft.accrual_min_hours=pft.accrual_min_hours,
		  ft.max_employee_count=pft.max_employee_count,
		  ft.min_employees_count=pft.min_employees_count,
		  ft.employee_min_weekly_work_hours=pft.employee_min_weekly_work_hours,
		  ft.isforceeligibility=pft.isforceeligibility,
		  ft.front_load_hours=pft.front_load_hours,
		  ft.wait_period_days=pft.wait_period_days,
		  ft.rehired_days=pft.rehired_days,
		  ft.is_carry_on_rehire=pft.is_carry_on_rehire,
		  ft.employee_min_work_days=pft.employee_min_work_days,
		  ft.employee_min_work_hours=pft.employee_min_work_hours,
		  ft.balance_carry_over_cap=pft.balance_carry_over_cap,
		  ft.is_balance_carry_over=pft.is_balance_carry_over,
		  ft.rehireDate=pft.rehireDate,
		  ft.isRehire=pft.isRehire,
		  ft.partialHours=pft.partialHours,
		  ft.isEligible=pft.isEligible,
		  ft.prevyearsicktimeavailable=pft.prevyearsicktimeavailable,
		  ft.currentTotal=pft.currentTotal,
		  ft.max_accrual_per_year=pft.max_accrual_per_year,
		  ft.lastPaidDate=pft.lastPaidDate,
		  ft.lastWorkedDate=pft.lastWorkedDate,
		  ft.employeeworkdays=pft.employeeworkdays,
		  ft.city=pft.city,
		  ft.workState=pft.workState,
		  ft.employeeaccrualid=pft.employeeaccrualid
		FROM #tmp_final_data ft
		JOIN #tmp_pre_final_data pft ON pft.Rule_Id = ft.Rule_Id
		AND pft.eorEmployeeId = ft.eorEmployeeId
		AND pft.clientId = ft.clientId
		AND ft.hrule_id=COALESCE(pft.Client_Employee_Sick_Time_Accrual_Id,pft.Client_Sick_Time_Rule_Id,0)
		AND pft.Rule_Id = ft.Rule_Id

      DELETE FROM #tmp_final_data
      WHERE  row_num IN (SELECT     a.row_num
                         FROM       #tmp_final_data a
                         INNER JOIN (SELECT MIN(row_num) AS row_num,
                                            eoremployeeid,
                                            clientid,
                                            rule_id
                                     FROM   #tmp_final_data
                                     GROUP  BY
                                      eoremployeeid,
                                      clientid,
                                      rule_id
                                     HAVING
                                      COUNT(rule_id) > 1) b ON a.row_num > b.row_num
                                                               AND a.rule_id = b.rule_id
                                                               AND a.clientid = b.clientid
                                                               AND b.eoremployeeid = a.eoremployeeid)

      CREATE INDEX IX_#tmp_final_data_employeeaccrualid
        ON #tmp_final_data(employeeaccrualid)

      CREATE INDEX IX_#tmp_final_data_Rule_Id
        ON #tmp_final_data(rule_id)

      SELECT calcData.rehiredate,
             calcData.isrehire,
             calcData.partialhours,
             calcData.iseligible,
             calcData.prevyearsicktimeavailable,
             calcData.currenttotal,
             calcData.max_accrual_per_year AS calcData_max_accrual_per_year,
             calcData.totalsicktimetaken,
             calcData.lastpaiddate,
             calcData.lastworkeddate,
             calcData.employeeworkdays,
             CASE
               WHEN calcData.totalsicktimeavailable < 0 THEN
                 IIF(calcData.totalsicktimeavailable * -1 > calcData.max_accrual_per_year, -1 * calcData.max_accrual_per_year, calcData.totalsicktimeavailable)
               ELSE
                 calcData.totalsicktimeavailable
             END AS totalsicktimeavailable,
             calcData.totalworkedhours,
             calcData.city AS calcData_city,
             calcData.workstate,
             calcData.rule_id AS calcData_rule_id,
             calcData.clientid AS calcData_clientid,
             calcData.eoremployeeid AS calcData_eoremployeeid,
             calcData.employeeaccrualid AS calcData_employeeaccrualid,
             procData.total_worked_hours,
             procData.total_sick_time_availble,
             procData.total_sick_time_taken,
             procData.prev_year_sick_time_available,
             procData.partial_hours,
             procData.employee_accrual_id AS procData_employeeaccrualid,
             procData.rule_id AS procData_rule_id,
             procData.eor_employee_id AS procData_eoremployeeid,
             procData.client_id AS procData_clientid,
<<<<<<< HEAD
             rle.rule_id AS rle_rule_id,
             rle.state,
             rle.city AS rle_city,
             rle.effective_date,
             rle.employee_min_work_hours,
             rle.employee_min_work_days,
             rle.employee_min_weekly_work_hours,
             rle.min_employees_count,
             rle.max_employee_count,
             rle.accrual_min_hours,
             rle.accrual_rate,
             rle.max_accrual_per_year AS rle_max_accrual_per_year,
             rle.is_balance_carry_over,
             rle.is_payout,
             rle.is_carry_on_rehire,
             rle.rehired_days,
             rle.wait_period_days,
             rle.is_show_on_check_stub,
             rle.balance_carry_over_cap,
             rle.available_balance_cap,
             rle.front_load_hours,
             rle.is_active,
             rle.is_deleted,
             rle.clientid AS rle_clientid,
             rle.eoremployeeid AS rle_eoremployeeid,
             rle.isforceeligibility,
             ISNULL(rle.client_sick_time_rule_id, 0) AS client_sick_time_rule_id,
             ISNULL(rle.client_employee_sick_time_accrual_id, 0) AS client_employee_sick_time_accrual_id
      INTO   #tmp_final_sick_Data
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
      JOIN   #tmp_final_data calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
                                         AND calcData.employeeaccrualid IS NOT NULL
      JOIN   #tmp_sick_accrual_rule rle ON procData.rule_id = rle.rule_id
                                           AND ((procData.eor_employee_id = rle.eoremployeeid
                                                 AND procData.client_id = rle.clientid
                                                 AND rle.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp a rule
                                                 OR (procData.client_id = rle.clientid
                                                     AND rle.client_sick_time_rule_id IS NOT NULL) -- Client a rule
                                                 OR (rle.eoremployeeid IS NULL
                                                     AND rle.clientid IS NULL))-- Standard a rule
                                           AND calcData.rule_id = rle.rule_id
      WHERE  procData.is_deleted = 0

      SELECT rehiredate,
             isrehire,
             partialhours,
             iseligible,
             prevyearsicktimeavailable,
             currenttotal,
             calcdata_max_accrual_per_year,
             totalsicktimetaken,
             lastpaiddate,
             lastworkeddate,
             employeeworkdays,
             CASE
               WHEN totalsicktimeavailable < 0 THEN
                 IIF(totalsicktimeavailable * -1 > calcdata_max_accrual_per_year, -1 * calcdata_max_accrual_per_year, totalsicktimeavailable)
               ELSE
                 totalsicktimeavailable
             END AS totalsicktimeavailable,
             totalworkedhours,
             calcdata_city,
             workstate,
             calcdata_rule_id,
             calcdata_clientid,
             calcdata_eoremployeeid,
             calcdata_employeeaccrualid,
             total_worked_hours,
             total_sick_time_availble,
             total_sick_time_taken,
             prev_year_sick_time_available,
             partial_hours,
             procdata_employeeaccrualid,
             procdata_rule_id,
             procdata_eoremployeeid,
             procdata_clientid,
             rle_rule_id,
             state,
             rle_city,
             effective_date,
             employee_min_work_hours,
             employee_min_work_days,
             employee_min_weekly_work_hours,
             min_employees_count,
             max_employee_count,
             accrual_min_hours,
             accrual_rate,
             rle_max_accrual_per_year,
             is_balance_carry_over,
             is_payout,
             is_carry_on_rehire,
             rehired_days,
             wait_period_days,
             is_show_on_check_stub,
             balance_carry_over_cap,
             available_balance_cap,
             front_load_hours,
             is_active,
             is_deleted,
             rle_clientid,
             rle_eoremployeeid,
             isforceeligibility,
             client_sick_time_rule_id,
             client_employee_sick_time_accrual_id,
||||||| parent of d4c0d7e95d... 3711 client sick time effective date changes
             calcData.rule_id AS rle_rule_id,
             calcData.workState AS state,
             calcData.city AS rle_city,
             --calcData.effective_date,
             calcData.employee_min_work_hours,
             calcData.employee_min_work_days,
             calcData.employee_min_weekly_work_hours,
             calcData.min_employees_count,
             calcData.max_employee_count,
             calcData.accrual_min_hours,
             calcData.accrual_rate,
             calcData.max_accrual_per_year AS rle_max_accrual_per_year,
             calcData.is_balance_carry_over,
             calcData.is_payout,
             calcData.is_carry_on_rehire,
             calcData.rehired_days,
             calcData.wait_period_days,
             calcData.is_show_on_check_stub,
             calcData.balance_carry_over_cap,
             calcData.available_balance_cap,
             calcData.front_load_hours,
             --calcData.is_active,
             --calcData.is_deleted,
             calcData.clientid AS rle_clientid,
             calcData.eoremployeeid AS rle_eoremployeeid,
             calcData.isforceeligibility,
             calcData.client_sick_time_rule_id,
             calcData.client_employee_sick_time_accrual_id
      INTO   #tmp_final_sick_Data
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
      JOIN   #tmp_final_data calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
                                         AND calcData.employeeaccrualid IS NOT NULL
      WHERE  procData.is_deleted = 0

      SELECT rehiredate,
             isrehire,
             partialhours,
             iseligible,
             prevyearsicktimeavailable,
             currenttotal,
             calcdata_max_accrual_per_year,
             totalsicktimetaken,
             lastpaiddate,
             lastworkeddate,
             employeeworkdays,
             CASE
               WHEN totalsicktimeavailable < 0 THEN
                 IIF(totalsicktimeavailable * -1 > calcdata_max_accrual_per_year, -1 * calcdata_max_accrual_per_year, totalsicktimeavailable)
               ELSE
                 totalsicktimeavailable
             END AS totalsicktimeavailable,
             totalworkedhours,
             calcdata_city,
             workstate,
             calcdata_rule_id,
             calcdata_clientid,
             calcdata_eoremployeeid,
             calcdata_employeeaccrualid,
             total_worked_hours,
             total_sick_time_availble,
             total_sick_time_taken,
             prev_year_sick_time_available,
             partial_hours,
             procdata_employeeaccrualid,
             procdata_rule_id,
             procdata_eoremployeeid,
             procdata_clientid,
             rle_rule_id,
             state,
             rle_city,
             --effective_date,
             employee_min_work_hours,
             employee_min_work_days,
             employee_min_weekly_work_hours,
             min_employees_count,
             max_employee_count,
             accrual_min_hours,
             accrual_rate,
             rle_max_accrual_per_year,
             is_balance_carry_over,
             is_payout,
             is_carry_on_rehire,
             rehired_days,
             wait_period_days,
             is_show_on_check_stub,
             balance_carry_over_cap,
             available_balance_cap,
             front_load_hours,
             --is_active,
             --is_deleted,
             rle_clientid,
             rle_eoremployeeid,
             isforceeligibility,
             client_sick_time_rule_id,
             client_employee_sick_time_accrual_id,
=======
             calcData.rule_id AS rle_rule_id,
             calcData.workState AS state,
             calcData.city AS rle_city,
             --calcData.effective_date,
             calcData.employee_min_work_hours,
             calcData.employee_min_work_days,
             calcData.employee_min_weekly_work_hours,
             calcData.min_employees_count,
             calcData.max_employee_count,
             calcData.accrual_min_hours,
             calcData.accrual_rate,
             calcData.max_accrual_per_year AS rle_max_accrual_per_year,
             calcData.is_balance_carry_over,
             calcData.is_payout,
             calcData.is_carry_on_rehire,
             calcData.rehired_days,
             calcData.wait_period_days,
             calcData.is_show_on_check_stub,
             calcData.balance_carry_over_cap,
             calcData.available_balance_cap,
             calcData.front_load_hours,
             --calcData.is_active,
             --calcData.is_deleted,
             calcData.clientid AS rle_clientid,
             calcData.eoremployeeid AS rle_eoremployeeid,
             calcData.isforceeligibility,/*
             calcData.client_sick_time_rule_id,
             calcData.client_employee_sick_time_accrual_id*/
>>>>>>> d4c0d7e95d... 3711 client sick time effective date changes
             ROW_NUMBER()
               OVER (
                 ORDER BY calcData.hrule_id DESC) AS rowNum
      INTO   #tmp_final_raw_data
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
      JOIN   #tmp_final_data calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
                                         AND calcData.employeeaccrualid IS NOT NULL
      WHERE  procData.is_deleted = 0	  

      UPDATE procData
      SET    procData.Total_Worked_Hours = IIF(rdata.isrehire = 1, rdata.totalworkedhours, procData.total_worked_hours
                                                                                           + rdata.totalworkedhours),
             procData.Total_Sick_Time_Availble = IIF(rdata.front_load_hours > 0, CASE
                                                                                   WHEN rdata.calcdata_max_accrual_per_year > 0
                                                                                        AND rdata.front_load_hours >= rdata.calcdata_max_accrual_per_year THEN
                                                                                     rdata.calcdata_max_accrual_per_year
                                                                                   ELSE
                                                                                     rdata.front_load_hours
                                                                                 END, IIF(rdata.isrehire = 0, IIF((procData.total_sick_time_availble
                                                                                                                   + rdata.totalsicktimeavailable
                                                                                                                   + prevyearsicktimeavailable) > rdata.calcdata_max_accrual_per_year
                                                                                                                  AND rdata.calcdata_max_accrual_per_year > 0
                                                                                                                  AND (procData.total_sick_time_availble
                                                                                                                       + rdata.totalsicktimeavailable) < rdata.calcdata_max_accrual_per_year,
                                                                                                              procData.total_sick_time_availble + (rdata.calcdata_max_accrual_per_year -
                                                                                                                                                   (procData.total_sick_time_availble
                                                                                                                                                    + prevyearsicktimeavailable)),
                                                                                                              IIF((procData.total_sick_time_availble
                                                                                                                   + rdata.totalsicktimeavailable) > rdata.calcdata_max_accrual_per_year
                                                                                                                  AND rdata.calcdata_max_accrual_per_year > 0, rdata.calcdata_max_accrual_per_year,
                                                                                                              procData.total_sick_time_availble
                                                                                                              + rdata.totalsicktimeavailable)), rdata.totalsicktimeavailable)),
             procData.Total_Sick_Time_Taken = IIF(rdata.isrehire = 0, procData.total_sick_time_taken
                                                                      + rdata.totalsicktimetaken, rdata.totalsicktimetaken),
             procData.prev_year_sick_time_available = IIF(rdata.front_load_hours > 0, 0, IIF(rdata.isrehire = 0, procData.prev_year_sick_time_available, 0)),
             procData.Last_Worked_Date = rData.lastworkeddate,
             procData.Last_Paid_Date = rData.lastpaiddate,
             procData.Num_Worked_Days = rData.employeeworkdays,
             procData.Last_Run_Date = GETDATE(),
             procData.Is_Eligible = IIF(ISNULL(rdata.isforceeligibility, 0) = 1, 1, rdata.iseligible),
             procData.partial_hours = IIF(rdata.isrehire = 1, 0, procData.partial_hours),
             procData.rule_id = calcdata_rule_id,
             procData.processed_week_number = @V_Week_number,
             procData.tmp_id = 1,
             procData.Rehire_Date = ISNULL(rdata.rehiredate, procData.rehire_date)
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_final_raw_data rdata ON rdata.procdata_employeeaccrualid = procData.employee_accrual_id
      WHERE  procData.is_deleted = 0
             AND YEAR(rdata.lastworkeddate) = (SELECT CASE
                                                        WHEN iteration = 1
                                                             AND prev_data = 1 THEN
                                                          preyear
                                                        ELSE
                                                          curyear
                                                      END
                                               FROM   #tmpyear)
             AND NOT EXISTS (SELECT 1
                             FROM   #tmpyear
                             WHERE  iteration = 1
                                    AND prev_data = 1);

      /* -- Update Existing Processed Data*/
      SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;
<<<<<<< HEAD
=======
                 JOIN   #tmp_aagrt aggrt ON aggrt.rule_id = sp.rule_id
                                            AND aggrt.city = sp.city
                                            AND aggrt.workstate = sp.work_state
                                            AND aggrt.eoremployeeid = sp.eor_employee_id
                                            AND aggrt.clientid = sp.client_id
											AND aggrt.Rule_Id=sp.rule_id
                 --JOIN   #tmp_sick_accrual_rule sr ON sr.rule_id = sp.rule_id
                 --                                    AND sr.is_deleted = 0
                 --                                    AND sr.is_active = 1
                 --                                    AND ((a.eor_employee_id = sr.eoremployeeid
                 --                                          AND a.client_id = sr.clientid
                 --                                          AND sr.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp a rule
                 --                                          OR (a.client_id = sr.clientid
                 --                                              AND sr.client_sick_time_rule_id IS NOT NULL) -- Client a rule
                 --                                          OR (sr.eoremployeeid IS NULL
                 --                                              AND sr.clientid IS NULL))-- Standard a rule
                ) AS maxreachedemp ON maxreachedemp.client_id = aggr.clientid
                                      AND maxreachedemp.eor_employee_id = aggr.eoremployeeid
                                      AND maxreachedemp.rule_id = aggr.rule_id;

      SELECT fdt.*,
             ROW_NUMBER()
               OVER (
                 ORDER BY ISNULL(sdt.client_employee_sick_time_accrual_id, 0) DESC) AS row_num
      INTO   #tmp_final_data
      FROM   #tmp_f_data fdt
      JOIN   #tmp_sick_time_details sdt ON sdt.rule_id = fdt.rule_id
                                           AND sdt.clientid = fdt.clientid
                                           AND sdt.eoremployeeid = fdt.eoremployeeid
      ORDER  BY
        client_employee_sick_time_accrual_id

      --DELETE FROM #tmp_final_data
      --WHERE  row_num IN (SELECT     a.row_num
      --                   FROM       #tmp_final_data a
      --                   INNER JOIN (SELECT MIN(row_num) AS row_num,
      --                                      eoremployeeid,
      --                                      clientid,
      --                                      rule_id
      --                               FROM   #tmp_final_data
      --                               GROUP  BY
      --                                eoremployeeid,
      --                                clientid,
      --                                rule_id
      --                               HAVING
      --                                COUNT(rule_id) > 1) b ON a.row_num > b.row_num
      --                                                         AND a.rule_id = b.rule_id
      --                                                         AND a.clientid = b.clientid
      --                                                         AND b.eoremployeeid = a.eoremployeeid)
||||||| parent of d4c0d7e95d... 3711 client sick time effective date changes

      UPDATE procData
      SET    procData.Total_Sick_Time_Availble = IIF(rdata.front_load_hours > 0, rdata.front_load_hours, IIF(ISNULL(rdata.rle_max_accrual_per_year, 0) = 0, procData.total_sick_time_availble
                                                                                                                                                            + procData.partial_hours,
                                                                                                                IIF(procData.total_sick_time_availble
                                                                                                                    + procData.prev_year_sick_time_available
                                                                                                                    + procData.partial_hours <=
                                                                                                                    ISNULL(rdata.rle_max_accrual_per_year, 0),
                                                                                                                procData.total_sick_time_availble
                                                                                                                + procData.partial_hours,
                                                                                                                IIF(procData.total_sick_time_availble
                                                                                                                    + procData.prev_year_sick_time_available
                                                                                                                    + procData.partial_hours >
                                                                                                                    ISNULL(rdata.rle_max_accrual_per_year, 0)
                                                                                                                    AND procData.total_sick_time_availble
                                                                                                                        + procData.prev_year_sick_time_available <
                                                                                                                        ISNULL(rdata.rle_max_accrual_per_year, 0),
                                                                                                                procData.total_sick_time_availble + (
                                                                                                                ISNULL(rdata.rle_max_accrual_per_year, 0) - (
                                                                                                                procData.total_sick_time_availble
                                                                                                                + procData.prev_year_sick_time_available)),
                                                                                                                       ISNULL(rdata.rle_max_accrual_per_year, 0)))))
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_final_raw_data rdata ON rdata.procdata_employeeaccrualid = procData.employee_accrual_id
      WHERE  procData.is_deleted = 0
             AND YEAR(rData.lastworkeddate) = (SELECT CASE
                                                        WHEN iteration = 1
                                                             AND prev_data = 1 THEN
                                                          preyear
                                                        ELSE
                                                          curyear
                                                      END
                                               FROM   #tmpyear)
             AND NOT EXISTS (SELECT 1
                             FROM   #tmpyear
                             WHERE  iteration = 1
                                    AND prev_data = 1)
             AND ISNULL(procData.partial_hours, 0) > 0
             AND (procData.total_sick_time_availble
                  + procData.prev_year_sick_time_available) < ISNULL(rdata.rle_max_accrual_per_year, 0)

      UPDATE procData
      SET    procData.partial_hours = ((procData.total_worked_hours / (IIF(ISNULL(rdata.accrual_min_hours, 0) != 0, rdata.accrual_min_hours, 1))) - procData.total_sick_time_availble)
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_final_raw_data rdata ON rdata.procdata_employeeaccrualid = procData.employee_accrual_id
      WHERE  procData.is_deleted = 0
             AND YEAR(rdata.lastworkeddate) = (SELECT CASE
                                                        WHEN iteration = 1
                                                             AND prev_data = 1 THEN
                                                          preyear
                                                        ELSE
                                                          curyear
                                                      END
                                               FROM   #tmpyear)
             AND NOT EXISTS (SELECT 1
                             FROM   #tmpyear
                             WHERE  iteration = 1
                                    AND prev_data = 1);

      UPDATE procData
      SET    procData.Total_Sick_Time_Availble = IIF(rdata.front_load_hours > 0, rdata.front_load_hours, IIF(ISNULL(rdata.rle_max_accrual_per_year, 0) = 0, procData.total_sick_time_availble
                                                                                                                                                            + procData.partial_hours,
                                                                                                                IIF(procData.total_sick_time_availble
                                                                                                                    + procData.prev_year_sick_time_available
                                                                                                                    + procData.partial_hours <=
                                                                                                                    ISNULL(rdata.rle_max_accrual_per_year, 0),
                                                                                                                procData.total_sick_time_availble
                                                                                                                + procData.partial_hours,
                                                                                                                IIF(procData.total_sick_time_availble
                                                                                                                    + procData.prev_year_sick_time_available
                                                                                                                    + procData.partial_hours >
                                                                                                                    ISNULL(rdata.rle_max_accrual_per_year, 0)
                                                                                                                    AND procData.total_sick_time_availble
                                                                                                                        + procData.prev_year_sick_time_available <
                                                                                                                        ISNULL(rdata.rle_max_accrual_per_year, 0),
                                                                                                                procData.total_sick_time_availble + (
                                                                                                                ISNULL(rdata.rle_max_accrual_per_year, 0) - (
                                                                                                                procData.total_sick_time_availble
                                                                                                                + procData.prev_year_sick_time_available)),
                                                                                                                       ISNULL(rdata.rle_max_accrual_per_year, 0)))))
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_final_raw_data rdata ON rdata.procdata_employeeaccrualid = procData.employee_accrual_id
      WHERE  procData.is_deleted = 0
             AND YEAR(rdata.lastworkeddate) = (SELECT CASE
                                                        WHEN iteration = 1
                                                             AND prev_data = 1 THEN
                                                          preyear
                                                        ELSE
                                                          curyear
                                                      END
                                               FROM   #tmpyear)
             AND NOT EXISTS (SELECT 1
                             FROM   #tmpyear
                             WHERE  iteration = 1
                                    AND prev_data = 1)
             AND ISNULL(procData.partial_hours, 0) < 0;
=======
	  
      UPDATE procData
      SET    procData.Total_Sick_Time_Availble = IIF(rdata.front_load_hours > 0, rdata.front_load_hours, IIF(ISNULL(rdata.rle_max_accrual_per_year, 0) = 0, procData.total_sick_time_availble
                                                                                                                                                            + procData.partial_hours,
                                                                                                                IIF(procData.total_sick_time_availble
                                                                                                                    + procData.prev_year_sick_time_available
                                                                                                                    + procData.partial_hours <=
                                                                                                                    ISNULL(rdata.rle_max_accrual_per_year, 0),
                                                                                                                procData.total_sick_time_availble
                                                                                                                + procData.partial_hours,
                                                                                                                IIF(procData.total_sick_time_availble
                                                                                                                    + procData.prev_year_sick_time_available
                                                                                                                    + procData.partial_hours >
                                                                                                                    ISNULL(rdata.rle_max_accrual_per_year, 0)
                                                                                                                    AND procData.total_sick_time_availble
                                                                                                                        + procData.prev_year_sick_time_available <
                                                                                                                        ISNULL(rdata.rle_max_accrual_per_year, 0),
                                                                                                                procData.total_sick_time_availble + (
                                                                                                                ISNULL(rdata.rle_max_accrual_per_year, 0) - (
                                                                                                                procData.total_sick_time_availble
                                                                                                                + procData.prev_year_sick_time_available)),
                                                                                                                       ISNULL(rdata.rle_max_accrual_per_year, 0)))))
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_final_raw_data rdata ON rdata.procdata_employeeaccrualid = procData.employee_accrual_id
      WHERE  procData.is_deleted = 0
             AND YEAR(rData.lastworkeddate) = (SELECT CASE
                                                        WHEN iteration = 1
                                                             AND prev_data = 1 THEN
                                                          preyear
                                                        ELSE
                                                          curyear
                                                      END
                                               FROM   #tmpyear)
             AND NOT EXISTS (SELECT 1
                             FROM   #tmpyear
                             WHERE  iteration = 1
                                    AND prev_data = 1)
             AND ISNULL(procData.partial_hours, 0) > 0
             AND (procData.total_sick_time_availble
                  + procData.prev_year_sick_time_available) < ISNULL(rdata.rle_max_accrual_per_year, 0)
				  
      UPDATE procData
      SET    procData.partial_hours = (((procData.total_worked_hours*rdata.accrual_rate) / (IIF(ISNULL(rdata.accrual_min_hours, 0) != 0, rdata.accrual_min_hours, 1))) - procData.total_sick_time_availble)
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_final_raw_data rdata ON rdata.procdata_employeeaccrualid = procData.employee_accrual_id
      WHERE  procData.is_deleted = 0
             AND YEAR(rdata.lastworkeddate) = (SELECT CASE
                                                        WHEN iteration = 1
                                                             AND prev_data = 1 THEN
                                                          preyear
                                                        ELSE
                                                          curyear
                                                      END
                                               FROM   #tmpyear)
             AND NOT EXISTS (SELECT 1
                             FROM   #tmpyear
                             WHERE  iteration = 1
                                    AND prev_data = 1);
									
      UPDATE procData
      SET    procData.Total_Sick_Time_Availble = IIF(rdata.front_load_hours > 0, rdata.front_load_hours, IIF(ISNULL(rdata.rle_max_accrual_per_year, 0) = 0, procData.total_sick_time_availble
                                                                                                                                                            + procData.partial_hours,
                                                                                                                IIF(procData.total_sick_time_availble
                                                                                                                    + procData.prev_year_sick_time_available
                                                                                                                    + procData.partial_hours <=
                                                                                                                    ISNULL(rdata.rle_max_accrual_per_year, 0),
                                                                                                                procData.total_sick_time_availble
                                                                                                                + procData.partial_hours,
                                                                                                                IIF(procData.total_sick_time_availble
                                                                                                                    + procData.prev_year_sick_time_available
                                                                                                                    + procData.partial_hours >
                                                                                                                    ISNULL(rdata.rle_max_accrual_per_year, 0)
                                                                                                                    AND procData.total_sick_time_availble
                                                                                                                        + procData.prev_year_sick_time_available <
                                                                                                                        ISNULL(rdata.rle_max_accrual_per_year, 0),
                                                                                                                procData.total_sick_time_availble + (
                                                                                                                ISNULL(rdata.rle_max_accrual_per_year, 0) - (
                                                                                                                procData.total_sick_time_availble
                                                                                                                + procData.prev_year_sick_time_available)),
                                                                                                                       ISNULL(rdata.rle_max_accrual_per_year, 0)))))
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_final_raw_data rdata ON rdata.procdata_employeeaccrualid = procData.employee_accrual_id
      WHERE  procData.is_deleted = 0
             AND YEAR(rdata.lastworkeddate) = (SELECT CASE
                                                        WHEN iteration = 1
                                                             AND prev_data = 1 THEN
                                                          preyear
                                                        ELSE
                                                          curyear
                                                      END
                                               FROM   #tmpyear)
             AND NOT EXISTS (SELECT 1
                             FROM   #tmpyear
                             WHERE  iteration = 1
                                    AND prev_data = 1)
             AND ISNULL(procData.partial_hours, 0) < 0;
>>>>>>> d4c0d7e95d... 3711 client sick time effective date changes

      CREATE INDEX IX_#tmp_final_data_employeeaccrualid
        ON #tmp_final_data(employeeaccrualid)

      CREATE INDEX IX_#tmp_final_data_Rule_Id
        ON #tmp_final_data(rule_id)

      SELECT calcData.rehiredate,
             calcData.isrehire,
             calcData.partialhours,
             calcData.iseligible,
             calcData.prevyearsicktimeavailable,
             calcData.currenttotal,
             calcData.max_accrual_per_year AS calcData_max_accrual_per_year,
             calcData.totalsicktimetaken,
             calcData.lastpaiddate,
             calcData.lastworkeddate,
             calcData.employeeworkdays,
             calcData.totalsicktimeavailable,
             calcData.totalworkedhours,
             calcData.city AS calcData_city,
             calcData.workstate,
             calcData.rule_id AS calcData_rule_id,
             calcData.clientid AS calcData_clientid,
             calcData.eoremployeeid AS calcData_eoremployeeid,
             calcData.employeeaccrualid AS calcData_employeeaccrualid,
             procData.total_worked_hours,
             procData.total_sick_time_availble,
             procData.total_sick_time_taken,
             procData.prev_year_sick_time_available,
             procData.partial_hours,
             procData.employee_accrual_id AS procData_employeeaccrualid,
             procData.rule_id AS procData_rule_id,
             procData.eor_employee_id AS procData_eoremployeeid,
             procData.client_id AS procData_clientid,
             calcData.rule_id AS rle_rule_id,
             calcData.workState AS state,
             calcData.city AS rle_city,
             --calcData.effective_date,
             calcData.employee_min_work_hours,
             calcData.employee_min_work_days,
             calcData.employee_min_weekly_work_hours,
             calcData.min_employees_count,
             calcData.max_employee_count,
             calcData.accrual_min_hours,
             calcData.accrual_rate,
             calcData.max_accrual_per_year AS rle_max_accrual_per_year,
             calcData.is_balance_carry_over,
             calcData.is_payout,
             calcData.is_carry_on_rehire,
             calcData.rehired_days,
             calcData.wait_period_days,
             calcData.is_show_on_check_stub,
             calcData.balance_carry_over_cap,
             calcData.available_balance_cap,
             calcData.front_load_hours,
             --calcData.is_active,
             --calcData.is_deleted,
             calcData.clientid AS rle_clientid,
             calcData.eoremployeeid AS rle_eoremployeeid,
             calcData.isforceeligibility,
             calcData.client_sick_time_rule_id,
             calcData.client_employee_sick_time_accrual_id
      INTO   #tmp_final_sick_Data
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
      JOIN   #tmp_final_data calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
                                         AND calcData.employeeaccrualid IS NOT NULL
      --JOIN   #tmp_sick_accrual_rule rle ON procData.rule_id = rle.rule_id
      --                                     AND ((procData.eor_employee_id = rle.eoremployeeid
      --                                           AND procData.client_id = rle.clientid
      --                                           AND rle.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp a rule
      --                                           OR (procData.client_id = rle.clientid
      --                                               AND rle.client_sick_time_rule_id IS NOT NULL) -- Client a rule
      --                                           OR (rle.eoremployeeid IS NULL
      --                                               AND rle.clientid IS NULL))-- Standard a rule
      --                                     AND calcData.rule_id = rle.rule_id
      WHERE  procData.is_deleted = 0

      SELECT rehiredate,
             isrehire,
             partialhours,
             iseligible,
             prevyearsicktimeavailable,
             currenttotal,
             calcdata_max_accrual_per_year,
             totalsicktimetaken,
             lastpaiddate,
             lastworkeddate,
             employeeworkdays,
             CASE
               WHEN totalsicktimeavailable < 0 THEN
                 IIF(totalsicktimeavailable * -1 > calcdata_max_accrual_per_year, -1 * calcdata_max_accrual_per_year, totalsicktimeavailable)
               ELSE
                 totalsicktimeavailable
             END AS totalsicktimeavailable,
             totalworkedhours,
             calcdata_city,
             workstate,
             calcdata_rule_id,
             calcdata_clientid,
             calcdata_eoremployeeid,
             calcdata_employeeaccrualid,
             total_worked_hours,
             total_sick_time_availble,
             total_sick_time_taken,
             prev_year_sick_time_available,
             partial_hours,
             procdata_employeeaccrualid,
             procdata_rule_id,
             procdata_eoremployeeid,
             procdata_clientid,
             rle_rule_id,
             state,
             rle_city,
             --effective_date,
             employee_min_work_hours,
             employee_min_work_days,
             employee_min_weekly_work_hours,
             min_employees_count,
             max_employee_count,
             accrual_min_hours,
             accrual_rate,
             rle_max_accrual_per_year,
             is_balance_carry_over,
             is_payout,
             is_carry_on_rehire,
             rehired_days,
             wait_period_days,
             is_show_on_check_stub,
             balance_carry_over_cap,
             available_balance_cap,
             front_load_hours,
             --is_active,
             --is_deleted,
             rle_clientid,
             rle_eoremployeeid,
             isforceeligibility,
             client_sick_time_rule_id,
             client_employee_sick_time_accrual_id,
             ROW_NUMBER()
               OVER (
                 ORDER BY client_employee_sick_time_accrual_id DESC) AS rowNum
      INTO   #tmp_final_raw_data
      FROM   #tmp_final_sick_Data

      DELETE FROM #tmp_final_raw_data
      WHERE  rownum IN (SELECT     a.rownum
                        FROM       #tmp_final_raw_data a
                        INNER JOIN (SELECT MIN(rownum) AS rowNum,
                                           calcdata_eoremployeeid,
                                           calcdata_clientid,
                                           calcdata_rule_id
                                    FROM   #tmp_final_raw_data
                                    GROUP  BY
                                     calcdata_eoremployeeid,
                                     calcdata_clientid,
                                     calcdata_rule_id
                                    HAVING
                                     COUNT(rle_rule_id) > 1) b ON a.rownum > b.rownum
                                                                  AND a.calcdata_rule_id = b.calcdata_rule_id
                                                                  AND a.calcdata_clientid = b.calcdata_clientid
                                                                  AND b.calcdata_eoremployeeid = a.calcdata_eoremployeeid)

      UPDATE procData
      SET    procData.Total_Worked_Hours = IIF(rdata.isrehire = 1, rdata.totalworkedhours, procData.total_worked_hours
                                                                                           + rdata.totalworkedhours),
             procData.Total_Sick_Time_Availble = IIF(rdata.front_load_hours > 0, CASE
                                                                                   WHEN rdata.calcdata_max_accrual_per_year > 0
                                                                                        AND rdata.front_load_hours >= rdata.calcdata_max_accrual_per_year THEN
                                                                                     rdata.calcdata_max_accrual_per_year
                                                                                   ELSE
                                                                                     rdata.front_load_hours
                                                                                 END, IIF(rdata.isrehire = 0, IIF((procData.total_sick_time_availble
                                                                                                                   + rdata.totalsicktimeavailable
                                                                                                                   + prevyearsicktimeavailable) > rdata.calcdata_max_accrual_per_year
                                                                                                                  AND rdata.calcdata_max_accrual_per_year > 0
                                                                                                                  AND (procData.total_sick_time_availble
                                                                                                                       + rdata.totalsicktimeavailable) < rdata.calcdata_max_accrual_per_year,
                                                                                                              procData.total_sick_time_availble + (rdata.calcdata_max_accrual_per_year -
                                                                                                                                                   (procData.total_sick_time_availble
                                                                                                                                                    + prevyearsicktimeavailable)),
                                                                                                              IIF((procData.total_sick_time_availble
                                                                                                                   + rdata.totalsicktimeavailable) > rdata.calcdata_max_accrual_per_year
                                                                                                                  AND rdata.calcdata_max_accrual_per_year > 0, rdata.calcdata_max_accrual_per_year,
                                                                                                              procData.total_sick_time_availble
                                                                                                              + rdata.totalsicktimeavailable)), rdata.totalsicktimeavailable)),
             procData.Total_Sick_Time_Taken = IIF(rdata.isrehire = 0, procData.total_sick_time_taken
                                                                      + rdata.totalsicktimetaken, rdata.totalsicktimetaken),
             procData.prev_year_sick_time_available = IIF(rdata.front_load_hours > 0, 0, IIF(rdata.isrehire = 0, procData.prev_year_sick_time_available, 0)),
             procData.Last_Worked_Date = rData.lastworkeddate,
             procData.Last_Paid_Date = rData.lastpaiddate,
             procData.Num_Worked_Days = rData.employeeworkdays,
             procData.Last_Run_Date = GETDATE(),
             procData.Is_Eligible = IIF(ISNULL(rdata.isforceeligibility, 0) = 1, 1, rdata.iseligible),
             procData.partial_hours = IIF(rdata.isrehire = 1, 0, procData.partial_hours),
             procData.rule_id = calcdata_rule_id,
             procData.processed_week_number = @V_Week_number,
             procData.tmp_id = 1,
             procData.Rehire_Date = ISNULL(rdata.rehiredate, procData.rehire_date)
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_final_raw_data rdata ON rdata.procdata_employeeaccrualid = procData.employee_accrual_id
      WHERE  procData.is_deleted = 0
             AND YEAR(rdata.lastworkeddate) = (SELECT CASE
                                                        WHEN iteration = 1
                                                             AND prev_data = 1 THEN
                                                          preyear
                                                        ELSE
                                                          curyear
                                                      END
                                               FROM   #tmpyear)
             AND NOT EXISTS (SELECT 1
                             FROM   #tmpyear
                             WHERE  iteration = 1
                                    AND prev_data = 1);

      /* -- Update Existing Processed Data*/
      SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;
>>>>>>> 8a282d614a... 3711 effective date scenario

                  WHEN ((rle.is_carry_on_rehire = 1)
                                 AND rgp.dg > rle.rehired_days) THEN
                    currentworkdays
                  ELSE
                    employeeworkdays
                END AS employeeworkdays,
                lastworkeddate,
                lastpaiddate,
                CONVERT(DECIMAL(18, 6), CASE
                                          WHEN (rle.is_carry_on_rehire = 1
                                                AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, lastworkeddate)) > rle.rehired_days) THEN
                                            currentsicktimetaken
                                          ELSE
                                            totalsicktimetaken
                                        END) AS totalsicktimetaken,
                COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,rle.max_accrual_per_year) AS max_accrual_per_year,
                currenttotal,
                CONVERT(DECIMAL(18, 6), CASE
                                          WHEN (rle.is_carry_on_rehire = 1
                                                AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, lastworkeddate)) > rle.rehired_days) THEN
                                            0
                                          ELSE
                                            aggr.prevyearsicktimeavailable
                                        END) AS prevyearsicktimeavailable,
                CASE
                  WHEN (rle.employee_min_work_hours > 0
                         OR rle.employee_min_work_days > 0
                         OR rle.wait_period_days > 0)
                       AND (((ISNULL(aggr.totalworkedhours,0) + ISNULL(aggr.prevhours,0) < rle.employee_min_work_hours) -- min work hours
                              OR (ISNULL(aggr.employeeworkdays,0) < rle.employee_min_work_days) -- min work Days
                              OR (DATEDIFF(DAY, aggr.firstworkeddate, GETDATE()) < rle.wait_period_days)--Wait period
                            )) THEN -- Rehire days
                    0
                  ELSE
                    1
                END AS isEligible,
                0 AS partialHours,
               CASE WHEN (   rle.Is_Carry_On_Rehire = 1
                             AND DATEDIFF(
                                             DAY ,
                                             aggr.prevWorkedDate,
                                             ISNULL(
                                                       rgp.first_start_date ,
                                                       lastWorkedDate
                                                   )
                                         ) > rle.Rehired_Days
                         ) THEN 1
                    ELSE 0
               END AS isRehire,
			                  CASE WHEN ((rle.is_carry_on_rehire = 1)
                                 AND rgp.dg > rle.rehired_days
                         ) THEN aggr.rehireDate ELSE NULL END AS rehireDate
      INTO      #tmp_final_data
      FROM      #tmp_aagrt aggr
      JOIN      #tmp_sick_accrual_rule rle ON rle.rule_id = aggr.rule_id
                                                      AND rle.is_deleted = 0 AND rle.Is_Active=1
||||||| parent of 16b1677131... revert 3714
                                              AND rle.is_deleted = 0
                                              AND rle.is_active = 1
                                              AND (aggr.clientid = rle.clientid
                                                    OR rle.clientid = 0)
                                              AND (aggr.eoremployeeid = rle.eoremployeeid
                                                    OR rle.eoremployeeid = 0)
=======
                                                      AND rle.is_deleted = 0 AND rle.Is_Active=1
>>>>>>> 16b1677131... revert 3714
      LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data sprocess ON aggr.clientid = sprocess.client_id
                                                                     AND aggr.eoremployeeid = sprocess.eor_employee_id
                                                                     AND sprocess.rule_id = aggr.rule_id
      LEFT JOIN #tmp_for_rehiregapcheck rgp ON aggr.eoremployeeid = rgp.eor_employee_id
                                               AND rgp.client_id = aggr.clientid
                                               AND aggr.rule_id = rgp.rule_id
<<<<<<< HEAD
LEFT JOIN #tmp_client_cap warncap ON aggr.clientId=warncap.client_id AND aggr.rule_id=warncap.rule_id
      LEFT JOIN (SELECT DISTINCT
                        sp.client_id,
                        sp.eor_employee_id,
                        sp.rule_id,
                        sp.total_sick_time_availble,
                        sp.total_sick_time_taken,
                        sp.prev_year_sick_time_available,
                        ISNULL(warncap.max_accrual_per_year,sr.max_accrual_per_year) AS max_accrual_per_year
                 FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data sp
                 JOIN   (SELECT sph.client_id,
                                sph.eor_employee_id,
                                sph.rule_id,
                                MAX(sph.processeed_history_id) AS Processeed_History_Id
                         FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data sph
                         WHERE  YEAR(sph.last_worked_date) = (SELECT CASE
                                                                       WHEN iteration = 1
                                                                            AND prev_data = 1 THEN
                                                                         preyear
                                                                       ELSE
                                                                         curyear
                                                                     END
                                                              FROM   #tmpyear)
                         GROUP  BY
                          sph.client_id,
                          sph.eor_employee_id,
                          sph.rule_id) AS a ON a.processeed_history_id = sp.processeed_history_id
                 JOIN   #tmp_sick_accrual_rule sr ON sr.rule_id = sp.rule_id
				 AND sr.Is_Deleted=0 AND sr.Is_Active=1
				 LEFT JOIN #tmp_client_cap warncap ON a.client_id=warncap.client_id AND a.rule_id=warncap.rule_id
				 ) AS maxreachedemp ON maxreachedemp.client_id = aggr.clientid
                                                                                                          AND maxreachedemp.eor_employee_id = aggr.eoremployeeid
                                                                                                          AND maxreachedemp.rule_id = aggr.rule_id;
CREATE INDEX IX_#tmp_final_data_employeeaccrualid ON #tmp_final_data(employeeaccrualid)
CREATE INDEX IX_#tmp_final_data_Rule_Id ON #tmp_final_data(Rule_Id)
      -- Update Existing Processed Data
	UPDATE procData
	SET    Total_Worked_Hours = IIF(calcData.isRehire = 1 ,
									calcData.totalworkedhours,
									procData.Total_Worked_Hours
									+ calcData.totalworkedhours) ,
		   Total_Sick_Time_Availble = IIF(calcData.isRehire = 0 ,
										  IIF(
											  ( procData.Total_Sick_Time_Availble
												+ calcData.totalsicktimeavailable
												+ prevyearsicktimeavailable
											  ) > calcData.Max_Accrual_Per_Year
											  AND calcData.Max_Accrual_Per_Year > 0
											  AND ( procData.Total_Sick_Time_Availble
													+ calcData.totalsicktimeavailable
												  ) < calcData.Max_Accrual_Per_Year ,
											  procData.Total_Sick_Time_Availble+(calcData.Max_Accrual_Per_Year-
											  ( procData.Total_Sick_Time_Availble
												+ prevyearsicktimeavailable
											  )),
											  IIF(
												  ( procData.Total_Sick_Time_Availble
													+ calcData.totalsicktimeavailable
												  ) > calcData.Max_Accrual_Per_Year
												  AND calcData.Max_Accrual_Per_Year > 0 ,
												  calcData.Max_Accrual_Per_Year,
												  procData.Total_Sick_Time_Availble
												  + calcData.totalsicktimeavailable)),
										  calcData.totalsicktimeavailable) ,
		   Total_Sick_Time_Taken = IIF(calcData.isRehire = 0 ,
									   procData.Total_Sick_Time_Taken
									   + calcData.totalsicktimetaken,
									   calcData.totalsicktimetaken) ,
		   prev_year_sick_time_available = IIF(calcData.isRehire = 0 ,
											   procData.prev_year_sick_time_available,
											   0) ,
		   Last_Worked_Date = calcData.lastWorkedDate ,
		   Last_Paid_Date = calcData.lastPaidDate ,
		   Num_Worked_Days = calcData.employeeworkdays ,
		   Last_Run_Date = GETDATE() ,
		   Is_Eligible = calcData.isEligible ,
		   partial_hours = IIF(calcData.isRehire = 1 ,0,procdata.partial_hours) ,
		   rule_id = calcData.Rule_Id ,
		   processed_week_number = @V_Week_number ,
		   tmp_id = 1,procData.Rehire_Date=ISNULL(calcData.rehireDate,procData.Rehire_Date)
	FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
		   JOIN #tmp_final_data calcData ON procData.Employee_Accrual_Id = calcData.employeeaccrualid
											AND calcData.employeeaccrualid IS NOT NULL
	WHERE  procData.is_deleted = 0
		   AND YEAR(calcData.lastWorkedDate) = (   SELECT CASE WHEN iteration = 1
																	AND prev_data = 1 THEN
																   preyear
															   ELSE curyear
														  END
												   FROM   #tmpyear
											   )
		   AND NOT EXISTS (   SELECT 1
							  FROM   #tmpyear
							  WHERE  iteration = 1
									 AND prev_data = 1
						  );
SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;
||||||| parent of 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time
LEFT JOIN #tmp_client_cap warncap ON aggr.clientId=warncap.client_id AND aggr.rule_id=warncap.rule_id
      LEFT JOIN (SELECT DISTINCT
                        sp.client_id,
                        sp.eor_employee_id,
                        sp.rule_id,
                        sp.total_sick_time_availble,
                        sp.total_sick_time_taken,
                        sp.prev_year_sick_time_available,
                        ISNULL(warncap.max_accrual_per_year,sr.max_accrual_per_year) AS max_accrual_per_year
                 FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data sp
                 JOIN   (SELECT sph.client_id,
                                sph.eor_employee_id,
                                sph.rule_id,
                                MAX(sph.processeed_history_id) AS Processeed_History_Id
                         FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data sph
                         WHERE  YEAR(sph.last_worked_date) = (SELECT CASE
                                                                       WHEN iteration = 1
                                                                            AND prev_data = 1 THEN
                                                                         preyear
                                                                       ELSE
                                                                         curyear
                                                                     END
                                                              FROM   #tmpyear)
                         GROUP  BY
                          sph.client_id,
                          sph.eor_employee_id,
                          sph.rule_id) AS a ON a.processeed_history_id = sp.processeed_history_id
                 JOIN   #tmp_sick_accrual_rule sr ON sr.rule_id = sp.rule_id
				 AND sr.Is_Deleted=0 AND sr.Is_Active=1
				 LEFT JOIN #tmp_client_cap warncap ON a.client_id=warncap.client_id AND a.rule_id=warncap.rule_id
				 ) AS maxreachedemp ON maxreachedemp.client_id = aggr.clientid
                                                                                                          AND maxreachedemp.eor_employee_id = aggr.eoremployeeid
                                                                                                          AND maxreachedemp.rule_id = aggr.rule_id;
CREATE INDEX IX_#tmp_final_data_employeeaccrualid ON #tmp_final_data(employeeaccrualid)
CREATE INDEX IX_#tmp_final_data_Rule_Id ON #tmp_final_data(Rule_Id)
      -- Update Existing Processed Data
	UPDATE procData
	SET    Total_Worked_Hours = IIF(calcData.isRehire = 1 ,
									calcData.totalworkedhours,
									procData.Total_Worked_Hours
									+ calcData.totalworkedhours) ,
		   Total_Sick_Time_Availble = IIF(calcData.isRehire = 0 ,
										  IIF(
											  ( procData.Total_Sick_Time_Availble
												+ calcData.totalsicktimeavailable
												+ prevyearsicktimeavailable
											  ) > calcData.Max_Accrual_Per_Year
											  AND calcData.Max_Accrual_Per_Year > 0
											  AND ( procData.Total_Sick_Time_Availble
													+ calcData.totalsicktimeavailable
												  ) < calcData.Max_Accrual_Per_Year ,
											  procData.Total_Sick_Time_Availble+(calcData.Max_Accrual_Per_Year-
											  ( procData.Total_Sick_Time_Availble
												+ prevyearsicktimeavailable
											  )),
											  IIF(
												  ( procData.Total_Sick_Time_Availble
													+ calcData.totalsicktimeavailable
												  ) > calcData.Max_Accrual_Per_Year
												  AND calcData.Max_Accrual_Per_Year > 0 ,
												  calcData.Max_Accrual_Per_Year,
												  procData.Total_Sick_Time_Availble
												  + calcData.totalsicktimeavailable)),
										  calcData.totalsicktimeavailable) ,
		   Total_Sick_Time_Taken = IIF(calcData.isRehire = 0 ,
									   procData.Total_Sick_Time_Taken
									   + calcData.totalsicktimetaken,
									   calcData.totalsicktimetaken) ,
		   prev_year_sick_time_available = IIF(calcData.isRehire = 0 ,
											   procData.prev_year_sick_time_available,
											   0) ,
		   Last_Worked_Date = calcData.lastWorkedDate ,
		   Last_Paid_Date = calcData.lastPaidDate ,
		   Num_Worked_Days = calcData.employeeworkdays ,
		   Last_Run_Date = GETDATE() ,
		   Is_Eligible = calcData.isEligible ,
		   partial_hours = IIF(calcData.isRehire = 1 ,0,procdata.partial_hours) ,
		   rule_id = calcData.Rule_Id ,
		   processed_week_number = @V_Week_number ,
		   tmp_id = 1,procData.Rehire_Date=ISNULL(calcData.rehireDate,procData.Rehire_Date)
	FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
		   JOIN #tmp_final_data calcData ON procData.Employee_Accrual_Id = calcData.employeeaccrualid
											AND calcData.employeeaccrualid IS NOT NULL
	WHERE  procData.is_deleted = 0
		   AND YEAR(calcData.lastWorkedDate) = (   SELECT CASE WHEN iteration = 1
																	AND prev_data = 1 THEN
																   preyear
															   ELSE curyear
														  END
												   FROM   #tmpyear
											   )
		   AND NOT EXISTS (   SELECT 1
							  FROM   #tmpyear
							  WHERE  iteration = 1
									 AND prev_data = 1
						  );
SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;
=======
      LEFT JOIN #tmp_client_cap warncap ON aggr.clientid = warncap.client_id
                                           AND aggr.rule_id = warncap.rule_id
      LEFT JOIN (SELECT    DISTINCT
                           sp.client_id,
                           sp.eor_employee_id,
                           sp.rule_id,
                           sp.total_sick_time_availble,
                           sp.total_sick_time_taken,
                           sp.prev_year_sick_time_available,
                           ISNULL(warncap.max_accrual_per_year, sr.max_accrual_per_year) AS max_accrual_per_year
                 FROM      CapsPay.Sick_Time_Accrual_Processed_History_Data sp
                 JOIN      (SELECT sph.client_id,
                                   sph.eor_employee_id,
                                   sph.rule_id,
                                   MAX(sph.processeed_history_id) AS Processeed_History_Id
                            FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data sph
                            WHERE  YEAR(sph.last_worked_date) = (SELECT CASE
                                                                          WHEN iteration = 1
                                                                               AND prev_data = 1 THEN
                                                                            preyear
                                                                          ELSE
                                                                            curyear
                                                                        END
                                                                 FROM   #tmpyear)
                            GROUP  BY
                             sph.client_id,
                             sph.eor_employee_id,
                             sph.rule_id) AS a ON a.processeed_history_id = sp.processeed_history_id
                 JOIN      #tmp_sick_accrual_rule sr ON sr.rule_id = sp.rule_id
                                                        AND sr.is_deleted = 0
                                                        AND sr.is_active = 1
                                                        -- AND (a.Client_Id = sr.clientid OR sr.clientid = 0)
                                                        AND (a.eor_employee_id = sr.eoremployeeid
                                                              OR sr.eoremployeeid = 0)
                 LEFT JOIN #tmp_client_cap warncap ON a.client_id = warncap.client_id
                                                      AND a.rule_id = warncap.rule_id) AS maxreachedemp ON maxreachedemp.client_id = aggr.clientid
                                                                                                           AND maxreachedemp.eor_employee_id = aggr.eoremployeeid
                                                                                                           AND maxreachedemp.rule_id = aggr.rule_id;

      CREATE INDEX IX_#tmp_final_data_employeeaccrualid
        ON #tmp_final_data(employeeaccrualid)

      CREATE INDEX IX_#tmp_final_data_Rule_Id
        ON #tmp_final_data(rule_id)

||||||| parent of 16b1677131... revert 3714
      LEFT JOIN #tmp_client_cap warncap ON aggr.clientid = warncap.client_id
                                           AND aggr.rule_id = warncap.rule_id
      LEFT JOIN (SELECT    DISTINCT
                           sp.client_id,
                           sp.eor_employee_id,
                           sp.rule_id,
                           sp.total_sick_time_availble,
                           sp.total_sick_time_taken,
                           sp.prev_year_sick_time_available,
                           ISNULL(warncap.max_accrual_per_year, sr.max_accrual_per_year) AS max_accrual_per_year
                 FROM      CapsPay.Sick_Time_Accrual_Processed_History_Data sp
                 JOIN      (SELECT sph.client_id,
                                   sph.eor_employee_id,
                                   sph.rule_id,
                                   MAX(sph.processeed_history_id) AS Processeed_History_Id
                            FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data sph
                            WHERE  YEAR(sph.last_worked_date) = (SELECT CASE
                                                                          WHEN iteration = 1
                                                                               AND prev_data = 1 THEN
                                                                            preyear
                                                                          ELSE
                                                                            curyear
                                                                        END
                                                                 FROM   #tmpyear)
                            GROUP  BY
                             sph.client_id,
                             sph.eor_employee_id,
                             sph.rule_id) AS a ON a.processeed_history_id = sp.processeed_history_id
                 JOIN      #tmp_sick_accrual_rule sr ON sr.rule_id = sp.rule_id
                                                        AND sr.is_deleted = 0
                                                        AND sr.is_active = 1
                                                        -- AND (a.Client_Id = sr.clientid OR sr.clientid = 0)
                                                        AND (a.eor_employee_id = sr.eoremployeeid
                                                              OR sr.eoremployeeid = 0)
                 LEFT JOIN #tmp_client_cap warncap ON a.client_id = warncap.client_id
                                                      AND a.rule_id = warncap.rule_id) AS maxreachedemp ON maxreachedemp.client_id = aggr.clientid
                                                                                                           AND maxreachedemp.eor_employee_id = aggr.eoremployeeid
                                                                                                           AND maxreachedemp.rule_id = aggr.rule_id;

      CREATE INDEX IX_#tmp_final_data_employeeaccrualid
        ON #tmp_final_data(employeeaccrualid)

      CREATE INDEX IX_#tmp_final_data_Rule_Id
        ON #tmp_final_data(rule_id)

=======
LEFT JOIN #tmp_client_cap warncap ON aggr.clientId=warncap.client_id AND aggr.rule_id=warncap.rule_id
      LEFT JOIN (SELECT DISTINCT
                        sp.client_id,
                        sp.eor_employee_id,
                        sp.rule_id,
                        sp.total_sick_time_availble,
                        sp.total_sick_time_taken,
                        sp.prev_year_sick_time_available,
                        ISNULL(warncap.max_accrual_per_year,sr.max_accrual_per_year) AS max_accrual_per_year
                 FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data sp
                 JOIN   (SELECT sph.client_id,
                                sph.eor_employee_id,
                                sph.rule_id,
                                MAX(sph.processeed_history_id) AS Processeed_History_Id
                         FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data sph
                         WHERE  YEAR(sph.last_worked_date) = (SELECT CASE
                                                                       WHEN iteration = 1
                                                                            AND prev_data = 1 THEN
                                                                         preyear
                                                                       ELSE
                                                                         curyear
                                                                     END
                                                              FROM   #tmpyear)
                         GROUP  BY
                          sph.client_id,
                          sph.eor_employee_id,
                          sph.rule_id) AS a ON a.processeed_history_id = sp.processeed_history_id
                 JOIN   #tmp_sick_accrual_rule sr ON sr.rule_id = sp.rule_id
				 AND sr.Is_Deleted=0 AND sr.Is_Active=1
				 LEFT JOIN #tmp_client_cap warncap ON a.client_id=warncap.client_id AND a.rule_id=warncap.rule_id
				 ) AS maxreachedemp ON maxreachedemp.client_id = aggr.clientid
                                                                                                          AND maxreachedemp.eor_employee_id = aggr.eoremployeeid
                                                                                                          AND maxreachedemp.rule_id = aggr.rule_id;
CREATE INDEX IX_#tmp_final_data_employeeaccrualid ON #tmp_final_data(employeeaccrualid)
CREATE INDEX IX_#tmp_final_data_Rule_Id ON #tmp_final_data(Rule_Id)
>>>>>>> 16b1677131... revert 3714
      -- Update Existing Processed Data
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
      UPDATE procData
      SET    Total_Worked_Hours = IIF(calcData.isrehire = 1, calcData.totalworkedhours, procData.total_worked_hours
                                                                                        + calcData.totalworkedhours),
             Total_Sick_Time_Availble = IIF(rle.front_load_hours > 0, rle.front_load_hours, IIF(calcData.isrehire = 0, IIF((procData.total_sick_time_availble
                                                                                                                            + calcData.totalsicktimeavailable
                                                                                                                            + prevyearsicktimeavailable) > calcData.max_accrual_per_year
                                                                                                                           AND calcData.max_accrual_per_year > 0
                                                                                                                           AND (procData.total_sick_time_availble
                                                                                                                                + calcData.totalsicktimeavailable) < calcData.max_accrual_per_year,
                                                                                                                                                  procData.total_sick_time_availble + (
                                                                                                                                                  calcData.max_accrual_per_year -
                                                                                                                                                  (procData.total_sick_time_availble
                                                                                                                                                   + prevyearsicktimeavailable)),
                                                                                                                       IIF(
                                                                                                                       (
                                                                                                                       procData.total_sick_time_availble
                                                                                                                       + calcData.totalsicktimeavailable) >
                                                                                                                       calcData.max_accrual_per_year
                                                                                                                       AND
                                                                                                                       calcData.max_accrual_per_year > 0,
                                                                                                                       calcData.max_accrual_per_year, procData.total_sick_time_availble
                                                                                                                                                      +
                                                                                                                                                  calcData.totalsicktimeavailable)),
  calcData.totalsicktimeavailable)),
  Total_Sick_Time_Taken = IIF(calcData.isrehire = 0, procData.total_sick_time_taken
  + calcData.totalsicktimetaken, calcData.totalsicktimetaken),
  prev_year_sick_time_available = IIF(rle.front_load_hours > 0, 0, IIF(calcData.isrehire = 0, procData.prev_year_sick_time_available, 0)),
  Last_Worked_Date = calcData.lastworkeddate,
  Last_Paid_Date = calcData.lastpaiddate,
  Num_Worked_Days = calcData.employeeworkdays,
  Last_Run_Date = GETDATE(),
  Is_Eligible = IIF(rle.front_load_hours > 0, 1, calcData.iseligible),
  partial_hours = IIF(calcData.isrehire = 1, 0, procdata.partial_hours),
  rule_id = calcData.rule_id,
  processed_week_number = @V_Week_number,
  tmp_id = 1,
  procData.Rehire_Date = ISNULL(calcData.rehiredate, procData.rehire_date)
  FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
  JOIN #tmp_final_data calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
  AND calcData.employeeaccrualid IS NOT NULL
  JOIN #tmp_sick_accrual_rule rle ON procData.rule_id = rle.rule_id
  AND (procData.eor_employee_id = rle.eoremployeeid
  OR rle.eoremployeeid = 0)
  AND (procData.client_id = rle.clientid
  OR rle.clientid = 0)
  AND calcData.rule_id = rle.rule_id
  WHERE  procData.is_deleted = 0
  AND YEAR(calcData.lastworkeddate) = (SELECT CASE
  WHEN iteration = 1
  AND prev_data = 1 THEN
  preyear
  ELSE
  curyear
  END
  FROM   #tmpyear)
  AND NOT EXISTS (SELECT 1
  FROM   #tmpyear
  WHERE  iteration = 1
  AND prev_data = 1);
>>>>>>> 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time

<<<<<<< HEAD
/*Partial Houors 1**********************************************************************************************************************************/
UPDATE procData SET procData.Total_Sick_Time_Availble=IIF(ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year)=0,procData.Total_Sick_Time_Availble+procData.partial_hours,IIF(procData.Total_Sick_Time_Availble+procData.prev_year_sick_time_available+procData.partial_hours<=ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year),procData.Total_Sick_Time_Availble+procData.partial_hours,
IIF(procData.Total_Sick_Time_Availble+procData.prev_year_sick_time_available+procData.partial_hours>ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year)
AND procData.Total_Sick_Time_Availble+procData.prev_year_sick_time_available<ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year),
procData.Total_Sick_Time_Availble+(ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year)-(procData.Total_Sick_Time_Availble+procData.prev_year_sick_time_available)),
ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year))))
	FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
      JOIN      #tmp_sick_accrual_rule rle ON rle.rule_id = procData.rule_id
                                                      AND rle.is_deleted = 0 AND rle.Is_Active=1
	  LEFT JOIN #tmp_client_cap warncap ON procData.Client_Id=warncap.client_id AND procData.rule_id=warncap.rule_id
		   JOIN #tmp_final_data calcData ON procData.Employee_Accrual_Id = calcData.employeeaccrualid
											AND calcData.employeeaccrualid IS NOT NULL
	WHERE  procData.is_deleted = 0
		   AND YEAR(calcData.lastWorkedDate) = (   SELECT CASE WHEN iteration = 1
																	AND prev_data = 1 THEN
																   preyear
															   ELSE curyear
														  END
												   FROM   #tmpyear
											   )
		   AND NOT EXISTS (   SELECT 1
							  FROM   #tmpyear
							  WHERE  iteration = 1
									 AND prev_data = 1
						  ) AND ISNULL(procData.partial_hours,0)>0
						  AND (procData.Total_Sick_Time_Availble+procData.prev_year_sick_time_available)<ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year)
||||||| parent of 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time
/*Partial Houors 1**********************************************************************************************************************************/
UPDATE procData SET procData.Total_Sick_Time_Availble=IIF(procData.Total_Sick_Time_Availble+procData.prev_year_sick_time_available+procData.partial_hours<=ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year),procData.Total_Sick_Time_Availble+procData.partial_hours,
IIF(procData.Total_Sick_Time_Availble+procData.prev_year_sick_time_available+procData.partial_hours>ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year)
AND procData.Total_Sick_Time_Availble+procData.prev_year_sick_time_available<ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year),
procData.Total_Sick_Time_Availble+(ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year)-(procData.Total_Sick_Time_Availble+procData.prev_year_sick_time_available)),
ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year)))
	FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
      JOIN      #tmp_sick_accrual_rule rle ON rle.rule_id = procData.rule_id
                                                      AND rle.is_deleted = 0 AND rle.Is_Active=1
	  LEFT JOIN #tmp_client_cap warncap ON procData.Client_Id=warncap.client_id AND procData.rule_id=warncap.rule_id
		   JOIN #tmp_final_data calcData ON procData.Employee_Accrual_Id = calcData.employeeaccrualid
											AND calcData.employeeaccrualid IS NOT NULL
	WHERE  procData.is_deleted = 0
		   AND YEAR(calcData.lastWorkedDate) = (   SELECT CASE WHEN iteration = 1
																	AND prev_data = 1 THEN
																   preyear
															   ELSE curyear
														  END
												   FROM   #tmpyear
											   )
		   AND NOT EXISTS (   SELECT 1
							  FROM   #tmpyear
							  WHERE  iteration = 1
									 AND prev_data = 1
						  ) AND ISNULL(procData.partial_hours,0)>0
						  AND (procData.Total_Sick_Time_Availble+procData.prev_year_sick_time_available)<ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year)
=======
      SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;
>>>>>>> 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time

<<<<<<< HEAD
	UPDATE procData SET procData.partial_hours=((procData.Total_Worked_Hours/IIF(ISNULL(warncap.Accrual_Min_Hours,rle.Accrual_Min_Hours)!=0,ISNULL(warncap.Accrual_Min_Hours,rle.Accrual_Min_Hours),1))-procData.Total_Sick_Time_Availble)
	FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
      JOIN      #tmp_sick_accrual_rule rle ON rle.rule_id = procData.rule_id
                                                      AND rle.is_deleted = 0 AND rle.Is_Active=1
	  LEFT JOIN #tmp_client_cap warncap ON procData.Client_Id=warncap.client_id AND procData.rule_id=warncap.rule_id
		   JOIN #tmp_final_data calcData ON procData.Employee_Accrual_Id = calcData.employeeaccrualid
											AND calcData.employeeaccrualid IS NOT NULL
	WHERE  procData.is_deleted = 0
		   AND YEAR(calcData.lastWorkedDate) = (   SELECT CASE WHEN iteration = 1
																	AND prev_data = 1 THEN
																   preyear
															   ELSE curyear
														  END
												   FROM   #tmpyear
											   )
		   AND NOT EXISTS (   SELECT 1
							  FROM   #tmpyear
							  WHERE  iteration = 1
									 AND prev_data = 1
						  );

UPDATE procData SET procData.Total_Sick_Time_Availble=IIF(ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year)=0,procData.Total_Sick_Time_Availble+procData.partial_hours,IIF(procData.Total_Sick_Time_Availble+procData.prev_year_sick_time_available+procData.partial_hours<=ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year),procData.Total_Sick_Time_Availble+procData.partial_hours,
IIF(procData.Total_Sick_Time_Availble+procData.prev_year_sick_time_available+procData.partial_hours>ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year)
AND procData.Total_Sick_Time_Availble+procData.prev_year_sick_time_available<ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year),
procData.Total_Sick_Time_Availble+(ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year)-(procData.Total_Sick_Time_Availble+procData.prev_year_sick_time_available)),
ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year))))
	FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
      JOIN      #tmp_sick_accrual_rule rle ON rle.rule_id = procData.rule_id
                                                      AND rle.is_deleted = 0 AND rle.Is_Active=1
	  LEFT JOIN #tmp_client_cap warncap ON procData.Client_Id=warncap.client_id AND procData.rule_id=warncap.rule_id
		   JOIN #tmp_final_data calcData ON procData.Employee_Accrual_Id = calcData.employeeaccrualid
											AND calcData.employeeaccrualid IS NOT NULL
	WHERE  procData.is_deleted = 0
		   AND YEAR(calcData.lastWorkedDate) = (   SELECT CASE WHEN iteration = 1
																	AND prev_data = 1 THEN
																   preyear
															   ELSE curyear
														  END
												   FROM   #tmpyear
											   )
		   AND NOT EXISTS (   SELECT 1
							  FROM   #tmpyear
							  WHERE  iteration = 1
									 AND prev_data = 1
						  ) AND ISNULL(procData.partial_hours,0)<0
/***************************************************************************************************************************************************/      

      UPDATE procData
<<<<<<< HEAD
      SET    procData.prev_year_sick_time_available = CASE
                                                        WHEN calcData.isrehire = 1 THEN
                                                          IIF (sr.is_balance_carry_over = 1
                                                               AND ISNULL(warncap.Balance_Carry_Over_Cap,sr.balance_carry_over_cap) > 0
                                                               AND (calcData.totalsicktimeavailable - calcData.totalsicktimetaken) >= ISNULL(warncap.Balance_Carry_Over_Cap,sr.balance_carry_over_cap), ISNULL(warncap.Balance_Carry_Over_Cap,sr.balance_carry_over_cap),
                                                          (calcData.totalsicktimeavailable - calcData.totalsicktimetaken))
                                                        ELSE
                                                          IIF (sr.is_balance_carry_over = 1
                                                               AND ISNULL(warncap.Balance_Carry_Over_Cap,sr.balance_carry_over_cap) > 0
                                                               AND ((procData.prev_year_sick_time_available
                                                                     + calcData.totalsicktimeavailable) - calcData.totalsicktimetaken) >= ISNULL(warncap.Balance_Carry_Over_Cap,sr.balance_carry_over_cap), ISNULL(warncap.Balance_Carry_Over_Cap,sr.balance_carry_over_cap),
                                                                 ((procData.prev_year_sick_time_available
                                                                   + calcData.totalsicktimeavailable) - calcData.totalsicktimetaken))
                                                      END,
             Last_Worked_Date = IIF(calcData.lastworkeddate > procData.last_worked_date, calcData.lastworkeddate, procData.last_worked_date),
||||||| parent of 74fb353597... re #3714 #3711 Reverted Changes
      SET    Total_Worked_Hours = IIF(calcData.isrehire = 1, calcData.totalworkedhours, procData.total_worked_hours
                                                                                        + calcData.totalworkedhours),
             prev_year_sick_time_available = IIF(calcData.isrehire = 0, procData.prev_year_sick_time_available, 0),
             Total_Sick_Time_Availble = IIF(calcData.isrehire = 0, IIF(calcData.max_accrual_per_year > 0
                                                                       AND calcData.max_accrual_per_year < (procData.total_sick_time_availble
                                                                                                            + calcData.totalsicktimeavailable), max_accrual_per_year, (procData.total_sick_time_availble
                                                                                                                                                                       +
                                        calcData.totalsicktimeavailable)),
                                        IIF(
                                                                   calcData.max_accrual_per_year > 0
                                                                   AND calcData.max_accrual_per_year < calcData.totalsicktimeavailable, max_accrual_per_year, calcData.totalsicktimeavailable)),
             Total_Sick_Time_Taken = IIF(calcData.isrehire = 0, procData.total_sick_time_taken
                                                                + calcData.totalsicktimetaken, calcData.totalsicktimetaken),
             Last_Worked_Date = calcData.lastworkeddate,
=======
      SET    Total_Worked_Hours = IIF(calcData.isrehire = 1, calcData.totalworkedhours, procData.total_worked_hours
                                                                                        + calcData.totalworkedhours),
             Total_Sick_Time_Availble = IIF(calcData.isrehire = 0, procData.total_sick_time_availble
                                                                   + calcData.totalsicktimeavailable, calcData.totalsicktimeavailable),
             Total_Sick_Time_Taken = IIF(calcData.isrehire = 0, procData.total_sick_time_taken
                                                                + calcData.totalsicktimetaken, calcData.totalsicktimetaken),
             prev_year_sick_time_available = IIF(calcData.isrehire = 0, procData.prev_year_sick_time_available, 0),
             Last_Worked_Date = calcData.lastworkeddate,
>>>>>>> 74fb353597... re #3714 #3711 Reverted Changes
             Last_Paid_Date = calcData.lastpaiddate,
             Num_Worked_Days = calcData.employeeworkdays,
             Last_Run_Date = GETDATE(),
             Is_Eligible = calcData.iseligible,
             tmp_id = 1,procData.Rehire_Date=ISNULL(calcData.rehireDate,procData.Rehire_Date)
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_final_data calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
                                              AND calcData.employeeaccrualid IS NOT NULL
             LEFT JOIN #tmp_sick_accrual_rule sr ON sr.rule_id = calcData.rule_id AND sr.Is_Deleted=0 AND sr.Is_Active=1
			 LEFT JOIN #tmp_client_cap warncap ON warncap.client_id=calcData.clientId AND calcData.rule_id=warncap.rule_id
      WHERE  procData.is_deleted = 0
             AND YEAR(calcData.lastworkeddate) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
                                                             preyear
                                                           ELSE
                                                             curyear
                                                         END
                                                  FROM   #tmpyear)
             AND EXISTS (SELECT 1
                         FROM   #tmpyear
                         WHERE  iteration = 1
                                AND prev_data = 1);
||||||| parent of 16b1677131... revert 3714
      UPDATE procData
      SET    Total_Worked_Hours = IIF(calcData.isrehire = 1, calcData.totalworkedhours, procData.total_worked_hours
                                                                                        + calcData.totalworkedhours),
             Total_Sick_Time_Availble = IIF(rle.front_load_hours > 0, rle.front_load_hours, IIF(calcData.isrehire = 0, IIF((procData.total_sick_time_availble
                                                                                                                            + calcData.totalsicktimeavailable
                                                                                                                            + prevyearsicktimeavailable) > calcData.max_accrual_per_year
                                                                                                                           AND calcData.max_accrual_per_year > 0
                                                                                                                           AND (procData.total_sick_time_availble
                                                                                                                                + calcData.totalsicktimeavailable) < calcData.max_accrual_per_year,
                                                                                                                                                  procData.total_sick_time_availble + (
                                                                                                                                                  calcData.max_accrual_per_year -
                                                                                                                                                  (procData.total_sick_time_availble
                                                                                                                                                   + prevyearsicktimeavailable)),
                                                                                                                       IIF(
                                                                                                                       (
                                                                                                                       procData.total_sick_time_availble
                                                                                                                       + calcData.totalsicktimeavailable) >
                                                                                                                       calcData.max_accrual_per_year
                                                                                                                       AND
                                                                                                                       calcData.max_accrual_per_year > 0,
                                                                                                                       calcData.max_accrual_per_year, procData.total_sick_time_availble
                                                                                                                                                      +
                                                                                                                                                  calcData.totalsicktimeavailable)),
  calcData.totalsicktimeavailable)),
  Total_Sick_Time_Taken = IIF(calcData.isrehire = 0, procData.total_sick_time_taken
  + calcData.totalsicktimetaken, calcData.totalsicktimetaken),
  prev_year_sick_time_available = IIF(rle.front_load_hours > 0, 0, IIF(calcData.isrehire = 0, procData.prev_year_sick_time_available, 0)),
  Last_Worked_Date = calcData.lastworkeddate,
  Last_Paid_Date = calcData.lastpaiddate,
  Num_Worked_Days = calcData.employeeworkdays,
  Last_Run_Date = GETDATE(),
  Is_Eligible = IIF(ISNULL(rle.isforceeligibility, 0) = 1, 1, iseligible),
  partial_hours = IIF(calcData.isrehire = 1, 0, procdata.partial_hours),
  rule_id = calcData.rule_id,
  processed_week_number = @V_Week_number,
  tmp_id = 1,
  procData.Rehire_Date = ISNULL(calcData.rehiredate, procData.rehire_date)
  FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
  JOIN #tmp_final_data calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
  AND calcData.employeeaccrualid IS NOT NULL
  JOIN #tmp_sick_accrual_rule rle ON procData.rule_id = rle.rule_id
  AND (procData.eor_employee_id = rle.eoremployeeid
  OR rle.eoremployeeid = 0)
  AND (procData.client_id = rle.clientid
  OR rle.clientid = 0)
  AND calcData.rule_id = rle.rule_id
  WHERE  procData.is_deleted = 0
  AND YEAR(calcData.lastworkeddate) = (SELECT CASE
  WHEN iteration = 1
  AND prev_data = 1 THEN
  preyear
  ELSE
  curyear
  END
  FROM   #tmpyear)
  AND NOT EXISTS (SELECT 1
  FROM   #tmpyear
  WHERE  iteration = 1
  AND prev_data = 1);
=======
	UPDATE procData
	SET    Total_Worked_Hours = IIF(calcData.isRehire = 1 ,
									calcData.totalworkedhours,
									procData.Total_Worked_Hours
									+ calcData.totalworkedhours) ,
		   Total_Sick_Time_Availble = IIF(calcData.isRehire = 0 ,
										  IIF(
											  ( procData.Total_Sick_Time_Availble
												+ calcData.totalsicktimeavailable
												+ prevyearsicktimeavailable
											  ) > calcData.Max_Accrual_Per_Year
											  AND calcData.Max_Accrual_Per_Year > 0
											  AND ( procData.Total_Sick_Time_Availble
													+ calcData.totalsicktimeavailable
												  ) < calcData.Max_Accrual_Per_Year ,
											  procData.Total_Sick_Time_Availble+(calcData.Max_Accrual_Per_Year-
											  ( procData.Total_Sick_Time_Availble
												+ prevyearsicktimeavailable
											  )),
											  IIF(
												  ( procData.Total_Sick_Time_Availble
													+ calcData.totalsicktimeavailable
												  ) > calcData.Max_Accrual_Per_Year
												  AND calcData.Max_Accrual_Per_Year > 0 ,
												  calcData.Max_Accrual_Per_Year,
												  procData.Total_Sick_Time_Availble
												  + calcData.totalsicktimeavailable)),
										  calcData.totalsicktimeavailable) ,
		   Total_Sick_Time_Taken = IIF(calcData.isRehire = 0 ,
									   procData.Total_Sick_Time_Taken
									   + calcData.totalsicktimetaken,
									   calcData.totalsicktimetaken) ,
		   prev_year_sick_time_available = IIF(calcData.isRehire = 0 ,
											   procData.prev_year_sick_time_available,
											   0) ,
		   Last_Worked_Date = calcData.lastWorkedDate ,
		   Last_Paid_Date = calcData.lastPaidDate ,
		   Num_Worked_Days = calcData.employeeworkdays ,
		   Last_Run_Date = GETDATE() ,
		   Is_Eligible = calcData.isEligible ,
		   partial_hours = IIF(calcData.isRehire = 1 ,0,procdata.partial_hours) ,
		   rule_id = calcData.Rule_Id ,
		   processed_week_number = @V_Week_number ,
		   tmp_id = 1,procData.Rehire_Date=ISNULL(calcData.rehireDate,procData.Rehire_Date)
	FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
		   JOIN #tmp_final_data calcData ON procData.Employee_Accrual_Id = calcData.employeeaccrualid
											AND calcData.employeeaccrualid IS NOT NULL
	WHERE  procData.is_deleted = 0
		   AND YEAR(calcData.lastWorkedDate) = (   SELECT CASE WHEN iteration = 1
																	AND prev_data = 1 THEN
																   preyear
															   ELSE curyear
														  END
												   FROM   #tmpyear
											   )
		   AND NOT EXISTS (   SELECT 1
							  FROM   #tmpyear
							  WHERE  iteration = 1
									 AND prev_data = 1
						  );
SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;
>>>>>>> 16b1677131... revert 3714

<<<<<<< HEAD
      SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;

      -- Load new Processed data
      INSERT INTO CapsPay.Sick_Time_Accrual_Processed_Data
                  (client_id,
                   eor_employee_id,
                   work_state,
                   city,
                   total_worked_hours,
                   total_sick_time_availble,
                   total_sick_time_taken,
                   last_worked_date,
                   last_paid_date,
                   rehire_date,
                   last_run_date,
                   num_worked_days,
                   is_eligible,
                   prev_year_sick_time_available,
                   partial_hours,
                   rule_id,
                   processed_week_number,
                   tmp_id)
      SELECT    sickRule.clientid,
                sickRule.eoremployeeid,
                sickRule.workstate,
                sickRule.city,
                CASE
                  WHEN EXISTS (SELECT 1
                               FROM   #tmpyear
                               WHERE  iteration = 1
                                      AND prev_data = 1) THEN
                    0
                  ELSE
                    totalworkedhours
                END AS totalworkedhours,
                CASE
                  WHEN EXISTS (SELECT 1
                               FROM   #tmpyear
                               WHERE  iteration = 1
                                      AND prev_data = 1) THEN
                    0
                  ELSE
                    totalsicktimeavailable
                END AS totalsicktimeavailable,
                CASE
                  WHEN EXISTS (SELECT 1
                               FROM   #tmpyear
                               WHERE  iteration = 1
                                      AND prev_data = 1) THEN
                    0
                  ELSE
                    totalsicktimetaken
                END AS totalsicktimetaken,
                sickRule.lastworkeddate,
                sickRule.lastpaiddate,
                sickRule.rehireDate,
                GETDATE(),
                employeeworkdays,
                iseligible,
                CASE
                  WHEN EXISTS (SELECT 1
                               FROM   #tmpyear
                               WHERE  iteration = 1
                                      AND prev_data = 1) THEN
                    IIF (sr.is_balance_carry_over = 1
                         AND ISNULL(warncap.Balance_Carry_Over_Cap,sr.balance_carry_over_cap) > 0
                         AND (sickRule.totalsicktimeavailable - sickRule.totalsicktimetaken) >= ISNULL(warncap.Balance_Carry_Over_Cap,sr.balance_carry_over_cap), ISNULL(warncap.Balance_Carry_Over_Cap,sr.balance_carry_over_cap), (
                    sickRule.totalsicktimeavailable - sickRule.totalsicktimetaken))
                  ELSE
                    prevyearsicktimeavailable
                END AS prevyearsicktimeavailable,
                /*CASE WHEN EXISTS (   SELECT 1
                                     FROM   #tmpyear
                                     WHERE  iteration = 1
                                            AND prev_data = 1
                                 ) THEN 0
                     ELSE partialHours
                END ,*/
                0 AS partialHours,
                sickRule.rule_id,
                @V_Week_number,				
                1
      FROM      #tmp_final_data sickRule
      LEFT JOIN #tmp_sick_accrual_rule sr ON sr.rule_id = sickRule.rule_id AND sr.Is_Deleted=0 AND sr.Is_Active=1
	  LEFT JOIN #tmp_client_cap warncap ON warncap.client_id=sickRule.clientId AND sickRule.rule_id=warncap.rule_id
      WHERE     sickRule.employeeaccrualid IS NULL;

||||||| parent of ba6c61e465... re #3714 #3711 Implemneted Front load hours
      UPDATE procData
      SET    Total_Worked_Hours = IIF(calcData.isrehire = 1, calcData.totalworkedhours, procData.total_worked_hours
                                                                                        + calcData.totalworkedhours),
             Total_Sick_Time_Availble = IIF(rle.front_load_hours > 0, rle.front_load_hours, IIF(calcData.isrehire = 0, IIF((procData.total_sick_time_availble
                                                                                                                            + calcData.totalsicktimeavailable
                                                                                                                            + prevyearsicktimeavailable) > calcData.max_accrual_per_year
                                                                                                                           AND calcData.max_accrual_per_year > 0
                                                                                                                           AND (procData.total_sick_time_availble
                                                                                                                                + calcData.totalsicktimeavailable) < calcData.max_accrual_per_year,
                                                                                                                                                  procData.total_sick_time_availble + (
                                                                                                                                                  calcData.max_accrual_per_year -
                                                                                                                                                  (procData.total_sick_time_availble
                                                                                                                                                   + prevyearsicktimeavailable)),
                                                                                                                       IIF(
                                                                                                                       (
                                                                                                                       procData.total_sick_time_availble
                                                                                                                       + calcData.totalsicktimeavailable) >
                                                                                                                       calcData.max_accrual_per_year
                                                                                                                       AND
                                                                                                                       calcData.max_accrual_per_year > 0,
                                                                                                                       calcData.max_accrual_per_year, procData.total_sick_time_availble
                                                                                                                                                      +
                                                                                                                                                  calcData.totalsicktimeavailable)),
  calcData.totalsicktimeavailable)),
  Total_Sick_Time_Taken = IIF(calcData.isrehire = 0, procData.total_sick_time_taken
  + calcData.totalsicktimetaken, calcData.totalsicktimetaken),
  prev_year_sick_time_available = IIF(rle.front_load_hours > 0, 0, IIF(calcData.isrehire = 0, procData.prev_year_sick_time_available, 0)),
  Last_Worked_Date = calcData.lastworkeddate,
  Last_Paid_Date = calcData.lastpaiddate,
  Num_Worked_Days = calcData.employeeworkdays,
  Last_Run_Date = GETDATE(),
  Is_Eligible = IIF(rle.front_load_hours > 0, 1, calcData.iseligible),
  partial_hours = IIF(calcData.isrehire = 1, 0, procdata.partial_hours),
  rule_id = calcData.rule_id,
  processed_week_number = @V_Week_number,
  tmp_id = 1,
  procData.Rehire_Date = ISNULL(calcData.rehiredate, procData.rehire_date)
  FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
  JOIN #tmp_final_data calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
  AND calcData.employeeaccrualid IS NOT NULL
  JOIN #tmp_sick_accrual_rule rle ON procData.rule_id = rle.rule_id
  AND calcData.rule_id = rle.rule_id
  WHERE  procData.is_deleted = 0
  AND YEAR(calcData.lastworkeddate) = (SELECT CASE
  WHEN iteration = 1
  AND prev_data = 1 THEN
  preyear
  ELSE
  curyear
  END
  FROM   #tmpyear)
  AND NOT EXISTS (SELECT 1
  FROM   #tmpyear
  WHERE  iteration = 1
  AND prev_data = 1);

=======
    UPDATE procData
    SET    Total_Worked_Hours = IIF(calcData.isrehire = 1, calcData.totalworkedhours, procData.total_worked_hours
                                                                                      + calcData.totalworkedhours),
           Total_Sick_Time_Availble = IIF(rle.front_load_hours > 0, rle.front_load_hours, IIF(calcData.isrehire = 0, IIF((procData.total_sick_time_availble
                                                                                                                          + calcData.totalsicktimeavailable
                                                                                                                          + prevyearsicktimeavailable) > calcData.max_accrual_per_year
                                                                                                                         AND calcData.max_accrual_per_year > 0
                                                                                                                         AND (procData.total_sick_time_availble
                                                                                                                              + calcData.totalsicktimeavailable) < calcData.max_accrual_per_year,
                                                                                                                                                procData.total_sick_time_availble + (
                                                                                                                                                calcData.max_accrual_per_year -
                                                                                                                                                (procData.total_sick_time_availble
                                                                                                                                                 + prevyearsicktimeavailable)),
                                                                                                                     IIF(
                                                                                                                     (
                                                                                                                     procData.total_sick_time_availble
                                                                                                                     + calcData.totalsicktimeavailable) >
                                                                                                                     calcData.max_accrual_per_year
                                                                                                                     AND
                                                                                                                     calcData.max_accrual_per_year > 0,
                                                                                                                     calcData.max_accrual_per_year, procData.total_sick_time_availble
                                                                                                                                                    +
                                                                                                                                                calcData.totalsicktimeavailable)),
                                                                                                                                                                         calcData.totalsicktimeavailable)),
           Total_Sick_Time_Taken = IIF(calcData.isrehire = 0, procData.total_sick_time_taken
                                                              + calcData.totalsicktimetaken, calcData.totalsicktimetaken),
           prev_year_sick_time_available = IIF(rle.front_load_hours > 0, 0, IIF(calcData.isrehire = 0, procData.prev_year_sick_time_available, 0)),
           Last_Worked_Date = calcData.lastworkeddate,
           Last_Paid_Date = calcData.lastpaiddate,
           Num_Worked_Days = calcData.employeeworkdays,
           Last_Run_Date = GETDATE(),
           Is_Eligible = IIF(ISNULL(sr.isForceEligibility, 0) = 1, 1, iseligible),
           partial_hours = IIF(calcData.isrehire = 1, 0, procdata.partial_hours),
           rule_id = calcData.rule_id,
           processed_week_number = @V_Week_number,
           tmp_id = 1,
           procData.Rehire_Date = ISNULL(calcData.rehiredate, procData.rehire_date)
    FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
           JOIN #tmp_final_data calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
                                            AND calcData.employeeaccrualid IS NOT NULL
           JOIN #tmp_sick_accrual_rule rle ON procData.rule_id = rle.rule_id
                                              AND calcData.rule_id = rle.rule_id
    WHERE  procData.is_deleted = 0
           AND YEAR(calcData.lastworkeddate) = (SELECT CASE
                                                         WHEN iteration = 1
                                                              AND prev_data = 1 THEN
                                                           preyear
                                                         ELSE
                                                           curyear
                                                       END
                                                FROM   #tmpyear)
           AND NOT EXISTS (SELECT 1
                           FROM   #tmpyear
                           WHERE  iteration = 1
                                  AND prev_data = 1); 
    
>>>>>>> ba6c61e465... re #3714 #3711 Implemneted Front load hours
||||||| parent of e0eee788f1... re #3711 changes for Front load hours
    UPDATE procData
    SET    Total_Worked_Hours = IIF(calcData.isrehire = 1, calcData.totalworkedhours, procData.total_worked_hours
                                                                                      + calcData.totalworkedhours),
           Total_Sick_Time_Availble = IIF(rle.front_load_hours > 0, rle.front_load_hours, IIF(calcData.isrehire = 0, IIF((procData.total_sick_time_availble
                                                                                                                          + calcData.totalsicktimeavailable
                                                                                                                          + prevyearsicktimeavailable) > calcData.max_accrual_per_year
                                                                                                                         AND calcData.max_accrual_per_year > 0
                                                                                                                         AND (procData.total_sick_time_availble
                                                                                                                              + calcData.totalsicktimeavailable) < calcData.max_accrual_per_year,
                                                                                                                                                procData.total_sick_time_availble + (
                                                                                                                                                calcData.max_accrual_per_year -
                                                                                                                                                (procData.total_sick_time_availble
                                                                                                                                                 + prevyearsicktimeavailable)),
                                                                                                                     IIF(
                                                                                                                     (
                                                                                                                     procData.total_sick_time_availble
                                                                                                                     + calcData.totalsicktimeavailable) >
                                                                                                                     calcData.max_accrual_per_year
                                                                                                                     AND
                                                                                                                     calcData.max_accrual_per_year > 0,
                                                                                                                     calcData.max_accrual_per_year, procData.total_sick_time_availble
                                                                                                                                                    +
                                                                                                                                                calcData.totalsicktimeavailable)),
                                                                                                                                                                         calcData.totalsicktimeavailable)),
           Total_Sick_Time_Taken = IIF(calcData.isrehire = 0, procData.total_sick_time_taken
                                                              + calcData.totalsicktimetaken, calcData.totalsicktimetaken),
           prev_year_sick_time_available = IIF(rle.front_load_hours > 0, 0, IIF(calcData.isrehire = 0, procData.prev_year_sick_time_available, 0)),
           Last_Worked_Date = calcData.lastworkeddate,
           Last_Paid_Date = calcData.lastpaiddate,
           Num_Worked_Days = calcData.employeeworkdays,
           Last_Run_Date = GETDATE(),
           Is_Eligible = IIF(ISNULL(rle.isForceEligibility, 0) = 1, 1, iseligible),
           partial_hours = IIF(calcData.isrehire = 1, 0, procdata.partial_hours),
           rule_id = calcData.rule_id,
           processed_week_number = @V_Week_number,
           tmp_id = 1,
           procData.Rehire_Date = ISNULL(calcData.rehiredate, procData.rehire_date)
    FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
           JOIN #tmp_final_data calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
                                            AND calcData.employeeaccrualid IS NOT NULL
           JOIN #tmp_sick_accrual_rule rle ON procData.rule_id = rle.rule_id
                                              AND calcData.rule_id = rle.rule_id
    WHERE  procData.is_deleted = 0
           AND YEAR(calcData.lastworkeddate) = (SELECT CASE
                                                         WHEN iteration = 1
                                                              AND prev_data = 1 THEN
||||||| parent of 6b8f03ca02... re #3714 Changes
    UPDATE procData
    SET    Total_Worked_Hours = IIF(calcData.isrehire = 1, calcData.totalworkedhours, procData.total_worked_hours
                                                                                      + calcData.totalworkedhours),
           Total_Sick_Time_Availble = IIF(rle.front_load_hours > 0, rle.front_load_hours, IIF(calcData.isrehire = 0, IIF((procData.total_sick_time_availble
                                                                                                                          + calcData.totalsicktimeavailable
                                                                                                                          + prevyearsicktimeavailable) > calcData.max_accrual_per_year
                                                                                                                         AND calcData.max_accrual_per_year > 0
                                                                                                                         AND (procData.total_sick_time_availble
                                                                                                                              + calcData.totalsicktimeavailable) < calcData.max_accrual_per_year,
                                                                                                                                                procData.total_sick_time_availble + (
                                                                                                                                                calcData.max_accrual_per_year -
                                                                                                                                                (procData.total_sick_time_availble
                                                                                                                                                 + prevyearsicktimeavailable)),
                                                                                                                     IIF(
                                                                                                                     (
                                                                                                                     procData.total_sick_time_availble
                                                                                                                     + calcData.totalsicktimeavailable) >
                                                                                                                     calcData.max_accrual_per_year
                                                                                                                     AND
                                                                                                                     calcData.max_accrual_per_year > 0,
                                                                                                                     calcData.max_accrual_per_year, procData.total_sick_time_availble
                                                                                                                                                    +
                                                                                                                                                calcData.totalsicktimeavailable)),
                                                                                                                                                                         calcData.totalsicktimeavailable)),
           Total_Sick_Time_Taken = IIF(calcData.isrehire = 0, procData.total_sick_time_taken
                                                              + calcData.totalsicktimetaken, calcData.totalsicktimetaken),
           prev_year_sick_time_available = IIF(rle.front_load_hours > 0, 0, IIF(calcData.isrehire = 0, procData.prev_year_sick_time_available, 0)),
           Last_Worked_Date = calcData.lastworkeddate,
           Last_Paid_Date = calcData.lastpaiddate,
           Num_Worked_Days = calcData.employeeworkdays,
           Last_Run_Date = GETDATE(),
           Is_Eligible = IIF(ISNULL(sr.isForceEligibility, 0) = 1, 1, iseligible),
           partial_hours = IIF(calcData.isrehire = 1, 0, procdata.partial_hours),
           rule_id = calcData.rule_id,
           processed_week_number = @V_Week_number,
           tmp_id = 1,
           procData.Rehire_Date = ISNULL(calcData.rehiredate, procData.rehire_date)
    FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
           JOIN #tmp_final_data calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
                                            AND calcData.employeeaccrualid IS NOT NULL
           JOIN #tmp_sick_accrual_rule rle ON procData.rule_id = rle.rule_id
                                              AND calcData.rule_id = rle.rule_id
    WHERE  procData.is_deleted = 0
           AND YEAR(calcData.lastworkeddate) = (SELECT CASE
                                                         WHEN iteration = 1
                                                              AND prev_data = 1 THEN
=======
    UPDATE procData
    SET    Total_Worked_Hours = IIF(calcData.isrehire = 1, calcData.totalworkedhours, procData.total_worked_hours
                                                                                      + calcData.totalworkedhours),
           Total_Sick_Time_Availble = IIF(rle.front_load_hours > 0, rle.front_load_hours, IIF(calcData.isrehire = 0, IIF((procData.total_sick_time_availble
                                                                                                                          + calcData.totalsicktimeavailable
                                                                                                                          + prevyearsicktimeavailable) > calcData.max_accrual_per_year
                                                                                                                         AND calcData.max_accrual_per_year > 0
                                                                                                                         AND (procData.total_sick_time_availble
                                                                                                                              + calcData.totalsicktimeavailable) < calcData.max_accrual_per_year,
                                                                                                                                                procData.total_sick_time_availble + (
                                                                                                                                                calcData.max_accrual_per_year -
                                                                                                                                                (procData.total_sick_time_availble
                                                                                                                                                 + prevyearsicktimeavailable)),
                                                                                                                     IIF(
                                                                                                                     (
                                                                                                                     procData.total_sick_time_availble
                                                                                                                     + calcData.totalsicktimeavailable) >
                                                                                                                     calcData.max_accrual_per_year
                                                                                                                     AND
                                                                                                                     calcData.max_accrual_per_year > 0,
                                                                                                                     calcData.max_accrual_per_year, procData.total_sick_time_availble
                                                                                                                                                    +
                                                                                                                                                calcData.totalsicktimeavailable)),
                                                                                                                                                                         calcData.totalsicktimeavailable)),
           Total_Sick_Time_Taken = IIF(calcData.isrehire = 0, procData.total_sick_time_taken
                                                              + calcData.totalsicktimetaken, calcData.totalsicktimetaken),
           prev_year_sick_time_available = IIF(rle.front_load_hours > 0, 0, IIF(calcData.isrehire = 0, procData.prev_year_sick_time_available, 0)),
           Last_Worked_Date = calcData.lastworkeddate,
           Last_Paid_Date = calcData.lastpaiddate,
           Num_Worked_Days = calcData.employeeworkdays,
           Last_Run_Date = GETDATE(),
           Is_Eligible = IIF(ISNULL(rle.isForceEligibility, 0) = 1, 1, iseligible),
           partial_hours = IIF(calcData.isrehire = 1, 0, procdata.partial_hours),
           rule_id = calcData.rule_id,
           processed_week_number = @V_Week_number,
           tmp_id = 1,
           procData.Rehire_Date = ISNULL(calcData.rehiredate, procData.rehire_date)
    FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
           JOIN #tmp_final_data calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
                                            AND calcData.employeeaccrualid IS NOT NULL
           JOIN #tmp_sick_accrual_rule rle ON procData.rule_id = rle.rule_id
                                              AND calcData.rule_id = rle.rule_id
    WHERE  procData.is_deleted = 0
           AND YEAR(calcData.lastworkeddate) = (SELECT CASE
                                                         WHEN iteration = 1
                                                              AND prev_data = 1 THEN
>>>>>>> 6b8f03ca02... re #3714 Changes
                                                           preyear
                                                         ELSE
                                                           curyear
                                                       END
                                                FROM   #tmpyear)
           AND NOT EXISTS (SELECT 1
                           FROM   #tmpyear
                           WHERE  iteration = 1
                                  AND prev_data = 1); 
    
=======
      UPDATE procData
      SET    Total_Worked_Hours = IIF(calcData.isrehire = 1, calcData.totalworkedhours, procData.total_worked_hours
                                                                                        + calcData.totalworkedhours),
             Total_Sick_Time_Availble = IIF(rle.front_load_hours > 0, rle.front_load_hours, IIF(calcData.isrehire = 0, IIF((procData.total_sick_time_availble
                                                                                                                            + calcData.totalsicktimeavailable
                                                                                                                            + prevyearsicktimeavailable) > calcData.max_accrual_per_year
                                                                                                                           AND calcData.max_accrual_per_year > 0
                                                                                                                           AND (procData.total_sick_time_availble
                                                                                                                                + calcData.totalsicktimeavailable) < calcData.max_accrual_per_year,
                                                                                                                                                  procData.total_sick_time_availble + (
                                                                                                                                                  calcData.max_accrual_per_year -
                                                                                                                                                  (procData.total_sick_time_availble
                                                                                                                                                   + prevyearsicktimeavailable)),
                                                                                                                       IIF(
                                                                                                                       (
                                                                                                                       procData.total_sick_time_availble
                                                                                                                       + calcData.totalsicktimeavailable) >
                                                                                                                       calcData.max_accrual_per_year
                                                                                                                       AND
                                                                                                                       calcData.max_accrual_per_year > 0,
                                                                                                                       calcData.max_accrual_per_year, procData.total_sick_time_availble
                                                                                                                                                      +
                                                                                                                                                  calcData.totalsicktimeavailable)),
  calcData.totalsicktimeavailable)),
  Total_Sick_Time_Taken = IIF(calcData.isrehire = 0, procData.total_sick_time_taken
  + calcData.totalsicktimetaken, calcData.totalsicktimetaken),
  prev_year_sick_time_available = IIF(rle.front_load_hours > 0, 0, IIF(calcData.isrehire = 0, procData.prev_year_sick_time_available, 0)),
  Last_Worked_Date = calcData.lastworkeddate,
  Last_Paid_Date = calcData.lastpaiddate,
  Num_Worked_Days = calcData.employeeworkdays,
  Last_Run_Date = GETDATE(),
  Is_Eligible = IIF(ISNULL(rle.isforceeligibility, 0) = 1, 1, iseligible),
  partial_hours = IIF(calcData.isrehire = 1, 0, procdata.partial_hours),
  rule_id = calcData.rule_id,
  processed_week_number = @V_Week_number,
  tmp_id = 1,
  procData.Rehire_Date = ISNULL(calcData.rehiredate, procData.rehire_date)
  FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
  JOIN #tmp_final_data calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
  AND calcData.employeeaccrualid IS NOT NULL
  JOIN #tmp_sick_accrual_rule rle ON procData.rule_id = rle.rule_id
  AND calcData.rule_id = rle.rule_id
  WHERE  procData.is_deleted = 0
  AND YEAR(calcData.lastworkeddate) = (SELECT CASE
  WHEN iteration = 1
  AND prev_data = 1 THEN
  preyear
  ELSE
  curyear
  END
  FROM   #tmpyear)
  AND NOT EXISTS (SELECT 1
  FROM   #tmpyear
  WHERE  iteration = 1
  AND prev_data = 1);

>>>>>>> e0eee788f1... re #3711 changes for Front load hours
      SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;

      INSERT INTO CapsPay.Sick_Time_Accrual_Processed_History_Data
                  (client_id,
                   eor_employee_id,
                   work_state,
                   city,
                   total_worked_hours,
                   total_sick_time_availble,
                   total_sick_time_taken,
                   last_worked_date,
                   last_paid_date,
                   rehire_date,
                   last_run_date,
                   num_worked_days,
                   is_eligible,
                   prev_year_sick_time_available,
                   partial_hours,
                   rule_id,
                   is_deleted,
                   processed_week_number)
      SELECT clientid,
             eoremployeeid,
             workstate,
             city,
             totalworkedhours AS totalworkedhours,
             totalsicktimeavailable AS totalsicktimeavailable,
             totalsicktimetaken AS totalsicktimetaken,
             lastworkeddate,
             lastpaiddate,
             sickRule.rehireDate,
             GETDATE(),
             employeeworkdays,
             iseligible,
             ISNULL(prevyearsicktimeavailable, 0) AS prevyearsicktimeavailable,
             partialhours,
             rule_id,
             0,
             @V_Week_number
      FROM   #tmp_final_data sickRule
      WHERE  CASE
               WHEN EXISTS (SELECT 1
                            FROM   #tmpyear
                            WHERE  iteration = 1
                                   AND prev_data = 1) THEN
                 1
               ELSE
                 0
             END = 1;

      IF OBJECT_ID('tempdb..#tmp_emp_sick_rule') IS NOT NULL
        DROP TABLE #tmp_emp_sick_rule;

      IF OBJECT_ID('tempdb..#tmp_variables') IS NOT NULL
        DROP TABLE #tmp_variables;

      IF OBJECT_ID('tempdb..#tmp_sick_time_details') IS NOT NULL
        DROP TABLE #tmp_sick_time_details;

      IF OBJECT_ID('tempdb..#tmp_sick_details') IS NOT NULL
        DROP TABLE #tmp_sick_details;

      IF OBJECT_ID('tempdb..#tmp_aagrt') IS NOT NULL
        DROP TABLE #tmp_aagrt;

      IF OBJECT_ID('tempdb..#tmp_final_data') IS NOT NULL
        DROP TABLE #tmp_final_data;

      IF @V_Row_Count > 0
        BEGIN
            -- Maintain history
            INSERT INTO CapsPay.Sick_Time_Accrual_Processed_History_Data
                        (client_id,
                         eor_employee_id,
                         work_state,
                         city,
                         total_worked_hours,
                         total_sick_time_availble,
                         total_sick_time_taken,
                         last_worked_date,
                         last_paid_date,
                         rehire_date,
                         last_run_date,
                         num_worked_days,
                         is_eligible,
                         prev_year_sick_time_available,
                         partial_hours,
                         rule_id,
                         processed_week_number)
            SELECT DISTINCT
                   client_id,
                   eor_employee_id,
                   work_state,
                   city,
                   total_worked_hours,
                   total_sick_time_availble,
                   total_sick_time_taken,
                   last_worked_date,
                   last_paid_date,
                   sp.Rehire_Date,
                   last_run_date,
                   num_worked_days,
                   is_eligible,
                   prev_year_sick_time_available,
                   partial_hours,
                   rule_id,
                   @V_Week_number
            FROM   CapsPay.Sick_Time_Accrual_Processed_Data sp
            WHERE  last_run_date = FORMAT(GETDATE(), 'yyyy-MM-dd')
                   AND is_deleted = 0
                   AND ISNULL(tmp_id, 0) = 1
                   AND CASE
                         WHEN EXISTS (SELECT 1
                                      FROM   #tmpyear
                                      WHERE  iteration = 2) THEN
||||||| parent of f661d13f88... re #3711 changes For Client Sick time Rule to CapspayDb Folder
    BEGIN

        DECLARE @V_Row_Count INT = 0;
        DECLARE @V_Week_number INT = 0;

        IF OBJECT_ID('tempdb..#tmp_int_data') IS NOT NULL
            TRUNCATE TABLE #tmp_int_data;

        -- Get Employee Weekly Work Details
        SELECT   DISTINCT t1.Client_Id clientId ,
                 t1.Eor_Employee_Id AS eorEmployeeId ,
                 t1.Work_State AS workState ,
                 CASE WHEN ISNULL(t2.City, '') = ''
                           AND t1.City IS NOT NULL THEN t1.City
                      WHEN t2.City IS NOT NULL THEN t2.City
                      ELSE t1.City
                 END AS city ,
                 CONVERT(DECIMAL(18, 6), t1.Worked_Hours) AS workedHours ,
                 CONVERT(DECIMAL(18, 6), t1.total_worked_hours) AS empTotalWorkedHrs ,
                 CONVERT(DECIMAL(18, 6), t1.Sick_Time_Applied_Hours) AS sickTimeAppliedHours ,
                 t1.Last_Worked_Date AS lastWorkedDate ,
                 t1.first_worked_date AS firstWorkedDate ,
                 t1.Last_Paid_Date AS lastPaidDate ,
                 t1.Hire_Date AS hireDate ,
                 t1.Rehire_Date AS rehireDate ,
                 t1.Client_Employee_Count AS clientEmployeeCount ,
                 ( t1.Employee_Work_Days + ISNULL(t2.Num_Worked_Days, 0)) AS employeeWorkDays ,
                 t2.Employee_Accrual_Id employeeAccrualId ,
                 t2.Last_Worked_Date AS previousWorkedDate ,
                 CASE WHEN t1.Work_State IS NOT NULL
                           AND ISNULL(t2.City, '') = ISNULL(t1.City, '') THEN
                          COALESCE(t2.Total_Worked_Hours, 0)
                      ELSE 0
                 END AS totalWorkedHours ,
                 COALESCE(t2.Total_Sick_Time_Availble, 0) AS totalSickTimeAvailable ,
                 COALESCE(t2.Total_Sick_Time_Taken, 0) AS totalSickTimeTaken ,
                 COALESCE(t2.prev_year_sick_time_available, 0) AS prevYearSickTimeAvailable ,
                 COALESCE(t2.partial_hours, 0) AS partialHours ,
                 COALESCE(t4.Max_Accrual_Per_Year, t3.Max_Accrual_Per_Year, 0) AS clientmax_accrual_per_year ,
                 t1.processed_week_number AS Processed_Week_Number ,
                 t1.Employee_Work_Days AS currentWorkDays ,
                 ROW_NUMBER() OVER ( ORDER BY t1.Eor_Employee_Id ,
                                              t1.Client_Id
                                   ) AS rowNumber
        INTO     #tmp_int_data
        FROM     CapsPay.Sick_Time_Accrual_Caps_Weekly_Data t1
                 LEFT JOIN CapsPay.Client_Sick_Time_Accrual_Rule t3 ON t1.Client_Id = t3.Client_Id
                                                                       AND t3.Is_Deleted = 0 AND t3.Is_Active=1
                 LEFT JOIN CapsPay.Client_Employee_Sick_Time_Accrual t4 ON t4.Client_Id = t1.Client_Id
                                                                           AND t4.Eor_Employee_Id = t1.Eor_Employee_Id
                 LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data t2 ON t1.Client_Id = t2.Client_Id
                                                                          AND t2.is_deleted = 0
                                                                          AND t1.Eor_Employee_Id = t2.Eor_Employee_Id
                                                                          AND t1.Work_State = t2.Work_State
                                                                          AND COALESCE(t1.City, '') = COALESCE(t2.City, '')
                                                                          AND t2.Last_Worked_Date <= t1.Last_Worked_Date
                                                                          AND t2.Last_Run_Date = (   SELECT MAX(t4.Last_Run_Date)
                                                                                                     FROM   CapsPay.Sick_Time_Accrual_Processed_Data t4
                                                                                                     WHERE  t4.Client_Id = t2.Client_Id
                                                                                                            AND t4.Eor_Employee_Id = t2.Eor_Employee_Id
                                                                                                            AND t4.Work_State = t2.Work_State
                                                                                                            AND COALESCE(t4.City, '') = COALESCE(t2.City, '')
                                                                                                            AND t4.is_deleted = 0
                                                                                                 )
        WHERE    t1.Is_Processed = 0
                 AND t1.is_deleted = 0
                 AND YEAR(t1.Last_Worked_Date) = (   SELECT CASE WHEN iteration = 1
                                                                      AND prev_data = 1 THEN
                                                                     preyear
                                                                 ELSE curyear
                                                            END
                                                     FROM   #tmpyear
                                                 )
        ORDER BY t1.Eor_Employee_Id;


        SET @V_Week_number = (   SELECT MIN(Processed_Week_Number)
                                 FROM   #tmp_int_data
                             );
        IF OBJECT_ID('tempdb..#tmp_sick_data') IS NOT NULL
            TRUNCATE TABLE #tmp_sick_data;
        SELECT   eorEmployeeId ,
                 clientId ,
                 workState ,
                 city ,
                 MAX(totalSickTimeTaken) AS totalSickTimeTaken ,
                 SUM(CONVERT(DECIMAL(18, 6), workedHours)) AS workedHours ,
                 SUM(CONVERT(DECIMAL(18, 6), empTotalWorkedHrs)) AS empTotalWorkedHrs ,
                 SUM(CONVERT(DECIMAL(18, 6), sickTimeAppliedHours)) AS sickTimeAppliedHours ,
                 MAX(employeeWorkDays) AS employeeWorkDays ,
                 MAX(CONVERT(DECIMAL(18, 6), totalWorkedHours)) AS totalWorkedHours ,
                 MAX(CONVERT(DECIMAL(18, 6), totalSickTimeAvailable)) AS totalSickTimeAvailable ,
                 MAX(CONVERT(DECIMAL(18, 6), prevYearSickTimeAvailable)) AS prevYearSickTimeAvailable ,
                 SUM(currentWorkDays) AS currentWorkDays ,
                 MAX(rowNumber) AS rowNumber ,
                 MIN(firstWorkedDate) AS firstWorkedDate
        INTO     #tmp_sick_data
        FROM     #tmp_int_data
        GROUP BY eorEmployeeId ,
                 clientId ,
                 workState ,
                 city;

        IF OBJECT_ID('tempdb..#tmp_emp_weekly_work_details') IS NOT NULL
            TRUNCATE TABLE #tmp_emp_weekly_work_details;

        SELECT t1.clientId ,
               t1.eorEmployeeId ,
               t1.workState ,
               t1.city ,
               CONVERT(DECIMAL(18, 6), t2.workedHours) AS workedHours ,
               CONVERT(DECIMAL(18, 6), t2.empTotalWorkedHrs) AS empTotalWorkedHrs ,
               CONVERT(DECIMAL(18, 6), t2.sickTimeAppliedHours) AS sickTimeAppliedHours ,
               t1.lastWorkedDate ,
               t2.firstWorkedDate ,
               t1.lastPaidDate ,
               t1.hireDate ,
               t1.rehireDate ,
               t1.clientEmployeeCount ,
               t2.employeeWorkDays ,
               t1.employeeAccrualId ,
               t1.previousWorkedDate ,
               CONVERT(DECIMAL(18, 6), t2.totalWorkedHours) AS totalWorkedHours ,
               CONVERT(DECIMAL(18, 6), t2.totalSickTimeAvailable) AS totalSickTimeAvailable ,
               CONVERT(DECIMAL(18, 6), t2.totalSickTimeTaken) AS totalSickTimeTaken ,
               CONVERT(DECIMAL(18, 6), t2.prevYearSickTimeAvailable) AS prevYearSickTimeAvailable ,
               CONVERT(DECIMAL(18, 6), t1.partialHours) AS partialHours ,
               t1.clientmax_accrual_per_year ,
               t1.Processed_Week_Number ,
               t2.currentWorkDays ,
               t1.rowNumber
        INTO   #tmp_emp_weekly_work_details
        FROM   #tmp_int_data t1
               JOIN #tmp_sick_data t2 ON t2.rowNumber = t1.rowNumber
                                         AND t2.eorEmployeeId = t1.eorEmployeeId
                                         AND t2.clientId = t1.clientId
                                         AND t2.workState = t1.workState
                                         AND t2.city = t1.city;

        IF OBJECT_ID('tempdb..#tmp_sick_time_details') IS NOT NULL
            DROP TABLE #tmp_sick_time_details;

        SELECT /*CONVERT(DECIMAL(18,6),empDetail.totalWorkedHours) +*/ CONVERT(
                                                                                  DECIMAL(18, 6) ,
                                                                                  empDetail.workedHours
                                                                              ) AS workedhours ,
                                                                       CONVERT(
                                                                                  DECIMAL(18, 6) ,
                                                                                  empDetail.partialHours
                                                                              ) AS partialHours ,
                    ISNULL(clsick.accrual_rate, sick.accrual_rate) AS accrual_rate,
                    ISNULL(clsick.accrual_min_hours, sick.accrual_min_hours) AS accrual_min_hours,
                                                                       CONVERT(
                                                                                  DECIMAL(18, 6) ,
                                                                                  empDetail.totalSickTimeAvailable
                                                                              ) AS totalSickTimeAvailable ,
                                                                       CONVERT(
                                                                                  DECIMAL(18, 6) ,
                                                                                  empDetail.prevYearSickTimeAvailable
                                                                              ) AS prevYearSickTimeAvailable ,
                                                                       COALESCE(empSick.max_accrual_per_year, clsick.max_accrual_per_year, sick.max_accrual_per_year) AS max_accrual_per_year,
                                                                       sick.Max_Accrual_Per_Year ,
                                                                       sick.Rule_Id ,
                                                                       empDetail.eorEmployeeId ,
                                                                       empDetail.clientId ,
                                                                       empDetail.workState ,
                                                                       sick.city ,
                                                                       CONVERT(
                                                                                  DECIMAL(18, 6) ,
                                                                                  empDetail.empTotalWorkedHrs
                                                                              ) AS empTotalWorkedHrs ,
                                                                       empDetail.currentWorkDays AS currentWorkDays,
ISNULL(clsick.is_carry_on_rehire, sick.is_carry_on_rehire) AS is_carry_on_rehire,
                    ISNULL(clsick.rehired_days, sick.rehired_days) AS rehired_days,
                    ISNULL(clsick.employee_min_work_hours, sick.employee_min_work_hours) AS employee_min_work_hours,
                    ISNULL(clsick.employee_min_work_days, sick.employee_min_work_days) AS employee_min_work_days,
                    ISNULL(clsick.wait_period_days, sick.wait_period_days) AS wait_period_days,
                    COALESCE(empSick.front_load_hours, clsick.front_load_all_employees, 0) AS Front_Load_Hours
        INTO                                                           #tmp_sick_time_details
        FROM                                                           CapsPay.Sick_Time_Accrual_Rule sick
                                                                       JOIN #tmp_emp_weekly_work_details empDetail ON empDetail.workState = sick.State AND sick.Is_Deleted=0 AND sick.Is_Active=1
          LEFT JOIN CapsPay.Client_Sick_Time_Accrual_Rule clsick ON clsick.client_id = empDetail.clientid
                                                                    AND clsick.sick_time_rule_id = sick.rule_id
                                                                    AND clsick.is_active = 1
                                                                    AND clsick.is_deleted = 0
          LEFT JOIN CapsPay.Client_Employee_Sick_Time_Accrual empSick ON empSick.eor_employee_id = empDetail.eoremployeeid
                                                                         AND empSick.client_id = empDetail.clientid
                                                                         AND sick.rule_id = empSick.sick_time_rule_id
                                                                         AND empSick.is_apply_sick_time = 1
                                                                         AND empSick.is_deleted = 0
        WHERE                                                          empDetail.workState = sick.State
                                                                       AND empDetail.city = sick.city
                                                                       AND sick.Is_Deleted = 0
                                                                       AND sick.Is_Active = 1
                                                                       AND sick.Effective_Date <= GETDATE();


        SELECT /*CASE WHEN CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) >= CONVERT(
                                                                                      DECIMAL(18, 6) ,
                                                                                      MAX(t1.Accrual_Min_Hours)
                                                                                  ) THEN
            ( CONVERT(DECIMAL(18, 6), SUM(t1.workedhours))
              / CONVERT(DECIMAL(18, 6), MAX(t1.Accrual_Min_Hours))
            )
            * CONVERT(DECIMAL(18, 6), MAX(t1.Accrual_Rate))
                      ELSE 0
                 END AS Calculated_Sick_Time ,*/

                 ( CONVERT(DECIMAL(18, 6), SUM(t1.workedhours))
                   / CONVERT(DECIMAL(18, 6), MAX(t1.Accrual_Min_Hours))
                 )
                 * CONVERT(DECIMAL(18, 6), MAX(t1.Accrual_Rate)) AS Calculated_Sick_Time ,
                 CONVERT(DECIMAL(18, 6), MAX(t1.totalSickTimeAvailable))
                 + CONVERT(DECIMAL(18, 6), MAX(t1.prevYearSickTimeAvailable)) AS Current_Total ,
                 IIF(t1.clientmax_accrual_per_year > 0 ,
                     t1.clientmax_accrual_per_year,
                     t1.Max_Accrual_Per_Year) AS max_accrual_per_year ,
                 t1.Rule_Id ,
                 t1.eorEmployeeId ,
                 CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) AS workedhours ,
                 t1.clientId ,
                 t1.workState ,
                 t1.city ,
                 CONVERT(DECIMAL(18, 6), SUM(t1.empTotalWorkedHrs)) AS empTotalWorkedHrs ,
                 MAX(t1.currentWorkDays) AS currentWorkDays
        INTO     #tmp_variables
        FROM     #tmp_sick_time_details t1
        GROUP BY t1.eorEmployeeId ,
                 t1.clientId ,
                 IIF(t1.clientmax_accrual_per_year > 0 ,
                     t1.clientmax_accrual_per_year,
                     t1.Max_Accrual_Per_Year),
                 t1.Rule_Id ,
                 t1.workState ,
                 t1.city;

        SELECT DISTINCT sick.Rule_Id ,
               sick.city ,
               CONVERT(DECIMAL(18, 6), empDetail.totalSickTimeAvailable)
               + CONVERT(DECIMAL(18, 6), empDetail.prevYearSickTimeAvailable) AS currentTotal , --Check for maximum accruals per year
               ( CONVERT(DECIMAL(18, 6), empDetail.totalSickTimeTaken)
                 + CONVERT(DECIMAL(18, 6), empDetail.sickTimeAppliedHours)
               ) AS totalSickTimeTaken ,
               CONVERT(DECIMAL(18, 6), empDetail.workedHours) AS workedHours ,
               empDetail.eorEmployeeId ,
               pData.Employee_Accrual_Id AS employeeaccrualid ,
               empDetail.lastWorkedDate ,
               empDetail.lastPaidDate ,
               empDetail.employeeWorkDays ,
               empDetail.workState ,
               ISNULL(pData.Last_Worked_Date, empDetail.lastWorkedDate) AS prevWorkedDate ,
               CONVERT(INT, pData.Is_Eligible) AS prevIs_Eligible ,
               CONVERT(DECIMAL(18, 6), empDetail.prevYearSickTimeAvailable) AS prevYearSickTimeAvailable ,
               empDetail.clientId ,
               empDetail.firstWorkedDate AS firstWorkedDate ,
               CONVERT(DECIMAL(18, 6), empDetail.empTotalWorkedHrs) AS empTotalWorkedHrs ,
               CONVERT(DECIMAL(18, 6), empDetail.totalWorkedHours) AS prevHours ,
               CONVERT(DECIMAL(18, 6), empDetail.sickTimeAppliedHours) AS currentSickTimeTaken
        INTO   #tmp_sick_details
        FROM   CapsPay.Sick_Time_Accrual_Rule sick
               JOIN #tmp_emp_weekly_work_details empDetail ON empDetail.workState = sick.State AND sick.Is_Deleted=0 AND sick.Is_Active=1
               LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data pData ON pData.rule_id = sick.Rule_Id
                                                                           AND empDetail.eorEmployeeId = pData.Eor_Employee_Id
                                                                           AND empDetail.clientId = pData.Client_Id
                                                                           AND pData.is_deleted = 0
        WHERE  (   empDetail.workState = sick.State
                   AND ( empDetail.city = sick.city )
               )
               AND sick.Is_Deleted = 0
               AND sick.Is_Active = 1
               AND sick.Effective_Date <= GETDATE();

        SELECT   sick.eorEmployeeId ,
                 sick.clientId ,
                 sick.Rule_Id ,
                 sick.workState ,
                 sick.city ,
                 SUM(sick.workedHours) AS totalWorkedHours ,
                 MAX(tmp.Calculated_Sick_Time) AS totalSickTimeAvailable ,
                 SUM(sick.employeeWorkDays) AS employeeWorkDays ,
                 MAX(sick.lastWorkedDate) AS lastWorkedDate ,
                 MAX(sick.lastPaidDate) AS lastPaidDate ,
                 SUM(sick.totalSickTimeTaken) AS totalSickTimeTaken ,
                 MAX(tmp.Calculated_Sick_Time) AS Calculated_Sick_Time ,
                 MAX(tmp.max_accrual_per_year) AS max_accrual_per_year ,
                 MAX(tmp.Current_Total) AS currentTotal ,
                 MAX(sick.employeeaccrualid) AS employeeaccrualid ,
                 MAX(ISNULL(sick.prevYearSickTimeAvailable, 0)) AS prevyearsicktimeavailable ,
                 MAX(ISNULL(sick.prevIs_Eligible, 0)) AS prevIs_Eligible ,
                 MIN(sick.firstWorkedDate) AS firstWorkedDate ,
                 MIN(sick.prevWorkedDate) AS prevWorkedDate ,
                 SUM(sick.empTotalWorkedHrs) AS empTotalWorkedHrs ,
                 MAX(tmp.currentWorkDays) AS currentWorkDays ,
                 MAX(sick.currentSickTimeTaken) AS currentSickTimeTaken ,
                 MAX(sick.prevHours) AS prevHours
        INTO     #tmp_aagrt
        FROM     #tmp_sick_details sick
                 JOIN #tmp_variables tmp ON tmp.eorEmployeeId = sick.eorEmployeeId
                                            AND tmp.Rule_Id = sick.Rule_Id
                                            AND tmp.clientId = sick.clientId
        GROUP BY sick.eorEmployeeId ,
                 sick.clientId ,
                 sick.Rule_Id ,
                 sick.workState ,
                 sick.city;

        SELECT aggr.employeeaccrualid ,
               aggr.eorEmployeeId ,
               aggr.clientId ,
               aggr.Rule_Id ,
               aggr.workState ,
               aggr.City ,
                     CASE
                       WHEN (sickRule.is_carry_on_rehire = 1
                             AND DATEDIFF(DAY, aggr.prevworkeddate, aggr.lastworkeddate) > sickRule.rehired_days) THEN
                         CAST(aggr.emptotalworkedhrs AS DECIMAL(10, 2))
                       ELSE
                         aggr.totalworkedhours
                     END AS totalworkedhours,
               CONVERT(
                          DECIMAL(18, 6) ,
                          CASE 
						  WHEN sickRule.front_load_hours > 0 THEN
                         sickRule.front_load_hours
						  
						  WHEN maxreachedemp.Total_Sick_Time_Availble
                                    + IIF(
                                          maxreachedemp.prev_year_sick_time_available < 0 ,
                                          0 ,
                                          maxreachedemp.prev_year_sick_time_available) >= maxreachedemp.Max_Accrual_Per_Year THEN
                                   0
                               ELSE
                                   CASE /*WHEN ( rle.Is_Carry_On_Rehire = 1
                                      AND DATEDIFF(
                                                     DAY ,
                                                     aggr.prevWorkedDate,
                                                     ISNULL(
                                                               rgp.first_start_date ,
                                                               lastWorkedDate
                                                           )
                                                 ) > rle.Rehired_Days
                                    ) THEN
                                   IIF(
                                       aggr.empTotalWorkedHrs >= Accrual_Min_Hours ,
                                       ( aggr.empTotalWorkedHrs
                                         / Accrual_Min_Hours
                                       ) * Accrual_Rate,
                                       0)*/
                                        WHEN aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
                                            0
                                        WHEN aggr.Calculated_Sick_Time
                                             + aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
                                            /*aggr.max_accrual_per_year*/
                                            IIF(
                                                aggr.max_accrual_per_year > aggr.prevyearsicktimeavailable ,
                                                IIF(
                                                    aggr.prevyearsicktimeavailable < 0 ,
                                                    aggr.max_accrual_per_year,
                                                    aggr.max_accrual_per_year
                                                    - aggr.prevyearsicktimeavailable),
                                                0)
                                        ELSE aggr.Calculated_Sick_Time
                                   END
                          END
                      ) AS totalsicktimeavailable ,
               CASE WHEN (   sickRule.Is_Carry_On_Rehire = 1
                             AND DATEDIFF(
                                             DAY ,
                                             aggr.prevWorkedDate,
                                             ISNULL(
                                                       rgp.first_start_date ,
                                                       aggr.lastWorkedDate
                                                   )
                                         ) > sickRule.Rehired_Days
                         ) THEN aggr.currentWorkDays
                    ELSE aggr.employeeWorkDays
               END AS employeeworkdays ,
               aggr.lastWorkedDate ,
               aggr.lastPaidDate ,
               CONVERT(
                          DECIMAL(18, 6) ,
                          CASE WHEN ( sickRule.Is_Carry_On_Rehire = 1
                                      AND DATEDIFF(
                                                     DAY ,
                                                     aggr.prevWorkedDate,
                                                     ISNULL(
                                                               rgp.first_start_date ,
                                                               aggr.lastWorkedDate
                                                           )
                                                 ) > sickRule.Rehired_Days
                                    ) THEN currentSickTimeTaken
                               ELSE totalSickTimeTaken
                          END
                      ) AS totalsicktimetaken ,
               sickRule.Max_Accrual_Per_Year ,
               currentTotal ,
               CONVERT(
                          DECIMAL(18, 6) ,
                          CASE WHEN ( sickRule.Is_Carry_On_Rehire = 1
                                      AND DATEDIFF(
                                                     DAY ,
                                                     aggr.prevWorkedDate,
                                                     ISNULL(
                                                               rgp.first_start_date ,
                                                               aggr.lastWorkedDate
                                                           )
                                                 ) > sickRule.Rehired_Days
                                    ) THEN 0
                               ELSE aggr.prevyearsicktimeavailable
                          END
                      ) AS prevyearsicktimeavailable ,
               CASE WHEN (   (   aggr.totalWorkedHours + aggr.prevHours < sickRule.Employee_Min_Work_Hours -- min work hours
                                 OR aggr.employeeWorkDays < sickRule.Employee_Min_Work_Days -- min work Days
                                 OR DATEDIFF(DAY, aggr.firstWorkedDate, GETDATE()) < sickRule.Wait_Period_Days --Wait period
                             )
                             AND aggr.prevIs_Eligible = 0
||||||| parent of effb16187e... re #3711 changes For Client Sick time Rule to CapspayDb Folder
    BEGIN

        DECLARE @V_Row_Count INT = 0;
        DECLARE @V_Week_number INT = 0;

        IF OBJECT_ID('tempdb..#tmp_int_data') IS NOT NULL
            TRUNCATE TABLE #tmp_int_data;

        -- Get Employee Weekly Work Details
        SELECT   DISTINCT t1.Client_Id clientId ,
                 t1.Eor_Employee_Id AS eorEmployeeId ,
                 t1.Work_State AS workState ,
                 CASE WHEN ISNULL(t2.City, '') = ''
                           AND t1.City IS NOT NULL THEN t1.City
                      WHEN t2.City IS NOT NULL THEN t2.City
                      ELSE t1.City
                 END AS city ,
                 CONVERT(DECIMAL(18, 6), t1.Worked_Hours) AS workedHours ,
                 CONVERT(DECIMAL(18, 6), t1.total_worked_hours) AS empTotalWorkedHrs ,
                 CONVERT(DECIMAL(18, 6), t1.Sick_Time_Applied_Hours) AS sickTimeAppliedHours ,
                 t1.Last_Worked_Date AS lastWorkedDate ,
                 t1.first_worked_date AS firstWorkedDate ,
                 t1.Last_Paid_Date AS lastPaidDate ,
                 t1.Hire_Date AS hireDate ,
                 t1.Rehire_Date AS rehireDate ,
                 t1.Client_Employee_Count AS clientEmployeeCount ,
                 ( t1.Employee_Work_Days + ISNULL(t2.Num_Worked_Days, 0)) AS employeeWorkDays ,
                 t2.Employee_Accrual_Id employeeAccrualId ,
                 t2.Last_Worked_Date AS previousWorkedDate ,
                 CASE WHEN t1.Work_State IS NOT NULL
                           AND ISNULL(t2.City, '') = ISNULL(t1.City, '') THEN
                          COALESCE(t2.Total_Worked_Hours, 0)
                      ELSE 0
                 END AS totalWorkedHours ,
                 COALESCE(t2.Total_Sick_Time_Availble, 0) AS totalSickTimeAvailable ,
                 COALESCE(t2.Total_Sick_Time_Taken, 0) AS totalSickTimeTaken ,
                 COALESCE(t2.prev_year_sick_time_available, 0) AS prevYearSickTimeAvailable ,
                 COALESCE(t2.partial_hours, 0) AS partialHours ,
                 COALESCE(t4.Max_Accrual_Per_Year, t3.Max_Accrual_Per_Year, 0) AS clientmax_accrual_per_year ,
                 t1.processed_week_number AS Processed_Week_Number ,
                 t1.Employee_Work_Days AS currentWorkDays ,
                 ROW_NUMBER() OVER ( ORDER BY t1.Eor_Employee_Id ,
                                              t1.Client_Id
                                   ) AS rowNumber
        INTO     #tmp_int_data
        FROM     CapsPay.Sick_Time_Accrual_Caps_Weekly_Data t1
                 LEFT JOIN CapsPay.Client_Sick_Time_Accrual_Rule t3 ON t1.Client_Id = t3.Client_Id
                                                                       AND t3.Is_Deleted = 0 AND t3.Is_Active=1
                 LEFT JOIN CapsPay.Client_Employee_Sick_Time_Accrual t4 ON t4.Client_Id = t1.Client_Id
                                                                           AND t4.Eor_Employee_Id = t1.Eor_Employee_Id
                 LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data t2 ON t1.Client_Id = t2.Client_Id
                                                                          AND t2.is_deleted = 0
                                                                          AND t1.Eor_Employee_Id = t2.Eor_Employee_Id
                                                                          AND t1.Work_State = t2.Work_State
                                                                          AND COALESCE(t1.City, '') = COALESCE(t2.City, '')
                                                                          AND t2.Last_Worked_Date <= t1.Last_Worked_Date
                                                                          AND t2.Last_Run_Date = (   SELECT MAX(t4.Last_Run_Date)
                                                                                                     FROM   CapsPay.Sick_Time_Accrual_Processed_Data t4
                                                                                                     WHERE  t4.Client_Id = t2.Client_Id
                                                                                                            AND t4.Eor_Employee_Id = t2.Eor_Employee_Id
                                                                                                            AND t4.Work_State = t2.Work_State
                                                                                                            AND COALESCE(t4.City, '') = COALESCE(t2.City, '')
                                                                                                            AND t4.is_deleted = 0
                                                                                                 )
        WHERE    t1.Is_Processed = 0
                 AND t1.is_deleted = 0
                 AND YEAR(t1.Last_Worked_Date) = (   SELECT CASE WHEN iteration = 1
                                                                      AND prev_data = 1 THEN
                                                                     preyear
                                                                 ELSE curyear
                                                            END
                                                     FROM   #tmpyear
                                                 )
        ORDER BY t1.Eor_Employee_Id;


        SET @V_Week_number = (   SELECT MIN(Processed_Week_Number)
                                 FROM   #tmp_int_data
                             );
        IF OBJECT_ID('tempdb..#tmp_sick_data') IS NOT NULL
            TRUNCATE TABLE #tmp_sick_data;
        SELECT   eorEmployeeId ,
                 clientId ,
                 workState ,
                 city ,
                 MAX(totalSickTimeTaken) AS totalSickTimeTaken ,
                 SUM(CONVERT(DECIMAL(18, 6), workedHours)) AS workedHours ,
                 SUM(CONVERT(DECIMAL(18, 6), empTotalWorkedHrs)) AS empTotalWorkedHrs ,
                 SUM(CONVERT(DECIMAL(18, 6), sickTimeAppliedHours)) AS sickTimeAppliedHours ,
                 MAX(employeeWorkDays) AS employeeWorkDays ,
                 MAX(CONVERT(DECIMAL(18, 6), totalWorkedHours)) AS totalWorkedHours ,
                 MAX(CONVERT(DECIMAL(18, 6), totalSickTimeAvailable)) AS totalSickTimeAvailable ,
                 MAX(CONVERT(DECIMAL(18, 6), prevYearSickTimeAvailable)) AS prevYearSickTimeAvailable ,
                 SUM(currentWorkDays) AS currentWorkDays ,
                 MAX(rowNumber) AS rowNumber ,
                 MIN(firstWorkedDate) AS firstWorkedDate
        INTO     #tmp_sick_data
        FROM     #tmp_int_data
        GROUP BY eorEmployeeId ,
                 clientId ,
                 workState ,
                 city;

        IF OBJECT_ID('tempdb..#tmp_emp_weekly_work_details') IS NOT NULL
            TRUNCATE TABLE #tmp_emp_weekly_work_details;

        SELECT t1.clientId ,
               t1.eorEmployeeId ,
               t1.workState ,
               t1.city ,
               CONVERT(DECIMAL(18, 6), t2.workedHours) AS workedHours ,
               CONVERT(DECIMAL(18, 6), t2.empTotalWorkedHrs) AS empTotalWorkedHrs ,
               CONVERT(DECIMAL(18, 6), t2.sickTimeAppliedHours) AS sickTimeAppliedHours ,
               t1.lastWorkedDate ,
               t2.firstWorkedDate ,
               t1.lastPaidDate ,
               t1.hireDate ,
               t1.rehireDate ,
               t1.clientEmployeeCount ,
               t2.employeeWorkDays ,
               t1.employeeAccrualId ,
               t1.previousWorkedDate ,
               CONVERT(DECIMAL(18, 6), t2.totalWorkedHours) AS totalWorkedHours ,
               CONVERT(DECIMAL(18, 6), t2.totalSickTimeAvailable) AS totalSickTimeAvailable ,
               CONVERT(DECIMAL(18, 6), t2.totalSickTimeTaken) AS totalSickTimeTaken ,
               CONVERT(DECIMAL(18, 6), t2.prevYearSickTimeAvailable) AS prevYearSickTimeAvailable ,
               CONVERT(DECIMAL(18, 6), t1.partialHours) AS partialHours ,
               t1.clientmax_accrual_per_year ,
               t1.Processed_Week_Number ,
               t2.currentWorkDays ,
               t1.rowNumber
        INTO   #tmp_emp_weekly_work_details
        FROM   #tmp_int_data t1
               JOIN #tmp_sick_data t2 ON t2.rowNumber = t1.rowNumber
                                         AND t2.eorEmployeeId = t1.eorEmployeeId
                                         AND t2.clientId = t1.clientId
                                         AND t2.workState = t1.workState
                                         AND t2.city = t1.city;

        IF OBJECT_ID('tempdb..#tmp_sick_time_details') IS NOT NULL
            DROP TABLE #tmp_sick_time_details;

        SELECT /*CONVERT(DECIMAL(18,6),empDetail.totalWorkedHours) +*/ CONVERT(
                                                                                  DECIMAL(18, 6) ,
                                                                                  empDetail.workedHours
                                                                              ) AS workedhours ,
                                                                       CONVERT(
                                                                                  DECIMAL(18, 6) ,
                                                                                  empDetail.partialHours
                                                                              ) AS partialHours ,
                    ISNULL(clsick.accrual_rate, sick.accrual_rate) AS accrual_rate,
                    ISNULL(clsick.accrual_min_hours, sick.accrual_min_hours) AS accrual_min_hours,
                                                                       CONVERT(
                                                                                  DECIMAL(18, 6) ,
                                                                                  empDetail.totalSickTimeAvailable
                                                                              ) AS totalSickTimeAvailable ,
                                                                       CONVERT(
                                                                                  DECIMAL(18, 6) ,
                                                                                  empDetail.prevYearSickTimeAvailable
                                                                              ) AS prevYearSickTimeAvailable ,
                                                                       COALESCE(empSick.max_accrual_per_year, clsick.max_accrual_per_year, sick.max_accrual_per_year) AS max_accrual_per_year,
                                                                       sick.Max_Accrual_Per_Year ,
                                                                       sick.Rule_Id ,
                                                                       empDetail.eorEmployeeId ,
                                                                       empDetail.clientId ,
                                                                       empDetail.workState ,
                                                                       sick.city ,
                                                                       CONVERT(
                                                                                  DECIMAL(18, 6) ,
                                                                                  empDetail.empTotalWorkedHrs
                                                                              ) AS empTotalWorkedHrs ,
                                                                       empDetail.currentWorkDays AS currentWorkDays,
ISNULL(clsick.is_carry_on_rehire, sick.is_carry_on_rehire) AS is_carry_on_rehire,
                    ISNULL(clsick.rehired_days, sick.rehired_days) AS rehired_days,
                    ISNULL(clsick.employee_min_work_hours, sick.employee_min_work_hours) AS employee_min_work_hours,
                    ISNULL(clsick.employee_min_work_days, sick.employee_min_work_days) AS employee_min_work_days,
                    ISNULL(clsick.wait_period_days, sick.wait_period_days) AS wait_period_days,
                    COALESCE(empSick.front_load_hours, clsick.front_load_all_employees, 0) AS Front_Load_Hours
        INTO                                                           #tmp_sick_time_details
        FROM                                                           CapsPay.Sick_Time_Accrual_Rule sick
                                                                       JOIN #tmp_emp_weekly_work_details empDetail ON empDetail.workState = sick.State AND sick.Is_Deleted=0 AND sick.Is_Active=1
          LEFT JOIN CapsPay.Client_Sick_Time_Accrual_Rule clsick ON clsick.client_id = empDetail.clientid
                                                                    AND clsick.sick_time_rule_id = sick.rule_id
                                                                    AND clsick.is_active = 1
                                                                    AND clsick.is_deleted = 0
          LEFT JOIN CapsPay.Client_Employee_Sick_Time_Accrual empSick ON empSick.eor_employee_id = empDetail.eoremployeeid
                                                                         AND empSick.client_id = empDetail.clientid
                                                                         AND sick.rule_id = empSick.sick_time_rule_id
                                                                         AND empSick.is_apply_sick_time = 1
                                                                         AND empSick.is_deleted = 0
        WHERE                                                          empDetail.workState = sick.State
                                                                       AND empDetail.city = sick.city
                                                                       AND sick.Is_Deleted = 0
                                                                       AND sick.Is_Active = 1
                                                                       AND sick.Effective_Date <= GETDATE();


        SELECT /*CASE WHEN CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) >= CONVERT(
                                                                                      DECIMAL(18, 6) ,
                                                                                      MAX(t1.Accrual_Min_Hours)
                                                                                  ) THEN
            ( CONVERT(DECIMAL(18, 6), SUM(t1.workedhours))
              / CONVERT(DECIMAL(18, 6), MAX(t1.Accrual_Min_Hours))
            )
            * CONVERT(DECIMAL(18, 6), MAX(t1.Accrual_Rate))
                      ELSE 0
                 END AS Calculated_Sick_Time ,*/

                 ( CONVERT(DECIMAL(18, 6), SUM(t1.workedhours))
                   / CONVERT(DECIMAL(18, 6), MAX(t1.Accrual_Min_Hours))
                 )
                 * CONVERT(DECIMAL(18, 6), MAX(t1.Accrual_Rate)) AS Calculated_Sick_Time ,
                 CONVERT(DECIMAL(18, 6), MAX(t1.totalSickTimeAvailable))
                 + CONVERT(DECIMAL(18, 6), MAX(t1.prevYearSickTimeAvailable)) AS Current_Total ,
                 IIF(t1.clientmax_accrual_per_year > 0 ,
                     t1.clientmax_accrual_per_year,
                     t1.Max_Accrual_Per_Year) AS max_accrual_per_year ,
                 t1.Rule_Id ,
                 t1.eorEmployeeId ,
                 CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) AS workedhours ,
                 t1.clientId ,
                 t1.workState ,
                 t1.city ,
                 CONVERT(DECIMAL(18, 6), SUM(t1.empTotalWorkedHrs)) AS empTotalWorkedHrs ,
                 MAX(t1.currentWorkDays) AS currentWorkDays
        INTO     #tmp_variables
        FROM     #tmp_sick_time_details t1
        GROUP BY t1.eorEmployeeId ,
                 t1.clientId ,
                 IIF(t1.clientmax_accrual_per_year > 0 ,
                     t1.clientmax_accrual_per_year,
                     t1.Max_Accrual_Per_Year),
                 t1.Rule_Id ,
                 t1.workState ,
                 t1.city;

        SELECT DISTINCT sick.Rule_Id ,
               sick.city ,
               CONVERT(DECIMAL(18, 6), empDetail.totalSickTimeAvailable)
               + CONVERT(DECIMAL(18, 6), empDetail.prevYearSickTimeAvailable) AS currentTotal , --Check for maximum accruals per year
               ( CONVERT(DECIMAL(18, 6), empDetail.totalSickTimeTaken)
                 + CONVERT(DECIMAL(18, 6), empDetail.sickTimeAppliedHours)
               ) AS totalSickTimeTaken ,
               CONVERT(DECIMAL(18, 6), empDetail.workedHours) AS workedHours ,
               empDetail.eorEmployeeId ,
               pData.Employee_Accrual_Id AS employeeaccrualid ,
               empDetail.lastWorkedDate ,
               empDetail.lastPaidDate ,
               empDetail.employeeWorkDays ,
               empDetail.workState ,
               ISNULL(pData.Last_Worked_Date, empDetail.lastWorkedDate) AS prevWorkedDate ,
               CONVERT(INT, pData.Is_Eligible) AS prevIs_Eligible ,
               CONVERT(DECIMAL(18, 6), empDetail.prevYearSickTimeAvailable) AS prevYearSickTimeAvailable ,
               empDetail.clientId ,
               empDetail.firstWorkedDate AS firstWorkedDate ,
               CONVERT(DECIMAL(18, 6), empDetail.empTotalWorkedHrs) AS empTotalWorkedHrs ,
               CONVERT(DECIMAL(18, 6), empDetail.totalWorkedHours) AS prevHours ,
               CONVERT(DECIMAL(18, 6), empDetail.sickTimeAppliedHours) AS currentSickTimeTaken
        INTO   #tmp_sick_details
        FROM   CapsPay.Sick_Time_Accrual_Rule sick
               JOIN #tmp_emp_weekly_work_details empDetail ON empDetail.workState = sick.State AND sick.Is_Deleted=0 AND sick.Is_Active=1
               LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data pData ON pData.rule_id = sick.Rule_Id
                                                                           AND empDetail.eorEmployeeId = pData.Eor_Employee_Id
                                                                           AND empDetail.clientId = pData.Client_Id
                                                                           AND pData.is_deleted = 0
        WHERE  (   empDetail.workState = sick.State
                   AND ( empDetail.city = sick.city )
               )
               AND sick.Is_Deleted = 0
               AND sick.Is_Active = 1
               AND sick.Effective_Date <= GETDATE();

        SELECT   sick.eorEmployeeId ,
                 sick.clientId ,
                 sick.Rule_Id ,
                 sick.workState ,
                 sick.city ,
                 SUM(sick.workedHours) AS totalWorkedHours ,
                 MAX(tmp.Calculated_Sick_Time) AS totalSickTimeAvailable ,
                 SUM(sick.employeeWorkDays) AS employeeWorkDays ,
                 MAX(sick.lastWorkedDate) AS lastWorkedDate ,
                 MAX(sick.lastPaidDate) AS lastPaidDate ,
                 SUM(sick.totalSickTimeTaken) AS totalSickTimeTaken ,
                 MAX(tmp.Calculated_Sick_Time) AS Calculated_Sick_Time ,
                 MAX(tmp.max_accrual_per_year) AS max_accrual_per_year ,
                 MAX(tmp.Current_Total) AS currentTotal ,
                 MAX(sick.employeeaccrualid) AS employeeaccrualid ,
                 MAX(ISNULL(sick.prevYearSickTimeAvailable, 0)) AS prevyearsicktimeavailable ,
                 MAX(ISNULL(sick.prevIs_Eligible, 0)) AS prevIs_Eligible ,
                 MIN(sick.firstWorkedDate) AS firstWorkedDate ,
                 MIN(sick.prevWorkedDate) AS prevWorkedDate ,
                 SUM(sick.empTotalWorkedHrs) AS empTotalWorkedHrs ,
                 MAX(tmp.currentWorkDays) AS currentWorkDays ,
                 MAX(sick.currentSickTimeTaken) AS currentSickTimeTaken ,
                 MAX(sick.prevHours) AS prevHours
        INTO     #tmp_aagrt
        FROM     #tmp_sick_details sick
                 JOIN #tmp_variables tmp ON tmp.eorEmployeeId = sick.eorEmployeeId
                                            AND tmp.Rule_Id = sick.Rule_Id
                                            AND tmp.clientId = sick.clientId
        GROUP BY sick.eorEmployeeId ,
                 sick.clientId ,
                 sick.Rule_Id ,
                 sick.workState ,
                 sick.city;

        SELECT aggr.employeeaccrualid ,
               aggr.eorEmployeeId ,
               aggr.clientId ,
               aggr.Rule_Id ,
               aggr.workState ,
               aggr.City ,
                     CASE
                       WHEN (sickRule.is_carry_on_rehire = 1
                             AND DATEDIFF(DAY, aggr.prevworkeddate, aggr.lastworkeddate) > sickRule.rehired_days) THEN
                         CAST(aggr.emptotalworkedhrs AS DECIMAL(10, 2))
                       ELSE
                         aggr.totalworkedhours
                     END AS totalworkedhours,
               CONVERT(
                          DECIMAL(18, 6) ,
                          CASE 
						  WHEN sickRule.front_load_hours > 0 THEN
                         sickRule.front_load_hours
						  
						  WHEN maxreachedemp.Total_Sick_Time_Availble
                                    + IIF(
                                          maxreachedemp.prev_year_sick_time_available < 0 ,
                                          0 ,
                                          maxreachedemp.prev_year_sick_time_available) >= maxreachedemp.Max_Accrual_Per_Year THEN
                                   0
                               ELSE
                                   CASE /*WHEN ( rle.Is_Carry_On_Rehire = 1
                                      AND DATEDIFF(
                                                     DAY ,
                                                     aggr.prevWorkedDate,
                                                     ISNULL(
                                                               rgp.first_start_date ,
                                                               lastWorkedDate
                                                           )
                                                 ) > rle.Rehired_Days
                                    ) THEN
                                   IIF(
                                       aggr.empTotalWorkedHrs >= Accrual_Min_Hours ,
                                       ( aggr.empTotalWorkedHrs
                                         / Accrual_Min_Hours
                                       ) * Accrual_Rate,
                                       0)*/
                                        WHEN aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
                                            0
                                        WHEN aggr.Calculated_Sick_Time
                                             + aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
                                            /*aggr.max_accrual_per_year*/
                                            IIF(
                                                aggr.max_accrual_per_year > aggr.prevyearsicktimeavailable ,
                                                IIF(
                                                    aggr.prevyearsicktimeavailable < 0 ,
                                                    aggr.max_accrual_per_year,
                                                    aggr.max_accrual_per_year
                                                    - aggr.prevyearsicktimeavailable),
                                                0)
                                        ELSE aggr.Calculated_Sick_Time
                                   END
                          END
                      ) AS totalsicktimeavailable ,
               CASE WHEN (   sickRule.Is_Carry_On_Rehire = 1
                             AND DATEDIFF(
                                             DAY ,
                                             aggr.prevWorkedDate,
                                             ISNULL(
                                                       rgp.first_start_date ,
                                                       aggr.lastWorkedDate
                                                   )
                                         ) > sickRule.Rehired_Days
                         ) THEN aggr.currentWorkDays
                    ELSE aggr.employeeWorkDays
               END AS employeeworkdays ,
               aggr.lastWorkedDate ,
               aggr.lastPaidDate ,
               CONVERT(
                          DECIMAL(18, 6) ,
                          CASE WHEN ( sickRule.Is_Carry_On_Rehire = 1
                                      AND DATEDIFF(
                                                     DAY ,
                                                     aggr.prevWorkedDate,
                                                     ISNULL(
                                                               rgp.first_start_date ,
                                                               aggr.lastWorkedDate
                                                           )
                                                 ) > sickRule.Rehired_Days
                                    ) THEN currentSickTimeTaken
                               ELSE totalSickTimeTaken
                          END
                      ) AS totalsicktimetaken ,
               sickRule.Max_Accrual_Per_Year ,
               currentTotal ,
               CONVERT(
                          DECIMAL(18, 6) ,
                          CASE WHEN ( sickRule.Is_Carry_On_Rehire = 1
                                      AND DATEDIFF(
                                                     DAY ,
                                                     aggr.prevWorkedDate,
                                                     ISNULL(
                                                               rgp.first_start_date ,
                                                               aggr.lastWorkedDate
                                                           )
                                                 ) > sickRule.Rehired_Days
                                    ) THEN 0
                               ELSE aggr.prevyearsicktimeavailable
                          END
                      ) AS prevyearsicktimeavailable ,
               CASE WHEN (   (   aggr.totalWorkedHours + aggr.prevHours < sickRule.Employee_Min_Work_Hours -- min work hours
                                 OR aggr.employeeWorkDays < sickRule.Employee_Min_Work_Days -- min work Days
                                 OR DATEDIFF(DAY, aggr.firstWorkedDate, GETDATE()) < sickRule.Wait_Period_Days --Wait period
                             )
                             AND aggr.prevIs_Eligible = 0
=======
  BEGIN
      DECLARE @V_Row_Count INT = 0;
      DECLARE @V_Week_number INT = 0;

      IF OBJECT_ID('tempdb..#tmp_int_data') IS NOT NULL
        TRUNCATE TABLE #tmp_int_data;

      -- Get Employee Weekly Work Details
      SELECT *,
             ROW_NUMBER()
               OVER (
                 ORDER BY a.eoremployeeid, a.clientid ) AS rowNumber
      INTO   #tmp_int_data
      FROM   (SELECT    DISTINCT
                        t1.client_id clientId,
                        t1.eor_employee_id AS eorEmployeeId,
                        t1.work_state AS workState,
                        CASE
                          WHEN ISNULL(t2.city, '') = ''
                               AND t1.city IS NOT NULL THEN
                            t1.city
                          WHEN t2.city IS NOT NULL THEN
                            t2.city
                          ELSE
                            t1.city
                        END AS city,
                        CONVERT(DECIMAL(18, 6), t1.worked_hours) AS workedHours,
                        CONVERT(DECIMAL(18, 6), t1.total_worked_hours) AS empTotalWorkedHrs,
                        CONVERT(DECIMAL(18, 6), t1.sick_time_applied_hours) AS sickTimeAppliedHours,
                        t1.last_worked_date AS lastWorkedDate,
                        t1.first_worked_date AS firstWorkedDate,
                        t1.last_paid_date AS lastPaidDate,
                        t1.hire_date AS hireDate,
                        t1.rehire_date AS rehireDate,
                        t1.client_employee_count AS clientEmployeeCount,
                        (t1.employee_work_days
                         + ISNULL(t2.num_worked_days, 0)) AS employeeWorkDays,
                        t2.employee_accrual_id employeeAccrualId,
                        t2.last_worked_date AS previousWorkedDate,
                        CASE
                          WHEN t1.work_state IS NOT NULL
                               AND ISNULL(t2.city, '') = ISNULL(t1.city, '') THEN
                            COALESCE(t2.total_worked_hours, 0)
                          ELSE
                            0
                        END AS totalWorkedHours,
                        COALESCE(t2.total_sick_time_availble, 0) AS totalSickTimeAvailable,
                        COALESCE(t2.total_sick_time_taken, 0) AS totalSickTimeTaken,
                        COALESCE(t2.prev_year_sick_time_available, 0) AS prevYearSickTimeAvailable,
                        COALESCE(t2.partial_hours, 0) AS partialHours,
                        COALESCE(t4.max_accrual_per_year, t3.max_accrual_per_year, 0) AS max_accrual_per_year,
                        t1.processed_week_number AS Processed_Week_Number,
                        t1.employee_work_days AS currentWorkDays
              FROM      CapsPay.Sick_Time_Accrual_Caps_Weekly_Data t1
              LEFT JOIN CapsPay.Client_Sick_Time_Accrual_Rule t3 ON t1.client_id = t3.client_id
                                                                    AND t3.is_deleted = 0
                                                                    AND t3.is_active = 1
              LEFT JOIN CapsPay.Client_Employee_Sick_Time_Accrual t4 ON t4.client_id = t1.client_id
                                                                        AND t4.eor_employee_id = t1.eor_employee_id
                                                                        AND t4.is_deleted = 0
              LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data t2 ON t1.client_id = t2.client_id
                                                                       AND t2.is_deleted = 0
                                                                       AND t1.eor_employee_id = t2.eor_employee_id
                                                                       AND t1.work_state = t2.work_state
                                                                       AND COALESCE(t1.city, '') = COALESCE(t2.city, '')
                                                                       AND t2.last_worked_date <= t1.last_worked_date
                                                                       AND t2.last_run_date = (SELECT MAX(t4.last_run_date)
                                                                                               FROM   CapsPay.Sick_Time_Accrual_Processed_Data t4
                                                                                               WHERE  t4.client_id = t2.client_id
                                                                                                      AND t4.eor_employee_id = t2.eor_employee_id
                                                                                                      AND t4.work_state = t2.work_state
                                                                                                      AND COALESCE(t4.city, '') = COALESCE(t2.city, '')
                                                                                                      AND t4.is_deleted = 0)
              WHERE     t1.is_processed = 0
                        AND t1.is_deleted = 0
                        AND YEAR(t1.last_worked_date) = (SELECT CASE
                                                                  WHEN iteration = 1
                                                                       AND prev_data = 1 THEN
                                                                    preyear
                                                                  ELSE
                                                                    curyear
                                                                END
                                                         FROM   #tmpyear)) AS a;

      SET @V_Week_number = (SELECT MIN(processed_week_number)
                            FROM   #tmp_int_data);

      IF OBJECT_ID('tempdb..#tmp_sick_data') IS NOT NULL
        TRUNCATE TABLE #tmp_sick_data;

      SELECT eoremployeeid,
             clientid,
             workstate,
             city,
             MAX(totalsicktimetaken) AS totalSickTimeTaken,
             SUM(CONVERT(DECIMAL(18, 6), workedhours)) AS workedHours,
             SUM(CONVERT(DECIMAL(18, 6), emptotalworkedhrs)) AS empTotalWorkedHrs,
             SUM(CONVERT(DECIMAL(18, 6), sicktimeappliedhours)) AS sickTimeAppliedHours,
             MAX(employeeworkdays) AS employeeWorkDays,
             MAX(CONVERT(DECIMAL(18, 6), totalworkedhours)) AS totalWorkedHours,
             MAX(CONVERT(DECIMAL(18, 6), totalsicktimeavailable)) AS totalSickTimeAvailable,
             MAX(CONVERT(DECIMAL(18, 6), prevyearsicktimeavailable)) AS prevYearSickTimeAvailable,
             SUM(currentworkdays) AS currentWorkDays,
             MAX(rownumber) AS rowNumber,
             MIN(firstworkeddate) AS firstWorkedDate
      INTO   #tmp_sick_data
      FROM   #tmp_int_data
      GROUP  BY
        eoremployeeid,
        clientid,
        workstate,
        city;

      IF OBJECT_ID('tempdb..#tmp_emp_weekly_work_details') IS NOT NULL
        TRUNCATE TABLE #tmp_emp_weekly_work_details;

      SELECT t1.clientid,
             t1.eoremployeeid,
             t1.workstate,
             t1.city,
             CONVERT(DECIMAL(18, 6), t2.workedhours) AS workedHours,
             CONVERT(DECIMAL(18, 6), t2.emptotalworkedhrs) AS empTotalWorkedHrs,
             CONVERT(DECIMAL(18, 6), t2.sicktimeappliedhours) AS sickTimeAppliedHours,
             t1.lastworkeddate,
             t2.firstworkeddate,
             t1.lastpaiddate,
             t1.hiredate,
             t1.rehiredate,
             t1.clientemployeecount,
             t2.employeeworkdays,
             t1.employeeaccrualid,
             t1.previousworkeddate,
             CONVERT(DECIMAL(18, 6), t2.totalworkedhours) AS totalWorkedHours,
             CONVERT(DECIMAL(18, 6), t2.totalsicktimeavailable) AS totalSickTimeAvailable,
             CONVERT(DECIMAL(18, 6), t2.totalsicktimetaken) AS totalSickTimeTaken,
             CONVERT(DECIMAL(18, 6), t2.prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
             CONVERT(DECIMAL(18, 6), t1.partialhours) AS partialHours,
             t1.max_accrual_per_year,
             t1.processed_week_number,
             t2.currentworkdays,
             t1.rownumber
      INTO   #tmp_emp_weekly_work_details
      FROM   #tmp_int_data t1
      JOIN   #tmp_sick_data t2 ON t2.rownumber = t1.rownumber
                                  AND t2.eoremployeeid = t1.eoremployeeid
                                  AND t2.clientid = t1.clientid
                                  AND t2.workstate = t1.workstate
                                  AND t2.city = t1.city;

      IF OBJECT_ID('tempdb..#tmp_sick_time_details') IS NOT NULL
        DROP TABLE #tmp_sick_time_details;

      SELECT    /*CONVERT(DECIMAL(18,6),empDetail.totalWorkedHours) +*/ CONVERT(DECIMAL(18, 6), empDetail.workedhours) AS workedhours,
                                                                        CONVERT(DECIMAL(18, 6), empDetail.partialhours) AS partialHours,
                                                                        ISNULL(clsick.accrual_rate, sick.accrual_rate) AS accrual_rate,
                                                                        ISNULL(clsick.accrual_min_hours, sick.accrual_min_hours) AS accrual_min_hours,
                                                                        CONVERT(DECIMAL(18, 6), empDetail.totalsicktimeavailable) AS totalSickTimeAvailable,
                                                                        CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
                                                                        COALESCE(empSick.max_accrual_per_year, clsick.max_accrual_per_year, sick.max_accrual_per_year) AS max_accrual_per_year,
                                                                        --  sick.Max_Accrual_Per_Year ,
                                                                        sick.rule_id,
                                                                        empDetail.eoremployeeid,
                                                                        empDetail.clientid,
                                                                        empDetail.workstate,
                                                                        sick.city,
                                                                        CONVERT(DECIMAL(18, 6), empDetail.emptotalworkedhrs) AS empTotalWorkedHrs,
                                                                        empDetail.currentworkdays AS currentWorkDays,
                                                                        ISNULL(clsick.is_carry_on_rehire, sick.is_carry_on_rehire) AS is_carry_on_rehire,
                                                                        ISNULL(clsick.rehired_days, sick.rehired_days) AS rehired_days,
                                                                        ISNULL(clsick.employee_min_work_hours, sick.employee_min_work_hours) AS employee_min_work_hours,
                                                                        ISNULL(clsick.employee_min_work_days, sick.employee_min_work_days) AS employee_min_work_days,
                                                                        ISNULL(clsick.wait_period_days, sick.wait_period_days) AS wait_period_days,
                                                                        COALESCE(empSick.front_load_hours, clsick.front_load_all_employees, 0) AS Front_Load_Hours
      INTO      #tmp_sick_time_details
      FROM      CapsPay.Sick_Time_Accrual_Rule sick
      JOIN      #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
                                                          AND sick.is_deleted = 0
                                                          AND sick.is_active = 1
      LEFT JOIN CapsPay.Client_Sick_Time_Accrual_Rule clsick ON clsick.client_id = empDetail.clientid
                                                                AND clsick.sick_time_rule_id = sick.rule_id
                                                                AND clsick.is_active = 1
                                                                AND clsick.is_deleted = 0
      LEFT JOIN CapsPay.Client_Employee_Sick_Time_Accrual empSick ON empSick.eor_employee_id = empDetail.eoremployeeid
                                                                     AND empSick.client_id = empDetail.clientid
                                                                     AND sick.rule_id = empSick.sick_time_rule_id
                                                                     AND empSick.is_apply_sick_time = 1
                                                                     AND empSick.is_deleted = 0
      WHERE     empDetail.workstate = sick.state
                AND empDetail.city = sick.city
                AND sick.is_deleted = 0
                AND sick.is_active = 1
                AND sick.effective_date <= GETDATE();

      SELECT /*CASE WHEN CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) >= CONVERT(
                                                                                                                                      DECIMAL(18, 6) ,
                                                                                                                                      MAX(t1.Accrual_Min_Hours)
                                                                                                                                  ) THEN
                                                            ( CONVERT(DECIMAL(18, 6), SUM(t1.workedhours))
                                                              / CONVERT(DECIMAL(18, 6), MAX(t1.Accrual_Min_Hours))
                                                            )
                                                            * CONVERT(DECIMAL(18, 6), MAX(t1.Accrual_Rate))
                                                                      ELSE 0
                                                                 END AS Calculated_Sick_Time ,*/ (CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) / CONVERT(DECIMAL(18, 6), MAX(t1.accrual_min_hours))) *
                                                                                       CONVERT(DECIMAL(18, 6), MAX(t1.accrual_rate)) AS Calculated_Sick_Time,
                                                                                           CONVERT(DECIMAL(18, 6), MAX(t1.totalsicktimeavailable))
                                                                                           + CONVERT(DECIMAL(18, 6), MAX(t1.prevyearsicktimeavailable)) AS Current_Total,
                                                                                           IIF(t1.max_accrual_per_year > 0, t1.max_accrual_per_year, t1.max_accrual_per_year) AS max_accrual_per_year,
                                                                                           t1.rule_id,
                                                                                           t1.eoremployeeid,
                                                                                           CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) AS workedhours,
                                                                                           t1.clientid,
                                                                                           t1.workstate,
                                                                                           t1.city,
                                                                                           CONVERT(DECIMAL(18, 6), SUM(t1.emptotalworkedhrs)) AS empTotalWorkedHrs,
                                                                                           MAX(t1.currentworkdays) AS currentWorkDays
      INTO   #tmp_variables
      FROM   #tmp_sick_time_details t1
      GROUP  BY
        t1.eoremployeeid,
        t1.clientid,
        IIF(t1.max_accrual_per_year > 0, t1.max_accrual_per_year, t1.max_accrual_per_year),
        t1.rule_id,
        t1.workstate,
        t1.city;

      SELECT    DISTINCT
                sick.rule_id,
                sick.city,
                CONVERT(DECIMAL(18, 6), empDetail.totalsicktimeavailable)
                + CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS currentTotal,--Check for maximum accruals per year
                (CONVERT(DECIMAL(18, 6), empDetail.totalsicktimetaken)
                 + CONVERT(DECIMAL(18, 6), empDetail.sicktimeappliedhours)) AS totalSickTimeTaken,
                CONVERT(DECIMAL(18, 6), empDetail.workedhours) AS workedHours,
                empDetail.eoremployeeid,
                pData.employee_accrual_id AS employeeaccrualid,
                empDetail.lastworkeddate,
                empDetail.lastpaiddate,
                empDetail.employeeworkdays,
                empDetail.workstate,
                ISNULL(pData.last_worked_date, empDetail.lastworkeddate) AS prevWorkedDate,
                CONVERT(INT, pData.is_eligible) AS prevIs_Eligible,
                CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
                empDetail.clientid,
                empDetail.firstworkeddate AS firstWorkedDate,
                CONVERT(DECIMAL(18, 6), empDetail.emptotalworkedhrs) AS empTotalWorkedHrs,
                CONVERT(DECIMAL(18, 6), empDetail.totalworkedhours) AS prevHours,
                CONVERT(DECIMAL(18, 6), empDetail.sicktimeappliedhours) AS currentSickTimeTaken
      INTO      #tmp_sick_details
      FROM      CapsPay.Sick_Time_Accrual_Rule sick
      JOIN      #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
                                                          AND sick.is_deleted = 0
                                                          AND sick.is_active = 1
      LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data pData ON pData.rule_id = sick.rule_id
                                                                  AND empDetail.eoremployeeid = pData.eor_employee_id
                                                                  AND empDetail.clientid = pData.client_id
                                                                  AND pData.is_deleted = 0
      WHERE     (empDetail.workstate = sick.state
                 AND (empDetail.city = sick.city))
                AND sick.is_deleted = 0
                AND sick.is_active = 1
                AND sick.effective_date <= GETDATE();

      SELECT sick.eoremployeeid,
             sick.clientid,
             sick.rule_id,
             sick.workstate,
             sick.city,
             SUM(sick.workedhours) AS totalWorkedHours,
             MAX(tmp.calculated_sick_time) AS totalSickTimeAvailable,
             SUM(sick.employeeworkdays) AS employeeWorkDays,
             MAX(sick.lastworkeddate) AS lastWorkedDate,
             MAX(sick.lastpaiddate) AS lastPaidDate,
             SUM(sick.totalsicktimetaken) AS totalSickTimeTaken,
             MAX(tmp.calculated_sick_time) AS Calculated_Sick_Time,
             MAX(tmp.max_accrual_per_year) AS max_accrual_per_year,
             MAX(tmp.current_total) AS currentTotal,
             MAX(sick.employeeaccrualid) AS employeeaccrualid,
             MAX(ISNULL(sick.prevyearsicktimeavailable, 0)) AS prevyearsicktimeavailable,
             MAX(ISNULL(sick.previs_eligible, 0)) AS prevIs_Eligible,
             MIN(sick.firstworkeddate) AS firstWorkedDate,
             MIN(sick.prevworkeddate) AS prevWorkedDate,
             SUM(sick.emptotalworkedhrs) AS empTotalWorkedHrs,
             MAX(tmp.currentworkdays) AS currentWorkDays,
             MAX(sick.currentsicktimetaken) AS currentSickTimeTaken,
             MAX(sick.prevhours) AS prevHours
      INTO   #tmp_aagrt
      FROM   #tmp_sick_details sick
      JOIN   #tmp_variables tmp ON tmp.eoremployeeid = sick.eoremployeeid
                                   AND tmp.rule_id = sick.rule_id
                                   AND tmp.clientid = sick.clientid
      GROUP  BY
        sick.eoremployeeid,
        sick.clientid,
        sick.rule_id,
        sick.workstate,
        sick.city;

      SELECT     aggr.employeeaccrualid,
                 aggr.eoremployeeid,
                 aggr.clientid,
                 aggr.rule_id,
                 aggr.workstate,
                 aggr.city,
                 CASE
                   WHEN (sickRule.is_carry_on_rehire = 1
                         AND DATEDIFF(DAY, aggr.prevworkeddate, aggr.lastworkeddate) > sickRule.rehired_days) THEN
                     CAST(aggr.emptotalworkedhrs AS DECIMAL(10, 2))
                   ELSE
                     aggr.totalworkedhours
                 END AS totalworkedhours,
                 CONVERT(DECIMAL(18, 6), CASE
                                           WHEN sickRule.front_load_hours > 0 THEN
                                             sickRule.front_load_hours
                                           WHEN maxreachedemp.total_sick_time_availble
                                                + IIF( maxreachedemp.prev_year_sick_time_available < 0, 0, maxreachedemp.prev_year_sick_time_available) >= maxreachedemp.max_accrual_per_year THEN
                                             0
                                           ELSE
                                             CASE
                                               /*WHEN ( rle.Is_Carry_On_Rehire = 1
                                                                                                                                                                                                                                       AND DATEDIFF(
                                                                                                                                                                                                                                                      DAY ,
                                                                                                                                                                                                                                                      aggr.prevWorkedDate,
                                                                                                                                                                                                                                                      ISNULL(
                                                                                                                                                                                                                                                                rgp.first_start_date ,
                                                                                                                                                                                                                                                                lastWorkedDate
                                                                                                                                                                                                                                                            )
                                                                                                                                                                                                                                                  ) > rle.Rehired_Days
                                                                                                                                                                                                                                     ) THEN
                                                                                                                                                                                                                                    IIF(
                                                                                                                                                                                                                                        aggr.empTotalWorkedHrs >= Accrual_Min_Hours ,
                                                                                                                                                                                                                                        ( aggr.empTotalWorkedHrs
                                                                                                                                                                                                                                          / Accrual_Min_Hours
                                                                                                                                                                                                                                        ) * Accrual_Rate,
                                                                                                                                                                                                                                        0)*/
                                               WHEN aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
                                                 0
                                               WHEN aggr.calculated_sick_time
                                                    + aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
                                                 /*aggr.max_accrual_per_year*/
                                                 IIF(aggr.max_accrual_per_year > aggr.prevyearsicktimeavailable, IIF(aggr.prevyearsicktimeavailable < 0, aggr.max_accrual_per_year,
                                                                                                                 aggr.max_accrual_per_year - aggr.prevyearsicktimeavailable),
                                                 0)
                                               ELSE
                                                 aggr.calculated_sick_time
                                             END
                                         END) AS totalsicktimeavailable,
                 CASE
                   WHEN (sickRule.is_carry_on_rehire = 1
                         AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > sickRule.rehired_days) THEN
                     aggr.currentworkdays
                   ELSE
                     aggr.employeeworkdays
                 END AS employeeworkdays,
                 aggr.lastworkeddate,
                 aggr.lastpaiddate,
                 CONVERT(DECIMAL(18, 6), CASE
                                           WHEN (sickRule.is_carry_on_rehire = 1
                                                 AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > sickRule.rehired_days) THEN
                                             currentsicktimetaken
                                           ELSE
                                             totalsicktimetaken
                                         END) AS totalsicktimetaken,
                 sickRule.max_accrual_per_year,
                 currenttotal,
                 CONVERT(DECIMAL(18, 6), CASE
                                           WHEN (sickRule.is_carry_on_rehire = 1
                                                 AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > sickRule.rehired_days) THEN
                                             0
                                           ELSE
                                             aggr.prevyearsicktimeavailable
                                         END) AS prevyearsicktimeavailable,
                 CASE
                   WHEN ((aggr.totalworkedhours + aggr.prevhours < sickRule.employee_min_work_hours -- min work hours
                           OR aggr.employeeworkdays < sickRule.employee_min_work_days -- min work Days
                           OR DATEDIFF(DAY, aggr.firstworkeddate, GETDATE()) < sickRule.wait_period_days--Wait period
>>>>>>> effb16187e... re #3711 changes For Client Sick time Rule to CapspayDb Folder
                         )
<<<<<<< HEAD
                         OR (   ( sickRule.Is_Carry_On_Rehire = 1 )
                                AND DATEDIFF(
                                                DAY ,
                                                aggr.lastWorkedDate,
                                                GETDATE()
                                            ) > sickRule.Rehired_Days
                                AND aggr.prevIs_Eligible = 1
                            ) THEN -- Rehire days

                        0
                    ELSE 1
               END AS isEligible ,
               0 AS partialHours ,
               CASE WHEN (   sickRule.Is_Carry_On_Rehire = 1
                             AND DATEDIFF(
                                             DAY ,
                                             aggr.prevWorkedDate,
                                             ISNULL(
                                                       rgp.first_start_date ,
                                                       aggr.lastWorkedDate
                                                   )
                                         ) > sickRule.Rehired_Days
                         ) THEN 1
                    ELSE 0
               END AS isRehire
        INTO   #tmp_final_data
        FROM   #tmp_aagrt aggr
               JOIN CapsPay.Sick_Time_Accrual_Rule rle ON rle.Rule_Id = aggr.Rule_Id
                                                          AND rle.Is_Deleted = 0 AND rle.Is_Deleted=0 AND rle.Is_Active=1
               LEFT JOIN #tmp_for_rehiregapcheck rgp ON aggr.eorEmployeeId = rgp.Eor_Employee_Id
                                                        AND rgp.Client_Id = aggr.clientId
														AND aggr.Rule_Id=rgp.Rule_Id
          INNER JOIN #tmp_sick_time_details sickRule ON sickRule.clientid = aggr.clientid
                                                        AND sickRule.eoremployeeid = aggr.eoremployeeid
                                                        AND sickRule.workstate = aggr.workstate
                                                        AND sickRule.city = aggr.city
               LEFT JOIN (   SELECT DISTINCT sp.Client_Id ,
                                    sp.Eor_Employee_Id ,
                                    sp.rule_id ,
                                    sp.Total_Sick_Time_Availble ,
                                    sp.Total_Sick_Time_Taken ,
                                    sp.prev_year_sick_time_available ,
                                    sr.Max_Accrual_Per_Year
                             FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data sp
                                    JOIN (   SELECT   sph.Client_Id ,
                                                      sph.Eor_Employee_Id ,
                                                      sph.rule_id ,
                                                      MAX(sph.Processeed_History_Id) AS Processeed_History_Id
                                             FROM     CapsPay.Sick_Time_Accrual_Processed_History_Data sph
                                             WHERE    YEAR(sph.Last_Worked_Date) = (   SELECT CASE WHEN iteration = 1
                                                                                                        AND prev_data = 1 THEN
                                                                                                       preyear
                                                                                                   ELSE
                                                                                                       curyear
                                                                                              END
                                                                                       FROM   #tmpyear
                                                                                   )
                                             GROUP BY sph.Client_Id ,
                                                      sph.Eor_Employee_Id ,
                                                      sph.rule_id
                                         ) AS a ON a.Processeed_History_Id = sp.Processeed_History_Id
                                    JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.Rule_Id = sp.rule_id AND sr.Is_Deleted=0 AND sr.Is_Active=1
                         ) AS maxreachedemp ON maxreachedemp.Client_Id = aggr.clientId
                                               AND maxreachedemp.Eor_Employee_Id = aggr.eorEmployeeId
                                               AND maxreachedemp.rule_id = aggr.Rule_Id;

        -- Update Existing Processed Data
        UPDATE procData
        SET    Total_Worked_Hours = IIF(calcData.isRehire = 1 ,
                                        calcData.totalworkedhours,
                                        procData.Total_Worked_Hours
                                        + calcData.totalworkedhours) ,
               Total_Sick_Time_Availble = IIF(calcData.isRehire=0, procData.Total_Sick_Time_Availble+calcData.totalsicktimeavailable,calcData.totalsicktimeavailable) ,
               Total_Sick_Time_Taken = IIF(calcData.isRehire=0, procData.Total_Sick_Time_Taken+calcData.totalsicktimetaken ,calcData.totalsicktimetaken),
               Last_Worked_Date = calcData.lastWorkedDate ,
               Last_Paid_Date = calcData.lastPaidDate ,
               Num_Worked_Days = calcData.employeeworkdays ,
               Last_Run_Date = GETDATE() ,
               Is_Eligible = calcData.isEligible ,
               --partial_hours = calcData.partialHours ,
               partial_hours = 0 ,
               rule_id = calcData.rule_id ,
               processed_week_number = @V_Week_number ,
               tmp_id = 1
        FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
               JOIN #tmp_final_data calcData ON procData.Employee_Accrual_Id = calcData.employeeaccrualid
                                                AND calcData.employeeaccrualid IS NOT NULL
        WHERE  procData.is_deleted = 0
               AND YEAR(calcData.lastWorkedDate) = (   SELECT CASE WHEN iteration = 1
                                                                        AND prev_data = 1 THEN
                                                                       preyear
                                                                   ELSE
                                                                       curyear
                                                              END
                                                       FROM   #tmpyear
                                                   )
               AND NOT EXISTS (   SELECT 1
                                  FROM   #tmpyear
                                  WHERE  iteration = 1
                                         AND prev_data = 1
                              );
        SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;

        UPDATE procData
        SET    Last_Worked_Date = calcData.lastWorkedDate ,
               Last_Paid_Date = calcData.lastPaidDate ,
               Last_Run_Date = GETDATE() ,
               procData.prev_year_sick_time_available = ( procData.prev_year_sick_time_available
                                                          + calcData.totalsicktimeavailable
                                                        )
                                                        - calcData.totalsicktimetaken ,
                          /*+ ISNULL(
                                                                             (( calcData.partialHours
                                                                                * CONVERT(
                                                                                             DECIMAL(18, 6) ,
                                                                                             sr.Accrual_Rate
                                                                                         )
                                                                              )
                                                                              / CONVERT(
                                                                                           DECIMAL(18, 6) ,
                                                                                           sr.Accrual_Min_Hours
                                                                                       )
                                                                             ) ,
                                                                             0
                                                                         )*/
               tmp_id = 1 /*,
               procData.partial_hours = 0*/
        FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
               JOIN #tmp_final_data calcData ON procData.Employee_Accrual_Id = calcData.employeeaccrualid
                                                AND calcData.employeeaccrualid IS NOT NULL
               LEFT JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.Rule_Id = calcData.rule_id AND sr.Is_Deleted=0 AND sr.Is_Active=1
        WHERE  procData.is_deleted = 0
               AND YEAR(calcData.lastWorkedDate) = (   SELECT CASE WHEN iteration = 1
                                                                        AND prev_data = 1 THEN
                                                                       preyear
                                                                   ELSE
                                                                       curyear
                                                              END
                                                       FROM   #tmpyear
                                                   )
               AND EXISTS (   SELECT 1
                              FROM   #tmpyear
                              WHERE  iteration = 1
                                     AND prev_data = 1
                          );

        SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;

        -- Load new Processed data
        INSERT INTO CapsPay.Sick_Time_Accrual_Processed_Data (   Client_Id ,
                                                                 Eor_Employee_Id ,
                                                                 Work_State ,
                                                                 City ,
                                                                 Total_Worked_Hours ,
                                                                 Total_Sick_Time_Availble ,
                                                                 Total_Sick_Time_Taken ,
                                                                 Last_Worked_Date ,
                                                                 Last_Paid_Date ,
                                                                 Rehire_Date ,
                                                                 Last_Run_Date ,
                                                                 Num_Worked_Days ,
                                                                 Is_Eligible ,
                                                                 prev_year_sick_time_available ,
                                                                 partial_hours ,
                                                                 rule_id ,
                                                                 processed_week_number ,
                                                                 tmp_id
                                                             )
                    SELECT sickRule.clientId ,
                           sickRule.eorEmployeeId ,
                           sickRule.workState ,
                           sickRule.City ,
                           CASE WHEN EXISTS (   SELECT 1
                                                FROM   #tmpyear
                                                WHERE  iteration = 1
                                                       AND prev_data = 1
                                            ) THEN 0
                                ELSE totalworkedhours
                           END AS totalworkedhours ,
                           CASE WHEN EXISTS (   SELECT 1
                                                FROM   #tmpyear
                                                WHERE  iteration = 1
                                                       AND prev_data = 1
                                            ) THEN 0
                                ELSE totalsicktimeavailable
                           END AS totalsicktimeavailable ,
                           CASE WHEN EXISTS (   SELECT 1
                                                FROM   #tmpyear
                                                WHERE  iteration = 1
                                                       AND prev_data = 1
                                            ) THEN 0
                                ELSE totalsicktimetaken
                           END AS totalsicktimetaken ,
                           sickRule.lastWorkedDate ,
                           sickRule.lastPaidDate ,
                           NULL ,
                           GETDATE() ,
                           employeeworkdays ,
                           isEligible ,
                           CASE WHEN EXISTS (   SELECT 1
                                                FROM   #tmpyear
                                                WHERE  iteration = 1
                                                       AND prev_data = 1
                                            ) THEN
                                    ISNULL(prevyearsicktimeavailable, 0)
                                    + ISNULL(totalsicktimeavailable, 0)
                                    + ISNULL(
                                                (( sickRule.partialHours
                                                   * sr.Accrual_Rate
                                                 )
                                                 / sr.Accrual_Min_Hours
                                                ) ,
                                                0
                                            )
                                ELSE prevyearsicktimeavailable
                           END AS prevyearsicktimeavailable ,
                           /*CASE WHEN EXISTS (   SELECT 1
                                                FROM   #tmpyear
                                                WHERE  iteration = 1
                                                       AND prev_data = 1
                                            ) THEN 0
                                ELSE partialHours
                           END ,*/
                           0 AS partialHours ,
                           sickRule.Rule_Id ,
                           @V_Week_number ,
=======
  BEGIN
      DECLARE @V_Row_Count INT = 0;
      DECLARE @V_Week_number INT = 0;

      IF OBJECT_ID('tempdb..#tmp_int_data') IS NOT NULL
        TRUNCATE TABLE #tmp_int_data;

      -- Get Employee Weekly Work Details
      SELECT *,
             ROW_NUMBER()
               OVER (
                 ORDER BY a.eoremployeeid, a.clientid ) AS rowNumber
      INTO   #tmp_int_data
      FROM   (SELECT    DISTINCT
                        t1.client_id clientId,
                        t1.eor_employee_id AS eorEmployeeId,
                        t1.work_state AS workState,
                        CASE
                          WHEN ISNULL(t2.city, '') = ''
                               AND t1.city IS NOT NULL THEN
                            t1.city
                          WHEN t2.city IS NOT NULL THEN
                            t2.city
                          ELSE
                            t1.city
                        END AS city,
                        CONVERT(DECIMAL(18, 6), t1.worked_hours) AS workedHours,
                        CONVERT(DECIMAL(18, 6), t1.total_worked_hours) AS empTotalWorkedHrs,
                        CONVERT(DECIMAL(18, 6), t1.sick_time_applied_hours) AS sickTimeAppliedHours,
                        t1.last_worked_date AS lastWorkedDate,
                        t1.first_worked_date AS firstWorkedDate,
                        t1.last_paid_date AS lastPaidDate,
                        t1.hire_date AS hireDate,
                        t1.rehire_date AS rehireDate,
                        t1.client_employee_count AS clientEmployeeCount,
                        (t1.employee_work_days
                         + ISNULL(t2.num_worked_days, 0)) AS employeeWorkDays,
                        t2.employee_accrual_id employeeAccrualId,
                        t2.last_worked_date AS previousWorkedDate,
                        CASE
                          WHEN t1.work_state IS NOT NULL
                               AND ISNULL(t2.city, '') = ISNULL(t1.city, '') THEN
                            COALESCE(t2.total_worked_hours, 0)
                          ELSE
                            0
                        END AS totalWorkedHours,
                        COALESCE(t2.total_sick_time_availble, 0) AS totalSickTimeAvailable,
                        COALESCE(t2.total_sick_time_taken, 0) AS totalSickTimeTaken,
                        COALESCE(t2.prev_year_sick_time_available, 0) AS prevYearSickTimeAvailable,
                        COALESCE(t2.partial_hours, 0) AS partialHours,
                        COALESCE(t4.max_accrual_per_year, t3.max_accrual_per_year, 0) AS max_accrual_per_year,
                        t1.processed_week_number AS Processed_Week_Number,
                        t1.employee_work_days AS currentWorkDays
              FROM      CapsPay.Sick_Time_Accrual_Caps_Weekly_Data t1
              LEFT JOIN CapsPay.Client_Sick_Time_Accrual_Rule t3 ON t1.client_id = t3.client_id
                                                                    AND t3.is_deleted = 0
                                                                    AND t3.is_active = 1
              LEFT JOIN CapsPay.Client_Employee_Sick_Time_Accrual t4 ON t4.client_id = t1.client_id
                                                                        AND t4.eor_employee_id = t1.eor_employee_id
                                                                        AND t4.is_deleted = 0
              LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data t2 ON t1.client_id = t2.client_id
                                                                       AND t2.is_deleted = 0
                                                                       AND t1.eor_employee_id = t2.eor_employee_id
                                                                       AND t1.work_state = t2.work_state
                                                                       AND COALESCE(t1.city, '') = COALESCE(t2.city, '')
                                                                       AND t2.last_worked_date <= t1.last_worked_date
                                                                       AND t2.last_run_date = (SELECT MAX(t4.last_run_date)
                                                                                               FROM   CapsPay.Sick_Time_Accrual_Processed_Data t4
                                                                                               WHERE  t4.client_id = t2.client_id
                                                                                                      AND t4.eor_employee_id = t2.eor_employee_id
                                                                                                      AND t4.work_state = t2.work_state
                                                                                                      AND COALESCE(t4.city, '') = COALESCE(t2.city, '')
                                                                                                      AND t4.is_deleted = 0)
              WHERE     t1.is_processed = 0
                        AND t1.is_deleted = 0
                        AND YEAR(t1.last_worked_date) = (SELECT CASE
                                                                  WHEN iteration = 1
                                                                       AND prev_data = 1 THEN
                                                                    preyear
                                                                  ELSE
                                                                    curyear
                                                                END
                                                         FROM   #tmpyear)) AS a;

      SET @V_Week_number = (SELECT MIN(processed_week_number)
                            FROM   #tmp_int_data);

      IF OBJECT_ID('tempdb..#tmp_sick_data') IS NOT NULL
        TRUNCATE TABLE #tmp_sick_data;

      SELECT eoremployeeid,
             clientid,
             workstate,
             city,
             MAX(totalsicktimetaken) AS totalSickTimeTaken,
             SUM(CONVERT(DECIMAL(18, 6), workedhours)) AS workedHours,
             SUM(CONVERT(DECIMAL(18, 6), emptotalworkedhrs)) AS empTotalWorkedHrs,
             SUM(CONVERT(DECIMAL(18, 6), sicktimeappliedhours)) AS sickTimeAppliedHours,
             MAX(employeeworkdays) AS employeeWorkDays,
             MAX(CONVERT(DECIMAL(18, 6), totalworkedhours)) AS totalWorkedHours,
             MAX(CONVERT(DECIMAL(18, 6), totalsicktimeavailable)) AS totalSickTimeAvailable,
             MAX(CONVERT(DECIMAL(18, 6), prevyearsicktimeavailable)) AS prevYearSickTimeAvailable,
             SUM(currentworkdays) AS currentWorkDays,
             MAX(rownumber) AS rowNumber,
             MIN(firstworkeddate) AS firstWorkedDate
      INTO   #tmp_sick_data
      FROM   #tmp_int_data
      GROUP  BY
        eoremployeeid,
        clientid,
        workstate,
        city;

      IF OBJECT_ID('tempdb..#tmp_emp_weekly_work_details') IS NOT NULL
        TRUNCATE TABLE #tmp_emp_weekly_work_details;

      SELECT t1.clientid,
             t1.eoremployeeid,
             t1.workstate,
             t1.city,
             CONVERT(DECIMAL(18, 6), t2.workedhours) AS workedHours,
             CONVERT(DECIMAL(18, 6), t2.emptotalworkedhrs) AS empTotalWorkedHrs,
             CONVERT(DECIMAL(18, 6), t2.sicktimeappliedhours) AS sickTimeAppliedHours,
             t1.lastworkeddate,
             t2.firstworkeddate,
             t1.lastpaiddate,
             t1.hiredate,
             t1.rehiredate,
             t1.clientemployeecount,
             t2.employeeworkdays,
             t1.employeeaccrualid,
             t1.previousworkeddate,
             CONVERT(DECIMAL(18, 6), t2.totalworkedhours) AS totalWorkedHours,
             CONVERT(DECIMAL(18, 6), t2.totalsicktimeavailable) AS totalSickTimeAvailable,
             CONVERT(DECIMAL(18, 6), t2.totalsicktimetaken) AS totalSickTimeTaken,
             CONVERT(DECIMAL(18, 6), t2.prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
             CONVERT(DECIMAL(18, 6), t1.partialhours) AS partialHours,
             t1.max_accrual_per_year,
             t1.processed_week_number,
             t2.currentworkdays,
             t1.rownumber
      INTO   #tmp_emp_weekly_work_details
      FROM   #tmp_int_data t1
      JOIN   #tmp_sick_data t2 ON t2.rownumber = t1.rownumber
                                  AND t2.eoremployeeid = t1.eoremployeeid
                                  AND t2.clientid = t1.clientid
                                  AND t2.workstate = t1.workstate
                                  AND t2.city = t1.city;

      IF OBJECT_ID('tempdb..#tmp_sick_time_details') IS NOT NULL
        DROP TABLE #tmp_sick_time_details;

      SELECT    /*CONVERT(DECIMAL(18,6),empDetail.totalWorkedHours) +*/ CONVERT(DECIMAL(18, 6), empDetail.workedhours) AS workedhours,
                                                                        CONVERT(DECIMAL(18, 6), empDetail.partialhours) AS partialHours,
                                                                        ISNULL(clsick.accrual_rate, sick.accrual_rate) AS accrual_rate,
                                                                        ISNULL(clsick.accrual_min_hours, sick.accrual_min_hours) AS accrual_min_hours,
                                                                        CONVERT(DECIMAL(18, 6), empDetail.totalsicktimeavailable) AS totalSickTimeAvailable,
                                                                        CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
                                                                        COALESCE(empSick.max_accrual_per_year, clsick.max_accrual_per_year, sick.max_accrual_per_year) AS max_accrual_per_year,
                                                                        --  sick.Max_Accrual_Per_Year ,
                                                                        sick.rule_id,
                                                                        empDetail.eoremployeeid,
                                                                        empDetail.clientid,
                                                                        empDetail.workstate,
                                                                        sick.city,
                                                                        CONVERT(DECIMAL(18, 6), empDetail.emptotalworkedhrs) AS empTotalWorkedHrs,
                                                                        empDetail.currentworkdays AS currentWorkDays,
                                                                        ISNULL(clsick.is_carry_on_rehire, sick.is_carry_on_rehire) AS is_carry_on_rehire,
                                                                        ISNULL(clsick.rehired_days, sick.rehired_days) AS rehired_days,
                                                                        ISNULL(clsick.employee_min_work_hours, sick.employee_min_work_hours) AS employee_min_work_hours,
                                                                        ISNULL(clsick.employee_min_work_days, sick.employee_min_work_days) AS employee_min_work_days,
                                                                        ISNULL(clsick.wait_period_days, sick.wait_period_days) AS wait_period_days,
                                                                        COALESCE(empSick.front_load_hours, clsick.front_load_all_employees, 0) AS Front_Load_Hours
      INTO      #tmp_sick_time_details
      FROM      CapsPay.Sick_Time_Accrual_Rule sick
      JOIN      #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
                                                          AND sick.is_deleted = 0
                                                          AND sick.is_active = 1
      LEFT JOIN CapsPay.Client_Sick_Time_Accrual_Rule clsick ON clsick.client_id = empDetail.clientid
                                                                AND clsick.sick_time_rule_id = sick.rule_id
                                                                AND clsick.is_active = 1
                                                                AND clsick.is_deleted = 0
      LEFT JOIN CapsPay.Client_Employee_Sick_Time_Accrual empSick ON empSick.eor_employee_id = empDetail.eoremployeeid
                                                                     AND empSick.client_id = empDetail.clientid
                                                                     AND sick.rule_id = empSick.sick_time_rule_id
                                                                     AND empSick.is_apply_sick_time = 1
                                                                     AND empSick.is_deleted = 0
      WHERE     empDetail.workstate = sick.state
                AND empDetail.city = sick.city
                AND sick.is_deleted = 0
                AND sick.is_active = 1
                AND sick.effective_date <= GETDATE();

      SELECT /*CASE WHEN CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) >= CONVERT(
                                                                                                                                      DECIMAL(18, 6) ,
                                                                                                                                      MAX(t1.Accrual_Min_Hours)
                                                                                                                                  ) THEN
                                                            ( CONVERT(DECIMAL(18, 6), SUM(t1.workedhours))
                                                              / CONVERT(DECIMAL(18, 6), MAX(t1.Accrual_Min_Hours))
                                                            )
                                                            * CONVERT(DECIMAL(18, 6), MAX(t1.Accrual_Rate))
                                                                      ELSE 0
                                                                 END AS Calculated_Sick_Time ,*/ (CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) / CONVERT(DECIMAL(18, 6), MAX(t1.accrual_min_hours))) *
                                                                                       CONVERT(DECIMAL(18, 6), MAX(t1.accrual_rate)) AS Calculated_Sick_Time,
                                                                                           CONVERT(DECIMAL(18, 6), MAX(t1.totalsicktimeavailable))
                                                                                           + CONVERT(DECIMAL(18, 6), MAX(t1.prevyearsicktimeavailable)) AS Current_Total,
                                                                                           IIF(t1.max_accrual_per_year > 0, t1.max_accrual_per_year, t1.max_accrual_per_year) AS max_accrual_per_year,
                                                                                           t1.rule_id,
                                                                                           t1.eoremployeeid,
                                                                                           CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) AS workedhours,
                                                                                           t1.clientid,
                                                                                           t1.workstate,
                                                                                           t1.city,
                                                                                           CONVERT(DECIMAL(18, 6), SUM(t1.emptotalworkedhrs)) AS empTotalWorkedHrs,
                                                                                           MAX(t1.currentworkdays) AS currentWorkDays
      INTO   #tmp_variables
      FROM   #tmp_sick_time_details t1
      GROUP  BY
        t1.eoremployeeid,
        t1.clientid,
        IIF(t1.max_accrual_per_year > 0, t1.max_accrual_per_year, t1.max_accrual_per_year),
        t1.rule_id,
        t1.workstate,
        t1.city;

      SELECT    DISTINCT
                sick.rule_id,
                sick.city,
                CONVERT(DECIMAL(18, 6), empDetail.totalsicktimeavailable)
                + CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS currentTotal,--Check for maximum accruals per year
<<<<<<< HEAD
                (CONVERT(DECIMAL(18, 6), empDetail.totalsicktimetaken)
                 + CONVERT(DECIMAL(18, 6), empDetail.sicktimeappliedhours)) AS totalSickTimeTaken,
||||||| parent of f751487e55... 3714 updated changes
                (
                /*CONVERT(DECIMAL(18, 6), empDetail.totalSickTimeTaken)
                                                                                                                                                                                                          +*/
                CONVERT(DECIMAL(18, 6), empDetail.sicktimeappliedhours)) AS totalSickTimeTaken,
=======
                (
                /*CONVERT(DECIMAL(18, 6), empDetail.totalSickTimeTaken)+*/
                CONVERT(DECIMAL(18, 6), empDetail.sicktimeappliedhours)) AS totalSickTimeTaken,
>>>>>>> f751487e55... 3714 updated changes
                CONVERT(DECIMAL(18, 6), empDetail.workedhours) AS workedHours,
                empDetail.eoremployeeid,
                pData.employee_accrual_id AS employeeaccrualid,
                empDetail.lastworkeddate,
                empDetail.lastpaiddate,
                empDetail.employeeworkdays,
                empDetail.workstate,
                COALESCE(empdaysprevdate.prev_work_end_date, pData.last_worked_date, empDetail.lastworkeddate) AS prevWorkedDate,
                CONVERT(INT, pData.is_eligible) AS prevIs_Eligible,
                CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
                empDetail.clientid,
                empDetail.firstworkeddate AS firstWorkedDate,
                CONVERT(DECIMAL(18, 6), empDetail.emptotalworkedhrs) AS empTotalWorkedHrs,
<<<<<<< HEAD
                CONVERT(DECIMAL(18, 6), empDetail.totalworkedhours) AS prevHours,
                CONVERT(DECIMAL(18, 6), empDetail.sicktimeappliedhours) AS currentSickTimeTaken
||||||| parent of f751487e55... 3714 updated changes
                CONVERT(DECIMAL(18, 6), prev.total_worked_hours) AS prevHours,
                CONVERT(DECIMAL(18, 6), empDetail.sicktimeappliedhours) AS currentSickTimeTaken,
				empDetail.rehireDate
=======
                CONVERT(DECIMAL(18, 6), prev.total_worked_hours) AS prevHours,
                CONVERT(DECIMAL(18, 6), empDetail.sicktimeappliedhours) AS currentSickTimeTaken,
                empDetail.rehiredate
>>>>>>> f751487e55... 3714 updated changes
      INTO      #tmp_sick_details
      FROM      CapsPay.Sick_Time_Accrual_Rule sick
      JOIN      #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
                                                          AND sick.is_deleted = 0
                                                          AND sick.is_active = 1
      LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data pData ON pData.rule_id = sick.rule_id
                                                                  AND empDetail.eoremployeeid = pData.eor_employee_id
                                                                  AND empDetail.clientid = pData.client_id
                                                                  AND pData.is_deleted = 0
<<<<<<< HEAD
||||||| parent of f751487e55... 3714 updated changes
      LEFT JOIN #tmp_prev_hours prev ON prev.rule_id = sick.rule_id
                                        AND empDetail.eoremployeeid = prev.eor_employee_id
                                        AND empDetail.clientid = prev.client_id
=======
      LEFT JOIN #tmp_prev_hours prev ON prev.rule_id = sick.rule_id
                                        AND empDetail.eoremployeeid = prev.eor_employee_id
                                        AND empDetail.clientid = prev.client_id
      LEFT JOIN #tmp_emp_min_prev_date empdaysprevdate ON empdaysprevdate.rule_id = sick.rule_id
                                                          AND empdaysprevdate.eor_employee_id = empDetail.eoremployeeid
                                                          AND empdaysprevdate.client_id = empDetail.clientid
                                                          AND empdaysprevdate.work_state = empDetail.workstate
                                                          AND empdaysprevdate.city = empDetail.city
>>>>>>> f751487e55... 3714 updated changes
      WHERE     (empDetail.workstate = sick.state
                 AND (empDetail.city = sick.city))
                AND sick.is_deleted = 0
                AND sick.is_active = 1
                AND sick.effective_date <= GETDATE()
                AND (empDetail.clientid = sick.clientid
                      OR sick.clientid = 0)
                AND (empDetail.eoremployeeid = sick.eoremployeeid
                      OR sick.eoremployeeid = 0);

<<<<<<< HEAD
      SELECT sick.eoremployeeid,
             sick.clientid,
             sick.rule_id,
             sick.workstate,
             sick.city,
             SUM(sick.workedhours) AS totalWorkedHours,
             MAX(tmp.calculated_sick_time) AS totalSickTimeAvailable,
             SUM(sick.employeeworkdays) AS employeeWorkDays,
             MAX(sick.lastworkeddate) AS lastWorkedDate,
             MAX(sick.lastpaiddate) AS lastPaidDate,
             SUM(sick.totalsicktimetaken) AS totalSickTimeTaken,
             MAX(tmp.calculated_sick_time) AS Calculated_Sick_Time,
             MAX(tmp.max_accrual_per_year) AS max_accrual_per_year,
             MAX(tmp.current_total) AS currentTotal,
             MAX(sick.employeeaccrualid) AS employeeaccrualid,
             MAX(ISNULL(sick.prevyearsicktimeavailable, 0)) AS prevyearsicktimeavailable,
             MAX(ISNULL(sick.previs_eligible, 0)) AS prevIs_Eligible,
             MIN(sick.firstworkeddate) AS firstWorkedDate,
             MIN(sick.prevworkeddate) AS prevWorkedDate,
             SUM(sick.emptotalworkedhrs) AS empTotalWorkedHrs,
             MAX(tmp.currentworkdays) AS currentWorkDays,
             MAX(sick.currentsicktimetaken) AS currentSickTimeTaken,
             MAX(sick.prevhours) AS prevHours
      INTO   #tmp_aagrt
      FROM   #tmp_sick_details sick
      JOIN   #tmp_variables tmp ON tmp.eoremployeeid = sick.eoremployeeid
                                   AND tmp.rule_id = sick.rule_id
                                   AND tmp.clientid = sick.clientid
      GROUP  BY
        sick.eoremployeeid,
        sick.clientid,
        sick.rule_id,
        sick.workstate,
        sick.city;

      SELECT     aggr.employeeaccrualid,
                 aggr.eoremployeeid,
                 aggr.clientid,
                 aggr.rule_id,
                 aggr.workstate,
                 aggr.city,
                 CASE
                   WHEN (sickRule.is_carry_on_rehire = 1
                         AND DATEDIFF(DAY, aggr.prevworkeddate, aggr.lastworkeddate) > sickRule.rehired_days) THEN
                     CAST(aggr.emptotalworkedhrs AS DECIMAL(10, 2))
                   ELSE
                     aggr.totalworkedhours
                 END AS totalworkedhours,
                 CONVERT(DECIMAL(18, 6), CASE
                                           WHEN sickRule.front_load_hours > 0 THEN
                                             sickRule.front_load_hours
                                           WHEN maxreachedemp.total_sick_time_availble
                                                + IIF( maxreachedemp.prev_year_sick_time_available < 0, 0, maxreachedemp.prev_year_sick_time_available) >= maxreachedemp.max_accrual_per_year THEN
                                             0
                                           ELSE
                                             CASE
                                               /*WHEN ( rle.Is_Carry_On_Rehire = 1
                                                                                                                                                                                                                                       AND DATEDIFF(
                                                                                                                                                                                                                                                      DAY ,
                                                                                                                                                                                                                                                      aggr.prevWorkedDate,
                                                                                                                                                                                                                                                      ISNULL(
                                                                                                                                                                                                                                                                rgp.first_start_date ,
                                                                                                                                                                                                                                                                lastWorkedDate
                                                                                                                                                                                                                                                            )
                                                                                                                                                                                                                                                  ) > rle.Rehired_Days
                                                                                                                                                                                                                                     ) THEN
                                                                                                                                                                                                                                    IIF(
                                                                                                                                                                                                                                        aggr.empTotalWorkedHrs >= Accrual_Min_Hours ,
                                                                                                                                                                                                                                        ( aggr.empTotalWorkedHrs
                                                                                                                                                                                                                                          / Accrual_Min_Hours
                                                                                                                                                                                                                                        ) * Accrual_Rate,
                                                                                                                                                                                                                                        0)*/
                                               WHEN aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
                                                 0
                                               WHEN aggr.calculated_sick_time
                                                    + aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
                                                 /*aggr.max_accrual_per_year*/
                                                 IIF(aggr.max_accrual_per_year > aggr.prevyearsicktimeavailable, IIF(aggr.prevyearsicktimeavailable < 0, aggr.max_accrual_per_year,
                                                                                                                 aggr.max_accrual_per_year - aggr.prevyearsicktimeavailable),
                                                 0)
                                               ELSE
                                                 aggr.calculated_sick_time
                                             END
                                         END) AS totalsicktimeavailable,
                 CASE
                   WHEN (sickRule.is_carry_on_rehire = 1
                         AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > sickRule.rehired_days) THEN
                     aggr.currentworkdays
                   ELSE
                     aggr.employeeworkdays
                 END AS employeeworkdays,
                 aggr.lastworkeddate,
                 aggr.lastpaiddate,
                 CONVERT(DECIMAL(18, 6), CASE
                                           WHEN (sickRule.is_carry_on_rehire = 1
                                                 AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > sickRule.rehired_days) THEN
                                             currentsicktimetaken
                                           ELSE
                                             totalsicktimetaken
                                         END) AS totalsicktimetaken,
                 sickRule.max_accrual_per_year,
                 currenttotal,
                 CONVERT(DECIMAL(18, 6), CASE
                                           WHEN (sickRule.is_carry_on_rehire = 1
                                                 AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > sickRule.rehired_days) THEN
                                             0
                                           ELSE
                                             aggr.prevyearsicktimeavailable
                                         END) AS prevyearsicktimeavailable,
                 CASE
                   WHEN ((aggr.totalworkedhours + aggr.prevhours < sickRule.employee_min_work_hours -- min work hours
                           OR aggr.employeeworkdays < sickRule.employee_min_work_days -- min work Days
                           OR DATEDIFF(DAY, aggr.firstworkeddate, GETDATE()) < sickRule.wait_period_days--Wait period
                         )
                         AND aggr.previs_eligible = 0)
                         OR ((sickRule.is_carry_on_rehire = 1)
                             AND DATEDIFF(DAY, aggr.lastworkeddate, GETDATE()) > sickRule.rehired_days
                             AND aggr.previs_eligible = 1) THEN -- Rehire days
                     0
                   ELSE
                     1
                 END AS isEligible,
                 0 AS partialHours,
                 CASE
                   WHEN (sickRule.is_carry_on_rehire = 1
                         AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > sickRule.rehired_days) THEN
                     1
                   ELSE
                     0
                 END AS isRehire
      INTO       #tmp_final_data
      FROM       #tmp_aagrt aggr
      JOIN       CapsPay.Sick_Time_Accrual_Rule rle ON rle.rule_id = aggr.rule_id
                                                       AND rle.is_deleted = 0
                                                       AND rle.is_deleted = 0
                                                       AND rle.is_active = 1
      LEFT JOIN  #tmp_for_rehiregapcheck rgp ON aggr.eoremployeeid = rgp.eor_employee_id
                                                AND rgp.client_id = aggr.clientid
                                                AND aggr.rule_id = rgp.rule_id
      INNER JOIN #tmp_sick_time_details sickRule ON sickRule.clientid = aggr.clientid
                                                    AND sickRule.eoremployeeid = aggr.eoremployeeid
                                                    AND sickRule.workstate = aggr.workstate
                                                    AND sickRule.city = aggr.city
      LEFT JOIN  (SELECT DISTINCT
                         sp.client_id,
                         sp.eor_employee_id,
                         sp.rule_id,
                         sp.total_sick_time_availble,
                         sp.total_sick_time_taken,
                         sp.prev_year_sick_time_available,
                         sr.max_accrual_per_year
                  FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data sp
                  JOIN   (SELECT sph.client_id,
                                 sph.eor_employee_id,
                                 sph.rule_id,
                                 MAX(sph.processeed_history_id) AS Processeed_History_Id
                          FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data sph
                          WHERE  YEAR(sph.last_worked_date) = (SELECT CASE
                                                                        WHEN iteration = 1
                                                                             AND prev_data = 1 THEN
                                                                          preyear
                                                                        ELSE
                                                                          curyear
                                                                      END
                                                               FROM   #tmpyear)
                          GROUP  BY
                           sph.client_id,
                           sph.eor_employee_id,
                           sph.rule_id) AS a ON a.processeed_history_id = sp.processeed_history_id
                  JOIN   CapsPay.Sick_Time_Accrual_Rule sr ON sr.rule_id = sp.rule_id
                                                              AND sr.is_deleted = 0
                                                              AND sr.is_active = 1) AS maxreachedemp ON maxreachedemp.client_id = aggr.clientid
                                                                                                        AND maxreachedemp.eor_employee_id = aggr.eoremployeeid
                                                                                                        AND maxreachedemp.rule_id = aggr.rule_id;

      -- Update Existing Processed Data
      UPDATE procData
      SET    Total_Worked_Hours = IIF(calcData.isrehire = 1, calcData.totalworkedhours, procData.total_worked_hours
                                                                                        + calcData.totalworkedhours),
             Total_Sick_Time_Availble = IIF(calcData.isrehire = 0, procData.total_sick_time_availble
                                                                   + calcData.totalsicktimeavailable, calcData.totalsicktimeavailable),
             Total_Sick_Time_Taken = IIF(calcData.isrehire = 0, procData.total_sick_time_taken
                                                                + calcData.totalsicktimetaken, calcData.totalsicktimetaken),
             Last_Worked_Date = calcData.lastworkeddate,
             Last_Paid_Date = calcData.lastpaiddate,
             Num_Worked_Days = calcData.employeeworkdays,
             Last_Run_Date = GETDATE(),
             Is_Eligible = calcData.iseligible,
             --partial_hours = calcData.partialHours ,
             partial_hours = 0,
             rule_id = calcData.rule_id,
             processed_week_number = @V_Week_number,
             tmp_id = 1
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_final_data calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
                                              AND calcData.employeeaccrualid IS NOT NULL
      WHERE  procData.is_deleted = 0
             AND YEAR(calcData.lastworkeddate) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
                                                             preyear
                                                           ELSE
                                                             curyear
                                                         END
                                                  FROM   #tmpyear)
             AND NOT EXISTS (SELECT 1
                             FROM   #tmpyear
                             WHERE  iteration = 1
                                    AND prev_data = 1);
||||||| parent of 5a82e4faf2... re #3714 Changes for Client Employee sick time
		UPDATE osw
		SET    osw.Total_Worked_Days = osw.Employee_Work_Days ,
			   osw.first_worked_date = ISNULL(mp.minworkstartdate,osw.first_worked_date) ,
			   osw.Rehire_Date = ISNULL(mp.minworkstartdate,osw.Rehire_Date)
		FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data osw
			   JOIN (   SELECT   sw.Client_Id ,
								 sw.Eor_Employee_Id ,
								 sr.Rule_Id ,
								 MAX(sw.Accrual_Data_Id) AS Accrual_Data_Id ,
								 MAX(   CASE WHEN (   ( sr.Is_Carry_On_Rehire = 1 )
													  AND rg.dg > sr.Rehired_Days
												  ) THEN 1
											 ELSE 0
										END
									) is_rehire
						FROM     #tmp_for_rehiregapcheck rg
								 JOIN CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sw ON sw.Client_Id = rg.Client_Id
																					   AND sw.Eor_Employee_Id = rg.Eor_Employee_Id
								 JOIN #tmp_sick_accrual_rule sr ON sr.State = sw.Work_State
																		   AND sr.City = sw.City AND sr.rule_id=rg.rule_id
																		   AND sr.Is_Deleted = 0
																		   AND sr.Is_Active = 1
						GROUP BY sw.Client_Id ,
								 sw.Eor_Employee_Id ,
								 sr.Rule_Id
					) AS a ON a.Accrual_Data_Id = osw.Accrual_Data_Id
			   LEFT JOIN #tmp_emp_min_prev_date mp ON mp.Work_State = osw.Work_State
													  AND mp.City = osw.City
													  AND mp.Client_Id = osw.Client_Id
													  AND mp.Eor_Employee_Id = osw.Eor_Employee_Id
		WHERE  a.is_rehire = 1;

      DECLARE @V_Row_Count INT = 0;
      DECLARE @V_Week_number INT = 0;

      IF OBJECT_ID('tempdb..#tmp_int_data') IS NOT NULL
        TRUNCATE TABLE #tmp_int_data;

      -- Get Employee Weekly Work Details
      SELECT    DISTINCT
                t1.client_id clientId,
                t1.eor_employee_id AS eorEmployeeId,
                t1.work_state AS workState,
                CASE
                  WHEN ISNULL(t2.city, '') = ''
                       AND t1.city IS NOT NULL THEN
                    t1.city
                  WHEN t2.city IS NOT NULL THEN
                    t2.city
                  ELSE
                    t1.city
                END AS city,
                CONVERT(DECIMAL(18, 6), t1.worked_hours) AS workedHours,
                CONVERT(DECIMAL(18, 6), t1.total_worked_hours) AS empTotalWorkedHrs,
                CONVERT(DECIMAL(18, 6), t1.sick_time_applied_hours) AS sickTimeAppliedHours,
                t1.last_worked_date AS lastWorkedDate,
                t1.first_worked_date AS firstWorkedDate,
                t1.last_paid_date AS lastPaidDate,
                t1.hire_date AS hireDate,
                t1.rehire_date AS rehireDate,
                t1.client_employee_count AS clientEmployeeCount,
                (t1.employee_work_days
                 + ISNULL(t2.num_worked_days, 0)) AS employeeWorkDays,
                t2.employee_accrual_id employeeAccrualId,
                t2.last_worked_date AS previousWorkedDate,
                CASE
                  WHEN t1.work_state IS NOT NULL
                       AND ISNULL(t2.city, '') = ISNULL(t1.city, '') THEN
                    COALESCE(t2.total_worked_hours, 0)
                  ELSE
                    0
                END AS totalWorkedHours,
                COALESCE(t2.total_sick_time_availble, 0) AS totalSickTimeAvailable,
                COALESCE(t2.total_sick_time_taken, 0) AS totalSickTimeTaken,
                COALESCE(t2.prev_year_sick_time_available, 0) AS prevYearSickTimeAvailable,
                COALESCE(t2.partial_hours, 0) AS partialHours,
                COALESCE(t4.max_accrual_per_year, t3.max_accrual_per_year, 0) AS clientmax_accrual_per_year,
                t1.processed_week_number AS Processed_Week_Number,
                t1.employee_work_days AS currentWorkDays,
                ROW_NUMBER()
                  OVER (
                    ORDER BY t1.eor_employee_id, t1.client_id ) AS rowNumber,
					t1.Total_Worked_Days AS Total_Worked_Days
      INTO      #tmp_int_data
      FROM      CapsPay.Sick_Time_Accrual_Caps_Weekly_Data t1
      LEFT JOIN CapsPay.Client_Sick_Time_Accrual_Rule t3 ON t1.client_id = t3.client_id
                                                            AND t3.is_deleted = 0
      LEFT JOIN CapsPay.Client_Employee_Sick_Time_Accrual t4 ON t4.client_id = t1.client_id
                                                                AND t4.eor_employee_id = t1.eor_employee_id
      LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data t2 ON t1.client_id = t2.client_id
                                                               AND t2.is_deleted = 0
                                                               AND t1.eor_employee_id = t2.eor_employee_id
                                                               AND t1.work_state = t2.work_state
                                                               AND COALESCE(t1.city, '') = COALESCE(t2.city, '')
                                                               AND t2.last_run_date = (SELECT MAX(t4.last_run_date)
                                                                                       FROM   CapsPay.Sick_Time_Accrual_Processed_Data t4
                                                                                       WHERE  t4.client_id = t2.client_id
                                                                                              AND t4.eor_employee_id = t2.eor_employee_id
                                                                                              AND t4.work_state = t2.work_state
                                                                                              AND COALESCE(t4.city, '') = COALESCE(t2.city, '')
                                                                                              AND t4.is_deleted = 0)
      WHERE     t1.is_processed = 0
                AND t1.is_deleted = 0
                AND YEAR(t1.last_worked_date) = (SELECT CASE
                                                          WHEN iteration = 1
                                                               AND prev_data = 1 THEN
                                                            preyear
                                                          ELSE
                                                            curyear
                                                        END
                                                 FROM   #tmpyear)
      ORDER     BY
        t1.eor_employee_id;

	SELECT intdata.clientId ,
		   intdata.eorEmployeeId ,
		   sickrule.Rule_Id ,
		   intdata.workState ,
		   intdata.city
	INTO   #tmp_no_prev_list
	FROM   #tmp_int_data intdata
		   JOIN CapsPay.Sick_Time_Accrual_Rule sickrule ON sickrule.City = intdata.city
														   AND sickrule.State = intdata.workState
		   LEFT JOIN #tmp_prev_hours prev ON intdata.clientId = prev.client_id
											 AND intdata.eorEmployeeId = prev.eor_employee_id
											 AND sickrule.Rule_Id = prev.Rule_Id
	WHERE  prev.eor_employee_id IS NULL;

	CREATE TABLE #tmp_new_employee_work_hours
		(
			Client_Id BIGINT ,
			Eor_Employee_Id BIGINT ,
			Work_State VARCHAR(100) ,
			City VARCHAR(100) ,
			Worked_Hours DECIMAL(18, 6) ,
			Accrual_Data_Id BIGINT ,
			Rule_Id INT
		);

	INSERT INTO #tmp_new_employee_work_hours
				SELECT sw.Client_Id ,
					   sw.Eor_Employee_Id ,
					   sw.Work_State ,
					   sw.City ,
					   sw.Worked_Hours ,
					   sw.Accrual_Data_Id ,
					   Rule_Id
				FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sw
					   JOIN #tmp_no_prev_list ON #tmp_no_prev_list.city = sw.City
												 AND sw.Work_State = sw.Work_State
												 AND sw.Client_Id = clientId
												 AND eorEmployeeId = sw.Eor_Employee_Id
				WHERE  NOT EXISTS (   SELECT 1
									  FROM   #tmp_new_employee_work_hours nsw
									  WHERE  nsw.Accrual_Data_Id = sw.Accrual_Data_Id
								  );

	DELETE FROM #tmp_prev_hours
	WHERE EXISTS (   SELECT 1
					 FROM   #tmp_new_employee_work_hours new
					 WHERE  new.Eor_Employee_Id = #tmp_prev_hours.Eor_Employee_Id
							AND new.Client_Id = #tmp_prev_hours.Client_Id
							AND new.Rule_Id = #tmp_prev_hours.Rule_Id
				 );
	INSERT INTO #tmp_prev_hours
				SELECT   Client_Id ,
						 Rule_Id ,
						 Eor_Employee_Id ,
						 SUM(Worked_Hours) AS Worked_Hours
				FROM     #tmp_new_employee_work_hours
				GROUP BY Client_Id ,
						 Rule_Id ,
						 Eor_Employee_Id;
		
=======
      UPDATE osw
      SET    osw.Total_Worked_Days = osw.employee_work_days,
             osw.first_worked_date = ISNULL(mp.minworkstartdate, osw.first_worked_date),
             osw.Rehire_Date = ISNULL(mp.minworkstartdate, osw.rehire_date)
      FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data osw
             JOIN (SELECT sw.client_id,
                          sw.eor_employee_id,
                          sr.rule_id,
                          MAX(sw.accrual_data_id) AS Accrual_Data_Id,
                          MAX(CASE
                                WHEN ((sr.is_carry_on_rehire = 1)
                                      AND rg.dg > sr.rehired_days) THEN
                                  1
                                ELSE
                                  0
                              END) is_rehire
                   FROM   #tmp_for_rehiregapcheck rg
                   JOIN   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sw ON sw.client_id = rg.client_id
                                                                           AND sw.eor_employee_id = rg.eor_employee_id
                   JOIN   #tmp_sick_accrual_rule sr ON sr.state = sw.work_state
                                                       AND sr.city = sw.city
                                                       AND sr.rule_id = rg.rule_id
                                                       AND sr.is_deleted = 0
                                                       AND sr.is_active = 1
                                                       AND ((sw.eor_employee_id = sr.eoremployeeid
                                                             AND sw.client_id = sr.clientid
                                                             AND sr.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
                                                             OR (sw.client_id = sr.clientid
                                                                 AND sr.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
                                                             OR (sr.eoremployeeid IS NULL
                                                                 AND sr.clientid IS NULL))-- Standard sick rule
                   GROUP  BY
                    sw.client_id,
                    sw.eor_employee_id,
                    sr.rule_id) AS a ON a.accrual_data_id = osw.accrual_data_id
             LEFT JOIN #tmp_emp_min_prev_date mp ON mp.work_state = osw.work_state
                                                    AND mp.city = osw.city
                                                    AND mp.client_id = osw.client_id
                                                    AND mp.eor_employee_id = osw.eor_employee_id
      WHERE  a.is_rehire = 1;

      DECLARE @V_Row_Count INT = 0;
      DECLARE @V_Week_number INT = 0;

      IF OBJECT_ID('tempdb.#tmp_int_data') IS NOT NULL
        TRUNCATE TABLE #tmp_int_data;

      -- Get Employee Weekly Work Details
      SELECT    DISTINCT
                t1.client_id clientId,
                t1.eor_employee_id AS eorEmployeeId,
                t1.work_state AS workState,
                CASE
                  WHEN ISNULL(t2.city, '') = ''
                       AND t1.city IS NOT NULL THEN
                    t1.city
                  WHEN t2.city IS NOT NULL THEN
                    t2.city
                  ELSE
                    t1.city
                END AS city,
                CONVERT(DECIMAL(18, 6), t1.worked_hours) AS workedHours,
                CONVERT(DECIMAL(18, 6), t1.total_worked_hours) AS empTotalWorkedHrs,
                CONVERT(DECIMAL(18, 6), t1.sick_time_applied_hours) AS sickTimeAppliedHours,
                t1.last_worked_date AS lastWorkedDate,
                t1.first_worked_date AS firstWorkedDate,
                t1.last_paid_date AS lastPaidDate,
                t1.hire_date AS hireDate,
                t1.rehire_date AS rehireDate,
                t1.client_employee_count AS clientEmployeeCount,
                (t1.employee_work_days
                 + ISNULL(t2.num_worked_days, 0)) AS employeeWorkDays,
                t2.employee_accrual_id employeeAccrualId,
                t2.last_worked_date AS previousWorkedDate,
                CASE
                  WHEN t1.work_state IS NOT NULL
                       AND ISNULL(t2.city, '') = ISNULL(t1.city, '') THEN
                    COALESCE(t2.total_worked_hours, 0)
                  ELSE
                    0
                END AS totalWorkedHours,
                COALESCE(t2.total_sick_time_availble, 0) AS totalSickTimeAvailable,
                COALESCE(t2.total_sick_time_taken, 0) AS totalSickTimeTaken,
                COALESCE(t2.prev_year_sick_time_available, 0) AS prevYearSickTimeAvailable,
                COALESCE(t2.partial_hours, 0) AS partialHours,
                t1.processed_week_number AS Processed_Week_Number,
                t1.employee_work_days AS currentWorkDays,
                ROW_NUMBER()
                  OVER (
                    ORDER BY t1.eor_employee_id, t1.client_id ) AS rowNumber,
                t1.total_worked_days AS Total_Worked_Days
      INTO      #tmp_int_data
      FROM      CapsPay.Sick_Time_Accrual_Caps_Weekly_Data t1
      LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data t2 ON t1.client_id = t2.client_id
                                                               AND t2.is_deleted = 0
                                                               AND t1.eor_employee_id = t2.eor_employee_id
                                                               AND t1.work_state = t2.work_state
                                                               AND COALESCE(t1.city, '') = COALESCE(t2.city, '')
                                                               AND t2.last_run_date = (SELECT MAX(t4.last_run_date)
                                                                                       FROM   CapsPay.Sick_Time_Accrual_Processed_Data t4
                                                                                       WHERE  t4.client_id = t2.client_id
                                                                                              AND t4.eor_employee_id = t2.eor_employee_id
                                                                                              AND t4.work_state = t2.work_state
                                                                                              AND COALESCE(t4.city, '') = COALESCE(t2.city, '')
                                                                                              AND t4.is_deleted = 0)
      WHERE     t1.is_processed = 0
                AND t1.is_deleted = 0
                AND YEAR(t1.last_worked_date) = (SELECT CASE
                                                          WHEN iteration = 1
                                                               AND prev_data = 1 THEN
                                                            preyear
                                                          ELSE
                                                            curyear
                                                        END
                                                 FROM   #tmpyear)
      ORDER     BY
        t1.eor_employee_id;

      SELECT    intdata.clientid,
                intdata.eoremployeeid,
                sickrule.rule_id,
                intdata.workstate,
                intdata.city
      INTO      #tmp_no_prev_list
      FROM      #tmp_int_data intdata
      JOIN      CapsPay.Sick_Time_Accrual_Rule sickrule ON sickrule.city = intdata.city
                                                           AND sickrule.state = intdata.workstate
      LEFT JOIN #tmp_prev_hours prev ON intdata.clientid = prev.client_id
                                        AND intdata.eoremployeeid = prev.eor_employee_id
                                        AND sickrule.rule_id = prev.rule_id
      WHERE     prev.eor_employee_id IS NULL;

      CREATE TABLE #tmp_new_employee_work_hours
        (
           client_id       BIGINT,
           eor_employee_id BIGINT,
           work_state      VARCHAR(100),
           city            VARCHAR(100),
           worked_hours    DECIMAL(18, 6),
           accrual_data_id BIGINT,
           rule_id         INT
        );

      INSERT INTO #tmp_new_employee_work_hours
      SELECT sw.client_id,
             sw.eor_employee_id,
             sw.work_state,
             sw.city,
             sw.worked_hours,
             sw.accrual_data_id,
             rule_id
      FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sw
      JOIN   #tmp_no_prev_list ON #tmp_No_Prev_List.city = sw.city
                                  AND sw.work_state = sw.work_state
                                  AND sw.client_id = clientid
                                  AND eoremployeeid = sw.eor_employee_id
      WHERE  NOT EXISTS (SELECT 1
                         FROM   #tmp_new_employee_work_hours nsw
                         WHERE  nsw.accrual_data_id = sw.accrual_data_id);

      DELETE FROM #tmp_prev_hours
      WHERE  EXISTS (SELECT 1
                     FROM   #tmp_new_employee_work_hours new
                     WHERE  new.eor_employee_id = #tmp_Prev_Hours.eor_employee_id
                            AND new.client_id = #tmp_Prev_Hours.client_id
                            AND new.rule_id = #tmp_Prev_Hours.rule_id);

      INSERT INTO #tmp_prev_hours
      SELECT client_id,
             rule_id,
             eor_employee_id,
             SUM(worked_hours) AS Worked_Hours
      FROM   #tmp_new_employee_work_hours
      GROUP  BY
        client_id,
        rule_id,
        eor_employee_id;
>>>>>>> 5a82e4faf2... re #3714 Changes for Client Employee sick time

      SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;

<<<<<<< HEAD
      UPDATE procData
      SET    Last_Worked_Date = calcData.lastworkeddate,
             Last_Paid_Date = calcData.lastpaiddate,
             Last_Run_Date = GETDATE(),
             procData.prev_year_sick_time_available = (procData.prev_year_sick_time_available
                                                       + calcData.totalsicktimeavailable) - calcData.totalsicktimetaken,
             /*+ ISNULL(
                                                                (( calcData.partialHours
                                                                   * CONVERT(
                                                                                DECIMAL(18, 6) ,
                                                                                sr.Accrual_Rate
                                                                            )
                                                                 )
                                                                 / CONVERT(
                                                                              DECIMAL(18, 6) ,
                                                                              sr.Accrual_Min_Hours
                                                                          )
                                                                ) ,
                                                                0
                                                            )*/
             tmp_id = 1 /*,
                                                                                                           procData.partial_hours = 0*/
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_final_data calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
                                              AND calcData.employeeaccrualid IS NOT NULL
             LEFT JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.rule_id = calcData.rule_id
                                                            AND sr.is_deleted = 0
                                                            AND sr.is_active = 1
      WHERE  procData.is_deleted = 0
             AND YEAR(calcData.lastworkeddate) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
                                                             preyear
                                                           ELSE
                                                             curyear
                                                         END
                                                  FROM   #tmpyear)
             AND EXISTS (SELECT 1
                         FROM   #tmpyear
                         WHERE  iteration = 1
                                AND prev_data = 1);
||||||| parent of 5a82e4faf2... re #3714 Changes for Client Employee sick time
      IF OBJECT_ID('tempdb..#tmp_sick_data') IS NOT NULL
        TRUNCATE TABLE #tmp_sick_data;
=======
      IF OBJECT_ID('tempdb.#tmp_sick_data') IS NOT NULL
        TRUNCATE TABLE #tmp_sick_data;
>>>>>>> 5a82e4faf2... re #3714 Changes for Client Employee sick time

      SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;

      -- Load new Processed data
      INSERT INTO CapsPay.Sick_Time_Accrual_Processed_Data
                  (client_id,
                   eor_employee_id,
                   work_state,
                   city,
                   total_worked_hours,
                   total_sick_time_availble,
                   total_sick_time_taken,
                   last_worked_date,
                   last_paid_date,
                   rehire_date,
                   last_run_date,
                   num_worked_days,
                   is_eligible,
                   prev_year_sick_time_available,
                   partial_hours,
                   rule_id,
                   processed_week_number,
                   tmp_id)
      SELECT    sickRule.clientid,
                sickRule.eoremployeeid,
                sickRule.workstate,
                sickRule.city,
                CASE
                  WHEN EXISTS (SELECT 1
                               FROM   #tmpyear
                               WHERE  iteration = 1
                                      AND prev_data = 1) THEN
                    0
                  ELSE
                    totalworkedhours
                END AS totalworkedhours,
                CASE
                  WHEN EXISTS (SELECT 1
                               FROM   #tmpyear
                               WHERE  iteration = 1
                                      AND prev_data = 1) THEN
                    0
                  ELSE
                    totalsicktimeavailable
                END AS totalsicktimeavailable,
                CASE
                  WHEN EXISTS (SELECT 1
                               FROM   #tmpyear
                               WHERE  iteration = 1
                                      AND prev_data = 1) THEN
                    0
                  ELSE
                    totalsicktimetaken
                END AS totalsicktimetaken,
                sickRule.lastworkeddate,
                sickRule.lastpaiddate,
                NULL,
                GETDATE(),
                employeeworkdays,
                iseligible,
                CASE
                  WHEN EXISTS (SELECT 1
                               FROM   #tmpyear
                               WHERE  iteration = 1
                                      AND prev_data = 1) THEN
                    ISNULL(prevyearsicktimeavailable, 0)
                    + ISNULL(totalsicktimeavailable, 0)
                    + ISNULL( (( sickRule.partialhours * sr.accrual_rate ) / sr.accrual_min_hours ), 0 )
                  ELSE
                    prevyearsicktimeavailable
                END AS prevyearsicktimeavailable,
                /*CASE WHEN EXISTS (   SELECT 1
                                     FROM   #tmpyear
                                     WHERE  iteration = 1
                                            AND prev_data = 1
                                 ) THEN 0
                     ELSE partialHours
                END ,*/
                0 AS partialHours,
                sickRule.rule_id,
                @V_Week_number,
                1
      FROM      #tmp_final_data sickRule
      LEFT JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.rule_id = sickRule.rule_id
                                                     AND sr.is_deleted = 0
                                                     AND sr.is_active = 1
      WHERE     sickRule.employeeaccrualid IS NULL;

      SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;

      INSERT INTO CapsPay.Sick_Time_Accrual_Processed_History_Data
                  (client_id,
                   eor_employee_id,
                   work_state,
                   city,
                   total_worked_hours,
                   total_sick_time_availble,
                   total_sick_time_taken,
                   last_worked_date,
                   last_paid_date,
                   rehire_date,
                   last_run_date,
                   num_worked_days,
                   is_eligible,
                   prev_year_sick_time_available,
                   partial_hours,
                   rule_id,
                   is_deleted,
                   processed_week_number)
      SELECT clientid,
             eoremployeeid,
             workstate,
             city,
<<<<<<< HEAD
             totalworkedhours AS totalworkedhours,
             totalsicktimeavailable AS totalsicktimeavailable,
             totalsicktimetaken AS totalsicktimetaken,
             lastworkeddate,
             lastpaiddate,
             NULL,
             GETDATE(),
             employeeworkdays,
             iseligible,
             ISNULL(prevyearsicktimeavailable, 0) AS prevyearsicktimeavailable,
             partialhours,
             rule_id,
             0,
             @V_Week_number
      FROM   #tmp_final_data sickRule
      WHERE  CASE
               WHEN EXISTS (SELECT 1
                            FROM   #tmpyear
                            WHERE  iteration = 1
                                   AND prev_data = 1) THEN
                 1
               ELSE
                 0
             END = 1;
||||||| parent of 5a82e4faf2... re #3714 Changes for Client Employee sick time
             MAX(totalsicktimetaken) AS totalSickTimeTaken,
             SUM(CONVERT(DECIMAL(18, 6), workedhours)) AS workedHours,
             SUM(CONVERT(DECIMAL(18, 6), emptotalworkedhrs)) AS empTotalWorkedHrs,
             SUM(CONVERT(DECIMAL(18, 6), sicktimeappliedhours)) AS sickTimeAppliedHours,
             MAX(Total_Worked_Days) AS employeeWorkDays,
             MAX(CONVERT(DECIMAL(18, 6), totalworkedhours)) AS totalWorkedHours,
             MAX(CONVERT(DECIMAL(18, 6), totalsicktimeavailable)) AS totalSickTimeAvailable,
             MAX(CONVERT(DECIMAL(18, 6), prevyearsicktimeavailable)) AS prevYearSickTimeAvailable,
             SUM(currentworkdays) AS currentWorkDays,
             MAX(rownumber) AS rowNumber,
             MIN(firstworkeddate) AS firstWorkedDate
      INTO   #tmp_sick_data
      FROM   #tmp_int_data
      GROUP  BY
        eoremployeeid,
        clientid,
        workstate,
        city;
=======
             MAX(totalsicktimetaken) AS totalSickTimeTaken,
             SUM(CONVERT(DECIMAL(18, 6), workedhours)) AS workedHours,
             SUM(CONVERT(DECIMAL(18, 6), emptotalworkedhrs)) AS empTotalWorkedHrs,
             SUM(CONVERT(DECIMAL(18, 6), sicktimeappliedhours)) AS sickTimeAppliedHours,
             MAX(total_worked_days) AS employeeWorkDays,
             MAX(CONVERT(DECIMAL(18, 6), totalworkedhours)) AS totalWorkedHours,
             MAX(CONVERT(DECIMAL(18, 6), totalsicktimeavailable)) AS totalSickTimeAvailable,
             MAX(CONVERT(DECIMAL(18, 6), prevyearsicktimeavailable)) AS prevYearSickTimeAvailable,
             SUM(currentworkdays) AS currentWorkDays,
             MAX(rownumber) AS rowNumber,
             MIN(firstworkeddate) AS firstWorkedDate
      INTO   #tmp_sick_data
      FROM   #tmp_int_data
      GROUP  BY
        eoremployeeid,
        clientid,
        workstate,
        city;
>>>>>>> 5a82e4faf2... re #3714 Changes for Client Employee sick time

<<<<<<< HEAD
      IF OBJECT_ID('tempdb..#tmp_emp_sick_rule') IS NOT NULL
        DROP TABLE #tmp_emp_sick_rule;

      IF OBJECT_ID('tempdb..#tmp_variables') IS NOT NULL
        DROP TABLE #tmp_variables;

      IF OBJECT_ID('tempdb..#tmp_sick_time_details') IS NOT NULL
        DROP TABLE #tmp_sick_time_details;

      IF OBJECT_ID('tempdb..#tmp_sick_details') IS NOT NULL
        DROP TABLE #tmp_sick_details;

      IF OBJECT_ID('tempdb..#tmp_aagrt') IS NOT NULL
        DROP TABLE #tmp_aagrt;

      IF OBJECT_ID('tempdb..#tmp_final_data') IS NOT NULL
        DROP TABLE #tmp_final_data;

      IF @V_Row_Count > 0
        BEGIN
            -- Maintain history
            INSERT INTO CapsPay.Sick_Time_Accrual_Processed_History_Data
                        (client_id,
                         eor_employee_id,
                         work_state,
                         city,
                         total_worked_hours,
                         total_sick_time_availble,
                         total_sick_time_taken,
                         last_worked_date,
                         last_paid_date,
                         rehire_date,
                         last_run_date,
                         num_worked_days,
                         is_eligible,
                         prev_year_sick_time_available,
                         partial_hours,
                         rule_id,
                         processed_week_number)
            SELECT DISTINCT
                   client_id,
                   eor_employee_id,
                   work_state,
                   city,
                   total_worked_hours,
                   total_sick_time_availble,
                   total_sick_time_taken,
                   last_worked_date,
                   last_paid_date,
                   rehire_date,
                   last_run_date,
                   num_worked_days,
                   is_eligible,
                   prev_year_sick_time_available,
                   partial_hours,
                   rule_id,
                   @V_Week_number
            FROM   CapsPay.Sick_Time_Accrual_Processed_Data sp
            WHERE  last_run_date = FORMAT(GETDATE(), 'yyyy-MM-dd')
                   AND is_deleted = 0
                   AND ISNULL(tmp_id, 0) = 1
                   AND CASE
                         WHEN EXISTS (SELECT 1
                                      FROM   #tmpyear
                                      WHERE  iteration = 2) THEN
>>>>>>> f661d13f88... re #3711 changes For Client Sick time Rule to CapspayDb Folder
||||||| parent of effb16187e... re #3711 changes For Client Sick time Rule to CapspayDb Folder
                         OR (   ( sickRule.Is_Carry_On_Rehire = 1 )
                                AND DATEDIFF(
                                                DAY ,
                                                aggr.lastWorkedDate,
                                                GETDATE()
                                            ) > sickRule.Rehired_Days
                                AND aggr.prevIs_Eligible = 1
                            ) THEN -- Rehire days

                        0
                    ELSE 1
               END AS isEligible ,
               0 AS partialHours ,
               CASE WHEN (   sickRule.Is_Carry_On_Rehire = 1
                             AND DATEDIFF(
                                             DAY ,
                                             aggr.prevWorkedDate,
                                             ISNULL(
                                                       rgp.first_start_date ,
                                                       aggr.lastWorkedDate
                                                   )
                                         ) > sickRule.Rehired_Days
                         ) THEN 1
                    ELSE 0
               END AS isRehire
        INTO   #tmp_final_data
        FROM   #tmp_aagrt aggr
               JOIN CapsPay.Sick_Time_Accrual_Rule rle ON rle.Rule_Id = aggr.Rule_Id
                                                          AND rle.Is_Deleted = 0 AND rle.Is_Deleted=0 AND rle.Is_Active=1
               LEFT JOIN #tmp_for_rehiregapcheck rgp ON aggr.eorEmployeeId = rgp.Eor_Employee_Id
                                                        AND rgp.Client_Id = aggr.clientId
														AND aggr.Rule_Id=rgp.Rule_Id
          INNER JOIN #tmp_sick_time_details sickRule ON sickRule.clientid = aggr.clientid
                                                        AND sickRule.eoremployeeid = aggr.eoremployeeid
                                                        AND sickRule.workstate = aggr.workstate
                                                        AND sickRule.city = aggr.city
               LEFT JOIN (   SELECT DISTINCT sp.Client_Id ,
                                    sp.Eor_Employee_Id ,
                                    sp.rule_id ,
                                    sp.Total_Sick_Time_Availble ,
                                    sp.Total_Sick_Time_Taken ,
                                    sp.prev_year_sick_time_available ,
                                    sr.Max_Accrual_Per_Year
                             FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data sp
                                    JOIN (   SELECT   sph.Client_Id ,
                                                      sph.Eor_Employee_Id ,
                                                      sph.rule_id ,
                                                      MAX(sph.Processeed_History_Id) AS Processeed_History_Id
                                             FROM     CapsPay.Sick_Time_Accrual_Processed_History_Data sph
                                             WHERE    YEAR(sph.Last_Worked_Date) = (   SELECT CASE WHEN iteration = 1
                                                                                                        AND prev_data = 1 THEN
                                                                                                       preyear
                                                                                                   ELSE
                                                                                                       curyear
                                                                                              END
                                                                                       FROM   #tmpyear
                                                                                   )
                                             GROUP BY sph.Client_Id ,
                                                      sph.Eor_Employee_Id ,
                                                      sph.rule_id
                                         ) AS a ON a.Processeed_History_Id = sp.Processeed_History_Id
                                    JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.Rule_Id = sp.rule_id AND sr.Is_Deleted=0 AND sr.Is_Active=1
                         ) AS maxreachedemp ON maxreachedemp.Client_Id = aggr.clientId
                                               AND maxreachedemp.Eor_Employee_Id = aggr.eorEmployeeId
                                               AND maxreachedemp.rule_id = aggr.Rule_Id;

        -- Update Existing Processed Data
        UPDATE procData
        SET    Total_Worked_Hours = IIF(calcData.isRehire = 1 ,
                                        calcData.totalworkedhours,
                                        procData.Total_Worked_Hours
                                        + calcData.totalworkedhours) ,
               Total_Sick_Time_Availble = IIF(calcData.isRehire=0, procData.Total_Sick_Time_Availble+calcData.totalsicktimeavailable,calcData.totalsicktimeavailable) ,
               Total_Sick_Time_Taken = IIF(calcData.isRehire=0, procData.Total_Sick_Time_Taken+calcData.totalsicktimetaken ,calcData.totalsicktimetaken),
               Last_Worked_Date = calcData.lastWorkedDate ,
               Last_Paid_Date = calcData.lastPaidDate ,
               Num_Worked_Days = calcData.employeeworkdays ,
               Last_Run_Date = GETDATE() ,
               Is_Eligible = calcData.isEligible ,
               --partial_hours = calcData.partialHours ,
               partial_hours = 0 ,
               rule_id = calcData.rule_id ,
               processed_week_number = @V_Week_number ,
               tmp_id = 1
        FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
               JOIN #tmp_final_data calcData ON procData.Employee_Accrual_Id = calcData.employeeaccrualid
                                                AND calcData.employeeaccrualid IS NOT NULL
        WHERE  procData.is_deleted = 0
               AND YEAR(calcData.lastWorkedDate) = (   SELECT CASE WHEN iteration = 1
                                                                        AND prev_data = 1 THEN
                                                                       preyear
                                                                   ELSE
                                                                       curyear
                                                              END
                                                       FROM   #tmpyear
                                                   )
               AND NOT EXISTS (   SELECT 1
                                  FROM   #tmpyear
                                  WHERE  iteration = 1
                                         AND prev_data = 1
                              );
        SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;

        UPDATE procData
        SET    Last_Worked_Date = calcData.lastWorkedDate ,
               Last_Paid_Date = calcData.lastPaidDate ,
               Last_Run_Date = GETDATE() ,
               procData.prev_year_sick_time_available = ( procData.prev_year_sick_time_available
                                                          + calcData.totalsicktimeavailable
                                                        )
                                                        - calcData.totalsicktimetaken ,
                          /*+ ISNULL(
                                                                             (( calcData.partialHours
                                                                                * CONVERT(
                                                                                             DECIMAL(18, 6) ,
                                                                                             sr.Accrual_Rate
                                                                                         )
                                                                              )
                                                                              / CONVERT(
                                                                                           DECIMAL(18, 6) ,
                                                                                           sr.Accrual_Min_Hours
                                                                                       )
                                                                             ) ,
                                                                             0
                                                                         )*/
               tmp_id = 1 /*,
               procData.partial_hours = 0*/
        FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
               JOIN #tmp_final_data calcData ON procData.Employee_Accrual_Id = calcData.employeeaccrualid
                                                AND calcData.employeeaccrualid IS NOT NULL
               LEFT JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.Rule_Id = calcData.rule_id AND sr.Is_Deleted=0 AND sr.Is_Active=1
        WHERE  procData.is_deleted = 0
               AND YEAR(calcData.lastWorkedDate) = (   SELECT CASE WHEN iteration = 1
                                                                        AND prev_data = 1 THEN
                                                                       preyear
                                                                   ELSE
                                                                       curyear
                                                              END
                                                       FROM   #tmpyear
                                                   )
               AND EXISTS (   SELECT 1
                              FROM   #tmpyear
                              WHERE  iteration = 1
                                     AND prev_data = 1
                          );

        SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;
||||||| parent of 5a82e4faf2... re #3714 Changes for Client Employee sick time
		UPDATE pws SET pws.firstWorkedDate=fempwd.Work_Start_Date
		FROM #first_work_date_empwd fempwd
		JOIN #tmp_sick_data pws ON fempwd.client_id=pws.clientid AND fempwd.eor_employee_id=pws.eoremployeeid AND fempwd.Work_State=pws.workstate AND fempwd.city=pws.city
		WHERE pws.firstWorkedDate!=fempwd.Work_Start_Date
=======
      UPDATE Pws
      SET    pws.firstworkeddate = fempwd.work_start_date
      FROM   #first_work_date_empwd fempwd
             JOIN #tmp_sick_data pws ON fempwd.client_id = pws.clientid
                                        AND fempwd.eor_employee_id = pws.eoremployeeid
                                        AND fempwd.work_state = pws.workstate
                                        AND fempwd.city = pws.city
      WHERE  Pws.firstworkeddate != fempwd.work_start_date
>>>>>>> 5a82e4faf2... re #3714 Changes for Client Employee sick time

<<<<<<< HEAD
        -- Load new Processed data
        INSERT INTO CapsPay.Sick_Time_Accrual_Processed_Data (   Client_Id ,
                                                                 Eor_Employee_Id ,
                                                                 Work_State ,
                                                                 City ,
                                                                 Total_Worked_Hours ,
                                                                 Total_Sick_Time_Availble ,
                                                                 Total_Sick_Time_Taken ,
                                                                 Last_Worked_Date ,
                                                                 Last_Paid_Date ,
                                                                 Rehire_Date ,
                                                                 Last_Run_Date ,
                                                                 Num_Worked_Days ,
                                                                 Is_Eligible ,
                                                                 prev_year_sick_time_available ,
                                                                 partial_hours ,
                                                                 rule_id ,
                                                                 processed_week_number ,
                                                                 tmp_id
                                                             )
                    SELECT sickRule.clientId ,
                           sickRule.eorEmployeeId ,
                           sickRule.workState ,
                           sickRule.City ,
                           CASE WHEN EXISTS (   SELECT 1
                                                FROM   #tmpyear
                                                WHERE  iteration = 1
                                                       AND prev_data = 1
                                            ) THEN 0
                                ELSE totalworkedhours
                           END AS totalworkedhours ,
                           CASE WHEN EXISTS (   SELECT 1
                                                FROM   #tmpyear
                                                WHERE  iteration = 1
                                                       AND prev_data = 1
                                            ) THEN 0
                                ELSE totalsicktimeavailable
                           END AS totalsicktimeavailable ,
                           CASE WHEN EXISTS (   SELECT 1
                                                FROM   #tmpyear
                                                WHERE  iteration = 1
                                                       AND prev_data = 1
                                            ) THEN 0
                                ELSE totalsicktimetaken
                           END AS totalsicktimetaken ,
                           sickRule.lastWorkedDate ,
                           sickRule.lastPaidDate ,
                           NULL ,
                           GETDATE() ,
                           employeeworkdays ,
                           isEligible ,
                           CASE WHEN EXISTS (   SELECT 1
                                                FROM   #tmpyear
                                                WHERE  iteration = 1
                                                       AND prev_data = 1
                                            ) THEN
                                    ISNULL(prevyearsicktimeavailable, 0)
                                    + ISNULL(totalsicktimeavailable, 0)
                                    + ISNULL(
                                                (( sickRule.partialHours
                                                   * sr.Accrual_Rate
                                                 )
                                                 / sr.Accrual_Min_Hours
                                                ) ,
                                                0
                                            )
                                ELSE prevyearsicktimeavailable
                           END AS prevyearsicktimeavailable ,
                           /*CASE WHEN EXISTS (   SELECT 1
                                                FROM   #tmpyear
                                                WHERE  iteration = 1
                                                       AND prev_data = 1
                                            ) THEN 0
                                ELSE partialHours
                           END ,*/
                           0 AS partialHours ,
                           sickRule.Rule_Id ,
                           @V_Week_number ,
=======
                         AND aggr.previs_eligible = 0)
                         OR ((sickRule.is_carry_on_rehire = 1)
                             AND DATEDIFF(DAY, aggr.lastworkeddate, GETDATE()) > sickRule.rehired_days
                             AND aggr.previs_eligible = 1) THEN -- Rehire days
                     0
                   ELSE
                     1
                 END AS isEligible,
                 0 AS partialHours,
                 CASE
                   WHEN (sickRule.is_carry_on_rehire = 1
                         AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > sickRule.rehired_days) THEN
                     1
                   ELSE
                     0
                 END AS isRehire
      INTO       #tmp_final_data
      FROM       #tmp_aagrt aggr
      JOIN       CapsPay.Sick_Time_Accrual_Rule rle ON rle.rule_id = aggr.rule_id
                                                       AND rle.is_deleted = 0
                                                       AND rle.is_deleted = 0
                                                       AND rle.is_active = 1
      LEFT JOIN  #tmp_for_rehiregapcheck rgp ON aggr.eoremployeeid = rgp.eor_employee_id
                                                AND rgp.client_id = aggr.clientid
                                                AND aggr.rule_id = rgp.rule_id
      INNER JOIN #tmp_sick_time_details sickRule ON sickRule.clientid = aggr.clientid
                                                    AND sickRule.eoremployeeid = aggr.eoremployeeid
                                                    AND sickRule.workstate = aggr.workstate
                                                    AND sickRule.city = aggr.city
      LEFT JOIN  (SELECT DISTINCT
                         sp.client_id,
                         sp.eor_employee_id,
                         sp.rule_id,
                         sp.total_sick_time_availble,
                         sp.total_sick_time_taken,
                         sp.prev_year_sick_time_available,
                         sr.max_accrual_per_year
                  FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data sp
                  JOIN   (SELECT sph.client_id,
                                 sph.eor_employee_id,
                                 sph.rule_id,
                                 MAX(sph.processeed_history_id) AS Processeed_History_Id
                          FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data sph
                          WHERE  YEAR(sph.last_worked_date) = (SELECT CASE
                                                                        WHEN iteration = 1
                                                                             AND prev_data = 1 THEN
                                                                          preyear
                                                                        ELSE
                                                                          curyear
                                                                      END
                                                               FROM   #tmpyear)
                          GROUP  BY
                           sph.client_id,
                           sph.eor_employee_id,
                           sph.rule_id) AS a ON a.processeed_history_id = sp.processeed_history_id
                  JOIN   CapsPay.Sick_Time_Accrual_Rule sr ON sr.rule_id = sp.rule_id
                                                              AND sr.is_deleted = 0
                                                              AND sr.is_active = 1) AS maxreachedemp ON maxreachedemp.client_id = aggr.clientid
                                                                                                        AND maxreachedemp.eor_employee_id = aggr.eoremployeeid
                                                                                                        AND maxreachedemp.rule_id = aggr.rule_id;
||||||| parent of 5a82e4faf2... re #3714 Changes for Client Employee sick time
      IF OBJECT_ID('tempdb..#tmp_emp_weekly_work_details') IS NOT NULL
        TRUNCATE TABLE #tmp_emp_weekly_work_details;
=======
      IF OBJECT_ID('tempdb.#tmp_emp_weekly_work_details') IS NOT NULL
        TRUNCATE TABLE #tmp_emp_weekly_work_details;
>>>>>>> 5a82e4faf2... re #3714 Changes for Client Employee sick time

<<<<<<< HEAD
      -- Update Existing Processed Data
      UPDATE procData
      SET    Total_Worked_Hours = IIF(calcData.isrehire = 1, calcData.totalworkedhours, procData.total_worked_hours
                                                                                        + calcData.totalworkedhours),
             Total_Sick_Time_Availble = IIF(calcData.isrehire = 0, procData.total_sick_time_availble
                                                                   + calcData.totalsicktimeavailable, calcData.totalsicktimeavailable),
             Total_Sick_Time_Taken = IIF(calcData.isrehire = 0, procData.total_sick_time_taken
                                                                + calcData.totalsicktimetaken, calcData.totalsicktimetaken),
             Last_Worked_Date = calcData.lastworkeddate,
             Last_Paid_Date = calcData.lastpaiddate,
             Num_Worked_Days = calcData.employeeworkdays,
             Last_Run_Date = GETDATE(),
             Is_Eligible = calcData.iseligible,
             --partial_hours = calcData.partialHours ,
             partial_hours = 0,
             rule_id = calcData.rule_id,
             processed_week_number = @V_Week_number,
             tmp_id = 1
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_final_data calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
                                              AND calcData.employeeaccrualid IS NOT NULL
      WHERE  procData.is_deleted = 0
             AND YEAR(calcData.lastworkeddate) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
                                                             preyear
                                                           ELSE
                                                             curyear
                                                         END
                                                  FROM   #tmpyear)
             AND NOT EXISTS (SELECT 1
                             FROM   #tmpyear
                             WHERE  iteration = 1
                                    AND prev_data = 1);
||||||| parent of 5a82e4faf2... re #3714 Changes for Client Employee sick time
      SELECT t1.clientid,
             t1.eoremployeeid,
             t1.workstate,
             t1.city,
             CONVERT(DECIMAL(18, 6), t2.workedhours) AS workedHours,
             CONVERT(DECIMAL(18, 6), t2.emptotalworkedhrs) AS empTotalWorkedHrs,
             CONVERT(DECIMAL(18, 6), t2.sicktimeappliedhours) AS sickTimeAppliedHours,
             t1.lastworkeddate,
             t2.firstworkeddate,
             t1.lastpaiddate,
             t1.hiredate,
             t1.rehiredate,
             t1.clientemployeecount,
             t2.employeeworkdays,
             t1.employeeaccrualid,
             t1.previousworkeddate,
             CONVERT(DECIMAL(18, 6), t2.totalworkedhours) AS totalWorkedHours,
             CONVERT(DECIMAL(18, 6), t2.totalsicktimeavailable) AS totalSickTimeAvailable,
             CONVERT(DECIMAL(18, 6), t2.totalsicktimetaken) AS totalSickTimeTaken,
             CONVERT(DECIMAL(18, 6), t2.prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
             CONVERT(DECIMAL(18, 6), t1.partialhours) AS partialHours,
             t1.clientmax_accrual_per_year,
             t1.processed_week_number,
             t2.currentworkdays,
             t1.rownumber
      INTO   #tmp_emp_weekly_work_details
      FROM   #tmp_int_data t1
      JOIN   #tmp_sick_data t2 ON t2.rownumber = t1.rownumber
                                  AND t2.eoremployeeid = t1.eoremployeeid
                                  AND t2.clientid = t1.clientid
                                  AND t2.workstate = t1.workstate
                                  AND t2.city = t1.city;
=======
      SELECT t1.clientid,
             t1.eoremployeeid,
             t1.workstate,
             t1.city,
             CONVERT(DECIMAL(18, 6), t2.workedhours) AS workedHours,
             CONVERT(DECIMAL(18, 6), t2.emptotalworkedhrs) AS empTotalWorkedHrs,
             CONVERT(DECIMAL(18, 6), t2.sicktimeappliedhours) AS sickTimeAppliedHours,
             t1.lastworkeddate,
             t2.firstworkeddate,
             t1.lastpaiddate,
             t1.hiredate,
             t1.rehiredate,
             t1.clientemployeecount,
             t2.employeeworkdays,
             t1.employeeaccrualid,
             t1.previousworkeddate,
             CONVERT(DECIMAL(18, 6), t2.totalworkedhours) AS totalWorkedHours,
             CONVERT(DECIMAL(18, 6), t2.totalsicktimeavailable) AS totalSickTimeAvailable,
             CONVERT(DECIMAL(18, 6), t2.totalsicktimetaken) AS totalSickTimeTaken,
             CONVERT(DECIMAL(18, 6), t2.prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
             CONVERT(DECIMAL(18, 6), t1.partialhours) AS partialHours,
             t1.processed_week_number,
             t2.currentworkdays,
             t1.rownumber
      INTO   #tmp_emp_weekly_work_details
      FROM   #tmp_int_data t1
      JOIN   #tmp_sick_data t2 ON t2.rownumber = t1.rownumber
                                  AND t2.eoremployeeid = t1.eoremployeeid
                                  AND t2.clientid = t1.clientid
                                  AND t2.workstate = t1.workstate
                                  AND t2.city = t1.city;
>>>>>>> 5a82e4faf2... re #3714 Changes for Client Employee sick time

      SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;

<<<<<<< HEAD
      UPDATE procData
      SET    Last_Worked_Date = calcData.lastworkeddate,
             Last_Paid_Date = calcData.lastpaiddate,
             Last_Run_Date = GETDATE(),
             procData.prev_year_sick_time_available = (procData.prev_year_sick_time_available
                                                       + calcData.totalsicktimeavailable) - calcData.totalsicktimetaken,
             /*+ ISNULL(
                                                                (( calcData.partialHours
                                                                   * CONVERT(
                                                                                DECIMAL(18, 6) ,
                                                                                sr.Accrual_Rate
                                                                            )
                                                                 )
                                                                 / CONVERT(
                                                                              DECIMAL(18, 6) ,
                                                                              sr.Accrual_Min_Hours
                                                                          )
                                                                ) ,
                                                                0
                                                            )*/
             tmp_id = 1 /*,
                                                                                                           procData.partial_hours = 0*/
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_final_data calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
                                              AND calcData.employeeaccrualid IS NOT NULL
             LEFT JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.rule_id = calcData.rule_id
                                                            AND sr.is_deleted = 0
                                                            AND sr.is_active = 1
      WHERE  procData.is_deleted = 0
             AND YEAR(calcData.lastworkeddate) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
                                                             preyear
                                                           ELSE
                                                             curyear
                                                         END
                                                  FROM   #tmpyear)
             AND EXISTS (SELECT 1
                         FROM   #tmpyear
                         WHERE  iteration = 1
                                AND prev_data = 1);
||||||| parent of 5a82e4faf2... re #3714 Changes for Client Employee sick time
      IF OBJECT_ID('tempdb..#tmp_sick_time_details') IS NOT NULL
        DROP TABLE #tmp_sick_time_details;
=======
      IF OBJECT_ID('tempdb.#tmp_sick_time_details') IS NOT NULL
        DROP TABLE #tmp_sick_time_details;
>>>>>>> 5a82e4faf2... re #3714 Changes for Client Employee sick time

<<<<<<< HEAD
      SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;
||||||| parent of 5a82e4faf2... re #3714 Changes for Client Employee sick time
      SELECT /*CONVERT(DECIMAL(18,6),empDetail.totalWorkedHours) +*/ CONVERT(DECIMAL(18, 6), empDetail.workedhours) AS workedhours,
                                                                     CONVERT(DECIMAL(18, 6), empDetail.partialhours) AS partialHours,
                                                                     sick.accrual_rate,
                                                                     sick.accrual_min_hours,
                                                                     CONVERT(DECIMAL(18, 6), empDetail.totalsicktimeavailable) AS totalSickTimeAvailable,
                                                                     CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
                                                                     empDetail.clientmax_accrual_per_year,
                                                                     ISNULL(warncap.max_accrual_per_year,sick.max_accrual_per_year) AS max_accrual_per_year,
                                                                     sick.rule_id,
                                                                     empDetail.eoremployeeid,
                                                                     empDetail.clientid,
                                                                     empDetail.workstate,
                                                                     sick.city,
                                                                     CONVERT(DECIMAL(18, 6), empDetail.emptotalworkedhrs) AS empTotalWorkedHrs,
                                                                     empDetail.currentworkdays AS currentWorkDays
      INTO   #tmp_sick_time_details
      FROM   #tmp_sick_accrual_rule sick
      JOIN   #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
	  LEFT JOIN #tmp_client_cap warncap ON empDetail.clientId=warncap.client_id AND empDetail.workState=warncap.work_state AND empDetail.city=warncap.city
      WHERE  empDetail.workstate = sick.state
             AND empDetail.city = sick.city
             AND sick.is_deleted = 0
             AND sick.is_active = 1
             AND sick.effective_date <= GETDATE();
=======
      SELECT DISTINCT /*CONVERT(DECIMAL(18,6),empDetail.totalWorkedHours) +*/
             CONVERT(DECIMAL(18, 6), empDetail.workedhours) AS workedhours,
             CONVERT(DECIMAL(18, 6), empDetail.partialhours) AS partialHours,
             sick.accrual_rate,
             sick.accrual_min_hours,
             CONVERT(DECIMAL(18, 6), empDetail.totalsicktimeavailable) AS totalSickTimeAvailable,
             CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
             sick.max_accrual_per_year AS max_accrual_per_year,
             sick.rule_id,
             empDetail.eoremployeeid,
             empDetail.clientid,
             empDetail.workstate,
             sick.city,
             CONVERT(DECIMAL(18, 6), empDetail.emptotalworkedhrs) AS empTotalWorkedHrs,
             empDetail.currentworkdays AS currentWorkDays,
             sick.client_sick_time_rule_id,
             ISNULL(client_employee_sick_time_accrual_id, 0) AS client_employee_sick_time_accrual_id
      INTO   #tmp_sick_rls
      FROM   #tmp_sick_accrual_rule sick
      JOIN   #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
      WHERE  empDetail.workstate = sick.state
             AND empDetail.city = sick.city
             AND sick.is_deleted = 0
             AND sick.is_active = 1
             AND sick.effective_date <= GETDATE()
             AND (IIF(empDetail.eoremployeeid = sick.eoremployeeid
                      AND empDetail.clientid = sick.clientid
                      AND sick.client_employee_sick_time_accrual_id IS NOT NULL, 1, IIF(empDetail.clientid = sick.clientid
                                                                                        AND sick.client_sick_time_rule_id IS NOT NULL, 1, IIF(sick.eoremployeeid IS NULL
                                                                                                                                              AND sick.clientid IS NULL, 1, 0)))) = 1
             AND ((empDetail.eoremployeeid = sick.eoremployeeid
                   AND empDetail.clientid = sick.clientid
                   AND sick.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
                   OR (empDetail.clientid = sick.clientid
                       AND sick.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
                   OR (sick.eoremployeeid IS NULL
                       AND sick.clientid IS NULL));

      SELECT DISTINCT /*CONVERT(DECIMAL(18,6),empDetail.totalWorkedHours) +*/
             sick.workedhours,
             sick.partialhours,
             sick.accrual_rate,
             sick.accrual_min_hours,
             sick.totalsicktimeavailable,
             sick.prevyearsicktimeavailable,
             sick.max_accrual_per_year AS max_accrual_per_year,
             sick.rule_id,
             sick.eoremployeeid,
             sick.clientid,
             sick.workstate,
             sick.city,
             sick.emptotalworkedhrs,
             sick.currentworkdays,
             sick.client_sick_time_rule_id,
             sick.client_employee_sick_time_accrual_id,
             ROW_NUMBER()
               OVER (
                 ORDER BY sick.client_employee_sick_time_accrual_id DESC) AS row_num
      INTO   #tmp_sick_time_details
      FROM   #tmp_sick_rls sick

      DELETE FROM #tmp_sick_time_details
      WHERE  row_num IN (SELECT     a.row_num
                         FROM       #tmp_sick_time_details a
                         INNER JOIN (SELECT MIN(row_num) AS row_num,
                                            eoremployeeid,
                                            clientid,
                                            rule_id
                                     FROM   #tmp_sick_time_details
                                     GROUP  BY
                                      eoremployeeid,
                                      clientid,
                                      rule_id
                                     HAVING
                                      COUNT(rule_id) > 1) b ON a.row_num > b.row_num
                                                               AND a.rule_id = b.rule_id
                                                               AND a.clientid = b.clientid
                                                               AND b.eoremployeeid = a.eoremployeeid)
>>>>>>> 5a82e4faf2... re #3714 Changes for Client Employee sick time

<<<<<<< HEAD
      -- Load new Processed data
||||||| parent of 7bdd599a7c... re #3714 #3711 Reverted Changes
      SELECT     aggr.employeeaccrualid,
                 aggr.eoremployeeid,
                 aggr.clientid,
                 aggr.rule_id,
                 aggr.workstate,
                 aggr.city,
                 CASE
                   WHEN (sickRule.is_carry_on_rehire = 1
                         AND DATEDIFF(DAY, aggr.prevworkeddate, aggr.lastworkeddate) > sickRule.rehired_days) THEN
                     CAST(aggr.emptotalworkedhrs AS DECIMAL(10, 2))
                   ELSE
                     aggr.totalworkedhours
                 END AS totalworkedhours,
                 CONVERT(DECIMAL(18, 6), CASE
                                           WHEN (sickRule.is_carry_on_rehire = 1
                                                 AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, lastworkeddate)) > sickRule.rehired_days) THEN
                                             IIF(aggr.calculated_sick_time > aggr.max_accrual_per_year
                                                 AND aggr.max_accrual_per_year > 0, aggr.max_accrual_per_year, aggr.calculated_sick_time)
                                           WHEN aggr.max_accrual_per_year > 0
                                                AND (maxreachedemp.total_sick_time_availble
                                                     + IIF( maxreachedemp.prev_year_sick_time_available < 0, 0, maxreachedemp.prev_year_sick_time_available) >= aggr.max_accrual_per_year) THEN
                                             0
                                           ELSE
                                             CASE
                                               WHEN aggr.max_accrual_per_year > 0
                                                    AND (aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year) THEN
                                                 0
                                               WHEN sickRule.front_load_hours > 0
                                                    AND sickRule.front_load_hours < aggr.max_accrual_per_year THEN
                                                 IIF(aggr.prevyearsicktimeavailable > 0, (sickRule.front_load_hours - aggr.prevyearsicktimeavailable), sickRule.front_load_hours)
                                               WHEN aggr.max_accrual_per_year > 0
                                                    AND IIF(sickRule.front_load_hours > 0, sickRule.front_load_hours, aggr.calculated_sick_time)
                                                        + aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
                                                 IIF(aggr.max_accrual_per_year > aggr.prevyearsicktimeavailable, IIF(aggr.prevyearsicktimeavailable < 0, aggr.max_accrual_per_year,
                                                                                                                 aggr.max_accrual_per_year - aggr.prevyearsicktimeavailable),
                                                 0)
                                               ELSE
                                                 IIF(sickRule.front_load_hours > 0, sickRule.front_load_hours, aggr.calculated_sick_time)
                                             END
                                         END) AS totalsicktimeavailable,
                 /* CONVERT(DECIMAL(18, 6), CASE
                                            WHEN CASE WHEN (sickRule.is_carry_on_rehire = 1 AND rgp.dg > sickRule.rehired_days) THEN 0 ELSE maxreachedemp.total_sick_time_availble END + IIF( CASE WHEN
                                                 (sickRule.is_carry_on_rehire = 1 AND
                                                 rgp.dg >
                                                 sickRule.rehired_days) THEN 0 ELSE maxreachedemp.prev_year_sick_time_available END < 0, 0, CASE WHEN (sickRule.is_carry_on_rehire = 1 AND rgp.dg >
                                                 sickRule.rehired_days)
                                                 THEN 0 ELSE
                                                 maxreachedemp.prev_year_sick_time_available END) >= maxreachedemp.max_accrual_per_year THEN
                                              0
                                            ELSE
                                              CASE
                                                WHEN aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
                                                  0
                                                WHEN sickRule.front_load_hours > 0
                                                     AND sickRule.front_load_hours < aggr.max_accrual_per_year THEN
                                                  IIF(aggr.prevyearsicktimeavailable > 0, (sickRule.front_load_hours - aggr.prevyearsicktimeavailable), sickRule.front_load_hours)
                                                WHEN IIF(sickRule.front_load_hours > 0, sickRule.front_load_hours, aggr.calculated_sick_time)
                                                     + aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
                                                  IIF(aggr.max_accrual_per_year > aggr.prevyearsicktimeavailable, IIF(aggr.prevyearsicktimeavailable < 0, aggr.max_accrual_per_year,
                                                                                                                  aggr.max_accrual_per_year - aggr.prevyearsicktimeavailable),
                                                  0)
                                                ELSE
                                                  IIF(sickRule.front_load_hours > 0, sickRule.front_load_hours, aggr.calculated_sick_time)
                                              END
                                          END) AS totalsicktimeavailable,*/
                 CASE
                   WHEN (sickRule.is_carry_on_rehire = 1
                         AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > sickRule.rehired_days) THEN
                     aggr.currentworkdays
                   ELSE
                     aggr.employeeworkdays
                 END AS employeeworkdays,
                 aggr.lastworkeddate,
                 aggr.lastpaiddate,
                 CONVERT(DECIMAL(18, 6), CASE
                                           WHEN (sickRule.is_carry_on_rehire = 1
                                                 AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > sickRule.rehired_days) THEN
                                             currentsicktimetaken
                                           ELSE
                                             totalsicktimetaken
                                         END) AS totalsicktimetaken,
                 sickRule.max_accrual_per_year,
                 currenttotal,
                 CONVERT(DECIMAL(18, 6), CASE
                                           WHEN (sickRule.is_carry_on_rehire = 1
                                                 AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > sickRule.rehired_days) THEN
                                             0
                                           ELSE
                                             aggr.prevyearsicktimeavailable
                                         END) AS prevyearsicktimeavailable,
                 CASE
                   WHEN ISNULL(sickRule.front_load_hours, 0) > 0 THEN -- Front Load hours
                     1
                   WHEN ((sickRule.employee_min_work_hours > 0
                          AND aggr.totalworkedhours + aggr.prevhours < sickRule.employee_min_work_hours) -- min work hours
                          OR (sickRule.employee_min_work_days > 0
                              AND aggr.employeeworkdays < sickRule.employee_min_work_days) -- min work Days
                          OR (sickRule.wait_period_days > 0
                              AND DATEDIFF(DAY, aggr.firstworkeddate, GETDATE()) < sickRule.wait_period_days)--Wait period
                        )
                         OR ((sickRule.is_carry_on_rehire = 1)
                             AND rgp.dg > sickRule.rehired_days) THEN -- Rehire days
                     0
                   ELSE
                     1
                 END AS isEligible,
                 0 AS partialHours,
                 CASE
                   WHEN (sickRule.is_carry_on_rehire = 1
                         AND rgp.dg > sickRule.rehired_days) THEN
                     1
                   ELSE
                     0
                 END AS isRehire
      INTO       #tmp_final_data
      FROM       #tmp_aagrt aggr
      JOIN       CapsPay.Sick_Time_Accrual_Rule rle ON rle.rule_id = aggr.rule_id
                                                       AND rle.is_deleted = 0
                                                       AND rle.is_deleted = 0
                                                       AND rle.is_active = 1
      LEFT JOIN  #tmp_for_rehiregapcheck rgp ON aggr.eoremployeeid = rgp.eor_employee_id
                                                AND rgp.client_id = aggr.clientid
                                                AND aggr.rule_id = rgp.rule_id
      INNER JOIN #tmp_sick_time_details sickRule ON sickRule.clientid = aggr.clientid
                                                    AND sickRule.eoremployeeid = aggr.eoremployeeid
                                                    AND sickRule.workstate = aggr.workstate
                                                    AND sickRule.city = aggr.city
      LEFT JOIN  (SELECT DISTINCT
                         sp.client_id,
                         sp.eor_employee_id,
                         sp.rule_id,
                         sp.total_sick_time_availble,
                         sp.total_sick_time_taken,
                         sp.prev_year_sick_time_available,
                         sr.max_accrual_per_year
                  FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data sp
                  JOIN   (SELECT sph.client_id,
                                 sph.eor_employee_id,
                                 sph.rule_id,
                                 MAX(sph.processeed_history_id) AS Processeed_History_Id
                          FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data sph
                          WHERE  YEAR(sph.last_worked_date) = (SELECT CASE
                                                                        WHEN iteration = 1
                                                                             AND prev_data = 1 THEN
                                                                          preyear
                                                                        ELSE
                                                                          curyear
                                                                      END
                                                               FROM   #tmpyear)
                          GROUP  BY
                           sph.client_id,
                           sph.eor_employee_id,
                           sph.rule_id) AS a ON a.processeed_history_id = sp.processeed_history_id
                  JOIN   CapsPay.Sick_Time_Accrual_Rule sr ON sr.rule_id = sp.rule_id
                                                              AND sr.is_deleted = 0
                                                              AND sr.is_active = 1) AS maxreachedemp ON maxreachedemp.client_id = aggr.clientid
                                                                                                        AND maxreachedemp.eor_employee_id = aggr.eoremployeeid
                                                                                                        AND maxreachedemp.rule_id = aggr.rule_id;
||||||| parent of 5a82e4faf2... re #3714 Changes for Client Employee sick time
      SELECT (CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) / CONVERT(DECIMAL(18, 6), IIF(MAX(ISNULL(warncap.accrual_min_hours,t1.accrual_min_hours)) = 0, 1, MAX(ISNULL(warncap.accrual_min_hours,t1.accrual_min_hours))))) * CONVERT(DECIMAL(18, 6), MAX(t1.accrual_rate))
             AS
             Calculated_Sick_Time,
             CONVERT(DECIMAL(18, 6), MAX(t1.totalsicktimeavailable))
             + CONVERT(DECIMAL(18, 6), MAX(t1.prevyearsicktimeavailable)) AS Current_Total,
             IIF(t1.clientmax_accrual_per_year > 0, t1.clientmax_accrual_per_year, t1.max_accrual_per_year) AS max_accrual_per_year,
             t1.rule_id,
             t1.eoremployeeid,
             CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) AS workedhours,
             t1.clientid,
             t1.workstate,
             t1.city,
             CONVERT(DECIMAL(18, 6), SUM(t1.emptotalworkedhrs)) AS empTotalWorkedHrs,
             MAX(t1.currentworkdays) AS currentWorkDays
      INTO   #tmp_variables
      FROM   #tmp_sick_time_details t1
	  LEFT JOIN #tmp_client_cap warncap ON t1.workState=warncap.work_state AND t1.city=warncap.city AND t1.clientId=warncap.client_id
      GROUP  BY
        t1.eoremployeeid,
        t1.clientid,
        t1.clientmax_accrual_per_year,
        t1.rule_id,
        t1.max_accrual_per_year,
        t1.workstate,
        t1.city;
=======
      SELECT (CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) / CONVERT(DECIMAL(18, 6), IIF(MAX(t1.accrual_min_hours) = 0, 1, MAX(t1.accrual_min_hours)))) * CONVERT(DECIMAL(18, 6), MAX(t1.accrual_rate))
             AS
             Calculated_Sick_Time,
             CONVERT(DECIMAL(18, 6), MAX(t1.totalsicktimeavailable))
             + CONVERT(DECIMAL(18, 6), MAX(t1.prevyearsicktimeavailable)) AS Current_Total,
             t1.rule_id,
             t1.eoremployeeid,
             CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) AS workedhours,
             t1.clientid,
             t1.workstate,
             t1.city,
             CONVERT(DECIMAL(18, 6), SUM(t1.emptotalworkedhrs)) AS empTotalWorkedHrs,
             MAX(t1.currentworkdays) AS currentWorkDays
      INTO   #tmp_variables
      FROM   #tmp_sick_time_details t1
      GROUP  BY
        t1.eoremployeeid,
        t1.clientid,
        t1.rule_id,
        t1.max_accrual_per_year,
        t1.workstate,
        t1.city;
>>>>>>> 5a82e4faf2... re #3714 Changes for Client Employee sick time

<<<<<<< HEAD
      -- Update Existing Processed Data
      UPDATE procData
      SET    Total_Worked_Hours = IIF(calcData.isrehire = 1, calcData.totalworkedhours, procData.total_worked_hours
                                                                                        + calcData.totalworkedhours),
             prev_year_sick_time_available = IIF(calcData.isrehire = 0, procData.prev_year_sick_time_available, 0),
             Total_Sick_Time_Availble = IIF(calcData.isrehire = 0, IIF(calcData.max_accrual_per_year > 0
                                                                       AND calcData.max_accrual_per_year < (procData.total_sick_time_availble
                                                                                                            + calcData.totalsicktimeavailable), max_accrual_per_year, (procData.total_sick_time_availble
                                                                                                                                                                       +
                                        calcData.totalsicktimeavailable)),
                                        IIF(
                                                                   calcData.max_accrual_per_year > 0
                                                                   AND calcData.max_accrual_per_year < calcData.totalsicktimeavailable, max_accrual_per_year, calcData.totalsicktimeavailable)),
             Total_Sick_Time_Taken = IIF(calcData.isrehire = 0, procData.total_sick_time_taken
                                                                + calcData.totalsicktimetaken, calcData.totalsicktimetaken),
             Last_Worked_Date = calcData.lastworkeddate,
             Last_Paid_Date = calcData.lastpaiddate,
             Num_Worked_Days = calcData.employeeworkdays,
             Last_Run_Date = GETDATE(),
             Is_Eligible = calcData.iseligible,
             --partial_hours = calcData.partialHours ,
             partial_hours = 0,
             rule_id = calcData.rule_id,
             processed_week_number = @V_Week_number,
             tmp_id = 1
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_final_data calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
                                              AND calcData.employeeaccrualid IS NOT NULL
      WHERE  procData.is_deleted = 0
             AND YEAR(calcData.lastworkeddate) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
                                                             preyear
                                                           ELSE
                                                             curyear
                                                         END
                                                  FROM   #tmpyear)
             AND NOT EXISTS (SELECT 1
                             FROM   #tmpyear
                             WHERE  iteration = 1
                                    AND prev_data = 1);

      SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;

      UPDATE procData
      SET    Last_Worked_Date = calcData.lastworkeddate,
             Last_Paid_Date = calcData.lastpaiddate,
             Last_Run_Date = GETDATE(),
             procData.prev_year_sick_time_available = CASE
                                                        WHEN calcData.isrehire = 1 THEN
                                                          IIF (sr.is_balance_carry_over = 1
                                                               AND sr.balance_carry_over_cap > 0
                                                               AND (calcData.totalsicktimeavailable - calcData.totalsicktimetaken) >= sr.balance_carry_over_cap, sr.balance_carry_over_cap,
                                                          (calcData.totalsicktimeavailable - calcData.totalsicktimetaken))
                                                        ELSE
                                                          IIF (sr.is_balance_carry_over = 1
                                                               AND sr.balance_carry_over_cap > 0
                                                               AND ((procData.prev_year_sick_time_available
                                                                     + calcData.totalsicktimeavailable) - calcData.totalsicktimetaken) >= sr.balance_carry_over_cap, sr.balance_carry_over_cap,
                                                                 ((procData.prev_year_sick_time_available
                                                                   + calcData.totalsicktimeavailable) - calcData.totalsicktimetaken))
                                                      END,
             tmp_id = 1
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_final_data calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
                                              AND calcData.employeeaccrualid IS NOT NULL
             LEFT JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.rule_id = calcData.rule_id
      WHERE  procData.is_deleted = 0
             AND YEAR(calcData.lastworkeddate) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
                                                             preyear
                                                           ELSE
                                                             curyear
                                                         END
                                                  FROM   #tmpyear)
             AND EXISTS (SELECT 1
                         FROM   #tmpyear
                         WHERE  iteration = 1
                                AND prev_data = 1);
||||||| parent of 5a82e4faf2... re #3714 Changes for Client Employee sick time
      SELECT    DISTINCT
                sick.rule_id,
                sick.city,
                CONVERT(DECIMAL(18, 6), empDetail.totalsicktimeavailable)
                + CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS currentTotal,--Check for maximum accruals per year
                (
                /*CONVERT(DECIMAL(18, 6), empDetail.totalSickTimeTaken)+*/
                CONVERT(DECIMAL(18, 6), empDetail.sicktimeappliedhours)) AS totalSickTimeTaken,
                CONVERT(DECIMAL(18, 6), empDetail.workedhours) AS workedHours,
                empDetail.eoremployeeid,
                pData.employee_accrual_id AS employeeaccrualid,
                empDetail.lastworkeddate,
                empDetail.lastpaiddate,
                empDetail.employeeworkdays,
                empDetail.workstate,
                COALESCE(empdaysprevdate.Prev_Work_End_Date,pData.last_worked_date, empDetail.lastworkeddate) AS prevWorkedDate,
                CONVERT(INT, pData.is_eligible) AS prevIs_Eligible,
                CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
                empDetail.clientid,
                empDetail.firstworkeddate AS firstWorkedDate,
                CONVERT(DECIMAL(18, 6), empDetail.emptotalworkedhrs) AS empTotalWorkedHrs,
                CONVERT(DECIMAL(18, 6), prev.total_worked_hours) AS prevHours,
                CONVERT(DECIMAL(18, 6), empDetail.sicktimeappliedhours) AS currentSickTimeTaken,
				empDetail.rehireDate
      INTO      #tmp_sick_details
      FROM      #tmp_sick_accrual_rule sick
      JOIN      #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
      LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data pData ON pData.rule_id = sick.rule_id
                                                                  AND empDetail.eoremployeeid = pData.eor_employee_id
                                                                  AND empDetail.clientid = pData.client_id
                                                                  AND pData.is_deleted = 0
      LEFT JOIN #tmp_prev_hours prev ON prev.rule_id = sick.rule_id
                                        AND empDetail.eoremployeeid = prev.eor_employee_id
                                        AND empDetail.clientid = prev.client_id
	  LEFT JOIN #tmp_emp_min_prev_date empdaysprevdate ON empdaysprevdate.rule_id = sick.rule_id
                                        AND empdaysprevdate.eor_employee_id = empDetail.eorEmployeeId
                                        AND empdaysprevdate.client_id = empDetail.clientId
										AND empdaysprevdate.work_state=empDetail.workState
										AND empdaysprevdate.city=empDetail.city
      WHERE     (empDetail.workstate = sick.state
                 AND (empDetail.city = sick.city))
                AND sick.is_deleted = 0
                AND sick.is_active = 1
                AND sick.effective_date <= GETDATE();
=======
      SELECT    DISTINCT
                sick.rule_id,
                sick.city,
                CONVERT(DECIMAL(18, 6), empDetail.totalsicktimeavailable)
                + CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS currentTotal,--Check for maximum accruals per year
                (
                /*CONVERT(DECIMAL(18, 6), empDetail.totalSickTimeTaken)+*/
                CONVERT(DECIMAL(18, 6), empDetail.sicktimeappliedhours)) AS totalSickTimeTaken,
                CONVERT(DECIMAL(18, 6), empDetail.workedhours) AS workedHours,
                empDetail.eoremployeeid,
                pData.employee_accrual_id AS employeeaccrualid,
                empDetail.lastworkeddate,
                empDetail.lastpaiddate,
                empDetail.employeeworkdays,
                empDetail.workstate,
                COALESCE(empdaysprevdate.prev_work_end_date, pData.last_worked_date, empDetail.lastworkeddate) AS prevWorkedDate,
                CONVERT(INT, pData.is_eligible) AS prevIs_Eligible,
                CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
                empDetail.clientid,
                empDetail.firstworkeddate AS firstWorkedDate,
                CONVERT(DECIMAL(18, 6), empDetail.emptotalworkedhrs) AS empTotalWorkedHrs,
                CONVERT(DECIMAL(18, 6), prev.total_worked_hours) AS prevHours,
                CONVERT(DECIMAL(18, 6), empDetail.sicktimeappliedhours) AS currentSickTimeTaken,
                empDetail.rehiredate
      INTO      #tmp_sick_details
      FROM      #tmp_sick_accrual_rule sick
      JOIN      #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
      LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data pData ON pData.rule_id = sick.rule_id
                                                                  AND empDetail.eoremployeeid = pData.eor_employee_id
                                                                  AND empDetail.clientid = pData.client_id
                                                                  AND pData.is_deleted = 0
      LEFT JOIN #tmp_prev_hours prev ON prev.rule_id = sick.rule_id
                                        AND empDetail.eoremployeeid = prev.eor_employee_id
                                        AND empDetail.clientid = prev.client_id
      LEFT JOIN #tmp_emp_min_prev_date empdaysprevdate ON empdaysprevdate.rule_id = sick.rule_id
                                                          AND empdaysprevdate.eor_employee_id = empDetail.eoremployeeid
                                                          AND empdaysprevdate.client_id = empDetail.clientid
                                                          AND empdaysprevdate.work_state = empDetail.workstate
                                                          AND empdaysprevdate.city = empDetail.city
      WHERE     (empDetail.workstate = sick.state
                 AND (empDetail.city = sick.city))
                AND sick.is_deleted = 0
                AND sick.is_active = 1
                AND sick.effective_date <= GETDATE()
                AND (empDetail.clientid = sick.clientid
                      OR sick.clientid IS NULL)
                AND (empDetail.eoremployeeid = sick.eoremployeeid
                      OR (sick.eoremployeeid IS NULL));

      SELECT DISTINCT
             sick.eoremployeeid,
             sick.clientid,
             sick.rule_id,
             sick.workstate,
             sick.city,
             (sick.workedhours) AS totalWorkedHours,
             (tmp.calculated_sick_time) AS totalSickTimeAvailable,
             (sick.employeeworkdays) AS employeeWorkDays,
             (sick.lastworkeddate) AS lastWorkedDate,
             (sick.lastpaiddate) AS lastPaidDate,
             (sick.totalsicktimetaken) AS totalSickTimeTaken,
             (tmp.calculated_sick_time) AS Calculated_Sick_Time,
             (std.max_accrual_per_year) AS max_accrual_per_year,
             (tmp.current_total) AS currentTotal,
             (sick.employeeaccrualid) AS employeeaccrualid,
             (ISNULL(sick.prevyearsicktimeavailable, 0)) AS prevyearsicktimeavailable,
             (ISNULL(sick.previs_eligible, 0)) AS prevIs_Eligible,
             (sick.firstworkeddate) AS firstWorkedDate,
             (sick.prevworkeddate) AS prevWorkedDate,
             (sick.emptotalworkedhrs) AS empTotalWorkedHrs,
             (tmp.currentworkdays) AS currentWorkDays,
             (sick.currentsicktimetaken) AS currentSickTimeTaken,
             (sick.prevhours) AS prevHours,
             (sick.rehiredate) AS rehireDate
      INTO   #tmp_aggr_data
      FROM   #tmp_sick_details sick
      JOIN   #tmp_sick_time_details std ON std.clientid = sick.clientid
                                           AND std.eoremployeeid = sick.eoremployeeid
                                           AND std.workstate = sick.workstate
                                           AND std.city = sick.city
                                           AND sick.rule_id = std.rule_id
      JOIN   #tmp_variables tmp ON tmp.eoremployeeid = sick.eoremployeeid
                                   AND tmp.rule_id = sick.rule_id
                                   AND tmp.clientid = sick.clientid
      JOIN   #tmp_sick_accrual_rule rle ON rle.rule_id = sick.rule_id
                                           AND ((sick.eoremployeeid = rle.eoremployeeid
                                                 AND sick.clientid = rle.clientid
                                                 AND rle.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
                                                 OR (sick.clientid = rle.clientid
                                                     AND rle.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
                                                 OR (rle.eoremployeeid IS NULL
                                                     AND rle.clientid IS NULL))-- Standard sick rule
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
>>>>>>> 5a82e4faf2... re #3714 Changes for Client Employee sick time

      SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;
||||||| parent of f751487e55... 3714 updated changes
      SELECT sick.eoremployeeid,
             sick.clientid,
             sick.rule_id,
             sick.workstate,
             sick.city,
             SUM(sick.workedhours) AS totalWorkedHours,
             MAX(tmp.calculated_sick_time) AS totalSickTimeAvailable,
             SUM(sick.employeeworkdays) AS employeeWorkDays,
             MAX(sick.lastworkeddate) AS lastWorkedDate,
             MAX(sick.lastpaiddate) AS lastPaidDate,
             SUM(sick.totalsicktimetaken) AS totalSickTimeTaken,
             MAX(tmp.calculated_sick_time) AS Calculated_Sick_Time,
             MAX(tmp.max_accrual_per_year) AS max_accrual_per_year,
             MAX(tmp.current_total) AS currentTotal,
             MAX(sick.employeeaccrualid) AS employeeaccrualid,
             MAX(ISNULL(sick.prevyearsicktimeavailable, 0)) AS prevyearsicktimeavailable,
             MAX(ISNULL(sick.previs_eligible, 0)) AS prevIs_Eligible,
             MIN(sick.firstworkeddate) AS firstWorkedDate,
             MIN(sick.prevworkeddate) AS prevWorkedDate,
             SUM(sick.emptotalworkedhrs) AS empTotalWorkedHrs,
             MAX(tmp.currentworkdays) AS currentWorkDays,
             MAX(sick.currentsicktimetaken) AS currentSickTimeTaken,
             MAX(sick.prevhours) AS prevHours,
			 MAX(sick.rehireDate) AS rehireDate
      INTO   #tmp_aagrt
      FROM   #tmp_sick_details sick
      JOIN   #tmp_variables tmp ON tmp.eoremployeeid = sick.eoremployeeid
                                   AND tmp.rule_id = sick.rule_id
                                   AND tmp.clientid = sick.clientid
      GROUP  BY
        sick.eoremployeeid,
        sick.clientId,
        sick.rule_id,
        sick.workstate,
        sick.city;
=======
||||||| parent of 9475ee5ab4... re #3714 Fixed Issues

=======
>>>>>>> 9475ee5ab4... re #3714 Fixed Issues
||||||| parent of 11225d1a6b... re #3714 Changes for Accrual Rate
=======

>>>>>>> 11225d1a6b... re #3714 Changes for Accrual Rate
||||||| parent of 92c9a47a30... re #3714 Fixed Issues

=======
>>>>>>> 92c9a47a30... re #3714 Fixed Issues
      SELECT sick.eoremployeeid,
             sick.clientid,
             sick.rule_id,
             sick.workstate,
             sick.city,
             SUM(sick.totalworkedhours) AS totalWorkedHours,
             MAX(sick.totalsicktimeavailable) AS totalSickTimeAvailable,
             SUM(sick.employeeworkdays) AS employeeWorkDays,
             MAX(sick.lastworkeddate) AS lastWorkedDate,
             MAX(sick.lastpaiddate) AS lastPaidDate,
             SUM(sick.totalsicktimetaken) AS totalSickTimeTaken,
<<<<<<< HEAD
             MAX(tmp.calculated_sick_time) AS Calculated_Sick_Time,
             MAX(rle.max_accrual_per_year) AS max_accrual_per_year,
             MAX(tmp.current_total) AS currentTotal,
||||||| parent of 5a82e4faf2... re #3714 Changes for Client Employee sick time
             MAX(tmp.calculated_sick_time) AS Calculated_Sick_Time,
             MAX(tmp.max_accrual_per_year) AS max_accrual_per_year,
             MAX(tmp.current_total) AS currentTotal,
=======
             MAX(sick.calculated_sick_time) AS Calculated_Sick_Time,
             MAX(sick.max_accrual_per_year) AS max_accrual_per_year,
             MAX(sick.currenttotal) AS currentTotal,
>>>>>>> 5a82e4faf2... re #3714 Changes for Client Employee sick time
             MAX(sick.employeeaccrualid) AS employeeaccrualid,
             MAX(ISNULL(sick.prevyearsicktimeavailable, 0)) AS prevyearsicktimeavailable,
             MAX(ISNULL(sick.previs_eligible, 0)) AS prevIs_Eligible,
             MIN(sick.firstworkeddate) AS firstWorkedDate,
             MIN(sick.prevworkeddate) AS prevWorkedDate,
             SUM(sick.emptotalworkedhrs) AS empTotalWorkedHrs,
             MAX(sick.currentworkdays) AS currentWorkDays,
             MAX(sick.currentsicktimetaken) AS currentSickTimeTaken,
             MAX(sick.prevhours) AS prevHours,
             MAX(sick.rehiredate) AS rehireDate
      INTO   #tmp_aagrt
<<<<<<< HEAD
      FROM   #tmp_sick_details sick
      JOIN   #tmp_variables tmp ON tmp.eoremployeeid = sick.eoremployeeid
                                   AND tmp.rule_id = sick.rule_id
                                   AND tmp.clientid = sick.clientid
      JOIN   #tmp_sick_accrual_rule rle ON rle.rule_id = sick.rule_id
                                           AND (sick.clientid = rle.clientid
                                                 OR rle.clientid = 0)
                                           AND (sick.eoremployeeid = rle.eoremployeeid
                                                 OR rle.eoremployeeid = 0)
||||||| parent of 5a82e4faf2... re #3714 Changes for Client Employee sick time
      FROM   #tmp_sick_details sick
      JOIN   #tmp_variables tmp ON tmp.eoremployeeid = sick.eoremployeeid
                                   AND tmp.rule_id = sick.rule_id
                                   AND tmp.clientid = sick.clientid
=======
      FROM   #tmp_aggr_data sick
>>>>>>> 5a82e4faf2... re #3714 Changes for Client Employee sick time
      GROUP  BY
        sick.eoremployeeid,
        sick.clientid,
        sick.rule_id,
        sick.workstate,
        sick.city;
>>>>>>> f751487e55... 3714 updated changes

      -- Load new Processed data
<<<<<<< HEAD
      SELECT     sickRule.clientid,
                 sickRule.eoremployeeid,
                 sickRule.workstate,
                 sickRule.city,
                 CASE
                   WHEN EXISTS (SELECT 1
                                FROM   #tmpyear
                                WHERE  iteration = 1
                                       AND prev_data = 1) THEN
                     0
                   ELSE
                     totalworkedhours
                 END AS totalworkedhours,
                 CASE
                   WHEN EXISTS (SELECT 1
                                FROM   #tmpyear
                                WHERE  iteration = 1
                                       AND prev_data = 1) THEN
                     0
                   ELSE
                     totalsicktimeavailable
                 END AS totalsicktimeavailable,
                 CASE
                   WHEN EXISTS (SELECT 1
                                FROM   #tmpyear
                                WHERE  iteration = 1
                                       AND prev_data = 1) THEN
                     0
                   ELSE
                     totalsicktimetaken
                 END AS totalsicktimetaken,
                 sickRule.lastworkeddate AS lastworkeddate,
                 sickRule.lastpaiddate AS lastpaiddate,
                 employeeworkdays,
                 iseligible,
                 CASE
                   WHEN EXISTS (SELECT 1
                                FROM   #tmpyear
                                WHERE  iteration = 1
                                       AND prev_data = 1) THEN
                     IIF (sr.is_balance_carry_over = 1
                          AND sr.balance_carry_over_cap > 0
                          AND (sickRule.totalsicktimeavailable - sickRule.totalsicktimetaken) >= sr.balance_carry_over_cap, sr.balance_carry_over_cap, (
                     sickRule.totalsicktimeavailable - sickRule.totalsicktimetaken))
                   ELSE
                     prevyearsicktimeavailable
                 END AS prevyearsicktimeavailable,
                 0 AS partialHours,
                 sickRule.rule_id
      INTO       #tmp_fdata
      FROM       #tmp_final_data sickRule
      INNER JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.rule_id = sickRule.rule_id
                                                      AND sr.is_deleted = 0
                                                      AND sr.is_active = 1
      WHERE      sickRule.employeeaccrualid IS NULL;

<<<<<<< HEAD
=======
      SELECT    aggr.employeeaccrualid,
<<<<<<< HEAD
                eoremployeeid,
                clientid,
||||||| parent of f751487e55... 3714 updated changes
||||||| parent of 5a82e4faf2... re #3714 Changes for Client Employee sick time
      SELECT    aggr.employeeaccrualid,
=======
      SELECT    DISTINCT
                aggr.employeeaccrualid,
>>>>>>> 5a82e4faf2... re #3714 Changes for Client Employee sick time
                aggr.eoremployeeid,
<<<<<<< HEAD
                aggr.clientId,
=======
                aggr.eoremployeeid,
                aggr.clientid,
>>>>>>> f751487e55... 3714 updated changes
||||||| parent of 5a82e4faf2... re #3714 Changes for Client Employee sick time
                aggr.clientId,
=======
                aggr.clientid,
>>>>>>> 5a82e4faf2... re #3714 Changes for Client Employee sick time
                aggr.rule_id,
                workstate,
                aggr.city,
                CASE
                  WHEN (rle.is_carry_on_rehire = 1
                        AND DATEDIFF(DAY, aggr.prevworkeddate, aggr.lastworkeddate) > rle.rehired_days) THEN
                    CAST(aggr.emptotalworkedhrs AS DECIMAL(10, 2))
                  ELSE
                    aggr.totalworkedhours
                END AS totalworkedhours,
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
                CONVERT(DECIMAL(18, 6), CASE
                                          WHEN aggr.max_accrual_per_year > 0
                                               AND (maxreachedemp.total_sick_time_availble
                                                    + IIF( maxreachedemp.prev_year_sick_time_available < 0, 0, maxreachedemp.prev_year_sick_time_available) >= maxreachedemp.max_accrual_per_year) THEN
                                            0
                                          ELSE
                                            CASE
                                              WHEN aggr.max_accrual_per_year > 0
                                                   AND (aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year) THEN
                                                0
                                              WHEN aggr.max_accrual_per_year > 0
                                                   AND (aggr.calculated_sick_time
                                                        + aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year) THEN
                                                IIF(aggr.max_accrual_per_year > aggr.prevyearsicktimeavailable, IIF(aggr.prevyearsicktimeavailable < 0, aggr.max_accrual_per_year,
                                                                                                                aggr.max_accrual_per_year - aggr.prevyearsicktimeavailable),
                                                0)
                                              ELSE
                                                aggr.calculated_sick_time
                                            END
                                        END) AS totalsicktimeavailable,
||||||| parent of f751487e55... 3714 updated changes
                CONVERT(DECIMAL(18, 6), CASE
                                          WHEN (rle.is_carry_on_rehire = 1
                                                AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, lastworkeddate)) > rle.rehired_days) THEN
                                            IIF(aggr.calculated_sick_time > COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,rle.max_accrual_per_year)
                                                AND COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,rle.max_accrual_per_year) > 0, COALESCE(maxreachedemp.max_accrual_per_year,warncap.max_accrual_per_year, rle.max_accrual_per_year),
                                            aggr.calculated_sick_time)

                                          WHEN COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,rle.max_accrual_per_year) > 0
                                               AND (maxreachedemp.total_sick_time_availble+IIF(/*this is for reduced work hours in adjustment batches*/aggr.Calculated_Sick_Time<0,aggr.Calculated_Sick_Time,0)+
                                                    + IIF( maxreachedemp.prev_year_sick_time_available < 0, 0, maxreachedemp.prev_year_sick_time_available) >=
                                                    COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,rle.max_accrual_per_year)) THEN
                                            0
                                          ELSE
                                            CASE
                                              WHEN COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,rle.max_accrual_per_year) > 0
                                                   AND (aggr.prevyearsicktimeavailable >= COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,rle.max_accrual_per_year)) THEN
                                                0
                                              WHEN COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,rle.max_accrual_per_year) > 0
                                                   AND (aggr.calculated_sick_time
                                                        + aggr.prevyearsicktimeavailable >= COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,rle.max_accrual_per_year)) THEN
                                                IIF(COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,rle.max_accrual_per_year) > aggr.prevyearsicktimeavailable,
                                                IIF(aggr.prevyearsicktimeavailable < 0, COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,rle.max_accrual_per_year),
                                                COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,rle.max_accrual_per_year) - (ISNULL(aggr.prevyearsicktimeavailable,0)
                                                +
                                                ISNULL(sprocess.total_sick_time_availble, 0))), 0)
                                              ELSE
                                                aggr.calculated_sick_time
                                            END
                                        END) AS totalsicktimeavailable,
=======
                CONVERT(DECIMAL(18, 6), IIF(rle.front_load_hours > 0, rle.front_load_hours, CASE
                                                                                              WHEN (rle.is_carry_on_rehire = 1
                                                                                                    AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, lastworkeddate)) >
                                                                                                        rle.rehired_days)
                                                                                            THEN
                                                                                                IIF(aggr.calculated_sick_time > COALESCE(maxreachedemp.max_accrual_per_year,
                                                                                                                                warncap.max_accrual_per_year,
                                                                                                                                rle.max_accrual_per_year)
                                                                                                    AND COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,
                                                                                                        rle.max_accrual_per_year) >
                                                                                                        0,
                                                                                                  COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year, rle.max_accrual_per_year),
                                                                                                aggr.calculated_sick_time)
                                                                                              WHEN COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year, rle.max_accrual_per_year)
                                                                                                   >
                                                                                                   0
                                                                                                   AND (maxreachedemp.total_sick_time_availble
                                                                                                        + IIF(/*this is for reduced work hours in adjustment batches*/aggr.calculated_sick_time<0,
                                                                                                        aggr.calculated_sick_time, 0) +
                                                                                                        + IIF( maxreachedemp.prev_year_sick_time_available < 0, 0,
                                                                                                        maxreachedemp.prev_year_sick_time_available) >=
                                                                                                            COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,
                                                                                                            rle.max_accrual_per_year)) THEN
                                                                                                0
                                                                                              ELSE
                                                                                                CASE
                                                                                                  WHEN COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,
                                                                                                       rle.max_accrual_per_year) >
                                                                                                       0
                                                                                                       AND (aggr.prevyearsicktimeavailable >= COALESCE(maxreachedemp.max_accrual_per_year,
                                                                                                                                              warncap.max_accrual_per_year,
                                                                                                                                              rle.max_accrual_per_year)) THEN
                                                                                                    0
                                                                                                  WHEN COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,
                                                                                                       rle.max_accrual_per_year) >
                                                                                                       0
                                                                                                       AND (aggr.calculated_sick_time
                                                                                                            + aggr.prevyearsicktimeavailable >= COALESCE(maxreachedemp.max_accrual_per_year,
                                                                                                                                                warncap.max_accrual_per_year,
                                                                                                                                                rle.max_accrual_per_year)) THEN
                                                                                                    IIF(COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,
                                                                                                        rle.max_accrual_per_year) >
                                                                                                        aggr.prevyearsicktimeavailable,
                                                                                                    IIF(
                                                                                                    aggr.prevyearsicktimeavailable < 0,
                                                                                                      COALESCE(
                                                                                                      maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year, rle.max_accrual_per_year),
                                                                                                    COALESCE(maxreachedemp.max_accrual_per_year,
                                                                                                    warncap.max_accrual_per_year, rle.max_accrual_per_year) - (ISNULL(aggr.prevyearsicktimeavailable, 0)
                                                                                                    + ISNULL(sprocess.total_sick_time_availble, 0))), 0)
                                                                                                  ELSE
                                                                                                    aggr.calculated_sick_time
                                                                                                END
                                                                                            END)) AS totalsicktimeavailable,
>>>>>>> f751487e55... 3714 updated changes
||||||| parent of 5a82e4faf2... re #3714 Changes for Client Employee sick time
                CONVERT(DECIMAL(18, 6), CASE
                                          WHEN (rle.is_carry_on_rehire = 1
                                                AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, lastworkeddate)) > rle.rehired_days) THEN
                                            IIF(aggr.calculated_sick_time > COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,rle.max_accrual_per_year)
                                                AND COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,rle.max_accrual_per_year) > 0, COALESCE(maxreachedemp.max_accrual_per_year,warncap.max_accrual_per_year, rle.max_accrual_per_year),
                                            aggr.calculated_sick_time)

                                          WHEN COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,rle.max_accrual_per_year) > 0
                                               AND (maxreachedemp.total_sick_time_availble+IIF(/*this is for reduced work hours in adjustment batches*/aggr.Calculated_Sick_Time<0,aggr.Calculated_Sick_Time,0)+
                                                    + IIF( maxreachedemp.prev_year_sick_time_available < 0, 0, maxreachedemp.prev_year_sick_time_available) >=
                                                    COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,rle.max_accrual_per_year)) THEN
                                            0
                                          ELSE
                                            CASE
                                              WHEN COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,rle.max_accrual_per_year) > 0
                                                   AND (aggr.prevyearsicktimeavailable >= COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,rle.max_accrual_per_year)) THEN
                                                0
                                              WHEN COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,rle.max_accrual_per_year) > 0
                                                   AND (aggr.calculated_sick_time
                                                        + aggr.prevyearsicktimeavailable >= COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,rle.max_accrual_per_year)) THEN
                                                IIF(COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,rle.max_accrual_per_year) > aggr.prevyearsicktimeavailable,
                                                IIF(aggr.prevyearsicktimeavailable < 0, COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,rle.max_accrual_per_year),
                                                COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,rle.max_accrual_per_year) - (ISNULL(aggr.prevyearsicktimeavailable,0)
                                                +
                                                ISNULL(sprocess.total_sick_time_availble, 0))), 0)
                                              ELSE
                                                aggr.calculated_sick_time
                                            END
                                        END) AS totalsicktimeavailable,
=======
                CONVERT(DECIMAL(18, 6), IIF(rle.front_load_hours > 0, rle.front_load_hours, CASE
                                                                                              WHEN (rle.is_carry_on_rehire = 1
                                                                                                    AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) >
                                                                                                        rle.rehired_days) THEN
                                                                                                IIF(aggr.calculated_sick_time > COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year)
                                                                                                    AND COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year) > 0,
                                                                                                COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year), aggr.calculated_sick_time)
                                                                                              WHEN COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year) > 0
                                                                                                   AND (maxreachedemp.total_sick_time_availble
                                                                                                        + IIF(/*this is for reduced work hours in adjustment batches*/aggr.calculated_sick_time<0,
                                                                                                        aggr.calculated_sick_time, 0) +
                                                                                                        + IIF( maxreachedemp.prev_year_sick_time_available < 0, 0,
                                                                                                        maxreachedemp.prev_year_sick_time_available) >=
                                                                                                        COALESCE(
                                                                                                        maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year)) THEN
                                                                                                0
                                                                                              ELSE
                                                                                                CASE
                                                                                                  WHEN COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year) > 0
                                                                                                       AND (aggr.prevyearsicktimeavailable >= COALESCE(maxreachedemp.max_accrual_per_year,
                                                                                                                                              aggr.max_accrual_per_year))
                                                                                                THEN
                                                                                                    0
                                                                                                  WHEN COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year) > 0
                                                                                                       AND (aggr.calculated_sick_time
                                                                                                            + aggr.prevyearsicktimeavailable >= COALESCE(maxreachedemp.max_accrual_per_year,
                                                                                                                                                aggr.max_accrual_per_year))
                                                                                                THEN
                                                                                                    IIF(COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year) >
                                                                                                        aggr.prevyearsicktimeavailable, IIF(
                                                                                                    aggr.prevyearsicktimeavailable < 0, COALESCE(
                                        maxreachedemp.max_accrual_per_year,
                                        aggr.max_accrual_per_year), COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year) - (
                                        ISNULL(aggr.prevyearsicktimeavailable, 0)
                                        + ISNULL(
                                        sprocess.total_sick_time_availble, 0))), 0)
                                        ELSE
                                        aggr.calculated_sick_time
                                        END
                                        END)) AS totalsicktimeavailable,
>>>>>>> 5a82e4faf2... re #3714 Changes for Client Employee sick time
||||||| parent of 9475ee5ab4... re #3714 Fixed Issues
                CONVERT(DECIMAL(18, 6), IIF(rle.front_load_hours > 0, rle.front_load_hours, CASE
                                                                                              WHEN (rle.is_carry_on_rehire = 1
                                                                                                    AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) >
                                                                                                        rle.rehired_days) THEN
                                                                                                IIF(aggr.calculated_sick_time > COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year)
                                                                                                    AND COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year) > 0,
                                                                                                COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year), aggr.calculated_sick_time)
                                                                                              WHEN COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year) > 0
                                                                                                   AND (maxreachedemp.total_sick_time_availble
                                                                                                        + IIF(/*this is for reduced work hours in adjustment batches*/aggr.calculated_sick_time<0,
                                                                                                        aggr.calculated_sick_time, 0) +
                                                                                                        + IIF( maxreachedemp.prev_year_sick_time_available < 0, 0,
                                                                                                        maxreachedemp.prev_year_sick_time_available) >=
                                                                                                        COALESCE(
                                                                                                        maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year)) THEN
                                                                                                0
                                                                                              ELSE
                                                                                                CASE
                                                                                                  WHEN COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year) > 0
                                                                                                       AND (aggr.prevyearsicktimeavailable >= COALESCE(maxreachedemp.max_accrual_per_year,
                                                                                                                                              aggr.max_accrual_per_year))
                                                                                                THEN
                                                                                                    0
                                                                                                  WHEN COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year) > 0
                                                                                                       AND (aggr.calculated_sick_time
                                                                                                            + aggr.prevyearsicktimeavailable >= COALESCE(maxreachedemp.max_accrual_per_year,
                                                                                                                                                aggr.max_accrual_per_year))
                                                                                                THEN
                                                                                                    IIF(COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year) >
                                                                                                        aggr.prevyearsicktimeavailable, IIF(
                                                                                                    aggr.prevyearsicktimeavailable < 0, COALESCE(
                                        maxreachedemp.max_accrual_per_year,
                                        aggr.max_accrual_per_year), COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year) - (
                                        ISNULL(aggr.prevyearsicktimeavailable, 0)
                                        + ISNULL(
                                        sprocess.total_sick_time_availble, 0))), 0)
                                        ELSE
                                        aggr.calculated_sick_time
                                        END
                                        END)) AS totalsicktimeavailable,
=======
                CONVERT(DECIMAL(18, 6), IIF(rle.front_load_hours > 0, (CASE
                                                                         WHEN COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year) > 0
                                                                              AND rle.front_load_hours >= COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year) THEN
                                                                           COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year)
                                                                         ELSE
                                                                           rle.front_load_hours
                                                                       END), CASE
                                                                               WHEN (rle.is_carry_on_rehire = 1
                                                                                     AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > rle.rehired_days) THEN
                                                                                 IIF(aggr.calculated_sick_time > COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year)
                                                                                     AND COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year) > 0,
                                                                                 COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year),
                                                                                 aggr.calculated_sick_time)
                                                                               WHEN COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year) > 0
                                                                                    AND (maxreachedemp.total_sick_time_availble
                                                                                         + IIF(/*this is for reduced work hours in adjustment batches*/aggr.calculated_sick_time<0,
                                                                                         aggr.calculated_sick_time,
                                                                                         0) +
                                                                                         + IIF( maxreachedemp.prev_year_sick_time_available < 0, 0, maxreachedemp.prev_year_sick_time_available) >=
                                                                                         COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year)) THEN
                                                                                 0
                                                                               ELSE
                                                                                 CASE
                                                                                   WHEN COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year) > 0
                                                                                        AND (aggr.prevyearsicktimeavailable >= COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year))
                                                                                 THEN
                                                                                     0
                                                                                   WHEN COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year) > 0
                                                                                        AND (aggr.calculated_sick_time
                                                                                             + aggr.prevyearsicktimeavailable >= COALESCE(maxreachedemp.max_accrual_per_year,
                                                                                            aggr.max_accrual_per_year))
                                                                                 THEN
                                                                                     IIF(COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year) > aggr.prevyearsicktimeavailable,
                                                                                     IIF(aggr.prevyearsicktimeavailable < 0, COALESCE(
                                                                                     maxreachedemp.max_accrual_per_year,
                                                                                     aggr.max_accrual_per_year), COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year) - (
                                                                                     ISNULL(aggr.prevyearsicktimeavailable, 0)
                                                                                     + ISNULL(
                                                                                     sprocess.total_sick_time_availble, 0))), 0)
                                                                                   ELSE
                                                                                     aggr.calculated_sick_time
                                                                                 END
                                                                             END)) AS totalsicktimeavailable,
>>>>>>> 9475ee5ab4... re #3714 Fixed Issues
                CASE
<<<<<<< HEAD
<<<<<<< HEAD
                  WHEN (rle.is_carry_on_rehire = 1
                        AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, lastworkeddate)) > rle.rehired_days) THEN
||||||| parent of f751487e55... 3714 updated changes

||||||| parent of 5a82e4faf2... re #3714 Changes for Client Employee sick time

=======
>>>>>>> 5a82e4faf2... re #3714 Changes for Client Employee sick time
                  WHEN ((rle.is_carry_on_rehire = 1)
<<<<<<< HEAD
                                 AND rgp.dg > rle.rehired_days) THEN
=======
                  WHEN ((rle.is_carry_on_rehire = 1)
                        AND rgp.dg > rle.rehired_days) THEN
>>>>>>> f751487e55... 3714 updated changes
                    currentworkdays
||||||| parent of 5a82e4faf2... re #3714 Changes for Client Employee sick time
                                 AND rgp.dg > rle.rehired_days) THEN
                    currentworkdays
=======
                        AND rgp.dg > rle.rehired_days) THEN
                    aggr.currentworkdays
>>>>>>> 5a82e4faf2... re #3714 Changes for Client Employee sick time
                  ELSE
                    aggr.employeeworkdays
                END AS employeeworkdays,
                aggr.lastworkeddate,
                aggr.lastpaiddate,
                CONVERT(DECIMAL(18, 6), CASE
                                          WHEN (rle.is_carry_on_rehire = 1
                                                AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > rle.rehired_days) THEN
                                            aggr.currentsicktimetaken
                                          ELSE
                                            aggr.totalsicktimetaken
                                        END) AS totalsicktimetaken,
<<<<<<< HEAD
<<<<<<< HEAD
                rle.max_accrual_per_year,
||||||| parent of f751487e55... 3714 updated changes
                COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,rle.max_accrual_per_year) AS max_accrual_per_year,
=======
                COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year, rle.max_accrual_per_year) AS max_accrual_per_year,
>>>>>>> f751487e55... 3714 updated changes
                currenttotal,
                CONVERT(DECIMAL(18, 6), IIF(rle.front_load_hours > 0, 0, (CASE
                                                                            WHEN (rle.is_carry_on_rehire = 1
                                                                                  AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, lastworkeddate)) > rle.rehired_days) THEN
                                                                              0
                                                                            ELSE
                                                                              aggr.prevyearsicktimeavailable
                                                                          END))) AS prevyearsicktimeavailable,
||||||| parent of 5a82e4faf2... re #3714 Changes for Client Employee sick time
                COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,rle.max_accrual_per_year) AS max_accrual_per_year,
                currenttotal,
                CONVERT(DECIMAL(18, 6), CASE
                                          WHEN (rle.is_carry_on_rehire = 1
                                                AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, lastworkeddate)) > rle.rehired_days) THEN
                                            0
                                          ELSE
                                            aggr.prevyearsicktimeavailable
                                        END) AS prevyearsicktimeavailable,
=======
                COALESCE(maxreachedemp.max_accrual_per_year, aggr.max_accrual_per_year) AS max_accrual_per_year,
                aggr.currenttotal,
                CONVERT(DECIMAL(18, 6), IIF(rle.front_load_hours > 0, 0, (CASE
                                                                            WHEN (rle.is_carry_on_rehire = 1
                                                                                  AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > rle.rehired_days) THEN
                                                                              0
                                                                            ELSE
                                                                              aggr.prevyearsicktimeavailable
                                                                          END))) AS prevyearsicktimeavailable,
>>>>>>> 5a82e4faf2... re #3714 Changes for Client Employee sick time
                CASE
<<<<<<< HEAD
                  WHEN (aggr.totalworkedhours + aggr.prevhours < rle.employee_min_work_hours -- min work hours
                         OR aggr.employeeworkdays < rle.employee_min_work_days -- min work Days
                         OR DATEDIFF(DAY, aggr.firstworkeddate, GETDATE()) < rle.wait_period_days--Wait period
                       )
                        OR ((rle.is_carry_on_rehire = 1)
                            AND rgp.dg > rle.rehired_days) THEN -- Rehire days
||||||| parent of f751487e55... 3714 updated changes
                  WHEN (rle.employee_min_work_hours > 0
                         OR rle.employee_min_work_days > 0
                         OR rle.wait_period_days > 0)
<<<<<<< HEAD
                       AND (((ISNULL(aggr.totalworkedhours,0) + ISNULL(aggr.prevhours,0) < rle.employee_min_work_hours) -- min work hours
                              OR (ISNULL(aggr.employeeworkdays,0) < rle.employee_min_work_days) -- min work Days
                              OR (DATEDIFF(DAY, aggr.firstworkeddate, GETDATE()) < rle.wait_period_days)--Wait period
                            )) THEN -- Rehire days
=======
                  WHEN (rle.employee_min_work_hours > 0
                         OR rle.employee_min_work_days > 0
                         OR rle.wait_period_days > 0)
                       AND ((ISNULL(aggr.totalworkedhours, 0)
                             + ISNULL(aggr.prevhours, 0) < rle.employee_min_work_hours) -- min work hours
                             OR (ISNULL(aggr.employeeworkdays, 0) < rle.employee_min_work_days) -- min work Days
                             OR (DATEDIFF(DAY, aggr.firstworkeddate, GETDATE()) < rle.wait_period_days)--Wait period					   
                           )
                       AND (rle.isforceeligibility = 0) THEN -- Rehire days
>>>>>>> f751487e55... 3714 updated changes
||||||| parent of 5a82e4faf2... re #3714 Changes for Client Employee sick time
                       AND (((ISNULL(aggr.totalworkedhours,0) + ISNULL(aggr.prevhours,0) < rle.employee_min_work_hours) -- min work hours
                              OR (ISNULL(aggr.employeeworkdays,0) < rle.employee_min_work_days) -- min work Days
                              OR (DATEDIFF(DAY, aggr.firstworkeddate, GETDATE()) < rle.wait_period_days)--Wait period
                            )) THEN -- Rehire days
=======
                       AND ((ISNULL(aggr.totalworkedhours, 0)
                             + ISNULL(aggr.prevhours, 0) < rle.employee_min_work_hours) -- min work hours
                             OR (ISNULL(aggr.employeeworkdays, 0) < rle.employee_min_work_days) -- min work Days
                             OR (DATEDIFF(DAY, aggr.firstworkeddate, GETDATE()) < rle.wait_period_days)--Wait period					   
                           )
                       AND (rle.isforceeligibility = 0) THEN -- Rehire days
>>>>>>> 5a82e4faf2... re #3714 Changes for Client Employee sick time
                    0
                  ELSE
                    1
                END AS isEligible,
                0 AS partialHours,
<<<<<<< HEAD
<<<<<<< HEAD
                CASE
                  WHEN (rle.is_carry_on_rehire = 1
                        AND rgp.dg > rle.rehired_days) THEN
                    1
                  ELSE
                    0
                END AS isRehire
||||||| parent of f751487e55... 3714 updated changes
               CASE WHEN (   rle.Is_Carry_On_Rehire = 1
                             AND DATEDIFF(
                                             DAY ,
                                             aggr.prevWorkedDate,
                                             ISNULL(
                                                       rgp.first_start_date ,
                                                       lastWorkedDate
                                                   )
                                         ) > rle.Rehired_Days
                         ) THEN 1
                    ELSE 0
               END AS isRehire,
			                  CASE WHEN ((rle.is_carry_on_rehire = 1)
                                 AND rgp.dg > rle.rehired_days
                         ) THEN aggr.rehireDate ELSE NULL END AS rehireDate
=======
                CASE
                  WHEN (rle.is_carry_on_rehire = 1
                        AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, lastworkeddate)) > rle.rehired_days) THEN
                    1
                  ELSE
                    0
                END AS isRehire,
                CASE
                  WHEN ((rle.is_carry_on_rehire = 1)
                        AND rgp.dg > rle.rehired_days) THEN
                    aggr.rehiredate
                  ELSE
                    NULL
                END AS rehireDate
>>>>>>> f751487e55... 3714 updated changes
||||||| parent of 5a82e4faf2... re #3714 Changes for Client Employee sick time
               CASE WHEN (   rle.Is_Carry_On_Rehire = 1
                             AND DATEDIFF(
                                             DAY ,
                                             aggr.prevWorkedDate,
                                             ISNULL(
                                                       rgp.first_start_date ,
                                                       lastWorkedDate
                                                   )
                                         ) > rle.Rehired_Days
                         ) THEN 1
                    ELSE 0
               END AS isRehire,
			                  CASE WHEN ((rle.is_carry_on_rehire = 1)
                                 AND rgp.dg > rle.rehired_days
                         ) THEN aggr.rehireDate ELSE NULL END AS rehireDate
=======
                CASE
                  WHEN (rle.is_carry_on_rehire = 1
                        AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > rle.rehired_days) THEN
                    1
                  ELSE
                    0
                END AS isRehire,
                CASE
                  WHEN ((rle.is_carry_on_rehire = 1)
                        AND rgp.dg > rle.rehired_days) THEN
                    aggr.rehiredate
                  ELSE
                    NULL
                END AS rehireDate
<<<<<<< HEAD
>>>>>>> 5a82e4faf2... re #3714 Changes for Client Employee sick time
      INTO      #tmp_final_data
||||||| parent of 9475ee5ab4... re #3714 Fixed Issues
      INTO      #tmp_final_data
=======
      INTO      #tmp_f_data
>>>>>>> 9475ee5ab4... re #3714 Fixed Issues
      FROM      #tmp_aagrt aggr
<<<<<<< HEAD
      JOIN      CapsPay.Sick_Time_Accrual_Rule rle ON rle.rule_id = aggr.rule_id
                                                      AND rle.is_deleted = 0
||||||| parent of f751487e55... 3714 updated changes
      JOIN      #tmp_sick_accrual_rule rle ON rle.rule_id = aggr.rule_id
                                              AND rle.is_deleted = 0
                                              AND rle.is_active = 1
                                              AND ((aggr.eoremployeeid = rle.eoremployeeid
                                                    AND aggr.clientid = rle.clientid
                                                    AND rle.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp aggr rule
                                                    OR (aggr.clientid = rle.clientid
                                                        AND rle.client_sick_time_rule_id IS NOT NULL) -- Client aggr rule
                                                    OR (rle.eoremployeeid IS NULL
                                                        AND rle.clientid IS NULL))-- Standard aggr rule
      LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data sprocess ON aggr.clientid = sprocess.client_id
                                                                     AND aggr.eoremployeeid = sprocess.eor_employee_id
                                                                     AND sprocess.rule_id = aggr.rule_id
=======
      JOIN      #tmp_sick_accrual_rule rle ON rle.rule_id = aggr.rule_id
                                              AND rle.is_deleted = 0
                                              AND rle.is_active = 1
                                              AND (aggr.clientid = rle.clientid
                                                    OR rle.clientid = 0)
                                              AND (aggr.eoremployeeid = rle.eoremployeeid
                                                    OR rle.eoremployeeid = 0)
      LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data sprocess ON aggr.clientid = sprocess.client_id
                                                                     AND aggr.eoremployeeid = sprocess.eor_employee_id
                                                                     AND sprocess.rule_id = aggr.rule_id
>>>>>>> f751487e55... 3714 updated changes
      LEFT JOIN #tmp_for_rehiregapcheck rgp ON aggr.eoremployeeid = rgp.eor_employee_id
                                               AND rgp.client_id = aggr.clientid
                                               AND aggr.rule_id = rgp.rule_id
<<<<<<< HEAD
<<<<<<< HEAD
      LEFT JOIN (SELECT DISTINCT
                        sp.client_id,
                        sp.eor_employee_id,
                        sp.rule_id,
                        sp.total_sick_time_availble,
                        sp.total_sick_time_taken,
                        sp.prev_year_sick_time_available,
                        sr.max_accrual_per_year
                 FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data sp
                 JOIN   (SELECT sph.client_id,
                                sph.eor_employee_id,
                                sph.rule_id,
                                MAX(sph.processeed_history_id) AS Processeed_History_Id
                         FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data sph
                         WHERE  YEAR(sph.last_worked_date) = (SELECT CASE
                                                                       WHEN iteration = 1
                                                                            AND prev_data = 1 THEN
                                                                         preyear
                                                                       ELSE
                                                                         curyear
                                                                     END
                                                              FROM   #tmpyear)
                         GROUP  BY
                          sph.client_id,
                          sph.eor_employee_id,
                          sph.rule_id) AS a ON a.processeed_history_id = sp.processeed_history_id
                 JOIN   CapsPay.Sick_Time_Accrual_Rule sr ON sr.rule_id = sp.rule_id) AS maxreachedemp ON maxreachedemp.client_id = aggr.clientid
                                                                                                          AND maxreachedemp.eor_employee_id = aggr.eoremployeeid
                                                                                                          AND maxreachedemp.rule_id = aggr.rule_id;

||||||| parent of f751487e55... 3714 updated changes
LEFT JOIN #tmp_client_cap warncap ON aggr.clientId=warncap.client_id AND aggr.rule_id=warncap.rule_id
||||||| parent of 5a82e4faf2... re #3714 Changes for Client Employee sick time
LEFT JOIN #tmp_client_cap warncap ON aggr.clientId=warncap.client_id AND aggr.rule_id=warncap.rule_id
=======
>>>>>>> 5a82e4faf2... re #3714 Changes for Client Employee sick time
      LEFT JOIN (SELECT DISTINCT
                        sp.client_id,
                        sp.eor_employee_id,
                        sp.rule_id,
                        sp.total_sick_time_availble,
                        sp.total_sick_time_taken,
                        sp.prev_year_sick_time_available,
                        aggrt.max_accrual_per_year AS max_accrual_per_year
                 FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data sp
                 JOIN   (SELECT sph.client_id,
                                sph.eor_employee_id,
                                sph.rule_id,
                                MAX(sph.processeed_history_id) AS Processeed_History_Id
                         FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data sph
                         WHERE  YEAR(sph.last_worked_date) = (SELECT CASE
                                                                       WHEN iteration = 1
                                                                            AND prev_data = 1 THEN
                                                                         preyear
                                                                       ELSE
                                                                         curyear
                                                                     END
                                                              FROM   #tmpyear)
                         GROUP  BY
                          sph.client_id,
                          sph.eor_employee_id,
                          sph.rule_id) AS a ON a.processeed_history_id = sp.processeed_history_id
                 JOIN   #tmp_aagrt aggrt ON aggrt.rule_id = sp.rule_id
                                            AND aggrt.city = sp.city
                                            AND aggrt.workstate = sp.work_state
                                            AND aggrt.eoremployeeid = sp.eor_employee_id
                                            AND aggrt.clientid = sp.client_id
                 JOIN   #tmp_sick_accrual_rule sr ON sr.rule_id = sp.rule_id
<<<<<<< HEAD
				 AND sr.Is_Deleted=0 AND sr.Is_Active=1
				 LEFT JOIN #tmp_client_cap warncap ON a.client_id=warncap.client_id AND a.rule_id=warncap.rule_id
				 ) AS maxreachedemp ON maxreachedemp.client_id = aggr.clientid
                                                                                                          AND maxreachedemp.eor_employee_id = aggr.eoremployeeid
                                                                                                          AND maxreachedemp.rule_id = aggr.rule_id;
CREATE INDEX IX_#tmp_final_data_employeeaccrualid ON #tmp_final_data(employeeaccrualid)
CREATE INDEX IX_#tmp_final_data_Rule_Id ON #tmp_final_data(Rule_Id)
=======
      LEFT JOIN #tmp_client_cap warncap ON aggr.clientid = warncap.client_id
                                           AND aggr.rule_id = warncap.rule_id
      LEFT JOIN (SELECT    DISTINCT
                           sp.client_id,
                           sp.eor_employee_id,
                           sp.rule_id,
                           sp.total_sick_time_availble,
                           sp.total_sick_time_taken,
                           sp.prev_year_sick_time_available,
                           ISNULL(warncap.max_accrual_per_year, sr.max_accrual_per_year) AS max_accrual_per_year
                 FROM      CapsPay.Sick_Time_Accrual_Processed_History_Data sp
                 JOIN      (SELECT sph.client_id,
                                   sph.eor_employee_id,
                                   sph.rule_id,
                                   MAX(sph.processeed_history_id) AS Processeed_History_Id
                            FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data sph
                            WHERE  YEAR(sph.last_worked_date) = (SELECT CASE
                                                                          WHEN iteration = 1
                                                                               AND prev_data = 1 THEN
                                                                            preyear
                                                                          ELSE
                                                                            curyear
                                                                        END
                                                                 FROM   #tmpyear)
                            GROUP  BY
                             sph.client_id,
                             sph.eor_employee_id,
                             sph.rule_id) AS a ON a.processeed_history_id = sp.processeed_history_id
                 JOIN      #tmp_sick_accrual_rule sr ON sr.rule_id = sp.rule_id
                                                        AND sr.is_deleted = 0
                                                        AND sr.is_active = 1
                                                        -- AND (a.Client_Id = sr.clientid OR sr.clientid = 0)
                                                        AND (a.eor_employee_id = sr.eoremployeeid
                                                              OR sr.eoremployeeid = 0)
                 LEFT JOIN #tmp_client_cap warncap ON a.client_id = warncap.client_id
                                                      AND a.rule_id = warncap.rule_id) AS maxreachedemp ON maxreachedemp.client_id = aggr.clientid
                                                                                                           AND maxreachedemp.eor_employee_id = aggr.eoremployeeid
                                                                                                           AND maxreachedemp.rule_id = aggr.rule_id;

      CREATE INDEX IX_#tmp_final_data_employeeaccrualid
        ON #tmp_final_data(employeeaccrualid)

      CREATE INDEX IX_#tmp_final_data_Rule_Id
        ON #tmp_final_data(rule_id)

>>>>>>> f751487e55... 3714 updated changes
||||||| parent of 5a82e4faf2... re #3714 Changes for Client Employee sick time
				 AND sr.Is_Deleted=0 AND sr.Is_Active=1
				 LEFT JOIN #tmp_client_cap warncap ON a.client_id=warncap.client_id AND a.rule_id=warncap.rule_id
				 ) AS maxreachedemp ON maxreachedemp.client_id = aggr.clientid
                                                                                                          AND maxreachedemp.eor_employee_id = aggr.eoremployeeid
                                                                                                          AND maxreachedemp.rule_id = aggr.rule_id;
CREATE INDEX IX_#tmp_final_data_employeeaccrualid ON #tmp_final_data(employeeaccrualid)
CREATE INDEX IX_#tmp_final_data_Rule_Id ON #tmp_final_data(Rule_Id)
=======
                                                     AND sr.is_deleted = 0
                                                     AND sr.is_active = 1
                                                     AND ((a.eor_employee_id = sr.eoremployeeid
                                                           AND a.client_id = sr.clientid
                                                           AND sr.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp a rule
                                                           OR (a.client_id = sr.clientid
                                                               AND sr.client_sick_time_rule_id IS NOT NULL) -- Client a rule
                                                           OR (sr.eoremployeeid IS NULL
                                                               AND sr.clientid IS NULL))-- Standard a rule
                ) AS maxreachedemp ON maxreachedemp.client_id = aggr.clientid
                                      AND maxreachedemp.eor_employee_id = aggr.eoremployeeid
                                      AND maxreachedemp.rule_id = aggr.rule_id;

      SELECT fdt.*,
             ROW_NUMBER()
               OVER (
                 ORDER BY ISNULL(sdt.client_employee_sick_time_accrual_id, 0) DESC) AS row_num
      INTO   #tmp_final_data
      FROM   #tmp_f_data fdt
      JOIN   #tmp_sick_time_details sdt ON sdt.rule_id = fdt.rule_id
                                           AND sdt.clientid = fdt.clientid
                                           AND sdt.eoremployeeid = fdt.eoremployeeid

      DELETE FROM #tmp_final_data
      WHERE  row_num IN (SELECT     a.row_num
                         FROM       #tmp_final_data a
                         INNER JOIN (SELECT MIN(row_num) AS row_num,
                                            eoremployeeid,
                                            clientid,
                                            rule_id
                                     FROM   #tmp_final_data
                                     GROUP  BY
                                      eoremployeeid,
                                      clientid,
                                      rule_id
                                     HAVING
                                      COUNT(rule_id) > 1) b ON a.row_num > b.row_num
                                                               AND a.rule_id = b.rule_id
                                                               AND a.clientid = b.clientid
                                                               AND b.eoremployeeid = a.eoremployeeid)

      CREATE INDEX IX_#tmp_final_data_employeeaccrualid
        ON #tmp_final_data(employeeaccrualid)

      CREATE INDEX IX_#tmp_final_data_Rule_Id
        ON #tmp_final_data(rule_id)

<<<<<<< HEAD
>>>>>>> 5a82e4faf2... re #3714 Changes for Client Employee sick time
      -- Update Existing Processed Data
<<<<<<< HEAD
<<<<<<< HEAD
      UPDATE procData
      SET    Total_Worked_Hours = IIF(calcData.isrehire = 1, calcData.totalworkedhours, procData.total_worked_hours
                                                                                        + calcData.totalworkedhours),
             Total_Sick_Time_Availble = IIF(calcData.isrehire = 0, procData.total_sick_time_availble
                                                                   + calcData.totalsicktimeavailable, calcData.totalsicktimeavailable),
             Total_Sick_Time_Taken = IIF(calcData.isrehire = 0, procData.total_sick_time_taken
                                                                + calcData.totalsicktimetaken, calcData.totalsicktimetaken),
             prev_year_sick_time_available = IIF(calcData.isrehire = 0, procData.prev_year_sick_time_available, 0),
             Last_Worked_Date = calcData.lastworkeddate,
             Last_Paid_Date = calcData.lastpaiddate,
             Num_Worked_Days = calcData.employeeworkdays,
             Last_Run_Date = GETDATE(),
             Is_Eligible = calcData.iseligible,
             --partial_hours = calcData.partialHours ,
             partial_hours = 0,
             rule_id = calcData.rule_id,
             processed_week_number = @V_Week_number,
             tmp_id = 1
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_final_data calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
                                              AND calcData.employeeaccrualid IS NOT NULL
      WHERE  procData.is_deleted = 0
             AND YEAR(calcData.lastworkeddate) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
                                                             preyear
                                                           ELSE
                                                             curyear
                                                         END
                                                  FROM   #tmpyear)
             AND NOT EXISTS (SELECT 1
                             FROM   #tmpyear
                             WHERE  iteration = 1
                                    AND prev_data = 1);
||||||| parent of 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time
	UPDATE procData SET procData.partial_hours=((procData.Total_Worked_Hours/IIF(ISNULL(warncap.Accrual_Min_Hours,rle.Accrual_Min_Hours)!=0,ISNULL(warncap.Accrual_Min_Hours,rle.Accrual_Min_Hours),1))-procData.Total_Sick_Time_Availble)
	FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
      JOIN      #tmp_sick_accrual_rule rle ON rle.rule_id = procData.rule_id
                                                      AND rle.is_deleted = 0 AND rle.Is_Active=1
	  LEFT JOIN #tmp_client_cap warncap ON procData.Client_Id=warncap.client_id AND procData.rule_id=warncap.rule_id
		   JOIN #tmp_final_data calcData ON procData.Employee_Accrual_Id = calcData.employeeaccrualid
											AND calcData.employeeaccrualid IS NOT NULL
	WHERE  procData.is_deleted = 0
		   AND YEAR(calcData.lastWorkedDate) = (   SELECT CASE WHEN iteration = 1
																	AND prev_data = 1 THEN
																   preyear
															   ELSE curyear
														  END
												   FROM   #tmpyear
											   )
		   AND NOT EXISTS (   SELECT 1
							  FROM   #tmpyear
							  WHERE  iteration = 1
									 AND prev_data = 1
						  );
=======
      /*Partial Houors 1**********************************************************************************************************************************/
      UPDATE procData
      SET    procData.Total_Sick_Time_Availble = IIF(rle.front_load_hours > 0, rle.front_load_hours, IIF(procData.total_sick_time_availble
                                                                                                         + procData.prev_year_sick_time_available
                                                                                                         + procData.partial_hours <= ISNULL(warncap.max_accrual_per_year, rle.max_accrual_per_year),
                                                                                                            procData.total_sick_time_availble
                                                                                                            + procData.partial_hours,
                                                                                                                                                IIF(procData.total_sick_time_availble
                                                                                                                                                    + procData.prev_year_sick_time_available
                                                                                                                                                    + procData.partial_hours >
                                                                                                                                                    ISNULL(warncap.max_accrual_per_year,
                                                                                                                                                    rle.max_accrual_per_year)
                                                                                                                                                    AND procData.total_sick_time_availble
                                                                                                                                                        + procData.prev_year_sick_time_available <
                                                                                                            ISNULL(warncap.max_accrual_per_year, rle.max_accrual_per_year),
                                                                                                                                                procData.total_sick_time_availble +
                                                                                                                                                (ISNULL(warncap.max_accrual_per_year,
                                                                                                                                                 rle.max_accrual_per_year) -
                                                                                                                                                 (procData.total_sick_time_availble
                                                                                                                                                 + procData.prev_year_sick_time_available)),
                                                                                                            ISNULL (warncap.max_accrual_per_year, rle.max_accrual_per_year))))
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_sick_accrual_rule rle ON rle.rule_id = procData.rule_id
                                                AND rle.is_deleted = 0
                                                AND rle.is_active = 1
                                                AND (procData.client_id = rle.clientid
                                                      OR rle.clientid = 0)
                                                AND (procData.eor_employee_id = rle.eoremployeeid
                                                      OR rle.eoremployeeid = 0)
             LEFT JOIN #tmp_client_cap warncap ON procData.client_id = warncap.client_id
                                                  AND procData.rule_id = warncap.rule_id
             JOIN #tmp_final_data calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
                                              AND calcData.employeeaccrualid IS NOT NULL
      WHERE  procData.is_deleted = 0
             AND YEAR(calcData.lastworkeddate) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
                                                             preyear
                                                           ELSE
                                                             curyear
                                                         END
                                                  FROM   #tmpyear)
             AND NOT EXISTS (SELECT 1
                             FROM   #tmpyear
                             WHERE  iteration = 1
                                    AND prev_data = 1)
             AND ISNULL(procData.partial_hours, 0) > 0
             AND (procData.total_sick_time_availble
                  + procData.prev_year_sick_time_available) < ISNULL(warncap.max_accrual_per_year, rle.max_accrual_per_year)
>>>>>>> 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time
||||||| parent of 16b1677131... revert 3714
      SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;
||||||| parent of f751487e55... 3714 updated changes
	UPDATE procData
	SET    Total_Worked_Hours = IIF(calcData.isRehire = 1 ,
									calcData.totalworkedhours,
									procData.Total_Worked_Hours
									+ calcData.totalworkedhours) ,
		   Total_Sick_Time_Availble = IIF(calcData.isRehire = 0 ,
										  IIF(
											  ( procData.Total_Sick_Time_Availble
												+ calcData.totalsicktimeavailable
												+ prevyearsicktimeavailable
											  ) > calcData.Max_Accrual_Per_Year
											  AND calcData.Max_Accrual_Per_Year > 0
											  AND ( procData.Total_Sick_Time_Availble
													+ calcData.totalsicktimeavailable
												  ) < calcData.Max_Accrual_Per_Year ,
											  procData.Total_Sick_Time_Availble+(calcData.Max_Accrual_Per_Year-
											  ( procData.Total_Sick_Time_Availble
												+ prevyearsicktimeavailable
											  )),
											  IIF(
												  ( procData.Total_Sick_Time_Availble
													+ calcData.totalsicktimeavailable
												  ) > calcData.Max_Accrual_Per_Year
												  AND calcData.Max_Accrual_Per_Year > 0 ,
												  calcData.Max_Accrual_Per_Year,
												  procData.Total_Sick_Time_Availble
												  + calcData.totalsicktimeavailable)),
										  calcData.totalsicktimeavailable) ,
		   Total_Sick_Time_Taken = IIF(calcData.isRehire = 0 ,
									   procData.Total_Sick_Time_Taken
									   + calcData.totalsicktimetaken,
									   calcData.totalsicktimetaken) ,
		   prev_year_sick_time_available = IIF(calcData.isRehire = 0 ,
											   procData.prev_year_sick_time_available,
											   0) ,
		   Last_Worked_Date = calcData.lastWorkedDate ,
		   Last_Paid_Date = calcData.lastPaidDate ,
		   Num_Worked_Days = calcData.employeeworkdays ,
		   Last_Run_Date = GETDATE() ,
		   Is_Eligible = calcData.isEligible ,
		   partial_hours = IIF(calcData.isRehire = 1 ,0,procdata.partial_hours) ,
		   rule_id = calcData.Rule_Id ,
		   processed_week_number = @V_Week_number ,
		   tmp_id = 1,procData.Rehire_Date=ISNULL(calcData.rehireDate,procData.Rehire_Date)
	FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
		   JOIN #tmp_final_data calcData ON procData.Employee_Accrual_Id = calcData.employeeaccrualid
											AND calcData.employeeaccrualid IS NOT NULL
	WHERE  procData.is_deleted = 0
		   AND YEAR(calcData.lastWorkedDate) = (   SELECT CASE WHEN iteration = 1
																	AND prev_data = 1 THEN
																   preyear
															   ELSE curyear
														  END
												   FROM   #tmpyear
											   )
		   AND NOT EXISTS (   SELECT 1
							  FROM   #tmpyear
							  WHERE  iteration = 1
									 AND prev_data = 1
						  );
SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;
=======
      UPDATE procData
      SET    Total_Worked_Hours = IIF(calcData.isrehire = 1, calcData.totalworkedhours, procData.total_worked_hours
                                                                                        + calcData.totalworkedhours),
             Total_Sick_Time_Availble = IIF(rle.front_load_hours > 0, rle.front_load_hours, IIF(calcData.isrehire = 0, IIF((procData.total_sick_time_availble
                                                                                                                            + calcData.totalsicktimeavailable
                                                                                                                            + prevyearsicktimeavailable) > calcData.max_accrual_per_year
                                                                                                                           AND calcData.max_accrual_per_year > 0
                                                                                                                           AND (procData.total_sick_time_availble
                                                                                                                                + calcData.totalsicktimeavailable) < calcData.max_accrual_per_year,
                                                                                                                                                  procData.total_sick_time_availble + (
                                                                                                                                                  calcData.max_accrual_per_year -
                                                                                                                                                  (procData.total_sick_time_availble
                                                                                                                                                   + prevyearsicktimeavailable)),
                                                                                                                       IIF(
                                                                                                                       (
                                                                                                                       procData.total_sick_time_availble
                                                                                                                       + calcData.totalsicktimeavailable) >
                                                                                                                       calcData.max_accrual_per_year
                                                                                                                       AND
                                                                                                                       calcData.max_accrual_per_year > 0,
                                                                                                                       calcData.max_accrual_per_year, procData.total_sick_time_availble
                                                                                                                                                      +
                                                                                                                                                  calcData.totalsicktimeavailable)),
  calcData.totalsicktimeavailable)),
  Total_Sick_Time_Taken = IIF(calcData.isrehire = 0, procData.total_sick_time_taken
  + calcData.totalsicktimetaken, calcData.totalsicktimetaken),
  prev_year_sick_time_available = IIF(rle.front_load_hours > 0, 0, IIF(calcData.isrehire = 0, procData.prev_year_sick_time_available, 0)),
  Last_Worked_Date = calcData.lastworkeddate,
  Last_Paid_Date = calcData.lastpaiddate,
  Num_Worked_Days = calcData.employeeworkdays,
  Last_Run_Date = GETDATE(),
  Is_Eligible = IIF(ISNULL(rle.isforceeligibility, 0) = 1, 1, iseligible),
  partial_hours = IIF(calcData.isrehire = 1, 0, procdata.partial_hours),
  rule_id = calcData.rule_id,
  processed_week_number = @V_Week_number,
  tmp_id = 1,
  procData.Rehire_Date = ISNULL(calcData.rehiredate, procData.rehire_date)
  FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
  JOIN #tmp_final_data calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
  AND calcData.employeeaccrualid IS NOT NULL
  JOIN #tmp_sick_accrual_rule rle ON procData.rule_id = rle.rule_id
  AND (procData.eor_employee_id = rle.eoremployeeid
  OR rle.eoremployeeid = 0)
  AND (procData.client_id = rle.clientid
  OR rle.clientid = 0)
  AND calcData.rule_id = rle.rule_id
  WHERE  procData.is_deleted = 0
  AND YEAR(calcData.lastworkeddate) = (SELECT CASE
  WHEN iteration = 1
  AND prev_data = 1 THEN
  preyear
  ELSE
  curyear
  END
  FROM   #tmpyear)
  AND NOT EXISTS (SELECT 1
  FROM   #tmpyear
  WHERE  iteration = 1
  AND prev_data = 1);
>>>>>>> f751487e55... 3714 updated changes

<<<<<<< HEAD
      /*Partial Houors 1**********************************************************************************************************************************/
      UPDATE procData
      SET    procData.Total_Sick_Time_Availble = IIF(rle.front_load_hours > 0, rle.front_load_hours, IIF(procData.total_sick_time_availble
                                                                                                         + procData.prev_year_sick_time_available
                                                                                                         + procData.partial_hours <= ISNULL(warncap.max_accrual_per_year, rle.max_accrual_per_year),
                                                                                                            procData.total_sick_time_availble
                                                                                                            + procData.partial_hours,
                                                                                                                                                IIF(procData.total_sick_time_availble
                                                                                                                                                    + procData.prev_year_sick_time_available
                                                                                                                                                    + procData.partial_hours >
                                                                                                                                                    ISNULL(warncap.max_accrual_per_year,
                                                                                                                                                    rle.max_accrual_per_year)
                                                                                                                                                    AND procData.total_sick_time_availble
                                                                                                                                                        + procData.prev_year_sick_time_available <
                                                                                                            ISNULL(warncap.max_accrual_per_year, rle.max_accrual_per_year),
                                                                                                                                                procData.total_sick_time_availble +
                                                                                                                                                (ISNULL(warncap.max_accrual_per_year,
                                                                                                                                                 rle.max_accrual_per_year) -
                                                                                                                                                 (procData.total_sick_time_availble
                                                                                                                                                 + procData.prev_year_sick_time_available)),
                                                                                                            ISNULL (warncap.max_accrual_per_year, rle.max_accrual_per_year))))
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_sick_accrual_rule rle ON rle.rule_id = procData.rule_id
                                                AND rle.is_deleted = 0
                                                AND rle.is_active = 1
                                                AND (procData.client_id = rle.clientid
                                                      OR rle.clientid = 0)
                                                AND (procData.eor_employee_id = rle.eoremployeeid
                                                      OR rle.eoremployeeid = 0)
             LEFT JOIN #tmp_client_cap warncap ON procData.client_id = warncap.client_id
                                                  AND procData.rule_id = warncap.rule_id
             JOIN #tmp_final_data calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
                                              AND calcData.employeeaccrualid IS NOT NULL
      WHERE  procData.is_deleted = 0
             AND YEAR(calcData.lastworkeddate) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
                                                             preyear
                                                           ELSE
                                                             curyear
                                                         END
                                                  FROM   #tmpyear)
             AND NOT EXISTS (SELECT 1
                             FROM   #tmpyear
                             WHERE  iteration = 1
                                    AND prev_data = 1)
             AND ISNULL(procData.partial_hours, 0) > 0
             AND (procData.total_sick_time_availble
                  + procData.prev_year_sick_time_available) < ISNULL(warncap.max_accrual_per_year, rle.max_accrual_per_year)
=======
/*Partial Houors 1**********************************************************************************************************************************/
UPDATE procData SET procData.Total_Sick_Time_Availble=IIF(ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year)=0,procData.Total_Sick_Time_Availble+procData.partial_hours,IIF(procData.Total_Sick_Time_Availble+procData.prev_year_sick_time_available+procData.partial_hours<=ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year),procData.Total_Sick_Time_Availble+procData.partial_hours,
IIF(procData.Total_Sick_Time_Availble+procData.prev_year_sick_time_available+procData.partial_hours>ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year)
AND procData.Total_Sick_Time_Availble+procData.prev_year_sick_time_available<ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year),
procData.Total_Sick_Time_Availble+(ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year)-(procData.Total_Sick_Time_Availble+procData.prev_year_sick_time_available)),
ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year))))
	FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
      JOIN      #tmp_sick_accrual_rule rle ON rle.rule_id = procData.rule_id
                                                      AND rle.is_deleted = 0 AND rle.Is_Active=1
	  LEFT JOIN #tmp_client_cap warncap ON procData.Client_Id=warncap.client_id AND procData.rule_id=warncap.rule_id
		   JOIN #tmp_final_data calcData ON procData.Employee_Accrual_Id = calcData.employeeaccrualid
											AND calcData.employeeaccrualid IS NOT NULL
	WHERE  procData.is_deleted = 0
		   AND YEAR(calcData.lastWorkedDate) = (   SELECT CASE WHEN iteration = 1
																	AND prev_data = 1 THEN
																   preyear
															   ELSE curyear
														  END
												   FROM   #tmpyear
											   )
		   AND NOT EXISTS (   SELECT 1
							  FROM   #tmpyear
							  WHERE  iteration = 1
									 AND prev_data = 1
						  ) AND ISNULL(procData.partial_hours,0)>0
						  AND (procData.Total_Sick_Time_Availble+procData.prev_year_sick_time_available)<ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year)
>>>>>>> 16b1677131... revert 3714
||||||| parent of f751487e55... 3714 updated changes
/*Partial Houors 1**********************************************************************************************************************************/
UPDATE procData SET procData.Total_Sick_Time_Availble=IIF(ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year)=0,procData.Total_Sick_Time_Availble+procData.partial_hours,IIF(procData.Total_Sick_Time_Availble+procData.prev_year_sick_time_available+procData.partial_hours<=ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year),procData.Total_Sick_Time_Availble+procData.partial_hours,
IIF(procData.Total_Sick_Time_Availble+procData.prev_year_sick_time_available+procData.partial_hours>ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year)
AND procData.Total_Sick_Time_Availble+procData.prev_year_sick_time_available<ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year),
procData.Total_Sick_Time_Availble+(ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year)-(procData.Total_Sick_Time_Availble+procData.prev_year_sick_time_available)),
ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year))))
	FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
      JOIN      #tmp_sick_accrual_rule rle ON rle.rule_id = procData.rule_id
                                                      AND rle.is_deleted = 0 AND rle.Is_Active=1
	  LEFT JOIN #tmp_client_cap warncap ON procData.Client_Id=warncap.client_id AND procData.rule_id=warncap.rule_id
		   JOIN #tmp_final_data calcData ON procData.Employee_Accrual_Id = calcData.employeeaccrualid
											AND calcData.employeeaccrualid IS NOT NULL
	WHERE  procData.is_deleted = 0
		   AND YEAR(calcData.lastWorkedDate) = (   SELECT CASE WHEN iteration = 1
																	AND prev_data = 1 THEN
																   preyear
															   ELSE curyear
														  END
												   FROM   #tmpyear
											   )
		   AND NOT EXISTS (   SELECT 1
							  FROM   #tmpyear
							  WHERE  iteration = 1
									 AND prev_data = 1
						  ) AND ISNULL(procData.partial_hours,0)>0
						  AND (procData.Total_Sick_Time_Availble+procData.prev_year_sick_time_available)<ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year)
=======
      SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;

      /*Partial Houors 1**********************************************************************************************************************************/
      UPDATE procData
      SET    procData.Total_Sick_Time_Availble = IIF(rle.front_load_hours > 0, rle.front_load_hours, IIF(ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year)=0,procData.Total_Sick_Time_Availble+procData.partial_hours,
																								      IIF(procData.total_sick_time_availble
                                                                                                         + procData.prev_year_sick_time_available
                                                                                                         + procData.partial_hours <= ISNULL(warncap.max_accrual_per_year, rle.max_accrual_per_year),
                                                                                                            procData.total_sick_time_availble
                                                                                                            + procData.partial_hours,
                                                                                                                                                IIF(procData.total_sick_time_availble
                                                                                                                                                    + procData.prev_year_sick_time_available
                                                                                                                                                    + procData.partial_hours >
                                                                                                                                                    ISNULL(warncap.max_accrual_per_year,
                                                                                                                                                    rle.max_accrual_per_year)
                                                                                                                                                    AND procData.total_sick_time_availble
                                                                                                                                                        + procData.prev_year_sick_time_available <
                                                                                                            ISNULL(warncap.max_accrual_per_year, rle.max_accrual_per_year),
                                                                                                                                                procData.total_sick_time_availble +
                                                                                                                                                (ISNULL(warncap.max_accrual_per_year,
                                                                                                                                                 rle.max_accrual_per_year) -
                                                                                                                                                 (procData.total_sick_time_availble
                                                                                                                                                 + procData.prev_year_sick_time_available)),
                                                                                                            ISNULL (warncap.max_accrual_per_year, rle.max_accrual_per_year)))))
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_sick_accrual_rule rle ON rle.rule_id = procData.rule_id
                                                AND rle.is_deleted = 0
                                                AND rle.is_active = 1
                                                AND (procData.client_id = rle.clientid
                                                      OR rle.clientid = 0)
                                                AND (procData.eor_employee_id = rle.eoremployeeid
                                                      OR rle.eoremployeeid = 0)
             LEFT JOIN #tmp_client_cap warncap ON procData.client_id = warncap.client_id
                                                  AND procData.rule_id = warncap.rule_id
             JOIN #tmp_final_data calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
                                              AND calcData.employeeaccrualid IS NOT NULL
      WHERE  procData.is_deleted = 0
             AND YEAR(calcData.lastworkeddate) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
                                                             preyear
                                                           ELSE
                                                             curyear
                                                         END
                                                  FROM   #tmpyear)
             AND NOT EXISTS (SELECT 1
                             FROM   #tmpyear
                             WHERE  iteration = 1
                                    AND prev_data = 1)
             AND ISNULL(procData.partial_hours, 0) > 0
             AND (procData.total_sick_time_availble
                  + procData.prev_year_sick_time_available) < ISNULL(warncap.max_accrual_per_year, rle.max_accrual_per_year)
>>>>>>> f751487e55... 3714 updated changes

<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
      SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;
||||||| parent of 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time
UPDATE procData SET procData.Total_Sick_Time_Availble=IIF(procData.Total_Sick_Time_Availble+procData.prev_year_sick_time_available+procData.partial_hours<=ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year),procData.Total_Sick_Time_Availble+procData.partial_hours,
IIF(procData.Total_Sick_Time_Availble+procData.prev_year_sick_time_available+procData.partial_hours>ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year)
AND procData.Total_Sick_Time_Availble+procData.prev_year_sick_time_available<ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year),
procData.Total_Sick_Time_Availble+(ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year)-(procData.Total_Sick_Time_Availble+procData.prev_year_sick_time_available)),
ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year)))
	FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
      JOIN      #tmp_sick_accrual_rule rle ON rle.rule_id = procData.rule_id
                                                      AND rle.is_deleted = 0 AND rle.Is_Active=1
	  LEFT JOIN #tmp_client_cap warncap ON procData.Client_Id=warncap.client_id AND procData.rule_id=warncap.rule_id
		   JOIN #tmp_final_data calcData ON procData.Employee_Accrual_Id = calcData.employeeaccrualid
											AND calcData.employeeaccrualid IS NOT NULL
	WHERE  procData.is_deleted = 0
		   AND YEAR(calcData.lastWorkedDate) = (   SELECT CASE WHEN iteration = 1
																	AND prev_data = 1 THEN
																   preyear
															   ELSE curyear
														  END
												   FROM   #tmpyear
											   )
		   AND NOT EXISTS (   SELECT 1
							  FROM   #tmpyear
							  WHERE  iteration = 1
									 AND prev_data = 1
						  ) AND ISNULL(procData.partial_hours,0)<0
/***************************************************************************************************************************************************/      
=======
      UPDATE procData
<<<<<<< HEAD
      SET    procData.partial_hours = ((procData.total_worked_hours / IIF(ISNULL(warncap.accrual_min_hours, rle.accrual_min_hours) != 0, ISNULL(warncap.accrual_min_hours, rle.accrual_min_hours), 1)) -
                                              procData.total_sick_time_availble)
||||||| parent of a02213c5d9... re 3714 sick Time Changes Moved to red gate folder
      SET    Total_Worked_Hours = IIF(calcData.isrehire = 1, calcData.totalworkedhours, procData.total_worked_hours
                                                                                        + calcData.totalworkedhours),
             Total_Sick_Time_Availble = IIF(calcData.isrehire = 0, IIF(calcData.max_accrual_per_year > 0
                                                                       AND calcData.max_accrual_per_year < (procData.total_sick_time_availble
                                                                                                            + calcData.totalsicktimeavailable), max_accrual_per_year, (procData.total_sick_time_availble
                                                                                                                                                                       +
                                        calcData.totalsicktimeavailable)),
                                        IIF(
                                                                   calcData.max_accrual_per_year > 0
                                                                   AND calcData.max_accrual_per_year < calcData.totalsicktimeavailable, max_accrual_per_year, calcData.totalsicktimeavailable)),
             Total_Sick_Time_Taken = IIF(calcData.isrehire = 0, procData.total_sick_time_taken
                                                                + calcData.totalsicktimetaken, calcData.totalsicktimetaken),
             Last_Worked_Date = calcData.lastworkeddate,
             Last_Paid_Date = calcData.lastpaiddate,
             Num_Worked_Days = calcData.employeeworkdays,
             Last_Run_Date = GETDATE(),
             Is_Eligible = calcData.iseligible,
             --partial_hours = calcData.partialHours ,
             partial_hours = 0,
             rule_id = calcData.rule_id,
             processed_week_number = @V_Week_number,
             tmp_id = 1
=======
      SET    Total_Worked_Hours = IIF(calcData.isrehire = 1, calcData.totalworkedhours, procData.total_worked_hours
                                                                                        + calcData.totalworkedhours),
             prev_year_sick_time_available = IIF(calcData.isrehire = 0, procData.prev_year_sick_time_available, 0),
             Total_Sick_Time_Availble = IIF(calcData.isrehire = 0, IIF(calcData.max_accrual_per_year > 0
                                                                       AND calcData.max_accrual_per_year < (procData.total_sick_time_availble
                                                                                                            + calcData.totalsicktimeavailable), max_accrual_per_year, (procData.total_sick_time_availble
                                                                                                                                                                       +
                                        calcData.totalsicktimeavailable)),
                                        IIF(
                                                                   calcData.max_accrual_per_year > 0
                                                                   AND calcData.max_accrual_per_year < calcData.totalsicktimeavailable, max_accrual_per_year, calcData.totalsicktimeavailable)),
             Total_Sick_Time_Taken = IIF(calcData.isrehire = 0, procData.total_sick_time_taken
                                                                + calcData.totalsicktimetaken, calcData.totalsicktimetaken),
             Last_Worked_Date = calcData.lastworkeddate,
             Last_Paid_Date = calcData.lastpaiddate,
             Num_Worked_Days = calcData.employeeworkdays,
             Last_Run_Date = GETDATE(),
             Is_Eligible = calcData.iseligible,
             --partial_hours = calcData.partialHours ,
             partial_hours = 0,
             rule_id = calcData.rule_id,
             processed_week_number = @V_Week_number,
             tmp_id = 1
>>>>>>> a02213c5d9... re 3714 sick Time Changes Moved to red gate folder
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_sick_accrual_rule rle ON rle.rule_id = procData.rule_id
                                                AND rle.is_deleted = 0
                                                AND rle.is_active = 1
                                                AND (procData.client_id = rle.clientid
                                                      OR rle.clientid = 0)
                                                AND (procData.eor_employee_id = rle.eoremployeeid
                                                      OR rle.eoremployeeid = 0)
             LEFT JOIN #tmp_client_cap warncap ON procData.client_id = warncap.client_id
                                                  AND procData.rule_id = warncap.rule_id
             JOIN #tmp_final_data calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
                                              AND calcData.employeeaccrualid IS NOT NULL
      WHERE  procData.is_deleted = 0
             AND YEAR(calcData.lastworkeddate) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
                                                             preyear
                                                           ELSE
                                                             curyear
                                                         END
                                                  FROM   #tmpyear)
             AND NOT EXISTS (SELECT 1
                             FROM   #tmpyear
                             WHERE  iteration = 1
                                    AND prev_data = 1);
||||||| parent of 16b1677131... revert 3714
      UPDATE procData
      SET    procData.partial_hours = ((procData.total_worked_hours / IIF(ISNULL(warncap.accrual_min_hours, rle.accrual_min_hours) != 0, ISNULL(warncap.accrual_min_hours, rle.accrual_min_hours), 1)) -
                                              procData.total_sick_time_availble)
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_sick_accrual_rule rle ON rle.rule_id = procData.rule_id
                                                AND rle.is_deleted = 0
                                                AND rle.is_active = 1
                                                AND (procData.client_id = rle.clientid
                                                      OR rle.clientid = 0)
                                                AND (procData.eor_employee_id = rle.eoremployeeid
                                                      OR rle.eoremployeeid = 0)
             LEFT JOIN #tmp_client_cap warncap ON procData.client_id = warncap.client_id
                                                  AND procData.rule_id = warncap.rule_id
             JOIN #tmp_final_data calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
                                              AND calcData.employeeaccrualid IS NOT NULL
      WHERE  procData.is_deleted = 0
             AND YEAR(calcData.lastworkeddate) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
                                                             preyear
                                                           ELSE
                                                             curyear
                                                         END
                                                  FROM   #tmpyear)
             AND NOT EXISTS (SELECT 1
                             FROM   #tmpyear
                             WHERE  iteration = 1
                                    AND prev_data = 1);
=======
	UPDATE procData SET procData.partial_hours=((procData.Total_Worked_Hours/IIF(ISNULL(warncap.Accrual_Min_Hours,rle.Accrual_Min_Hours)!=0,ISNULL(warncap.Accrual_Min_Hours,rle.Accrual_Min_Hours),1))-procData.Total_Sick_Time_Availble)
	FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
      JOIN      #tmp_sick_accrual_rule rle ON rle.rule_id = procData.rule_id
                                                      AND rle.is_deleted = 0 AND rle.Is_Active=1
	  LEFT JOIN #tmp_client_cap warncap ON procData.Client_Id=warncap.client_id AND procData.rule_id=warncap.rule_id
		   JOIN #tmp_final_data calcData ON procData.Employee_Accrual_Id = calcData.employeeaccrualid
											AND calcData.employeeaccrualid IS NOT NULL
	WHERE  procData.is_deleted = 0
		   AND YEAR(calcData.lastWorkedDate) = (   SELECT CASE WHEN iteration = 1
																	AND prev_data = 1 THEN
																   preyear
															   ELSE curyear
														  END
												   FROM   #tmpyear
											   )
		   AND NOT EXISTS (   SELECT 1
							  FROM   #tmpyear
							  WHERE  iteration = 1
									 AND prev_data = 1
						  );
>>>>>>> 16b1677131... revert 3714
||||||| parent of f751487e55... 3714 updated changes
	UPDATE procData SET procData.partial_hours=((procData.Total_Worked_Hours/IIF(ISNULL(warncap.Accrual_Min_Hours,rle.Accrual_Min_Hours)!=0,ISNULL(warncap.Accrual_Min_Hours,rle.Accrual_Min_Hours),1))-procData.Total_Sick_Time_Availble)
	FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
      JOIN      #tmp_sick_accrual_rule rle ON rle.rule_id = procData.rule_id
                                                      AND rle.is_deleted = 0 AND rle.Is_Active=1
	  LEFT JOIN #tmp_client_cap warncap ON procData.Client_Id=warncap.client_id AND procData.rule_id=warncap.rule_id
		   JOIN #tmp_final_data calcData ON procData.Employee_Accrual_Id = calcData.employeeaccrualid
											AND calcData.employeeaccrualid IS NOT NULL
	WHERE  procData.is_deleted = 0
		   AND YEAR(calcData.lastWorkedDate) = (   SELECT CASE WHEN iteration = 1
																	AND prev_data = 1 THEN
																   preyear
															   ELSE curyear
														  END
												   FROM   #tmpyear
											   )
		   AND NOT EXISTS (   SELECT 1
							  FROM   #tmpyear
							  WHERE  iteration = 1
									 AND prev_data = 1
						  );
=======
      UPDATE procData
      SET    procData.partial_hours = ((procData.total_worked_hours / IIF(ISNULL(warncap.accrual_min_hours, rle.accrual_min_hours) != 0, ISNULL(warncap.accrual_min_hours, rle.accrual_min_hours), 1)) -
                                              procData.total_sick_time_availble)
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_sick_accrual_rule rle ON rle.rule_id = procData.rule_id
                                                AND rle.is_deleted = 0
                                                AND rle.is_active = 1
                                                AND (procData.client_id = rle.clientid
                                                      OR rle.clientid = 0)
                                                AND (procData.eor_employee_id = rle.eoremployeeid
                                                      OR rle.eoremployeeid = 0)
             LEFT JOIN #tmp_client_cap warncap ON procData.client_id = warncap.client_id
                                                  AND procData.rule_id = warncap.rule_id
             JOIN #tmp_final_data calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
                                              AND calcData.employeeaccrualid IS NOT NULL
      WHERE  procData.is_deleted = 0
             AND YEAR(calcData.lastworkeddate) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
                                                             preyear
                                                           ELSE
                                                             curyear
                                                         END
                                                  FROM   #tmpyear)
             AND NOT EXISTS (SELECT 1
                             FROM   #tmpyear
                             WHERE  iteration = 1
                                    AND prev_data = 1);
>>>>>>> f751487e55... 3714 updated changes
||||||| parent of 5a82e4faf2... re #3714 Changes for Client Employee sick time
	UPDATE procData
	SET    Total_Worked_Hours = IIF(calcData.isRehire = 1 ,
									calcData.totalworkedhours,
									procData.Total_Worked_Hours
									+ calcData.totalworkedhours) ,
		   Total_Sick_Time_Availble = IIF(calcData.isRehire = 0 ,
										  IIF(
											  ( procData.Total_Sick_Time_Availble
												+ calcData.totalsicktimeavailable
												+ prevyearsicktimeavailable
											  ) > calcData.Max_Accrual_Per_Year
											  AND calcData.Max_Accrual_Per_Year > 0
											  AND ( procData.Total_Sick_Time_Availble
													+ calcData.totalsicktimeavailable
												  ) < calcData.Max_Accrual_Per_Year ,
											  procData.Total_Sick_Time_Availble+(calcData.Max_Accrual_Per_Year-
											  ( procData.Total_Sick_Time_Availble
												+ prevyearsicktimeavailable
											  )),
											  IIF(
												  ( procData.Total_Sick_Time_Availble
													+ calcData.totalsicktimeavailable
												  ) > calcData.Max_Accrual_Per_Year
												  AND calcData.Max_Accrual_Per_Year > 0 ,
												  calcData.Max_Accrual_Per_Year,
												  procData.Total_Sick_Time_Availble
												  + calcData.totalsicktimeavailable)),
										  calcData.totalsicktimeavailable) ,
		   Total_Sick_Time_Taken = IIF(calcData.isRehire = 0 ,
									   procData.Total_Sick_Time_Taken
									   + calcData.totalsicktimetaken,
									   calcData.totalsicktimetaken) ,
		   prev_year_sick_time_available = IIF(calcData.isRehire = 0 ,
											   procData.prev_year_sick_time_available,
											   0) ,
		   Last_Worked_Date = calcData.lastWorkedDate ,
		   Last_Paid_Date = calcData.lastPaidDate ,
		   Num_Worked_Days = calcData.employeeworkdays ,
		   Last_Run_Date = GETDATE() ,
		   Is_Eligible = calcData.isEligible ,
		   partial_hours = IIF(calcData.isRehire = 1 ,0,procdata.partial_hours) ,
		   rule_id = calcData.Rule_Id ,
		   processed_week_number = @V_Week_number ,
		   tmp_id = 1,procData.Rehire_Date=ISNULL(calcData.rehireDate,procData.Rehire_Date)
	FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
		   JOIN #tmp_final_data calcData ON procData.Employee_Accrual_Id = calcData.employeeaccrualid
											AND calcData.employeeaccrualid IS NOT NULL
	WHERE  procData.is_deleted = 0
		   AND YEAR(calcData.lastWorkedDate) = (   SELECT CASE WHEN iteration = 1
																	AND prev_data = 1 THEN
																   preyear
															   ELSE curyear
														  END
												   FROM   #tmpyear
											   )
		   AND NOT EXISTS (   SELECT 1
							  FROM   #tmpyear
							  WHERE  iteration = 1
									 AND prev_data = 1
						  );
SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;

/*Partial Houors 1**********************************************************************************************************************************/
UPDATE procData SET procData.Total_Sick_Time_Availble=IIF(ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year)=0,procData.Total_Sick_Time_Availble+procData.partial_hours,IIF(procData.Total_Sick_Time_Availble+procData.prev_year_sick_time_available+procData.partial_hours<=ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year),procData.Total_Sick_Time_Availble+procData.partial_hours,
IIF(procData.Total_Sick_Time_Availble+procData.prev_year_sick_time_available+procData.partial_hours>ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year)
AND procData.Total_Sick_Time_Availble+procData.prev_year_sick_time_available<ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year),
procData.Total_Sick_Time_Availble+(ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year)-(procData.Total_Sick_Time_Availble+procData.prev_year_sick_time_available)),
ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year))))
	FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
      JOIN      #tmp_sick_accrual_rule rle ON rle.rule_id = procData.rule_id
                                                      AND rle.is_deleted = 0 AND rle.Is_Active=1
	  LEFT JOIN #tmp_client_cap warncap ON procData.Client_Id=warncap.client_id AND procData.rule_id=warncap.rule_id
		   JOIN #tmp_final_data calcData ON procData.Employee_Accrual_Id = calcData.employeeaccrualid
											AND calcData.employeeaccrualid IS NOT NULL
	WHERE  procData.is_deleted = 0
		   AND YEAR(calcData.lastWorkedDate) = (   SELECT CASE WHEN iteration = 1
																	AND prev_data = 1 THEN
																   preyear
															   ELSE curyear
														  END
												   FROM   #tmpyear
											   )
		   AND NOT EXISTS (   SELECT 1
							  FROM   #tmpyear
							  WHERE  iteration = 1
									 AND prev_data = 1
						  ) AND ISNULL(procData.partial_hours,0)>0
						  AND (procData.Total_Sick_Time_Availble+procData.prev_year_sick_time_available)<ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year)
=======
||||||| parent of 92c9a47a30... re #3714 Fixed Issues
      -- Update Existing Processed Data
=======
      SELECT calcData.rehiredate,
             calcData.isrehire,
             calcData.partialhours,
             calcData.iseligible,
             calcData.prevyearsicktimeavailable,
             calcData.currenttotal,
             calcData.max_accrual_per_year AS calcData_max_accrual_per_year,
             calcData.totalsicktimetaken,
             calcData.lastpaiddate,
             calcData.lastworkeddate,
             calcData.employeeworkdays,
             calcData.totalsicktimeavailable,
             calcData.totalworkedhours,
             calcData.city AS calcData_city,
             calcData.workstate,
             calcData.rule_id AS calcData_rule_id,
             calcData.clientid AS calcData_clientid,
             calcData.eoremployeeid AS calcData_eoremployeeid,
             calcData.employeeaccrualid AS calcData_employeeaccrualid,
             procData.total_worked_hours,
             procData.total_sick_time_availble,
             procData.total_sick_time_taken,
             procData.prev_year_sick_time_available,
             procData.partial_hours,
             procData.employee_accrual_id AS procData_employeeaccrualid,
             procData.rule_id AS procData_rule_id,
             procData.eor_employee_id AS procData_eoremployeeid,
             procData.client_id AS procData_clientid,
             rle.rule_id AS rle_rule_id,
             rle.state,
             rle.city AS rle_city,
             rle.effective_date,
             rle.employee_min_work_hours,
             rle.employee_min_work_days,
             rle.employee_min_weekly_work_hours,
             rle.min_employees_count,
             rle.max_employee_count,
             rle.accrual_min_hours,
             rle.accrual_rate,
             rle.max_accrual_per_year AS rle_max_accrual_per_year,
             rle.is_balance_carry_over,
             rle.is_payout,
             rle.is_carry_on_rehire,
             rle.rehired_days,
             rle.wait_period_days,
             rle.is_show_on_check_stub,
             rle.balance_carry_over_cap,
             rle.available_balance_cap,
             rle.front_load_hours,
             rle.is_active,
             rle.is_deleted,
             rle.clientid AS rle_clientid,
             rle.eoremployeeid AS rle_eoremployeeid,
             rle.isforceeligibility,
             ISNULL(rle.client_sick_time_rule_id, 0) AS client_sick_time_rule_id,
             ISNULL(rle.client_employee_sick_time_accrual_id, 0) AS client_employee_sick_time_accrual_id
      INTO   #tmp_final_sick_Data
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
      JOIN   #tmp_final_data calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
                                         AND calcData.employeeaccrualid IS NOT NULL
      JOIN   #tmp_sick_accrual_rule rle ON procData.rule_id = rle.rule_id
                                           AND ((procData.eor_employee_id = rle.eoremployeeid
                                                 AND procData.client_id = rle.clientid
                                                 AND rle.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp a rule
                                                 OR (procData.client_id = rle.clientid
                                                     AND rle.client_sick_time_rule_id IS NOT NULL) -- Client a rule
                                                 OR (rle.eoremployeeid IS NULL
                                                     AND rle.clientid IS NULL))-- Standard a rule
                                           AND calcData.rule_id = rle.rule_id
      WHERE  procData.is_deleted = 0

      SELECT rehiredate,
             isrehire,
             partialhours,
             iseligible,
             prevyearsicktimeavailable,
             currenttotal,
             calcdata_max_accrual_per_year,
             totalsicktimetaken,
             lastpaiddate,
             lastworkeddate,
             employeeworkdays,
             CASE
               WHEN totalsicktimeavailable < 0 THEN
                 IIF(totalsicktimeavailable * -1 > calcdata_max_accrual_per_year, -1 * calcdata_max_accrual_per_year, totalsicktimeavailable)
               ELSE
                 totalsicktimeavailable
             END AS totalsicktimeavailable,
             totalworkedhours,
             calcdata_city,
             workstate,
             calcdata_rule_id,
             calcdata_clientid,
             calcdata_eoremployeeid,
             calcdata_employeeaccrualid,
             total_worked_hours,
             total_sick_time_availble,
             total_sick_time_taken,
             prev_year_sick_time_available,
             partial_hours,
             procdata_employeeaccrualid,
             procdata_rule_id,
             procdata_eoremployeeid,
             procdata_clientid,
             rle_rule_id,
             state,
             rle_city,
             effective_date,
             employee_min_work_hours,
             employee_min_work_days,
             employee_min_weekly_work_hours,
             min_employees_count,
             max_employee_count,
             accrual_min_hours,
             accrual_rate,
             rle_max_accrual_per_year,
             is_balance_carry_over,
             is_payout,
             is_carry_on_rehire,
             rehired_days,
             wait_period_days,
             is_show_on_check_stub,
             balance_carry_over_cap,
             available_balance_cap,
             front_load_hours,
             is_active,
             is_deleted,
             rle_clientid,
             rle_eoremployeeid,
             isforceeligibility,
             client_sick_time_rule_id,
             client_employee_sick_time_accrual_id,
             ROW_NUMBER()
               OVER (
                 ORDER BY client_employee_sick_time_accrual_id DESC) AS rowNum
      INTO   #tmp_final_raw_data
      FROM   #tmp_final_sick_Data

      DELETE FROM #tmp_final_raw_data
      WHERE  rownum IN (SELECT     a.rownum
                        FROM       #tmp_final_raw_data a
                        INNER JOIN (SELECT MIN(rownum) AS rowNum,
                                           calcdata_eoremployeeid,
                                           calcdata_clientid,
                                           calcdata_rule_id
                                    FROM   #tmp_final_raw_data
                                    GROUP  BY
                                     calcdata_eoremployeeid,
                                     calcdata_clientid,
                                     calcdata_rule_id
                                    HAVING
                                     COUNT(rle_rule_id) > 1) b ON a.rownum > b.rownum
                                                                  AND a.calcdata_rule_id = b.calcdata_rule_id
                                                                  AND a.calcdata_clientid = b.calcdata_clientid
                                                                  AND b.calcdata_eoremployeeid = a.calcdata_eoremployeeid)

>>>>>>> 92c9a47a30... re #3714 Fixed Issues
      UPDATE procData
      SET    procData.Total_Worked_Hours = IIF(rdata.isrehire = 1, rdata.totalworkedhours, procData.total_worked_hours
                                                                                           + rdata.totalworkedhours),
             procData.Total_Sick_Time_Availble = IIF(rdata.front_load_hours > 0, CASE
                                                                                   WHEN rdata.calcdata_max_accrual_per_year > 0
                                                                                        AND rdata.front_load_hours >= rdata.calcdata_max_accrual_per_year THEN
                                                                                     rdata.calcdata_max_accrual_per_year
                                                                                   ELSE
                                                                                     rdata.front_load_hours
                                                                                 END, IIF(rdata.isrehire = 0, IIF((procData.total_sick_time_availble
                                                                                                                   + rdata.totalsicktimeavailable
                                                                                                                   + prevyearsicktimeavailable) > rdata.calcdata_max_accrual_per_year
                                                                                                                  AND rdata.calcdata_max_accrual_per_year > 0
                                                                                                                  AND (procData.total_sick_time_availble
                                                                                                                       + rdata.totalsicktimeavailable) < rdata.calcdata_max_accrual_per_year,
                                                                                                              procData.total_sick_time_availble + (rdata.calcdata_max_accrual_per_year -
                                                                                                                                                   (procData.total_sick_time_availble
                                                                                                                                                    + prevyearsicktimeavailable)),
                                                                                                              IIF((procData.total_sick_time_availble
                                                                                                                   + rdata.totalsicktimeavailable) > rdata.calcdata_max_accrual_per_year
                                                                                                                  AND rdata.calcdata_max_accrual_per_year > 0, rdata.calcdata_max_accrual_per_year,
                                                                                                              procData.total_sick_time_availble
                                                                                                              + rdata.totalsicktimeavailable)), rdata.totalsicktimeavailable)),
             procData.Total_Sick_Time_Taken = IIF(rdata.isrehire = 0, procData.total_sick_time_taken
                                                                      + rdata.totalsicktimetaken, rdata.totalsicktimetaken),
             procData.prev_year_sick_time_available = IIF(rdata.front_load_hours > 0, 0, IIF(rdata.isrehire = 0, procData.prev_year_sick_time_available, 0)),
             procData.Last_Worked_Date = rData.lastworkeddate,
             procData.Last_Paid_Date = rData.lastpaiddate,
             procData.Num_Worked_Days = rData.employeeworkdays,
             procData.Last_Run_Date = GETDATE(),
             procData.Is_Eligible = IIF(ISNULL(rdata.isforceeligibility, 0) = 1, 1, rdata.iseligible),
             procData.partial_hours = IIF(rdata.isrehire = 1, 0, procData.partial_hours),
             procData.rule_id = calcdata_rule_id,
             procData.processed_week_number = @V_Week_number,
             procData.tmp_id = 1,
             procData.Rehire_Date = ISNULL(rdata.rehiredate, procData.rehire_date)
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
<<<<<<< HEAD
             JOIN #tmp_final_data calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
                                              AND calcData.employeeaccrualid IS NOT NULL
             JOIN #tmp_sick_accrual_rule rle ON procData.rule_id = rle.rule_id
                                                AND ((procData.eor_employee_id = rle.eoremployeeid
                                                      AND procData.client_id = rle.clientid
                                                      AND rle.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp a rule
                                                      OR (procData.client_id = rle.clientid
                                                          AND rle.client_sick_time_rule_id IS NOT NULL) -- Client a rule
                                                      OR (rle.eoremployeeid IS NULL
                                                          AND rle.clientid IS NULL))-- Standard a rule
                                                AND calcData.rule_id = rle.rule_id
      WHERE  procData.is_deleted = 0
             AND YEAR(calcData.lastworkeddate) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
                                                             preyear
                                                           ELSE
                                                             curyear
                                                         END
                                                  FROM   #tmpyear)
             AND NOT EXISTS (SELECT 1
                             FROM   #tmpyear
                             WHERE  iteration = 1
                                    AND prev_data = 1);

      SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;
>>>>>>> 5a82e4faf2... re #3714 Changes for Client Employee sick time

<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
      UPDATE procData
      SET    procData.Total_Sick_Time_Availble = IIF(rle.front_load_hours > 0, rle.front_load_hours, IIF(procData.total_sick_time_availble
                                                                                                         + procData.prev_year_sick_time_available
                                                                                                         + procData.partial_hours <= ISNULL(warncap.max_accrual_per_year, rle.max_accrual_per_year),
                                                                                                            procData.total_sick_time_availble
                                                                                                            + procData.partial_hours,
                                                                                                                                                IIF(procData.total_sick_time_availble
                                                                                                                                                    + procData.prev_year_sick_time_available
                                                                                                                                                    + procData.partial_hours >
                                                                                                                                                    ISNULL(warncap.max_accrual_per_year,
                                                                                                                                                    rle.max_accrual_per_year)
                                                                                                                                                    AND procData.total_sick_time_availble
                                                                                                                                                        + procData.prev_year_sick_time_available <
                                                                                                            ISNULL(warncap.max_accrual_per_year, rle.max_accrual_per_year),
                                                                                                                                                procData.total_sick_time_availble +
                                                                                                                                                (ISNULL(warncap.max_accrual_per_year,
                                                                                                                                                 rle.max_accrual_per_year) -
                                                                                                                                                 (procData.total_sick_time_availble
                                                                                                                                                 + procData.prev_year_sick_time_available)),
                                                                                                            ISNULL (warncap.max_accrual_per_year, rle.max_accrual_per_year))))
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_sick_accrual_rule rle ON rle.rule_id = procData.rule_id
                                                AND rle.is_deleted = 0
                                                AND rle.is_active = 1
                                                AND (procData.client_id = rle.clientid
                                                      OR rle.clientid = 0)
                                                AND (procData.eor_employee_id = rle.eoremployeeid
                                                      OR rle.eoremployeeid = 0)
             LEFT JOIN #tmp_client_cap warncap ON procData.client_id = warncap.client_id
                                                  AND procData.rule_id = warncap.rule_id
             JOIN #tmp_final_data calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
                                              AND calcData.employeeaccrualid IS NOT NULL
      WHERE  procData.is_deleted = 0
             AND YEAR(calcData.lastworkeddate) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
                                                             preyear
                                                           ELSE
                                                             curyear
                                                         END
                                                  FROM   #tmpyear)
             AND NOT EXISTS (SELECT 1
                             FROM   #tmpyear
                             WHERE  iteration = 1
                                    AND prev_data = 1)
             AND ISNULL(procData.partial_hours, 0) < 0
>>>>>>> 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time
||||||| parent of 16b1677131... revert 3714
      UPDATE procData
      SET    procData.Total_Sick_Time_Availble = IIF(rle.front_load_hours > 0, rle.front_load_hours, IIF(procData.total_sick_time_availble
                                                                                                         + procData.prev_year_sick_time_available
                                                                                                         + procData.partial_hours <= ISNULL(warncap.max_accrual_per_year, rle.max_accrual_per_year),
                                                                                                            procData.total_sick_time_availble
                                                                                                            + procData.partial_hours,
                                                                                                                                                IIF(procData.total_sick_time_availble
                                                                                                                                                    + procData.prev_year_sick_time_available
                                                                                                                                                    + procData.partial_hours >
                                                                                                                                                    ISNULL(warncap.max_accrual_per_year,
                                                                                                                                                    rle.max_accrual_per_year)
                                                                                                                                                    AND procData.total_sick_time_availble
                                                                                                                                                        + procData.prev_year_sick_time_available <
                                                                                                            ISNULL(warncap.max_accrual_per_year, rle.max_accrual_per_year),
                                                                                                                                                procData.total_sick_time_availble +
                                                                                                                                                (ISNULL(warncap.max_accrual_per_year,
                                                                                                                                                 rle.max_accrual_per_year) -
                                                                                                                                                 (procData.total_sick_time_availble
                                                                                                                                                 + procData.prev_year_sick_time_available)),
                                                                                                            ISNULL (warncap.max_accrual_per_year, rle.max_accrual_per_year))))
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_sick_accrual_rule rle ON rle.rule_id = procData.rule_id
                                                AND rle.is_deleted = 0
                                                AND rle.is_active = 1
                                                AND (procData.client_id = rle.clientid
                                                      OR rle.clientid = 0)
                                                AND (procData.eor_employee_id = rle.eoremployeeid
                                                      OR rle.eoremployeeid = 0)
             LEFT JOIN #tmp_client_cap warncap ON procData.client_id = warncap.client_id
                                                  AND procData.rule_id = warncap.rule_id
             JOIN #tmp_final_data calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
                                              AND calcData.employeeaccrualid IS NOT NULL
||||||| parent of 92c9a47a30... re #3714 Fixed Issues
             JOIN #tmp_final_data calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
                                              AND calcData.employeeaccrualid IS NOT NULL
             JOIN #tmp_sick_accrual_rule rle ON procData.rule_id = rle.rule_id
                                                AND ((procData.eor_employee_id = rle.eoremployeeid
                                                      AND procData.client_id = rle.clientid
                                                      AND rle.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp a rule
                                                      OR (procData.client_id = rle.clientid
                                                          AND rle.client_sick_time_rule_id IS NOT NULL) -- Client a rule
                                                      OR (rle.eoremployeeid IS NULL
                                                          AND rle.clientid IS NULL))-- Standard a rule
                                                AND calcData.rule_id = rle.rule_id
=======
             JOIN #tmp_final_raw_data rdata ON rdata.procdata_employeeaccrualid = procData.employee_accrual_id
>>>>>>> 92c9a47a30... re #3714 Fixed Issues
      WHERE  procData.is_deleted = 0
             AND YEAR(rdata.lastworkeddate) = (SELECT CASE
                                                        WHEN iteration = 1
                                                             AND prev_data = 1 THEN
                                                          preyear
                                                        ELSE
                                                          curyear
                                                      END
                                               FROM   #tmpyear)
             AND NOT EXISTS (SELECT 1
                             FROM   #tmpyear
                             WHERE  iteration = 1
<<<<<<< HEAD
                                    AND prev_data = 1)
             AND ISNULL(procData.partial_hours, 0) < 0
=======
UPDATE procData SET procData.Total_Sick_Time_Availble=IIF(ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year)=0,procData.Total_Sick_Time_Availble+procData.partial_hours,IIF(procData.Total_Sick_Time_Availble+procData.prev_year_sick_time_available+procData.partial_hours<=ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year),procData.Total_Sick_Time_Availble+procData.partial_hours,
IIF(procData.Total_Sick_Time_Availble+procData.prev_year_sick_time_available+procData.partial_hours>ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year)
AND procData.Total_Sick_Time_Availble+procData.prev_year_sick_time_available<ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year),
procData.Total_Sick_Time_Availble+(ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year)-(procData.Total_Sick_Time_Availble+procData.prev_year_sick_time_available)),
ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year))))
	FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
      JOIN      #tmp_sick_accrual_rule rle ON rle.rule_id = procData.rule_id
                                                      AND rle.is_deleted = 0 AND rle.Is_Active=1
	  LEFT JOIN #tmp_client_cap warncap ON procData.Client_Id=warncap.client_id AND procData.rule_id=warncap.rule_id
		   JOIN #tmp_final_data calcData ON procData.Employee_Accrual_Id = calcData.employeeaccrualid
											AND calcData.employeeaccrualid IS NOT NULL
	WHERE  procData.is_deleted = 0
		   AND YEAR(calcData.lastWorkedDate) = (   SELECT CASE WHEN iteration = 1
																	AND prev_data = 1 THEN
																   preyear
															   ELSE curyear
														  END
												   FROM   #tmpyear
											   )
		   AND NOT EXISTS (   SELECT 1
							  FROM   #tmpyear
							  WHERE  iteration = 1
									 AND prev_data = 1
						  ) AND ISNULL(procData.partial_hours,0)<0
/***************************************************************************************************************************************************/      
>>>>>>> 16b1677131... revert 3714
||||||| parent of f751487e55... 3714 updated changes
UPDATE procData SET procData.Total_Sick_Time_Availble=IIF(ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year)=0,procData.Total_Sick_Time_Availble+procData.partial_hours,IIF(procData.Total_Sick_Time_Availble+procData.prev_year_sick_time_available+procData.partial_hours<=ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year),procData.Total_Sick_Time_Availble+procData.partial_hours,
IIF(procData.Total_Sick_Time_Availble+procData.prev_year_sick_time_available+procData.partial_hours>ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year)
AND procData.Total_Sick_Time_Availble+procData.prev_year_sick_time_available<ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year),
procData.Total_Sick_Time_Availble+(ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year)-(procData.Total_Sick_Time_Availble+procData.prev_year_sick_time_available)),
ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year))))
	FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
      JOIN      #tmp_sick_accrual_rule rle ON rle.rule_id = procData.rule_id
                                                      AND rle.is_deleted = 0 AND rle.Is_Active=1
	  LEFT JOIN #tmp_client_cap warncap ON procData.Client_Id=warncap.client_id AND procData.rule_id=warncap.rule_id
		   JOIN #tmp_final_data calcData ON procData.Employee_Accrual_Id = calcData.employeeaccrualid
											AND calcData.employeeaccrualid IS NOT NULL
	WHERE  procData.is_deleted = 0
		   AND YEAR(calcData.lastWorkedDate) = (   SELECT CASE WHEN iteration = 1
																	AND prev_data = 1 THEN
																   preyear
															   ELSE curyear
														  END
												   FROM   #tmpyear
											   )
		   AND NOT EXISTS (   SELECT 1
							  FROM   #tmpyear
							  WHERE  iteration = 1
									 AND prev_data = 1
						  ) AND ISNULL(procData.partial_hours,0)<0
/***************************************************************************************************************************************************/      
=======
      UPDATE procData
      SET    procData.Total_Sick_Time_Availble = IIF(rle.front_load_hours > 0, rle.front_load_hours, IIF(ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year)=0,procData.Total_Sick_Time_Availble+procData.partial_hours,
																										IIF(procData.total_sick_time_availble
                                                                                                         + procData.prev_year_sick_time_available
                                                                                                         + procData.partial_hours <= ISNULL(warncap.max_accrual_per_year, rle.max_accrual_per_year),
                                                                                                            procData.total_sick_time_availble
                                                                                                            + procData.partial_hours,
                                                                                                                                                IIF(procData.total_sick_time_availble
                                                                                                                                                    + procData.prev_year_sick_time_available
                                                                                                                                                    + procData.partial_hours >
                                                                                                                                                    ISNULL(warncap.max_accrual_per_year,
                                                                                                                                                    rle.max_accrual_per_year)
                                                                                                                                                    AND procData.total_sick_time_availble
                                                                                                                                                        + procData.prev_year_sick_time_available <
                                                                                                            ISNULL(warncap.max_accrual_per_year, rle.max_accrual_per_year),
                                                                                                                                                procData.total_sick_time_availble +
                                                                                                                                                (ISNULL(warncap.max_accrual_per_year,
                                                                                                                                                 rle.max_accrual_per_year) -
                                                                                                                                                 (procData.total_sick_time_availble
                                                                                                                                                 + procData.prev_year_sick_time_available)),
                                                                                                            ISNULL (warncap.max_accrual_per_year, rle.max_accrual_per_year)))))
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_sick_accrual_rule rle ON rle.rule_id = procData.rule_id
                                                AND rle.is_deleted = 0
                                                AND rle.is_active = 1
                                                AND (procData.client_id = rle.clientid
                                                      OR rle.clientid = 0)
                                                AND (procData.eor_employee_id = rle.eoremployeeid
                                                      OR rle.eoremployeeid = 0)
             LEFT JOIN #tmp_client_cap warncap ON procData.client_id = warncap.client_id
                                                  AND procData.rule_id = warncap.rule_id
             JOIN #tmp_final_data calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
                                              AND calcData.employeeaccrualid IS NOT NULL
      WHERE  procData.is_deleted = 0
             AND YEAR(calcData.lastworkeddate) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
                                                             preyear
                                                           ELSE
                                                             curyear
                                                         END
                                                  FROM   #tmpyear)
             AND NOT EXISTS (SELECT 1
                             FROM   #tmpyear
                             WHERE  iteration = 1
                                    AND prev_data = 1)
             AND ISNULL(procData.partial_hours, 0) < 0
>>>>>>> f751487e55... 3714 updated changes
||||||| parent of 5a82e4faf2... re #3714 Changes for Client Employee sick time
	UPDATE procData SET procData.partial_hours=((procData.Total_Worked_Hours/IIF(ISNULL(warncap.Accrual_Min_Hours,rle.Accrual_Min_Hours)!=0,ISNULL(warncap.Accrual_Min_Hours,rle.Accrual_Min_Hours),1))-procData.Total_Sick_Time_Availble)
	FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
      JOIN      #tmp_sick_accrual_rule rle ON rle.rule_id = procData.rule_id
                                                      AND rle.is_deleted = 0 AND rle.Is_Active=1
	  LEFT JOIN #tmp_client_cap warncap ON procData.Client_Id=warncap.client_id AND procData.rule_id=warncap.rule_id
		   JOIN #tmp_final_data calcData ON procData.Employee_Accrual_Id = calcData.employeeaccrualid
											AND calcData.employeeaccrualid IS NOT NULL
	WHERE  procData.is_deleted = 0
		   AND YEAR(calcData.lastWorkedDate) = (   SELECT CASE WHEN iteration = 1
																	AND prev_data = 1 THEN
																   preyear
															   ELSE curyear
														  END
												   FROM   #tmpyear
											   )
		   AND NOT EXISTS (   SELECT 1
							  FROM   #tmpyear
							  WHERE  iteration = 1
									 AND prev_data = 1
						  );
||||||| parent of 92c9a47a30... re #3714 Fixed Issues
                                    AND prev_data = 1);

      SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;
=======
                                    AND prev_data = 1);

      /* -- Update Existing Processed Data*/
      SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;
>>>>>>> 92c9a47a30... re #3714 Fixed Issues

<<<<<<< HEAD
UPDATE procData SET procData.Total_Sick_Time_Availble=IIF(ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year)=0,procData.Total_Sick_Time_Availble+procData.partial_hours,IIF(procData.Total_Sick_Time_Availble+procData.prev_year_sick_time_available+procData.partial_hours<=ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year),procData.Total_Sick_Time_Availble+procData.partial_hours,
IIF(procData.Total_Sick_Time_Availble+procData.prev_year_sick_time_available+procData.partial_hours>ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year)
AND procData.Total_Sick_Time_Availble+procData.prev_year_sick_time_available<ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year),
procData.Total_Sick_Time_Availble+(ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year)-(procData.Total_Sick_Time_Availble+procData.prev_year_sick_time_available)),
ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year))))
	FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
      JOIN      #tmp_sick_accrual_rule rle ON rle.rule_id = procData.rule_id
                                                      AND rle.is_deleted = 0 AND rle.Is_Active=1
	  LEFT JOIN #tmp_client_cap warncap ON procData.Client_Id=warncap.client_id AND procData.rule_id=warncap.rule_id
		   JOIN #tmp_final_data calcData ON procData.Employee_Accrual_Id = calcData.employeeaccrualid
											AND calcData.employeeaccrualid IS NOT NULL
	WHERE  procData.is_deleted = 0
		   AND YEAR(calcData.lastWorkedDate) = (   SELECT CASE WHEN iteration = 1
																	AND prev_data = 1 THEN
																   preyear
															   ELSE curyear
														  END
												   FROM   #tmpyear
											   )
		   AND NOT EXISTS (   SELECT 1
							  FROM   #tmpyear
							  WHERE  iteration = 1
									 AND prev_data = 1
						  ) AND ISNULL(procData.partial_hours,0)<0
/***************************************************************************************************************************************************/      
=======
      /*Partial Houors 1**********************************************************************************************************************************/
||||||| parent of 92c9a47a30... re #3714 Fixed Issues
      /*Partial Houors 1**********************************************************************************************************************************/
=======
>>>>>>> 92c9a47a30... re #3714 Fixed Issues
      UPDATE procData
      SET    procData.Total_Sick_Time_Availble = IIF(rdata.front_load_hours > 0, rdata.front_load_hours, IIF(ISNULL(rdata.rle_max_accrual_per_year, 0) = 0, procData.total_sick_time_availble
                                                                                                                                                            + procData.partial_hours,
                                                                                                                IIF(procData.total_sick_time_availble
                                                                                                                    + procData.prev_year_sick_time_available
                                                                                                                    + procData.partial_hours <=
                                                                                                                    ISNULL(rdata.rle_max_accrual_per_year, 0),
                                                                                                                procData.total_sick_time_availble
                                                                                                                + procData.partial_hours,
                                                                                                                IIF(procData.total_sick_time_availble
                                                                                                                    + procData.prev_year_sick_time_available
                                                                                                                    + procData.partial_hours >
                                                                                                                    ISNULL(rdata.rle_max_accrual_per_year, 0)
                                                                                                                    AND procData.total_sick_time_availble
                                                                                                                        + procData.prev_year_sick_time_available <
                                                                                                                        ISNULL(rdata.rle_max_accrual_per_year, 0),
                                                                                                                procData.total_sick_time_availble + (
                                                                                                                ISNULL(rdata.rle_max_accrual_per_year, 0) - (
                                                                                                                procData.total_sick_time_availble
                                                                                                                + procData.prev_year_sick_time_available)),
                                                                                                                       ISNULL(rdata.rle_max_accrual_per_year, 0)))))
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_final_raw_data rdata ON rdata.procdata_employeeaccrualid = procData.employee_accrual_id
      WHERE  procData.is_deleted = 0
             AND YEAR(rData.lastworkeddate) = (SELECT CASE
                                                        WHEN iteration = 1
                                                             AND prev_data = 1 THEN
                                                          preyear
                                                        ELSE
                                                          curyear
                                                      END
                                               FROM   #tmpyear)
             AND NOT EXISTS (SELECT 1
                             FROM   #tmpyear
                             WHERE  iteration = 1
                                    AND prev_data = 1)
             AND ISNULL(procData.partial_hours, 0) > 0
             AND (procData.total_sick_time_availble
                  + procData.prev_year_sick_time_available) < ISNULL(rdata.rle_max_accrual_per_year, 0)

      UPDATE procData
      SET    procData.partial_hours = ((procData.total_worked_hours / (IIF(ISNULL(rdata.accrual_min_hours, 0) != 0, rdata.accrual_min_hours, 1))) - procData.total_sick_time_availble)
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_final_raw_data rdata ON rdata.procdata_employeeaccrualid = procData.employee_accrual_id
      WHERE  procData.is_deleted = 0
             AND YEAR(rdata.lastworkeddate) = (SELECT CASE
                                                        WHEN iteration = 1
                                                             AND prev_data = 1 THEN
                                                          preyear
                                                        ELSE
                                                          curyear
                                                      END
                                               FROM   #tmpyear)
             AND NOT EXISTS (SELECT 1
                             FROM   #tmpyear
                             WHERE  iteration = 1
                                    AND prev_data = 1);
>>>>>>> 5a82e4faf2... re #3714 Changes for Client Employee sick time

      /***************************************************************************************************************************************************/
      UPDATE procData
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
      SET    Last_Worked_Date = calcData.lastworkeddate,
             Last_Paid_Date = calcData.lastpaiddate,
             Last_Run_Date = GETDATE(),
             procData.prev_year_sick_time_available = CASE
                                                        WHEN calcData.isrehire = 1 THEN
                                                          IIF (sr.is_balance_carry_over = 1
                                                               AND sr.balance_carry_over_cap > 0
                                                               AND (calcData.totalsicktimeavailable - calcData.totalsicktimetaken) >= sr.balance_carry_over_cap, sr.balance_carry_over_cap,
                                                          (calcData.totalsicktimeavailable - calcData.totalsicktimetaken))
                                                        ELSE
                                                          IIF (sr.is_balance_carry_over = 1
                                                               AND sr.balance_carry_over_cap > 0
                                                               AND ((procData.prev_year_sick_time_available
                                                                     + calcData.totalsicktimeavailable) - calcData.totalsicktimetaken) >= sr.balance_carry_over_cap, sr.balance_carry_over_cap,
                                                                 ((procData.prev_year_sick_time_available
                                                                   + calcData.totalsicktimeavailable) - calcData.totalsicktimetaken))
                                                      END,
             tmp_id = 1
||||||| parent of 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time
      SET    procData.prev_year_sick_time_available = CASE
                                                        WHEN calcData.isrehire = 1 THEN
                                                          IIF (sr.is_balance_carry_over = 1
                                                               AND ISNULL(warncap.Balance_Carry_Over_Cap,sr.balance_carry_over_cap) > 0
                                                               AND (calcData.totalsicktimeavailable - calcData.totalsicktimetaken) >= ISNULL(warncap.Balance_Carry_Over_Cap,sr.balance_carry_over_cap), ISNULL(warncap.Balance_Carry_Over_Cap,sr.balance_carry_over_cap),
                                                          (calcData.totalsicktimeavailable - calcData.totalsicktimetaken))
                                                        ELSE
                                                          IIF (sr.is_balance_carry_over = 1
                                                               AND ISNULL(warncap.Balance_Carry_Over_Cap,sr.balance_carry_over_cap) > 0
                                                               AND ((procData.prev_year_sick_time_available
                                                                     + calcData.totalsicktimeavailable) - calcData.totalsicktimetaken) >= ISNULL(warncap.Balance_Carry_Over_Cap,sr.balance_carry_over_cap), ISNULL(warncap.Balance_Carry_Over_Cap,sr.balance_carry_over_cap),
                                                                 ((procData.prev_year_sick_time_available
                                                                   + calcData.totalsicktimeavailable) - calcData.totalsicktimetaken))
                                                      END,
             Last_Worked_Date = IIF(calcData.lastworkeddate > procData.last_worked_date, calcData.lastworkeddate, procData.last_worked_date),
             Last_Paid_Date = calcData.lastpaiddate,
             Num_Worked_Days = calcData.employeeworkdays,
             Last_Run_Date = GETDATE(),
             Is_Eligible = calcData.iseligible,
             tmp_id = 1,procData.Rehire_Date=ISNULL(calcData.rehireDate,procData.Rehire_Date)
=======
      SET    procData.prev_year_sick_time_available = IIF(sr.front_load_hours > 0, 0, CASE
                                                                                        WHEN calcData.isrehire = 1 THEN
                                                                                          IIF (sr.is_balance_carry_over = 1
                                                                                               AND ISNULL(warncap.balance_carry_over_cap, sr.balance_carry_over_cap) > 0
                                                                                               AND (calcData.totalsicktimeavailable - calcData.totalsicktimetaken) >=
                                                                                                   ISNULL(warncap.balance_carry_over_cap, sr.balance_carry_over_cap),
                                                                                                                            ISNULL(warncap.balance_carry_over_cap, sr.balance_carry_over_cap),
                                                                                          (calcData.totalsicktimeavailable -
                                                                                          calcData.totalsicktimetaken))
                                                                                        ELSE
                                                                                          IIF (sr.is_balance_carry_over = 1
                                                                                               AND ISNULL(warncap.balance_carry_over_cap, sr.balance_carry_over_cap) > 0
                                                                                               AND ((procData.prev_year_sick_time_available
                                                                                                     + calcData.totalsicktimeavailable) - calcData.totalsicktimetaken) >=
                                                                                                   ISNULL(warncap.balance_carry_over_cap, sr.balance_carry_over_cap),
                                                                                                 ISNULL(warncap.balance_carry_over_cap, sr.balance_carry_over_cap), (
                                                                                          (procData.prev_year_sick_time_available
                                                                                          + calcData.totalsicktimeavailable) - calcData.totalsicktimetaken))
                                                                                      END),
||||||| parent of 16b1677131... revert 3714
      SET    procData.prev_year_sick_time_available = IIF(sr.front_load_hours > 0, 0, CASE
                                                                                        WHEN calcData.isrehire = 1 THEN
                                                                                          IIF (sr.is_balance_carry_over = 1
                                                                                               AND ISNULL(warncap.balance_carry_over_cap, sr.balance_carry_over_cap) > 0
                                                                                               AND (calcData.totalsicktimeavailable - calcData.totalsicktimetaken) >=
                                                                                                   ISNULL(warncap.balance_carry_over_cap, sr.balance_carry_over_cap),
                                                                                                                            ISNULL(warncap.balance_carry_over_cap, sr.balance_carry_over_cap),
                                                                                          (calcData.totalsicktimeavailable -
                                                                                          calcData.totalsicktimetaken))
                                                                                        ELSE
                                                                                          IIF (sr.is_balance_carry_over = 1
                                                                                               AND ISNULL(warncap.balance_carry_over_cap, sr.balance_carry_over_cap) > 0
                                                                                               AND ((procData.prev_year_sick_time_available
                                                                                                     + calcData.totalsicktimeavailable) - calcData.totalsicktimetaken) >=
                                                                                                   ISNULL(warncap.balance_carry_over_cap, sr.balance_carry_over_cap),
                                                                                                 ISNULL(warncap.balance_carry_over_cap, sr.balance_carry_over_cap), (
                                                                                          (procData.prev_year_sick_time_available
                                                                                          + calcData.totalsicktimeavailable) - calcData.totalsicktimetaken))
                                                                                      END),
=======
      SET    procData.prev_year_sick_time_available = CASE
                                                        WHEN calcData.isrehire = 1 THEN
                                                          IIF (sr.is_balance_carry_over = 1
                                                               AND ISNULL(warncap.Balance_Carry_Over_Cap,sr.balance_carry_over_cap) > 0
                                                               AND (calcData.totalsicktimeavailable - calcData.totalsicktimetaken) >= ISNULL(warncap.Balance_Carry_Over_Cap,sr.balance_carry_over_cap), ISNULL(warncap.Balance_Carry_Over_Cap,sr.balance_carry_over_cap),
                                                          (calcData.totalsicktimeavailable - calcData.totalsicktimetaken))
                                                        ELSE
                                                          IIF (sr.is_balance_carry_over = 1
                                                               AND ISNULL(warncap.Balance_Carry_Over_Cap,sr.balance_carry_over_cap) > 0
                                                               AND ((procData.prev_year_sick_time_available
                                                                     + calcData.totalsicktimeavailable) - calcData.totalsicktimetaken) >= ISNULL(warncap.Balance_Carry_Over_Cap,sr.balance_carry_over_cap), ISNULL(warncap.Balance_Carry_Over_Cap,sr.balance_carry_over_cap),
                                                                 ((procData.prev_year_sick_time_available
                                                                   + calcData.totalsicktimeavailable) - calcData.totalsicktimetaken))
                                                      END,
>>>>>>> 16b1677131... revert 3714
||||||| parent of f751487e55... 3714 updated changes
      SET    procData.prev_year_sick_time_available = CASE
                                                        WHEN calcData.isrehire = 1 THEN
                                                          IIF (sr.is_balance_carry_over = 1
                                                               AND ISNULL(warncap.Balance_Carry_Over_Cap,sr.balance_carry_over_cap) > 0
                                                               AND (calcData.totalsicktimeavailable - calcData.totalsicktimetaken) >= ISNULL(warncap.Balance_Carry_Over_Cap,sr.balance_carry_over_cap), ISNULL(warncap.Balance_Carry_Over_Cap,sr.balance_carry_over_cap),
                                                          (calcData.totalsicktimeavailable - calcData.totalsicktimetaken))
                                                        ELSE
                                                          IIF (sr.is_balance_carry_over = 1
                                                               AND ISNULL(warncap.Balance_Carry_Over_Cap,sr.balance_carry_over_cap) > 0
                                                               AND ((procData.prev_year_sick_time_available
                                                                     + calcData.totalsicktimeavailable) - calcData.totalsicktimetaken) >= ISNULL(warncap.Balance_Carry_Over_Cap,sr.balance_carry_over_cap), ISNULL(warncap.Balance_Carry_Over_Cap,sr.balance_carry_over_cap),
                                                                 ((procData.prev_year_sick_time_available
                                                                   + calcData.totalsicktimeavailable) - calcData.totalsicktimetaken))
                                                      END,
=======
      SET    procData.prev_year_sick_time_available = IIF(sr.front_load_hours > 0, 0, CASE
                                                                                        WHEN calcData.isrehire = 1 THEN
                                                                                          IIF (sr.is_balance_carry_over = 1
                                                                                               AND ISNULL(warncap.balance_carry_over_cap, sr.balance_carry_over_cap) > 0
                                                                                               AND (calcData.totalsicktimeavailable - calcData.totalsicktimetaken) >=
                                                                                                   ISNULL(warncap.balance_carry_over_cap, sr.balance_carry_over_cap),
                                                                                                                            ISNULL(warncap.balance_carry_over_cap, sr.balance_carry_over_cap),
                                                                                          (calcData.totalsicktimeavailable -
                                                                                          calcData.totalsicktimetaken))
                                                                                        ELSE
                                                                                          IIF (sr.is_balance_carry_over = 1
                                                                                               AND ISNULL(warncap.balance_carry_over_cap, sr.balance_carry_over_cap) > 0
                                                                                               AND ((procData.prev_year_sick_time_available
                                                                                                     + calcData.totalsicktimeavailable) - calcData.totalsicktimetaken) >=
                                                                                                   ISNULL(warncap.balance_carry_over_cap, sr.balance_carry_over_cap),
                                                                                                 ISNULL(warncap.balance_carry_over_cap, sr.balance_carry_over_cap), (
                                                                                          (procData.prev_year_sick_time_available
                                                                                          + calcData.totalsicktimeavailable) - calcData.totalsicktimetaken))
                                                                                      END),
>>>>>>> f751487e55... 3714 updated changes
             Last_Worked_Date = IIF(calcData.lastworkeddate > procData.last_worked_date, calcData.lastworkeddate, procData.last_worked_date),
             Last_Paid_Date = calcData.lastpaiddate,
             Num_Worked_Days = calcData.employeeworkdays,
             Last_Run_Date = GETDATE(),
<<<<<<< HEAD
<<<<<<< HEAD
             Is_Eligible = IIF(ISNULL(sr.isforceeligibility, 0) = 1, 1, calcData.iseligible),
             tmp_id = 1,
             procData.Rehire_Date = ISNULL(calcData.rehiredate, procData.rehire_date)
>>>>>>> 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time
||||||| parent of 16b1677131... revert 3714
             Is_Eligible = IIF(ISNULL(sr.isforceeligibility, 0) = 1, 1, calcData.iseligible),
             tmp_id = 1,
             procData.Rehire_Date = ISNULL(calcData.rehiredate, procData.rehire_date)
=======
             Is_Eligible = calcData.iseligible,
             tmp_id = 1,procData.Rehire_Date=ISNULL(calcData.rehireDate,procData.Rehire_Date)
>>>>>>> 16b1677131... revert 3714
||||||| parent of f751487e55... 3714 updated changes
             Is_Eligible = calcData.iseligible,
             tmp_id = 1,procData.Rehire_Date=ISNULL(calcData.rehireDate,procData.Rehire_Date)
=======
             Is_Eligible = IIF(ISNULL(sr.isforceeligibility, 0) = 1, 1, calcData.iseligible),
             tmp_id = 1,
             procData.Rehire_Date = ISNULL(calcData.rehiredate, procData.rehire_date)
>>>>>>> f751487e55... 3714 updated changes
||||||| parent of 5a82e4faf2... re #3714 Changes for Client Employee sick time
      SET    procData.prev_year_sick_time_available = CASE
                                                        WHEN calcData.isrehire = 1 THEN
                                                          IIF (sr.is_balance_carry_over = 1
                                                               AND ISNULL(warncap.Balance_Carry_Over_Cap,sr.balance_carry_over_cap) > 0
                                                               AND (calcData.totalsicktimeavailable - calcData.totalsicktimetaken) >= ISNULL(warncap.Balance_Carry_Over_Cap,sr.balance_carry_over_cap), ISNULL(warncap.Balance_Carry_Over_Cap,sr.balance_carry_over_cap),
                                                          (calcData.totalsicktimeavailable - calcData.totalsicktimetaken))
                                                        ELSE
                                                          IIF (sr.is_balance_carry_over = 1
                                                               AND ISNULL(warncap.Balance_Carry_Over_Cap,sr.balance_carry_over_cap) > 0
                                                               AND ((procData.prev_year_sick_time_available
                                                                     + calcData.totalsicktimeavailable) - calcData.totalsicktimetaken) >= ISNULL(warncap.Balance_Carry_Over_Cap,sr.balance_carry_over_cap), ISNULL(warncap.Balance_Carry_Over_Cap,sr.balance_carry_over_cap),
                                                                 ((procData.prev_year_sick_time_available
                                                                   + calcData.totalsicktimeavailable) - calcData.totalsicktimetaken))
                                                      END,
             Last_Worked_Date = IIF(calcData.lastworkeddate > procData.last_worked_date, calcData.lastworkeddate, procData.last_worked_date),
             Last_Paid_Date = calcData.lastpaiddate,
             Num_Worked_Days = calcData.employeeworkdays,
             Last_Run_Date = GETDATE(),
             Is_Eligible = calcData.iseligible,
             tmp_id = 1,procData.Rehire_Date=ISNULL(calcData.rehireDate,procData.Rehire_Date)
=======
      SET    procData.Total_Sick_Time_Availble = IIF(rle.front_load_hours > 0, rle.front_load_hours, IIF(ISNULL(warncap.max_accrual_per_year, rle.max_accrual_per_year) = 0,
                                                                                                     procData.total_sick_time_availble
                                                                                                     + procData.partial_hours,
                                                                                                            IIF(procData.total_sick_time_availble
                                                                                                                + procData.prev_year_sick_time_available
                                                                                                                + procData.partial_hours <=
                                                                                                                                                ISNULL(warncap.max_accrual_per_year,
                                                                                                            rle.max_accrual_per_year),
             procData.total_sick_time_availble
             + procData.partial_hours,
             IIF(procData.total_sick_time_availble
                 + procData.prev_year_sick_time_available
                 + procData.partial_hours >
                 ISNULL(warncap.max_accrual_per_year,
                 rle.max_accrual_per_year)
                 AND procData.total_sick_time_availble
                     + procData.prev_year_sick_time_available <
             ISNULL(warncap.max_accrual_per_year, rle.max_accrual_per_year),
             procData.total_sick_time_availble +
             (ISNULL(warncap.max_accrual_per_year,
              rle.max_accrual_per_year) -
              (procData.total_sick_time_availble
              + procData.prev_year_sick_time_available)),
             ISNULL (warncap.max_accrual_per_year, rle.max_accrual_per_year)))))
>>>>>>> 5a82e4faf2... re #3714 Changes for Client Employee sick time
||||||| parent of 92c9a47a30... re #3714 Fixed Issues
      SET    procData.Total_Sick_Time_Availble = IIF(rle.front_load_hours > 0, rle.front_load_hours, IIF(ISNULL(warncap.max_accrual_per_year, rle.max_accrual_per_year) = 0,
                                                                                                     procData.total_sick_time_availble
                                                                                                     + procData.partial_hours,
                                                                                                            IIF(procData.total_sick_time_availble
                                                                                                                + procData.prev_year_sick_time_available
                                                                                                                + procData.partial_hours <=
                                                                                                                                                ISNULL(warncap.max_accrual_per_year,
                                                                                                            rle.max_accrual_per_year),
             procData.total_sick_time_availble
             + procData.partial_hours,
             IIF(procData.total_sick_time_availble
                 + procData.prev_year_sick_time_available
                 + procData.partial_hours >
                 ISNULL(warncap.max_accrual_per_year,
                 rle.max_accrual_per_year)
                 AND procData.total_sick_time_availble
                     + procData.prev_year_sick_time_available <
             ISNULL(warncap.max_accrual_per_year, rle.max_accrual_per_year),
             procData.total_sick_time_availble +
             (ISNULL(warncap.max_accrual_per_year,
              rle.max_accrual_per_year) -
              (procData.total_sick_time_availble
              + procData.prev_year_sick_time_available)),
             ISNULL (warncap.max_accrual_per_year, rle.max_accrual_per_year)))))
=======
      SET    procData.Total_Sick_Time_Availble = IIF(rdata.front_load_hours > 0, rdata.front_load_hours, IIF(ISNULL(rdata.rle_max_accrual_per_year, 0) = 0, procData.total_sick_time_availble
                                                                                                                                                            + procData.partial_hours,
                                                                                                                IIF(procData.total_sick_time_availble
                                                                                                                    + procData.prev_year_sick_time_available
                                                                                                                    + procData.partial_hours <=
                                                                                                                    ISNULL(rdata.rle_max_accrual_per_year, 0),
                                                                                                                procData.total_sick_time_availble
                                                                                                                + procData.partial_hours,
                                                                                                                IIF(procData.total_sick_time_availble
                                                                                                                    + procData.prev_year_sick_time_available
                                                                                                                    + procData.partial_hours >
                                                                                                                    ISNULL(rdata.rle_max_accrual_per_year, 0)
                                                                                                                    AND procData.total_sick_time_availble
                                                                                                                        + procData.prev_year_sick_time_available <
                                                                                                                        ISNULL(rdata.rle_max_accrual_per_year, 0),
                                                                                                                procData.total_sick_time_availble + (
                                                                                                                ISNULL(rdata.rle_max_accrual_per_year, 0) - (
                                                                                                                procData.total_sick_time_availble
                                                                                                                + procData.prev_year_sick_time_available)),
                                                                                                                       ISNULL(rdata.rle_max_accrual_per_year, 0)))))
>>>>>>> 92c9a47a30... re #3714 Fixed Issues
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
<<<<<<< HEAD
             JOIN #tmp_sick_accrual_rule rle ON rle.rule_id = procData.rule_id
                                                AND rle.is_deleted = 0
                                                AND rle.is_active = 1
                                                AND ((procData.eor_employee_id = rle.eoremployeeid
                                                      AND procData.client_id = rle.clientid
                                                      AND rle.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp a rule
                                                      OR (procData.client_id = rle.clientid
                                                          AND rle.client_sick_time_rule_id IS NOT NULL) -- Client a rule
                                                      OR (rle.eoremployeeid IS NULL
                                                          AND rle.clientid IS NULL))-- Standard a rule
             LEFT JOIN #tmp_client_cap warncap ON procData.client_id = warncap.client_id
                                                  AND procData.rule_id = warncap.rule_id
             JOIN #tmp_final_data calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
                                              AND calcData.employeeaccrualid IS NOT NULL
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
             LEFT JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.rule_id = calcData.rule_id
||||||| parent of 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time
             LEFT JOIN #tmp_sick_accrual_rule sr ON sr.rule_id = calcData.rule_id AND sr.Is_Deleted=0 AND sr.Is_Active=1
			 LEFT JOIN #tmp_client_cap warncap ON warncap.client_id=calcData.clientId AND calcData.rule_id=warncap.rule_id
=======
             LEFT JOIN #tmp_sick_accrual_rule sr ON sr.rule_id = calcData.rule_id
                                                    AND sr.is_deleted = 0
                                                    AND sr.is_active = 1
                                                    AND (procData.client_id = sr.clientid
                                                          OR sr.clientid = 0)
                                                    AND (procData.eor_employee_id = sr.eoremployeeid
                                                          OR sr.eoremployeeid = 0)
             LEFT JOIN #tmp_client_cap warncap ON warncap.client_id = calcData.clientid
                                                  AND calcData.rule_id = warncap.rule_id
>>>>>>> 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time
||||||| parent of 16b1677131... revert 3714
             LEFT JOIN #tmp_sick_accrual_rule sr ON sr.rule_id = calcData.rule_id
                                                    AND sr.is_deleted = 0
                                                    AND sr.is_active = 1
                                                    AND (procData.client_id = sr.clientid
                                                          OR sr.clientid = 0)
                                                    AND (procData.eor_employee_id = sr.eoremployeeid
                                                          OR sr.eoremployeeid = 0)
             LEFT JOIN #tmp_client_cap warncap ON warncap.client_id = calcData.clientid
                                                  AND calcData.rule_id = warncap.rule_id
=======
             LEFT JOIN #tmp_sick_accrual_rule sr ON sr.rule_id = calcData.rule_id AND sr.Is_Deleted=0 AND sr.Is_Active=1
			 LEFT JOIN #tmp_client_cap warncap ON warncap.client_id=calcData.clientId AND calcData.rule_id=warncap.rule_id
>>>>>>> 16b1677131... revert 3714
||||||| parent of f751487e55... 3714 updated changes
             LEFT JOIN #tmp_sick_accrual_rule sr ON sr.rule_id = calcData.rule_id AND sr.Is_Deleted=0 AND sr.Is_Active=1
			 LEFT JOIN #tmp_client_cap warncap ON warncap.client_id=calcData.clientId AND calcData.rule_id=warncap.rule_id
=======
             LEFT JOIN #tmp_sick_accrual_rule sr ON sr.rule_id = calcData.rule_id
                                                    AND sr.is_deleted = 0
                                                    AND sr.is_active = 1
                                                    AND (procData.client_id = sr.clientid
                                                          OR sr.clientid = 0)
                                                    AND (procData.eor_employee_id = sr.eoremployeeid
                                                          OR sr.eoremployeeid = 0)
             LEFT JOIN #tmp_client_cap warncap ON warncap.client_id = calcData.clientid
                                                  AND calcData.rule_id = warncap.rule_id
>>>>>>> f751487e55... 3714 updated changes
||||||| parent of 5a82e4faf2... re #3714 Changes for Client Employee sick time
             LEFT JOIN #tmp_sick_accrual_rule sr ON sr.rule_id = calcData.rule_id AND sr.Is_Deleted=0 AND sr.Is_Active=1
			 LEFT JOIN #tmp_client_cap warncap ON warncap.client_id=calcData.clientId AND calcData.rule_id=warncap.rule_id
=======
||||||| parent of 92c9a47a30... re #3714 Fixed Issues
             JOIN #tmp_sick_accrual_rule rle ON rle.rule_id = procData.rule_id
                                                AND rle.is_deleted = 0
                                                AND rle.is_active = 1
                                                AND ((procData.eor_employee_id = rle.eoremployeeid
                                                      AND procData.client_id = rle.clientid
                                                      AND rle.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp a rule
                                                      OR (procData.client_id = rle.clientid
                                                          AND rle.client_sick_time_rule_id IS NOT NULL) -- Client a rule
                                                      OR (rle.eoremployeeid IS NULL
                                                          AND rle.clientid IS NULL))-- Standard a rule
             LEFT JOIN #tmp_client_cap warncap ON procData.client_id = warncap.client_id
                                                  AND procData.rule_id = warncap.rule_id
             JOIN #tmp_final_data calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
                                              AND calcData.employeeaccrualid IS NOT NULL
=======
             JOIN #tmp_final_raw_data rdata ON rdata.procdata_employeeaccrualid = procData.employee_accrual_id
>>>>>>> 92c9a47a30... re #3714 Fixed Issues
      WHERE  procData.is_deleted = 0
             AND YEAR(rdata.lastworkeddate) = (SELECT CASE
                                                        WHEN iteration = 1
                                                             AND prev_data = 1 THEN
                                                          preyear
                                                        ELSE
                                                          curyear
                                                      END
                                               FROM   #tmpyear)
             AND NOT EXISTS (SELECT 1
                             FROM   #tmpyear
                             WHERE  iteration = 1
                                    AND prev_data = 1)
             AND ISNULL(procData.partial_hours, 0) < 0;

      /***************************************************************************************************************************************************/
      UPDATE procData
      SET    procData.prev_year_sick_time_available = IIF(rdata.front_load_hours > 0, 0, CASE
                                                                                           WHEN rdata.isrehire = 1 THEN
                                                                                             IIF (rdata.is_balance_carry_over = 1
                                                                                                  AND ISNULL(rdata.balance_carry_over_cap, 0) > 0
                                                                                                  AND (rdata.totalsicktimeavailable - rdata.totalsicktimetaken) >=
                                                                                                      ISNULL(rdata.balance_carry_over_cap, 0)
                                                                                             ,
                                                                                             ISNULL(
                                                                                             rdata.balance_carry_over_cap, 0), (
                                                                                                                            rdata.totalsicktimeavailable - rdata.totalsicktimetaken))
                                                                                           ELSE
                                                                                             IIF (rdata.is_balance_carry_over = 1
                                                                                                  AND ISNULL(rdata.balance_carry_over_cap, 0) > 0
                                                                                                  AND ((procData.prev_year_sick_time_available
                                                                                                        + rdata.totalsicktimeavailable) - rdata.totalsicktimetaken) >=
                                                                                                      ISNULL(rdata.balance_carry_over_cap, 0)
                                                                                             ,
                                                                                             ISNULL(rdata.balance_carry_over_cap, 0), (
                                                                                                    (procData.prev_year_sick_time_available
                                                                                                     + rdata.totalsicktimeavailable) - rdata.totalsicktimetaken))
                                                                                         END),
             procData.Last_Worked_Date = IIF(rData.lastworkeddate > procData.last_worked_date, rData.lastworkeddate, procData.last_worked_date),
             procData.Last_Paid_Date = rData.lastpaiddate,
             procData.Num_Worked_Days = rData.employeeworkdays,
             procData.Last_Run_Date = GETDATE(),
             procData.Is_Eligible = IIF(ISNULL(rData.isforceeligibility, 0) = 1, 1, rData.iseligible),
             procData.tmp_id = 1,
             procData.Rehire_Date = ISNULL(rdata.rehiredate, procData.rehire_date)
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
<<<<<<< HEAD
             JOIN #tmp_final_data calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
                                              AND calcData.employeeaccrualid IS NOT NULL
             LEFT JOIN #tmp_sick_accrual_rule sr ON sr.rule_id = calcData.rule_id
                                                    AND sr.is_deleted = 0
                                                    AND sr.is_active = 1
                                                    AND ((procData.eor_employee_id = sr.eoremployeeid
                                                          AND procData.client_id = sr.clientid
                                                          AND sr.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp a rule
                                                          OR (procData.client_id = sr.clientid
                                                              AND sr.client_sick_time_rule_id IS NOT NULL) -- Client a rule
                                                          OR (sr.eoremployeeid IS NULL
                                                              AND sr.clientid IS NULL))-- Standard a rule
             LEFT JOIN #tmp_client_cap warncap ON warncap.client_id = calcData.clientid
                                                  AND calcData.rule_id = warncap.rule_id
>>>>>>> 5a82e4faf2... re #3714 Changes for Client Employee sick time
||||||| parent of 92c9a47a30... re #3714 Fixed Issues
             JOIN #tmp_final_data calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
                                              AND calcData.employeeaccrualid IS NOT NULL
             LEFT JOIN #tmp_sick_accrual_rule sr ON sr.rule_id = calcData.rule_id
                                                    AND sr.is_deleted = 0
                                                    AND sr.is_active = 1
                                                    AND ((procData.eor_employee_id = sr.eoremployeeid
                                                          AND procData.client_id = sr.clientid
                                                          AND sr.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp a rule
                                                          OR (procData.client_id = sr.clientid
                                                              AND sr.client_sick_time_rule_id IS NOT NULL) -- Client a rule
                                                          OR (sr.eoremployeeid IS NULL
                                                              AND sr.clientid IS NULL))-- Standard a rule
             LEFT JOIN #tmp_client_cap warncap ON warncap.client_id = calcData.clientid
                                                  AND calcData.rule_id = warncap.rule_id
=======
             JOIN #tmp_final_raw_data rdata ON rdata.procdata_employeeaccrualid = procData.employee_accrual_id
                                               AND rData.calcdata_employeeaccrualid IS NOT NULL
>>>>>>> 92c9a47a30... re #3714 Fixed Issues
      WHERE  procData.is_deleted = 0
             AND YEAR(rData.lastworkeddate) = (SELECT CASE
                                                        WHEN iteration = 1
                                                             AND prev_data = 1 THEN
                                                          preyear
                                                        ELSE
                                                          curyear
                                                      END
                                               FROM   #tmpyear)
             AND EXISTS (SELECT 1
                         FROM   #tmpyear
                         WHERE  iteration = 1
                                AND prev_data = 1);

      SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;

      -- Load new Processed data
>>>>>>> 7bdd599a7c... re #3714 #3711 Reverted Changes
||||||| parent of 74fb353597... re #3714 #3711 Reverted Changes
      SELECT     sickRule.clientid,
                 sickRule.eoremployeeid,
                 sickRule.workstate,
                 sickRule.city,
                 CASE
                   WHEN EXISTS (SELECT 1
                                FROM   #tmpyear
                                WHERE  iteration = 1
                                       AND prev_data = 1) THEN
                     0
                   ELSE
                     totalworkedhours
                 END AS totalworkedhours,
                 CASE
                   WHEN EXISTS (SELECT 1
                                FROM   #tmpyear
                                WHERE  iteration = 1
                                       AND prev_data = 1) THEN
                     0
                   ELSE
                     totalsicktimeavailable
                 END AS totalsicktimeavailable,
                 CASE
                   WHEN EXISTS (SELECT 1
                                FROM   #tmpyear
                                WHERE  iteration = 1
                                       AND prev_data = 1) THEN
                     0
                   ELSE
                     totalsicktimetaken
                 END AS totalsicktimetaken,
                 sickRule.lastworkeddate AS lastworkeddate,
                 sickRule.lastpaiddate AS lastpaiddate,
                 employeeworkdays,
                 iseligible,
                 CASE
                   WHEN EXISTS (SELECT 1
                                FROM   #tmpyear
                                WHERE  iteration = 1
                                       AND prev_data = 1) THEN
                     IIF (sr.is_balance_carry_over = 1
                          AND sr.balance_carry_over_cap > 0
                          AND (sickRule.totalsicktimeavailable - sickRule.totalsicktimetaken) >= sr.balance_carry_over_cap, sr.balance_carry_over_cap, (
                     sickRule.totalsicktimeavailable - sickRule.totalsicktimetaken))
                   ELSE
                     prevyearsicktimeavailable
                 END AS prevyearsicktimeavailable,
                 0 AS partialHours,
                 sickRule.rule_id
      INTO       #tmp_fdata
      FROM       #tmp_final_data sickRule
      INNER JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.rule_id = sickRule.rule_id
                                                      AND sr.is_deleted = 0
                                                      AND sr.is_active = 1
      WHERE      sickRule.employeeaccrualid IS NULL;

=======
>>>>>>> 74fb353597... re #3714 #3711 Reverted Changes
      INSERT INTO CapsPay.Sick_Time_Accrual_Processed_Data
                  (client_id,
                   eor_employee_id,
                   work_state,
                   city,
                   total_worked_hours,
                   total_sick_time_availble,
                   total_sick_time_taken,
                   last_worked_date,
                   last_paid_date,
                   rehire_date,
                   last_run_date,
                   num_worked_days,
                   is_eligible,
                   prev_year_sick_time_available,
                   partial_hours,
                   rule_id,
                   processed_week_number,
                   tmp_id)
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
      SELECT    sickRule.clientid,
                sickRule.eoremployeeid,
                sickRule.workstate,
                sickRule.city,
                CASE
                  WHEN EXISTS (SELECT 1
                               FROM   #tmpyear
                               WHERE  iteration = 1
                                      AND prev_data = 1) THEN
                    0
                  ELSE
                    totalworkedhours
                END AS totalworkedhours,
                CASE
                  WHEN EXISTS (SELECT 1
                               FROM   #tmpyear
                               WHERE  iteration = 1
                                      AND prev_data = 1) THEN
                    0
                  ELSE
                    totalsicktimeavailable
                END AS totalsicktimeavailable,
                CASE
                  WHEN EXISTS (SELECT 1
                               FROM   #tmpyear
                               WHERE  iteration = 1
                                      AND prev_data = 1) THEN
                    0
                  ELSE
                    totalsicktimetaken
                END AS totalsicktimetaken,
                sickRule.lastworkeddate,
                sickRule.lastpaiddate,
<<<<<<< HEAD
                NULL,
                GETDATE(),
                employeeworkdays,
                iseligible,
                CASE
                  WHEN EXISTS (SELECT 1
                               FROM   #tmpyear
                               WHERE  iteration = 1
                                      AND prev_data = 1) THEN
                    ISNULL(prevyearsicktimeavailable, 0)
                    + ISNULL(totalsicktimeavailable, 0)
                    + ISNULL( (( sickRule.partialhours * sr.accrual_rate ) / sr.accrual_min_hours ), 0 )
                  ELSE
                    prevyearsicktimeavailable
                END AS prevyearsicktimeavailable,
                /*CASE WHEN EXISTS (   SELECT 1
                                     FROM   #tmpyear
                                     WHERE  iteration = 1
                                            AND prev_data = 1
                                 ) THEN 0
                     ELSE partialHours
                END ,*/
                0 AS partialHours,
                sickRule.rule_id,
                @V_Week_number,
                1
      FROM      #tmp_final_data sickRule
      LEFT JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.rule_id = sickRule.rule_id
                                                     AND sr.is_deleted = 0
                                                     AND sr.is_active = 1
      WHERE     sickRule.employeeaccrualid IS NULL;
||||||| parent of 7bdd599a7c... re #3714 #3711 Reverted Changes
      SELECT     fd.clientid,
                 fd.eoremployeeid,
                 fd.workstate,
                 fd.city,
                 fd.totalworkedhours,
                 fd.totalsicktimeavailable,
                 fd.totalsicktimetaken,
                 fd.lastworkeddate,
                 fd.lastpaiddate,
                 NULL,
                 GETDATE(),
                 fd.employeeworkdays,
                 fd.iseligible,
                 CASE
                   WHEN ISNULL(csRule.is_balance_carry_over, 0) = 1 THEN
                     IIF(ISNULL(csRule.balance_carry_over_cap, 0) > fd.prevyearsicktimeavailable, fd.prevyearsicktimeavailable, csRule.balance_carry_over_cap)
                   WHEN ISNULL(srle.is_balance_carry_over, 0) = 1 THEN
                     IIF(ISNULL(srle.balance_carry_over_cap, 0) > fd.prevyearsicktimeavailable, fd.prevyearsicktimeavailable, srle.balance_carry_over_cap)
                   ELSE
                     fd.prevyearsicktimeavailable
                 END AS prevyearsicktimeavailable,
                 0,
                 fd.rule_id,
                 @V_Week_number,
                 1
      FROM       #tmp_fdata fd
      INNER JOIN CapsPay.Sick_Time_Accrual_Rule srle ON srle.rule_id = fd.rule_id
                                                        AND srle.is_deleted = 0
                                                        AND srle.is_active = 1
      LEFT JOIN  CapsPay.Client_Sick_Time_Accrual_Rule csRule ON csRule.sick_time_rule_id = fd.rule_id
                                                                 AND csRule.is_deleted = 0
                                                                 AND csRule.is_active = 1
                                                                 AND csRule.client_id = fd.clientid
=======
      SELECT    sickRule.clientid,
                sickRule.eoremployeeid,
                sickRule.workstate,
                sickRule.city,
                CASE
                  WHEN EXISTS (SELECT 1
                               FROM   #tmpyear
                               WHERE  iteration = 1
                                      AND prev_data = 1) THEN
                    0
                  ELSE
                    totalworkedhours
                END AS totalworkedhours,
                IIF (sr.front_load_hours > 0, sr.front_load_hours, CASE
                                                                     WHEN EXISTS (SELECT 1
                                                                                  FROM   #tmpyear
                                                                                  WHERE  iteration = 1
                                                                                         AND prev_data = 1) THEN
                                                                       0
                                                                     ELSE
                                                                       totalsicktimeavailable
                                                                   END) AS totalsicktimeavailable,
                CASE
                  WHEN EXISTS (SELECT 1
                               FROM   #tmpyear
                               WHERE  iteration = 1
                                      AND prev_data = 1) THEN
                    0
                  ELSE
                    totalsicktimetaken
                END AS totalsicktimetaken,
                sickRule.lastworkeddate,
                sickRule.lastpaiddate,
<<<<<<< HEAD
<<<<<<< HEAD
                NULL,
||||||| parent of 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time
                sickRule.rehireDate,
=======
                sickRule.rehiredate,
>>>>>>> 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time
||||||| parent of 16b1677131... revert 3714
                sickRule.rehiredate,
=======
                sickRule.rehireDate,
>>>>>>> 16b1677131... revert 3714
                GETDATE(),
                employeeworkdays,
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
                iseligible,
                CASE
                  WHEN EXISTS (SELECT 1
                               FROM   #tmpyear
                               WHERE  iteration = 1
                                      AND prev_data = 1) THEN
                    IIF (sr.is_balance_carry_over = 1
                         AND sr.balance_carry_over_cap > 0
                         AND (sickRule.totalsicktimeavailable - sickRule.totalsicktimetaken) >= sr.balance_carry_over_cap, sr.balance_carry_over_cap, (
                    sickRule.totalsicktimeavailable - sickRule.totalsicktimetaken))
                  ELSE
                    prevyearsicktimeavailable
                END AS prevyearsicktimeavailable,
||||||| parent of 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time
                iseligible,
                CASE
                  WHEN EXISTS (SELECT 1
                               FROM   #tmpyear
                               WHERE  iteration = 1
                                      AND prev_data = 1) THEN
                    IIF (sr.is_balance_carry_over = 1
                         AND ISNULL(warncap.Balance_Carry_Over_Cap,sr.balance_carry_over_cap) > 0
                         AND (sickRule.totalsicktimeavailable - sickRule.totalsicktimetaken) >= ISNULL(warncap.Balance_Carry_Over_Cap,sr.balance_carry_over_cap), ISNULL(warncap.Balance_Carry_Over_Cap,sr.balance_carry_over_cap), (
                    sickRule.totalsicktimeavailable - sickRule.totalsicktimetaken))
                  ELSE
                    prevyearsicktimeavailable
                END AS prevyearsicktimeavailable,
=======
                IIF(sr.front_load_hours > 0, 1, iseligible),
||||||| parent of ba6c61e465... re #3714 #3711 Implemneted Front load hours
                IIF(sr.front_load_hours > 0, 1, iseligible),
=======
                IIF(ISNULL(sr.isforceeligibility, 0) = 1, 1, iseligible),
>>>>>>> ba6c61e465... re #3714 #3711 Implemneted Front load hours
                IIF(sr.front_load_hours > 0, 0, CASE
                                                  WHEN EXISTS (SELECT 1
                                                               FROM   #tmpyear
                                                               WHERE  iteration = 1
                                                                      AND prev_data = 1) THEN
                                                    IIF (sr.is_balance_carry_over = 1
                                                         AND ISNULL(warncap.balance_carry_over_cap, sr.balance_carry_over_cap) > 0
                                                         AND (sickRule.totalsicktimeavailable - sickRule.totalsicktimetaken) >= ISNULL(warncap.balance_carry_over_cap, sr.balance_carry_over_cap),
                                                                                                  ISNULL(warncap.balance_carry_over_cap, sr.balance_carry_over_cap), (
                                                    sickRule.totalsicktimeavailable - sickRule.totalsicktimetaken))
                                                  ELSE
                                                    prevyearsicktimeavailable
                                                END) AS prevyearsicktimeavailable,
>>>>>>> 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time
                /*CASE WHEN EXISTS (   SELECT 1
                                     FROM   #tmpyear
                                     WHERE  iteration = 1
                                            AND prev_data = 1
                                 ) THEN 0
                     ELSE partialHours
                END ,*/
                0 AS partialHours,
                sickRule.rule_id,
                @V_Week_number,
                1
      FROM      #tmp_final_data sickRule
<<<<<<< HEAD
      LEFT JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.rule_id = sickRule.rule_id
      WHERE     sickRule.employeeaccrualid IS NULL;
>>>>>>> 7bdd599a7c... re #3714 #3711 Reverted Changes
||||||| parent of 74fb353597... re #3714 #3711 Reverted Changes
      SELECT     fd.clientid,
                 fd.eoremployeeid,
                 fd.workstate,
                 fd.city,
                 fd.totalworkedhours,
                 fd.totalsicktimeavailable,
                 fd.totalsicktimetaken,
                 fd.lastworkeddate,
                 fd.lastpaiddate,
                 NULL,
                 GETDATE(),
                 fd.employeeworkdays,
                 fd.iseligible,
                 CASE
                   WHEN ISNULL(csRule.is_balance_carry_over, 0) = 1 THEN
                     IIF(ISNULL(csRule.balance_carry_over_cap, 0) > fd.prevyearsicktimeavailable, fd.prevyearsicktimeavailable, csRule.balance_carry_over_cap)
                   WHEN ISNULL(srle.is_balance_carry_over, 0) = 1 THEN
                     IIF(ISNULL(srle.balance_carry_over_cap, 0) > fd.prevyearsicktimeavailable, fd.prevyearsicktimeavailable, srle.balance_carry_over_cap)
                   ELSE
                     fd.prevyearsicktimeavailable
                 END AS prevyearsicktimeavailable,
                 0,
                 fd.rule_id,
                 @V_Week_number,
                 1
      FROM       #tmp_fdata fd
      INNER JOIN CapsPay.Sick_Time_Accrual_Rule srle ON srle.rule_id = fd.rule_id
                                                        AND srle.is_deleted = 0
                                                        AND srle.is_active = 1
      LEFT JOIN  CapsPay.Client_Sick_Time_Accrual_Rule csRule ON csRule.sick_time_rule_id = fd.rule_id
                                                                 AND csRule.is_deleted = 0
                                                                 AND csRule.is_active = 1
                                                                 AND csRule.client_id = fd.clientid
=======
      SELECT    sickRule.clientid,
||||||| parent of 5a82e4faf2... re #3714 Changes for Client Employee sick time
      SELECT    sickRule.clientid,
=======
      SELECT    DISTINCT
                sickRule.clientid,
>>>>>>> 5a82e4faf2... re #3714 Changes for Client Employee sick time
                sickRule.eoremployeeid,
                sickRule.workstate,
                sickRule.city,
                CASE
                  WHEN EXISTS (SELECT 1
                               FROM   #tmpyear
                               WHERE  iteration = 1
                                      AND prev_data = 1) THEN
                    0
                  ELSE
                    sickRule.totalworkedhours
                END AS totalworkedhours,
                IIF (sr.front_load_hours > 0, sr.front_load_hours, CASE
                                                                     WHEN EXISTS (SELECT 1
                                                                                  FROM   #tmpyear
                                                                                  WHERE  iteration = 1
                                                                                         AND prev_data = 1) THEN
                                                                       0
                                                                     ELSE
                                                                       sickRule.totalsicktimeavailable
                                                                   END) AS totalsicktimeavailable,
                CASE
                  WHEN EXISTS (SELECT 1
                               FROM   #tmpyear
                               WHERE  iteration = 1
                                      AND prev_data = 1) THEN
                    0
                  ELSE
                    sickRule.totalsicktimetaken
                END AS totalsicktimetaken,
                sickRule.lastworkeddate,
                sickRule.lastpaiddate,
<<<<<<< HEAD
                NULL,
||||||| parent of f751487e55... 3714 updated changes
                sickRule.rehireDate,
=======
                sickRule.rehiredate,
>>>>>>> f751487e55... 3714 updated changes
||||||| parent of 5a82e4faf2... re #3714 Changes for Client Employee sick time
                sickRule.rehireDate,
=======
                sickRule.rehiredate,
>>>>>>> 5a82e4faf2... re #3714 Changes for Client Employee sick time
                GETDATE(),
<<<<<<< HEAD
                employeeworkdays,
<<<<<<< HEAD
                iseligible,
                CASE
                  WHEN EXISTS (SELECT 1
                               FROM   #tmpyear
                               WHERE  iteration = 1
                                      AND prev_data = 1) THEN
                    IIF (sr.is_balance_carry_over = 1
                         AND sr.balance_carry_over_cap > 0
                         AND (sickRule.totalsicktimeavailable - sickRule.totalsicktimetaken) >= sr.balance_carry_over_cap, sr.balance_carry_over_cap, (
                    sickRule.totalsicktimeavailable - sickRule.totalsicktimetaken))
                  ELSE
                    prevyearsicktimeavailable
                END AS prevyearsicktimeavailable,
||||||| parent of 16b1677131... revert 3714
                IIF(ISNULL(sr.isforceeligibility, 0) = 1, 1, iseligible),
                IIF(sr.front_load_hours > 0, 0, CASE
                                                  WHEN EXISTS (SELECT 1
                                                               FROM   #tmpyear
                                                               WHERE  iteration = 1
                                                                      AND prev_data = 1) THEN
                                                    IIF (sr.is_balance_carry_over = 1
                                                         AND ISNULL(warncap.balance_carry_over_cap, sr.balance_carry_over_cap) > 0
                                                         AND (sickRule.totalsicktimeavailable - sickRule.totalsicktimetaken) >= ISNULL(warncap.balance_carry_over_cap, sr.balance_carry_over_cap),
                                                                                                  ISNULL(warncap.balance_carry_over_cap, sr.balance_carry_over_cap), (
                                                    sickRule.totalsicktimeavailable - sickRule.totalsicktimetaken))
                                                  ELSE
                                                    prevyearsicktimeavailable
                                                END) AS prevyearsicktimeavailable,
=======
                iseligible,
                CASE
                  WHEN EXISTS (SELECT 1
                               FROM   #tmpyear
                               WHERE  iteration = 1
                                      AND prev_data = 1) THEN
                    IIF (sr.is_balance_carry_over = 1
                         AND ISNULL(warncap.Balance_Carry_Over_Cap,sr.balance_carry_over_cap) > 0
                         AND (sickRule.totalsicktimeavailable - sickRule.totalsicktimetaken) >= ISNULL(warncap.Balance_Carry_Over_Cap,sr.balance_carry_over_cap), ISNULL(warncap.Balance_Carry_Over_Cap,sr.balance_carry_over_cap), (
                    sickRule.totalsicktimeavailable - sickRule.totalsicktimetaken))
                  ELSE
<<<<<<< HEAD
                    prevyearsicktimeavailable
                END AS prevyearsicktimeavailable,
>>>>>>> 16b1677131... revert 3714
||||||| parent of f751487e55... 3714 updated changes
                iseligible,
||||||| parent of 9475ee5ab4... re #3714 Fixed Issues
                    sickRule.totalworkedhours
                END AS totalworkedhours,
                IIF (sr.front_load_hours > 0, sr.front_load_hours, CASE
                                                                     WHEN EXISTS (SELECT 1
                                                                                  FROM   #tmpyear
                                                                                  WHERE  iteration = 1
                                                                                         AND prev_data = 1) THEN
                                                                       0
                                                                     ELSE
                                                                       sickRule.totalsicktimeavailable
                                                                   END) AS totalsicktimeavailable,
=======
                    sickRule.totalworkedhours
                END AS totalworkedhours,
                CASE
                  WHEN EXISTS (SELECT 1
                               FROM   #tmpyear
                               WHERE  iteration = 1
                                      AND prev_data = 1) THEN
                    0
                  ELSE
                    sickRule.totalsicktimeavailable
                END AS totalsicktimeavailable,
>>>>>>> 9475ee5ab4... re #3714 Fixed Issues
                CASE
                  WHEN EXISTS (SELECT 1
                               FROM   #tmpyear
                               WHERE  iteration = 1
                                      AND prev_data = 1) THEN
                    IIF (sr.is_balance_carry_over = 1
                         AND ISNULL(warncap.Balance_Carry_Over_Cap,sr.balance_carry_over_cap) > 0
                         AND (sickRule.totalsicktimeavailable - sickRule.totalsicktimetaken) >= ISNULL(warncap.Balance_Carry_Over_Cap,sr.balance_carry_over_cap), ISNULL(warncap.Balance_Carry_Over_Cap,sr.balance_carry_over_cap), (
                    sickRule.totalsicktimeavailable - sickRule.totalsicktimetaken))
                  ELSE
                    prevyearsicktimeavailable
                END AS prevyearsicktimeavailable,
=======
                IIF(ISNULL(sr.isforceeligibility, 0) = 1, 1, iseligible),
                IIF(sr.front_load_hours > 0, 0, CASE
                                                  WHEN EXISTS (SELECT 1
                                                               FROM   #tmpyear
                                                               WHERE  iteration = 1
                                                                      AND prev_data = 1) THEN
                                                    IIF (sr.is_balance_carry_over = 1
                                                         AND ISNULL(warncap.balance_carry_over_cap, sr.balance_carry_over_cap) > 0
                                                         AND (sickRule.totalsicktimeavailable - sickRule.totalsicktimetaken) >= ISNULL(warncap.balance_carry_over_cap, sr.balance_carry_over_cap),
                                                                                                  ISNULL(warncap.balance_carry_over_cap, sr.balance_carry_over_cap), (
                                                    sickRule.totalsicktimeavailable - sickRule.totalsicktimetaken))
                                                  ELSE
                                                    prevyearsicktimeavailable
                                                END) AS prevyearsicktimeavailable,
>>>>>>> f751487e55... 3714 updated changes
||||||| parent of 5a82e4faf2... re #3714 Changes for Client Employee sick time
                employeeworkdays,
                iseligible,
                CASE
                  WHEN EXISTS (SELECT 1
                               FROM   #tmpyear
                               WHERE  iteration = 1
                                      AND prev_data = 1) THEN
                    IIF (sr.is_balance_carry_over = 1
                         AND ISNULL(warncap.Balance_Carry_Over_Cap,sr.balance_carry_over_cap) > 0
                         AND (sickRule.totalsicktimeavailable - sickRule.totalsicktimetaken) >= ISNULL(warncap.Balance_Carry_Over_Cap,sr.balance_carry_over_cap), ISNULL(warncap.Balance_Carry_Over_Cap,sr.balance_carry_over_cap), (
                    sickRule.totalsicktimeavailable - sickRule.totalsicktimetaken))
                  ELSE
                    prevyearsicktimeavailable
                END AS prevyearsicktimeavailable,
=======
                sickRule.employeeworkdays,
<<<<<<< HEAD
                IIF(ISNULL(sr.isforceeligibility, 0) = 1, 1, sickRule.iseligible),
                IIF(sr.front_load_hours > 0, 0, CASE
                                                  WHEN EXISTS (SELECT 1
                                                               FROM   #tmpyear
                                                               WHERE  iteration = 1
                                                                      AND prev_data = 1) THEN
                                                    IIF (sr.is_balance_carry_over = 1
                                                         AND ISNULL(warncap.balance_carry_over_cap, sr.balance_carry_over_cap) > 0
                                                         AND (sickRule.totalsicktimeavailable - sickRule.totalsicktimetaken) >= ISNULL(warncap.balance_carry_over_cap, sr.balance_carry_over_cap),
                                                                                                  ISNULL(warncap.balance_carry_over_cap, sr.balance_carry_over_cap), (
                                                    sickRule.totalsicktimeavailable - sickRule.totalsicktimetaken))
                                                  ELSE
                                                    sickRule.prevyearsicktimeavailable
                                                END) AS prevyearsicktimeavailable,
>>>>>>> 5a82e4faf2... re #3714 Changes for Client Employee sick time
||||||| parent of 9475ee5ab4... re #3714 Fixed Issues
                IIF(ISNULL(sr.isforceeligibility, 0) = 1, 1, sickRule.iseligible),
                IIF(sr.front_load_hours > 0, 0, CASE
                                                  WHEN EXISTS (SELECT 1
                                                               FROM   #tmpyear
                                                               WHERE  iteration = 1
                                                                      AND prev_data = 1) THEN
                                                    IIF (sr.is_balance_carry_over = 1
                                                         AND ISNULL(warncap.balance_carry_over_cap, sr.balance_carry_over_cap) > 0
                                                         AND (sickRule.totalsicktimeavailable - sickRule.totalsicktimetaken) >= ISNULL(warncap.balance_carry_over_cap, sr.balance_carry_over_cap),
                                                                                                  ISNULL(warncap.balance_carry_over_cap, sr.balance_carry_over_cap), (
                                                    sickRule.totalsicktimeavailable - sickRule.totalsicktimetaken))
                                                  ELSE
                                                    sickRule.prevyearsicktimeavailable
                                                END) AS prevyearsicktimeavailable,
=======
                sickRule.iseligible,
                sickRule.prevyearsicktimeavailable AS prevyearsicktimeavailable,
>>>>>>> 9475ee5ab4... re #3714 Fixed Issues
                /*CASE WHEN EXISTS (   SELECT 1
                                     FROM   #tmpyear
                                     WHERE  iteration = 1
                                            AND prev_data = 1
                                 ) THEN 0
                     ELSE partialHours
                END ,*/
                0 AS partialHours,
                sickRule.rule_id,
                @V_Week_number,
                1
      FROM      #tmp_final_data sickRule
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
      LEFT JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.rule_id = sickRule.rule_id
||||||| parent of 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time
      LEFT JOIN #tmp_sick_accrual_rule sr ON sr.rule_id = sickRule.rule_id AND sr.Is_Deleted=0 AND sr.Is_Active=1
	  LEFT JOIN #tmp_client_cap warncap ON warncap.client_id=sickRule.clientId AND sickRule.rule_id=warncap.rule_id
=======
      LEFT JOIN #tmp_sick_accrual_rule sr ON sr.rule_id = sickRule.rule_id
                                             AND sr.is_deleted = 0
                                             AND sr.is_active = 1
                                             AND (sickRule.clientid = sr.clientid
                                                   OR sr.clientid = 0)
                                             AND (sickRule.eoremployeeid = sr.eoremployeeid
                                                   OR sr.eoremployeeid = 0)
      LEFT JOIN #tmp_client_cap warncap ON warncap.client_id = sickRule.clientid
                                           AND sickRule.rule_id = warncap.rule_id
>>>>>>> 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time
||||||| parent of 16b1677131... revert 3714
      LEFT JOIN #tmp_sick_accrual_rule sr ON sr.rule_id = sickRule.rule_id
                                             AND sr.is_deleted = 0
                                             AND sr.is_active = 1
                                             AND (sickRule.clientid = sr.clientid
                                                   OR sr.clientid = 0)
                                             AND (sickRule.eoremployeeid = sr.eoremployeeid
                                                   OR sr.eoremployeeid = 0)
      LEFT JOIN #tmp_client_cap warncap ON warncap.client_id = sickRule.clientid
                                           AND sickRule.rule_id = warncap.rule_id
=======
      LEFT JOIN #tmp_sick_accrual_rule sr ON sr.rule_id = sickRule.rule_id AND sr.Is_Deleted=0 AND sr.Is_Active=1
	  LEFT JOIN #tmp_client_cap warncap ON warncap.client_id=sickRule.clientId AND sickRule.rule_id=warncap.rule_id
>>>>>>> 16b1677131... revert 3714
||||||| parent of f751487e55... 3714 updated changes
      LEFT JOIN #tmp_sick_accrual_rule sr ON sr.rule_id = sickRule.rule_id AND sr.Is_Deleted=0 AND sr.Is_Active=1
	  LEFT JOIN #tmp_client_cap warncap ON warncap.client_id=sickRule.clientId AND sickRule.rule_id=warncap.rule_id
=======
      LEFT JOIN #tmp_sick_accrual_rule sr ON sr.rule_id = sickRule.rule_id
                                             AND sr.is_deleted = 0
                                             AND sr.is_active = 1
                                             AND (sickRule.clientid = sr.clientid
                                                   OR sr.clientid = 0)
                                             AND (sickRule.eoremployeeid = sr.eoremployeeid
                                                   OR sr.eoremployeeid = 0)
      LEFT JOIN #tmp_client_cap warncap ON warncap.client_id = sickRule.clientid
                                           AND sickRule.rule_id = warncap.rule_id
>>>>>>> f751487e55... 3714 updated changes
||||||| parent of 5a82e4faf2... re #3714 Changes for Client Employee sick time
      LEFT JOIN #tmp_sick_accrual_rule sr ON sr.rule_id = sickRule.rule_id AND sr.Is_Deleted=0 AND sr.Is_Active=1
	  LEFT JOIN #tmp_client_cap warncap ON warncap.client_id=sickRule.clientId AND sickRule.rule_id=warncap.rule_id
=======
      LEFT JOIN #tmp_sick_accrual_rule sr ON sr.rule_id = sickRule.rule_id
                                             AND sr.is_deleted = 0
                                             AND sr.is_active = 1
                                             AND ((sickRule.eoremployeeid = sr.eoremployeeid
                                                   AND sickRule.clientid = sr.clientid
                                                   AND sr.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp a rule
                                                   OR (sickRule.clientid = sr.clientid
                                                       AND sr.client_sick_time_rule_id IS NOT NULL) -- Client a rule
                                                   OR (sr.eoremployeeid IS NULL
                                                       AND sr.clientid IS NULL))-- Standard a rule
||||||| parent of 9475ee5ab4... re #3714 Fixed Issues
      LEFT JOIN #tmp_sick_accrual_rule sr ON sr.rule_id = sickRule.rule_id
                                             AND sr.is_deleted = 0
                                             AND sr.is_active = 1
                                             AND ((sickRule.eoremployeeid = sr.eoremployeeid
                                                   AND sickRule.clientid = sr.clientid
                                                   AND sr.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp a rule
                                                   OR (sickRule.clientid = sr.clientid
                                                       AND sr.client_sick_time_rule_id IS NOT NULL) -- Client a rule
                                                   OR (sr.eoremployeeid IS NULL
                                                       AND sr.clientid IS NULL))-- Standard a rule
=======
>>>>>>> 9475ee5ab4... re #3714 Fixed Issues
      LEFT JOIN #tmp_client_cap warncap ON warncap.client_id = sickRule.clientid
                                           AND sickRule.rule_id = warncap.rule_id
>>>>>>> 5a82e4faf2... re #3714 Changes for Client Employee sick time
      WHERE     sickRule.employeeaccrualid IS NULL;
>>>>>>> 74fb353597... re #3714 #3711 Reverted Changes

      SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;

      INSERT INTO CapsPay.Sick_Time_Accrual_Processed_History_Data
                  (client_id,
                   eor_employee_id,
                   work_state,
                   city,
                   total_worked_hours,
                   total_sick_time_availble,
                   total_sick_time_taken,
                   last_worked_date,
                   last_paid_date,
                   rehire_date,
                   last_run_date,
                   num_worked_days,
                   is_eligible,
                   prev_year_sick_time_available,
                   partial_hours,
                   rule_id,
                   is_deleted,
                   processed_week_number)
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
      SELECT clientid,
             eoremployeeid,
             workstate,
             city,
             totalworkedhours AS totalworkedhours,
             totalsicktimeavailable AS totalsicktimeavailable,
             totalsicktimetaken AS totalsicktimetaken,
             lastworkeddate,
             lastpaiddate,
<<<<<<< HEAD
             NULL,
||||||| parent of 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time
             sickRule.rehireDate,
=======
             sickRule.rehiredate,
>>>>>>> 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time
             GETDATE(),
             employeeworkdays,
             iseligible,
             ISNULL(prevyearsicktimeavailable, 0) AS prevyearsicktimeavailable,
             partialhours,
             rule_id,
             0,
             @V_Week_number
      FROM   #tmp_final_data sickRule
      WHERE  CASE
               WHEN EXISTS (SELECT 1
                            FROM   #tmpyear
                            WHERE  iteration = 1
                                   AND prev_data = 1) THEN
                 1
               ELSE
                 0
             END = 1;
||||||| parent of e0eee788f1... re #3711 changes for Front load hours
      SELECT clientid,
             eoremployeeid,
             workstate,
             city,
             totalworkedhours AS totalworkedhours,
             totalsicktimeavailable AS totalsicktimeavailable,
             totalsicktimetaken AS totalsicktimetaken,
             lastworkeddate,
             lastpaiddate,
             sickRule.rehiredate,
             GETDATE(),
             employeeworkdays,
             iseligible,
             ISNULL(prevyearsicktimeavailable, 0) AS prevyearsicktimeavailable,
             partialhours,
             rule_id,
             0,
             @V_Week_number
      FROM   #tmp_final_data sickRule
      WHERE  CASE
               WHEN EXISTS (SELECT 1
                            FROM   #tmpyear
                            WHERE  iteration = 1
                                   AND prev_data = 1) THEN
                 1
               ELSE
                 0
             END = 1;
=======
      SELECT    sickRule.clientid,
                sickRule.eoremployeeid,
                sickRule.workstate,
                sickRule.city,
                sickRule.totalworkedhours AS totalworkedhours,
                IIF (sickRule.front_load_hours > 0, sickRule.front_load_hours, sickRule.totalsicktimeavailable) AS totalsicktimeavailable,
                sickRule.totalsicktimetaken AS totalsicktimetaken,
                sickRule.lastworkeddate,
                sickRule.lastpaiddate,
                sickRule.rehiredate,
                GETDATE(),
                sickRule.employeeworkdays,
<<<<<<< HEAD
                IIF(ISNULL(sr.isforceeligibility, 0) = 1, 1, iseligible),
                ISNULL(prevyearsicktimeavailable, 0) AS prevyearsicktimeavailable,
||||||| parent of d4c0d7e95d... 3711 client sick time effective date changes
                IIF(ISNULL(sr.isforceeligibility, 0) = 1, 1, sickRule.iseligible),
                ISNULL(sickRule.prevyearsicktimeavailable, 0) AS prevyearsicktimeavailable,
=======
                IIF(ISNULL(sickRule.isforceeligibility, 0) = 1, 1, sickRule.iseligible),
                ISNULL(sickRule.prevyearsicktimeavailable, 0) AS prevyearsicktimeavailable,
>>>>>>> d4c0d7e95d... 3711 client sick time effective date changes
                sickRule.partialhours,
                sickRule.rule_id,
                0,
                @V_Week_number
      FROM      #tmp_final_data sickRule
<<<<<<< HEAD
      LEFT JOIN #tmp_sick_accrual_rule sr ON sr.rule_id = sickRule.rule_id
                                             AND sr.is_deleted = 0
                                             AND sr.is_active = 1
                                             AND (sickRule.clientid = sr.clientid
                                                   OR sr.clientid = 0)
                                             AND (sickRule.eoremployeeid = sr.eoremployeeid
                                                   OR sr.eoremployeeid = 0)
||||||| parent of d4c0d7e95d... 3711 client sick time effective date changes
      LEFT JOIN #tmp_sick_accrual_rule sr ON sr.rule_id = sickRule.rule_id
                                             AND sr.is_deleted = 0
                                             AND sr.is_active = 1
                                             AND ((sickRule.eoremployeeid = sr.eoremployeeid
                                                   AND sickRule.clientid = sr.clientid
                                                   AND sr.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp a rule
                                                   OR (sickRule.clientid = sr.clientid
                                                       AND sr.client_sick_time_rule_id IS NOT NULL) -- Client a rule
                                                   OR (sr.eoremployeeid IS NULL
                                                       AND sr.clientid IS NULL))-- Standard a rule
=======
>>>>>>> d4c0d7e95d... 3711 client sick time effective date changes
      WHERE     CASE
                  WHEN EXISTS (SELECT 1
                               FROM   #tmpyear
                               WHERE  iteration = 1
                                      AND prev_data = 1) THEN
                    1
                  ELSE
                    0
                END = 1;
>>>>>>> e0eee788f1... re #3711 changes for Front load hours
||||||| parent of 16b1677131... revert 3714
      SELECT    sickRule.clientid,
                sickRule.eoremployeeid,
                sickRule.workstate,
                sickRule.city,
                sickRule.totalworkedhours AS totalworkedhours,
                IIF (sr.front_load_hours > 0, sr.front_load_hours, sickRule.totalsicktimeavailable) AS totalsicktimeavailable,
                sickRule.totalsicktimetaken AS totalsicktimetaken,
                sickRule.lastworkeddate,
                sickRule.lastpaiddate,
                sickRule.rehiredate,
                GETDATE(),
                sickRule.employeeworkdays,
                IIF(ISNULL(sr.isforceeligibility, 0) = 1, 1, iseligible),
                ISNULL(prevyearsicktimeavailable, 0) AS prevyearsicktimeavailable,
                sickRule.partialhours,
                sickRule.rule_id,
                0,
                @V_Week_number
      FROM      #tmp_final_data sickRule
      LEFT JOIN #tmp_sick_accrual_rule sr ON sr.rule_id = sickRule.rule_id
                                             AND sr.is_deleted = 0
                                             AND sr.is_active = 1
                                             AND (sickRule.clientid = sr.clientid
                                                   OR sr.clientid = 0)
                                             AND (sickRule.eoremployeeid = sr.eoremployeeid
                                                   OR sr.eoremployeeid = 0)
      WHERE     CASE
                  WHEN EXISTS (SELECT 1
                               FROM   #tmpyear
                               WHERE  iteration = 1
                                      AND prev_data = 1) THEN
                    1
                  ELSE
                    0
                END = 1;
=======
      SELECT clientid,
             eoremployeeid,
             workstate,
             city,
             totalworkedhours AS totalworkedhours,
             totalsicktimeavailable AS totalsicktimeavailable,
             totalsicktimetaken AS totalsicktimetaken,
             lastworkeddate,
             lastpaiddate,
             sickRule.rehireDate,
             GETDATE(),
             employeeworkdays,
             iseligible,
             ISNULL(prevyearsicktimeavailable, 0) AS prevyearsicktimeavailable,
             partialhours,
             rule_id,
             0,
             @V_Week_number
      FROM   #tmp_final_data sickRule
      WHERE  CASE
               WHEN EXISTS (SELECT 1
                            FROM   #tmpyear
                            WHERE  iteration = 1
                                   AND prev_data = 1) THEN
                 1
               ELSE
                 0
             END = 1;
>>>>>>> 16b1677131... revert 3714
||||||| parent of f751487e55... 3714 updated changes
      SELECT clientid,
             eoremployeeid,
             workstate,
             city,
             totalworkedhours AS totalworkedhours,
             totalsicktimeavailable AS totalsicktimeavailable,
             totalsicktimetaken AS totalsicktimetaken,
             lastworkeddate,
             lastpaiddate,
             sickRule.rehireDate,
             GETDATE(),
             employeeworkdays,
             iseligible,
             ISNULL(prevyearsicktimeavailable, 0) AS prevyearsicktimeavailable,
             partialhours,
             rule_id,
             0,
             @V_Week_number
      FROM   #tmp_final_data sickRule
      WHERE  CASE
               WHEN EXISTS (SELECT 1
                            FROM   #tmpyear
                            WHERE  iteration = 1
                                   AND prev_data = 1) THEN
                 1
               ELSE
                 0
             END = 1;
=======
      SELECT    sickRule.clientid,
                sickRule.eoremployeeid,
                sickRule.workstate,
                sickRule.city,
                sickRule.totalworkedhours AS totalworkedhours,
                IIF (sr.front_load_hours > 0, sr.front_load_hours, sickRule.totalsicktimeavailable) AS totalsicktimeavailable,
                sickRule.totalsicktimetaken AS totalsicktimetaken,
                sickRule.lastworkeddate,
                sickRule.lastpaiddate,
                sickRule.rehiredate,
                GETDATE(),
                sickRule.employeeworkdays,
                IIF(ISNULL(sr.isforceeligibility, 0) = 1, 1, iseligible),
                ISNULL(prevyearsicktimeavailable, 0) AS prevyearsicktimeavailable,
                sickRule.partialhours,
                sickRule.rule_id,
                0,
                @V_Week_number
      FROM      #tmp_final_data sickRule
      LEFT JOIN #tmp_sick_accrual_rule sr ON sr.rule_id = sickRule.rule_id
                                             AND sr.is_deleted = 0
                                             AND sr.is_active = 1
                                             AND (sickRule.clientid = sr.clientid
                                                   OR sr.clientid = 0)
                                             AND (sickRule.eoremployeeid = sr.eoremployeeid
                                                   OR sr.eoremployeeid = 0)
      WHERE     CASE
                  WHEN EXISTS (SELECT 1
                               FROM   #tmpyear
                               WHERE  iteration = 1
                                      AND prev_data = 1) THEN
                    1
                  ELSE
                    0
                END = 1;
>>>>>>> f751487e55... 3714 updated changes
||||||| parent of 5a82e4faf2... re #3714 Changes for Client Employee sick time
      SELECT clientid,
             eoremployeeid,
             workstate,
             city,
             totalworkedhours AS totalworkedhours,
             totalsicktimeavailable AS totalsicktimeavailable,
             totalsicktimetaken AS totalsicktimetaken,
             lastworkeddate,
             lastpaiddate,
             sickRule.rehireDate,
             GETDATE(),
             employeeworkdays,
             iseligible,
             ISNULL(prevyearsicktimeavailable, 0) AS prevyearsicktimeavailable,
             partialhours,
             rule_id,
             0,
             @V_Week_number
      FROM   #tmp_final_data sickRule
      WHERE  CASE
               WHEN EXISTS (SELECT 1
                            FROM   #tmpyear
                            WHERE  iteration = 1
                                   AND prev_data = 1) THEN
                 1
               ELSE
                 0
             END = 1;
=======
      SELECT    sickRule.clientid,
                sickRule.eoremployeeid,
                sickRule.workstate,
                sickRule.city,
                sickRule.totalworkedhours AS totalworkedhours,
                IIF (sr.front_load_hours > 0, sr.front_load_hours, sickRule.totalsicktimeavailable) AS totalsicktimeavailable,
                sickRule.totalsicktimetaken AS totalsicktimetaken,
                sickRule.lastworkeddate,
                sickRule.lastpaiddate,
                sickRule.rehiredate,
                GETDATE(),
                sickRule.employeeworkdays,
                IIF(ISNULL(sr.isforceeligibility, 0) = 1, 1, sickRule.iseligible),
                ISNULL(sickRule.prevyearsicktimeavailable, 0) AS prevyearsicktimeavailable,
                sickRule.partialhours,
                sickRule.rule_id,
                0,
                @V_Week_number
      FROM      #tmp_final_data sickRule
      LEFT JOIN #tmp_sick_accrual_rule sr ON sr.rule_id = sickRule.rule_id
                                             AND sr.is_deleted = 0
                                             AND sr.is_active = 1
                                             AND ((sickRule.eoremployeeid = sr.eoremployeeid
                                                   AND sickRule.clientid = sr.clientid
                                                   AND sr.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp a rule
                                                   OR (sickRule.clientid = sr.clientid
                                                       AND sr.client_sick_time_rule_id IS NOT NULL) -- Client a rule
                                                   OR (sr.eoremployeeid IS NULL
                                                       AND sr.clientid IS NULL))-- Standard a rule
      WHERE     CASE
                  WHEN EXISTS (SELECT 1
                               FROM   #tmpyear
                               WHERE  iteration = 1
                                      AND prev_data = 1) THEN
                    1
                  ELSE
                    0
                END = 1;
>>>>>>> 5a82e4faf2... re #3714 Changes for Client Employee sick time

      IF OBJECT_ID('tempdb.#tmp_emp_sick_rule') IS NOT NULL
        DROP TABLE #tmp_emp_sick_rule;

      IF OBJECT_ID('tempdb.#tmp_variables') IS NOT NULL
        DROP TABLE #tmp_variables;

      IF OBJECT_ID('tempdb.#tmp_sick_time_details') IS NOT NULL
        DROP TABLE #tmp_sick_time_details;

      IF OBJECT_ID('tempdb.#tmp_sick_details') IS NOT NULL
        DROP TABLE #tmp_sick_details;

      IF OBJECT_ID('tempdb.#tmp_aagrt') IS NOT NULL
        DROP TABLE #tmp_aagrt;

      IF OBJECT_ID('tempdb.#tmp_final_data') IS NOT NULL
        DROP TABLE #tmp_final_data;

      IF @V_Row_Count > 0
        BEGIN
            -- Maintain history
            INSERT INTO CapsPay.Sick_Time_Accrual_Processed_History_Data
                        (client_id,
                         eor_employee_id,
                         work_state,
                         city,
                         total_worked_hours,
                         total_sick_time_availble,
                         total_sick_time_taken,
                         last_worked_date,
                         last_paid_date,
                         rehire_date,
                         last_run_date,
                         num_worked_days,
                         is_eligible,
                         prev_year_sick_time_available,
                         partial_hours,
                         rule_id,
                         processed_week_number)
            SELECT DISTINCT
<<<<<<< HEAD
                   client_id,
                   eor_employee_id,
                   work_state,
                   city,
                   total_worked_hours,
                   total_sick_time_availble,
                   total_sick_time_taken,
                   last_worked_date,
                   last_paid_date,
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
                   rehire_date,
||||||| parent of 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time
                   sp.Rehire_Date,
=======
                   sp.rehire_date,
>>>>>>> 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time
||||||| parent of 16b1677131... revert 3714
                   sp.rehire_date,
=======
                   sp.Rehire_Date,
>>>>>>> 16b1677131... revert 3714
||||||| parent of f751487e55... 3714 updated changes
                   sp.Rehire_Date,
=======
                   sp.rehire_date,
>>>>>>> f751487e55... 3714 updated changes
                   last_run_date,
                   num_worked_days,
                   is_eligible,
                   prev_year_sick_time_available,
                   partial_hours,
                   rule_id,
||||||| parent of 5a82e4faf2... re #3714 Changes for Client Employee sick time
                   client_id,
                   eor_employee_id,
                   work_state,
                   city,
                   total_worked_hours,
                   total_sick_time_availble,
                   total_sick_time_taken,
                   last_worked_date,
                   last_paid_date,
                   sp.Rehire_Date,
                   last_run_date,
                   num_worked_days,
                   is_eligible,
                   prev_year_sick_time_available,
                   partial_hours,
                   rule_id,
=======
                   sp.client_id,
                   sp.eor_employee_id,
                   sp.work_state,
                   sp.city,
                   sp.total_worked_hours,
                   sp.total_sick_time_availble,
                   sp.total_sick_time_taken,
                   sp.last_worked_date,
                   sp.last_paid_date,
                   sp.rehire_date,
                   sp.last_run_date,
                   sp.num_worked_days,
                   sp.is_eligible,
                   sp.prev_year_sick_time_available,
                   sp.partial_hours,
                   sp.rule_id,
>>>>>>> 5a82e4faf2... re #3714 Changes for Client Employee sick time
                   @V_Week_number
            FROM   CapsPay.Sick_Time_Accrual_Processed_Data sp
            WHERE  sp.last_run_date = FORMAT(GETDATE(), 'yyyy-MM-dd')
                   AND sp.is_deleted = 0
                   AND ISNULL(sp.tmp_id, 0) = 1
                   AND CASE
                         WHEN EXISTS (SELECT 1
                                      FROM   #tmpyear
                                      WHERE  iteration = 2) THEN
>>>>>>> effb16187e... re #3711 changes For Client Sick time Rule to CapspayDb Folder
                           1
<<<<<<< HEAD
<<<<<<< HEAD
                         ELSE
                           0
                       END = 1;

            UPDATE CapsPay.Sick_Time_Accrual_Processed_Data
            SET    tmp_id = NULL
            WHERE  tmp_id = 1
                   AND is_deleted = 0;
        END;
  END;

||||||| parent of f661d13f88... re #3711 changes For Client Sick time Rule to CapspayDb Folder
                    FROM   #tmp_final_data sickRule
                           LEFT JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.Rule_Id = sickRule.Rule_Id AND sr.Is_Deleted=0 AND sr.Is_Active=1
                    WHERE  sickRule.employeeaccrualid IS NULL;

        SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;

        INSERT INTO CapsPay.Sick_Time_Accrual_Processed_History_Data (   Client_Id ,
                                                                         Eor_Employee_Id ,
                                                                         Work_State ,
                                                                         City ,
                                                                         Total_Worked_Hours ,
                                                                         Total_Sick_Time_Availble ,
                                                                         Total_Sick_Time_Taken ,
                                                                         Last_Worked_Date ,
                                                                         Last_Paid_Date ,
                                                                         Rehire_Date ,
                                                                         Last_Run_Date ,
                                                                         Num_Worked_Days ,
                                                                         Is_Eligible ,
                                                                         prev_year_sick_time_available ,
                                                                         partial_hours ,
                                                                         rule_id ,
                                                                         is_deleted ,
                                                                         processed_week_number
                                                                     )
                    SELECT clientId ,
                           eorEmployeeId ,
                           workState ,
                           City ,
                           totalworkedhours AS totalworkedhours ,
                           totalsicktimeavailable AS totalsicktimeavailable ,
                           totalsicktimetaken AS totalsicktimetaken ,
                           lastWorkedDate ,
                           lastPaidDate ,
                           NULL ,
                           GETDATE() ,
                           employeeworkdays ,
                           isEligible ,
                           ISNULL(prevyearsicktimeavailable, 0) AS prevyearsicktimeavailable ,
                           partialHours ,
                           rule_id ,
                           0 ,
                           @V_Week_number
                    FROM   #tmp_final_data sickRule
                    WHERE  CASE WHEN EXISTS (   SELECT 1
                                                FROM   #tmpyear
                                                WHERE  iteration = 1
                                                       AND prev_data = 1
                                            ) THEN 1
                                ELSE 0
                           END = 1;

        IF OBJECT_ID('tempdb..#tmp_emp_sick_rule') IS NOT NULL
            DROP TABLE #tmp_emp_sick_rule;

        IF OBJECT_ID('tempdb..#tmp_variables') IS NOT NULL
            DROP TABLE #tmp_variables;

        IF OBJECT_ID('tempdb..#tmp_sick_time_details') IS NOT NULL
            DROP TABLE #tmp_sick_time_details;

        IF OBJECT_ID('tempdb..#tmp_sick_details') IS NOT NULL
            DROP TABLE #tmp_sick_details;

        IF OBJECT_ID('tempdb..#tmp_aagrt') IS NOT NULL
            DROP TABLE #tmp_aagrt;

        IF OBJECT_ID('tempdb..#tmp_final_data') IS NOT NULL
            DROP TABLE #tmp_final_data;

        IF @V_Row_Count > 0
            BEGIN


                -- Maintain history
                INSERT INTO CapsPay.Sick_Time_Accrual_Processed_History_Data (   Client_Id ,
                                                                                 Eor_Employee_Id ,
                                                                                 Work_State ,
                                                                                 City ,
                                                                                 Total_Worked_Hours ,
                                                                                 Total_Sick_Time_Availble ,
                                                                                 Total_Sick_Time_Taken ,
                                                                                 Last_Worked_Date ,
                                                                                 Last_Paid_Date ,
                                                                                 Rehire_Date ,
                                                                                 Last_Run_Date ,
                                                                                 Num_Worked_Days ,
                                                                                 Is_Eligible ,
                                                                                 prev_year_sick_time_available ,
                                                                                 partial_hours ,
                                                                                 rule_id ,
                                                                                 processed_week_number
                                                                             )
                            SELECT DISTINCT Client_Id ,
                                   Eor_Employee_Id ,
                                   Work_State ,
                                   City ,
                                   Total_Worked_Hours ,
                                   Total_Sick_Time_Availble ,
                                   Total_Sick_Time_Taken ,
                                   Last_Worked_Date ,
                                   Last_Paid_Date ,
                                   Rehire_Date ,
                                   Last_Run_Date ,
                                   Num_Worked_Days ,
                                   Is_Eligible ,
                                   prev_year_sick_time_available ,
                                   partial_hours ,
                                   rule_id ,
                                   @V_Week_number
                            FROM   CapsPay.Sick_Time_Accrual_Processed_Data sp
                            WHERE  Last_Run_Date = FORMAT(
                                                             GETDATE() ,
                                                             'yyyy-MM-dd'
                                                         )
                                   AND is_deleted = 0
                                   AND ISNULL(tmp_id, 0) = 1
                                   AND CASE WHEN EXISTS (   SELECT 1
                                                            FROM   #tmpyear
                                                            WHERE  iteration = 2
                                                        ) THEN 1
                                            ELSE 0
                                       END = 1;

                UPDATE CapsPay.Sick_Time_Accrual_Processed_Data
                SET    tmp_id = NULL
                WHERE  tmp_id = 1
                       AND is_deleted = 0;
            END;


    END;
GO
=======
                         ELSE
                           0
                       END = 1;

            UPDATE CapsPay.Sick_Time_Accrual_Processed_Data
            SET    tmp_id = NULL
            WHERE  tmp_id = 1
                   AND is_deleted = 0;
        END;
  END; 
>>>>>>> f661d13f88... re #3711 changes For Client Sick time Rule to CapspayDb Folder
||||||| parent of effb16187e... re #3711 changes For Client Sick time Rule to CapspayDb Folder
                    FROM   #tmp_final_data sickRule
                           LEFT JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.Rule_Id = sickRule.Rule_Id AND sr.Is_Deleted=0 AND sr.Is_Active=1
                    WHERE  sickRule.employeeaccrualid IS NULL;

        SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;

        INSERT INTO CapsPay.Sick_Time_Accrual_Processed_History_Data (   Client_Id ,
                                                                         Eor_Employee_Id ,
                                                                         Work_State ,
                                                                         City ,
                                                                         Total_Worked_Hours ,
                                                                         Total_Sick_Time_Availble ,
                                                                         Total_Sick_Time_Taken ,
                                                                         Last_Worked_Date ,
                                                                         Last_Paid_Date ,
                                                                         Rehire_Date ,
                                                                         Last_Run_Date ,
                                                                         Num_Worked_Days ,
                                                                         Is_Eligible ,
                                                                         prev_year_sick_time_available ,
                                                                         partial_hours ,
                                                                         rule_id ,
                                                                         is_deleted ,
                                                                         processed_week_number
                                                                     )
                    SELECT clientId ,
                           eorEmployeeId ,
                           workState ,
                           City ,
                           totalworkedhours AS totalworkedhours ,
                           totalsicktimeavailable AS totalsicktimeavailable ,
                           totalsicktimetaken AS totalsicktimetaken ,
                           lastWorkedDate ,
                           lastPaidDate ,
                           NULL ,
                           GETDATE() ,
                           employeeworkdays ,
                           isEligible ,
                           ISNULL(prevyearsicktimeavailable, 0) AS prevyearsicktimeavailable ,
                           partialHours ,
                           rule_id ,
                           0 ,
                           @V_Week_number
                    FROM   #tmp_final_data sickRule
                    WHERE  CASE WHEN EXISTS (   SELECT 1
                                                FROM   #tmpyear
                                                WHERE  iteration = 1
                                                       AND prev_data = 1
                                            ) THEN 1
                                ELSE 0
                           END = 1;

        IF OBJECT_ID('tempdb..#tmp_emp_sick_rule') IS NOT NULL
            DROP TABLE #tmp_emp_sick_rule;

        IF OBJECT_ID('tempdb..#tmp_variables') IS NOT NULL
            DROP TABLE #tmp_variables;

        IF OBJECT_ID('tempdb..#tmp_sick_time_details') IS NOT NULL
            DROP TABLE #tmp_sick_time_details;

        IF OBJECT_ID('tempdb..#tmp_sick_details') IS NOT NULL
            DROP TABLE #tmp_sick_details;

        IF OBJECT_ID('tempdb..#tmp_aagrt') IS NOT NULL
            DROP TABLE #tmp_aagrt;

        IF OBJECT_ID('tempdb..#tmp_final_data') IS NOT NULL
            DROP TABLE #tmp_final_data;

        IF @V_Row_Count > 0
            BEGIN


                -- Maintain history
                INSERT INTO CapsPay.Sick_Time_Accrual_Processed_History_Data (   Client_Id ,
                                                                                 Eor_Employee_Id ,
                                                                                 Work_State ,
                                                                                 City ,
                                                                                 Total_Worked_Hours ,
                                                                                 Total_Sick_Time_Availble ,
                                                                                 Total_Sick_Time_Taken ,
                                                                                 Last_Worked_Date ,
                                                                                 Last_Paid_Date ,
                                                                                 Rehire_Date ,
                                                                                 Last_Run_Date ,
                                                                                 Num_Worked_Days ,
                                                                                 Is_Eligible ,
                                                                                 prev_year_sick_time_available ,
                                                                                 partial_hours ,
                                                                                 rule_id ,
                                                                                 processed_week_number
                                                                             )
                            SELECT DISTINCT Client_Id ,
                                   Eor_Employee_Id ,
                                   Work_State ,
                                   City ,
                                   Total_Worked_Hours ,
                                   Total_Sick_Time_Availble ,
                                   Total_Sick_Time_Taken ,
                                   Last_Worked_Date ,
                                   Last_Paid_Date ,
                                   Rehire_Date ,
                                   Last_Run_Date ,
                                   Num_Worked_Days ,
                                   Is_Eligible ,
                                   prev_year_sick_time_available ,
                                   partial_hours ,
                                   rule_id ,
                                   @V_Week_number
                            FROM   CapsPay.Sick_Time_Accrual_Processed_Data sp
                            WHERE  Last_Run_Date = FORMAT(
                                                             GETDATE() ,
                                                             'yyyy-MM-dd'
                                                         )
                                   AND is_deleted = 0
                                   AND ISNULL(tmp_id, 0) = 1
                                   AND CASE WHEN EXISTS (   SELECT 1
                                                            FROM   #tmpyear
                                                            WHERE  iteration = 2
                                                        ) THEN 1
                                            ELSE 0
                                       END = 1;

                UPDATE CapsPay.Sick_Time_Accrual_Processed_Data
                SET    tmp_id = NULL
                WHERE  tmp_id = 1
                       AND is_deleted = 0;
            END;


    END;
GO
=======
                         ELSE
                           0
                       END = 1;

            UPDATE CapsPay.Sick_Time_Accrual_Processed_Data
            SET    tmp_id = NULL
            WHERE  tmp_id = 1
                   AND is_deleted = 0;
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
        END;
<<<<<<< HEAD
<<<<<<< HEAD
  END; 
>>>>>>> effb16187e... re #3711 changes For Client Sick time Rule to CapspayDb Folder
||||||| parent of 7bdd599a7c... re #3714 #3711 Reverted Changes
  END; 
=======
  END;

GO 
>>>>>>> 7bdd599a7c... re #3714 #3711 Reverted Changes
||||||| parent of 74fb353597... re #3714 #3711 Reverted Changes
  END; 
=======
||||||| parent of 16b1677131... revert 3714
        END;
=======
        END;	
>>>>>>> 16b1677131... revert 3714
||||||| parent of f751487e55... 3714 updated changes
        END;	
=======
        END;
>>>>>>> f751487e55... 3714 updated changes
||||||| parent of 5a82e4faf2... re #3714 Changes for Client Employee sick time
        END;	
=======
        END;
>>>>>>> 5a82e4faf2... re #3714 Changes for Client Employee sick time
  END;

<<<<<<< HEAD
GO 
>>>>>>> 74fb353597... re #3714 #3711 Reverted Changes
||||||| parent of 5a82e4faf2... re #3714 Changes for Client Employee sick time
=======
GO 
>>>>>>> 5a82e4faf2... re #3714 Changes for Client Employee sick time
