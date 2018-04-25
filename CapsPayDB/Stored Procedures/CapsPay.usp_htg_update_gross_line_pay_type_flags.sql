SET QUOTED_IDENTIFIER ON

GO

SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[usp_htg_update_gross_line_pay_type_flags] @P_Timecard_Header_Id BIGINT,
                                                                      @P_Batch_Id           BIGINT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      IF @P_Timecard_Header_Id = 0
         AND @P_Batch_Id = 0
        BEGIN
            RETURN;
        END;

      DECLARE @V_Batch_Type VARCHAR(15);

      SET @V_Batch_Type = (SELECT batch_type
                           FROM   CapsPay.Pa_Batch
                           WHERE  batch_id = @P_Batch_Id)

      BEGIN TRY
<<<<<<< HEAD
<<<<<<< HEAD
          UPDATE tch
          SET    tch.Is_Sick_Time_Accrual = 1
          FROM   CapsPay.Tc_Timecard_Header tch
                 INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                   AND pb.is_deleted = 0
                 INNER JOIN CapsPay.Cl_Project cp ON cp.project_id = pb.project_id
                                                     AND cp.is_deleted = 0
                 INNER JOIN CapsPay.Cl_Client cc ON cc.client_id = cp.client_id
                                                    AND cc.is_deleted = 0
          WHERE  tch.timecard_header_id = @P_Timecard_Header_Id
                 AND pb.batch_id = @P_Batch_Id
                 AND tch.is_sick_time_accrual = 0
                 AND cc.is_sick_time_accrual = 1

          IF @V_Batch_Type = 'Extras'
            BEGIN
                UPDATE tch
                SET    pay_freq = 'D'
                FROM   CapsPay.Tc_Timecard_Header tch
                WHERE  tch.timecard_header_id = @P_Timecard_Header_Id
                       AND tch.batch_id = @P_Batch_Id
                       AND tch.is_deleted = 0
            END
          ELSE
            BEGIN
                UPDATE tch
                SET    tch.Pay_Freq = emp.pay_frequency
                FROM   CapsPay.Tc_Timecard_Header tch
                       JOIN CapsPay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                           AND emp.is_deleted = 0
                WHERE  tch.timecard_header_id = @P_Timecard_Header_Id
                       AND tch.timecard_type_id IN (1, 5)
            END

||||||| parent of 7bdd599a7c... re #3714 #3711 Reverted Changes
=======
          -- Update sick_time flag in TCH
          UPDATE tch
          SET    tch.Is_Sick_Time_Accrual = 1
          FROM   CapsPay.Tc_Timecard_Header tch
                 JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                             AND pb.is_deleted = 0
                 JOIN CapsPay.Cl_Project cp ON cp.project_id = pb.project_id
                                               AND cp.is_deleted = 0
                 JOIN CapsPay.Cl_Client cc ON cc.client_id = cp.client_id
                                              AND cc.is_deleted = 0
          WHERE  tch.timecard_header_id = @P_Timecard_Header_Id
                 AND pb.batch_id = @P_Batch_Id
                 AND tch.is_sick_time_accrual = 0
                 AND cp.is_sick_time_accrual = 1
                 AND cc.is_sick_time_accrual = 1

>>>>>>> 7bdd599a7c... re #3714 #3711 Reverted Changes
||||||| parent of 74fb353597... re #3714 #3711 Reverted Changes
=======
          -- Update sick_time flag in TCH
          UPDATE tch
          SET    tch.Is_Sick_Time_Accrual = 1
          FROM   CapsPay.Tc_Timecard_Header tch
                 JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                             AND pb.is_deleted = 0
                 JOIN CapsPay.Cl_Project cp ON cp.project_id = pb.project_id
                                               AND cp.is_deleted = 0
                 JOIN CapsPay.Cl_Client cc ON cc.client_id = cp.client_id
                                              AND cc.is_deleted = 0
          WHERE  tch.timecard_header_id = @P_Timecard_Header_Id
                 AND pb.batch_id = @P_Batch_Id
                 AND tch.is_sick_time_accrual = 0
                 AND cp.is_sick_time_accrual = 1
                 AND cc.is_sick_time_accrual = 1

