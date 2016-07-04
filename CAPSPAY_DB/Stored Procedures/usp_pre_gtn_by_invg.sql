SET Quoted_identifier ON

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[usp_pre_gtn_by_invg] @P_Invoice_Group_Id BIGINT,
                                                 @P_Is_Finalizing    BIT,
                                                 @P_User_Id          INT,
                                                 @P_Proc_Return_Code INT Output
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @V_Bad_Rows INT = 0
      DECLARE @V_Tc_Count INT = 0
      DECLARE @V_Tc_Count1 INT = 0
      DECLARE @V_Executive_Count INT = 0
      DECLARE @V_Is_Executive INT = 0
      DECLARE @V_Message VARCHAR(4000)
      DECLARE @V_Ig_Eor TINYINT=(SELECT DISTINCT
               eor_id
        FROM   Capspay.Pr_Invoice_Group
        WHERE  invoice_group_id = @P_Invoice_Group_Id
               AND is_deleted = 0)

      BEGIN Try
          SET @P_Proc_Return_Code = 1

          IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
            DROP TABLE #tmp_gross_lines

          SELECT          row_number()
                            OVER(
                              ORDER BY a.timecard_header_id, a.timecard_gross_id, a.timecard_expense_id) AS rownum,
                          a.*,
                          tcg.work_status,
                          tcg.work_zone,
                          tcg.is_on_prod,
                          tcg.work_day_num
          INTO            #tmp_gross_lines
          FROM            (--Gross
                          SELECT          tch.timecard_header_id,
                                          tcg.timecard_gross_id,
                                          NULL AS Timecard_Expense_Id,
                                          cont.contract_id,
                                          un.union_local_id,
                                          proj_loc.project_location_id,
                                          occ.occupation_id,
                                          sched_occ.schedule_occupation_id,
                                          sched_occ.occ_code,
                                          isnull(tcg.work_start_date, tcd.g_date) AS Work_Start_Date,
                                          isnull(tcg.work_end_date, tcd.g_date) AS Work_End_Date,
                                          tcg.work_state,
                                          COALESCE(tcg.tk1_val, tcd.tk1_val, tch_tk.tk1_val) AS tk1_val,
                                          tcg.pay_type,
                                          tcg.g_gross AS pay_amount,
                                          tcg.hourly_scale_rate,
                                          tcg.benefit_hourly_scale_rate,
                                          tcg.is_compable,
                                          tcg.is_pensionable AS is_fringeable,
                                          tcg.geocode,
                                          ps.pay_sheet_id,
                                          tcg.pay_type_id,
                                          tch.batch_id,
                                          pb.project_id,
                                          tch.eor_employee_id,
                                          tch.timecard_header_adjusted_from_id,
                                          tcg.is_taxable,
                                          loc.location_id,
                                          ig.invoice_group_id
                          FROM            Capspay.Tc_Timecard_Header tch
                          INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                                         AND tcd.is_deleted = 0
                          INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                           AND tcg.timecard_day_id = tcd.timecard_day_id
                                                                           AND tcg.is_deleted = 0
                          INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                                 AND pb.is_deleted = 0
                          LEFT JOIN       Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                                    AND inv.is_deleted = 0
                          LEFT JOIN       Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                                         AND ig.is_deleted = 0
                          INNER JOIN      Capspay.Em_Occupation occ ON occ.occupation_id = isnull(tcg.occupation_id, tch.occupation_id)
                                                                       AND occ.is_deleted = 0
                          INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                      AND sched_occ.is_deleted = 0
                          INNER JOIN      Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = COALESCE(tcg.project_location_id, tcd.project_location_id)
                                                                                  AND proj_loc.is_deleted = 0
                          INNER JOIN      Capspay.Su_Location loc ON loc.location_id = COALESCE(proj_loc.location_id, tcd.location_id)
                                                                     AND loc.is_deleted = 0
                          INNER JOIN      Capspay.Hg_Contract cont ON cont.contract_id = isnull(tcg.contract_id, tch.contract_id)
                                                                      AND cont.is_deleted = 0
                          INNER JOIN      Capspay.Ax_Union_Local un ON un.union_local_id = isnull(tcg.union_local_id, tch.union_local_id)
                                                                       AND un.is_deleted = 0
                          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                                  AND tch_tk.is_deleted = 0
                          LEFT OUTER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                                     AND ps.is_deleted = 0
                          WHERE           tch.is_deleted = 0
                                          AND ig.invoice_group_id = @P_Invoice_Group_Id
                          --Hour card expenses with timecard_day is null
                          UNION ALL
                          SELECT          tch.timecard_header_id,
                                          tcg.timecard_gross_id,
                                          NULL AS Timecard_Expense_Id,
                                          cont.contract_id,
                                          un.union_local_id,
                                          proj_loc.project_location_id,
                                          occ.occupation_id,
                                          sched_occ.schedule_occupation_id,
                                          sched_occ.occ_code,
                                          tcg.work_start_date AS Work_Start_Date,
                                          tcg.work_end_date AS Work_End_Date,
                                          tcg.work_state,
                                          isnull(tcg.tk1_val, tch_tk.tk1_val) AS tk1_val,
                                          tcg.pay_type,
                                          tcg.g_gross AS pay_amount,
                                          tcg.hourly_scale_rate,
                                          tcg.benefit_hourly_scale_rate,
                                          tcg.is_compable,
                                          tcg.is_pensionable AS is_fringeable,
                                          tcg.geocode,
                                          ps.pay_sheet_id,
                                          tcg.pay_type_id,
                                          tch.batch_id,
                                          pb.project_id,
                                          tch.eor_employee_id,
                                          tch.timecard_header_adjusted_from_id,
                                          tcg.is_taxable,
                                          loc.location_id,
                                          ig.invoice_group_id
                          FROM            Capspay.Tc_Timecard_Header tch
                          INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                           AND tcg.is_deleted = 0
                          INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                                 AND pb.is_deleted = 0
                          LEFT JOIN       Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                                    AND inv.is_deleted = 0
                          LEFT JOIN       Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                                         AND ig.is_deleted = 0
                          INNER JOIN      Capspay.Em_Occupation occ ON occ.occupation_id = isnull(tcg.occupation_id, tch.occupation_id)
                                                                       AND occ.is_deleted = 0
                          INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                      AND sched_occ.is_deleted = 0
                          INNER JOIN      Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = tcg.project_location_id
                                                                                  AND proj_loc.is_deleted = 0
                          INNER JOIN      Capspay.Su_Location loc ON loc.location_id = proj_loc.location_id
                                                                     AND loc.is_deleted = 0
                          INNER JOIN      Capspay.Hg_Contract cont ON cont.contract_id = isnull(tcg.contract_id, tch.contract_id)
                                                                      AND cont.is_deleted = 0
                          INNER JOIN      Capspay.Ax_Union_Local un ON un.union_local_id = isnull(tcg.union_local_id, tch.union_local_id)
                                                                       AND un.is_deleted = 0
                          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                                  AND tch_tk.is_deleted = 0
                          LEFT OUTER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                                     AND ps.is_deleted = 0
                          WHERE           tch.is_deleted = 0
                                          AND tcg.timecard_day_id IS NULL
                                          AND ig.invoice_group_id = @P_Invoice_Group_Id
                          --Expenses
                          UNION ALL
                          SELECT          tch.timecard_header_id,
                                          NULL AS timecard_gross_id,
                                          tce.timecard_expense_id AS Timecard_Expense_Id,
                                          cont.contract_id,
                                          un.union_local_id,
                                          proj_loc.project_location_id,
                                          occ.occupation_id,
                                          sched_occ.schedule_occupation_id,
                                          sched_occ.occ_code,
                                          tce.expense_date AS Work_Start_Date,
                                          tce.expense_date AS Work_End_Date,
                                          loc.loc_state AS work_state,
                                          isnull(tce.tk1_val, tch_tk.tk1_val) AS tk1_val,
                                          exp_def.am_pay_code AS Pay_type,
                                          tce.expense_amount AS pay_amount,
                                          0 AS hourly_scale_rate,
                                          0 AS benefit_hourly_scale_rate,
                                          tce.is_compable AS is_compable,
                                          tce.is_fringeable AS is_fringeable,
                                          loc.geocode,
                                          ps.pay_sheet_id,
                                          tce.pay_type_id,
                                          tch.batch_id,
                                          pb.project_id,
                                          tch.eor_employee_id,
                                          tch.timecard_header_adjusted_from_id,
                                          tce.is_taxable,
                                          loc.location_id,
                                          ig.invoice_group_id
                          FROM            Capspay.Tc_Timecard_Header tch
                          INNER JOIN      Capspay.Tc_Expense tce ON tce.timecard_header_id = tch.timecard_header_id
                                                                    AND tce.is_deleted = 0
                          INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                                 AND pb.is_deleted = 0
                          LEFT JOIN       Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                                    AND inv.is_deleted = 0
                          LEFT JOIN       Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                                         AND ig.is_deleted = 0
                          INNER JOIN      Capspay.Em_Occupation occ ON occ.occupation_id = tch.occupation_id
                          INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                      AND sched_occ.is_deleted = 0
                          INNER JOIN      Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = isnull(tce.project_location_id, tch.project_location_id)
                                                                                  AND proj_loc.is_deleted = 0
                          INNER JOIN      Capspay.Su_Location loc ON loc.location_id = COALESCE(tce.location_id, proj_loc.location_id, tch.location_id)
                                                                     AND loc.is_deleted = 0
                          INNER JOIN      Capspay.Hg_Contract cont ON cont.contract_id = tch.contract_id
                                                                      AND cont.is_deleted = 0
                          INNER JOIN      Capspay.Ax_Union_Local un ON un.union_local_id = tch.union_local_id
                                                                       AND un.is_deleted = 0
                          INNER JOIN      Capspay.As_Expense_Definition exp_def ON exp_def.expense_definition_id = tce.expense_definition_id
                                                                                   AND exp_def.is_deleted = 0
                          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                                  AND tch_tk.is_deleted = 0
                          LEFT OUTER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                                     AND ps.is_deleted = 0
                          WHERE           tch.is_deleted = 0
                                          AND ig.invoice_group_id = @P_Invoice_Group_Id
                                          AND isnull(tch.timecard_type_id, 0) != 5
                           --Other Pay
                           UNION ALL
                           SELECT          tch.timecard_header_id,
                                           NULL AS timecard_gross_id,
                                           NULL AS Timecard_Expense_Id,
                                           cont.contract_id,
                                           un.union_local_id,
                                           proj_loc.project_location_id,
                                           occ.occupation_id,
                                           sched_occ.schedule_occupation_id,
                                           sched_occ.occ_code,
                                           tco.other_pay_date AS Work_Start_Date,
                                           tco.other_pay_date AS Work_End_Date,
                                           loc.loc_state AS work_state,
                                           isnull(tco.tk1_val, tch_tk.tk1_val) AS tk1_val,
                                           other_pay_def.am_pay_code AS Pay_type,
                                           tco.other_pay_total_gross AS pay_amount,
                                           0 AS hourly_scale_rate,
                                           0 AS benefit_hourly_scale_rate,
                                           is_compable AS is_compable,
                                           is_fringeable is_fringeable,
                                           loc.geocode,
                                           ps.pay_sheet_id,
                                           tco.pay_type_id,
                                           tch.batch_id,
                                           pb.project_id,
                                           tch.eor_employee_id,
                                           tch.timecard_header_adjusted_from_id,
                                           tco.is_taxable,
                                           loc.location_id,
                                           ig.invoice_group_id
                           FROM            Capspay.Tc_Timecard_Header tch
                           INNER JOIN      Capspay.Tc_Other_Pay tco ON tco.timecard_header_id = tch.timecard_header_id
                                                                       AND tco.is_deleted = 0
                           INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                                  AND pb.is_deleted = 0
                           LEFT JOIN       Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                                     AND inv.is_deleted = 0
                           LEFT JOIN       Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                                          AND ig.is_deleted = 0
                           INNER JOIN      Capspay.Em_Occupation occ ON occ.occupation_id = tch.occupation_id
                           INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                       AND sched_occ.is_deleted = 0
                           INNER JOIN      Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = tch.project_location_id
                                                                                   AND proj_loc.is_deleted = 0
                           INNER JOIN      Capspay.Su_Location loc ON loc.location_id = proj_loc.location_id
                                                                      AND loc.is_deleted = 0
                           INNER JOIN      Capspay.Hg_Contract cont ON cont.contract_id = tch.contract_id
                                                                       AND cont.is_deleted = 0
                           INNER JOIN      Capspay.Ax_Union_Local un ON un.union_local_id = tch.union_local_id
                                                                        AND un.is_deleted = 0
                           INNER JOIN      Capspay.As_Other_Pay_Definition other_pay_def ON other_pay_def.other_pay_definition_id = tco.other_pay_definition_id
                                                                                            AND other_pay_def.is_deleted = 0
                           LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                                   AND tch_tk.is_deleted = 0
                           LEFT OUTER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                                      AND ps.is_deleted = 0
                           WHERE           tch.is_deleted = 0
                                           AND ig.invoice_group_id = @P_Invoice_Group_Id
                                           AND isnull(tch.timecard_type_id, 0) != 5) AS a
          LEFT OUTER JOIN Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_gross_id = a.timecard_gross_id

          CREATE CLUSTERED INDEX Pk_#tmp_gross_lines
            ON #tmp_gross_lines(rownum)

          CREATE INDEX Ix_#tmp_gross_lines_timecard_header_id
            ON #tmp_gross_lines(timecard_header_id)
            Include (Work_zone, Work_day_num, Is_on_prod, Work_status, Work_start_date, Occ_code, Timecard_gross_id, Tk1_val, Pay_amount, Contract_id, Union_local_id, Schedule_occupation_id,
          Is_fringeable,
          Timecard_expense_id, Benefit_hourly_scale_rate, Hourly_scale_rate)

          CREATE INDEX Ix_#tmp_gross_lines_pay_amount
            ON #tmp_gross_lines(pay_amount)

          CREATE INDEX Ix_#tmp_gross_lines_schedule_occupation_id
            ON #tmp_gross_lines(schedule_occupation_id)

          CREATE INDEX Ix_#tmp_gross_lines_work_start_date
            ON #tmp_gross_lines(work_start_date)

          CREATE INDEX Ix_#tmp_gross_lines_work_end_date
            ON #tmp_gross_lines(work_end_date)

          CREATE INDEX Ix_#tmp_gross_lines_occupation_id
            ON #tmp_gross_lines(occupation_id)

          CREATE INDEX Ix_#tmp_gross_lines_is_fringeable
            ON #tmp_gross_lines(is_fringeable)

          CREATE INDEX Ix_#tmp_gross_lines_work_status
            ON #tmp_gross_lines(work_status)

          CREATE INDEX Ix_#tmp_gross_lines_contract_id
            ON #tmp_gross_lines(contract_id)

          /*Update denormalized columns on Pay Sheets
            Check for execute invoice    
            Check whether all employees has gross amount or not*/
          SELECT     TOP(1) @V_Tc_Count1 = COUNT(sheet.pay_sheet_id)
          FROM       Capspay.Pr_Invoice_Group ig
          INNER JOIN Capspay.Ps_Pay_Sheet sheet ON sheet.invoice_group_id = ig.invoice_group_id
                                                   AND sheet.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = sheet.pay_sheet_id
                                                       AND tch.is_deleted = 0
          INNER JOIN #tmp_gross_lines tcg ON tcg.timecard_header_id = tch.timecard_header_id
          WHERE      ig.invoice_group_id = @P_Invoice_Group_Id
          GROUP      BY
            sheet.pay_sheet_id
          HAVING
            SUM(tcg.pay_amount) >= 1

          -- Check whether any employees paid using non executive occupation or job title 
          SELECT     TOP(1) @V_Executive_Count = COUNT(sheet.pay_sheet_id)
          FROM       Capspay.Pr_Invoice_Group ig
          INNER JOIN Capspay.Ps_Pay_Sheet sheet ON sheet.invoice_group_id = ig.invoice_group_id
                                                   AND sheet.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = sheet.pay_sheet_id
                                                       AND tch.is_deleted = 0
          INNER JOIN #tmp_gross_lines tcg ON tcg.timecard_header_id = tch.timecard_header_id
          INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = tcg.schedule_occupation_id
                                                                 AND sched_occ.is_deleted = 0
                                                                 AND sched_occ.is_executive = 0
          WHERE      ig.invoice_group_id = @P_Invoice_Group_Id
          GROUP      BY
            sheet.pay_sheet_id,
            sched_occ.is_executive

          IF @V_Executive_Count IS NULL
            SET @V_Executive_Count = 0

          -- all employees in the invoice has executive occupations and all are paying more than 10000, then mark invoice group as EXECUTIVE invoice.
          IF @V_Executive_Count = 0
             AND @V_Tc_Count1 >= 1
            SET @V_Is_Executive = 1

          UPDATE Capspay.Pr_Invoice_Group
          SET    is_executive_pay = @V_Is_Executive
          WHERE  invoice_group_id = @P_Invoice_Group_Id

          IF OBJECT_ID('tempdb..#tmp_invg_paysheets_adjust_1') IS NOT NULL
            DROP TABLE #tmp_invg_paysheets_adjust_1 -- Ticket --2997 & 3117

          SELECT     DISTINCT
                     ps.pay_sheet_id,
                     CASE
                       WHEN tcha.is_adjust_orig_geocode = 1 THEN
                         COALESCE(ig_adj_from.pay_date, ig.pay_date)
                       ELSE
                         ig.pay_date
                     END AS origAddressPayDate,
                     CASE
                       WHEN tcha.is_adjust_orig_fed_state_w4 = 1 THEN
                         COALESCE(ig_adj_from.pay_date, ig.pay_date)
                       ELSE
                         ig.pay_date
                     END AS origW4PayDate
          INTO       #tmp_invg_paysheets_adjust_1
          FROM       Capspay.Pr_Invoice_Group ig
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                AND ig.invoice_group_id = @P_Invoice_Group_Id
                                                AND ps.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                       AND tch.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_adjustment_id = tch.timecard_header_id
                                                                   AND tcha.is_deleted = 0
                                                                   AND tch.timecard_header_adjusted_from_id IS NOT NULL
          INNER JOIN Capspay.Tc_Timecard_Header tch_adj_from ON tch.timecard_header_adjusted_from_id = tch_adj_from.timecard_header_id
                                                                AND tch_adj_from.is_deleted = 0
          INNER JOIN Capspay.Ps_Pay_Sheet ps_adj_from ON tch_adj_from.pay_sheet_id = ps_adj_from.pay_sheet_id
                                                         AND ps_adj_from.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice_Group ig_adj_from ON ps_adj_from.invoice_group_id = ig_adj_from.invoice_group_id
                                                             AND ig_adj_from.is_sent_to_accounting = 1
                                                             AND ig_adj_from.is_deleted = 0

          IF OBJECT_ID('tempdb..#zz_invg_paysheets') IS NOT NULL
            DROP TABLE #zz_invg_paysheets

          SELECT          ps.pay_sheet_id,
                          CASE
                            WHEN emp.employee_type_id = 2
                                 AND emp.eor_loan_out_corp_id IS NOT NULL THEN
                              concat(COALESCE(loan_out_corp.corp_name, '**missing LOC name**'), ' /FSO ', emp_m.first_name, (CASE
                                                                                                                               WHEN COALESCE(emp_m.middle_initial, '') <> '' THEN
                                                                                                                                 concat(' ', emp_m.middle_initial)
                                                                                                                               ELSE
                                                                                                                                 ''
                                                                                                                             END), ' ', emp_m.last_name)
                            ELSE
                              concat(emp_m.first_name, (CASE
                                                          WHEN COALESCE(emp_m.middle_initial, '') <> '' THEN
                                                            concat(' ', emp_m.middle_initial)
                                                          ELSE
                                                            ''
                                                        END), ' ', emp_m.last_name)
                          END AS payee,
                          emp.employee_type_id,
                          emp.is_pay_to_agent,
                          emp_m.ssn,
                          emp_m.first_name,
                          emp_m.last_name,
                          emp_m.middle_initial,
                          emp.agent_id,
                          emp.eor_loan_out_corp_id,
                          emp.pay_frequency,
                          w4.eor_employee_w4_fed_id,
                          w4.origw4paydate,
                          res.eor_employee_address_id AS eor_employee_address_res_id,
                          res.origaddresspaydate,
                          emp_addr_mail.eor_employee_address_id AS eor_employee_address_mail_id
          INTO            #zz_invg_paysheets
          FROM            Capspay.Ps_Pay_Sheet ps
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
                                                         AND ps.is_deleted = 0
                                                         AND ps.invoice_group_id = @P_Invoice_Group_Id
          INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                  AND emp_m.is_deleted = 0
          LEFT OUTER JOIN Capspay.Eo_Eor_Loan_Out_Corp loan_out_corp ON emp.eor_loan_out_corp_id = loan_out_corp.eor_loan_out_corp_id
                                                                        AND loan_out_corp.is_deleted = 0
          LEFT OUTER JOIN Capspay.Ax_Agent agent ON agent.agent_id = emp.agent_id
                                                    AND agent.is_deleted = 0
          LEFT OUTER JOIN(SELECT          ps.eor_employee_id,
                                          MAX(emp_w4_fed.eor_employee_w4_fed_id) AS eor_employee_w4_fed_id,
                                          MAX(ps_adjust1.origw4paydate) AS origW4PayDate
                          FROM            Capspay.Ps_Pay_Sheet ps
                          LEFT OUTER JOIN #tmp_invg_paysheets_adjust_1 ps_adjust1 ON ps.pay_sheet_id = ps_adjust1.pay_sheet_id
                          INNER JOIN      Capspay.Eo_Eor_Employee_W4_Fed emp_w4_fed ON ps.eor_employee_id = emp_w4_fed.eor_employee_id
                                                                                       AND ps.is_deleted = 0
                                                                                       AND emp_w4_fed.is_deleted = 0
                          WHERE           ps.invoice_group_id = @P_Invoice_Group_Id
                                          AND COALESCE(ps_adjust1.origw4paydate, emp_w4_fed.effective_date) >= CAST(emp_w4_fed.effective_date AS DATE)
                          GROUP           BY
                           ps.eor_employee_id) w4 ON ps.eor_employee_id = w4.eor_employee_id
          LEFT OUTER JOIN(SELECT          ps.eor_employee_id,
                                          MAX(emp_addr.eor_employee_address_id) AS eor_employee_address_id,
                                          MAX(ps_adjust2.origaddresspaydate) AS origAddressPayDate
                          FROM            Capspay.Ps_Pay_Sheet ps
                          LEFT OUTER JOIN #tmp_invg_paysheets_adjust_1 ps_adjust2 ON ps.pay_sheet_id = ps_adjust2.pay_sheet_id
                          INNER JOIN      Capspay.Eo_Eor_Employee_Address emp_addr ON ps.eor_employee_id = emp_addr.eor_employee_id
                                                                                      AND ps.is_deleted = 0
                                                                                      AND emp_addr.is_deleted = 0
                                                                                      AND emp_addr.addr_type = 'P'
                          WHERE           ps.invoice_group_id = @P_Invoice_Group_Id
                                          AND COALESCE(ps_adjust2.origaddresspaydate, emp_addr.effective_date) >= CAST(emp_addr.effective_date AS DATE)
                          GROUP           BY
                           ps.eor_employee_id) res ON ps.eor_employee_id = res.eor_employee_id
          LEFT OUTER JOIN(SELECT          ps.eor_employee_id,
                                          MAX(emp_addr.eor_employee_address_id) AS eor_employee_address_id
                          FROM            Capspay.Ps_Pay_Sheet ps
                          LEFT OUTER JOIN #tmp_invg_paysheets_adjust_1 ps_adjust3 ON ps.pay_sheet_id = ps_adjust3.pay_sheet_id
                          INNER JOIN      Capspay.Eo_Eor_Employee_Address emp_addr ON ps.eor_employee_id = emp_addr.eor_employee_id
                                                                                      AND ps.is_deleted = 0
                                                                                      AND emp_addr.is_deleted = 0
                                                                                      AND emp_addr.addr_type = 'M'
                          WHERE           ps.invoice_group_id = @P_Invoice_Group_Id
                                          AND COALESCE(ps_adjust3.origaddresspaydate, emp_addr.effective_date) >= CAST(emp_addr.effective_date AS DATE)
                          GROUP           BY
                           ps.eor_employee_id) mail ON ps.eor_employee_id = mail.eor_employee_id
          LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Address emp_addr_mail ON emp_addr_mail.eor_employee_address_id = mail.eor_employee_address_id
                                                                           AND emp_addr_mail.is_mailing_active = 1
          WHERE           ps.invoice_group_id = @P_Invoice_Group_Id

          --update denormalized columns
          UPDATE Capspay.Ps_Pay_Sheet
          SET    payee = x1.payee,
                 employee_type_id = x1.employee_type_id,
                 is_pay_to_agent = x1.is_pay_to_agent,
                 ssn = x1.ssn,
                 first_name = x1.first_name,
                 last_name = x1.last_name,
                 middle_initial = x1.middle_initial,
                 agent_id = x1.agent_id,
                 eor_loan_out_corp_id = x1.eor_loan_out_corp_id,
                 pay_frequency = x1.pay_frequency,
                 eor_employee_w4_fed_id = x1.eor_employee_w4_fed_id,
                 eor_employee_address_res_id = x1.eor_employee_address_res_id,
                 state_w4_effective_date = CASE
                                             WHEN x1.origw4paydate < ps2.pay_date THEN
                                               x1.origw4paydate
                                             ELSE
                                               NULL
                                           END,
                 eor_employee_address_mail_id = x1.eor_employee_address_mail_id
          FROM   Capspay.Ps_Pay_Sheet ps2,
                 #zz_invg_paysheets x1
          WHERE  ps2.pay_sheet_id = x1.pay_sheet_id

          IF OBJECT_ID('tempdb..#tmp_invg_paysheets_adjust_1') IS NOT NULL
            DROP TABLE #tmp_invg_paysheets_adjust_1

          IF OBJECT_ID('tempdb..#zz_invg_paysheets') IS NOT NULL
            DROP TABLE #zz_invg_paysheets;

          /* Adjustment inside "Week" Window (or no longer a Minor or Force MTF Refund) - START								-- Ticket --2389 - PS 6/2/2014
             OK to write negative CapsPay.Ps_DeductionS for Garnishments and MTFs*/
          INSERT INTO Capspay.Ps_Deduction
                      (pay_sheet_id,
                       eor_employee_garnishment_id,
                       eor_employee_minor_trust_fund_id,
                       deduction_date,
                       amount,
                       calc_by,
                       amount_calculated_on,
                       is_not_taken,
                       is_deleted,
                       update_count,
                       created_on,
                       updated_on,
                       updated_by)
          SELECT          sel.pay_sheet_id,
                          pd.eor_employee_garnishment_id,
                          pd.eor_employee_minor_trust_fund_id,
                          pd.deduction_date,
                          SUM(pd.amount) * -1 AS amount,
                          pd.calc_by,
                          SUM(pd.amount_calculated_on) * -1 AS calculated_on,
                          0 AS is_not_taken,
                          0 AS Deleted,
                          0 AS update_count,
                          GETDATE() AS create_datetime,
                          GETDATE() AS update_datetime,
                          @P_User_Id AS update_user
          --sel.pay_sheet_id_old AS Pay_Sheet_Void_Id
          FROM            Capspay.Ps_Deduction pd
          INNER JOIN      (SELECT     DISTINCT
                                      ps.invoice_group_id,
                                      ig.pay_date AS adj_pay_date,
                                      igold.pay_date AS orig_pay_date,
                                      ps.pay_sheet_id,
                                      emp_m.birth_date,
                                      CASE
                                        WHEN emp.pay_frequency = 'D' THEN
                                          tch_old.work_period_d
                                        WHEN emp.pay_frequency = 'W' THEN
                                          tch_old.work_period_w
                                        WHEN emp.pay_frequency = 'BW' THEN
                                          tch_old.work_period_bw
                                        WHEN emp.pay_frequency = 'SM' THEN
                                          tch_old.work_period_sm
                                        WHEN emp.pay_frequency = 'M' THEN
                                          tch_old.work_period_m
                                        WHEN emp.pay_frequency = 'Q' THEN
                                          tch_old.work_period_q
                                        WHEN emp.pay_frequency = 'SA' THEN
                                          tch_old.work_period_sa
                                        WHEN emp.pay_frequency = 'A' THEN
                                          tch_old.work_period_a
                                        ELSE
                                          tch_old.work_period_w
                                      END AS work_period,
                                      tcha.is_force_mtf_refund AS is_force_mtf_refund,-- CR --2773 --PS 6/18/2014
                                      tch_old.pay_sheet_id AS pay_sheet_id_old
                           FROM       Capspay.Tc_Timecard_Header tch
                           INNER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_adjustment_id = tch.timecard_header_id
                                                                                    AND tcha.is_deleted = 0
                           INNER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                                 AND ps.is_deleted = 0
                           INNER JOIN Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                                     AND ig.is_deleted = 0
                           INNER JOIN Capspay.Tc_Timecard_Header tch_old ON tch_old.timecard_header_id = tch.timecard_header_adjusted_from_id
                                                                            AND tch_old.is_deleted = 0
                           INNER JOIN Capspay.Ps_Pay_Sheet ps_old ON tch_old.pay_sheet_id = ps_old.pay_sheet_id
                                                                     AND ps_old.is_deleted = 0
                           INNER JOIN Capspay.Pr_Invoice_Group igold ON ps_old.invoice_group_id = igold.invoice_group_id
                                                                        AND igold.is_deleted = 0
                           INNER JOIN Capspay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
                                                                     AND emp.is_deleted = 0
                           INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                              AND emp_m.is_deleted = 0
                           WHERE      ps.invoice_group_id = @P_Invoice_Group_Id
                                      AND tch.is_deleted = 0
                                      AND tcha.is_negative_adjustment = 1
                                      AND tcha.is_check_reissue = 0) sel ON sel.pay_sheet_id_old = pd.pay_sheet_id -- AND sel.idPay_Card_Old = pd.idPay_Card_Void
          LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Minor_Trust_Fund mtf ON pd.eor_employee_minor_trust_fund_id = mtf.eor_employee_minor_trust_fund_id
          LEFT OUTER JOIN Capspay.Su_Minor_Trust wlookup ON mtf.state = wlookup.state
          LEFT OUTER JOIN Capspay.Ps_Deduction psdnew ON sel.pay_sheet_id = psdnew.pay_sheet_id
                                                         AND (pd.eor_employee_garnishment_id = psdnew.eor_employee_garnishment_id
                                                               OR pd.eor_employee_minor_trust_fund_id = psdnew.eor_employee_minor_trust_fund_id)
                                                         AND psdnew.is_deleted = 0
          WHERE           pd.is_deleted = 0
                          AND (pd.eor_employee_garnishment_id IS NOT NULL
                                OR pd.eor_employee_minor_trust_fund_id IS NOT NULL)
                          AND ((DATEDIFF(Day, sel.adj_pay_date, sel.orig_pay_date) >= 0
                                AND DATEDIFF(Day, sel.adj_pay_date, sel.orig_pay_date) <= 6
                                AND DATEPART(Dw, sel.adj_pay_date) >= DATEPART(Dw, sel.orig_pay_date)
                                AND DATEDIFF(Day, CONVERT(DATE, GETDATE()), sel.orig_pay_date) >= 0
                                AND DATEDIFF(Day, CONVERT(DATE, GETDATE()), sel.orig_pay_date) <= 6
                                AND DATEPART(Dw, GETDATE()) >= DATEPART(Dw, sel.orig_pay_date))
                                OR (pd.eor_employee_minor_trust_fund_id IS NOT NULL
                                    AND (DATEADD(Year, COALESCE(wlookup.cutoff_age, 18), sel.birth_date) <= sel.adj_pay_date
                                          -- For MTF always create negative row if Employee is at or over the cut-off age (usually 18)
                                          OR sel.is_force_mtf_refund = 1))) -- or MTF Refund is being Forced			-- CR --2773 --PS 6/18/2014
                          AND psdnew.ps_deduction_id IS NULL
          GROUP           BY
            sel.pay_sheet_id,
            pd.eor_employee_garnishment_id,
            pd.eor_employee_minor_trust_fund_id,
            pd.deduction_date,
            pd.calc_by,
            sel.pay_sheet_id_old
          ORDER           BY
            sel.pay_sheet_id

          -- consolidate all error message and insert into temp table.
          IF OBJECT_ID('tempdb..#tmp_invalid_timecards') IS NOT NULL
            DROP TABLE #tmp_invalid_timecards

          CREATE TABLE #tmp_invalid_timecards
            (
               invoice_group_id   BIGINT,
               batch_id           BIGINT,
               timecard_header_id BIGINT,
               eor_employee_id    BIGINT,
               process_type       VARCHAR(10),
               severity           VARCHAR(2),
               err_message        VARCHAR(255)
            )

          SELECT     Emp_m.ssn,
                     Emp_m.first_name,
                     Emp_m.last_name,
                     invoice_group_id,
                     SUM(tcg.pay_amount) AS gross,
                     SUM(iif(ded_type.deduction_type = 'CANADA', tc_ded.amount, 0)) AS ded_amount,
                     tch.is_cfwt_exempt
          INTO       #tmp_canada_deductions
          FROM       #tmp_gross_lines tcg
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
                                                       AND tch.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tcg.eor_employee_id
                                                    AND emp.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                             AND emp_m.is_deleted = 0
          INNER JOIN Capspay.Su_Location loc ON loc.location_id = tcg.location_id
                                                AND loc.is_deleted = 0
          LEFT JOIN  Capspay.Tc_Timecard_Deduction tc_ded ON tc_ded.timecard_header_id = tch.timecard_header_id
                                                             AND tc_ded.is_deleted = 0
          LEFT JOIN  Capspay.Pr_Deduction_Type ded_type ON ded_type.deduction_type_id = tc_ded.deduction_type_id
                                                           AND ded_type.is_deleted = 0
          WHERE      loc.country = 'CA'
                     AND tcg.is_taxable = 1
          GROUP      BY
            Emp_m.ssn,
            Emp_m.first_name,
            Emp_m.last_name,
            invoice_group_id,
            tch.is_cfwt_exempt

          --missing canada taxes
          INSERT INTO Capspay.Pr_Invoice_Messages
                      (invoice_id,
                       invoice_sheet_id,
                       message_type,-- AS Process_Type,
                       [message],-- AS compute_msg,
                       is_deleted,-- AS Deleted,
                       created_on,
                       created_by,
                       invoice_group_id,
                       severity)
          SELECT NULL AS Invoice_id,
                 NULL AS Invoice_sheet_id,
                 'GTN' AS Message_type,
                 'Employee -' + ssn + ' - ' + first_name + ' '
                 + last_name
                 + ' should have Canada deductions.' AS [Message],
                 0 AS Deleted,
                 GETDATE() AS Created_on,
                 @P_User_Id AS Created_by,
                 invoice_group_id,
                 'E' AS Severity
          FROM   #tmp_canada_deductions
          WHERE  isnull(gross, 0) > 0
                 AND isnull(ded_amount, 0) = 0
                 AND isnull(is_cfwt_exempt, 0) = 0

          --canada taxes exempt
          INSERT INTO Capspay.Pr_Invoice_Messages
                      (invoice_id,
                       invoice_sheet_id,
                       message_type,-- AS Process_Type,
                       [message],-- AS compute_msg,
                       is_deleted,-- AS Deleted,
                       created_on,
                       created_by,
                       invoice_group_id,
                       severity)
          SELECT DISTINCT
                 NULL AS Invoice_id,
                 NULL AS Invoice_sheet_id,
                 'GTN' AS Message_type,
                 'Employee -' + ssn + ' - ' + first_name + ' '
                 + last_name
                 + ' is exempt from Canada taxes, please remove Canada deductions.";' AS [Message],
                 0 AS Deleted,
                 GETDATE() AS Created_on,
                 @P_User_Id AS Created_by,
                 invoice_group_id,
                 'E' AS Severity
          FROM   #tmp_canada_deductions
          WHERE  isnull(gross, 0) > 0
                 AND isnull(ded_amount, 0) > 0
                 AND isnull(is_cfwt_exempt, 0) = 1

          --#6486 Check for canada deductions in corporation timecard
          INSERT INTO Capspay.Pr_Invoice_Messages
                      (invoice_id,
                       invoice_sheet_id,
                       message_type,-- AS Process_Type,
                       [message],-- AS compute_msg,
                       is_deleted,-- AS Deleted,
                       created_on,
                       created_by,
                       invoice_group_id,
                       severity)
          SELECT     NULL AS Invoice_id,
                     NULL AS Invoice_sheet_id,
                     'GTN' AS Message_type,
                     'There should be no Canada deductions in corporation timecard' AS [Message],
                     0 AS Deleted,
                     GETDATE() AS Created_on,
                     @P_User_Id AS Created_by,
                     @P_Invoice_Group_Id,
                     'E' AS Severity
          FROM       Capspay.Ps_Pay_Sheet ps
          INNER JOIN Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                    AND ig.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                       AND tch.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Deduction tc_ded ON tc_ded.timecard_header_id = tch.timecard_header_id
                                                             AND tc_ded.is_deleted = 0
          INNER JOIN Capspay.Pr_Deduction_Type ded_type ON ded_type.deduction_type_id = tc_ded.deduction_type_id
                                                           AND ded_type.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = ps.eor_employee_id
                                                    AND emp.is_deleted = 0
          WHERE      ded_type.deduction_class_id = 13
                     AND emp.employee_type_id = 2
                     AND ig.invoice_group_id = @P_Invoice_Group_Id

          IF EXISTS (SELECT 1
                     FROM   Capspay.Pr_Invoice_Messages
                     WHERE  invoice_group_id = @P_Invoice_Group_Id
                            AND is_deleted = 0
                            AND ([message] = 'There should be no Canada deductions in corporation timecard'))
            BEGIN
                SET @V_Bad_Rows=1

                GOTO Bad_rows
            END

          /* Adjustment inside "Week" Window (or no longer a Minor) - End
               Check Invoice Date*/
          INSERT INTO Capspay.Pr_Invoice_Messages
                      (invoice_id,
                       invoice_sheet_id,
                       message_type,-- AS Process_Type,
                       [message],-- AS compute_msg,
                       is_deleted,-- AS Deleted,
                       created_on,
                       created_by,
                       invoice_group_id,
                       severity)
          SELECT NULL AS Invoice_id,
                 NULL AS Invoice_sheet_id,
                 'GTN' AS Message_type,
                 'Invoice Date cannot be back-dated or more than 7 days in the future or in a Month other than the current Month' AS [Message],
                 0 AS Deleted,
                 GETDATE() AS Created_on,
                 @P_User_Id AS Created_by,
                 @P_Invoice_Group_Id,
                 'E' AS Severity
          FROM   Capspay.Pr_Invoice_Group ig
          WHERE  ig.invoice_group_id = @P_Invoice_Group_Id
                 AND ((DATEDIFF(Day, ig.pay_date, GETDATE()) < 0
                        OR DATEDIFF(Day, ig.pay_date, GETDATE()) > 7)
                       OR (MONTH(ig.pay_date) != MONTH(GETDATE())))

          SELECT @V_Bad_Rows = COUNT(invoice_group_id)
          FROM   #tmp_invalid_timecards
          WHERE  process_type = 'GTN'
                 AND severity = 'E'

          IF @V_Bad_Rows > 0
            BEGIN
                SET @P_Proc_Return_Code = -1
                SET @V_Message = 'Pre GTN Validation Error.'

                RETURN
            END

          INSERT INTO #tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT     DISTINCT
                     ig.invoice_group_id,
                     0,
                     tch.timecard_header_id,
                     emp.eor_employee_id,
                     'GTN',
                     'E',
                     ' employee''s NRA status has been expired.'
          FROM       Capspay.Pr_Invoice_Group ig
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                AND ig.invoice_group_id = @P_Invoice_Group_Id
                                                AND ps.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
                                                    AND @V_Ig_Eor = emp.eor_id
                                                    AND emp.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                             AND emp_m.is_deleted = 0
          INNER JOIN Capspay.Aa_Employee_Type emp_type ON emp_type.employee_type_id = emp.employee_type_id
                                                          AND emp_type.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                       AND tch.is_deleted = 0
          INNER JOIN #tmp_gross_lines tcg ON tcg.timecard_header_id = tch.timecard_header_id
          WHERE      emp_type.employee_type LIKE 'NRA%'
                     AND ((emp_m.nra_expiry_date IS NULL)
                           OR (emp_m.nra_expiry_date < tcg.work_start_date))

          -- Employee with payroll after Adjustment started
          INSERT INTO #tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT     ig.invoice_group_id,
                     0,
                     tch.timecard_header_id,
                     emp.eor_employee_id,
                     'GTN',
                     'E',
                     concat(' has had payroll (Inv. Grp. - ', ig_oth.invoice_group_id,
                     ') since this Adjustment was processed, Unconsolidate the Invoice Group, and re-run Pre-Invoicing when the other payroll has been completed')
          FROM       Capspay.Pr_Invoice_Group ig
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                AND ig.invoice_group_id = @P_Invoice_Group_Id
                                                AND ps.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
                                                    AND @V_Ig_Eor = emp.eor_id
                                                    AND emp.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                       AND tch.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_adjustment_id = tch.timecard_header_id
                                                                   AND tcha.is_deleted = 0
                                                                   AND isnull(tcha.is_negative_adjustment, 0) = 1
                                                                   AND tch.timecard_header_adjusted_from_id IS NOT NULL
                                                                   AND tch.is_deleted = 0
          INNER JOIN Capspay.Ps_Pay_Sheet ps_oth ON ps.eor_employee_id = ps_oth.eor_employee_id
                                                    AND ps.invoice_group_id != ps_oth.invoice_group_id
                                                    AND ps_oth.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice_Group ig_oth ON ps_oth.invoice_group_id = ig_oth.invoice_group_id
                                                        AND ig_oth.is_finalized = 1
                                                        AND (ig_oth.finalized_date > ig.created_on
                                                              OR ig_oth.is_sent_to_accounting = 0
                                                              OR (ig_oth.is_sent_to_accounting = 1
                                                                  AND ig_oth.updated_on > ig.created_on))
                                                        AND ig_oth.is_deleted = 0
          WHERE      ig.is_deleted = 0
                     AND @P_Is_Finalizing = 1
          GROUP      BY
            emp.eor_employee_id,
            ig_oth.invoice_group_id,
            ig.invoice_group_id,
            tch.timecard_header_id

          /*Check Invoice Date
             Check for Adjustments outside the "Weekly Window" that have Garnishments and/or MTFs - -- Ticket --2389 - PS 6/3/2014*/
          INSERT INTO #tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT          ig.invoice_group_id,
                          0,
                          tch.timecard_header_id,
                          emp.eor_employee_id,
                          'GTN',
                          'E',
                          ' has a Garnishment and/or MTF refund but is outside the Weekly Window, Unconsolidate the Invoice Group and re-run Pre-Invoicing'
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                     AND ig.invoice_group_id = @P_Invoice_Group_Id
                                                     AND ps.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
                                                         AND @V_Ig_Eor = emp.eor_id
                                                         AND emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                  AND emp_m.is_deleted = 0
          INNER JOIN      Capspay.Ps_Deduction pd ON ps.pay_sheet_id = pd.pay_sheet_id
                                                     --AND pd.pay_sheet_void_id IS NOT NULL
                                                     AND pd.amount < 0.00
                                                     AND pd.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                            AND tch.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_adjustment_id = tch.timecard_header_id
                                                                        AND isnull(tcha.is_negative_adjustment, 0) = 1
                                                                        AND tch.timecard_header_adjusted_from_id IS NOT NULL
                                                                        AND tcha.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch_old ON tch.timecard_header_adjusted_from_id = tch_old.timecard_header_id
                                                                AND tch.is_deleted = 0
          INNER JOIN      Capspay.Ps_Pay_Sheet ps_old ON tch_old.pay_sheet_id = ps_old.pay_sheet_id
                                                         AND ps_old.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice_Group ig_old ON ps_old.invoice_group_id = ig_old.invoice_group_id
                                                             AND ig_old.is_deleted = 0
          LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Minor_Trust_Fund mtf ON pd.eor_employee_minor_trust_fund_id = mtf.eor_employee_minor_trust_fund_id
          LEFT OUTER JOIN Capspay.Su_Minor_Trust wlookup ON mtf.state = wlookup.state
          WHERE           ig.is_deleted = 0
                          AND (DATEDIFF(Day, ig.pay_date, ig_old.pay_date) > 6
                                OR DATEDIFF(Day, ig.pay_date, ig_old.pay_date) < 0
                                OR DATEPART(Dw, ig.pay_date) < DATEPART(Dw, ig_old.pay_date)
                                OR DATEDIFF(Day, CONVERT(DATE, GETDATE()), ig_old.pay_date) > 6
                                OR DATEDIFF(Day, CONVERT(DATE, GETDATE()), ig_old.pay_date) < 0
                                OR DATEPART(Dw, GETDATE()) < DATEPART(Dw, ig_old.pay_date))
                          AND (pd.eor_employee_minor_trust_fund_id IS NULL
                                OR (DATEADD(Year, COALESCE(wlookup.cutoff_age, 18), emp_m.birth_date) >= ig.pay_date -- and for MTF - Employee is under the cut-off age (usually 18)
                                    AND tcha.is_force_mtf_refund = 0)) -- and MTF Refund is not being Forced			-- CR --2773 --PS 6/18/2014
          GROUP           BY
            emp.eor_employee_id,
            ig.invoice_group_id,
            tch.timecard_header_id

          /*Check for Adjustments inside the "Weekly Window" that have Garnishments and/or MTFs 
          but don't have negative CapsPay.Ps_Deductions (should be very rare) - -- Ticket --2389 - PS 6/3/2014*/
          INSERT INTO #tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT          ig.invoice_group_id,
                          0,
                          tch.timecard_header_id,
                          emp.eor_employee_id,
                          'GTN',
                          'E',
                          ' has a Garnishment and/or MTF that is inside the Weekly Window without a corresponding refund, Unconsolidate the Invoice Group and re-run Pre-Invoicing'
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                     AND ig.invoice_group_id = @P_Invoice_Group_Id
                                                     AND ps.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
                                                         AND @V_Ig_Eor = emp.eor_id
                                                         AND emp.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                            AND tch.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Deduction tc_ded ON tch.timecard_header_id = tc_ded.timecard_header_id
                                                                  AND (tc_ded.eor_employee_garnishment_id IS NOT NULL
                                                                        OR tc_ded.eor_employee_minor_trust_fund_id IS NOT NULL)
                                                                  AND tc_ded.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_adjustment_id = tch.timecard_header_id
                                                                        AND isnull(tcha.is_negative_adjustment, 0) = 1
                                                                        AND tch.timecard_header_adjusted_from_id IS NOT NULL
                                                                        AND tcha.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch_old ON tch.timecard_header_adjusted_from_id = tch_old.timecard_header_id
                                                                AND tch.is_deleted = 0
          INNER JOIN      Capspay.Ps_Pay_Sheet ps_old ON tch_old.pay_sheet_id = ps_old.pay_sheet_id
                                                         AND ps_old.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice_Group ig_old ON ps_old.invoice_group_id = ig_old.invoice_group_id
                                                             AND ig_old.is_deleted = 0
          WHERE           ig.is_deleted = 0
                          AND tc_ded.timecard_deduction_id IS NOT NULL
                          AND DATEDIFF(Day, ig.pay_date, ig_old.pay_date) >= 0
                          AND DATEDIFF(Day, ig.pay_date, ig_old.pay_date) <= 6
                          AND DATEPART(Dw, ig.pay_date) >= DATEPART(Dw, ig_old.pay_date)
                          AND DATEDIFF(Day, CONVERT(DATE, GETDATE()), ig_old.pay_date) >= 0
                          AND DATEDIFF(Day, CONVERT(DATE, GETDATE()), ig_old.pay_date) <= 6
                          AND DATEPART(Dw, GETDATE()) >= DATEPART(Dw, ig_old.pay_date)
          GROUP           BY
            emp.eor_employee_id,
            ig.invoice_group_id,
            tch.timecard_header_id

          --  Check for missing eor_employee_id
          INSERT INTO #tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT     ig.invoice_group_id,
                     0,
                     tch.timecard_header_id,
                     cl_emp.eor_employee_id,
                     'GTN',
                     'E',
                     concat(' is not matched to an eor_employee in batch ', pb.batch_id)
          FROM       Capspay.Pr_Invoice_Group ig
          INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                               AND inv.is_deleted = 0
                                               AND ig.is_deleted = 0
                                               AND ig.invoice_group_id = @P_Invoice_Group_Id
          INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                            AND pb.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                       AND tch.is_deleted = 0
                                                       AND tch.timecard_header_adjusted_from_id IS NULL
          INNER JOIN Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
                                                             AND proj_emp.is_deleted = 0
          INNER JOIN Capspay.Em_Employee cl_emp ON proj_emp.employee_id = cl_emp.employee_id
                                                   AND cl_emp.is_deleted = 0
          WHERE      cl_emp.eor_employee_id IS NULL
          GROUP      BY
            cl_emp.eor_employee_id,
            ig.invoice_group_id,
            pb.batch_id,
            tch.timecard_header_id

          -- Check for bad status
          INSERT INTO #tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT          ig.invoice_group_id,
                          0,
                          tch.timecard_header_id,
                          emp.eor_employee_id,
                          'GTN',
                          'E',
                          ' is deleted or does not have a valid status'
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                                  AND cl.is_deleted = 0
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                     AND ps.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                                    AND inv.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice_Sheet ivs ON inv.invoice_id = ivs.invoice_id
                                                          AND ps.eor_employee_id = ivs.eor_employee_id
                                                          AND ivs.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                            AND tch.is_deleted = 0
                                                            AND tch.timecard_header_adjusted_from_id IS NULL
          INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                 AND pb.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                     AND proj.is_deleted = 0
          INNER JOIN      #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
          INNER JOIN      Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
                                                                  AND proj_emp.is_deleted = 0
          INNER JOIN      Capspay.Em_Employee cl_emp ON proj_emp.employee_id = cl_emp.employee_id
                                                        AND cl_emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = cl_emp.eor_employee_id
                                                         AND @V_Ig_Eor = emp.eor_id
          LEFT OUTER JOIN Capspay.Eo_Eor_Loan_Out_Corp corp ON emp.eor_loan_out_corp_id = corp.eor_loan_out_corp_id
          WHERE           ig.is_deleted = 0
                          AND ig.invoice_group_id = @P_Invoice_Group_Id
                          AND ((emp.is_deleted = 1)
                                OR (emp.status NOT IN('A', 'T'))
                                OR (COALESCE(corp.is_deleted, 0) = 1)
                                OR (COALESCE(corp.is_active, 1) != 1))
          GROUP           BY
            emp.eor_employee_id,
            ig.invoice_group_id,
            tch.timecard_header_id

          -- Check for bad US Permanent Resident Address
          INSERT INTO #tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT          ig.invoice_group_id,
                          0,
                          tch.timecard_header_id,
                          emp.eor_employee_id,
                          'GTN',
                          'E',
                          ' when Permanent Resident address is in the US it must be valid according to Symmetry (geo-coded) - The most common error is a bad Zip code'
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                                  AND cl.is_deleted = 0
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                     AND ps.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                                    AND inv.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                            AND tch.is_deleted = 0
                                                            AND tch.timecard_header_adjusted_from_id IS NULL
          INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                 AND pb.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                     AND proj.is_deleted = 0
          INNER JOIN      Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
                                                                  AND proj_emp.is_deleted = 0
          INNER JOIN      Capspay.Em_Employee cl_emp ON proj_emp.employee_id = cl_emp.employee_id
                                                        AND cl_emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = cl_emp.eor_employee_id
                                                         AND @V_Ig_Eor = emp.eor_id
                                                         AND emp.employee_type_id != 2
                                                         AND emp.is_deleted = 0
          LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Address paddr ON emp.eor_employee_id = paddr.eor_employee_id
                                                                   AND paddr.addr_type = 'P'
                                                                   AND paddr.is_deleted = 0
          WHERE           ig.is_deleted = 0
                          AND ig.invoice_group_id = @P_Invoice_Group_Id
                          AND (paddr.eor_employee_address_id IS NULL
                                OR (paddr.eor_employee_address_id = (SELECT TOP(1) eor_employee_address_id
                                                                     FROM   Capspay.Eo_Eor_Employee_Address t2
                                                                     WHERE  t2.eor_employee_id = emp.eor_employee_id
                                                                            AND t2.addr_type = 'P'
                                                                            AND t2.is_deleted = 0
                                                                            AND CONVERT(DATE, t2.effective_date) <= ig.pay_date
                                                                     ORDER  BY
                                                                      t2.effective_date DESC)
                                    AND paddr.country = 'US'
                                    AND paddr.addr_geocode <= ' '))
          GROUP           BY
            emp.eor_employee_id,
            ig.invoice_group_id,
            tch.timecard_header_id

          -- Check for pay_cards with bad work periods
          INSERT INTO #tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT          ig.invoice_group_id,
                          0,
                          tch.timecard_header_id,
                          emp.eor_employee_id,
                          'GTN',
                          'E',
                          ' - the timecard needs to be computed (do a batch compute)'
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                                  AND cl.is_deleted = 0
                                                  AND ig.invoice_group_id = @P_Invoice_Group_Id
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                     AND ps.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                                    AND inv.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice_Sheet ivs ON inv.invoice_id = ivs.invoice_id
                                                          AND ps.eor_employee_id = ivs.eor_employee_id
                                                          AND ivs.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                            AND tch.is_deleted = 0
                                                            AND tch.timecard_header_adjusted_from_id IS NULL
          INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                 AND pb.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                     AND proj.is_deleted = 0
          INNER JOIN      #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
                                                         AND @V_Ig_Eor = emp.eor_id
          LEFT OUTER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON tcg.schedule_occupation_id = sched_occ.schedule_occupation_id
          LEFT OUTER JOIN Capspay.Em_Occupation occ ON tcg.occupation_id = occ.occupation_id
          WHERE           ig.is_deleted = 0
                          AND ig.invoice_group_id = @P_Invoice_Group_Id
                          AND LEN(COALESCE(tch.work_period_w, '')) < 6
                          AND isnull(tch.timecard_type_id, 0) <> 5
          GROUP           BY
            emp.eor_employee_id,
            ig.invoice_group_id,
            tch.timecard_header_id

          -- Check for eor-employees in other running IGs
          INSERT INTO #tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT     ig.invoice_group_id,
                     0,
                     tch.timecard_header_id,
                     emp.eor_employee_id,
                     'GTN',
                     'E',
                     concat(' - is in another invoice group (', MAX(psdup.invoice_group_id), ') which is running - please rerun when this is finished')
          FROM       Capspay.Pr_Invoice_Group ig
          INNER JOIN Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                             AND cl.is_deleted = 0
                                             AND ig.invoice_group_id = @P_Invoice_Group_Id
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                AND ps.is_deleted = 0
          INNER JOIN(SELECT     ps2.eor_employee_id,
                                ing2.client_id,
                                ing2.eor_id,
                                ing2.invoice_group_id
                     FROM       Capspay.Pr_Invoice_Group ing2
                     INNER JOIN Capspay.Ps_Pay_Sheet ps2 ON ing2.invoice_group_id = ps2.invoice_group_id
                                                            AND ing2.invoice_group_id != @P_Invoice_Group_Id
                                                            AND ps2.is_deleted = 0
                                                            AND ing2.is_deleted = 0
                                                            AND ing2.status = 'Running') psdup ON psdup.client_id = ig.client_id
                                                                                                  AND psdup.eor_id = @V_Ig_Eor
                                                                                                  AND psdup.eor_employee_id = ps.eor_employee_id
          INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                               AND inv.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice_Sheet ivs ON inv.invoice_id = ivs.invoice_id
                                                     AND ps.eor_employee_id = ivs.eor_employee_id
                                                     AND ivs.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                       AND tch.is_deleted = 0
                                                       AND tch.timecard_header_adjusted_from_id IS NULL
          INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                            AND pb.is_deleted = 0
          INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                AND proj.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
                                                    AND @V_Ig_Eor = emp.eor_id
          WHERE      ig.is_deleted = 0
                     AND ig.invoice_group_id = @P_Invoice_Group_Id
          GROUP      BY
            emp.eor_employee_id,
            ig.invoice_group_id,
            tch.timecard_header_id

          -- Check for eor-employees in other finalized IG without checks printed (Non COD Clients)
          INSERT INTO #tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT     ig.invoice_group_id,
                     0,
                     tch.timecard_header_id,
                     emp.eor_employee_id,
                     'GTN',
                     'E',
                     concat(' - is in another invoice group (', MAX(psdup.invoice_group_id), ') which is finalized but checks are not printed.  This can cause YTD problems')
          FROM       Capspay.Pr_Invoice_Group ig
          INNER JOIN Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                             AND ig.is_executive_pay = 0
                                             AND cl.is_deleted = 0
                                             AND ig.invoice_group_id = @P_Invoice_Group_Id
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                AND ps.is_deleted = 0
          INNER JOIN (SELECT     ps2.eor_employee_id,
                                 ing2.client_id,
                                 ing2.eor_id,
                                 ing2.invoice_group_id
                      FROM       Capspay.Pr_Invoice_Group ing2
                      INNER JOIN Capspay.Ps_Pay_Sheet ps2 ON ing2.invoice_group_id = ps2.invoice_group_id
                                                             AND ing2.invoice_group_id != @P_Invoice_Group_Id
                                                             AND @P_Is_Finalizing = 1
                                                             AND ps2.is_deleted = 0
                                                             AND ing2.is_deleted = 0
                                                             AND ing2.is_finalized = 1
                                                             AND ing2.is_checks_printed = 0) psdup ON psdup.client_id = ig.client_id
                                                                                                      AND psdup.eor_id = @V_Ig_Eor
                                                                                                      AND psdup.eor_employee_id = ps.eor_employee_id
          INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                               AND inv.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice_Sheet ivs ON inv.invoice_id = ivs.invoice_id
                                                     AND ps.eor_employee_id = ivs.eor_employee_id
                                                     AND ivs.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                       AND tch.is_deleted = 0
                                                       AND tch.timecard_header_adjusted_from_id IS NULL
          INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                            AND pb.is_deleted = 0
          INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                AND proj.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
                                                    AND @V_Ig_Eor = emp.eor_id
          WHERE      ig.is_deleted = 0
                     AND ig.invoice_group_id = @P_Invoice_Group_Id
                     AND @P_Is_Finalizing = 1
          GROUP      BY
            emp.eor_employee_id,
            ig.invoice_group_id,
            tch.timecard_header_id

          /* Check for eor-employees in other finalized IG without checks printed (COD Clients)
           2990 - PS 7/2/2014 Warning for COD Clients, Error for all other Clients*/
          INSERT INTO #tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT     ig.invoice_group_id,
                     0,
                     tch.timecard_header_id,
                     emp.eor_employee_id,
                     'GTN',
                     'W',
                     concat(' - is in another invoice group (', MAX(psdup.invoice_group_id), ') which is finalized but checks are not printed.  This can cause YTD problems')
          FROM       Capspay.Pr_Invoice_Group ig
          INNER JOIN Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                             AND ig.is_executive_pay = 0
                                             AND cl.is_deleted = 0
                                             AND ig.invoice_group_id = @P_Invoice_Group_Id
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                AND ps.is_deleted = 0
          INNER JOIN (SELECT     ps2.eor_employee_id,
                                 ing2.client_id,
                                 ing2.eor_id,
                                 ing2.invoice_group_id
                      FROM       Capspay.Pr_Invoice_Group ing2
                      INNER JOIN Capspay.Ps_Pay_Sheet ps2 ON ing2.invoice_group_id = ps2.invoice_group_id
                                                             AND ing2.invoice_group_id != @P_Invoice_Group_Id
                                                             AND @P_Is_Finalizing = 1
                                                             AND ps2.is_deleted = 0
                                                             AND ing2.is_deleted = 0
                                                             AND ing2.is_finalized = 1
                                                             AND ing2.is_checks_printed = 0) psdup ON psdup.client_id = ig.client_id
                                                                                                      AND psdup.eor_id = @V_Ig_Eor
                                                                                                      AND psdup.eor_employee_id = ps.eor_employee_id
          INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                               AND inv.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice_Sheet ivs ON inv.invoice_id = ivs.invoice_id
                                                     AND ps.eor_employee_id = ivs.eor_employee_id
                                                     AND ivs.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                       AND tch.is_deleted = 0
                                                       AND tch.timecard_header_adjusted_from_id IS NULL
          INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                            AND pb.is_deleted = 0
          INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                AND proj.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
                                                    AND @V_Ig_Eor = emp.eor_id
          WHERE      ig.is_deleted = 0
                     AND ig.invoice_group_id = @P_Invoice_Group_Id
                     AND @P_Is_Finalizing = 1
          GROUP      BY
            emp.eor_employee_id,
            ig.invoice_group_id,
            tch.timecard_header_id

          -- Check for deleted occupations
          INSERT INTO #tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT          ig.invoice_group_id,
                          0,
                          tch.timecard_header_id,
                          emp.eor_employee_id,
                          'GTN',
                          'E',
                          concat(CASE
                                   WHEN COALESCE(eo.is_deleted, 0) != 0 THEN
                                     ' - the employee-occ: '
                                   ELSE
                                     concat(' - the schedule-occ ', COALESCE(sched.schedule_code, ''), ' ')
                                 END, tcg.occ_code
                                      + ' has been deleted or is not active')
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                                  AND cl.is_deleted = 0
                                                  AND ig.invoice_group_id = @P_Invoice_Group_Id
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                     AND ps.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                                    AND inv.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice_Sheet ivs ON inv.invoice_id = ivs.invoice_id
                                                          AND ps.eor_employee_id = ivs.eor_employee_id
                                                          AND ivs.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                            AND tch.is_deleted = 0
                                                            AND tch.timecard_header_adjusted_from_id IS NULL
          INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                 AND pb.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                     AND proj.is_deleted = 0
          INNER JOIN      #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
                                                         AND @V_Ig_Eor = emp.eor_id
          LEFT OUTER JOIN Capspay.Hg_Schedule_Occupation so ON tcg.schedule_occupation_id = so.schedule_occupation_id
          LEFT OUTER JOIN Capspay.Hg_Schedule sched ON so.schedule_id = sched.schedule_id
          LEFT OUTER JOIN Capspay.Em_Occupation eo ON tcg.occupation_id = eo.occupation_id
          WHERE           ig.is_deleted = 0
                          AND ig.invoice_group_id = @P_Invoice_Group_Id
                          AND ((COALESCE(so.is_deleted, 0) != 0)
                                OR (COALESCE(so.is_active, 0) != 1)
                                OR (COALESCE(eo.is_deleted, 0) != 0))

          -- Check for bad Corporation Info
          INSERT INTO #tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT          ig.invoice_group_id,
                          0,
                          tch.timecard_header_id,
                          emp.eor_employee_id,
                          'GTN',
                          'E',
                          ' does not have valid Corporation info'
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                                  AND cl.is_deleted = 0
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                     AND ps.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                                    AND inv.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice_Sheet ivs ON inv.invoice_id = ivs.invoice_id
                                                          AND ps.eor_employee_id = ivs.eor_employee_id
                                                          AND ivs.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                            AND tch.is_deleted = 0
                                                            AND tch.timecard_header_adjusted_from_id IS NULL
          INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                 AND pb.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                     AND proj.is_deleted = 0
          INNER JOIN      #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
          INNER JOIN      Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
                                                                  AND proj_emp.is_deleted = 0
          INNER JOIN      Capspay.Em_Employee cl_emp ON proj_emp.employee_id = cl_emp.employee_id
                                                        AND cl_emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = cl_emp.eor_employee_id
                                                         AND emp.employee_type_id = 2
                                                         AND emp.status IN('A', 'T')
                                                         AND @V_Ig_Eor = emp.eor_id
                                                         AND emp.is_deleted = 0
          LEFT OUTER JOIN Capspay.Eo_Eor_Loan_Out_Corp corp ON emp.eor_loan_out_corp_id = corp.eor_loan_out_corp_id
          WHERE           ig.is_deleted = 0
                          AND ig.invoice_group_id = @P_Invoice_Group_Id
                          AND corp.corp_name IS NULL
          GROUP           BY
            emp.eor_employee_id,
            ig.invoice_group_id,
            tch.timecard_header_id

          -- Check for bad IRS Levy
          INSERT INTO #tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT     ig.invoice_group_id,
                     0,
                     tch.timecard_header_id,
                     emp.eor_employee_id,
                     'GTN',
                     'W',
                     ' has an IRS Levy with a zero exempt amount'
          FROM       Capspay.Pr_Invoice_Group ig
          INNER JOIN Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                             AND cl.is_deleted = 0
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                AND ps.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                               AND inv.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice_Sheet ivs ON inv.invoice_id = ivs.invoice_id
                                                     AND ps.eor_employee_id = ivs.eor_employee_id
                                                     AND ivs.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                       AND tch.is_deleted = 0
                                                       AND tch.timecard_header_adjusted_from_id IS NULL
          INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                            AND pb.is_deleted = 0
          INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                AND proj.is_deleted = 0
          INNER JOIN #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
          INNER JOIN Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
                                                             AND proj_emp.is_deleted = 0
          INNER JOIN Capspay.Em_Employee cl_emp ON proj_emp.employee_id = cl_emp.employee_id
                                                   AND cl_emp.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = cl_emp.eor_employee_id
                                                    AND @V_Ig_Eor = emp.eor_id
                                                    AND emp.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee_Garnishment gar ON emp.eor_employee_id = gar.eor_employee_id
                                                                AND COALESCE(gar.amt_due, 0) = 0
                                                                AND COALESCE(gar.effective_date, '2000-01-01') <= ig.pay_date
                                                                AND COALESCE(gar.expiry_date, '2099-01-01') >= ig.pay_date
                                                                AND gar.is_active = 1
                                                                AND gar.is_deleted = 0
          INNER JOIN Capspay.Pr_Garnishment_Type garn_type ON garn_type.garnishment_type_id = gar.garnishment_type_id
                                                              AND garn_type.is_deleted = 0
                                                              AND garn_type.garnishment_type = 'IRS_LEVY'
          WHERE      ig.is_deleted = 0
                     AND ig.invoice_group_id = @P_Invoice_Group_Id
          GROUP      BY
            emp.eor_employee_id,
            ig.invoice_group_id,
            tch.timecard_header_id

          -- Check for no assigned Fringe
          INSERT INTO #tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT          ig.invoice_group_id,
                          0,
                          tch.timecard_header_id,
                          emp.eor_employee_id,
                          'GTN',
                          'E',
                          ' does not have an assigned Fringe'
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                                  AND cl.is_deleted = 0
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                     AND ps.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                                    AND inv.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice_Sheet ivs ON inv.invoice_id = ivs.invoice_id
                                                          AND ps.eor_employee_id = ivs.eor_employee_id
                                                          AND ivs.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                            AND tch.is_deleted = 0
                                                            AND tch.timecard_header_adjusted_from_id IS NULL
          INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                 AND pb.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                     AND proj.is_deleted = 0
          INNER JOIN      #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                  AND tcg.is_fringeable = 1
          INNER JOIN      Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
                                                                  AND proj_emp.is_deleted = 0
          INNER JOIN      Capspay.Em_Employee cl_emp ON proj_emp.employee_id = cl_emp.employee_id
                                                        AND cl_emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = cl_emp.eor_employee_id
                                                         AND @V_Ig_Eor = emp.eor_id
                                                         AND emp.is_deleted = 0
          INNER JOIN      Capspay.Hg_Schedule_Occupation occ ON tcg.schedule_occupation_id = occ.schedule_occupation_id
                                                                AND occ.is_deleted = 0
          LEFT OUTER JOIN Capspay.Su_Work_Status ws ON tcg.work_status = ws.work_status_desc
                                                       AND proj.contract_type_id = ws.contract_type_id
                                                       AND (tcg.union_local_id = ws.union_local_id
                                                             OR ws.union_local_id = 0)
                                                       AND ws.is_deleted = 0
          INNER JOIN      Capspay.Hg_Contract hc ON tcg.contract_id = hc.contract_id
                                                    AND hc.is_deleted = 0
          INNER JOIN      Capspay.Ax_Union_Local ul ON tcg.union_local_id = ul.union_local_id
                                                       AND ul.is_non_union = 0
                                                       AND ul.is_deleted = 0
          INNER JOIN      Capspay.Hg_Union_Contract uc ON tcg.contract_id = uc.contract_id
                                                          AND ul.union_local_id = uc.union_local_id
                                                          AND uc.is_deleted = 0
          LEFT OUTER JOIN Capspay.Fr_Fringe_Rule_Assignment fra ON tcg.contract_id = fra.contract_id
                                                                   AND (fra.union_contract_id = uc.union_contract_id
                                                                         OR fra.union_contract_id IS NULL)
                                                                   AND (fra.schedule_id = occ.schedule_id
                                                                         OR fra.schedule_id IS NULL)
                                                                   AND (fra.schedule_occupation_id = tcg.schedule_occupation_id
                                                                         OR fra.schedule_occupation_id IS NULL)
                                                                   AND (fra.project_category_id = proj.project_category_id
                                                                         OR fra.project_category_id IS NULL)
                                                                   AND (fra.project_special_rule_id = proj.project_special_rule_id
                                                                         OR fra.project_special_rule_id IS NULL)
                                                                   AND (fra.budget_type_id = proj.budget_type_id
                                                                         OR fra.budget_type_id IS NULL)
                                                                   AND fra.work_zone IN(tcg.work_zone, '')
                                                                   AND fra.is_prod IN(tcg.is_on_prod, '')
                                                                   AND COALESCE(fra.day_type, '') IN(COALESCE(ws.work_status, tcg.work_status), '')
                                                                   AND COALESCE(fra.work_status_desc, '') IN(COALESCE(ws.work_status_desc, '*' + tcg.work_status), '')
                                                                   AND fra.day_number IN(tcg.work_day_num, '')
                                                                   AND fra.day_of_week IN(DATEPART(Day, tcg.work_start_date), '')
                                                                   AND fra.is_deleted = 0
          WHERE           ig.is_deleted = 0
                          AND ig.invoice_group_id = @P_Invoice_Group_Id
          GROUP           BY
            emp.eor_employee_id,
            ig.invoice_group_id,
            tch.timecard_header_id
          HAVING
            MAX(COALESCE(fra.fr_fringe_rule_assignment_id, 0)) = 0;

          -- Check for no assigned Fringe
          WITH Fringe_rate_amt(timecard_header_id, fringe_rate, fringe_amount)
               AS (SELECT tcg.timecard_header_id,
                          tcf.fringe_rate,
                          SUM(tcf.fringe_amount) AS Fringe_Amount
                   FROM   #tmp_gross_lines tcg
                   JOIN   Capspay.Tc_Fringe tcf ON tcg.timecard_header_id = tcf.timecard_header_id
                   GROUP  BY
                    tcg.timecard_header_id,
                    tcf.fringe_rate)
          INSERT INTO #tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT          @P_Invoice_Group_Id,
                          0,
                          tcg.timecard_header_id,
                          emp.eor_employee_id,
                          'GTN',
                          'E',
                          ' has missing/zero Fringes'
          FROM            #tmp_gross_lines tcg
          INNER JOIN      Capspay.Cl_Project proj ON tcg.project_id = proj.project_id
                                                     AND proj.is_deleted = 0
          LEFT OUTER JOIN Fringe_rate_amt tf ON tcg.timecard_header_id = tf.timecard_header_id
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tcg.eor_employee_id
                                                         AND @V_Ig_Eor = emp.eor_id
                                                         AND emp.is_deleted = 0
          INNER JOIN      Capspay.Hg_Schedule_Occupation occ ON tcg.schedule_occupation_id = occ.schedule_occupation_id
                                                                AND occ.is_deleted = 0
          LEFT OUTER JOIN Capspay.Su_Work_Status ws ON tcg.work_status = ws.work_status_desc
                                                       AND proj.contract_type_id = ws.contract_type_id
                                                       AND (tcg.union_local_id = ws.union_local_id
                                                             OR ws.union_local_id = 0)
                                                       AND ws.is_deleted = 0
          INNER JOIN      Capspay.Hg_Contract hc ON tcg.contract_id = hc.contract_id
                                                    AND hc.is_deleted = 0
          INNER JOIN      Capspay.Ax_Union_Local ul ON tcg.union_local_id = ul.union_local_id
                                                       AND ul.is_non_union = 0
                                                       AND ul.is_deleted = 0
          INNER JOIN      Capspay.Hg_Union_Contract uc ON tcg.contract_id = uc.contract_id
                                                          AND ul.union_local_id = uc.union_local_id
                                                          AND uc.is_deleted = 0
          LEFT OUTER JOIN Capspay.Fr_Fringe_Rule_Assignment fra ON tcg.contract_id = fra.contract_id
                                                                   AND (fra.union_contract_id = uc.union_contract_id
                                                                         OR fra.union_contract_id IS NULL)
                                                                   AND (fra.schedule_id = occ.schedule_id
                                                                         OR fra.schedule_id IS NULL)
                                                                   AND (fra.schedule_occupation_id = tcg.schedule_occupation_id
                                                                         OR fra.schedule_occupation_id IS NULL)
                                                                   AND (fra.project_category_id = proj.project_category_id
                                                                         OR fra.project_category_id IS NULL)
                                                                   AND (fra.project_special_rule_id = proj.project_special_rule_id
                                                                         OR fra.project_special_rule_id IS NULL)
                                                                   AND (fra.budget_type_id = proj.budget_type_id
                                                                         OR fra.budget_type_id IS NULL)
                                                                   AND fra.work_zone IN(tcg.work_zone, '')
                                                                   AND fra.is_prod IN(tcg.is_on_prod, '')
                                                                   AND COALESCE(fra.day_type, '') IN(COALESCE(ws.work_status, tcg.work_status), '')
                                                                   AND COALESCE(fra.work_status_desc, '') IN(COALESCE(ws.work_status_desc, '*' + tcg.work_status), '')
                                                                   AND fra.day_number IN(tcg.work_day_num, '')
                                                                   AND fra.day_of_week IN(DATEPART(Day, tcg.work_start_date), '')
                                                                   AND fra.is_deleted = 0
          LEFT OUTER JOIN Capspay.Fr_Fringe_Rule frr ON fra.fr_fringe_rule_id = frr.fr_fringe_rule_id
                                                        AND frr.is_deleted = 0
          LEFT OUTER JOIN Capspay.Fr_Fringe_Line frl ON frr.fr_fringe_rule_id = frl.fr_fringe_rule_id
                                                        AND frl.is_deleted = 0
          LEFT OUTER JOIN Capspay.Fr_Fringe_Line_Detail frld ON frl.fr_fringe_line_id = frld.fr_fringe_line_id
                                                                AND frld.is_deleted = 0
          WHERE           tcg.is_fringeable = 1
                          AND tcg.timecard_header_adjusted_from_id IS NULL
                          AND fra.fr_fringe_rule_assignment_id IS NOT NULL
                          AND frr.fringe_code != 'NON - NO BENEFITS'
                          AND frr.fringe_code != 'NONE'
          GROUP           BY
            emp.eor_employee_id,
            tcg.timecard_header_id
          HAVING
            SUM(COALESCE(tf.fringe_amount, 0)) = 0
            AND SUM(tcg.pay_amount) > 0
            AND MAX(COALESCE(tf.fringe_rate, 99.99)) > 0.00

          -- Check for Fringes that require a Scale Rate, but none defined
          INSERT INTO #tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT          @P_Invoice_Group_Id,
                          0,
                          tcg.timecard_header_id,
                          emp.eor_employee_id,
                          'GTN',
                          'E',
                          concat(' has a Fringe(s) that requires a Scale Rate ', MAX(fr.fringe_code), '-', COALESCE(MAX(fl.overhead_type), ''))
          FROM            #tmp_gross_lines tcg
          INNER JOIN      Capspay.Cl_Project proj ON tcg.project_id = proj.project_id
                                                     AND proj.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON tcg.eor_employee_id = emp.eor_employee_id
                                                         AND @V_Ig_Eor = emp.eor_id
                                                         AND emp.is_deleted = 0
          INNER JOIN      Capspay.Hg_Schedule_Occupation occ ON tcg.schedule_occupation_id = occ.schedule_occupation_id
                                                                AND occ.is_deleted = 0
          LEFT OUTER JOIN Capspay.Su_Work_Status ws ON tcg.work_status = ws.work_status_desc
                                                       AND proj.contract_type_id = ws.contract_type_id
                                                       AND (tcg.union_local_id = ws.union_local_id
                                                             OR ws.union_local_id = 0)
                                                       AND ws.is_deleted = 0
          INNER JOIN      Capspay.Ax_Union_Local ul ON tcg.union_local_id = ul.union_local_id
                                                       AND ul.is_non_union = 0
          INNER JOIN      Capspay.Hg_Union_Contract uc ON tcg.contract_id = uc.contract_id
                                                          AND ul.union_local_id = uc.union_local_id
          INNER JOIN      Capspay.Fr_Fringe_Rule_Assignment fra ON tcg.contract_id = fra.contract_id
                                                                   AND (fra.union_contract_id = uc.union_contract_id
                                                                         OR fra.union_contract_id IS NULL)
                                                                   AND (fra.schedule_id = occ.schedule_id
                                                                         OR fra.schedule_id IS NULL)
                                                                   AND (fra.schedule_occupation_id = tcg.schedule_occupation_id
                                                                         OR fra.schedule_occupation_id IS NULL)
                                                                   AND (fra.project_category_id = proj.project_category_id
                                                                         OR fra.project_category_id IS NULL)
                                                                   AND (fra.project_special_rule_id = proj.project_special_rule_id
                                                                         OR fra.project_special_rule_id IS NULL)
                                                                   AND (fra.budget_type_id = proj.budget_type_id
                                                                         OR fra.budget_type_id IS NULL)
                                                                   AND fra.work_zone IN(tcg.work_zone, '')
                                                                   AND fra.is_prod IN(tcg.is_on_prod, '')
                                                                   AND COALESCE(fra.day_type, '') IN(COALESCE(ws.work_status, tcg.work_status), '')
                                                                   AND COALESCE(fra.work_status_desc, '') IN(COALESCE(ws.work_status_desc, '*' + tcg.work_status), '')
                                                                   AND fra.day_number IN(tcg.work_day_num, '')
                                                                   AND fra.day_of_week IN(DATEPART(Day, tcg.work_start_date), '')
                                                                   AND fra.is_deleted = 0
          INNER JOIN      Capspay.Fr_Fringe_Rule fr ON fr.fr_fringe_rule_id = fra.fr_fringe_rule_id
                                                       AND fr.is_deleted = 0
          INNER JOIN      Capspay.Fr_Fringe_Line fl ON fr.fr_fringe_rule_id = fl.fr_fringe_rule_id
                                                       AND fl.is_deleted = 0
          INNER JOIN      Capspay.Fr_Fringe_Line_Detail frd ON fl.fr_fringe_line_id = frd.fr_fringe_line_id
                                                               AND frd.is_deleted = 0
          INNER JOIN      Capspay.Fr_Fringe_Type ft ON fl.fr_fringe_type_id = ft.fr_fringe_type_id
                                                       AND ft.is_deleted = 0
          INNER JOIN      Capspay.Hg_Scale_Rate sr ON sr.schedule_occupation_id = tcg.schedule_occupation_id
                                                      AND sr.is_deleted = 0
          WHERE           tcg.is_fringeable = 1
                          AND tcg.timecard_header_adjusted_from_id IS NULL
                          AND COALESCE(tcg.benefit_hourly_scale_rate, 0) = 0
                          AND COALESCE(tcg.hourly_scale_rate, 0) = 0
                          AND (frd.multiplier_code = 'SCHWG'
                                OR frd.multiplier_code = 'STSCHWG'
                                OR frd.multiplier_code = '1XSCHWG'
                                OR frd.multiplier_code = 'SCPTM')
                          AND COALESCE(sr.benefit_hourly_scale_rate, 0) = 0
                          AND COALESCE(sr.hourly_scale_rate, 0) = 0
                          AND tcg.timecard_expense_id IS NULL -- Exclude Expenses 
                          AND frd.fr_fringe_line_detail_id = (SELECT TOP(1) uc.fr_fringe_line_detail_id
                                                              FROM   Capspay.Fr_Fringe_Line_Detail uc
                                                              WHERE  uc.fr_fringe_line_id = fl.fr_fringe_line_id
                                                                     AND uc.is_deleted = 0
                                                                     AND uc.effective_date <= tcg.work_start_date
                                                              ORDER  BY
                                                               uc.effective_date DESC)
                          AND (sr.scale_rate_id = (SELECT          TOP(1) scale_rate_id
                                                   FROM            Capspay.Hg_Scale_Rate dr
                                                   LEFT OUTER JOIN Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = dr.contract_type_id
                                                   WHERE           dr.schedule_occupation_id = tcg.schedule_occupation_id
                                                                   AND (dr.contract_type_id = proj.contract_type_id
                                                                         OR dr.contract_type_id IS NULL)
                                                                   AND tcg.work_start_date >= dr.effective_date
                                                                   AND dr.is_deleted = 0
                                                   ORDER           BY
                                                    COALESCE(cont_type.contract_type, '') DESC,
                                                    dr.effective_date DESC))
          GROUP           BY
            emp.eor_employee_id,
            tcg.timecard_header_id

          -- Check for Expired Fringe rows
          INSERT INTO #tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT          @P_Invoice_Group_Id,
                          0,
                          tcg.timecard_header_id,
                          emp.eor_employee_id,
                          'GTN',
                          'E',
                          concat(' has expired Fringe ', MAX(fr.fringe_code), '-', MAX(fl.overhead_type))
          FROM            #tmp_gross_lines tcg
          INNER JOIN      Capspay.Cl_Project proj ON tcg.project_id = proj.project_id
                                                     AND proj.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON tcg.eor_employee_id = emp.eor_employee_id
                                                         AND @V_Ig_Eor = emp.eor_id
                                                         AND emp.is_deleted = 0
          INNER JOIN      Capspay.Hg_Schedule_Occupation occ ON tcg.schedule_occupation_id = occ.schedule_occupation_id
                                                                AND occ.is_deleted = 0
          LEFT OUTER JOIN Capspay.Su_Work_Status ws ON tcg.work_status = ws.work_status_desc
                                                       AND proj.contract_type_id = ws.contract_type_id
                                                       AND (tcg.union_local_id = ws.union_local_id
                                                             OR ws.union_local_id = 0)
                                                       AND ws.is_deleted = 0
          INNER JOIN      Capspay.Hg_Contract hc ON tcg.contract_id = hc.contract_id
                                                    AND hc.is_deleted = 0
          INNER JOIN      Capspay.Ax_Union_Local ul ON tcg.union_local_id = ul.union_local_id
                                                       AND ul.is_non_union = 0
          INNER JOIN      Capspay.Hg_Union_Contract uc ON tcg.contract_id = uc.contract_id
                                                          AND ul.union_local_id = uc.union_local_id
          INNER JOIN      Capspay.Fr_Fringe_Rule_Assignment fra ON tcg.contract_id = fra.contract_id
                                                                   AND (fra.union_contract_id = uc.union_contract_id
                                                                         OR fra.union_contract_id IS NULL)
                                                                   AND (fra.schedule_id = occ.schedule_id
                                                                         OR fra.schedule_id IS NULL)
                                                                   AND (fra.schedule_occupation_id = tcg.schedule_occupation_id
                                                                         OR fra.schedule_occupation_id IS NULL)
                                                                   AND (fra.project_category_id = proj.project_category_id
                                                                         OR fra.project_category_id IS NULL)
                                                                   AND (fra.project_special_rule_id = proj.project_special_rule_id
                                                                         OR fra.project_special_rule_id IS NULL)
                                                                   AND (fra.budget_type_id = proj.budget_type_id
                                                                         OR fra.budget_type_id IS NULL)
                                                                   AND fra.work_zone IN(tcg.work_zone, '')
                                                                   AND fra.is_prod IN(tcg.is_on_prod, '')
                                                                   AND COALESCE(fra.day_type, '') IN(COALESCE(ws.work_status, tcg.work_status), '')
                                                                   AND COALESCE(fra.work_status_desc, '') IN(COALESCE(ws.work_status_desc, '*' + tcg.work_status), '')
                                                                   AND fra.day_number IN(tcg.work_day_num, '')
                                                                   AND fra.day_of_week IN(DATEPART(Day, tcg.work_start_date), '')
                                                                   AND fra.is_deleted = 0
          INNER JOIN      Capspay.Fr_Fringe_Rule fr ON fr.fr_fringe_rule_id = fra.fr_fringe_rule_id
                                                       AND fr.is_deleted = 0
          INNER JOIN      Capspay.Fr_Fringe_Line fl ON fr.fr_fringe_rule_id = fl.fr_fringe_rule_id
                                                       AND fl.is_deleted = 0
          INNER JOIN      Capspay.Fr_Fringe_Line_Detail frd ON fl.fr_fringe_line_id = frd.fr_fringe_line_id
                                                               AND tcg.work_end_date > COALESCE(frd.expiry_date, '2099-12-31')
                                                               AND frd.is_deleted = 0
          INNER JOIN      Capspay.Fr_Fringe_Type ft ON fl.fr_fringe_type_id = ft.fr_fringe_type_id
                                                       AND ft.is_deleted = 0
          WHERE           tcg.is_fringeable = 1
                          AND tcg.timecard_header_adjusted_from_id IS NULL
                          AND frd.fr_fringe_line_detail_id = (SELECT TOP(1) uc.fr_fringe_line_detail_id
                                                              FROM   Capspay.Fr_Fringe_Line_Detail uc
                                                              WHERE  uc.fr_fringe_line_id = fl.fr_fringe_line_id
                                                                     AND uc.is_deleted = 0
                                                                     AND uc.effective_date <= tcg.work_start_date
                                                              ORDER  BY
                                                               uc.effective_date DESC)
                          AND frd.fr_fringe_line_detail_id = (SELECT TOP(1) uc.fr_fringe_line_detail_id
                                                              FROM   Capspay.Fr_Fringe_Line_Detail uc
                                                              WHERE  uc.fr_fringe_line_id = fl.fr_fringe_line_id
                                                                     AND uc.is_deleted = 0
                                                                     AND COALESCE(uc.expiry_date, '2099-12-31') >= tcg.work_end_date
                                                              ORDER  BY
                                                               uc.expiry_date DESC)
                          AND COALESCE(frd.expiry_date, '2099-12-31') < tcg.work_end_date
          GROUP           BY
            emp.eor_employee_id,
            tcg.timecard_header_id

          -- Check Occupations and Corporations
          INSERT INTO #tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT     ig.invoice_group_id,
                     0,
                     tch.timecard_header_id,
                     emp.eor_employee_id,
                     'GTN',
                     'E',
                     concat(' being paid as a Corp with an incompatible occupation ', MAX(occ.occ_code))
          FROM       Capspay.Pr_Invoice_Group ig
          INNER JOIN Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                             AND cl.is_deleted = 0
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                AND ps.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                               AND inv.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice_Sheet ivs ON inv.invoice_id = ivs.invoice_id
                                                     AND ps.eor_employee_id = ivs.eor_employee_id
                                                     AND ivs.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                       AND tch.is_deleted = 0
                                                       AND tch.timecard_header_adjusted_from_id IS NULL
          INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                            AND pb.is_deleted = 0
          INNER JOIN #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
          INNER JOIN Capspay.Hg_Schedule_Occupation occ ON tcg.schedule_occupation_id = occ.schedule_occupation_id
                                                           AND occ.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = emp.eor_employee_id
                                                    AND @V_Ig_Eor = emp.eor_id
                                                    AND emp.is_deleted = 0
          INNER JOIN Capspay.Aa_Employee_Type etype ON emp.employee_type_id = etype.employee_type_id
                                                       AND etype.employee_type = 'CORP'
                                                       AND occ.is_allowed_for_corp = 0
                                                       AND etype.is_deleted = 0
          WHERE      ig.is_deleted = 0
                     AND ig.invoice_group_id = @P_Invoice_Group_Id
          GROUP      BY
            emp.eor_employee_id,
            ig.invoice_group_id,
            tch.timecard_header_id

          -- Check Workers Comp for each Employee's WC Code / State 
          INSERT INTO #tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT          DISTINCT
                          ig.invoice_group_id,
                          0,
                          tch.timecard_header_id,
                          emp.eor_employee_id,
                          'GTN',
                          'E',
                          CASE
                            WHEN (cl.is_force_wc_on_res = 1
                                   OR COALESCE(tcg.geocode, '') <= ' ')
                                 AND paddr.country != 'US'
                                 AND COALESCE(w4fed.is_specify_sui_state, 0) = 0
                                 AND COALESCE(defst.state_code, '') < ' ' THEN
                              ' specify SUI State is not set up'
                            WHEN wcmap.state IS NULL THEN
                              concat(' - WC Group ', COALESCE(wcg.wc_group, 'null'), ' does not have a valid WC Mapping for ', COALESCE(occ.wcomp_type_code, 'null'),
                              ' (' + COALESCE(wccode.wc_code, 'null')
                              + ') in State ',
                              COALESCE(st.state_code, 'null'), ' on ',
                                                              COALESCE(tcg.work_start_date, pb.work_start_date, 'null'))
                            WHEN wcg.wc_group_id IS NOT NULL
                                 AND wcg.is_active = 0 THEN
                              concat(' - WC Group ', wcg.wc_group, ' is not Active for ', COALESCE(occ.wcomp_type_code, 'null'), ' (', COALESCE(wccode.wc_code, 'null'), ') in State ',
                              COALESCE(st.state_code, 'null'), ' on ',
                                                                COALESCE(tcg.work_start_date, pb.work_start_date, 'null'))
                            WHEN wcg.wc_group_id IS NULL THEN
                              concat(' - WC Group ', COALESCE(wcg.wc_group, 'null'), ' does not have a valid/active WC Group for ', COALESCE(occ.wcomp_type_code, 'null'), ' (',
                              COALESCE(wccode.wc_code, 'null'),
                              ') in State ',
                                                                  COALESCE(st.state_code, 'null'), ' on ', COALESCE(tcg.work_start_date, pb.work_start_date, 'null'))
                            ELSE
                              concat(' - WC Group ', COALESCE(wcg.wc_group, 'null'), ' does not have a valid/effective WC Rate on ', COALESCE(tcg.work_start_date, pb.work_start_date, 'null'), ' for ',
                                     COALESCE(occ.wcomp_type_code, 'null'), ' (' + COALESCE(wccode.wc_code, 'null'), ') in State ', COALESCE(st.state_code, 'null'))
                          END
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                     AND ps.is_deleted = 0
                                                     AND ig.invoice_group_id = @P_Invoice_Group_Id
          INNER JOIN      Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                                    AND inv.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                 AND pb.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice_Sheet ivs ON inv.invoice_id = ivs.invoice_id
                                                          AND ps.eor_employee_id = ivs.eor_employee_id
                                                          AND ivs.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                            AND tch.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_adjustment_id = tch.timecard_header_id
                                                                        AND isnull(tcha.is_negative_adjustment, 0) = 0
                                                                        AND (tch.timecard_header_adjusted_from_id IS NULL
                                                                              OR tcha.is_adjust_billing = 1)
                                                                        AND tcha.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                     AND proj.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                  AND cl.is_deleted = 0
          INNER JOIN      #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                  AND tcg.is_compable = 1
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
                                                         AND @V_Ig_Eor = emp.eor_id
                                                         AND emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee_Address paddr ON emp.eor_employee_id = paddr.eor_employee_id
                                                                   AND paddr.is_deleted = 0
                                                                   AND paddr.eor_employee_address_id = ps.eor_employee_address_res_id
          INNER JOIN      Capspay.Aa_Employee_Type etype ON emp.employee_type_id = etype.employee_type_id
                                                            AND etype.is_deleted = 0
          INNER JOIN      Capspay.Su_Lookup lkup ON lkup.lookup_name = 'OVERSEAS_EMPLOYEE_DEFAULT_RESIDENT_GEOCODE'
                                                    AND lkup.is_deleted = 0
          INNER JOIN      Capspay.Pr_Tax_States defst ON defst.state_num = SUBSTRING(lkup.value, 1, 2)
          LEFT OUTER JOIN Capspay.Eo_Eor_Employee_W4_Fed w4fed ON ps.eor_employee_id = w4fed.eor_employee_id
                                                                  AND w4fed.is_deleted = 0
                                                                  AND w4fed.eor_employee_w4_fed_id = ps.eor_employee_w4_fed_id
          LEFT OUTER JOIN Capspay.Pr_Tax_States st ON st.state_code = CASE
                                                                        WHEN cl.is_force_wc_on_res = 1
                                                                             AND paddr.country = 'US'
                                                                             AND COALESCE(w4fed.is_specify_sui_state, 0) = 1 THEN
                                                                          w4fed.sui_state
                                                                        WHEN cl.is_force_wc_on_res = 1
                                                                             AND paddr.country = 'US'
                                                                             AND COALESCE(w4fed.is_specify_sui_state, 0) = 0 THEN
                                                                          paddr.state
                                                                        WHEN cl.is_force_wc_on_res = 1
                                                                             AND paddr.country != 'US'
                                                                             AND COALESCE(w4fed.is_specify_sui_state, 0) = 0 THEN
                                                                          defst.state_code
                                                                        WHEN (cl.is_force_wc_on_res = 1
                                                                               OR COALESCE(tcg.geocode, '') <= ' ')
                                                                             AND paddr.country != 'US'
                                                                             AND COALESCE(w4fed.is_specify_sui_state, 0) = 1 THEN
                                                                          w4fed.sui_state
                                                                        WHEN COALESCE(tcg.geocode, '') <= ' '
                                                                             AND paddr.country = 'US' THEN
                                                                          paddr.state
                                                                        ELSE
                                                                          tcg.work_state
                                                                      END
          INNER JOIN      Capspay.Hg_Schedule_Occupation occ ON tcg.schedule_occupation_id = occ.schedule_occupation_id
                                                                AND occ.is_deleted = 0
          LEFT OUTER JOIN Capspay.Ax_Work_Comp_Def wcdef ON proj.contract_type_id = wcdef.contract_type_id
                                                            AND occ.wcomp_type_code = wcdef.work_comp_type
                                                            AND wcdef.is_deleted = 0
          LEFT OUTER JOIN Capspay.Ax_Work_Comp_Mapping wcmap ON st.state_code = wcmap.state
                                                                AND wcdef.ax_work_comp_def_id = wcmap.ax_work_comp_def_id
                                                                AND wcmap.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cf_Wc_Group wcg ON COALESCE(proj.wc_group_id, cl.wc_group_id) = wcg.wc_group_id
                                                     AND (etype.employee_type != 'CORP'
                                                           OR wcg.is_exclude_corp = 0)
                                                     AND wcg.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cf_Wc_State wcstate ON wcg.wc_group_id = wcstate.wc_group_id
                                                         AND st.state_code = wcstate.state
                                                         --AND wccode.wc_code_id = wcstate.wc_code_id
                                                         AND COALESCE(wcstate.effective_date, '2099-12-31') <= COALESCE(tcg.work_start_date, pb.work_start_date)
                                                         AND wcstate.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cf_Wc_Code wccode ON --wcmap.wc_code_id = wccode.wc_code_id
          wcmap.am_wcomp_code = concat(wccode.wc_code, isnull(wcstate.sub_wc_code, ''))
          AND wccode.is_deleted = 0
          WHERE           ig.is_sent_to_accounting = 0
                          AND tcg.work_state != 'WA' -- Don't raise errors for WA work, WAII will be calculated instead  
                          AND COALESCE(wcstate.rate, 0.00) > 0.00
                          AND ig.is_deleted = 0
                          AND (wcdef.work_comp_type IS NULL
                                OR wcmap.ax_work_comp_def_id IS NULL
                                OR wcg.wc_group_id IS NULL
                                OR wcstate.wc_group_id IS NULL
                                OR ((cl.is_force_wc_on_res = 1
                                      OR COALESCE(tcg.geocode, '') <= ' ')
                                    AND paddr.country != 'US'
                                    AND COALESCE(w4fed.is_specify_sui_state, 0) = 0
                                    AND st.state_code IS NULL))

          -- Check Cost Code values 
          CREATE TABLE #tbl_cc
            (
               id            INT IDENTITY PRIMARY KEY,
               cost_group_id INT,
               tk1_val       VARCHAR(20),
               eor_id        INT
            )

          CREATE INDEX Ix_cost_group_id_tbl_cc
            ON #tbl_cc(cost_group_id)

          CREATE INDEX Ix_tk1_val_tbl_cc
            ON #tbl_cc(tk1_val)

          CREATE INDEX Ix_eor_id_tbl_cc
            ON #tbl_cc(eor_id)

          INSERT INTO #tbl_cc
          SELECT     cgd.cost_group_id,
                     cc.tk1_val,
                     cc.eor_id
          FROM       Capspay.Pr_Invoice_Group ig
          INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                               AND inv.is_deleted = 0
          INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                            AND pb.is_deleted = 0
          INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                AND proj.is_deleted = 0
          INNER JOIN Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                             AND cl.cost_group_id IS NOT NULL
                                             AND cl.is_deleted = 0
          INNER JOIN Capspay.Cc_Cost_Group_Detail cgd ON cgd.cost_group_id = COALESCE(proj.cost_group_id, cl.cost_group_id)
          INNER JOIN Capspay.Cc_Cost_Code cc ON cgd.cost_code_id = cc.cost_code_id
                                                AND cc.eor_id = cl.eor_id
                                                AND cc.is_deleted = 0
                                                AND cgd.is_deleted = 0
          WHERE      ig.invoice_group_id = @P_Invoice_Group_Id
                     AND ig.is_deleted = 0

          INSERT INTO #tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT          ig.invoice_group_id,
                          0,
                          tch.timecard_header_id,
                          ps.eor_employee_id,
                          'GTN',
                          'E',
                          concat('Batch ', MAX(pb.batch_id), ' has an invalid cost code value ', isnull(MAX(COALESCE(tcga.tk1_val, tcg.tk1_val)), 'null'), ' on ', MAX(tcg.work_start_date))
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                                    AND ig.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                 AND pb.is_deleted = 0
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                     AND ps.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                            AND ps.pay_sheet_id = tch.pay_sheet_id
                                                            AND tch.is_deleted = 0
                                                            AND tch.timecard_header_adjusted_from_id IS NULL
          INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                     AND proj.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                  AND cl.is_deleted = 0
                                                  AND cl.cost_group_id IS NOT NULL
          LEFT OUTER JOIN Capspay.Cl_Client_Type cl_type ON cl_type.client_type_id = cl.client_type_id
                                                            AND cl_type.is_deleted = 0
          INNER JOIN      Capspay.Su_Tracking_Key_Set tkset ON isnull(proj.tracking_key_set_id, cl.tracking_key_set_id) = tkset.tracking_key_set_id
                                                               AND tkset.is_deleted = 0
                                                               AND tkset.set_name != 'None'
          INNER JOIN      #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                  AND tcg.pay_amount > 0
          LEFT JOIN       Capspay.Tc_Timecard_Gross_Alloc tcga ON tcga.timecard_gross_id = tcg.timecard_gross_id
                                                                  AND tcga.is_deleted = 0
          LEFT OUTER JOIN #tbl_cc cc ON cc.cost_group_id = isnull(proj.cost_group_id, cl.cost_group_id)
                                        AND (cc.tk1_val = COALESCE(tcga.tk1_val, tcg.tk1_val)
                                              OR (tcg.tk1_val <= ' '
                                                  AND tkset.is_tk1_req = 0)
                                              OR (cl_type.client_type = 'COMMERCIAL'
                                                  AND RIGHT('0000000000' + cc.tk1_val, 10) = RIGHT('0000000000' + tcg.tk1_val, 10)))
                                        AND cc.eor_id = cl.eor_id
          WHERE           ig.is_deleted = 0
                          AND ig.invoice_group_id = @P_Invoice_Group_Id
                          AND cc.tk1_val IS NULL
                          AND (tcg.tk1_val > ' '
                                OR tkset.is_tk1_req = 1)
                          AND ps.ssn IS NOT NULL
          GROUP           BY
            ps.eor_employee_id,
            tcg.work_start_date,
            tcg.tk1_val,
            ig.invoice_group_id,
            tch.timecard_header_id

          INSERT INTO Capspay.Pr_Invoice_Messages
                      (invoice_id,
                       invoice_sheet_id,
                       message_type,-- AS Process_Type,
                       [message],-- AS compute_msg,
                       is_deleted,-- AS Deleted,
                       created_on,
                       created_by,
                       invoice_group_id,
                       severity)
          SELECT          NULL AS Invoice_id,
                          NULL AS Invoice_sheet_id,
                          'GTN' AS Message_type,
                          concat('Batch ', pb.batch_id, ' has a Fee with an invalid cost code value ', bb.tk1_val) AS [Message],
                          0 AS Deleted,
                          GETDATE() AS Created_on,
                          @P_User_Id AS Created_by,
                          @P_Invoice_Group_Id,
                          'E' AS Severity
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                                  AND cl.cost_group_id IS NOT NULL
                                                  --AND cl.is_use_show_maint = 0 -- Temp. code to exclude Kodak 
                                                  AND cl.is_deleted = 0
                                                  AND ig.invoice_group_id = @P_Invoice_Group_Id
          LEFT OUTER JOIN Capspay.Cl_Client_Type cl_type ON cl_type.client_type_id = cl.client_type_id
                                                            AND cl.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                                    AND inv.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                                 AND pb.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch_Fee bb ON pb.batch_id = bb.batch_id
                                                     AND bb.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                     AND proj.is_deleted = 0
          INNER JOIN      Capspay.Su_Tracking_Key_Set tkset ON COALESCE(proj.tracking_key_set_id, cl.tracking_key_set_id, 'None') = tkset.tracking_key_set_id
                                                               AND tkset.is_deleted = 0
          LEFT JOIN       #tbl_cc cc ON cc.cost_group_id = COALESCE(proj.cost_group_id, cl.cost_group_id)
                                        AND (cc.tk1_val = bb.tk1_val
                                              OR (bb.tk1_val <= ' '
                                                  AND tkset.is_tk1_req = 0)
                                              OR (cl_type.client_type = 'COMMERCIAL'
                                                  AND RIGHT('0000000000' + cc.tk1_val, 10) = RIGHT('0000000000' + bb.tk1_val, 10)))
                                        AND cc.eor_id = cl.eor_id
          WHERE           ig.is_deleted = 0
                          AND cc.tk1_val IS NULL
          GROUP           BY
            bb.batch_id,
            bb.tk1_val,
            ig.invoice_group_id,
            pb.batch_id

          -- Check for invalid Non Resident Certificates 
          INSERT INTO #tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT          ig.invoice_group_id,
                          0,
                          tch.timecard_header_id,
                          emp.eor_employee_id,
                          'GTN',
                          'E',
                          concat(' has an invalid Non-Resident Certificate for State "', st.state_code, '" , remove and re-run')
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                                  AND cl.is_deleted = 0
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                     AND ps.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                                    AND inv.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice_Sheet ivs ON inv.invoice_id = ivs.invoice_id
                                                          AND ps.eor_employee_id = ivs.eor_employee_id
                                                          AND ivs.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                            AND tch.is_deleted = 0
                                                            AND tch.timecard_header_adjusted_from_id IS NULL
          INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                 AND pb.is_deleted = 0
          INNER JOIN      #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
          INNER JOIN      Capspay.Pr_Tax_States st ON (COALESCE(tcg.geocode, '') > ''
                                                       AND SUBSTRING(tcg.geocode, 1, 2) = st.state_num)
          INNER JOIN      Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
                                                                  AND proj_emp.is_deleted = 0
          INNER JOIN      Capspay.Em_Employee cl_emp ON proj_emp.employee_id = cl_emp.employee_id
                                                        AND cl_emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = cl_emp.eor_employee_id
                                                         AND @V_Ig_Eor = emp.eor_id
                                                         AND emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee_Address paddr ON paddr.eor_employee_id = emp.eor_employee_id
                                                                   AND paddr.addr_type = 'P'
                                                                   AND paddr.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee_W4_State w4 ON emp.eor_employee_id = w4.eor_employee_id
                                                                 AND w4.internal_param_name = 'NONRESCERTIFICATE'
                                                                 AND w4.value = 'TRUE'
                                                                 AND w4.state = st.state_code
                                                                 AND w4.is_deleted = 0
          INNER JOIN      Symmetrytaxes..State_Parms sym ON sym.internalparmname = 'NONRESCERTIFICATE'
                                                            AND sym.stateabbrev = st.state_code
          LEFT OUTER JOIN Capspay.Pr_Tax_States_Non_Res_Cert nonres ON nonres.work_state = st.state_code
                                                                       AND (nonres.res_state = paddr.state
                                                                             OR nonres.res_state = '*')
                                                                       AND nonres.is_deleted = 0
          INNER JOIN      Capspay.Aa_Employee_Type etype ON emp.employee_type_id = etype.employee_type_id
                                                            AND etype.employee_type != 'CORP'
                                                            AND etype.is_deleted = 0
          WHERE           ig.is_deleted = 0
                          AND ig.invoice_group_id = @P_Invoice_Group_Id
                          AND (nonres.res_state IS NULL
                                OR st.state_code = paddr.state) -- Should never have Non Res Cert for Res State  
                          AND paddr.eor_employee_address_id = (SELECT TOP(1) eor_employee_address_id
                                                               FROM   Capspay.Eo_Eor_Employee_Address t2
                                                               WHERE  t2.eor_employee_id = emp.eor_employee_id
                                                                      AND t2.addr_type = 'P'
                                                                      AND t2.is_deleted = 0
                                                                      AND CONVERT(DATE, t2.effective_date) <= ig.pay_date
                                                               ORDER  BY
                                                                t2.effective_date DESC)
                          AND w4.eor_employee_w4_state_id = (SELECT TOP(1) eor_employee_w4_state_id
                                                             FROM   Capspay.Eo_Eor_Employee_W4_State t3
                                                             WHERE  t3.eor_employee_id = emp.eor_employee_id
                                                                    AND t3.internal_param_name = 'NONRESCERTIFICATE'
                                                                    AND t3.is_deleted = 0
                                                                    AND CONVERT(DATE, t3.effective_date) <= ig.pay_date
                                                             ORDER  BY
                                                              t3.effective_date DESC)
          GROUP           BY
            emp.eor_employee_id,
            st.state_code,
            ig.invoice_group_id,
            tch.timecard_header_id

          -- Check for invalid Exempt Status 
          INSERT INTO #tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT     ig.invoice_group_id,
                     0,
                     tch.timecard_header_id,
                     emp.eor_employee_id,
                     'GTN',
                     'E',
                     concat(' Exempt Status for State "', w4.state, '" , is only valid when employee is also Exempt from Federal')
          FROM       Capspay.Pr_Invoice_Group ig
          INNER JOIN Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                             AND cl.is_deleted = 0
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                AND ps.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                               AND inv.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice_Sheet ivs ON inv.invoice_id = ivs.invoice_id
                                                     AND ps.eor_employee_id = ivs.eor_employee_id
                                                     AND ivs.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                       AND tch.is_deleted = 0
                                                       AND tch.timecard_header_adjusted_from_id IS NULL
          INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                            AND pb.is_deleted = 0
          INNER JOIN #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
          INNER JOIN Capspay.Pr_Tax_States st ON (COALESCE(tcg.geocode, '') > ''
                                                  AND SUBSTRING(tcg.geocode, 1, 2) = st.state_num)
          INNER JOIN Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
                                                             AND proj_emp.is_deleted = 0
          INNER JOIN Capspay.Em_Employee cl_emp ON proj_emp.employee_id = cl_emp.employee_id
                                                   AND cl_emp.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = cl_emp.eor_employee_id
                                                    AND @V_Ig_Eor = emp.eor_id
                                                    AND emp.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee_W4_Fed fed ON emp.eor_employee_id = fed.eor_employee_id
                                                           AND fed.is_fwt_exempt = 0
                                                           AND fed.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee_W4_State w4 ON emp.eor_employee_id = w4.eor_employee_id
                                                            AND w4.internal_param_name = 'EXEMPT'
                                                            AND w4.value = 'TRUE'
                                                            AND w4.state = 'IL'
                                                            AND w4.is_deleted = 0
          INNER JOIN Capspay.Aa_Employee_Type etype ON emp.employee_type_id = etype.employee_type_id
                                                       AND etype.employee_type != 'CORP'
                                                       AND etype.is_deleted = 0
          WHERE      ig.is_deleted = 0
                     AND ig.invoice_group_id = @P_Invoice_Group_Id
                     AND fed.eor_employee_w4_fed_id = (SELECT TOP(1) eor_employee_w4_fed_id
                                                       FROM   Capspay.Eo_Eor_Employee_W4_Fed t2
                                                       WHERE  t2.eor_employee_id = emp.eor_employee_id
                                                              AND t2.is_deleted = 0
                                                              AND CAST(t2.effective_date AS DATE) <= ig.pay_date
                                                       ORDER  BY
                                                        t2.effective_date DESC)
                     AND w4.eor_employee_w4_state_id = (SELECT TOP(1) eor_employee_w4_state_id
                                                        FROM   Capspay.Eo_Eor_Employee_W4_State t3
                                                        WHERE  t3.eor_employee_id = emp.eor_employee_id
                                                               AND t3.internal_param_name = 'EXEMPT'
                                                               AND t3.is_deleted = 0
                                                               AND CAST(t3.effective_date AS DATE) <= ig.pay_date
                                                        ORDER  BY
                                                         t3.effective_date DESC)
          GROUP      BY
            emp.eor_employee_id,
            w4.state,
            ig.invoice_group_id,
            tch.timecard_header_id

          -- Check for Employees with more than 1 Deduction with the Net Zero option
          INSERT INTO #tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT     ig.invoice_group_id,
                     0,
                     tch.timecard_header_id,
                     emp.eor_employee_id,
                     'GTN',
                     'E',
                     ' has more than 1 Deduction with the Net Zero option, please remove all but 1'
          FROM       Capspay.Pr_Invoice_Group ig
          INNER JOIN Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                             AND cl.is_deleted = 0
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                AND ps.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                               AND inv.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice_Sheet ivs ON inv.invoice_id = ivs.invoice_id
                                                     AND ps.eor_employee_id = ivs.eor_employee_id
                                                     AND ivs.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                       AND tch.is_deleted = 0
                                                       AND tch.timecard_header_adjusted_from_id IS NULL
          INNER JOIN Capspay.Tc_Timecard_Deduction tc_ded ON tch.timecard_header_id = tc_ded.timecard_header_id
                                                             AND tc_ded.is_zero_net = 1
                                                             AND tc_ded.is_deleted = 0
          INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                            AND pb.is_deleted = 0
          INNER JOIN Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
                                                             AND proj_emp.is_deleted = 0
          INNER JOIN Capspay.Em_Employee cl_emp ON proj_emp.employee_id = cl_emp.employee_id
                                                   AND cl_emp.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = cl_emp.eor_employee_id
                                                    AND @V_Ig_Eor = emp.eor_id
                                                    AND emp.is_deleted = 0
          WHERE      ig.is_deleted = 0
                     AND ig.invoice_group_id = @P_Invoice_Group_Id
          GROUP      BY
            tc_ded.eor_employee_deduction_id,
            emp.eor_employee_id,
            ig.invoice_group_id,
            tch.timecard_header_id
          HAVING
            COUNT(DISTINCT tc_ded.timecard_deduction_id) > 1

          -- Test for Report Group without Check Report
          INSERT INTO Capspay.Pr_Invoice_Messages
                      (invoice_id,
                       invoice_sheet_id,
                       message_type,-- AS Process_Type,
                       [message],-- AS compute_msg,
                       is_deleted,-- AS Deleted,
                       created_on,
                       created_by,
                       invoice_group_id,
                       severity)
          SELECT          NULL AS Invoice_id,
                          NULL AS Invoice_sheet_id,
                          'GTN' AS Message_type,
                          concat('Client - ', cl.client_name, ' does not have a Check Report defined in its Report Group') AS [Message],
                          0 AS Deleted,
                          GETDATE() AS Created_on,
                          @P_User_Id AS Created_by,
                          @P_Invoice_Group_Id,
                          'E' AS Severity
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                                    AND inv.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                                 AND pb.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                     AND proj.is_deleted = 0
          LEFT OUTER JOIN Capspay.Rp_Report_Group_Detail_Project projrd ON proj.report_group_id = projrd.report_group_id
                                                                           AND proj.project_id = projrd.project_id
                                                                           AND projrd.is_deleted = 0
          LEFT OUTER JOIN Capspay.Rp_Report projrpt ON projrd.report_id = projrpt.report_id
                                                       AND projrpt.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                  AND cl.is_deleted = 0
          LEFT OUTER JOIN Capspay.Rp_Report_Group_Detail clrd ON cl.report_group_id = clrd.report_group_id
                                                                 AND clrd.is_deleted = 0
          LEFT OUTER JOIN Capspay.Rp_Report clrpt ON clrd.report_id = clrpt.report_id
                                                     AND clrpt.is_deleted = 0
          WHERE           ig.is_deleted = 0
                          AND ig.invoice_group_id = @P_Invoice_Group_Id
          GROUP           BY
            cl.client_id,
            cl.client_name,
            ig.invoice_group_id
          HAVING
            MAX(COALESCE(projrpt.is_check, 0)) = 0
            AND MAX(COALESCE(clrpt.is_check, 0)) = 0

          -- Check for changed Scale Rates
          INSERT INTO #tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT          ig.invoice_group_id,
                          0,
                          tch.timecard_header_id,
                          emp.eor_employee_id,
                          'GTN',
                          'E',
                          ' Scale Rate has changed since last Compute, re-compute Batch or individual TC/HRCs'
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                                  AND cl.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Client_Type cl_type ON cl_type.client_type_id = cl.client_type_id
                                                            AND cl_type.is_deleted = 0
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                     AND ps.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                                    AND inv.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice_Sheet ivs ON inv.invoice_id = ivs.invoice_id
                                                          AND ps.eor_employee_id = ivs.eor_employee_id
                                                          AND ivs.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                            AND tch.is_deleted = 0
                                                            AND tch.timecard_header_adjusted_from_id IS NULL
          LEFT OUTER JOIN Capspay.Tc_Timecard_Type tc_type ON tc_type.timecard_type_id = tch.timecard_type_id
                                                              AND tc_type.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                 AND pb.is_deleted = 0
          INNER JOIN      #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
          INNER JOIN      Capspay.Hg_Schedule_Occupation occ ON tcg.schedule_occupation_id = occ.schedule_occupation_id
                                                                AND occ.is_deleted = 0
          INNER JOIN      Capspay.Hg_Scale_Rate scaler ON occ.schedule_occupation_id = scaler.schedule_occupation_id
                                                          AND scaler.is_deleted = 0
          INNER JOIN      Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
                                                                  AND proj_emp.is_deleted = 0
          INNER JOIN      Capspay.Em_Employee cl_emp ON proj_emp.employee_id = cl_emp.employee_id
                                                        AND cl_emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = cl_emp.eor_employee_id
                                                         AND @V_Ig_Eor = emp.eor_id
                                                         AND emp.is_deleted = 0
          WHERE           ig.is_deleted = 0
                          AND ig.invoice_group_id = @P_Invoice_Group_Id
                          AND tc_type.timecard_type != '1DSAG'
                          AND tc_type.timecard_type != 'HRC'
                          AND scaler.scale_rate_id = (SELECT TOP(1) t2.scale_rate_id
                                                      FROM   Capspay.Hg_Scale_Rate t2
                                                      WHERE  t2.schedule_occupation_id = scaler.schedule_occupation_id
                                                             AND t2.is_deleted = 0
                                                             AND t2.effective_date <= tcg.work_start_date
                                                      ORDER  BY
                                                       t2.effective_date DESC,
                                                       t2.updated_on DESC,
                                                       t2.scale_rate_id DESC)
                          AND ((tcg.work_zone = 'DISTANT'
                                AND tcg.hourly_scale_rate != scaler.distant_hourly_scale_rate
                                AND tcg.hourly_scale_rate != 0
                                AND scaler.distant_hourly_scale_rate != 0)
                                OR (tcg.work_zone = 'DISTANT'
                                    AND cl_type.client_type = 'COMMERCIAL'
                                    AND scaler.distant_hourly_scale_rate = 0
                                    AND tcg.hourly_scale_rate != scaler.hourly_scale_rate
                                    AND tcg.hourly_scale_rate != 0
                                    AND scaler.hourly_scale_rate != 0)
                                OR (tcg.work_zone != 'DISTANT'
                                    AND tcg.hourly_scale_rate != scaler.hourly_scale_rate
                                    AND tcg.hourly_scale_rate != 0)
                                OR (tcg.benefit_hourly_scale_rate != scaler.benefit_hourly_scale_rate
                                    AND scaler.benefit_hourly_scale_rate != 0
                                    AND tcg.benefit_hourly_scale_rate != tcg.hourly_scale_rate))
          GROUP           BY
            emp.eor_employee_id,
            ig.invoice_group_id,
            tch.timecard_header_id

          -- Check for Non Citizen based and working in Canada
          INSERT INTO #tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT     ig.invoice_group_id,
                     0,
                     tch.timecard_header_id,
                     emp.eor_employee_id,
                     'GTN',
                     'E',
                     ' is a Non US employee based and working in Canada. CAPSPayroll does not process this type of employee/work combination'
          FROM       Capspay.Pr_Invoice_Group ig
          INNER JOIN Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                             AND cl.is_deleted = 0
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                AND ps.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                               AND inv.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice_Sheet ivs ON inv.invoice_id = ivs.invoice_id
                                                     AND ps.eor_employee_id = ivs.eor_employee_id
                                                     AND ivs.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                       AND tch.is_deleted = 0
                                                       AND tch.timecard_header_adjusted_from_id IS NULL
          INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                            AND pb.is_deleted = 0
          INNER JOIN #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
          INNER JOIN Capspay.Cl_Project_Location ploc ON tcg.project_location_id = ploc.project_location_id
                                                         AND ploc.country = 'CA'
                                                         AND ploc.is_deleted = 0
          INNER JOIN Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
                                                             AND proj_emp.is_deleted = 0
          INNER JOIN Capspay.Em_Employee cl_emp ON proj_emp.employee_id = cl_emp.employee_id
                                                   AND cl_emp.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = cl_emp.eor_employee_id
                                                    AND @V_Ig_Eor = emp.eor_id
                                                    AND emp.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                             AND emp_m.is_deleted = 0
                                                             AND (emp_m.citizen_status = 'N'
                                                                   OR emp_m.citizen_status = 'A') -- Non Citizen or NRAs 
                                                             AND emp_m.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee_Address paddr ON paddr.eor_employee_id = emp.eor_employee_id
                                                              AND paddr.addr_type = 'P'
                                                              AND paddr.country = 'CA'
                                                              AND paddr.is_deleted = 0
          WHERE      ig.is_deleted = 0
                     AND ig.invoice_group_id = @P_Invoice_Group_Id
                     AND paddr.eor_employee_address_id = (SELECT TOP(1) eor_employee_address_id
                                                          FROM   Capspay.Eo_Eor_Employee_Address t2
                                                          WHERE  t2.eor_employee_id = emp.eor_employee_id
                                                                 AND t2.addr_type = 'P'
                                                                 AND t2.is_deleted = 0
                                                                 AND CONVERT(DATE, t2.effective_date) <= ig.pay_date
                                                          ORDER  BY
                                                           t2.effective_date DESC)
          GROUP      BY
            emp.eor_employee_id,
            ig.invoice_group_id,
            tch.timecard_header_id

          -- Check for unmapped pay-types 
          INSERT INTO #tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT          DISTINCT
                          ig.invoice_group_id,
                          0,
                          tcg.timecard_header_id,
                          emp.eor_employee_id,
                          'GTN',
                          'E',
                          concat(' has a row of pay with an unmapped pay-type on ', tcg.work_start_date)
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                     AND ig.is_deleted = 0
                                                     AND ps.is_deleted = 0
                                                     AND ig.invoice_group_id = @P_Invoice_Group_Id
          INNER JOIN      #tmp_gross_lines tcg ON tcg.pay_sheet_id = ps.pay_sheet_id
          LEFT OUTER JOIN Capspay.Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
                                                    AND pt.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
                                                         AND emp.is_deleted = 0
          WHERE           COALESCE(tcg.pay_type, '') = ''
                           OR COALESCE(pt.pay_type_id, 0) = 0
                           OR COALESCE(pt.pay_type, '') = '---'

          -- Issue Warnings, if any 
          INSERT INTO #tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT     ig.invoice_group_id,
                     0,
                     tch.timecard_header_id,
                     emp.eor_employee_id,
                     'GTN',
                     'W',
                     emp.warning_message
          FROM       Capspay.Pr_Invoice_Group IG
          INNER JOIN Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                             AND cl.is_deleted = 0
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                AND ps.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                               AND inv.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice_Sheet ivs ON inv.invoice_id = ivs.invoice_id
                                                     AND ps.eor_employee_id = ivs.eor_employee_id
                                                     AND ivs.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                       AND tch.is_deleted = 0
                                                       AND tch.timecard_header_adjusted_from_id IS NULL
          INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                            AND pb.is_deleted = 0
          INNER JOIN #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
          INNER JOIN Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
                                                             AND proj_emp.is_deleted = 0
          INNER JOIN Capspay.Em_Employee cl_emp ON proj_emp.employee_id = cl_emp.employee_id
                                                   AND cl_emp.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = cl_emp.eor_employee_id
                                                    AND @V_Ig_Eor = emp.eor_id
                                                    AND emp.is_deleted = 0
          WHERE      ig.is_deleted = 0
                     AND ig.invoice_group_id = @P_Invoice_Group_Id
                     AND COALESCE(emp.warning_message, '') > ' '
          GROUP      BY
            emp.eor_employee_id,
            emp.warning_message,
            ig.invoice_group_id,
            tch.timecard_header_id

          -- Check for Employees with inactive Recoup Deduction(s) 
          INSERT INTO #tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT     ig.invoice_group_id,
                     0,
                     tch.timecard_header_id,
                     emp.eor_employee_id,
                     'GTN',
                     'W',
                     'has one or more Recoup Deduction(s) that have not been activated'
          FROM       Capspay.Pr_Invoice_Group ig
          INNER JOIN Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                             AND cl.is_deleted = 0
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                AND ps.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                               AND inv.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice_Sheet ivs ON inv.invoice_id = ivs.invoice_id
                                                     AND ps.eor_employee_id = ivs.eor_employee_id
                                                     AND ivs.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                       AND tch.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Deduction tc_ded ON tch.timecard_header_id = tc_ded.timecard_header_id
                                                             AND tc_ded.is_deleted = 0
                                                             AND tch.timecard_header_adjusted_from_id IS NULL
          INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                            AND pb.is_deleted = 0
          INNER JOIN Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
                                                             AND proj_emp.is_deleted = 0
          INNER JOIN Capspay.Em_Employee cl_emp ON proj_emp.employee_id = cl_emp.employee_id
                                                   AND cl_emp.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = cl_emp.eor_employee_id
                                                    AND @V_Ig_Eor = emp.eor_id
                                                    AND emp.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee_Deduction ded ON emp.eor_employee_id = ded.eor_employee_id
                                                              AND ded.invoice_group_id != @P_Invoice_Group_Id
                                                              AND ded.is_active = 0
                                                              AND ded.is_deleted = 0
          INNER JOIN Capspay.Pr_Deduction_Type pr ON ded.deduction_type_id = pr.deduction_type_id
                                                     AND pr.is_deleted = 0
          INNER JOIN Capspay.Su_Lookup su ON pr.deduction_type = su.value
                                             AND su.lookup_name = 'DEDUCTION_TYPE_AUTO_RECOUP'
                                             AND su.is_deleted = 0
          WHERE      ig.is_deleted = 0
                     AND ig.invoice_group_id = @P_Invoice_Group_Id
          GROUP      BY
            emp.eor_employee_id,
            ig.invoice_group_id,
            tch.timecard_header_id

          -- Check for Non Citizen working outside of US rows
          INSERT INTO #tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT     ig.invoice_group_id,
                     0,
                     tch.timecard_header_id,
                     emp.eor_employee_id,
                     'GTN',
                     'W',
                     ' is a Non-Citizen working outside the U.S. No US Taxes will be processed'
          FROM       Capspay.Pr_Invoice_Group ig
          INNER JOIN Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                             AND cl.is_deleted = 0
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                AND ps.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                               AND inv.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice_Sheet ivs ON inv.invoice_id = ivs.invoice_id
                                                     AND ps.eor_employee_id = ivs.eor_employee_id
                                                     AND ivs.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                       AND tch.is_deleted = 0
                                                       AND tch.timecard_header_adjusted_from_id IS NULL
          INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                            AND pb.is_deleted = 0
          INNER JOIN #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
          INNER JOIN Capspay.Cl_Project_Location ploc ON tcg.project_location_id = ploc.project_location_id
                                                         AND ploc.country != 'US'
                                                         AND ploc.is_deleted = 0
          INNER JOIN Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
                                                             AND proj_emp.is_deleted = 0
          INNER JOIN Capspay.Em_Employee cl_emp ON proj_emp.employee_id = cl_emp.employee_id
                                                   AND cl_emp.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = cl_emp.eor_employee_id
                                                    AND @V_Ig_Eor = emp.eor_id
                                                    AND emp.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                             AND emp_m.is_deleted = 0
                                                             AND (emp_m.citizen_status = 'N'
                                                                   OR emp_m.citizen_status = 'A') -- Non Citizen or NRAs
          WHERE      ig.is_deleted = 0
                     AND ig.invoice_group_id = @P_Invoice_Group_Id
          GROUP      BY
            emp.eor_employee_id,
            ig.invoice_group_id,
            tch.timecard_header_id

          -- Check for missing Garnishment for employee's Pay Frequency
          INSERT INTO #tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT          ig.invoice_group_id,
                          0,
                          tch.timecard_header_id,
                          emp.eor_employee_id,
                          'GTN',
                          'W',
                          concat(' has a Garnishment that does not match their Pay Frequency (', MAX(emp.pay_frequency), ')')
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                                  AND cl.is_deleted = 0
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                     AND ps.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                                    AND inv.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice_Sheet ivs ON inv.invoice_id = ivs.invoice_id
                                                          AND ps.eor_employee_id = ivs.eor_employee_id
                                                          AND ivs.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                            AND tch.is_deleted = 0
                                                            AND tch.timecard_header_adjusted_from_id IS NULL
          INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                 AND pb.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                     AND proj.is_deleted = 0
          INNER JOIN      #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
          INNER JOIN      Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
                                                                  AND proj_emp.is_deleted = 0
          INNER JOIN      Capspay.Em_Employee cl_emp ON proj_emp.employee_id = cl_emp.employee_id
                                                        AND cl_emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = cl_emp.eor_employee_id
                                                         AND @V_Ig_Eor = emp.eor_id
                                                         AND emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee_Garnishment gar ON emp.eor_employee_id = gar.eor_employee_id
                                                                     AND COALESCE(gar.effective_date, '2000-01-01') <= ig.pay_date
                                                                     AND COALESCE(gar.expiry_date, '2099-01-01') >= ig.pay_date
                                                                     AND gar.is_active = 1
                                                                     AND gar.pay_cycle != emp.pay_frequency
                                                                     AND gar.is_deleted = 0
          LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Garnishment gar2 ON gar.eor_employee_id = gar2.eor_employee_id
                                                                      AND COALESCE(gar2.effective_date, '2000-01-01') <= ig.pay_date
                                                                      AND COALESCE(gar2.expiry_date, '2099-01-01') >= ig.pay_date
                                                                      AND gar2.pay_cycle = emp.pay_frequency
                                                                      AND gar.garnishment_type_id = gar2.garnishment_type_id
                                                                      AND COALESCE(gar.state, '') = COALESCE(gar2.state, '')
                                                                      AND COALESCE(gar.identifier, '') = COALESCE(gar2.identifier, '')
                                                                      AND COALESCE(gar.order_identifier, '') = COALESCE(gar2.order_identifier, '')
                                                                      AND COALESCE(gar.case_identifier, '') = COALESCE(gar2.case_identifier, '')
                                                                      --  AND gar2.is_active = 1							-- Uncomment if Garnishment must be active
                                                                      AND gar2.is_deleted = 0
          WHERE           ig.is_deleted = 0
                          AND ig.invoice_group_id = @P_Invoice_Group_Id
                          AND gar2.eor_employee_garnishment_id IS NULL
          GROUP           BY
            gar.eor_employee_id,
            gar.garnishment_type_id,
            COALESCE(gar.state, ''),
            COALESCE(gar.identifier, ''),
            COALESCE(gar.order_identifier, ''),
            COALESCE(gar.case_identifier, ''),
            ig.invoice_group_id,
            tch.timecard_header_id,
            emp.eor_employee_id

          -- Check for Employee being paid as more than 1 Employee Type within a Project when Client Flag set (Just Smuggler initially) 
          IF OBJECT_ID('tempdb..#zz_employee_types') IS NOT NULL
            DROP TABLE #zz_employee_types

          SELECT     ps.eor_employee_id,
                     emp_m.ssn,
                     emp.employee_type_id,
                     emp_m.first_name,
                     emp_m.last_name,
                     emp_m.middle_initial,
                     ig.invoice_group_id,
                     ig.project_id
          INTO       #zz_employee_types
          FROM       Capspay.Ps_Pay_Sheet ps
          INNER JOIN Capspay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
                                                    AND emp.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                             AND emp_m.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                    AND ig.is_deleted = 0
          INNER JOIN Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                             AND cl.is_deleted = 0
          WHERE      ps.is_deleted = 0
                     AND ps.invoice_group_id = @P_Invoice_Group_Id

          INSERT INTO #tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT     thisType.invoice_group_id,
                     0,
                     0,
                     thisType.eor_employee_id,
                     'GTN',
                     'W',
                     concat(' was paid as a different Employee Type in Invoice Group - ', ps.invoice_group_id)
          FROM       #zz_employee_types thisType
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON thisType.ssn = ps.ssn
                                                AND thisType.employee_type_id != ps.employee_type_id
                                                AND ps.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                       AND tch.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                    AND ig.invoice_group_id = @P_Invoice_Group_Id
                                                    AND thisType.project_id = ig.project_id
                                                    AND ig.is_finalized = 1
                                                    AND ig.is_deleted = 0
          GROUP      BY
            ps.eor_employee_id,
            thisType.employee_type_id,
            thisType.invoice_group_id,
            ps.employee_type_id,
            ps.invoice_group_id,
            thisType.eor_employee_id
          HAVING
            SUM(tch.total_gross) > 0.00
          ORDER      BY
            thisType.employee_type_id,
            thisType.invoice_group_id,
            ps.employee_type_id,
            ps.invoice_group_id

          IF OBJECT_ID('tempdb..#zz_employee_types') IS NOT NULL
            DROP TABLE #zz_employee_types

          INSERT INTO Capspay.Pr_Invoice_Messages
                      (invoice_id,
                       invoice_sheet_id,
                       message_type,-- AS Process_Type,
                       [message],-- AS compute_msg,
                       is_deleted,-- AS Deleted,
                       created_on,
                       created_by,
                       invoice_group_id,
                       severity)
          SELECT    DISTINCT
                    inv.invoice_id,
                    invs.invoice_sheet_id,
                    process_type,
                    concat(emp_m.ssn, ' - ', emp_m.first_name, ' ', emp_m.last_name, t1.err_message) AS compute_msg,
                    0 AS Deleted,
                    GETDATE() AS created_on,
                    @P_User_Id AS created_by,
                    t1.invoice_group_id,
                    t1.severity
          FROM      #tmp_invalid_timecards t1
          LEFT JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = t1.invoice_group_id
                                              AND inv.is_deleted = 0
          LEFT JOIN Capspay.Pr_Invoice_Sheet invs ON invs.invoice_id = inv.invoice_id
                                                     AND invs.eor_employee_id = t1.eor_employee_id
                                                     AND invs.is_deleted = 0
          LEFT JOIN Capspay.Eo_Eor_Employee eo ON eo.eor_employee_id = t1.eor_employee_id
                                                  AND eo.is_deleted = 0
          LEFT JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = eo.eor_employee_master_id
                                                            AND emp_m.is_deleted = 0

          SELECT @V_Bad_Rows = COUNT(invoice_group_id)
          FROM   Capspay.Pr_Invoice_Messages
          WHERE  message_type = 'GTN'
                 AND severity = 'E'
                 AND invoice_group_id = @P_Invoice_Group_Id
                 AND is_deleted = 0

          BAD_ROWS:

          IF @V_Bad_Rows > 0
            BEGIN
                SET @P_Proc_Return_Code = -1
                SET @V_Message = 'Pre GTN Validation Error.'

                RETURN
            END

          IF OBJECT_ID('tempdb..#tmp_invalid_timecards') IS NOT NULL
            DROP TABLE #tmp_invalid_timecards

          /*If all OK perform updates
            Delete System Generated 1-Time Deductions*/
          IF OBJECT_ID('tempdb..#zz_timecard_deduction') IS NOT NULL
            DROP TABLE #zz_timecard_deduction

          SELECT          t1.timecard_deduction_id
          INTO            #zz_timecard_deduction
          FROM            Capspay.Pa_Batch bat
          INNER JOIN      Capspay.Pr_Invoice inv ON inv.invoice_id = bat.invoice_id
                                                    AND inv.is_deleted = 0
                                                    AND bat.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.batch_id = bat.batch_id
                                                            AND tch.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_adjustment_id = tch.timecard_header_id
                                                                        AND tcha.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Deduction t1 ON t1.timecard_header_id = tch.timecard_header_id
                                                              AND (tcha.is_negative_adjustment = 0
                                                                    OR t1.note LIKE 'System Generated 1-Time Offsetting Deduction for previously Cashed amount%')
          INNER JOIN      Capspay.Pr_Deduction_Type pr ON t1.deduction_type_id = pr.deduction_type_id
                                                          AND pr.is_deleted = 0
          INNER JOIN      Capspay.Su_Lookup su ON pr.deduction_type = su.value
                                                  AND su.lookup_name = 'DEDUCTION_TYPE_AUTO_OFFSET'
                                                  AND su.value = 'OSET'
                                                  AND su.is_deleted = 0
          WHERE           inv.invoice_group_id = @P_Invoice_Group_Id

          UPDATE Capspay.Tc_Timecard_Deduction
          SET    is_deleted = 1,
                 updated_on = GETDATE(),
                 updated_by = @P_User_Id
          FROM   Capspay.Tc_Timecard_Deduction ded,
                 #zz_timecard_deduction zz
          WHERE  ded.timecard_deduction_id = zz.timecard_deduction_id

          IF OBJECT_ID('tempdb..#zz_timecard_deduction') IS NOT NULL
            DROP TABLE #zz_timecard_deduction

          -- Delete Recoup Deductions
          UPDATE Capspay.Eo_Eor_Employee_Deduction
          SET    is_deleted = 2
          FROM   Capspay.Eo_Eor_Employee_Deduction ded,
                 (SELECT     ig.invoice_group_id,
                             inv.invoice_id,
                             bat.batch_id,
                             tch.timecard_header_id,
                             ded.eor_employee_deduction_id
                  FROM       Capspay.Pr_Invoice_Group ig
                  INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                                       AND inv.is_deleted = 0
                  INNER JOIN Capspay.Pa_Batch bat ON bat.invoice_id = inv.invoice_id
                                                     AND bat.is_deleted = 0
                  INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = bat.batch_id
                                                               AND tch.is_deleted = 0
                  LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_adjustment_id = tch.timecard_header_id
                                                                           AND isnull(tcha.is_negative_adjustment, 0) = 0
                                                                           AND tcha.is_deleted = 0
                  INNER JOIN Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
                                                                     AND proj_emp.is_deleted = 0
                  INNER JOIN Capspay.Em_Employee cl_emp ON proj_emp.employee_id = cl_emp.employee_id -- AND emp.is_deleted = 0
                  INNER JOIN Capspay.Eo_Eor_Employee_Deduction ded ON cl_emp.eor_employee_id = ded.eor_employee_id
                                                                      AND ded.invoice_group_id = @P_Invoice_Group_Id -- AND ded.is_deleted = 0
                  INNER JOIN Capspay.Pr_Deduction_Type pr ON ded.deduction_type_id = pr.deduction_type_id
                                                             AND pr.is_deleted = 0
                  INNER JOIN Capspay.Su_Lookup su ON pr.deduction_type = su.value
                                                     AND su.lookup_name = 'DEDUCTION_TYPE_AUTO_RECOUP'
                                                     AND su.is_deleted = 0
                  WHERE      ig.invoice_group_id = @P_Invoice_Group_Id) tk
          WHERE  ded.eor_employee_deduction_id = tk.eor_employee_deduction_id

          -- Delete 1-Time Correction Deductions
          UPDATE Capspay.Tc_Timecard_Deduction
          SET    is_deleted = 1
          FROM   Capspay.Tc_Timecard_Deduction ded,
                 (SELECT     ig.invoice_group_id,
                             inv.invoice_id,
                             bat.batch_id,
                             tch.timecard_header_id,
                             ded2.timecard_deduction_id
                  FROM       Capspay.Pr_Invoice_Group ig
                  INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                                       AND inv.is_deleted = 0
                  INNER JOIN Capspay.Pa_Batch bat ON bat.invoice_id = inv.invoice_id
                                                     AND bat.is_deleted = 0
                  INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = bat.batch_id
                                                               AND tch.is_deleted = 0
                  LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_adjustment_id = tch.timecard_header_id
                                                                           AND isnull(tcha.is_negative_adjustment, 0) = 0
                                                                           AND tcha.is_deleted = 0
                  INNER JOIN Capspay.Tc_Timecard_Deduction ded2 ON tch.timecard_header_id = ded2.timecard_header_id -- AND ded2.is_deleted = 0
                  INNER JOIN Capspay.Pr_Deduction_Type pr ON ded2.deduction_type_id = pr.deduction_type_id
                                                             AND pr.is_deleted = 0
                  INNER JOIN Capspay.Su_Lookup su ON pr.deduction_type = su.value
                                                     AND (su.lookup_name = 'DEDUCTION_TYPE_GARN_CORRECTION'
                                                           OR su.lookup_name = 'DEDUCTION_TYPE_MTF_CORRECTION')
                                                     AND su.is_deleted = 0
                  WHERE      ig.invoice_group_id = @P_Invoice_Group_Id) tk
          WHERE  ded.timecard_deduction_id = tk.timecard_deduction_id

          -- Delete Positive (being created in this IG) and Negative (being used in this IG) Garnishment Credits
          UPDATE Capspay.Eo_Eor_Employee_Garnishment_Credit
          SET    is_deleted = 1
          WHERE  invoice_group_id = @P_Invoice_Group_Id

          -- Delete Positive (being created in this IG) and Negative (being used in this IG) MTF Credits
          UPDATE Capspay.Eo_Eor_Employee_Minor_Trust_Fund_Credit
          SET    is_deleted = 1
          WHERE  invoice_group_id = @P_Invoice_Group_Id

          UPDATE Capspay.Ps_Deduction
          SET    is_deleted = 1
          FROM   Capspay.Ps_Pay_Sheet ps
                 INNER JOIN Capspay.Ps_Deduction pd ON pd.pay_sheet_id = ps.pay_sheet_id
                                                       AND pd.is_deleted = 0
                                                       AND ps.is_deleted = 0
                                                       AND pd.eor_employee_garnishment_id IS NULL
                                                       AND pd.eor_employee_minor_trust_fund_id IS NULL
          WHERE  ps.invoice_group_id = @P_Invoice_Group_Id
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

Go 
