SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

DROP PROCEDURE [CapsPay].[usp_htg_get_fringe_rule_list]
GO

CREATE PROCEDURE [CapsPay].[usp_htg_get_fringe_rule_list] @P_Timecard_Header_Id BIGINT,
                                                        @p_Pass             INT, --1 - Is_Pay_to_Employee, 2 - Is_Bill_to_client
                                                        @p_Accrual          INT
AS
    SPROC:

  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      BEGIN TRY
          IF @P_Timecard_Header_Id IS null
              OR @p_Pass = 0
            RETURN;

          -- Ticket 2062 - Update Scale Rates if any change since TCG row created
          IF OBJECT_ID('tempdb..#tmp_tcg_scale_cards') IS NOT NULL
            DROP TABLE #tmp_tcg_scale_cards

          SELECT     tcg.timecard_gross_id,
                     scale_rate.benefit_hourly_scale_rate,
                     scale_rate.hourly_scale_rate
          INTO       #tmp_tcg_scale_cards
          FROM       CapsPay.Tc_Timecard_Gross tcg
		INNER JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.Timecard_Header_Id = tcg.timecard_header_id AND tcd.Is_Deleted=0
          INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ  ON tcg.schedule_occupation_id = sched_occ.schedule_occupation_id
                                                                 AND sched_occ.is_deleted = 0
          INNER JOIN CapsPay.Hg_Scale_Rate scale_rate  ON sched_occ.Schedule_Occupation_Id = scale_rate.Schedule_Occupation_Id
                                                           AND scale_rate.is_deleted = 0
          WHERE      tcg.timecard_header_id = @P_Timecard_Header_Id
                     AND tcg.is_deleted = 0
                     AND scale_rate.Scale_Rate_Id = (SELECT TOP(1) t2.Scale_Rate_Id
                                                FROM   CapsPay.Hg_Scale_Rate t2 
                                                WHERE  t2.Schedule_Occupation_Id = scale_rate.Schedule_Occupation_Id
                                                       AND t2.is_deleted = 0
                                                       AND t2.effective_date <= ISNULL(tcg.work_start_date,tcd.G_Date)
                                                ORDER  BY
                                                 t2.effective_date DESC,
                                                 t2.Updated_On DESC,
                                                 t2.Scale_Rate_Id DESC)
                     AND (tcg.hourly_scale_rate != scale_rate.hourly_scale_rate
                           OR tcg.benefit_hourly_scale_rate != scale_rate.benefit_hourly_scale_rate)

          CREATE INDEX tmp_tcg_scale_cards
            ON #tmp_tcg_scale_cards (timecard_gross_id)

          --
          UPDATE CapsPay.Tc_Timecard_Gross
          SET    benefit_hourly_scale_rate = tcgsc.benefit_hourly_scale_rate,
                 hourly_scale_rate = tcgsc.hourly_scale_rate
          FROM   CapsPay.Tc_Timecard_Gross tcg,
                 #tmp_tcg_scale_cards tcgsc
          WHERE  tcg.timecard_gross_id = tcgsc.timecard_gross_id

          --
          IF OBJECT_ID('tempdb..#tmp_tcg_np') IS NOT NULL
            DROP TABLE #tmp_tcg_np

          SELECT tcg.timecard_header_id,
                 tcg.timecard_day_id,
                 SUM(tcg.G_Gross) AS np_amount
          INTO   #tmp_tcg_np
          FROM   CapsPay.Tc_Timecard_Gross tcg
          WHERE  tcg.timecard_header_id = @P_Timecard_Header_Id
                 AND tcg.Pay_Type_Code = 'NP'
                 AND tcg.is_deleted = 0
          GROUP  BY
            tcg.timecard_header_id,
            tcg.timecard_day_id

          CREATE INDEX tmp_tcg_np
            ON #tmp_tcg_np (timecard_header_id)

          CREATE INDEX tmp_tcg_np2
            ON #tmp_tcg_np (timecard_day_id)

          IF OBJECT_ID('tempdb..#tmp_tcg_cards') IS NOT NULL
            DROP TABLE #tmp_tcg_cards