>>>>>>> 74fb353597... re #3714 #3711 Reverted Changes
          --Update pay_type in tc gross table using gross mapping;
          UPDATE Capspay.Tc_Timecard_Gross
          SET    Tc_timecard_gross.pay_type = pay.sugm_pay_type
          FROM   (SELECT          Tcg.timecard_gross_id,
                                  ISNULL(Sugm.pay_type_code, '') AS Sugm_pay_type
                  FROM            Capspay.Tc_Timecard_Header tch
                  INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = Pb.batch_id
                                                         AND 0 = Pb.is_deleted
                  INNER JOIN      Capspay.Cl_Project proj ON Proj.project_id = Pb.project_id
                                                             AND 0 = Proj.is_deleted
                  INNER JOIN      Capspay.Cl_Client cl ON Proj.client_id = Cl.client_id
                                                          AND 0 = Cl.is_deleted
                  INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tch.timecard_header_id = Tcd.timecard_header_id
                                                                 AND 0 = Tcd.is_deleted
                  INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON Tcd.timecard_day_id = Tcg.timecard_day_id
                                                                   AND Tcg.is_deleted = 0
                  /*added project_employee_id for hourcard fringes*/
                  INNER JOIN      Capspay.Em_Project_Employee proj_emp ON ISNULL(Tcg.project_employee_id, tch.project_employee_id) = Proj_emp.project_employee_id
                                                                          AND 0 = Proj_emp.is_deleted
                  INNER JOIN      Capspay.Hg_Schedule sched ON Proj_emp.schedule_id = Sched.schedule_id
                                                               AND 0 = Sched.is_deleted
                  LEFT JOIN       Capspay.Em_Occupation occ ON Tcd.occupation_id = Occ.occupation_id
                                                               AND 0 = Occ.is_deleted
                  LEFT JOIN       Capspay.Hg_Schedule_Occupation sched_occ ON Occ.schedule_occupation_id = Sched_occ.schedule_occupation_id
                                                                              AND 0 = Sched_occ.is_deleted
                  INNER JOIN      Capspay.Hg_Union_Contract un_cont ON Un_cont.union_contract_id = Sched.union_contract_id
                                                                       AND 0 = Un_cont.is_deleted
                  INNER JOIN      Capspay.Hg_Contract cont ON Cont.contract_id = Un_cont.contract_id
                                                              AND 0 = Cont.is_deleted
                  LEFT OUTER JOIN Capspay.Su_Paytype_Mapping sugm ON Sugm.gross_mapping_id = (SELECT Gm.gross_mapping_id
                                                                                              FROM   Capspay.Su_Paytype_Mapping gm
                                                                                              WHERE  Gm.g_mult = Tcg.g_mult
                                                                                                     AND Gm.is_deleted = 0
                                                                                                     AND (Gm.htg_pay_code = '*'
                                                                                                           OR Gm.htg_pay_code = Tcg.pay_type_code)
                                                                                                     AND (ISNULL(Gm.day_number, '') = ''
                                                                                                           OR (Gm.day_number = '5'
                                                                                                               AND Tcd.g_work_day_num < 6)
                                                                                                           OR (Gm.day_number = '6'
                                                                                                               AND Tcd.g_work_day_num = 6)
                                                                                                           OR (Gm.day_number = '7'
                                                                                                               AND Tcd.g_work_day_num = 7))
                                                                                                     AND (COALESCE(Gm.work_status_desc, '') = ''
                                                                                                           OR Gm.work_status_desc = Tcd.work_status)
                                                                                                     AND (Gm.contract_id IS NULL
                                                                                                           OR Gm.contract_id = Cont.contract_id)
                                                                                                     AND (Gm.union_contract_id IS NULL
                                                                                                           OR Gm.union_contract_id = Un_cont.union_contract_id)
                                                                                                     AND (Gm.schedule_id IS NULL
                                                                                                           OR Gm.schedule_id = Sched.schedule_id)
                                                                                                     AND (Gm.schedule_occupation_id IS NULL
                                                                                                           OR Gm.schedule_occupation_id = Sched_occ.schedule_occupation_id)
                                                                                                     AND (Gm.incl_gold_hrs_in_weekly_gty IS NULL
                                                                                                           OR Gm.incl_gold_hrs_in_weekly_gty <= ' '
                                                                                                           OR (Gm.incl_gold_hrs_in_weekly_gty = 'Y'
                                                                                                               AND Cl.incl_gold_hrs_in_weekly_gty = 1)
                                                                                                           OR (Gm.incl_gold_hrs_in_weekly_gty = 'N'
                                                                                                               AND Cl.incl_gold_hrs_in_weekly_gty = 0))
                                                                                              ORDER  BY
                                                                                               CASE
                                                                                                 WHEN Gm.htg_pay_code != '*' THEN
                                                                                                   not_null_count + 2000000
                                                                                                 ELSE
                                                                                                   not_null_count
                                                                                               END DESC,
                                                                                               sort_order DESC
<<<<<<< HEAD
<<<<<<< HEAD
                                                                                             OFFSET 0 ROWS FETCH NEXT 1 ROWS ONLY
||||||| parent of 7bdd599a7c... re #3714 #3711 Reverted Changes
																			OFFSET 0 ROWS FETCH NEXT 1 ROWS ONLY
=======
                                                                                               OFFSET 0 ROWS FETCH NEXT 1 ROWS ONLY
>>>>>>> 7bdd599a7c... re #3714 #3711 Reverted Changes
||||||| parent of 74fb353597... re #3714 #3711 Reverted Changes
																			OFFSET 0 ROWS FETCH NEXT 1 ROWS ONLY
=======
                                                                                               OFFSET 0 ROWS FETCH NEXT 1 ROWS ONLY
>>>>>>> 74fb353597... re #3714 #3711 Reverted Changes
                                                                                             )
                  WHERE           tch.batch_id = @P_Batch_Id
                                  AND tch.timecard_header_id = @P_Timecard_Header_Id
                                  AND tch.is_deleted = 0) pay
          WHERE  Tc_Timecard_Gross.timecard_gross_id = pay.timecard_gross_id
                 AND (Tc_Timecard_Gross.pay_type <= ' '
                       OR Tc_Timecard_Gross.pay_type IS NULL
                       OR Capspay.Tc_Timecard_Gross.pay_type LIKE '---')
                 AND Tc_Timecard_Gross.timecard_header_id = @P_Timecard_Header_Id
                 AND Tc_Timecard_Gross.is_deleted = 0

          --Update tc_gross pay_type flags;
          UPDATE Capspay.Tc_Timecard_Gross
