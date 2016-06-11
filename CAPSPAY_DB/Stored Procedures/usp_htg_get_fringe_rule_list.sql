SET Ansi_nulls ON

Go

SET Quoted_identifier ON

Go

CREATE PROCEDURE [CapsPay].[usp_htg_get_fringe_rule_list] @P_Timecard_Header_Id BIGINT,
                                                         @P_Pass               INT,--1 - Is_Pay_to_Employee, 2 - Is_Bill_to_client
                                                         @P_Accrual            INT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      BEGIN Try
          IF @P_Timecard_Header_Id IS NULL
              OR @P_Pass = 0
            RETURN;

          DECLARE @V_Client_Id INT = (SELECT DISTINCT
                    client_id
             FROM   Capspay.Vw_Tch_To_Client_Keys
             WHERE  timecard_header_id = @P_Timecard_Header_Id)

          IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
            DROP TABLE #tmp_gross_lines

          SELECT *
          INTO   #tmp_gross_lines
          FROM   Capspay.Vw_Gross_Lines
          WHERE  timecard_header_id = @P_Timecard_Header_Id

          -- Ticket 2062 - Update Scale Rates if any change since TCG row created
          IF OBJECT_ID('tempdb..#tmp_tcg_scale_cards') IS NOT NULL
            DROP TABLE #tmp_tcg_scale_cards

          SELECT     tcg.timecard_gross_id,
                     scale_rate.benefit_hourly_scale_rate,
                     scale_rate.hourly_scale_rate
          INTO       #tmp_tcg_scale_cards
          FROM       Capspay.Tc_Timecard_Gross tcg
          INNER JOIN Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tcg.timecard_header_id
                                                    AND tcd.is_deleted = 0
          INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON tcg.schedule_occupation_id = sched_occ.schedule_occupation_id
                                                                 AND sched_occ.is_deleted = 0
          INNER JOIN Capspay.Hg_Scale_Rate scale_rate ON sched_occ.schedule_occupation_id = scale_rate.schedule_occupation_id
                                                         AND scale_rate.is_deleted = 0
          WHERE      tcg.timecard_header_id = @P_Timecard_Header_Id
                     AND tcg.is_deleted = 0
                     AND scale_rate.scale_rate_id = (SELECT TOP(1) t2.scale_rate_id
                                                     FROM   Capspay.Hg_Scale_Rate t2
                                                     WHERE  t2.schedule_occupation_id = scale_rate.schedule_occupation_id
                                                            AND t2.is_deleted = 0
                                                            AND t2.effective_date <= isnull(tcg.work_start_date, tcd.g_date)
                                                     ORDER  BY
                                                      t2.effective_date DESC,
                                                      t2.updated_on DESC,
                                                      t2.scale_rate_id DESC)
                     AND (tcg.hourly_scale_rate != scale_rate.hourly_scale_rate
                           OR tcg.benefit_hourly_scale_rate != scale_rate.benefit_hourly_scale_rate)

          CREATE INDEX Tmp_tcg_scale_cards
            ON #tmp_tcg_scale_cards (timecard_gross_id)

          --
          UPDATE Capspay.Tc_Timecard_Gross
          SET    benefit_hourly_scale_rate = isnull(tcgsc.benefit_hourly_scale_rate, 0),
                 hourly_scale_rate = isnull(tcgsc.hourly_scale_rate, 0)
          FROM   Capspay.Tc_Timecard_Gross tcg,
                 #tmp_tcg_scale_cards tcgsc
          WHERE  tcg.timecard_gross_id = tcgsc.timecard_gross_id

          --
          IF OBJECT_ID('tempdb..#tmp_tcg_np') IS NOT NULL
            DROP TABLE #tmp_tcg_np

          SELECT tcg.timecard_header_id,
                 tcg.timecard_day_id,
                 SUM(tcg.pay_amount) AS np_amount
          INTO   #tmp_tcg_np
          FROM   #tmp_gross_lines tcg
          WHERE  tcg.timecard_header_id = @P_Timecard_Header_Id
                 AND tcg.pay_type_code = 'NP'
                 AND tcg.is_deleted = 0
          GROUP  BY
            tcg.timecard_header_id,
            tcg.timecard_day_id

          CREATE INDEX Tmp_tcg_np
            ON #tmp_tcg_np (timecard_header_id)

          CREATE INDEX Tmp_tcg_np2
            ON #tmp_tcg_np (timecard_day_id)

          IF OBJECT_ID('tempdb..#tmp_tcg_cards') IS NOT NULL
            DROP TABLE #tmp_tcg_cards

          SELECT          tcg.timecard_gross_id,
                          isnull(tcg.contract_id, tch.contract_id) AS Contract_id,
                          un_cont.union_contract_id,
                          sched_occ.schedule_id,
                          proj_cat.project_category_id,
                          proj_cat.project_category,
                          proj_spr.project_special_rule_id,
                          proj_spr.project_special_rule,
                          proj_budget_type.budget_type_id,
                          proj_budget_type.budget_type,
                          CONVERT(VARCHAR, NULL) AS G_Work_Zone,
                          NULL AS G_Is_On_Prod,
                          CONVERT(VARCHAR, NULL) AS work_status,
                          CONVERT(VARCHAR, NULL) AS work_status_desc,
                          COALESCE(tch.guarantee_days, 0) AS guaranteeDays,
                          99 AS G_Work_Day_Num,
                          tcg.work_start_date,
                          cl.client_id,
                          cl_type.client_type,
                          pb.batch_id,
                          cl_emp.employee_id,
                          cl_emp.ssn,
                          isnull(tcg.project_employee_id, tch.project_employee_id) AS Project_Employee_Id,
                          tch.timecard_header_id,
                          tc_type.timecard_type,
                          COALESCE(tch.is_allow_partial_work_week, 0) AS Is_Allow_Partial_Work_Week,
                          tch.start_of_week,
                          tch.is_calc_error AS Is_Calc_Error,
                          COALESCE(prev_tc_type.timecard_type, tc_type.timecard_type) AS prev_timecard_type,
                          tch.update_count AS tchUpdateCount,
                          tcg.timecard_day_id,
                          tcg.work_start_date AS dateWorkStartDate,
                          CONVERT(VARCHAR, tcg.work_start_date, 100) AS shortWorkStartDate,
                          tcg.schedule_occupation_id,
                          tcg.pay_type_code,
                          tcg.multiplier,
                          tch.rate_units AS rateUnits,
                          tcg.pay_rate AS Pay_Rate,
                          tcg.hourly_pay_rate AS Hourly_Pay_Rate,
                          tcg.hourly_ot_rate AS Hourly_Ot_Rate,
                          CASE
                            WHEN COALESCE(tcg.benefit_hourly_scale_rate, 0.00) > 0 THEN
                              COALESCE(tcg.benefit_hourly_scale_rate, 0.00)
                            ELSE
                              tcg.hourly_scale_rate
                          END AS hourlyScaleRate,
                          CASE
                            WHEN tcg.pay_type_code = 'NP' THEN
                              0
                            ELSE
                              tcg.pay_units
                          END AS payUnits,
                          CASE
                            WHEN tcg.pay_type_code = 'NP' THEN
                              0
                            ELSE
                              tcg.pension_hours
                          END AS pensionHours,
                          0 AS guaranteeHours,
                          isnull(tc_gross.actual_work_hours, 0) AS actualWorkHours,
                          CASE
                            WHEN tcg.is_fringeable = 1 THEN
                              tcg.pay_amount
                            ELSE
                              0.00
                          END AS fringeableAmount,
                          CASE
                            WHEN tcg.is_fringeable = 0 THEN
                              tcg.pay_amount
                            ELSE
                              0.00
                          END AS nonFringeableAmount,
                          COALESCE(np.np_amount, 0) AS npAmount,
                          tcg.work_end_date,
                          pt.[description],
                          tcg.is_holiday,
                          tcg.is_vacation,
                          sched_occ.[description] AS jobTitle,
                          pt.scale scaleMultiplier,
                          tcg.work_state AS workState,
                          un.union_local_id AS unionLocalId,
                          un.union_id AS unionId,
                          tcg.project_location_id AS projectLocationId,
                          tcg.location_id AS locationId,
                          tcg.geocode AS geocode,
                          tcg.occupation_id AS occupationId,
                          tcg.tk1_val AS tk1Value,
                          tcg.tk2_val AS tk2Value,
                          tcg.tk3_val AS tk3Value,
                          tcg.tk4_val AS tk4Value,
                          tcg.tk5_val AS tk5Value,
                          tcg.tk6_val AS tk6Value,
                          tcg.tk7_val AS tk7Value,
                          tcg.tk8_val AS tk8Value,
                          tcg.tk9_val AS tk9Value,
                          tcg.tk10_val AS tk10Value
          INTO            #tmp_tcg_cards
          FROM            #tmp_gross_lines tcg
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
                                                            AND tch.is_deleted = 0
          INNER JOIN      Capspay.Pr_Pay_Type pt ON tcg.pay_type_id = pt.pay_type_id
                                                    AND pt.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                 AND pb.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                     AND proj.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                  AND cl.is_deleted = 0
          INNER JOIN      Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
                                                                  AND proj_emp.is_deleted = 0
          INNER JOIN      Capspay.Em_Employee cl_emp ON proj_emp.employee_id = cl_emp.employee_id
                                                        AND cl_emp.is_deleted = 0
          INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON tcg.schedule_occupation_id = sched_occ.schedule_occupation_id
                                                                      AND sched_occ.is_deleted = 0
          INNER JOIN      Capspay.Hg_Contract cont ON isnull(tcg.contract_id, tch.contract_id) = cont.contract_id
                                                      AND cont.is_deleted = 0
          LEFT OUTER JOIN Capspay.Ax_Union_Local un ON isnull(tcg.union_local_id, tch.union_local_id) = un.union_local_id
          LEFT OUTER JOIN Capspay.Hg_Union_Contract un_cont ON isnull(tcg.contract_id, tch.contract_id) = un_cont.contract_id
                                                               AND isnull(tcg.union_local_id, tch.union_local_id) = un_cont.union_local_id
          LEFT OUTER JOIN #tmp_tcg_np np ON np.timecard_day_id = tcg.timecard_day_id
          LEFT OUTER JOIN Capspay.Cl_Project_Category proj_cat ON proj_cat.project_category_id = proj.project_category_id
                                                                  AND proj_cat.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Project_Special_Rule proj_spr ON proj_spr.project_special_rule_id = proj.project_special_rule_id
                                                                      AND proj_spr.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Budget_Type proj_budget_type ON proj_budget_type.budget_type_id = proj.budget_type_id
                                                                     AND proj_budget_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Client_Type cl_type ON cl_type.client_type_id = cl.client_type_id
                                                            AND cl_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Type tc_type ON tc_type.timecard_type_id = tch.timecard_type_id
                                                              AND tc_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Type prev_tc_type ON prev_tc_type.timecard_type_id = tch.prev_timecard_type_id
                                                                   AND prev_tc_type.is_deleted = 0
          LEFT JOIN       Capspay.Tc_Timecard_Gross tc_gross ON tc_gross.timecard_gross_id = tcg.timecard_gross_id
                                                                AND tc_gross.is_deleted = 0
          WHERE           tcg.timecard_header_id = @P_Timecard_Header_Id
                          AND tcg.is_deleted = 0
          ORDER           BY
            tcg.work_start_date,
            COALESCE(tcg.timecard_day_id, 999999999)

          CREATE INDEX Tmp_tcg_cards
            ON #tmp_tcg_cards (contract_id)

          CREATE INDEX Tmp_tcg_cards2
            ON #tmp_tcg_cards (union_contract_id)

          CREATE INDEX Tmp_tcg_cards3
            ON #tmp_tcg_cards (schedule_id)

          CREATE INDEX Tmp_tcg_cards4
            ON #tmp_tcg_cards (timecard_header_id)

          CREATE INDEX Tmp_tcg_cards5
            ON #tmp_tcg_cards (timecard_day_id)

          IF OBJECT_ID('tempdb..#tmp_tcg_max_day') IS NOT NULL
            DROP TABLE #tmp_tcg_max_day

          SELECT timecard_header_id,
                 MAX(COALESCE(timecard_day_id, -1)) AS timecard_day_id
          INTO   #tmp_tcg_max_day
          FROM   #tmp_tcg_cards
          GROUP  BY
            timecard_header_id

          CREATE INDEX Tmp_tcg_max_day
            ON #tmp_tcg_max_day (timecard_header_id)

          --
          UPDATE #tmp_tcg_cards
          SET    timecard_day_id = t2.timecard_day_id,
                 g_work_zone = tcd.g_work_zone,
                 g_is_on_prod = tcd.g_is_on_prod,
                 work_status = tcd.work_status,
                 work_status_desc = tcd.work_status,
                 g_work_day_num = tcd.g_work_day_num,
                 guaranteehours = tcd.g_guarantee_hours
          FROM   #tmp_tcg_cards t1
                 JOIN #tmp_tcg_max_day t2 ON t1.timecard_header_id = t2.timecard_header_id
                 INNER JOIN Capspay.Tc_Timecard_Day tcd ON tcd.timecard_day_id = t2.timecard_day_id
          WHERE  t1.timecard_day_id IS NULL
                 AND t2.timecard_day_id != -1

          --
          SELECT     tcg.contract_id AS contractId,
                     tcg.union_contract_id AS unionContractId,
                     tcg.schedule_id AS scheduleId,
                     tcg.project_category AS projectCategory,
                     tcg.project_special_rule AS projectSpecialRule,
                     tcg.budget_type AS budgetType,
                     tcg.g_work_zone AS workZone,
                     tcg.workstate AS workState,
                     tcg.g_is_on_prod AS isOnProd,
                     tcg.work_status AS workStatus,
                     tcg.work_status_desc AS workStatusDescription,
                     tcg.guaranteedays AS guaranteeDays,
                     tcg.g_work_day_num AS workDayNumber,
                     tcg.work_start_date AS workStartDate,
                     tcg.client_id AS clientId,
                     tcg.client_type AS clientType,
                     tcg.batch_id AS batchId,
                     tcg.employee_id AS employeeId,
                     tcg.ssn AS ssn,
                     tcg.project_employee_id AS projectEmployeeId,
                     tcg.timecard_header_id AS timecardHeaderId,
                     tcg.timecard_type AS timecardType,
                     tcg.is_allow_partial_work_week AS isAllowPartialWorkWeek,
                     tcg.start_of_week,
                     tcg.is_calc_error AS calculationError,
                     tcg.prev_timecard_type AS previousTimecardType,
                     tcg.tchupdatecount AS timecardHeaderUpdateCount,
                     tcg.timecard_day_id AS timecardDayId,
                     tcg.dateworkstartdate AS dateWorkStartDate,
                     tcg.shortworkstartdate AS shortWorkStartDate,
                     tcg.schedule_occupation_id AS scheduleOccupationId,
                     tcg.pay_type_code AS payTypeCode,
                     (SELECT     TOP 1 frd.amount
                      FROM       #tmp_tcg_cards itcg
                      INNER JOIN Capspay.Fr_Fringe_Rule_Assignment fra ON itcg.contract_id = fra.contract_id
                                                                          AND (fra.union_contract_id = itcg.union_contract_id
                                                                                OR fra.union_contract_id IS NULL)
                                                                          AND (fra.schedule_id = itcg.schedule_id
                                                                                OR fra.schedule_id IS NULL)
                                                                          AND (fra.schedule_occupation_id = itcg.schedule_occupation_id
                                                                                OR fra.schedule_occupation_id IS NULL)
                                                                          AND (fra.project_category_id = itcg.project_category_id
                                                                                OR COALESCE(fra.project_category_id, '') = '')
                                                                          AND (fra.project_special_rule_id = itcg.project_special_rule_id
                                                                                OR fra.project_special_rule_id IS NULL)
                                                                          AND (fra.budget_type_id = itcg.budget_type_id
                                                                                OR fra.budget_type_id IS NULL)
                                                                          AND fra.work_zone IN(itcg.g_work_zone, '')
                                                                          AND fra.is_prod IN(itcg.g_is_on_prod, '')
                                                                          AND COALESCE(fra.day_type, '') IN(itcg.work_status, '')
                                                                          AND COALESCE(fra.work_status_desc, '') IN(itcg.work_status, '')
                                                                          AND fra.day_number IN(itcg.g_work_day_num, '')
                                                                          AND fra.day_of_week IN(DATEPART(Day, itcg.work_start_date), '')
                                                                          AND fra.is_deleted = 0
                      INNER JOIN Capspay.Fr_Fringe_Rule fr ON fr.fr_fringe_rule_id = fra.fr_fringe_rule_id
                                                              AND fr.is_deleted = 0
                      INNER JOIN Capspay.Fr_Fringe_Line fl ON fr.fr_fringe_rule_id = fl.fr_fringe_rule_id
                                                              AND fl.is_deleted = 0
                      INNER JOIN Capspay.Fr_Fringe_Line_Detail frd ON fl.fr_fringe_line_id = frd.fr_fringe_line_id
                                                                      AND frd.is_deleted = 0
                                                                      AND (frd.[expiry_date] IS NULL
                                                                            OR frd.[expiry_date] <= GETDATE())
                      WHERE      fl.pay_type_code = itcg.pay_type_code
                                 AND tcg.timecard_gross_id = itcg.timecard_gross_id
                      ORDER      BY
                       frd.[expiry_date] DESC) AS payTypeFringeAmount,
                     tcg.multiplier AS multiplier,
                     tcg.rateunits AS rateUnits,
                     tcg.pay_rate AS payRate,
                     tcg.hourly_pay_rate AS hourlyPayRate,
                     tcg.hourly_ot_rate AS hourlyOTRate,
                     tcg.hourlyscalerate AS hourlyScaleRate,
                     tcg.payunits AS payUnits,
                     tcg.pensionhours,
                     tcg.guaranteehours AS guaranteeHours,
                     tcg.actualworkhours AS actualWorkHours,
                     tcg.fringeableamount AS fringeableAmount,
                     tcg.nonfringeableamount AS nonFringeableAmount,
                     COALESCE(fl.is_include_np, 0) AS includeNP,
                     CASE
                       WHEN COALESCE(fl.is_include_np, 0) = 1 THEN
                         COALESCE(tcg.npamount, 0)
                       ELSE
                         0.00
                     END AS npAmount,
                     tcg.work_end_date AS workEndDate,
                     tcg.[description] AS description,
                     tcg.is_holiday AS isHoliday,
                     tcg.is_vacation AS isVacation,
                     --select tcg.*,
                     fra.fr_fringe_rule_assignment_id AS fringeRuleAssignmentId,
                     fr.fr_fringe_rule_id AS fringeRuleId,
                     fl.fr_fringe_line_id AS fringeLineId,
                     fr.fringe_code AS fringeCode,
                     CASE
                       WHEN ft.fringe_sub_type > ' ' THEN
                         ft.fringe_type + '-' + ft.fringe_sub_type
                       ELSE
                         ft.fringe_type
                     END AS fringeType,
                     CASE
                       WHEN ft.fringe_sub_type > ' ' THEN
                         CASE
                           WHEN fl.is_pay_to_employee = 1 THEN
                             CONVERT(VARCHAR, tcg.work_start_date, 100)
                             + ' ' + fr.fringe_code + ' - ' + ft.fringe_type
                             + ' - ' + ft.fringe_sub_type + ' (Employee) - '
                             + frd.multiplier_code
                           ELSE
                             CONVERT(VARCHAR, tcg.work_start_date, 100)
                             + ' ' + fr.fringe_code + ' - ' + ft.fringe_type
                             + ' - ' + ft.fringe_sub_type + ' (Employer) - '
                             + frd.multiplier_code
                         END
                       ELSE
                         CASE
                           WHEN fl.is_pay_to_employee = 1 THEN
                             CONVERT(VARCHAR, tcg.work_start_date, 100)
                             + ' ' + fr.fringe_code + ' - ' + ft.fringe_type
                             + ' (Employee) - ' + frd.multiplier_code
                           ELSE
                             CONVERT(VARCHAR, tcg.work_start_date, 100)
                             + ' ' + fr.fringe_code + ' - ' + ft.fringe_type
                             + ' (Employer) - ' + frd.multiplier_code
                         END
                     END AS fringeDayDescription,
                     fl.pay_type_code AS fringePayTypeCode,
                     frd.multiplier_code AS multiplierCode,
                     frd.effective_date AS fringeEffectiveDate,
                     frd.amount AS multiplierAmount,
                     fl.is_pay_to_employee AS payToEmployee,
                     fl.is_bill_to_client AS billToClient,
                     frd.rounding_code AS roundingCode,
                     frd.min_units AS minimumUnits,
                     frd.max_units AS maximumUnits,
                     frd.max_units_daily AS maximumUnitsDaily,
                     frd.cap_daily AS capDaily,
                     frd.cap_episode AS capEpisode,
                     frd.cap_project AS capProject,
                     frd.cap_annual AS capAnnual,
                     COALESCE(frd.cap_annual_per_client, 0.00) AS capAnnualPerClient,
                     CASE
                       WHEN tcg.work_end_date > COALESCE(frd.expiry_date, '2099-12-31') THEN
                         1
                       ELSE
                         0
                     END AS isExpired,
                     CASE
                       WHEN (frd.multiplier_code IN('DAY', 'WEEK'))
                            AND tcg.work_end_date != tcg.work_start_date THEN
                         1
                       ELSE
                         0
                     END AS isMultiDayError,
                     tcg.jobtitle,
                     tcg.scalemultiplier,
                     tcg.unionlocalid,
                     tcg.unionid,
                     tcg.projectlocationid,
                     tcg.geocode,
                     tcg.locationid,
                     tcg.occupationid,
                     tcg.tk1value,
                     tcg.tk2value,
                     tcg.tk3value,
                     tcg.tk4value,
                     tcg.tk5value,
                     tcg.tk6value,
                     tcg.tk7value,
                     tcg.tk8value,
                     tcg.tk9value,
                     tcg.tk10value,
                     row_number()
                       OVER(
                         ORDER BY tcg.client_id, tcg.employee_id, tcg.ssn, tcg.batch_id, tcg.start_of_week, tcg.timecard_header_id, tcg.work_start_date, tcg.work_end_date,
                       COALESCE(tcg.timecard_day_id,
                       999999999),
                       fr.fr_fringe_rule_id, ft.calc_order, fl.fr_fringe_line_id, fl.pay_type_code, tcg.schedule_occupation_id, tcg.pay_type_code, tcg.multiplier) AS rownum
          INTO       #tmp_fringe_results
          FROM       #tmp_tcg_cards tcg
          INNER JOIN Capspay.Fr_Fringe_Rule_Assignment fra ON tcg.contract_id = fra.contract_id
                                                              AND (fra.union_contract_id = tcg.union_contract_id
                                                                    OR fra.union_contract_id IS NULL)
                                                              AND (fra.schedule_id = tcg.schedule_id
                                                                    OR fra.schedule_id IS NULL)
                                                              AND (fra.schedule_occupation_id = tcg.schedule_occupation_id
                                                                    OR fra.schedule_occupation_id IS NULL)
                                                              AND (fra.project_category_id = tcg.project_category_id
                                                                    OR fra.project_category_id IS NULL)
                                                              AND (fra.project_special_rule_id = tcg.project_special_rule_id
                                                                    OR fra.project_special_rule_id IS NULL)
                                                              AND (fra.budget_type_id = tcg.budget_type_id
                                                                    OR fra.budget_type_id IS NULL)
                                                              AND fra.work_zone IN(tcg.g_work_zone, '')
                                                              AND fra.is_prod IN(tcg.g_is_on_prod, '')
                                                              AND COALESCE(fra.day_type, '') IN(tcg.work_status, '')
                                                              AND COALESCE(fra.work_status_desc, '') IN(tcg.work_status, '')
                                                              AND fra.day_number IN(tcg.g_work_day_num, '')
                                                              AND fra.day_of_week IN(DATEPART(Day, tcg.work_start_date), '')
                                                              AND fra.is_deleted = 0
          INNER JOIN Capspay.Fr_Fringe_Rule fr ON fr.fr_fringe_rule_id = fra.fr_fringe_rule_id
                                                  AND fr.is_deleted = 0
          INNER JOIN Capspay.Fr_Fringe_Line fl ON fr.fr_fringe_rule_id = fl.fr_fringe_rule_id
                                                  AND fl.is_deleted = 0
          INNER JOIN Capspay.Fr_Fringe_Line_Detail frd ON fl.fr_fringe_line_id = frd.fr_fringe_line_id
                                                          AND (((frd.multiplier_code != 'STNGHWG')
                                                                AND (frd.multiplier_code != 'STSCHWG'))
                                                                OR ((tcg.multiplier = 100)
                                                                    AND (tcg.pay_type_code != 'DAY6')
                                                                    AND (tcg.pay_type_code != 'DAY7')
                                                                    AND (tcg.pay_type_code != 'NP')
                                                                    AND (tcg.[description] != 'MEAL PENALTY')))
                                                          AND frd.is_deleted = 0
          INNER JOIN Capspay.Fr_Fringe_Type ft ON fl.fr_fringe_type_id = ft.fr_fringe_type_id
                                                  AND (((@P_Pass = 1)
                                                        AND (COALESCE(fl.is_pay_to_employee, 0) = 1))
                                                        OR (((@P_Pass = 2)
                                                             AND (COALESCE(fl.is_pay_to_employee, 0) = 0))
                                                            AND ((COALESCE(fl.is_bill_to_client, 0) = 1)
                                                                  OR ((COALESCE(fl.is_bill_to_client, 0) = 0)
                                                                      AND (@P_Accrual = 1)))))
                                                  AND ft.is_deleted = 0
          WHERE      ((@P_Pass = 1)
                       OR ((tcg.is_holiday = 1)
                           AND (fl.is_incl_holiday = 1))
                       OR ((tcg.is_vacation = 1)
                           AND (fl.is_incl_vacation = 1))
                       OR ((tcg.is_holiday = 0)
                           AND (tcg.is_vacation = 0)
                           AND (fl.is_incl_gross = 1)))
                     AND frd.amount != 0
                     AND frd.fr_fringe_line_detail_id = (SELECT TOP(1) uc.fr_fringe_line_detail_id
                                                         FROM   Capspay.Fr_Fringe_Line_Detail uc
                                                         WHERE  uc.fr_fringe_line_id = fl.fr_fringe_line_id
                                                                AND uc.is_deleted = 0
                                                                AND uc.effective_date <= tcg.work_start_date
                                                         ORDER  BY
                                                          uc.effective_date DESC)

          --Client Fringe Mapping for pay type codes FR-HOL FR-VAC
          SELECT DISTINCT
                 Frm.tk1_val,
                 Frm.tk2_val,
                 Frm.tk3_val,
                 Frm.tk4_val,
                 Frm.tk5_val,
                 Frm.tk6_val,
                 Frm.tk7_val,
                 Frm.tk8_val,
                 Frm.tk9_val,
                 Frm.tk10_val,
                 CONVERT(INT, REPLACE(Frm.tk1_from, '-', '')) AS Tk1_from,
                 CONVERT(INT, REPLACE(Frm.tk1_to, '-', '')) AS Tk1_to,
                 CONVERT(INT, REPLACE(Frm.tk2_from, '-', '')) AS Tk2_from,
                 CONVERT(INT, REPLACE(Frm.tk2_to, '-', '')) AS Tk2_to,
                 CONVERT(INT, REPLACE(Frm.tk3_from, '-', '')) AS Tk3_from,
                 CONVERT(INT, REPLACE(Frm.tk3_to, '-', '')) AS Tk3_to,
                 CONVERT(INT, REPLACE(Frm.tk4_from, '-', '')) AS Tk4_from,
                 CONVERT(INT, REPLACE(Frm.tk4_to, '-', '')) AS Tk4_to,
                 CONVERT(INT, REPLACE(Frm.tk5_from, '-', '')) AS Tk5_from,
                 CONVERT(INT, REPLACE(Frm.tk5_to, '-', '')) AS Tk5_to,
                 CONVERT(INT, REPLACE(Frm.tk6_from, '-', '')) AS Tk6_from,
                 CONVERT(INT, REPLACE(Frm.tk6_to, '-', '')) AS Tk6_to,
                 CONVERT(INT, REPLACE(Frm.tk7_from, '-', '')) AS Tk7_from,
                 CONVERT(INT, REPLACE(Frm.tk7_to, '-', '')) AS Tk7_to,
                 CONVERT(INT, REPLACE(Frm.tk8_from, '-', '')) AS Tk8_from,
                 CONVERT(INT, REPLACE(Frm.tk8_to, '-', '')) AS Tk8_to,
                 CONVERT(INT, REPLACE(Frm.tk9_from, '-', '')) AS Tk9_from,
                 CONVERT(INT, REPLACE(Frm.tk9_to, '-', '')) AS Tk9_to,
                 CONVERT(INT, REPLACE(Frm.tk10_from, '-', '')) AS Tk10_from,
                 CONVERT(INT, REPLACE(Frm.tk10_to, '-', '')) AS Tk10_to,
                 Frl.pay_type_code
          INTO   #tmp_client_fringe_mapping
          FROM   Capspay.Fr_Fringe_Line Frl
          JOIN   Capspay.Fr_Fringe_Mapping Frm ON Frm.fr_fringe_rule_id = Frl.fr_fringe_rule_id
                                                  AND Frm.fr_fringe_type_id = Frl.fr_fringe_type_id
                                                  AND Frm.is_deleted = 0
          WHERE  Frm.client_id = @V_Client_Id

        UPDATE #tmp_fringe_results
        SET    tk1value = frm.tk1_val
        FROM   #tmp_fringe_results t
               INNER JOIN #tmp_client_fringe_mapping frm ON frm.pay_type_code = t.fringepaytypecode
        WHERE  t.tk1value BETWEEN frm.tk1_from AND frm.tk1_to

        UPDATE #tmp_fringe_results
        SET    tk2value = frm.tk2_val
        FROM   #tmp_fringe_results t
               INNER JOIN #tmp_client_fringe_mapping frm ON frm.pay_type_code = t.fringepaytypecode
        WHERE  t.tk2value BETWEEN frm.tk2_from AND frm.tk2_to

        UPDATE #tmp_fringe_results
        SET    tk3value = frm.tk3_val
        FROM   #tmp_fringe_results t
               INNER JOIN #tmp_client_fringe_mapping frm ON frm.pay_type_code = t.fringepaytypecode
        WHERE  t.tk3value BETWEEN frm.tk3_from AND frm.tk3_to

        UPDATE #tmp_fringe_results
        SET    tk4value = frm.tk4_val
        FROM   #tmp_fringe_results t
               INNER JOIN #tmp_client_fringe_mapping frm ON frm.pay_type_code = t.fringepaytypecode
        WHERE  t.tk4value BETWEEN frm.tk4_from AND frm.tk4_to

        UPDATE #tmp_fringe_results
        SET    tk5value = frm.tk5_val
        FROM   #tmp_fringe_results t
               INNER JOIN #tmp_client_fringe_mapping frm ON frm.pay_type_code = t.fringepaytypecode
        WHERE  t.tk5value BETWEEN frm.tk5_from AND frm.tk5_to

        UPDATE #tmp_fringe_results
        SET    tk6value = frm.tk6_val
        FROM   #tmp_fringe_results t
               INNER JOIN #tmp_client_fringe_mapping frm ON frm.pay_type_code = t.fringepaytypecode
        WHERE  t.tk6value BETWEEN frm.tk6_from AND frm.tk6_to

        UPDATE #tmp_fringe_results
        SET    tk7value = frm.tk7_val
        FROM   #tmp_fringe_results t
               INNER JOIN #tmp_client_fringe_mapping frm ON frm.pay_type_code = t.fringepaytypecode
        WHERE  t.tk7value BETWEEN frm.tk7_from AND frm.tk7_to

        UPDATE #tmp_fringe_results
        SET    tk8value = frm.tk8_val
        FROM   #tmp_fringe_results t
               INNER JOIN #tmp_client_fringe_mapping frm ON frm.pay_type_code = t.fringepaytypecode
        WHERE  t.tk8value BETWEEN frm.tk8_from AND frm.tk8_to

        UPDATE #tmp_fringe_results
        SET    tk9value = frm.tk9_val
        FROM   #tmp_fringe_results t
               INNER JOIN #tmp_client_fringe_mapping frm ON frm.pay_type_code = t.fringepaytypecode
        WHERE  t.tk9value BETWEEN frm.tk9_from AND frm.tk9_to

        UPDATE #tmp_fringe_results
        SET    tk10value = frm.tk10_val
        FROM   #tmp_fringe_results t
               INNER JOIN #tmp_client_fringe_mapping frm ON frm.pay_type_code = t.fringepaytypecode
        WHERE  t.tk10value BETWEEN frm.tk10_from AND frm.tk10_to

          SELECT *
          FROM   #tmp_fringe_results
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

Go 