SELECT          tcg.timecard_gross_id,
                ISNULL(tcg.contract_id,tch.contract_id) AS Contract_id,
                un_cont.Union_Contract_id,
                sched_occ.schedule_id,
			 proj_cat.project_category_id,
                proj_cat.project_category,
			 proj_spr.project_special_rule_id,
                proj_spr.project_special_rule,
			 proj_budget_type.budget_type_id,
                proj_budget_type.budget_type,
                tcd.G_Work_Zone,
                tcd.G_Is_On_Prod,
                tcd.work_status,
                tcd.work_status AS work_status_desc,
                COALESCE(tch.Guarantee_Days, 0) AS guaranteeDays,
                ISNULL(tcg.Work_Day_Num,tcd.G_Work_Day_Num) AS G_Work_Day_Num,
                tcg.Work_Start_Date,
                cl.client_id,
                cl_type.client_type,
                pb.batch_id,
                cl_emp.employee_id,
                cl_emp.ssn,
                ISNULL(tcg.Project_Employee_Id,tch.Project_Employee_Id) AS Project_Employee_Id,
                tch.Timecard_Header_Id,
                tc_type.timecard_type,
                COALESCE(tch.Is_Allow_Partial_Work_Week, 0) AS Is_Allow_Partial_Work_Week,
                tch.Start_Of_Week,
                tch.Is_Calc_Error AS Is_Calc_Error,
                COALESCE(prev_tc_type.timecard_type, tc_type.timecard_type) AS prev_timecard_type,
                tch.update_count AS tchUpdateCount,
                tcd.Timecard_Day_Id,
                tcg.Work_Start_Date AS dateWorkStartDate,
                CONVERT(VARCHAR, tcg.Work_Start_Date, 100) AS shortWorkStartDate,
                tcg.schedule_occupation_id,
                tcg.Pay_Type_Code,
                tcg.G_Mult,
                tch.Rate_Units AS rateUnits,
                ISNULL(tcg.Pay_Rate,tcd.Pay_Rate) AS Pay_Rate,
                ISNULL(tcg.Hourly_Pay_Rate,tcd.Hourly_Pay_Rate) AS Hourly_Pay_Rate,
                ISNULL(tcg.Hourly_Ot_Rate,tcd.Hourly_Ot_Rate) AS Hourly_Ot_Rate,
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
                    tcg.G_Hours
                END AS payUnits,
                CASE
                WHEN tcg.pay_type_code = 'NP' THEN
                    0
                ELSE
                    tcg.G_Pension_Hours
                END AS pensionHours,
                tcd.G_Guarantee_Hours AS guaranteeHours,
                tcg.actual_work_hours AS actualWorkHours,
                CASE
                WHEN tcg.is_pensionable = 1 THEN
                    tcg.G_Gross
                ELSE
                    0.00
                END AS fringeableAmount,
                CASE
                WHEN tcg.is_pensionable = 0 THEN
                    tcg.G_Gross
                ELSE
                    0.00
                END AS nonFringeableAmount,
                COALESCE(np.np_amount, 0) AS npAmount,
                tcg.Work_End_Date,
                pt.[Description],
                tcg.is_holidayable,
                tcg.is_vacationable,
                sched_occ.[Description] AS jobTitle,
                pt.Scale scaleMultiplier,
				tcg.work_state AS workState
INTO            #tmp_tcg_cards
FROM            CapsPay.Tc_Timecard_Gross tcg
INNER JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.Timecard_Day_Id=tcg.timecard_day_id AND tcd.Is_Deleted = 0
INNER JOIN      CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tcg.timecard_header_id
                                        AND tch.is_deleted = 0
INNER JOIN      CapsPay.Pr_Pay_Type pt ON tcg.pay_type_id = pt.pay_type_id
                                    AND pt.is_deleted = 0
INNER JOIN      CapsPay.Pa_Batch pb ON tch.Batch_Id = pb.Batch_Id
                                AND pb.is_deleted = 0
INNER JOIN      CapsPay.Cl_Project proj ON pb.Project_Id = proj.Project_Id
                                    AND proj.is_deleted = 0