<<<<<<< HEAD
<<<<<<< HEAD
          SET    is_other_pay = ISNULL(pt.is_other_pay, 0),
                 is_vacationable = ISNULL(pt.is_vacation, 0),
                 is_taxable = ISNULL(pt.is_taxable, 0),
                 is_expense = ISNULL(pt.is_expense, 0),
                 is_multiple = ISNULL(pt.is_multiple, 0),
                 is_holidayable = ISNULL(pt.is_holiday, 0),
                 is_pensionable = ISNULL(pt.is_fringeable, 0),
                 is_compable = ISNULL(pt.is_compable, 0),
                 is_usage = ISNULL(pt.is_usage, 0),
                 is_misc = ISNULL(pt.is_misc, 0),
                 is_feesable = ISNULL(pt.is_feesable, 0),
                 is_commissionable = ISNULL(pt.is_commissionable, 0),
                 is_supplemental_pay = ISNULL(pt.is_supplemental_pay, 0),
                 exp_mask = ISNULL(pt.exp_mask, 0),
                 exp_mask_corp = ISNULL(pt.exp_mask_corp, 0),
                 rev_mask = ISNULL(pt.rev_mask, 0),
                 rev_mask_corp = ISNULL(pt.rev_mask_corp, 0),
                 pay_type_id = ISNULL(pt.pay_type_id, 2336),
                 is_worked_hours = pt.is_worked_hours,
||||||| parent of 7bdd599a7c... re #3714 #3711 Reverted Changes
          SET    is_other_pay = ISNULL(Pt.is_other_pay, 0),
                 is_vacationable = ISNULL(Pt.is_vacation, 0),
                 is_taxable = ISNULL(Pt.is_taxable, 0),
                 is_expense = ISNULL(Pt.is_expense, 0),
                 is_multiple = ISNULL(Pt.is_multiple, 0),
                 is_holidayable = ISNULL(Pt.is_holiday, 0),
                 is_pensionable = ISNULL(Pt.is_fringeable, 0),
                 is_compable = ISNULL(Pt.is_compable, 0),
                 is_usage = ISNULL(Pt.is_usage, 0),
                 is_misc = ISNULL(Pt.is_misc, 0),
                 is_feesable = ISNULL(Pt.is_feesable, 0),
                 is_commissionable = ISNULL(Pt.is_commissionable, 0),
                 is_supplemental_pay = ISNULL(Pt.is_supplemental_pay, 0),
                 exp_mask = ISNULL(Pt.exp_mask, 0),
                 exp_mask_corp = ISNULL(Pt.exp_mask_corp, 0),
                 rev_mask = ISNULL(Pt.rev_mask, 0),
                 rev_mask_corp = ISNULL(Pt.rev_mask_corp, 0),
                 pay_type_id = ISNULL(Pt.pay_type_id, 2336),
