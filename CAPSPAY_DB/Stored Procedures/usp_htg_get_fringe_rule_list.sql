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

          IF OBJECT_ID('tempdb..#tmp_fr_fringe_rule_assignment_id') IS NOT NULL
            DROP TABLE #tmp_fr_fringe_rule_assignment_id

          IF OBJECT_ID('tempdb..#tmp_fringe_results') IS NOT NULL
            DROP TABLE #tmp_fringe_results

          IF OBJECT_ID('tempdb..#tmp_client_fringe_mapping') IS NOT NULL
            DROP TABLE #tmp_client_fringe_mapping

          SELECT *
          INTO   #tmp_gross_lines
          FROM   Capspay.Vw_Gross_Lines
          WHERE  timecard_header_id = @P_Timecard_Header_Id
		  
		  UPDATE #tmp_gross_lines
		  SET timecard_day_id = (SELECT MAX(timecard_day_id) FROM #tmp_gross_lines)
		  WHERE timecard_day_id IS NULL

          -- Ticket 2062 - Update Scale Rates if any change since TCG row created
          IF OBJECT_ID('tempdb..#tmp_tcg_scale_cards') IS NOT NULL
            DROP TABLE #tmp_tcg_scale_cards

          SELECT     Tcg.timecard_gross_id,
                     Scale_rate.benefit_hourly_scale_rate,
                     Scale_rate.hourly_scale_rate
          INTO       #tmp_tcg_scale_cards
          FROM       Capspay.Tc_Timecard_Gross tcg
          INNER JOIN Capspay.Tc_Timecard_Day tcd ON Tcd.timecard_header_id = Tcg.timecard_header_id
                                                    AND Tcd.is_deleted = 0
          INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON Tcg.schedule_occupation_id = Sched_occ.schedule_occupation_id
                                                                 AND Sched_occ.is_deleted = 0
          INNER JOIN Capspay.Hg_Scale_Rate scale_rate ON Sched_occ.schedule_occupation_id = Scale_rate.schedule_occupation_id
                                                         AND Scale_rate.is_deleted = 0
          WHERE      Tcg.timecard_header_id = @P_Timecard_Header_Id
                     AND Tcg.is_deleted = 0
                     AND Scale_rate.scale_rate_id = (SELECT TOP(1) T2.scale_rate_id
                                                     FROM   Capspay.Hg_Scale_Rate t2
                                                     WHERE  T2.schedule_occupation_id = Scale_rate.schedule_occupation_id
                                                            AND T2.is_deleted = 0
                                                            AND T2.effective_date <= isnull(Tcg.work_start_date, Tcd.g_date)
                                                     ORDER  BY
                                                      T2.effective_date DESC,
                                                      T2.updated_on DESC,
                                                      T2.scale_rate_id DESC)
                     AND (Tcg.hourly_scale_rate != Scale_rate.hourly_scale_rate
                           OR Tcg.benefit_hourly_scale_rate != Scale_rate.benefit_hourly_scale_rate)

          CREATE INDEX Tmp_tcg_scale_cards
            ON #tmp_tcg_scale_cards (timecard_gross_id)

          --
          UPDATE Capspay.Tc_Timecard_Gross
          SET    benefit_hourly_scale_rate = isnull(Tcgsc.benefit_hourly_scale_rate, 0),
                 hourly_scale_rate = isnull(Tcgsc.hourly_scale_rate, 0)
          FROM   Capspay.Tc_Timecard_Gross tcg,
                 #tmp_tcg_scale_cards tcgsc
          WHERE  Tcg.timecard_gross_id = Tcgsc.timecard_gross_id

          --
          IF OBJECT_ID('tempdb..#tmp_tcg_np') IS NOT NULL
            DROP TABLE #tmp_tcg_np

          SELECT Tcg.timecard_header_id,
                 Tcg.timecard_day_id,
                 SUM(Tcg.pay_amount) AS Np_amount
          INTO   #tmp_tcg_np
          FROM   #tmp_gross_lines tcg
          WHERE  Tcg.timecard_header_id = @P_Timecard_Header_Id
                 AND Tcg.pay_type_code = 'NP'
                 AND Tcg.is_deleted = 0
          GROUP  BY
            Tcg.timecard_header_id,
            Tcg.timecard_day_id

          CREATE INDEX Tmp_tcg_np
            ON #tmp_tcg_np (timecard_header_id)

          CREATE INDEX Tmp_tcg_np2
            ON #tmp_tcg_np (timecard_day_id)

          IF OBJECT_ID('tempdb..#tmp_tcg_cards') IS NOT NULL
            DROP TABLE #tmp_tcg_cards

          SELECT          Tcg.timecard_gross_id,
                          isnull(Tcg.contract_id, Tch.contract_id) AS Contract_id,
                          Un_cont.union_contract_id,
                          Sched_occ.schedule_id,
                          Proj_cat.project_category_id,
                          Proj_cat.project_category,
                          Proj_spr.project_special_rule_id,
                          Proj_spr.project_special_rule,
                          Proj_budget_type.budget_type_id,
                          Proj_budget_type.budget_type,
                          CONVERT(VARCHAR, NULL) AS G_work_zone,
                          NULL AS G_is_on_prod,
                          CONVERT(VARCHAR, NULL) AS Work_status,
                          CONVERT(VARCHAR, NULL) AS Work_status_desc,
                          COALESCE(Tch.guarantee_days, 0) AS Guaranteedays,
                          99 AS G_work_day_num,
                          Tcg.work_start_date,
                          Cl.client_id,
                          Cl_type.client_type,
                          Pb.batch_id,
                          Cl_emp.employee_id,
                          Cl_emp.ssn,
                          isnull(Tcg.project_employee_id, Tch.project_employee_id) AS Project_employee_id,
                          Tch.timecard_header_id,
                          Tc_type.timecard_type,
                          COALESCE(Tch.is_allow_partial_work_week, 0) AS Is_allow_partial_work_week,
                          Tch.start_of_week,
                          Tch.is_calc_error AS Is_calc_error,
                          COALESCE(Prev_tc_type.timecard_type, Tc_type.timecard_type) AS Prev_timecard_type,
                          Tch.update_count AS Tchupdatecount,
                          Tcg.timecard_day_id,
                          Tcg.work_start_date AS Dateworkstartdate,
                          CONVERT(VARCHAR, Tcg.work_start_date, 100) AS Shortworkstartdate,
                          Tcg.schedule_occupation_id,
                          Tcg.pay_type_code,
                          Tcg.multiplier,
                          Tch.rate_units AS Rateunits,
                          Tcg.pay_rate AS Pay_rate,
                          Tcg.hourly_pay_rate AS Hourly_pay_rate,
                          Tcg.hourly_ot_rate AS Hourly_ot_rate,
                          CASE
                            WHEN COALESCE(Tcg.benefit_hourly_scale_rate, 0.00) > 0 THEN
                              COALESCE(Tcg.benefit_hourly_scale_rate, 0.00)
                            ELSE
                              Tcg.hourly_scale_rate
                          END AS Hourlyscalerate,
                          CASE
                            WHEN Tcg.pay_type_code = 'NP' THEN
                              0
                            ELSE
                              Tcg.pay_units
                          END AS Payunits,
                          CASE
                            WHEN Tcg.pay_type_code = 'NP' THEN
                              0
                            ELSE
                              Tcg.pension_hours
                          END AS Pensionhours,
                          0 AS Guaranteehours,
                          isnull(Tc_gross.actual_work_hours, 0) AS Actualworkhours,
                          CASE
                            WHEN Tcg.is_fringeable = 1 THEN
                              Tcg.pay_amount
                            ELSE
                              0.00
                          END AS Fringeableamount,
                          CASE
                            WHEN Tcg.is_fringeable = 0 THEN
                              Tcg.pay_amount
                            ELSE
                              0.00
                          END AS Nonfringeableamount,
                          COALESCE(Np.np_amount, 0) AS Npamount,
                          Tcg.work_end_date,
                          Pt.[description],
                          Tcg.is_holiday,
                          Tcg.is_vacation,
                          Sched_occ.[description] AS Jobtitle,
                          Pt.scale Scalemultiplier,
                          Tcg.work_state AS Workstate,
                          Un.union_local_id AS Unionlocalid,
                          Un.union_id AS Unionid,
                          Tcg.project_location_id AS Projectlocationid,
                          Tcg.location_id AS Locationid,
                          Tcg.geocode AS Geocode,
                          Tcg.occupation_id AS Occupationid,
                          Tcg.tk1_val AS Tk1value,
                          Tcg.tk2_val AS Tk2value,
                          Tcg.tk3_val AS Tk3value,
                          Tcg.tk4_val AS Tk4value,
                          Tcg.tk5_val AS Tk5value,
                          Tcg.tk6_val AS Tk6value,
                          Tcg.tk7_val AS Tk7value,
                          Tcg.tk8_val AS Tk8value,
                          Tcg.tk9_val AS Tk9value,
                          Tcg.tk10_val AS Tk10value
          INTO            #tmp_tcg_cards
          FROM            #tmp_gross_lines tcg
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                            AND Tch.is_deleted = 0
          INNER JOIN      Capspay.Pr_Pay_Type pt ON Tcg.pay_type_id = Pt.pay_type_id
                                                    AND Pt.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON Tch.batch_id = Pb.batch_id
                                                 AND Pb.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON Pb.project_id = Proj.project_id
                                                     AND Proj.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client cl ON Proj.client_id = Cl.client_id
                                                  AND Cl.is_deleted = 0
          INNER JOIN      Capspay.Em_Project_Employee proj_emp ON Tch.project_employee_id = Proj_emp.project_employee_id
                                                                  AND Proj_emp.is_deleted = 0
          INNER JOIN      Capspay.Em_Employee cl_emp ON Proj_emp.employee_id = Cl_emp.employee_id
                                                        AND Cl_emp.is_deleted = 0
          INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON Tcg.schedule_occupation_id = Sched_occ.schedule_occupation_id
                                                                      AND Sched_occ.is_deleted = 0
          INNER JOIN      Capspay.Hg_Contract cont ON isnull(Tcg.contract_id, Tch.contract_id) = Cont.contract_id
                                                      AND Cont.is_deleted = 0
          LEFT OUTER JOIN Capspay.Ax_Union_Local un ON isnull(Tcg.union_local_id, Tch.union_local_id) = Un.union_local_id
          LEFT OUTER JOIN Capspay.Hg_Union_Contract un_cont ON isnull(Tcg.contract_id, Tch.contract_id) = Un_cont.contract_id
                                                               AND isnull(Tcg.union_local_id, Tch.union_local_id) = Un_cont.union_local_id
          LEFT OUTER JOIN #tmp_tcg_np np ON Np.timecard_day_id = Tcg.timecard_day_id
          LEFT OUTER JOIN Capspay.Cl_Project_Category proj_cat ON Proj_cat.project_category_id = Proj.project_category_id
                                                                  AND Proj_cat.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Project_Special_Rule proj_spr ON Proj_spr.project_special_rule_id = Proj.project_special_rule_id
                                                                      AND Proj_spr.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Budget_Type proj_budget_type ON Proj_budget_type.budget_type_id = Proj.budget_type_id
                                                                     AND Proj_budget_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Client_Type cl_type ON Cl_type.client_type_id = Cl.client_type_id
                                                            AND Cl_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Type tc_type ON Tc_type.timecard_type_id = Tch.timecard_type_id
                                                              AND Tc_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Type prev_tc_type ON Prev_tc_type.timecard_type_id = Tch.prev_timecard_type_id
                                                                   AND Prev_tc_type.is_deleted = 0
          LEFT JOIN       Capspay.Tc_Timecard_Gross tc_gross ON Tc_gross.timecard_gross_id = Tcg.timecard_gross_id
                                                                AND Tc_gross.is_deleted = 0
          WHERE           Tcg.timecard_header_id = @P_Timecard_Header_Id
                          AND Tcg.is_deleted = 0
          ORDER           BY
            Tcg.work_start_date,
            COALESCE(Tcg.timecard_day_id, 999999999)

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
                 MAX(COALESCE(timecard_day_id, -1)) AS Timecard_day_id
          INTO   #tmp_tcg_max_day
          FROM   #tmp_tcg_cards
          GROUP  BY
            timecard_header_id

          CREATE INDEX Tmp_tcg_max_day
            ON #tmp_tcg_max_day (timecard_header_id)

          UPDATE #tmp_tcg_cards
          SET    timecard_day_id = Tcd.timecard_day_id,
                 g_work_zone = Tcd.g_work_zone,
                 g_is_on_prod = Tcd.g_is_on_prod,
                 work_status = Tcd.work_status,
                 work_status_desc = Tcd.work_status,
                 g_work_day_num = isnull(Tcd.g_work_day_num, T1.g_work_day_num),
                 guaranteehours = Tcd.g_guarantee_hours
          FROM   #tmp_tcg_cards t1
                 INNER JOIN Capspay.Tc_Timecard_Day tcd ON Tcd.timecard_day_id = T1.timecard_day_id

          UPDATE #tmp_tcg_cards
          SET    g_work_zone = Tcg.work_zone,
                 work_status = Tcg.work_status,
                 work_status_desc = Tcg.work_status,
                 g_work_day_num = isnull(Tcg.work_day_num, T1.g_work_day_num)
          FROM   #tmp_tcg_cards t1
                 INNER JOIN Capspay.Tc_Timecard_Gross tcg ON Tcg.timecard_gross_id = T1.timecard_gross_id
          WHERE  T1.timecard_day_id IS NULL

          --Deriving fr_fringe_rule_assignment_id when fringe_rule_id has more than one assignment
          SELECT fr_fringe_rule_assignment_id,
                 fr_fringe_rule_id,
                 timecard_gross_id
          INTO   #tmp_fr_fringe_rule_assignment_id
          FROM   (SELECT fr_fringe_rule_assignment_id,
                         fr_fringe_rule_id,
                         timecard_gross_id,
                         is_match_contract_id
                         + is_match_union_contract_id
                         + is_match_schedule_id
                         + is_match_schedule_occupation_id
                         + is_match_project_category_id
                         + is_match_project_special_rule_id
                         + is_match_budget_type_id
                         + is_match_work_zone + is_match_is_prod
                         + is_match_day_type
                         + is_match_work_status_desc
                         + is_match_day_number + is_match_day_of_week AS Match
                  FROM   (SELECT     Fra.fr_fringe_rule_assignment_id,
                                     Fra.fr_fringe_rule_id,
                                     Tcg.timecard_gross_id,
                                     iif(Tcg.contract_id = Fra.contract_id, 1, 0) AS Is_match_contract_id,
                                     iif(Fra.union_contract_id = Tcg.union_contract_id, 1, 0) AS Is_match_union_contract_id,
                                     iif(Fra.schedule_id = Tcg.schedule_id, 1, 0) Is_match_schedule_id,
                                     iif(Fra.schedule_occupation_id = Tcg.schedule_occupation_id, 1, 0) AS Is_match_schedule_occupation_id,
                                     iif(Fra.project_category_id = Tcg.project_category_id, 1, 0) AS Is_match_project_category_id,
                                     iif(Fra.project_special_rule_id = Tcg.project_special_rule_id, 1, 0) AS Is_match_project_special_rule_id,
                                     iif(Fra.budget_type_id = Tcg.budget_type_id, 1, 0) AS Is_match_budget_type_id,
                                     iif(Fra.work_zone IN(Tcg.g_work_zone, ''), 1, 0) AS Is_match_work_zone,
                                     iif(Fra.is_prod IN(Tcg.g_is_on_prod, ''), 1, 0) AS Is_match_is_prod,
                                     iif(COALESCE(Fra.day_type, '') IN(Tcg.work_status, ''), 1, 0) AS Is_match_day_type,
                                     iif(COALESCE(Fra.work_status_desc, '') IN(Tcg.work_status, ''), 1, 0) AS Is_match_work_status_desc,
                                     iif(Fra.day_number IN(Tcg.g_work_day_num, ''), 1, 0) AS Is_match_day_number,
                                     iif(Fra.day_of_week IN(DATEPART(Day, Tcg.work_start_date), ''), 1, 0) AS Is_match_day_of_week
                          FROM       #tmp_tcg_cards Tcg
                          INNER JOIN Capspay.Fr_Fringe_Rule_Assignment Fra ON Tcg.contract_id = Fra.contract_id
                                                                              AND (Fra.union_contract_id = Tcg.union_contract_id
                                                                                    OR Fra.union_contract_id IS NULL)
                                                                              AND (Fra.schedule_id = Tcg.schedule_id
                                                                                    OR Fra.schedule_id IS NULL)
                                                                              AND (Fra.schedule_occupation_id = Tcg.schedule_occupation_id
                                                                                    OR Fra.schedule_occupation_id IS NULL)
                                                                              AND (Fra.project_category_id = Tcg.project_category_id
                                                                                    OR Fra.project_category_id IS NULL)
                                                                              AND (Fra.project_special_rule_id = Tcg.project_special_rule_id
                                                                                    OR Fra.project_special_rule_id IS NULL)
                                                                              AND (Fra.budget_type_id = Tcg.budget_type_id
                                                                                    OR Fra.budget_type_id IS NULL)
                                                                              AND Fra.work_zone IN(Tcg.g_work_zone, '')
                                                                              AND Fra.is_prod IN(Tcg.g_is_on_prod, '')
                                                                              AND COALESCE(Fra.day_type, '') IN(Tcg.work_status, '')
                                                                              AND COALESCE(Fra.work_status_desc, '') IN(Tcg.work_status, '')
                                                                              AND Fra.day_number IN(Tcg.g_work_day_num, '')
                                                                              AND Fra.day_of_week IN(DATEPART(Day, Tcg.work_start_date), '')
                                                                              AND Fra.is_deleted = 0) AS A) AS B
          ORDER BY B.Match DESC Offset 0 Rows FETCH Next 1 Row Only

          SELECT     Tcg.contract_id AS Contractid,
                     Tcg.union_contract_id AS Unioncontractid,
                     Tcg.schedule_id AS Scheduleid,
                     Tcg.project_category AS Projectcategory,
                     Tcg.project_special_rule AS Projectspecialrule,
                     Tcg.budget_type AS Budgettype,
                     Tcg.g_work_zone AS Workzone,
                     Tcg.workstate AS Workstate,
                     Tcg.g_is_on_prod AS Isonprod,
                     Tcg.work_status AS Workstatus,
                     Tcg.work_status_desc AS Workstatusdescription,
                     Tcg.guaranteedays AS Guaranteedays,
                     Tcg.g_work_day_num AS Workdaynumber,
                     Tcg.work_start_date AS Workstartdate,
                     Tcg.client_id AS Clientid,
                     Tcg.client_type AS Clienttype,
                     Tcg.batch_id AS Batchid,
                     Tcg.employee_id AS Employeeid,
                     Tcg.ssn AS Ssn,
                     Tcg.project_employee_id AS Projectemployeeid,
                     Tcg.timecard_header_id AS Timecardheaderid,
                     Tcg.timecard_type AS Timecardtype,
                     Tcg.is_allow_partial_work_week AS Isallowpartialworkweek,
                     Tcg.start_of_week,
                     Tcg.is_calc_error AS Calculationerror,
                     Tcg.prev_timecard_type AS Previoustimecardtype,
                     Tcg.tchupdatecount AS Timecardheaderupdatecount,
                     Tcg.timecard_day_id AS Timecarddayid,
                     Tcg.dateworkstartdate AS Dateworkstartdate,
                     Tcg.shortworkstartdate AS Shortworkstartdate,
                     Tcg.schedule_occupation_id AS Scheduleoccupationid,
                     Tcg.pay_type_code AS Paytypecode,
                     (SELECT     TOP 1 Frd.amount
                      FROM       #tmp_tcg_cards itcg
                      INNER JOIN Capspay.Fr_Fringe_Rule_Assignment fra ON Itcg.contract_id = Fra.contract_id
                                                                          AND (Fra.union_contract_id = Itcg.union_contract_id
                                                                                OR Fra.union_contract_id IS NULL)
                                                                          AND (Fra.schedule_id = Itcg.schedule_id
                                                                                OR Fra.schedule_id IS NULL)
                                                                          AND (Fra.schedule_occupation_id = Itcg.schedule_occupation_id
                                                                                OR Fra.schedule_occupation_id IS NULL)
                                                                          AND (Fra.project_category_id = Itcg.project_category_id
                                                                                OR COALESCE(Fra.project_category_id, '') = '')
                                                                          AND (Fra.project_special_rule_id = Itcg.project_special_rule_id
                                                                                OR Fra.project_special_rule_id IS NULL)
                                                                          AND (Fra.budget_type_id = Itcg.budget_type_id
                                                                                OR Fra.budget_type_id IS NULL)
                                                                          AND Fra.work_zone IN(Itcg.g_work_zone, '')
                                                                          AND Fra.is_prod IN(Itcg.g_is_on_prod, '')
                                                                          AND COALESCE(Fra.day_type, '') IN(Itcg.work_status, '')
                                                                          AND COALESCE(Fra.work_status_desc, '') IN(Itcg.work_status, '')
                                                                          AND Fra.day_number IN(Itcg.g_work_day_num, '')
                                                                          AND Fra.day_of_week IN(DATEPART(Day, Itcg.work_start_date), '')
                                                                          AND Fra.is_deleted = 0
                      INNER JOIN Capspay.Fr_Fringe_Rule fr ON Fr.fr_fringe_rule_id = Fra.fr_fringe_rule_id
                                                              AND Fr.is_deleted = 0
                      INNER JOIN Capspay.Fr_Fringe_Line fl ON Fr.fr_fringe_rule_id = Fl.fr_fringe_rule_id
                                                              AND Fl.is_deleted = 0
                      INNER JOIN Capspay.Fr_Fringe_Line_Detail frd ON Fl.fr_fringe_line_id = Frd.fr_fringe_line_id
                                                                      AND Frd.is_deleted = 0
                                                                      AND (Frd.[expiry_date] IS NULL
                                                                            OR Frd.[expiry_date] <= GETDATE())
                      WHERE      Fl.pay_type_code = Itcg.pay_type_code
                                 AND Tcg.timecard_gross_id = Itcg.timecard_gross_id
                      ORDER      BY
                       Frd.[expiry_date] DESC) AS Paytypefringeamount,
                     Tcg.multiplier AS Multiplier,
                     Tcg.rateunits AS Rateunits,
                     Tcg.pay_rate AS Payrate,
                     Tcg.hourly_pay_rate AS Hourlypayrate,
                     Tcg.hourly_ot_rate AS Hourlyotrate,
                     Tcg.hourlyscalerate AS Hourlyscalerate,
                     Tcg.payunits AS Payunits,
                     Tcg.pensionhours,
                     Tcg.guaranteehours AS Guaranteehours,
                     Tcg.actualworkhours AS Actualworkhours,
                     Tcg.fringeableamount AS Fringeableamount,
                     Tcg.nonfringeableamount AS Nonfringeableamount,
                     COALESCE(Fl.is_include_np, 0) AS Includenp,
                     CASE
                       WHEN COALESCE(Fl.is_include_np, 0) = 1 THEN
                         COALESCE(Tcg.npamount, 0)
                       ELSE
                         0.00
                     END AS Npamount,
                     Tcg.work_end_date AS Workenddate,
                     Tcg.[description] AS Description,
                     Tcg.is_holiday AS Isholiday,
                     Tcg.is_vacation AS Isvacation,
                     --select tcg.*,
                     Fra.fr_fringe_rule_assignment_id AS Fringeruleassignmentid,
                     Fr.fr_fringe_rule_id AS Fringeruleid,
                     Fl.fr_fringe_line_id AS Fringelineid,
                     Fr.fringe_code AS Fringecode,
                     CASE
                       WHEN Ft.fringe_sub_type > ' ' THEN
                         Ft.fringe_type + '-' + Ft.fringe_sub_type
                       ELSE
                         Ft.fringe_type
                     END AS Fringetype,
                     CASE
                       WHEN Ft.fringe_sub_type > ' ' THEN
                         CASE
                           WHEN Fl.is_pay_to_employee = 1 THEN
                             CONVERT(VARCHAR, Tcg.work_start_date, 100)
                             + ' ' + Fr.fringe_code + ' - ' + Ft.fringe_type
                             + ' - ' + Ft.fringe_sub_type + ' (Employee) - '
                             + Frd.multiplier_code
                           ELSE
                             CONVERT(VARCHAR, Tcg.work_start_date, 100)
                             + ' ' + Fr.fringe_code + ' - ' + Ft.fringe_type
                             + ' - ' + Ft.fringe_sub_type + ' (Employer) - '
                             + Frd.multiplier_code
                         END
                       ELSE
                         CASE
                           WHEN Fl.is_pay_to_employee = 1 THEN
                             CONVERT(VARCHAR, Tcg.work_start_date, 100)
                             + ' ' + Fr.fringe_code + ' - ' + Ft.fringe_type
                             + ' (Employee) - ' + Frd.multiplier_code
                           ELSE
                             CONVERT(VARCHAR, Tcg.work_start_date, 100)
                             + ' ' + Fr.fringe_code + ' - ' + Ft.fringe_type
                             + ' (Employer) - ' + Frd.multiplier_code
                         END
                     END AS Fringedaydescription,
                     Fl.pay_type_code AS Fringepaytypecode,
                     Frd.multiplier_code AS Multipliercode,
                     Frd.effective_date AS Fringeeffectivedate,
                     Frd.amount AS Multiplieramount,
                     Fl.is_pay_to_employee AS Paytoemployee,
                     Fl.is_bill_to_client AS Billtoclient,
                     Frd.rounding_code AS Roundingcode,
                     Frd.min_units AS Minimumunits,
                     Frd.max_units AS Maximumunits,
                     Frd.max_units_daily AS Maximumunitsdaily,
                     Frd.cap_daily AS Capdaily,
                     Frd.cap_episode AS Capepisode,
                     Frd.cap_project AS Capproject,
                     Frd.cap_annual AS Capannual,
                     COALESCE(Frd.cap_annual_per_client, 0.00) AS Capannualperclient,
                     CASE
                       WHEN Tcg.work_end_date > COALESCE(Frd.expiry_date, '2099-12-31') THEN
                         1
                       ELSE
                         0
                     END AS Isexpired,
                     CASE
                       WHEN (Frd.multiplier_code IN('DAY', 'WEEK'))
                            AND Tcg.work_end_date != Tcg.work_start_date THEN
                         1
                       ELSE
                         0
                     END AS Ismultidayerror,
                     Tcg.jobtitle,
                     Tcg.scalemultiplier,
                     Tcg.unionlocalid,
                     Tcg.unionid,
                     Tcg.projectlocationid,
                     Tcg.geocode,
                     Tcg.locationid,
                     Tcg.occupationid,
                     Tcg.tk1value,
                     Tcg.tk2value,
                     Tcg.tk3value,
                     Tcg.tk4value,
                     Tcg.tk5value,
                     Tcg.tk6value,
                     Tcg.tk7value,
                     Tcg.tk8value,
                     Tcg.tk9value,
                     Tcg.tk10value,
                     row_number()
                       OVER(
                         ORDER BY Tcg.client_id, Tcg.employee_id, Tcg.ssn, Tcg.batch_id, Tcg.start_of_week, Tcg.timecard_header_id, Tcg.work_start_date, Tcg.work_end_date,
                       COALESCE(Tcg.timecard_day_id,
                       999999999),
                       Fr.fr_fringe_rule_id, Ft.calc_order, Fl.fr_fringe_line_id, Fl.pay_type_code, Tcg.schedule_occupation_id, Tcg.pay_type_code, Tcg.multiplier) AS Rownum
          INTO       #tmp_fringe_results
          FROM       #tmp_tcg_cards tcg
          INNER JOIN Capspay.Fr_Fringe_Rule_Assignment fra ON Tcg.contract_id = Fra.contract_id
                                                              AND (Fra.union_contract_id = Tcg.union_contract_id
                                                                    OR Fra.union_contract_id IS NULL)
                                                              AND (Fra.schedule_id = Tcg.schedule_id
                                                                    OR Fra.schedule_id IS NULL)
                                                              AND (Fra.schedule_occupation_id = Tcg.schedule_occupation_id
                                                                    OR Fra.schedule_occupation_id IS NULL)
                                                              AND (Fra.project_category_id = Tcg.project_category_id
                                                                    OR Fra.project_category_id IS NULL)
                                                              AND (Fra.project_special_rule_id = Tcg.project_special_rule_id
                                                                    OR Fra.project_special_rule_id IS NULL)
                                                              AND (Fra.budget_type_id = Tcg.budget_type_id
                                                                    OR Fra.budget_type_id IS NULL)
                                                              AND Fra.work_zone IN(Tcg.g_work_zone, '')
                                                              AND Fra.is_prod IN(Tcg.g_is_on_prod, '')
                                                              AND COALESCE(Fra.day_type, '') IN(Tcg.work_status, '')
                                                              AND COALESCE(Fra.work_status_desc, '') IN(Tcg.work_status, '')
                                                              AND Fra.day_number IN(Tcg.g_work_day_num, '')
                                                              AND Fra.day_of_week IN(DATEPART(Day, Tcg.work_start_date), '')
                                                              AND Fra.is_deleted = 0
          INNER JOIN #tmp_fr_fringe_rule_assignment_id derived_fra ON (Derived_fra.fr_fringe_rule_assignment_id = Fra.fr_fringe_rule_assignment_id
                                                                        OR (Derived_fra.fr_fringe_rule_assignment_id IS NULL
                                                                            AND (Fra.union_contract_id IS NULL
                                                                                 AND Fra.schedule_id IS NULL
                                                                                 AND Fra.schedule_occupation_id IS NULL
                                                                                 AND Fra.project_category_id IS NULL
                                                                                 AND Fra.project_special_rule_id IS NULL
                                                                                 AND Fra.budget_type_id IS NULL)))
          INNER JOIN Capspay.Fr_Fringe_Rule fr ON Fr.fr_fringe_rule_id = Fra.fr_fringe_rule_id
                                                  AND Fr.is_deleted = 0
          INNER JOIN Capspay.Fr_Fringe_Line fl ON Fr.fr_fringe_rule_id = Fl.fr_fringe_rule_id
                                                  AND Fl.is_deleted = 0
          INNER JOIN Capspay.Fr_Fringe_Line_Detail frd ON Fl.fr_fringe_line_id = Frd.fr_fringe_line_id
                                                          AND (((Frd.multiplier_code != 'STNGHWG')
                                                                AND (Frd.multiplier_code != 'STSCHWG'))
                                                                OR ((Tcg.multiplier = 100)
                                                                    AND (Tcg.pay_type_code != 'DAY6')
                                                                    AND (Tcg.pay_type_code != 'DAY7')
                                                                    AND (Tcg.pay_type_code != 'NP')
                                                                    AND (Tcg.[description] != 'MEAL PENALTY')))
                                                          AND Frd.is_deleted = 0
          INNER JOIN Capspay.Fr_Fringe_Type ft ON Fl.fr_fringe_type_id = Ft.fr_fringe_type_id
                                                  AND (((@P_Pass = 1)
                                                        AND (COALESCE(Fl.is_pay_to_employee, 0) = 1))
                                                        OR (((@P_Pass = 2)
                                                             AND (COALESCE(Fl.is_pay_to_employee, 0) = 0))
                                                            AND ((COALESCE(Fl.is_bill_to_client, 0) = 1)
                                                                  OR ((COALESCE(Fl.is_bill_to_client, 0) = 0)
                                                                      AND (@P_Accrual = 1)))))
                                                  AND Ft.is_deleted = 0
          WHERE      ((@P_Pass = 1)
                       OR ((Tcg.is_holiday = 1)
                           AND (Fl.is_incl_holiday = 1))
                       OR ((Tcg.is_vacation = 1)
                           AND (Fl.is_incl_vacation = 1))
                       OR ((Tcg.is_holiday = 0)
                           AND (Tcg.is_vacation = 0)
                           AND (Fl.is_incl_gross = 1)))
                     AND Frd.amount != 0
                     AND Frd.fr_fringe_line_detail_id = (SELECT TOP(1) Uc.fr_fringe_line_detail_id
                                                         FROM   Capspay.Fr_Fringe_Line_Detail uc
                                                         WHERE  Uc.fr_fringe_line_id = Fl.fr_fringe_line_id
                                                                AND Uc.is_deleted = 0
                                                                AND Uc.effective_date <= Tcg.work_start_date
                                                         ORDER  BY
                                                          Uc.effective_date DESC)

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
                 REPLACE(Frm.tk1_from, '-', '') AS Tk1_from,
                 REPLACE(Frm.tk1_to, '-', '') AS Tk1_to,
                 Frl.pay_type_code
          INTO   #tmp_client_fringe_mapping
          FROM   Capspay.Fr_Fringe_Line Frl
          JOIN   Capspay.Fr_Fringe_Mapping Frm ON Frm.fr_fringe_rule_id = Frl.fr_fringe_rule_id
                                                  AND Frm.fr_fringe_type_id = Frl.fr_fringe_type_id
                                                  AND Frm.is_deleted = 0
          WHERE  Frm.client_id = @V_Client_Id

          UPDATE #tmp_fringe_results
          SET    tk1value = Frm.tk1_val
          FROM   #tmp_fringe_results t
                 INNER JOIN #tmp_client_fringe_mapping frm ON Frm.pay_type_code = T.fringepaytypecode
          WHERE  REPLACE(T.tk1value, '-', '') BETWEEN Frm.tk1_from AND Frm.tk1_to

          SELECT *
          FROM   #tmp_fringe_results
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END 