INNER JOIN      CapsPay.Cl_Client cl ON proj.Client_Id = cl.Client_Id
                                AND cl.is_deleted = 0
INNER JOIN      CapsPay.Em_Project_Employee proj_emp ON tch.Project_Employee_Id = proj_emp.Project_Employee_Id
                                            AND proj_emp.is_deleted = 0
INNER JOIN      CapsPay.Em_Employee cl_emp ON proj_emp.Employee_Id = cl_emp.Employee_Id
                                    AND cl_emp.is_deleted = 0
INNER JOIN      CapsPay.Hg_Schedule_Occupation sched_occ ON tcg.schedule_occupation_id = sched_occ.schedule_occupation_id
                                            AND sched_occ.is_deleted = 0
INNER JOIN      CapsPay.Hg_Contract cont ON ISNULL(tcg.Contract_Id,tch.Contract_Id) = cont.Contract_Id
                                AND cont.is_deleted = 0
LEFT OUTER JOIN CapsPay.Ax_Union_Local un ON ISNULL(tcg.Union_Local_Id,tch.Union_Local_Id) = un.Union_Local_Id
LEFT OUTER JOIN CapsPay.Hg_Union_Contract un_cont ON ISNULL(tcg.Contract_Id,tch.Contract_Id) = un_cont.Contract_Id
                                        AND ISNULL(tcg.Union_Local_Id,tch.Union_Local_Id) = un_cont.Union_Local_Id
LEFT OUTER JOIN #tmp_tcg_np np ON np.timecard_day_id = tcg.timecard_day_id
LEFT OUTER JOIN CapsPay.Cl_Project_Category proj_cat ON proj_cat.Project_Category_Id=proj.Project_Category_Id AND proj_cat.Is_Deleted=0
LEFT OUTER JOIN CapsPay.Cl_Project_Special_Rule proj_spr ON proj_spr.Project_Special_Rule_Id=proj.Project_Special_Rule_Id AND proj_spr.Is_Deleted=0
LEFT OUTER JOIN CapsPay.Cl_Budget_Type proj_budget_type ON proj_budget_type.Budget_Type_Id=proj.Budget_Type_Id AND proj_budget_type.Is_Deleted=0
LEFT OUTER JOIN CapsPay.Cl_Client_Type cl_type ON cl_type.Client_Type_Id = cl.Client_Type_Id AND cl_type.Is_Deleted=0
LEFT OUTER JOIN CapsPay.Tc_Timecard_Type tc_type ON tc_type.Timecard_Type_Id=tch.Timecard_Type_Id AND tc_type.Is_Deleted = 0
LEFT OUTER JOIN CapsPay.Tc_Timecard_Type prev_tc_type ON prev_tc_type.Timecard_Type_Id=tch.Prev_Timecard_Type_Id AND prev_tc_type.Is_Deleted = 0
WHERE           tcg.timecard_header_id = @P_Timecard_Header_Id
                AND tcg.is_deleted = 0