=======
          SET    is_other_pay = ISNULL(pt.is_other_pay, 0),
                 is_vacationable = ISNULL(pt.is_vacation, 0),
                 is_taxable = ISNULL(pt.is_taxable, 0),
                 is_expense = ISNULL(pt.is_expense, 0),
                 is_multiple = ISNULL(pt.is_multiple, 0),
                 is_holidayable = ISNULL(pt.is_holiday, 0),
                 is_pensionable = ISNULL(pt.is_fringeable, 0),
                 is_compable = ISNULL(pt.is_compable, 0),
                 is_usage = ISNULL(pt.is_usage, 0),
                 is_misc = ISNULL(pt.is_misc, 0),
                 is_feesable = ISNULL(pt.is_feesable, 0),
                 is_commissionable = ISNULL(pt.is_commissionable, 0),
                 is_supplemental_pay = ISNULL(pt.is_supplemental_pay, 0),
                 exp_mask = ISNULL(pt.exp_mask, 0),
                 exp_mask_corp = ISNULL(pt.exp_mask_corp, 0),
                 rev_mask = ISNULL(pt.rev_mask, 0),
                 rev_mask_corp = ISNULL(pt.rev_mask_corp, 0),
                 pay_type_id = ISNULL(pt.pay_type_id, 2336),
>>>>>>> 7bdd599a7c... re #3714 #3711 Reverted Changes
||||||| parent of 74fb353597... re #3714 #3711 Reverted Changes
          SET    is_other_pay = ISNULL(Pt.is_other_pay, 0),
                 is_vacationable = ISNULL(Pt.is_vacation, 0),
                 is_taxable = ISNULL(Pt.is_taxable, 0),
                 is_expense = ISNULL(Pt.is_expense, 0),
                 is_multiple = ISNULL(Pt.is_multiple, 0),
                 is_holidayable = ISNULL(Pt.is_holiday, 0),
                 is_pensionable = ISNULL(Pt.is_fringeable, 0),
                 is_compable = ISNULL(Pt.is_compable, 0),
                 is_usage = ISNULL(Pt.is_usage, 0),
                 is_misc = ISNULL(Pt.is_misc, 0),
                 is_feesable = ISNULL(Pt.is_feesable, 0),
                 is_commissionable = ISNULL(Pt.is_commissionable, 0),
                 is_supplemental_pay = ISNULL(Pt.is_supplemental_pay, 0),
                 exp_mask = ISNULL(Pt.exp_mask, 0),
                 exp_mask_corp = ISNULL(Pt.exp_mask_corp, 0),
                 rev_mask = ISNULL(Pt.rev_mask, 0),
                 rev_mask_corp = ISNULL(Pt.rev_mask_corp, 0),
                 pay_type_id = ISNULL(Pt.pay_type_id, 2336),
=======
          SET    is_other_pay = ISNULL(pt.is_other_pay, 0),
                 is_vacationable = ISNULL(pt.is_vacation, 0),
                 is_taxable = ISNULL(pt.is_taxable, 0),
                 is_expense = ISNULL(pt.is_expense, 0),
                 is_multiple = ISNULL(pt.is_multiple, 0),
                 is_holidayable = ISNULL(pt.is_holiday, 0),
                 is_pensionable = ISNULL(pt.is_fringeable, 0),
                 is_compable = ISNULL(pt.is_compable, 0),
                 is_usage = ISNULL(pt.is_usage, 0),
                 is_misc = ISNULL(pt.is_misc, 0),
                 is_feesable = ISNULL(pt.is_feesable, 0),
                 is_commissionable = ISNULL(pt.is_commissionable, 0),
                 is_supplemental_pay = ISNULL(pt.is_supplemental_pay, 0),
                 exp_mask = ISNULL(pt.exp_mask, 0),
                 exp_mask_corp = ISNULL(pt.exp_mask_corp, 0),
                 rev_mask = ISNULL(pt.rev_mask, 0),
                 rev_mask_corp = ISNULL(pt.rev_mask_corp, 0),
                 pay_type_id = ISNULL(pt.pay_type_id, 2336),
