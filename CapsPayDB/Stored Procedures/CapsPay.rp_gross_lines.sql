SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[rp_gross_lines](@P_Timecard_Header_Id AS Capspay.[utp_tbl_id] READONLY)
AS
  BEGIN
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
  DROP TABLE IF EXISTS #tmp_TimecardHeaderId
  CREATE TABLE #tmp_TimecardHeaderId
    (id BIGINT)

  INSERT INTO @V_Tbl_Timecard_Header_Id
  SELECT id FROM @P_Timecard_Header_Id

      --Gross
      SELECT          cl.client_id,
                      cl.am_customer_num,
                      proj.project_id,
                      proj.proj_name,
                      ig.invoice_group_id,
                      ig.pay_date Invoiced_Date,
                      emp_m.ssn,
                      inv.invoice_id,
                      inv.invoice_num,
                      pb.batch_id,
                      tch.timecard_header_id,
                      tcd.timecard_day_id,
                      tcg.timecard_gross_id,
                      NULL AS Timecard_Expense_Id,
                      NULL AS Timecard_Other_Pay_Id,
                      ISNULL(tcg.project_employee_id, tch.project_employee_id) AS Project_Employee_Id,
                      tch.eor_employee_id,
                      cont.contract_id,
                      un.union_local_id,
                      un.union_id,
                      tch.hire_location_id,
                      ISNULL(tcg.voucher_number, tch.voucher_number) AS Voucher_Number,
                      loc.location_id,
                      proj_loc.project_location_id,
                      COALESCE(tcg.client_prod_job_num_id, tcd.client_prod_job_num_id, tch.client_prod_job_num_id) AS Client_Prod_Job_Num_Id,
                      occ.occupation_id,
                      sched_occ.schedule_occupation_id,
                      --tcg.work_status,
                      sched_occ.occ_code,
                      sched_occ.[description] AS occ_desc,
                      COALESCE(tcg.pay_rate, tcd.pay_rate, tch.pay_rate) AS pay_rate,
                      COALESCE(tcg.hourly_pay_rate, tcd.hourly_pay_rate, tch.hourly_pay_rate) AS Hourly_Pay_Rate,
                      COALESCE(tcg.hourly_ot_rate, tcd.hourly_ot_rate, tch.hourly_ot_rate) AS Hourly_Ot_Rate,
                      --tcd.g_guarantee_hours,
                      ISNULL(tcg.work_start_date, tcd.g_date) AS Work_Start_Date,
                      ISNULL(tcg.work_end_date, tcd.g_date) AS Work_End_Date,
                      --tcd.g_grid_index,
                      tch.rate_units,
                      --ISNULL(tcg.work_day_num, tcd.g_work_day_num) AS Work_Day_Num,
                      tcg.work_state,
                      COALESCE(tcg.tk1_val, tcd.tk1_val, tch_tk.tk1_val) AS tk1_val,
                      COALESCE(tcg.tk2_val, tcd.tk2_val, tch_tk.tk2_val) AS tk2_val,
                      COALESCE(tcg.tk3_val, tcd.tk3_val, tch_tk.tk3_val) AS tk3_val,
                      COALESCE(tcg.tk4_val, tcd.tk4_val, tch_tk.tk4_val) AS tk4_val,
                      COALESCE(tcg.tk5_val, tcd.tk5_val, tch_tk.tk5_val) AS tk5_val,
                      COALESCE(tcg.tk6_val, tcd.tk6_val, tch_tk.tk6_val) AS tk6_val,
                      COALESCE(tcg.tk7_val, tcd.tk7_val, tch_tk.tk7_val) AS tk7_val,
                      COALESCE(tcg.tk8_val, tcd.tk8_val, tch_tk.tk8_val) AS tk8_val,
                      COALESCE(tcg.tk9_val, tcd.tk9_val, tch_tk.tk9_val) AS tk9_val,
                      COALESCE(tcg.tk10_val, tcd.tk10_val, tch_tk.tk10_val) AS tk10_val,
                      tcg.pay_type_code AS Pay_Type_Code,
                      tcg.pay_type,
                      tcg.g_calc_pay_rate AS calc_rate,
                      tcg.g_mult AS multiplier,
                      tcg.g_hours AS pay_units,
                      tcg.g_gross AS pay_amount,
                      tcg.actual_work_hours,
                      tcg.g_pension_hours AS pension_hours,
                      tcg.hourly_scale_rate,
                      tcg.benefit_hourly_scale_rate,
                      tcg.sort_order,
                      tcg.pay_type_id,
                      tcg.is_multiple,
                      tcg.is_usage,
                      tcg.is_other_pay,
                      tcg.scale,
                      tcg.is_vacationable AS is_vacation,
                      tcg.is_holidayable AS is_holiday,
                      tcg.is_misc,
                      tcg.is_expense,
                      tcg.is_taxable,
                      tcg.is_compable,
                      tcg.is_pensionable AS is_fringeable,
                      tcg.is_commissionable,
                      tcg.is_feesable,
                      tcg.rev_mask,
                      tcg.exp_mask,
                      --tcg.work_zone,
                      --tcg.is_on_prod,
                      tcg.job_gl,
                      tcg.proj_gl,
                      tcg.work_div,
                      tcg.work_dept,
                      tcg.rev_mask_corp,
                      tcg.exp_mask_corp,
                      tcg.is_supplemental_pay,
                      tcg.geocode,
                      ps.pay_sheet_id,
                      ps.pay_date AS Check_Date,
                      tcg.is_override_pay_amount,
                      tcg.is_hide_rate,
                      tcg.is_override_sick_time_hours,
                      tcg.sick_time_hours
      FROM            Capspay.Tc_Timecard_Header tch
      INNER JOIN      @V_Tbl_Timecard_Header_Id p ON p.id = tch.timecard_header_id
      INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                     AND tcd.is_deleted = 0
      INNER JOIN      CapsPay.vw_tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                       AND tcg.timecard_day_id = tcd.timecard_day_id
                                                       AND tcg.is_deleted = 0
      INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                             AND pb.is_deleted = 0
      INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                 AND proj.is_deleted = 0
      INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                              AND cl.is_deleted = 0
      LEFT JOIN       Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                AND inv.is_deleted = 0
      LEFT JOIN       Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                     AND ig.is_deleted = 0
      LEFT JOIN       Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                     AND emp.is_deleted = 0
                                                     AND emp.eor_id = cl.eor_id
      LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                              AND emp_m.is_deleted = 0
      INNER JOIN      Capspay.Em_Occupation occ ON occ.occupation_id = COALESCE(tcg.occupation_id, tcd.occupation_id, tch.occupation_id)
                                                   AND occ.is_deleted = 0
      INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = COALESCE(tcg.Schedule_Occupation_Id, tcd.Schedule_Occupation_Id, occ.schedule_occupation_id)
                                                                  AND sched_occ.is_deleted = 0
      INNER JOIN      Capspay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                   AND sched.is_deleted = 0
      LEFT JOIN       Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = COALESCE(tcg.project_location_id, tcd.project_location_id, tch.project_location_id)
                                                              AND proj_loc.is_deleted = 0
      INNER JOIN      Capspay.Su_Location loc ON loc.location_id = COALESCE(proj_loc.location_id, tcd.location_id)
                                                 AND loc.is_deleted = 0
      INNER JOIN      Capspay.Hg_Contract cont ON cont.contract_id = ISNULL(tcg.contract_id, tch.contract_id)
                                                  AND cont.is_deleted = 0
      INNER JOIN      Capspay.Ax_Union_Local un ON un.union_local_id = ISNULL(tcg.union_local_id, tch.union_local_id)
                                                   AND un.is_deleted = 0
      LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                              AND tch_tk.is_deleted = 0
      LEFT OUTER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                 AND ps.is_deleted = 0
      WHERE           tch.is_deleted = 0
      UNION ALL
      --Hour card expenses with no timecard day
      SELECT          cl.client_id,
                      cl.am_customer_num,
                      proj.project_id,
                      proj.proj_name,
                      ig.invoice_group_id,
                      ig.pay_date Invoiced_Date,
                      emp_m.ssn,
                      inv.invoice_id,
                      inv.invoice_num,
                      pb.batch_id,
                      tch.timecard_header_id,
                      NULL AS timecard_day_id,
                      tcg.timecard_gross_id,
                      NULL AS Timecard_Expense_Id,
                      NULL AS Timecard_Other_Pay_Id,
                      ISNULL(tcg.project_employee_id, tch.project_employee_id) AS Project_Employee_Id,
                      tch.eor_employee_id,
                      cont.contract_id,
                      un.union_local_id,
                      un.union_id,
                      tch.hire_location_id,
                      ISNULL(tcg.voucher_number, tch.voucher_number) AS Voucher_Number,
                      loc.location_id,
                      proj_loc.project_location_id,
                      COALESCE(tcg.client_prod_job_num_id, tch.client_prod_job_num_id) AS Client_Prod_Job_Num_Id,
                      occ.occupation_id,
                      sched_occ.schedule_occupation_id,
                      --tcg.work_status,
                      sched_occ.occ_code,
                      sched_occ.[description] AS occ_desc,
                      COALESCE(tcg.pay_rate, tch.pay_rate) AS pay_rate,
                      COALESCE(tcg.hourly_pay_rate, tch.hourly_pay_rate) AS Hourly_Pay_Rate,
                      COALESCE(tcg.hourly_ot_rate, tch.hourly_ot_rate) AS Hourly_Ot_Rate,
                      --tcd.g_guarantee_hours,
                      tcg.work_start_date AS Work_Start_Date,
                      tcg.work_end_date AS Work_End_Date,
                      --tcd.g_grid_index,
                      tch.rate_units,
                      --ISNULL(tcg.work_day_num, tcd.g_work_day_num) AS Work_Day_Num,
                      tcg.work_state,
                      COALESCE(tcg.tk1_val, tch_tk.tk1_val) AS tk1_val,
                      COALESCE(tcg.tk2_val, tch_tk.tk2_val) AS tk2_val,
                      COALESCE(tcg.tk3_val, tch_tk.tk3_val) AS tk3_val,
                      COALESCE(tcg.tk4_val, tch_tk.tk4_val) AS tk4_val,
                      COALESCE(tcg.tk5_val, tch_tk.tk5_val) AS tk5_val,
                      COALESCE(tcg.tk6_val, tch_tk.tk6_val) AS tk6_val,
                      COALESCE(tcg.tk7_val, tch_tk.tk7_val) AS tk7_val,
                      COALESCE(tcg.tk8_val, tch_tk.tk8_val) AS tk8_val,
                      COALESCE(tcg.tk9_val, tch_tk.tk9_val) AS tk9_val,
                      COALESCE(tcg.tk10_val, tch_tk.tk10_val) AS tk10_val,
                      tcg.pay_type_code AS Pay_Type_Code,
                      tcg.pay_type,
                      tcg.g_calc_pay_rate AS calc_rate,
                      tcg.g_mult AS multiplier,
                      tcg.g_hours AS pay_units,
                      tcg.g_gross AS pay_amount,
                      tcg.actual_work_hours,
                      tcg.g_pension_hours AS pension_hours,
                      tcg.hourly_scale_rate,
                      tcg.benefit_hourly_scale_rate,
                      tcg.sort_order,
                      tcg.pay_type_id,
                      tcg.is_multiple,
                      tcg.is_usage,
                      tcg.is_other_pay,
                      tcg.scale,
                      tcg.is_vacationable AS is_vacation,
                      tcg.is_holidayable AS is_holiday,
                      tcg.is_misc,
                      tcg.is_expense,
                      tcg.is_taxable,
                      tcg.is_compable,
                      tcg.is_pensionable AS is_fringeable,
                      tcg.is_commissionable,
                      tcg.is_feesable,
                      tcg.rev_mask,
                      tcg.exp_mask,
                      --tcg.work_zone,
                      --tcg.is_on_prod,
                      tcg.job_gl,
                      tcg.proj_gl,
                      tcg.work_div,
                      tcg.work_dept,
                      tcg.rev_mask_corp,
                      tcg.exp_mask_corp,
                      tcg.is_supplemental_pay,
                      tcg.geocode,
                      ps.pay_sheet_id,
                      ps.pay_date AS Check_Date,
                      tcg.is_override_pay_amount,
                      tcg.is_hide_rate,
                      tcg.is_override_sick_time_hours,
                      tcg.sick_time_hours
      FROM            Capspay.Tc_Timecard_Header tch
      INNER JOIN      @V_Tbl_Timecard_Header_Id p ON p.id = tch.timecard_header_id
      INNER JOIN      CapsPay.vw_tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                       AND tcg.is_deleted = 0
      INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                             AND pb.is_deleted = 0
      INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                 AND proj.is_deleted = 0
      INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                              AND cl.is_deleted = 0
      LEFT JOIN       Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                AND inv.is_deleted = 0
      LEFT JOIN       Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                     AND ig.is_deleted = 0
      LEFT JOIN       Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                     AND emp.is_deleted = 0
                                                     AND emp.eor_id = cl.eor_id
      LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                              AND emp_m.is_deleted = 0
      INNER JOIN      Capspay.Em_Occupation occ ON occ.occupation_id = COALESCE(tcg.occupation_id, tch.occupation_id)
                                                   AND occ.is_deleted = 0
      INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = COALESCE(tcg.Schedule_Occupation_Id, occ.schedule_occupation_id)
                                                                  AND sched_occ.is_deleted = 0
      INNER JOIN      Capspay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                   AND sched.is_deleted = 0
      LEFT JOIN       Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = ISNULL(tcg.project_location_id, tch.project_location_id)
                                                              AND proj_loc.is_deleted = 0
      INNER JOIN      Capspay.Su_Location loc ON loc.location_id = proj_loc.location_id
                                                 AND loc.is_deleted = 0
      INNER JOIN      Capspay.Hg_Contract cont ON cont.contract_id = ISNULL(tcg.contract_id, tch.contract_id)
                                                  AND cont.is_deleted = 0
      INNER JOIN      Capspay.Ax_Union_Local un ON un.union_local_id = ISNULL(tcg.union_local_id, tch.union_local_id)
                                                   AND un.is_deleted = 0
      LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                              AND tch_tk.is_deleted = 0
      LEFT OUTER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                 AND ps.is_deleted = 0
      WHERE           tch.is_deleted = 0
                      AND tcg.timecard_day_id IS NULL
      --Expenses
      UNION ALL
      SELECT          cl.client_id,
                      cl.am_customer_num,
                      proj.project_id,
                      proj.proj_name,
                      ig.invoice_group_id,
                      ig.pay_date Invoiced_Date,
                      emp_m.ssn,
                      inv.invoice_id,
                      inv.invoice_num,
                      pb.batch_id,
                      tch.timecard_header_id,
                      NULL AS timecard_day_id,
                      NULL AS timecard_gross_id,
                      tce.timecard_expense_id AS Timecard_Expense_Id,
                      NULL AS Timecard_Other_Pay_Id,
                      tch.project_employee_id AS Project_Employee_Id,
                      tch.eor_employee_id,
                      cont.contract_id,
                      un.union_local_id,
                      un.union_id,
                      tch.hire_location_id,
                      tch.voucher_number AS Voucher_Number,
                      loc.location_id,
                      proj_loc.project_location_id,
                      COALESCE(tce.client_prod_job_num_id, tch.client_prod_job_num_id) AS Client_Prod_Job_Num_Id,
                      occ.occupation_id,
                      sched_occ.schedule_occupation_id,
                      --NULL AS work_status,
                      sched_occ.occ_code,
                      sched_occ.[description] AS occ_desc,
                      tce.expense_rate AS pay_rate,
                      tch.hourly_pay_rate AS Hourly_Pay_Rate,
                      tch.hourly_ot_rate AS Hourly_Ot_Rate,
                      --0 AS g_guarantee_hours,
                      tce.expense_date AS Work_Start_Date,
                      tce.expense_date AS Work_End_Date,
                      --99 AS g_grid_index,
                      tch.rate_units,
                      --99 AS Work_Day_Num,
                      loc.loc_state AS work_state,
                      COALESCE(tce.tk1_val, tch_tk.tk1_val) AS tk1_val,
                      COALESCE(tce.tk2_val, tch_tk.tk2_val) AS tk2_val,
                      COALESCE(tce.tk3_val, tch_tk.tk3_val) AS tk3_val,
                      COALESCE(tce.tk4_val, tch_tk.tk4_val) AS tk4_val,
                      COALESCE(tce.tk5_val, tch_tk.tk5_val) AS tk5_val,
                      COALESCE(tce.tk6_val, tch_tk.tk6_val) AS tk6_val,
                      COALESCE(tce.tk7_val, tch_tk.tk7_val) AS tk7_val,
                      COALESCE(tce.tk8_val, tch_tk.tk8_val) AS tk8_val,
                      COALESCE(tce.tk9_val, tch_tk.tk9_val) AS tk9_val,
                      COALESCE(tce.tk10_val, tch_tk.tk10_val) AS tk10_val,
                      exp_def.expense_code AS Pay_Type_Code,
                      exp_def.am_pay_code AS Pay_type,
                      tce.expense_rate AS calc_rate,
                      100 AS multiplier,
                      tce.expense_quantity AS pay_units,
                      tce.expense_amount AS pay_amount,
                      0 AS actual_work_hours,
                      IIF(tce.is_fringeable = 1, IIF(tce.expense_quantity = 0, 1.0, tce.expense_quantity), 0) AS pension_hours,
                      0 AS hourly_scale_rate,
                      0 AS benefit_hourly_scale_rate,
                      tce.sort_order AS sort_order,
                      tce.pay_type_id,
                      tce.is_multiple AS is_multiple,
                      tce.is_usage AS is_usage,
                      0 AS is_other_pay,
                      scale AS scale,
                      tce.is_vacation AS is_vacation,
                      tce.is_holiday AS is_holiday,
                      tce.is_misc AS is_misc,
                      tce.is_expense AS is_expense,
                      tce.is_taxable,
                      tce.is_compable AS is_compable,
                      tce.is_fringeable AS is_fringeable,
                      tce.is_commissionable AS is_commissionable,
                      tce.is_feesable AS is_feesable,
                      tce.rev_mask AS rev_mask,
                      tce.exp_mask AS exp_mask,
                      --NULL AS work_zone,
                      --0 AS is_on_prod,
                      NULL AS job_gl,
                      NULL AS proj_gl,
                      NULL AS work_div,
                      NULL AS work_dept,
                      rev_mask_corp AS rev_mask_corp,
                      exp_mask_corp AS exp_mask_corp,
                      is_supplemental_pay AS is_supplemental_pay,
                      loc.geocode,
                      ps.pay_sheet_id,
                      ps.pay_date AS Check_Date,
                      0 AS is_override_pay_amount,
                      0 AS is_hide_rate,
                      0 AS is_override_sick_time_hours,
                      0 AS sick_time_hours
      FROM            Capspay.Tc_Timecard_Header tch
      INNER JOIN      @V_Tbl_Timecard_Header_Id p ON p.id = tch.timecard_header_id
      INNER JOIN      CapsPay.vw_tc_expense tce ON tce.timecard_header_id = tch.timecard_header_id
                                                AND tce.is_deleted = 0
      INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                             AND pb.is_deleted = 0
      INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                 AND proj.is_deleted = 0
      INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                              AND cl.is_deleted = 0
      LEFT JOIN       Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                AND inv.is_deleted = 0
      LEFT JOIN       Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                     AND ig.is_deleted = 0
      LEFT JOIN       Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                     AND emp.is_deleted = 0
                                                     AND emp.eor_id = cl.eor_id
      LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                              AND emp_m.is_deleted = 0
      INNER JOIN      Capspay.Em_Occupation occ ON occ.occupation_id = tch.occupation_id
      INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = COALESCE(tce.Schedule_Occupation_Id, occ.schedule_occupation_id)
                                                                  AND sched_occ.is_deleted = 0
      INNER JOIN      Capspay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                   AND sched.is_deleted = 0
      LEFT JOIN       Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = ISNULL(tce.project_location_id, tch.project_location_id)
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
                      AND ISNULL(tch.timecard_type_id, 0) != 5
      --Other Pay
      UNION ALL
      SELECT          cl.client_id,
                      cl.am_customer_num,
                      proj.project_id,
                      proj.proj_name,
                      ig.invoice_group_id,
                      ig.pay_date Invoiced_Date,
                      emp_m.ssn,
                      inv.invoice_id,
                      inv.invoice_num,
                      pb.batch_id,
                      tch.timecard_header_id,
                      NULL AS timecard_day_id,
                      NULL AS timecard_gross_id,
                      NULL AS Timecard_Expense_Id,
                      tco.timecard_other_pay_id AS Timecard_Other_Pay_Id,
                      tch.project_employee_id AS Project_Employee_Id,
                      tch.eor_employee_id,
                      cont.contract_id,
                      un.union_local_id,
                      un.union_id,
                      tch.hire_location_id,
                      tch.voucher_number AS Voucher_Number,
                      loc.location_id,
                      proj_loc.project_location_id,
                      tch.client_prod_job_num_id AS Client_Prod_Job_Num_Id,
                      occ.occupation_id,
                      sched_occ.schedule_occupation_id,
                      --NULL AS work_status,
                      sched_occ.occ_code,
                      sched_occ.[description] AS occ_desc,
                      tco.other_pay_rate AS pay_rate,
                      tch.hourly_pay_rate AS Hourly_Pay_Rate,
                      tch.hourly_ot_rate AS Hourly_Ot_Rate,
                      --0 AS g_guarantee_hours,
                      tco.other_pay_date AS Work_Start_Date,
                      tco.other_pay_date AS Work_End_Date,
                      --NULL AS g_grid_index,
                      tch.rate_units,
                      --NULL AS Work_Day_Num,
                      loc.loc_state AS work_state,
                      COALESCE(tco.tk1_val, tch_tk.tk1_val) AS tk1_val,
                      COALESCE(tco.tk2_val, tch_tk.tk2_val) AS tk2_val,
                      COALESCE(tco.tk3_val, tch_tk.tk3_val) AS tk3_val,
                      COALESCE(tco.tk4_val, tch_tk.tk4_val) AS tk4_val,
                      COALESCE(tco.tk5_val, tch_tk.tk5_val) AS tk5_val,
                      COALESCE(tco.tk6_val, tch_tk.tk6_val) AS tk6_val,
                      COALESCE(tco.tk7_val, tch_tk.tk7_val) AS tk7_val,
                      COALESCE(tco.tk8_val, tch_tk.tk8_val) AS tk8_val,
                      COALESCE(tco.tk9_val, tch_tk.tk9_val) AS tk9_val,
                      COALESCE(tco.tk10_val, tch_tk.tk10_val) AS tk10_val,
                      other_pay_def.other_pay_code AS Pay_Type_Code,
                      other_pay_def.am_pay_code AS Pay_type,
                      tco.other_pay_rate AS calc_rate,
                      100 AS multiplier,
                      tco.other_pay_quantity AS pay_units,
                      tco.other_pay_total_gross AS pay_amount,
                      0 AS actual_work_hours,
                      IIF(tco.is_fringeable = 1, IIF(tco.other_pay_quantity = 0, 1.0, tco.other_pay_quantity), 0) AS pension_hours,
                      0 AS hourly_scale_rate,
                      0 AS benefit_hourly_scale_rate,
                      sort_order AS sort_order,
                      tco.pay_type_id,
                      is_multiple AS is_multiple,
                      is_usage AS is_usage,
                      1 AS is_other_pay,
                      scale AS scale,
                      is_vacation is_vacation,
                      is_holiday is_holiday,
                      is_misc AS is_misc,
                      is_expense AS is_expense,
                      is_taxable AS is_taxable,
                      is_compable AS is_compable,
                      is_fringeable is_fringeable,
                      is_commissionable AS is_commissionable,
                      is_feesable AS is_feesable,
                      rev_mask AS rev_mask,
                      exp_mask AS exp_mask,
                      --NULL AS work_zone,
                      --1 AS is_on_prod,
                      NULL AS job_gl,
                      NULL AS proj_gl,
                      NULL AS work_div,
                      NULL AS work_dept,
                      rev_mask_corp AS rev_mask_corp,
                      exp_mask_corp AS exp_mask_corp,
                      tco.is_supplemental_pay AS is_supplemental_pay,
                      loc.geocode,
                      ps.pay_sheet_id,
                      ps.pay_date AS Check_Date,
                      0 AS is_override_pay_amount,
                      0 AS is_hide_rate,
                      0 AS is_override_sick_time_hours,
                      0 AS sick_time_hours
      FROM            Capspay.Tc_Timecard_Header tch
      INNER JOIN      @V_Tbl_Timecard_Header_Id p ON p.id = tch.timecard_header_id
      INNER JOIN      CapsPay.vw_Tc_Other_Pay tco ON tco.timecard_header_id = tch.timecard_header_id
                                                  AND tco.is_deleted = 0
      INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                             AND pb.is_deleted = 0
      INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                 AND proj.is_deleted = 0
      INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                              AND cl.is_deleted = 0
      LEFT JOIN       Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                AND inv.is_deleted = 0
      LEFT JOIN       Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                     AND ig.is_deleted = 0
      LEFT JOIN       Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                     AND emp.is_deleted = 0
                                                     AND emp.eor_id = cl.eor_id
      LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                              AND emp_m.is_deleted = 0
      INNER JOIN      Capspay.Em_Occupation occ ON occ.occupation_id = tch.occupation_id
      INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = COALESCE(tco.Schedule_Occupation_Id, occ.schedule_occupation_id)
                                                                  AND sched_occ.is_deleted = 0
      INNER JOIN      Capspay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                   AND sched.is_deleted = 0
      LEFT JOIN       Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = tch.project_location_id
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
                      AND ISNULL(tch.timecard_type_id, 0) != 5
  END 


GO