ORDER           BY
tcg.Work_Start_Date,
COALESCE(tcg.timecard_day_id, 999999999)

          CREATE INDEX tmp_tcg_cards
            ON #tmp_tcg_cards (Contract_id)

          CREATE INDEX tmp_tcg_cards2
            ON #tmp_tcg_cards (Union_Contract_Id)

          CREATE INDEX tmp_tcg_cards3
            ON #tmp_tcg_cards (Schedule_Id)

          CREATE INDEX tmp_tcg_cards4
            ON #tmp_tcg_cards (Timecard_Header_Id)

          CREATE INDEX tmp_tcg_cards5
            ON #tmp_tcg_cards (Timecard_day_Id)

          IF OBJECT_ID('tempdb..#tmp_tcg_max_day') IS NOT NULL
            DROP TABLE #tmp_tcg_max_day

          SELECT Timecard_Header_Id,
                 MAX(COALESCE(timecard_day_id, -1)) AS timecard_day_id
          INTO   #tmp_tcg_max_day
          FROM   #tmp_tcg_cards
          GROUP  BY
            Timecard_Header_Id

          CREATE INDEX tmp_tcg_max_day
            ON #tmp_tcg_max_day (Timecard_Header_Id)

          --
          UPDATE #tmp_tcg_cards
          SET    timecard_day_id = t2.timecard_day_id
          FROM   #tmp_tcg_cards t1,
                 #tmp_tcg_max_day t2
          WHERE  t1.Timecard_Header_Id = t2.Timecard_Header_Id
                 AND t1.timecard_day_id IS NULL
                 AND t2.timecard_day_id != -1

          --
          SELECT     tcg.contract_id AS contractId,
                     tcg.Union_Contract_id AS unionContractId,
                     tcg.schedule_id AS scheduleId,
                     tcg.project_category AS projectCategory,
                     tcg.project_special_rule AS projectSpecialRule,
                     tcg.budget_type AS budgetType,
                     tcg.g_work_zone AS workZone,
					 tcg.workState AS workState,
                     tcg.G_is_on_prod AS isOnProd,
                     tcg.work_status AS workStatus,
                     tcg.work_status_desc AS workStatusDescription,
                     tcg.guaranteeDays AS guaranteeDays,
                     tcg.g_work_day_num AS workDayNumber,
                     tcg.work_start_date AS workStartDate,
                     tcg.Client_Id AS clientId,
                     tcg.client_type AS clientType,
                     tcg.Batch_Id AS batchId,
                     tcg.Employee_Id AS employeeId,
                     tcg.ssn AS ssn,
                     tcg.Project_Employee_Id AS projectEmployeeId,
                     tcg.Timecard_Header_Id AS timecardHeaderId,
                     tcg.timecard_type AS timecardType,
                     tcg.is_allow_partial_work_week AS isAllowPartialWorkWeek,
                     tcg.start_Of_Week,
                     tcg.is_calc_Error AS calculationError,
                     tcg.prev_Timecard_Type AS previousTimecardType,
                     tcg.tchUpdateCount AS timecardHeaderUpdateCount,
                     tcg.Timecard_day_id AS timecardDayId,
                     tcg.work_start_date AS workStartDate,
                     tcg.dateWorkStartDate AS dateWorkStartDate,
                     tcg.shortWorkStartDate AS shortWorkStartDate,
                     tcg.schedule_occupation_id AS scheduleOccupationId,
                     tcg.pay_type_code AS payTypeCode,
                     (SELECT     TOP 1 frd.amount
                      FROM       #tmp_tcg_cards itcg
                      INNER JOIN CapsPay.Fr_Fringe_Rule_Assignment fra ON itcg.Contract_id = fra.Contract_id
                                                                  AND (fra.Union_Contract_Id = itcg.Union_Contract_Id
                                                                        OR fra.Union_Contract_Id IS NULL)
                                                                  AND (fra.Schedule_Id = itcg.Schedule_Id
                                                                        OR fra.Schedule_Id IS NULL)
                                                                  AND (fra.schedule_occupation_id = itcg.schedule_occupation_id
                                                                        OR fra.schedule_occupation_id IS NULL)
                                                                  AND (fra.Project_Category_Id = itcg.Project_Category_Id
                                                                        OR COALESCE(fra.Project_Category_Id, '') = '')
                                                                  AND (fra.Project_Special_Rule_Id = itcg.Project_Special_Rule_Id
                                                                        OR fra.Project_Special_Rule_Id IS NULL)
                                                                  AND (fra.Budget_Type_Id = itcg.Budget_Type_Id
                                                                        OR fra.Budget_Type_Id IS NULL)
                                                                  AND fra.Work_Zone IN(itcg.g_work_zone, '')
                                                                  AND fra.Is_Prod IN(itcg.G_Is_On_Prod, '')
                                                                  AND COALESCE(fra.day_type, '') IN(itcg.work_status, '')
                                                                  AND COALESCE(fra.work_status_desc, '') IN(itcg.work_status, '')
                                                                  AND fra.day_number IN(itcg.G_Work_Day_Num, '')
                                                                  AND fra.day_of_week IN(DATEPART(DAY, itcg.work_start_date), '')
                                                                  AND fra.is_deleted = 0
                      INNER JOIN CapsPay.Fr_Fringe_Rule fr ON fr.Fr_Fringe_Rule_Id = fra.Fr_Fringe_Rule_Id
                                                      AND fr.is_deleted = 0
                      INNER JOIN CapsPay.Fr_Fringe_Line fl ON fr.Fr_Fringe_Rule_Id = fl.Fr_Fringe_Rule_Id
                                                      AND fl.is_deleted = 0
                      INNER JOIN CapsPay.Fr_Fringe_Line_Detail frd ON fl.Fr_Fringe_Line_Id = frd.Fr_Fringe_Line_Id
                                                              AND frd.is_deleted = 0
															  AND ( frd.[expiry_date] IS NULL  OR frd.[expiry_date] <= GETDATE())
															  
                      WHERE      fl.pay_type_code = itcg.pay_Type_Code
                                 AND tcg.timecard_gross_id = itcg.timecard_gross_id
								 ORDER BY frd.[expiry_date]  DESC) AS payTypeFringeAmount,
                     tcg.g_mult AS multiplier,
                     tcg.rateUnits AS rateUnits,
                     tcg.Pay_Rate AS payRate,
                     tcg.Hourly_Pay_Rate AS hourlyPayRate,
                     tcg.hourly_OT_Rate AS hourlyOTRate,
                     tcg.hourlyScaleRate AS hourlyScaleRate,
                     tcg.payUnits AS payUnits,
                     tcg.pensionHours, 
                     tcg.guaranteeHours AS guaranteeHours,
                     tcg.actualWorkHours AS actualWorkHours,
                     tcg.fringeableAmount AS fringeableAmount,
                     tcg.nonFringeableAmount AS nonFringeableAmount,
                     COALESCE(fl.is_include_np, 0) AS includeNP,
                     CASE
                       WHEN COALESCE(fl.is_include_np, 0) = 1 THEN
                         COALESCE(tcg.npAmount, 0)
                       ELSE
                         0.00
                     END AS npAmount,
                     tcg.work_end_date AS workEndDate,
                     tcg.[description] AS description,
                     tcg.is_holidayable AS isHoliday,
                     tcg.is_vacationable AS isVacation,
                     --select tcg.*,
                     COALESCE(tcg.Timecard_day_id, 0) AS timecardDayId,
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
                     --frd.tk1_val AS tk1Val,
                     --frd.tk2_val AS tk2Val,
                     --frd.tk3_val AS tk3Val,
                     --frd.tk4_val AS tk4Val,
                     --frd.tk5_val AS tk5Val,
                     --frd.tk6_val AS tk6Val,
                     --frd.tk7_val AS tk7Val,
                     --frd.tk8_val AS tk8Val,
                     --frd.tk9_val AS tk9Val,
                     --frd.tk10_val AS tk10Val,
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
                     tcg.jobTitle,
                     tcg.scaleMultiplier
          -- 0 isMultiDayError
          FROM       #tmp_tcg_cards tcg
          INNER JOIN CapsPay.Fr_Fringe_Rule_Assignment fra ON tcg.Contract_Id = fra.Contract_Id
                                                      AND (fra.Union_Contract_Id = tcg.Union_Contract_Id
                                                            OR fra.Union_Contract_Id IS NULL)
                                                      AND (fra.Schedule_Id = tcg.Schedule_Id
                                                            OR fra.Schedule_Id IS NULL)
                                                      AND (fra.Schedule_Occupation_Id = tcg.schedule_occupation_id
                                                            OR fra.Schedule_Occupation_Id IS NULL)
                                                      AND (fra.Project_Category_Id = tcg.Project_Category_Id
                                                            OR fra.Project_Category_Id IS NULL)
                                                      AND (fra.Project_Special_Rule_Id = tcg.Project_Special_Rule_Id
                                                            OR fra.Project_Special_Rule_Id IS NULL)
                                                      AND (fra.Budget_Type_Id = tcg.Budget_Type_Id
                                                            OR fra.Budget_Type_Id IS NULL)
                                                      AND fra.Work_Zone IN(tcg.g_work_zone, '')
                                                      AND fra.Is_Prod IN(tcg.G_Is_On_Prod, '')
                                                      AND COALESCE(fra.day_type, '') IN(tcg.work_status, '')
                                                      AND COALESCE(fra.work_status_desc, '') IN(tcg.work_status, '')
                                                      AND fra.Day_Number IN(tcg.G_Work_Day_Num, '')
                                                      AND fra.Day_Of_Week IN(DATEPART(DAY, tcg.work_start_date), '')
                                                      AND fra.is_deleted = 0
          INNER JOIN CapsPay.Fr_Fringe_Rule fr ON fr.Fr_Fringe_Rule_Id = fra.Fr_Fringe_Rule_Id
                                          AND fr.is_deleted = 0
          INNER JOIN CapsPay.Fr_Fringe_Line fl ON fr.Fr_Fringe_Rule_Id = fl.Fr_Fringe_Rule_Id
                                          AND fl.is_deleted = 0
          INNER JOIN CapsPay.Fr_Fringe_Line_Detail frd ON fl.Fr_Fringe_Line_Id = frd.Fr_Fringe_Line_Id
                                                  AND (((frd.Multiplier_Code != 'STNGHWG')
                                                        AND (frd.multiplier_code != 'STSCHWG'))
                                                        OR ((tcg.G_Mult = 100)
                                                            AND (tcg.pay_Type_Code != 'DAY6')
                                                            AND (tcg.pay_Type_Code != 'DAY7')
                                                            AND (tcg.pay_Type_Code != 'NP')
                                                            AND (tcg.[Description] != 'MEAL PENALTY')))
                                                  AND frd.is_deleted = 0
          INNER JOIN CapsPay.Fr_Fringe_Type ft ON fl.Fr_Fringe_Type_Id = ft.Fr_Fringe_Type_Id
                                          AND (((@p_Pass = 1)
                                                AND (COALESCE(fl.Is_Pay_To_Employee, 0) = 1))
                                                OR (((@p_Pass = 2)
                                                     AND (COALESCE(fl.Is_Pay_To_Employee, 0) = 0))
                                                    AND ((COALESCE(fl.Is_Bill_To_Client, 0) = 1)
                                                          OR ((COALESCE(fl.Is_Bill_To_Client, 0) = 0)
                                                              AND (@p_Accrual = 1))))) 
                                          AND ft.is_deleted = 0
          WHERE      ((@p_Pass = 1)
                       OR ((tcg.is_holidayable = 1)
                           AND (fl.Is_Incl_Holiday = 1))
                       OR ((tcg.is_vacationable = 1)
                           AND (fl.Is_Incl_Vacation = 1))
                       OR ((tcg.is_holidayable = 0)
                           AND (tcg.is_vacationable = 0)
                           AND (fl.Is_Incl_Gross = 1)))
                     AND frd.Amount != 0
                     AND frd.Fr_Fringe_Line_Detail_Id = (SELECT TOP(1) uc.Fr_Fringe_Line_Detail_Id
                                                        FROM   CapsPay.Fr_Fringe_Line_Detail uc
                                                        WHERE  uc.fr_fringe_line_id = fl.fr_fringe_line_id
                                                               AND uc.is_deleted = 0
                                                               AND uc.effective_date <= tcg.work_start_date
                                                        ORDER  BY
                                                         uc.effective_date DESC)
          -- New
          ORDER      BY
            tcg.Client_Id,
            tcg.Employee_Id,
            tcg.ssn,
            tcg.Batch_Id,
            tcg.start_of_week,
            tcg.Timecard_Header_Id,
            tcg.work_start_date,
            tcg.work_end_date,
            COALESCE(tcg.Timecard_day_id, 999999999),
            fr.Fr_Fringe_Rule_Id,
            ft.Calc_Order,
            fl.Fr_Fringe_Line_Id,
            fl.Pay_Type_Code,
            tcg.schedule_occupation_id,
            tcg.pay_Type_Code,
            tcg.G_Mult
      END TRY

      BEGIN CATCH
THROW;
      END CATCH
  END 

GO