>>>>>>> 74fb353597... re #3714 #3711 Reverted Changes
                 g_pension_hours = CASE
                                     WHEN ISNULL(pt.is_fringeable, 0) = 0 THEN
                                       0
                                     ELSE
                                       g_pension_hours
                                   END,
                 sick_time_hours = IIF(pt.is_sicktime_accrual = 0, 0, IIF(pt.is_sicktime_accrual = 1
                                                                          AND tch.is_sick_time_accrual = 1, sick_time_hours, 0)),
                 is_pay_type_sick_time_accrual = pt.is_sicktime_accrual,
                 scale = IIF(tcg.g_mult BETWEEN 100 AND 8000, ROUND(tcg.g_mult / 100, 4), pt.scale)
          FROM   Capspay.Tc_Timecard_Gross tcg
                 INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
                                                              AND tch.is_deleted = 0
                 INNER JOIN Capspay.Pr_Pay_Type pt ON pt.pay_type = IIF(tcg.pay_type IS NULL
                                                                         OR tcg.pay_type = '', '---', tcg.pay_type)
                                                      AND pt.is_deleted = 0
          WHERE  Tcg.is_deleted = 0
                 AND tch.batch_id = @P_Batch_Id
                 AND Tcg.timecard_header_id = @P_Timecard_Header_Id

          UPDATE Capspay.Tc_Expense
<<<<<<< HEAD
<<<<<<< HEAD
          SET    is_vacation = pt.is_vacation,
                 is_taxable = pt.is_taxable,
                 is_expense = pt.is_expense,
                 is_multiple = pt.is_multiple,
                 is_holiday = pt.is_holiday,
                 is_fringeable = pt.is_fringeable,
                 is_compable = pt.is_compable,
                 is_usage = pt.is_usage,
                 is_misc = pt.is_misc,
                 is_feesable = pt.is_feesable,
                 is_commissionable = pt.is_commissionable,
                 is_supplemental_pay = pt.is_supplemental_pay,
                 exp_mask = pt.exp_mask,
                 exp_mask_corp = pt.exp_mask_corp,
                 rev_mask = pt.rev_mask,
                 rev_mask_corp = pt.rev_mask_corp,
                 pay_type_id = pt.pay_type_id,
                 sort_order = pt.sort_order,
                 scale = pt.scale,
                 is_session = pt.is_other_pay,
                 is_worked_hours = pt.is_worked_hours,
||||||| parent of 7bdd599a7c... re #3714 #3711 Reverted Changes
          SET    is_vacation = Pt.is_vacation,
                 is_taxable = Pt.is_taxable,
                 is_expense = Pt.is_expense,
                 is_multiple = Pt.is_multiple,
                 is_holiday = Pt.is_holiday,
                 is_fringeable = Pt.is_fringeable,
                 is_compable = Pt.is_compable,
                 is_usage = Pt.is_usage,
                 is_misc = Pt.is_misc,
                 is_feesable = Pt.is_feesable,
                 is_commissionable = Pt.is_commissionable,
                 is_supplemental_pay = Pt.is_supplemental_pay,
                 exp_mask = Pt.exp_mask,
                 exp_mask_corp = Pt.exp_mask_corp,
                 rev_mask = Pt.rev_mask,
                 rev_mask_corp = Pt.rev_mask_corp,
                 pay_type_id = Pt.pay_type_id,
                 sort_order = Pt.sort_order,
                 scale = Pt.scale,
                 is_session = Pt.is_other_pay,
=======
          SET    is_vacation = pt.is_vacation,
                 is_taxable = pt.is_taxable,
                 is_expense = pt.is_expense,
                 is_multiple = pt.is_multiple,
                 is_holiday = pt.is_holiday,
                 is_fringeable = pt.is_fringeable,
                 is_compable = pt.is_compable,
                 is_usage = pt.is_usage,
                 is_misc = pt.is_misc,
                 is_feesable = pt.is_feesable,
                 is_commissionable = pt.is_commissionable,
                 is_supplemental_pay = pt.is_supplemental_pay,
                 exp_mask = pt.exp_mask,
                 exp_mask_corp = pt.exp_mask_corp,
                 rev_mask = pt.rev_mask,
                 rev_mask_corp = pt.rev_mask_corp,
                 pay_type_id = pt.pay_type_id,
                 sort_order = pt.sort_order,
                 scale = pt.scale,
                 is_session = pt.is_other_pay,
>>>>>>> 7bdd599a7c... re #3714 #3711 Reverted Changes
||||||| parent of 74fb353597... re #3714 #3711 Reverted Changes
          SET    is_vacation = Pt.is_vacation,
                 is_taxable = Pt.is_taxable,
                 is_expense = Pt.is_expense,
                 is_multiple = Pt.is_multiple,
                 is_holiday = Pt.is_holiday,
                 is_fringeable = Pt.is_fringeable,
                 is_compable = Pt.is_compable,
                 is_usage = Pt.is_usage,
                 is_misc = Pt.is_misc,
                 is_feesable = Pt.is_feesable,
                 is_commissionable = Pt.is_commissionable,
                 is_supplemental_pay = Pt.is_supplemental_pay,
                 exp_mask = Pt.exp_mask,
                 exp_mask_corp = Pt.exp_mask_corp,
                 rev_mask = Pt.rev_mask,
                 rev_mask_corp = Pt.rev_mask_corp,
                 pay_type_id = Pt.pay_type_id,
                 sort_order = Pt.sort_order,
                 scale = Pt.scale,
                 is_session = Pt.is_other_pay,
=======
          SET    is_vacation = pt.is_vacation,
                 is_taxable = pt.is_taxable,
                 is_expense = pt.is_expense,
                 is_multiple = pt.is_multiple,
                 is_holiday = pt.is_holiday,
                 is_fringeable = pt.is_fringeable,
                 is_compable = pt.is_compable,
                 is_usage = pt.is_usage,
                 is_misc = pt.is_misc,
                 is_feesable = pt.is_feesable,
                 is_commissionable = pt.is_commissionable,
                 is_supplemental_pay = pt.is_supplemental_pay,
                 exp_mask = pt.exp_mask,
                 exp_mask_corp = pt.exp_mask_corp,
                 rev_mask = pt.rev_mask,
                 rev_mask_corp = pt.rev_mask_corp,
                 pay_type_id = pt.pay_type_id,
                 sort_order = pt.sort_order,
                 scale = pt.scale,
                 is_session = pt.is_other_pay,
>>>>>>> 74fb353597... re #3714 #3711 Reverted Changes
                 expense_rate = CASE
                                  WHEN tce.expense_quantity = 0
                                       AND timecard_type_id = 1 THEN
                                    CONVERT(DECIMAL(16, 6), (ISNULL(tce.expense_amount, 0.000000)))
                                  ELSE
                                    tce.expense_rate
                                END,
                 expense_quantity = CASE
                                      WHEN tce.expense_quantity = 0
                                           AND timecard_type_id = 1 THEN
                                        1.0
                                      ELSE
                                        tce.expense_quantity
                                    END
          FROM   Capspay.Tc_Timecard_Header tch
                 INNER JOIN Capspay.Tc_Expense tce ON tch.timecard_header_id = tce.timecard_header_id
                                                      AND tce.is_deleted = 0
                 INNER JOIN Capspay.As_Expense_Definition expense_def ON tce.expense_definition_id = expense_def.expense_definition_id
                                                                         AND expense_def.is_deleted = 0
                 INNER JOIN Capspay.Pr_Pay_Type pt ON expense_def.am_pay_code = pt.pay_type
                                                      AND pt.is_deleted = 0
          WHERE  tch.is_deleted = 0
                 AND tch.batch_id = @P_Batch_Id
                 AND tch.timecard_header_id = @P_Timecard_Header_Id;

          UPDATE Capspay.Tc_Other_Pay
<<<<<<< HEAD
<<<<<<< HEAD
          SET    is_vacation = pt.is_vacation,
                 is_taxable = pt.is_taxable,
                 is_expense = pt.is_expense,
                 is_multiple = pt.is_multiple,
                 is_holiday = pt.is_holiday,
                 is_fringeable = pt.is_fringeable,
                 is_compable = pt.is_compable,
                 is_usage = pt.is_usage,
                 is_misc = pt.is_misc,
                 is_feesable = pt.is_feesable,
                 is_commissionable = pt.is_commissionable,
                 is_supplemental_pay = pt.is_supplemental_pay,
                 exp_mask = pt.exp_mask,
                 exp_mask_corp = pt.exp_mask_corp,
                 rev_mask = pt.rev_mask,
                 rev_mask_corp = pt.rev_mask_corp,
                 pay_type_id = pt.pay_type_id,
                 sort_order = pt.sort_order,
                 scale = pt.scale,
                 is_session = pt.is_other_pay,
                 is_worked_hours = pt.is_worked_hours,
||||||| parent of 7bdd599a7c... re #3714 #3711 Reverted Changes
          SET    is_vacation = Pt.is_vacation,
                 is_taxable = Pt.is_taxable,
                 is_expense = Pt.is_expense,
                 is_multiple = Pt.is_multiple,
                 is_holiday = Pt.is_holiday,
                 is_fringeable = Pt.is_fringeable,
                 is_compable = Pt.is_compable,
                 is_usage = Pt.is_usage,
                 is_misc = Pt.is_misc,
                 is_feesable = Pt.is_feesable,
                 is_commissionable = Pt.is_commissionable,
                 is_supplemental_pay = Pt.is_supplemental_pay,
                 exp_mask = Pt.exp_mask,
                 exp_mask_corp = Pt.exp_mask_corp,
                 rev_mask = Pt.rev_mask,
                 rev_mask_corp = Pt.rev_mask_corp,
                 pay_type_id = Pt.pay_type_id,
                 sort_order = Pt.sort_order,
                 scale = Pt.scale,
                 is_session = Pt.is_other_pay,
=======
          SET    is_vacation = pt.is_vacation,
                 is_taxable = pt.is_taxable,
                 is_expense = pt.is_expense,
                 is_multiple = pt.is_multiple,
                 is_holiday = pt.is_holiday,
                 is_fringeable = pt.is_fringeable,
                 is_compable = pt.is_compable,
                 is_usage = pt.is_usage,
                 is_misc = pt.is_misc,
                 is_feesable = pt.is_feesable,
                 is_commissionable = pt.is_commissionable,
                 is_supplemental_pay = pt.is_supplemental_pay,
                 exp_mask = pt.exp_mask,
                 exp_mask_corp = pt.exp_mask_corp,
                 rev_mask = pt.rev_mask,
                 rev_mask_corp = pt.rev_mask_corp,
                 pay_type_id = pt.pay_type_id,
                 sort_order = pt.sort_order,
                 scale = pt.scale,
                 is_session = pt.is_other_pay,
>>>>>>> 7bdd599a7c... re #3714 #3711 Reverted Changes
||||||| parent of 74fb353597... re #3714 #3711 Reverted Changes
          SET    is_vacation = Pt.is_vacation,
                 is_taxable = Pt.is_taxable,
                 is_expense = Pt.is_expense,
                 is_multiple = Pt.is_multiple,
                 is_holiday = Pt.is_holiday,
                 is_fringeable = Pt.is_fringeable,
                 is_compable = Pt.is_compable,
                 is_usage = Pt.is_usage,
                 is_misc = Pt.is_misc,
                 is_feesable = Pt.is_feesable,
                 is_commissionable = Pt.is_commissionable,
                 is_supplemental_pay = Pt.is_supplemental_pay,
                 exp_mask = Pt.exp_mask,
                 exp_mask_corp = Pt.exp_mask_corp,
                 rev_mask = Pt.rev_mask,
                 rev_mask_corp = Pt.rev_mask_corp,
                 pay_type_id = Pt.pay_type_id,
                 sort_order = Pt.sort_order,
                 scale = Pt.scale,
                 is_session = Pt.is_other_pay,
=======
          SET    is_vacation = pt.is_vacation,
                 is_taxable = pt.is_taxable,
                 is_expense = pt.is_expense,
                 is_multiple = pt.is_multiple,
                 is_holiday = pt.is_holiday,
                 is_fringeable = pt.is_fringeable,
                 is_compable = pt.is_compable,
                 is_usage = pt.is_usage,
                 is_misc = pt.is_misc,
                 is_feesable = pt.is_feesable,
                 is_commissionable = pt.is_commissionable,
                 is_supplemental_pay = pt.is_supplemental_pay,
                 exp_mask = pt.exp_mask,
                 exp_mask_corp = pt.exp_mask_corp,
                 rev_mask = pt.rev_mask,
                 rev_mask_corp = pt.rev_mask_corp,
                 pay_type_id = pt.pay_type_id,
                 sort_order = pt.sort_order,
                 scale = pt.scale,
                 is_session = pt.is_other_pay,
>>>>>>> 74fb353597... re #3714 #3711 Reverted Changes
                 other_pay_rate = CASE
                                    WHEN tco.other_pay_quantity = 0 THEN
                                      ISNULL(tco.other_pay_total_gross, 0.000000)
                                    ELSE
                                      tco.other_pay_rate
                                  END,
                 other_pay_quantity = CASE
                                        WHEN tco.other_pay_quantity = 0 THEN
                                          1.0
                                        ELSE
                                          tco.other_pay_quantity
                                      END
          FROM   Capspay.Tc_Timecard_Header tch
                 INNER JOIN Capspay.Tc_Other_Pay tco ON tch.timecard_header_id = tco.timecard_header_id
                                                        AND tco.is_deleted = 0
                 INNER JOIN Capspay.As_Other_Pay_Definition expense_def ON tco.other_pay_definition_id = expense_def.other_pay_definition_id
                                                                           AND expense_def.is_deleted = 0
                 INNER JOIN Capspay.Pr_Pay_Type pt ON expense_def.am_pay_code = pt.pay_type
                                                      AND pt.is_deleted = 0
          WHERE  tch.is_deleted = 0
                 AND tch.batch_id = @P_Batch_Id
                 AND tch.timecard_header_id = @P_Timecard_Header_Id;

          --Updating schedule occupation id and work state for expenses and other pay
          UPDATE Tce
          SET    Schedule_occupation_id = Occ.schedule_occupation_id
          FROM   Capspay.Tc_Expense tce
                 INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tce.timecard_header_id
                                                              AND tch.is_deleted = 0
                 INNER JOIN Capspay.Em_Occupation occ ON Occ.occupation_id = tch.occupation_id
                                                         AND Occ.is_deleted = 0
          WHERE  tch.batch_id = @P_Batch_Id
                 AND tch.timecard_header_id = @P_Timecard_Header_Id;

          UPDATE Tce
          SET    Work_state = Loc.loc_state
          FROM   Capspay.Tc_Expense tce
                 INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tce.timecard_header_id
                                                              AND tch.is_deleted = 0
                 INNER JOIN Capspay.Su_Location loc ON Loc.location_id = tce.location_id
                                                       AND Loc.is_deleted = 0
          WHERE  tch.batch_id = @P_Batch_Id
                 AND tch.timecard_header_id = @P_Timecard_Header_Id;

          UPDATE Tco
          SET    Schedule_occupation_id = Occ.schedule_occupation_id
          FROM   Capspay.Tc_Other_Pay tco
                 INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = Tco.timecard_header_id
                                                              AND tch.is_deleted = 0
                 INNER JOIN Capspay.Em_Occupation occ ON Occ.occupation_id = tch.occupation_id
                                                         AND Occ.is_deleted = 0
          WHERE  tch.batch_id = @P_Batch_Id
                 AND tch.timecard_header_id = @P_Timecard_Header_Id;

          UPDATE Tco
          SET    Work_state = Loc.loc_state
          FROM   Capspay.Tc_Other_Pay tco
                 INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = Tco.timecard_header_id
                                                              AND tch.is_deleted = 0
                 INNER JOIN Capspay.Su_Location loc ON Loc.location_id = tch.location_id
                                                       AND Loc.is_deleted = 0
          WHERE  tch.batch_id = @P_Batch_Id
                 AND tch.timecard_header_id = @P_Timecard_Header_Id;

          -- update producer week flag
          UPDATE proj_emp
          SET    proj_emp.Is_On_Producer_Week = CASE
                                                  WHEN cp.start_of_producers_week IS NOT NULL
                                                       AND pb.is_ignore_producers_week = 0
                                                       AND con.is_apply_producers_week = 1 THEN
                                                    1
                                                  ELSE
                                                    0
                                                END,
                 proj_emp.Updated_On = GETDATE(),
                 proj_emp.Updated_By = tch.updated_by,
                 proj_emp.Source = tt.timecard_type
          FROM   CapsPay.Em_Project_Employee proj_emp
                 JOIN CapsPay.Tc_Timecard_Gross tcg ON proj_emp.project_employee_id = tcg.project_employee_id
                                                       AND proj_emp.is_deleted = 0
                 JOIN CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
                                                        AND tch.is_deleted = 0
                 JOIN CapsPay.Tc_Timecard_Type tt ON tt.timecard_type_id = tch.timecard_type_id
                 JOIN CapsPay.Hg_Contract con ON con.contract_id = tcg.contract_id
                                                 AND con.is_deleted = 0
                 JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                             AND pb.is_deleted = 0
                 JOIN CapsPay.Cl_Project cp ON cp.project_id = pb.project_id
                                               AND cp.is_deleted = 0
          WHERE  tcg.timecard_header_id = @P_Timecard_Header_Id
                 AND tcg.is_deleted = 0
                 AND tch.batch_id = @P_Batch_Id;

          EXEC Capspay.usp_htg_update_timecard_header_totals
            @P_Timecard_Header_Id;
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END

GO 
