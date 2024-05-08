SET QUOTED_IDENTIFIER OFF

GO

SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[rp_stt_earnings_ftv] @P_Eor_Id                TINYINT,
                                                 @P_Invoice_Group_Id_From BIGINT,
                                                 @P_Invoice_Group_Id_To   BIGINT,
                                                 @P_Invoice_Id_From       BIGINT,
                                                 @P_Invoice_Id_To         BIGINT,
                                                 @P_Batch_Id_From         BIGINT,
                                                 @P_Batch_Id_To           BIGINT,
                                                 @P_Office_Id             TINYINT,
                                                 @P_Client_Id             VARCHAR(MAX),
                                                 @P_Project_Id            VARCHAR(MAX),
                                                 @P_Union_Local_Id_From   INT,
                                                 @P_Union_Local_Id_To     INT,
                                                 @P_Contract_Id_From      INT,
                                                 @P_Contract_Id_To        INT,
                                                 @P_Invoice_Date_From     DATE,
                                                 @P_Invoice_Date_To       DATE,
                                                 @P_Check_Date_From       DATE,
                                                 @P_Check_Date_To         DATE,
                                                 @P_Work_Start_Date_From  DATE,
                                                 @P_Work_Start_Date_To    DATE,
                                                 @P_Work_State_From       VARCHAR(50),
                                                 @P_Work_State_To         VARCHAR(50),
                                                 @P_Is_Gtn_Process        BIT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      BEGIN TRY
          DECLARE @Sql NVARCHAR(MAX);

          IF @P_Is_Gtn_Process IS NULL
            SET @P_Is_Gtn_Process = 0

          SELECT *,
                 CAST(0 AS BIGINT) AS timecard_gross_id
          INTO   #stt_earnings_clone1
          FROM   #stt_earnings
          WHERE  1 = 2;

          IF OBJECT_ID('tempdb..#tmp_Client_Id') IS NOT NULL
            DROP TABLE #tmp_client_id

          IF OBJECT_ID('tempdb..#tmp_project_Id') IS NOT NULL
            DROP TABLE #tmp_project_id

          CREATE TABLE #tmp_client_id
            (
               client_id INT
            )

          SET @Sql='INSERT INTO #tmp_client_id Select '
                   + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

          EXEC sp_executesql
            @Sql

          CREATE TABLE #tmp_project_id
            (
               project_id INT
            )

          SET @Sql='INSERT INTO #tmp_project_id Select '
                   + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

          EXEC sp_executesql
            @Sql

          IF @P_Is_Gtn_Process = 0
            BEGIN
                INSERT INTO #tmp_gross_lines
                SELECT *
                FROM   (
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
                                       tcg.client_prod_job_num_id AS Client_Prod_Job_Num_Id,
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
                                       tcg.is_deleted,
                                       tcg.update_count,
                                       tcg.updated_on,
                                       tcg.updated_by,
                                       tcg.is_hide_rate,
                                       tcg.is_override_sick_time_hours,
                                       tcg.sick_time_hours,
									   tcg.Is_Meal_Penalty
                       FROM            Capspay.Tc_Timecard_Header tch
                       INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                              AND pb.is_deleted = 0
                       INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                                  AND proj.is_deleted = 0
                                                                  AND (@P_Project_Id IS NULL
                                                                        OR proj.project_id IN (@P_Project_Id))
                       INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                                               AND cl.is_deleted = 0
                                                               AND (@P_Client_Id IS NULL
                                                                     OR cl.client_id IN (@P_Client_Id))
                       INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                                      AND tcd.is_deleted = 0
                       INNER JOIN      CapsPay.vw_tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                        AND tcg.timecard_day_id = tcd.timecard_day_id
                                                                        AND tcg.is_deleted = 0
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
                       INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                   AND sched_occ.is_deleted = 0
                       INNER JOIN      Capspay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                                    AND sched.is_deleted = 0
                       INNER JOIN      Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = COALESCE(tcg.project_location_id, tcd.project_location_id, tch.project_location_id)
                                                                               AND proj_loc.is_deleted = 0
                       INNER JOIN      Capspay.Su_Location loc ON loc.location_id = COALESCE(proj_loc.location_id, tcd.location_id)
                                                                  AND loc.is_deleted = 0
                       INNER JOIN      Capspay.Hg_Contract cont ON cont.contract_id = ISNULL(tcg.contract_id, tch.contract_id)
                                                                   AND cont.is_deleted = 0
                       INNER JOIN      Capspay.Ax_Union_Local un ON un.union_local_id = ISNULL(tcg.union_local_id, tch.union_local_id)
                                                                    AND un.is_deleted = 0
                       LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                               AND tch_tk.is_deleted = 0
                       INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                                  AND ps.is_deleted = 0
                       LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = tcg.client_prod_job_num_id
                                                                              AND cpjn.is_deleted = 0
                       WHERE           tch.is_deleted = 0
                                       AND ig.eor_id = @P_Eor_Id
                                       AND (@P_Office_Id IS NULL
                                             OR ig.office_id = @P_Office_Id)
                                       AND (@P_Client_Id IS NULL
                                             OR (Cl.client_id IN (SELECT *
                                                                  FROM   #tmp_client_id)))
                                       AND (@P_Project_Id IS NULL
                                             OR (Proj.project_id IN (SELECT *
                                                                     FROM   #tmp_project_id)))
                                       AND (@P_Invoice_Group_Id_From IS NULL
                                             OR (ig.invoice_group_id BETWEEN @P_Invoice_Group_Id_From AND @P_Invoice_Group_Id_To))
                                       AND (@P_Invoice_Id_From IS NULL
                                             OR (inv.invoice_num BETWEEN @P_Invoice_Id_From AND @P_Invoice_Id_To))
                                       AND (@P_Batch_Id_From IS NULL
                                             OR (pb.batch_id BETWEEN @P_Batch_Id_From AND @P_Batch_Id_To))
                                       AND (@P_Work_State_From IS NULL
                                             OR (tcg.work_state >= @P_Work_State_From
                                                 AND tcg.work_state <= @P_Work_State_To))
                                       AND (@P_Invoice_Date_From IS NULL
                                             OR (ig.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To))
                                       AND (@P_Work_Start_Date_From IS NULL
                                             OR (ISNULL(tcg.work_start_date, tcd.g_date) BETWEEN @P_Work_Start_Date_From AND @P_Work_Start_Date_To))
                                       AND (@P_Union_Local_Id_From IS NULL
                                             OR (un.union_local_id BETWEEN @P_Union_Local_Id_From AND @P_Union_Local_Id_To))
                                       AND (@P_Contract_Id_From IS NULL
                                             OR (cont.contract_id BETWEEN @P_Contract_Id_From AND @P_Contract_Id_To))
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
                                       tcg.client_prod_job_num_id AS Client_Prod_Job_Num_Id,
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
                                       tcg.is_deleted,
                                       tcg.update_count,
                                       tcg.updated_on,
                                       tcg.updated_by,
                                       tcg.is_hide_rate,
                                       tcg.is_override_sick_time_hours,
                                       tcg.sick_time_hours,
									   tcg.Is_Meal_Penalty
                       FROM            Capspay.Tc_Timecard_Header tch
                       INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                              AND pb.is_deleted = 0
                       INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                                  AND proj.is_deleted = 0
                                                                  AND (@P_Project_Id IS NULL
                                                                        OR proj.project_id IN (@P_Project_Id))
                       INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                                               AND cl.is_deleted = 0
                                                               AND (@P_Client_Id IS NULL
                                                                     OR cl.client_id IN (@P_Client_Id))
                       INNER JOIN      CapsPay.vw_tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                        AND tcg.is_deleted = 0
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
                       INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                   AND sched_occ.is_deleted = 0
                       INNER JOIN      Capspay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                                    AND sched.is_deleted = 0
                       INNER JOIN      Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = ISNULL(tcg.project_location_id, tch.project_location_id)
                                                                               AND proj_loc.is_deleted = 0
                       INNER JOIN      Capspay.Su_Location loc ON loc.location_id = proj_loc.location_id
                                                                  AND loc.is_deleted = 0
                       INNER JOIN      Capspay.Hg_Contract cont ON cont.contract_id = ISNULL(tcg.contract_id, tch.contract_id)
                                                                   AND cont.is_deleted = 0
                       INNER JOIN      Capspay.Ax_Union_Local un ON un.union_local_id = ISNULL(tcg.union_local_id, tch.union_local_id)
                                                                    AND un.is_deleted = 0
                       LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                               AND tch_tk.is_deleted = 0
                       INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                                  AND ps.is_deleted = 0
                       LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = tcg.client_prod_job_num_id
                                                                              AND cpjn.is_deleted = 0
                       WHERE           tch.is_deleted = 0
                                       AND tcg.timecard_day_id IS NULL
                                       AND ig.eor_id = @P_Eor_Id
                                       AND (@P_Office_Id IS NULL
                                             OR ig.office_id = @P_Office_Id)
                                       AND (@P_Client_Id IS NULL
                                             OR (Cl.client_id IN (SELECT *
                                                                  FROM   #tmp_client_id)))
                                       AND (@P_Project_Id IS NULL
                                             OR (Proj.project_id IN (SELECT *
                                                                     FROM   #tmp_project_id)))
                                       AND (@P_Invoice_Group_Id_From IS NULL
                                             OR (ig.invoice_group_id BETWEEN @P_Invoice_Group_Id_From AND @P_Invoice_Group_Id_To))
                                       AND (@P_Invoice_Id_From IS NULL
                                             OR (inv.invoice_num BETWEEN @P_Invoice_Id_From AND @P_Invoice_Id_To))
                                       AND (@P_Batch_Id_From IS NULL
                                             OR (pb.batch_id BETWEEN @P_Batch_Id_From AND @P_Batch_Id_To))
                                       AND (@P_Work_State_From IS NULL
                                             OR (tcg.work_state >= @P_Work_State_From
                                                 AND tcg.work_state <= @P_Work_State_To))
                                       AND (@P_Invoice_Date_From IS NULL
                                             OR (ig.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To))
                                       AND (@P_Work_Start_Date_From IS NULL
                                             OR (tcg.work_start_date BETWEEN @P_Work_Start_Date_From AND @P_Work_Start_Date_To))
                                       AND (@P_Union_Local_Id_From IS NULL
                                             OR (un.union_local_id BETWEEN @P_Union_Local_Id_From AND @P_Union_Local_Id_To))
                                       AND (@P_Contract_Id_From IS NULL
                                             OR (cont.contract_id BETWEEN @P_Contract_Id_From AND @P_Contract_Id_To))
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
                                       tce.client_prod_job_num_id AS Client_Prod_Job_Num_Id,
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
                                       tce.is_deleted,
                                       tce.update_count,
                                       tce.updated_on,
                                       tce.updated_by,
                                       0 AS is_hide_rate,
                                       0 AS is_override_sick_time_hours,
                                       0 AS sick_time_hours,
									   0 AS  Is_Meal_Penalty
                       FROM            Capspay.Tc_Timecard_Header tch
                       INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                              AND pb.is_deleted = 0
                       INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                                  AND proj.is_deleted = 0
                                                                  AND (@P_Project_Id IS NULL
                                                                        OR proj.project_id IN (@P_Project_Id))
                       INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                                               AND cl.is_deleted = 0
                                                               AND (@P_Client_Id IS NULL
                                                                     OR cl.client_id IN (@P_Client_Id))
                       INNER JOIN      CapsPay.vw_tc_expense tce ON tce.timecard_header_id = tch.timecard_header_id
                                                                 AND tce.is_deleted = 0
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
                       INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                   AND sched_occ.is_deleted = 0
                       INNER JOIN      Capspay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                                    AND sched.is_deleted = 0
                       INNER JOIN      Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = ISNULL(tce.project_location_id, tch.project_location_id)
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
                       INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                                  AND ps.is_deleted = 0
                       LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = tce.client_prod_job_num_id
                                                                              AND cpjn.is_deleted = 0
                       WHERE           tch.is_deleted = 0
                                       AND ISNULL(tch.timecard_type_id, 0) != 5
                                       AND ig.eor_id = @P_Eor_Id
                                       AND (@P_Office_Id IS NULL
                                             OR ig.office_id = @P_Office_Id)
                                       AND (@P_Client_Id IS NULL
                                             OR (Cl.client_id IN (SELECT *
                                                                  FROM   #tmp_client_id)))
                                       AND (@P_Project_Id IS NULL
                                             OR (Proj.project_id IN (SELECT *
                                                                     FROM   #tmp_project_id)))
                                       AND (@P_Invoice_Group_Id_From IS NULL
                                             OR (ig.invoice_group_id BETWEEN @P_Invoice_Group_Id_From AND @P_Invoice_Group_Id_To))
                                       AND (@P_Invoice_Id_From IS NULL
                                             OR (inv.invoice_num BETWEEN @P_Invoice_Id_From AND @P_Invoice_Id_To))
                                       AND (@P_Batch_Id_From IS NULL
                                             OR (pb.batch_id BETWEEN @P_Batch_Id_From AND @P_Batch_Id_To))
                                       AND (@P_Work_State_From IS NULL
                                             OR (loc.loc_state BETWEEN @P_Work_State_From AND @P_Work_State_To))
                                       AND (@P_Invoice_Date_From IS NULL
                                             OR (ig.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To))
                                       AND (@P_Work_Start_Date_From IS NULL
                                             OR (tce.expense_date BETWEEN @P_Work_Start_Date_From AND @P_Work_Start_Date_To))
                                       AND (@P_Union_Local_Id_From IS NULL
                                             OR (un.union_local_id BETWEEN @P_Union_Local_Id_From AND @P_Union_Local_Id_To))
                                       AND (@P_Contract_Id_From IS NULL
                                             OR (cont.contract_id BETWEEN @P_Contract_Id_From AND @P_Contract_Id_To))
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
                                        tco.is_deleted,
                                        tco.update_count,
                                        tco.updated_on,
                                        tco.updated_by,
                                        0 AS is_hide_rate,
                                        0 AS is_override_sick_time_hours,
                                        0 AS sick_time_hours,
									    0 AS Is_Meal_Penalty
                        FROM            Capspay.Tc_Timecard_Header tch
                        INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                               AND pb.is_deleted = 0
                        INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                                   AND proj.is_deleted = 0
                                                                   AND (@P_Project_Id IS NULL
                                                                         OR proj.project_id IN (@P_Project_Id))
                        INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                                                AND cl.is_deleted = 0
                                                                AND (@P_Client_Id IS NULL
                                                                      OR cl.client_id IN (@P_Client_Id))
                        INNER JOIN      CapsPay.vw_Tc_Other_Pay tco ON tco.timecard_header_id = tch.timecard_header_id
                                                                    AND tco.is_deleted = 0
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
                        INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                    AND sched_occ.is_deleted = 0
                        INNER JOIN      Capspay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                                     AND sched.is_deleted = 0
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
                        INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                                   AND ps.is_deleted = 0
                        LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = tch.client_prod_job_num_id
                                                                               AND cpjn.is_deleted = 0
                        WHERE           tch.is_deleted = 0
                                        AND ISNULL(tch.timecard_type_id, 0) != 5
                                        AND ig.eor_id = @P_Eor_Id
                                        AND (@P_Office_Id IS NULL
                                              OR ig.office_id = @P_Office_Id)
                                        AND (@P_Client_Id IS NULL
                                              OR (Cl.client_id IN (SELECT *
                                                                   FROM   #tmp_client_id)))
                                        AND (@P_Project_Id IS NULL
                                              OR (Proj.project_id IN (SELECT *
                                                                      FROM   #tmp_project_id)))
                                        AND (@P_Invoice_Group_Id_From IS NULL
                                              OR (ig.invoice_group_id BETWEEN @P_Invoice_Group_Id_From AND @P_Invoice_Group_Id_To))
                                        AND (@P_Invoice_Id_From IS NULL
                                              OR (inv.invoice_num BETWEEN @P_Invoice_Id_From AND @P_Invoice_Id_To))
                                        AND (@P_Batch_Id_From IS NULL
                                              OR (pb.batch_id BETWEEN @P_Batch_Id_From AND @P_Batch_Id_To))
                                        AND (@P_Work_State_From IS NULL
                                              OR (loc.loc_state BETWEEN @P_Work_State_From AND @P_Work_State_To))
                                        AND (@P_Invoice_Date_From IS NULL
                                              OR (ig.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To))
                                        AND (@P_Work_Start_Date_From IS NULL
                                              OR (tco.other_pay_date BETWEEN @P_Work_Start_Date_From AND @P_Work_Start_Date_To))
                                        AND (@P_Union_Local_Id_From IS NULL
                                              OR (un.union_local_id BETWEEN @P_Union_Local_Id_From AND @P_Union_Local_Id_To))
                                        AND (@P_Contract_Id_From IS NULL
                                              OR (cont.contract_id BETWEEN @P_Contract_Id_From AND @P_Contract_Id_To))) AS a
            END
          ELSE
            BEGIN
                INSERT INTO #tmp_gross_lines
                SELECT *
                FROM   (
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
                                       tcg.client_prod_job_num_id AS Client_Prod_Job_Num_Id,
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
                                       tcg.is_deleted,
                                       tcg.update_count,
                                       tcg.updated_on,
                                       tcg.updated_by,
                                       tcg.is_hide_rate,
                                       tcg.is_override_sick_time_hours,
                                       tcg.sick_time_hours,
									   tcg.Is_Meal_Penalty
                       FROM            Capspay.Tc_Timecard_Header tch
                       INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                              AND pb.is_deleted = 0
                       INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                                  AND proj.is_deleted = 0
                                                                  AND (@P_Project_Id IS NULL
                                                                        OR proj.project_id IN (@P_Project_Id))
                       INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                                               AND cl.is_deleted = 0
                                                               AND (@P_Client_Id IS NULL
                                                                     OR cl.client_id IN (@P_Client_Id))
                       INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                                      AND tcd.is_deleted = 0
                       INNER JOIN      CapsPay.vw_tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                        AND tcg.timecard_day_id = tcd.timecard_day_id
                                                                        AND tcg.is_deleted = 0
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
                       INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                   AND sched_occ.is_deleted = 0
                       INNER JOIN      Capspay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                                    AND sched.is_deleted = 0
                       INNER JOIN      Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = COALESCE(tcg.project_location_id, tcd.project_location_id, tch.project_location_id)
                                                                               AND proj_loc.is_deleted = 0
                       INNER JOIN      Capspay.Su_Location loc ON loc.location_id = COALESCE(proj_loc.location_id, tcd.location_id)
                                                                  AND loc.is_deleted = 0
                       INNER JOIN      Capspay.Hg_Contract cont ON cont.contract_id = ISNULL(tcg.contract_id, tch.contract_id)
                                                                   AND cont.is_deleted = 0
                       INNER JOIN      Capspay.Ax_Union_Local un ON un.union_local_id = ISNULL(tcg.union_local_id, tch.union_local_id)
                                                                    AND un.is_deleted = 0
                       LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                               AND tch_tk.is_deleted = 0
                       INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                                  AND ps.is_deleted = 0
                       LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = tcg.client_prod_job_num_id
                                                                              AND cpjn.is_deleted = 0
                       WHERE           tch.is_deleted = 0
                                       AND ig.eor_id = @P_Eor_Id
                                       AND (@P_Invoice_Group_Id_From IS NULL
                                             OR (ig.invoice_group_id BETWEEN @P_Invoice_Group_Id_From AND @P_Invoice_Group_Id_To))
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
                                       tcg.client_prod_job_num_id AS Client_Prod_Job_Num_Id,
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
                                       tcg.is_deleted,
                                       tcg.update_count,
                                       tcg.updated_on,
                                       tcg.updated_by,
                                       tcg.is_hide_rate,
                                       tcg.is_override_sick_time_hours,
                                       tcg.sick_time_hours,
									   tcg.Is_Meal_Penalty
                       FROM            Capspay.Tc_Timecard_Header tch
                       INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                              AND pb.is_deleted = 0
                       INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                                  AND proj.is_deleted = 0
                                                                  AND (@P_Project_Id IS NULL
                                                                        OR proj.project_id IN (@P_Project_Id))
                       INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                                               AND cl.is_deleted = 0
                                                               AND (@P_Client_Id IS NULL
                                                                     OR cl.client_id IN (@P_Client_Id))
                       INNER JOIN      CapsPay.vw_tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                        AND tcg.is_deleted = 0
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
                       INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                   AND sched_occ.is_deleted = 0
                       INNER JOIN      Capspay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                                    AND sched.is_deleted = 0
                       INNER JOIN      Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = ISNULL(tcg.project_location_id, tch.project_location_id)
                                                                               AND proj_loc.is_deleted = 0
                       INNER JOIN      Capspay.Su_Location loc ON loc.location_id = proj_loc.location_id
                                                                  AND loc.is_deleted = 0
                       INNER JOIN      Capspay.Hg_Contract cont ON cont.contract_id = ISNULL(tcg.contract_id, tch.contract_id)
                                                                   AND cont.is_deleted = 0
                       INNER JOIN      Capspay.Ax_Union_Local un ON un.union_local_id = ISNULL(tcg.union_local_id, tch.union_local_id)
                                                                    AND un.is_deleted = 0
                       LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                               AND tch_tk.is_deleted = 0
                       INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                                  AND ps.is_deleted = 0
                       LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = tcg.client_prod_job_num_id
                                                                              AND cpjn.is_deleted = 0
                       WHERE           tch.is_deleted = 0
                                       AND tcg.timecard_day_id IS NULL
                                       AND ig.eor_id = @P_Eor_Id
                                       AND (@P_Invoice_Group_Id_From IS NULL
                                             OR (ig.invoice_group_id BETWEEN @P_Invoice_Group_Id_From AND @P_Invoice_Group_Id_To))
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
                                       tce.client_prod_job_num_id AS Client_Prod_Job_Num_Id,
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
                                       tce.is_deleted,
                                       tce.update_count,
                                       tce.updated_on,
                                       tce.updated_by,
                                       0 AS is_hide_rate,
                                       0 AS is_override_sick_time_hours,
                                       0 AS sick_time_hours,
									   0 AS Is_Meal_Penalty
                       FROM            Capspay.Tc_Timecard_Header tch
                       INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                              AND pb.is_deleted = 0
                       INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                                  AND proj.is_deleted = 0
                                                                  AND (@P_Project_Id IS NULL
                                                                        OR proj.project_id IN (@P_Project_Id))
                       INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                                               AND cl.is_deleted = 0
                                                               AND (@P_Client_Id IS NULL
                                                                     OR cl.client_id IN (@P_Client_Id))
                       INNER JOIN      CapsPay.vw_tc_expense tce ON tce.timecard_header_id = tch.timecard_header_id
                                                                 AND tce.is_deleted = 0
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
                       INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                   AND sched_occ.is_deleted = 0
                       INNER JOIN      Capspay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                                    AND sched.is_deleted = 0
                       INNER JOIN      Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = ISNULL(tce.project_location_id, tch.project_location_id)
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
                       INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                                  AND ps.is_deleted = 0
                       LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = tce.client_prod_job_num_id
                                                                              AND cpjn.is_deleted = 0
                       WHERE           tch.is_deleted = 0
                                       AND ISNULL(tch.timecard_type_id, 0) != 5
                                       AND ig.eor_id = @P_Eor_Id
                                       AND (@P_Invoice_Group_Id_From IS NULL
                                             OR (ig.invoice_group_id BETWEEN @P_Invoice_Group_Id_From AND @P_Invoice_Group_Id_To))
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
                                        tco.is_deleted,
                                        tco.update_count,
                                        tco.updated_on,
                                        tco.updated_by,
                                        0 AS is_hide_rate,
                                        0 AS is_override_sick_time_hours,
                                        0 AS sick_time_hours,
										0 AS Is_Meal_Penalty
                        FROM            Capspay.Tc_Timecard_Header tch
                        INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                               AND pb.is_deleted = 0
                        INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                                   AND proj.is_deleted = 0
                                                                   AND (@P_Project_Id IS NULL
                                                                         OR proj.project_id IN (@P_Project_Id))
                        INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                                                AND cl.is_deleted = 0
                                                                AND (@P_Client_Id IS NULL
                                                                      OR cl.client_id IN (@P_Client_Id))
                        INNER JOIN      CapsPay.vw_Tc_Other_Pay tco ON tco.timecard_header_id = tch.timecard_header_id
                                                                    AND tco.is_deleted = 0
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
                        INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                    AND sched_occ.is_deleted = 0
                        INNER JOIN      Capspay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                                     AND sched.is_deleted = 0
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
                        INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                                   AND ps.is_deleted = 0
                        LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = tch.client_prod_job_num_id
                                                                               AND cpjn.is_deleted = 0
                        WHERE           tch.is_deleted = 0
                                        AND ISNULL(tch.timecard_type_id, 0) != 5
                                        AND ig.eor_id = @P_Eor_Id
                                        AND (@P_Invoice_Group_Id_From IS NULL
                                              OR (ig.invoice_group_id BETWEEN @P_Invoice_Group_Id_From AND @P_Invoice_Group_Id_To))) AS a
            END

          INSERT INTO #stt_earnings_clone1
                      (pay_card_gross_id,
                       pay_card_id,
                       is_negative_adjustment,
                       batch_id,
                       invoice_id,
                       batch_type,
                       invoice_num,
                       invoice_date,
                       invoice_group_id,
                       timecard_header_id,
                       timecard_day_id,
                       pay_sheet_id,
                       pay_sheet_pay_date,
                       tk1_val,
                       tk2_val,
                       tk3_val,
                       tk4_val,
                       tk5_val,
                       tk6_val,
                       tk7_val,
                       tk8_val,
                       tk9_val,
                       tk10_val,
                       pay_multiplier,
                       calc_rate,
                       hourly_scale_rate,
                       pay_units,
                       pay_amount,
                       regular_hours,
                       regular_earnings,
                       overtime_hours,
                       overtime_earnings,
                       vacation_hours,
                       vacation_earnings,
                       holiday_hours,
                       holiday_earnings,
                       pension_hours,
                       invoice_group_pay_date,
                       work_start_date,
                       work_end_date,
                       work_state,
                       schedule_occupation_id,
                       occ_code,
                       occ_description,
                       idpay_type,
                       pay_type,
                       pay_type_description,
                       pay_type_scale,
                       pay_type_is_taxable,
                       pay_type_is_fringeable,
                       pay_type_is_regular_pay,
                       pay_type_is_overtime_pay,
                       pay_type_is_vacation,
                       pay_type_is_holiday,
                       pay_type_is_expense,
                       pay_type_is_other_pay,
                       union_local_id,
                       union_id,
                       union_description,
                       contract_id,
                       contract_name,
                       contract_description,
                       contract_type,
                       project_employee_id,
                       eor_employee_id,
                       eor_employee_last_name,
                       eor_employee_first_name,
                       eor_employee_middle_initial,
                       eor_employee_ssn,
                       eor_loan_out_corp_name,
                       eor_loan_out_corp_fed_id,
                       am_employee_num,
                       pay_card_is_corp,
                       eor_id,
                       eor_corp_code,
                       eor_corp_name,
                       office_id,
                       invoice_office_id,
                       office_process_center_name,
                       office_addr_line_1,
                       office_addr_line_2,
                       office_addr_city,
                       office_addr_state,
                       office_addr_zip,
                       office_addr_country,
                       office_phone,
                       client_id,
                       client_name,
                       cost_group_id,
                       project_id,
                       proj_name,
                       job_number,
                       client_prod_job_num_id,
                       client_prod_job_num,
                       client_prod_job_description,
                       signatory_id,
                       signatory_number,
                       signatory_name,
                       is_fringeable,
                       is_checks_printed,
                       is_sent_to_accounting,
                       invoice_group_finalized_date,
                       timecard_gross_id)
          SELECT     ROW_NUMBER()
                       OVER(
                         ORDER BY timecard_gross_id) rownum,
                     tch.timecard_header_id,
                     tcha.is_negative_adjustment,
                     pb.batch_id,
                     inv.invoice_id,
                     pb.batch_type,
                     inv.invoice_num,
                     ig.pay_date AS invoice_date,
                     ig.invoice_group_id,
                     tch.timecard_header_id,
                     tcg.timecard_day_id,
                     tcg.pay_sheet_id,
                     ps.pay_date AS pay_sheet_pay_date,
                     tcg.tk1_val,
                     tcg.tk2_val,
                     tcg.tk3_val,
                     tcg.tk4_val,
                     tcg.tk5_val,
                     tcg.tk6_val,
                     tcg.tk7_val,
                     tcg.tk8_val,
                     tcg.tk9_val,
                     tcg.tk10_val,
                     tcg.multiplier,
                     tcg.calc_rate,
                     tcg.hourly_scale_rate,
                     tcg.pay_units,
                     tcg.pay_amount,
                     (CASE
                        WHEN pt.is_regular_pay = 1
                             AND ISNULL(pt.is_vacation, 0) <> 1
                             AND ISNULL(pt.is_holiday, 0) <> 1 THEN
                          pay_units
                        ELSE
                          0
                      END) AS regular_hours,
                     (CASE
                        WHEN pt.is_regular_pay = 1
                             AND ISNULL(pt.is_vacation, 0) <> 1
                             AND ISNULL(pt.is_holiday, 0) <> 1 THEN
                          pay_amount
                        ELSE
                          0
                      END) AS regular_earnings,
                     (CASE
                        WHEN pt.is_overtime_pay = 1
                             AND ISNULL(pt.is_vacation, 0) <> 1
                             AND ISNULL(pt.is_holiday, 0) <> 1 THEN
                          pay_units
                        ELSE
                          0
                      END) AS overtime_hours,
                     (CASE
                        WHEN pt.is_overtime_pay = 1
                             AND ISNULL(pt.is_vacation, 0) <> 1
                             AND ISNULL(pt.is_holiday, 0) <> 1 THEN
                          pay_amount
                        ELSE
                          0
                      END) AS overtime_earnings,
                     (CASE
                        WHEN pt.is_vacation = 1 THEN
                          pay_units
                        ELSE
                          0
                      END) AS vacation_hours,
                     (CASE
                        WHEN pt.is_vacation = 1 THEN
                          pay_amount
                        ELSE
                          0
                      END) AS vacation_earnings,
                     (CASE
                        WHEN pt.is_holiday = 1 THEN
                          pay_units
                        ELSE
                          0
                      END) AS holiday_hours,
                     (CASE
                        WHEN pt.is_holiday = 1 THEN
                          pay_amount
                        ELSE
                          0
                      END) AS holiday_earnings,
                     tcg.pension_hours,
                     ig.pay_date AS invoice_group_pay_date,
                     tcg.work_start_date,
                     tcg.work_end_date,
                     tcg.work_state,
                     tcg.schedule_occupation_id,
                     sched_occ.occ_code,
                     sched_occ.description AS occ_description,
                     tcg.pay_type_id,
                     pt.pay_type,
                     pt.description AS pay_type_description,
                     pt.scale AS pay_type_scale,
                     pt.is_taxable AS pay_type_is_taxable,
                     pt.is_fringeable AS pay_type_is_fringeable,
                     pt.is_regular_pay AS pay_type_is_regular_pay,
                     pt.is_overtime_pay AS pay_type_is_overtime_pay,
                     pt.is_vacation AS pay_type_is_vacation,
                     pt.is_holiday AS pay_type_is_holiday,
                     pt.is_expense AS pay_type_is_expense,
                     pt.is_other_pay AS pay_type_is_other_pay,
                     tcg.union_local_id,
                     un.union_id,
                     un.description AS union_description,
                     tcg.contract_id,
                     cont.contract_name,
                     cont.description AS contract_description,
                     cont_type.contract_type,
                     tcg.project_employee_id,
                     tcg.eor_employee_id,
                     emp_m.last_name AS eor_employee_last_name,
                     emp_m.first_name AS eor_employee_first_name,
                     emp_m.middle_initial AS eor_employee_middle_initial,
                     emp_m.ssn AS eor_employee_ssn,
                     loan_out_corp.corp_name AS eor_loan_out_corp_name,
                     loan_out_corp.fed_id AS eor_loan_out_corp_fed_id,
                     cl_emp.am_employee_num AS am_employee_num,
                     IIF(emp.employee_type_id = 2, 1, 0) AS pay_card_is_corp,
                     ig.eor_id,
                     eor.corp_code AS eor_corp_code,
                     eor.corp_name AS eor_corp_name,
                     ig.office_id,
                     ig.invoice_office_id,
                     ofc.process_center_name AS office_process_center_name,
                     ofc.addr_line_1 AS office_addr_line_1,
                     ofc.addr_line_2 AS office_addr_line_2,
                     ofc.addr_city AS office_addr_city,
                     ofc.addr_state AS office_addr_state,
                     ofc.addr_zip AS office_addr_zip,
                     ofc.addr_country AS office_addr_country,
                     ofc.phone AS office_phone,
                     ig.client_id,
                     cl.client_name,
                     COALESCE(proj.cost_group_id, cl.cost_group_id) AS cost_group_id,
                     ig.project_id,
                     proj.proj_name,
                     proj.job_number,
                     cpjn.client_prod_job_num_id AS client_prod_job_num_id,
                     cpjn.prod_job_num AS client_prod_job_num,
                     cpjn.description AS client_prod_job_description,
                     signatory.signatory_id,
                     signatory.signatory_number,
                     signatory.signatory_name,
                     tcg.is_fringeable,
                     ig.is_checks_printed,
                     ig.is_sent_to_accounting,
                     ig.finalized_date,
                     tcg.timecard_gross_id
          FROM       Capspay.Tc_Timecard_Header tch
          INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                            AND tch.is_deleted = 0
                                            AND pb.is_deleted = 0
          INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
          INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id
          INNER JOIN Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                               AND inv.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice_Group ig ON inv.invoice_group_id = ig.invoice_group_id
                                                    AND ig.is_deleted = 0
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                AND ps.is_deleted = 0
          INNER JOIN #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                             AND tcg.is_deleted = 0
          INNER JOIN Capspay.Pr_Pay_Type pt ON tcg.pay_type_id = pt.pay_type_id
          INNER JOIN Capspay.Aa_Eor eor ON ig.eor_id = eor.eor_id
          LEFT JOIN  Capspay.Ax_Union_Local un ON un.union_local_id = tcg.union_local_id
          LEFT JOIN  Capspay.Hg_Contract cont ON cont.contract_id = tcg.contract_id
          LEFT JOIN  Capspay.Ax_Office ofc ON ofc.office_id = COALESCE(ig.invoice_office_id, pb.invoice_office_id)
          LEFT JOIN  Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = tcg.schedule_occupation_id
          LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = IIF(ISNULL(tcg.client_prod_job_num_id, 0) <> 0, tcg.client_prod_job_num_id, IIF(
                                                                                          ISNULL(pb.client_prod_job_num_id, 0) <> 0, pb.client_prod_job_num_id,
                                                            IIF(ISNULL(proj.client_prod_job_num_id, 0) <> 0,
                                                            proj.client_prod_job_num_id, NULL)))
          LEFT JOIN  Capspay.Aa_Signatory signatory ON signatory.signatory_number = proj.signatory_number
                                                       AND signatory.eor_id = ig.eor_id
                                                       AND signatory.is_deleted = 0
          LEFT JOIN  Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tcg.eor_employee_id
          LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan_out_corp ON loan_out_corp.eor_loan_out_corp_id = ps.eor_loan_out_corp_id
          LEFT JOIN  Capspay.Em_Project_Employee proj_emp ON proj_emp.project_employee_id = tcg.project_employee_id
          LEFT JOIN  Capspay.Em_Employee cl_emp ON cl_emp.employee_id = proj_emp.employee_id
          LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
          LEFT JOIN  Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = cont.contract_type_id
          LEFT JOIN  Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                             AND emp_m.is_deleted = 0
          WHERE      (ig.is_sent_to_accounting = 1
                       OR ((@P_Invoice_Group_Id_From IS NOT NULL
                            AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                            OR (@P_Invoice_Id_From IS NOT NULL
                                AND @P_Invoice_Id_From = @P_Invoice_Id_To)
                            OR (@P_Batch_Id_From IS NOT NULL
                                AND @P_Batch_Id_From = @P_Batch_Id_To)))

          IF OBJECT_ID('tempdb..#stt_earnings_clone') IS NOT NULL
            DROP TABLE #stt_earnings_clone

          SELECT     pay_card_gross_id,
                     pay_card_id,
                     is_negative_adjustment,
                     batch_id,
                     invoice_id,
                     batch_type,
                     invoice_num,
                     invoice_date,
                     invoice_group_id,
                     timecard_header_id,
                     timecard_day_id,
                     pay_sheet_id,
                     pay_sheet_pay_date,
                     ISNULL(tcga.tk1_val, e.tk1_val) AS tk1_val,
                     ISNULL(tcga.tk2_val, e.tk2_val) AS tk2_val,
                     ISNULL(tcga.tk3_val, e.tk3_val) AS tk3_val,
                     ISNULL(tcga.tk4_val, e.tk4_val) AS tk4_val,
                     ISNULL(tcga.tk5_val, e.tk5_val) AS tk5_val,
                     ISNULL(tcga.tk6_val, e.tk6_val) AS tk6_val,
                     ISNULL(tcga.tk7_val, e.tk7_val) AS tk7_val,
                     ISNULL(tcga.tk8_val, e.tk8_val) AS tk8_val,
                     ISNULL(tcga.tk9_val, e.tk9_val) AS tk9_val,
                     ISNULL(tcga.tk10_val, e.tk10_val) AS tk10_val,
                     pay_multiplier,
                     calc_rate,
                     hourly_scale_rate,
                     COALESCE(tcga.split_hours, e.pay_units, 0) AS pay_units,
                     COALESCE(tcga.split_gross, e.pay_amount, 0) AS pay_amount,
                     CASE
                       WHEN pay_type_is_regular_pay = 1 THEN
                         COALESCE(tcga.split_hours, e.pay_units, 0)
                       ELSE
                         0
                     END AS regular_hours,
                     CASE
                       WHEN pay_type_is_regular_pay = 1 THEN
                         COALESCE(tcga.split_gross, e.pay_amount, 0)
                       ELSE
                         0
                     END AS regular_earnings,
                     CASE
                       WHEN pay_type_is_overtime_pay = 1 THEN
                         COALESCE(tcga.split_hours, e.pay_units, 0)
                       ELSE
                         0
                     END AS overtime_hours,
                     CASE
                       WHEN pay_type_is_overtime_pay = 1 THEN
                         COALESCE(tcga.split_gross, e.pay_amount, 0)
                       ELSE
                         0
                     END AS overtime_earnings,
                     CASE
                       WHEN pay_type_is_vacation = 1 THEN
                         COALESCE(tcga.split_hours, e.pay_units, 0)
                       ELSE
                         0
                     END AS vacation_hours,
                     CASE
                       WHEN pay_type_is_vacation = 1 THEN
                         COALESCE(tcga.split_gross, e.pay_amount, 0)
                       ELSE
                         0
                     END AS vacation_earnings,
                     CASE
                       WHEN pay_type_is_holiday = 1 THEN
                         COALESCE(tcga.split_hours, e.pay_units, 0)
                       ELSE
                         0
                     END AS holiday_hours,
                     CASE
                       WHEN pay_type_is_holiday = 1 THEN
                         COALESCE(tcga.split_gross, e.pay_amount, 0)
                       ELSE
                         0
                     END AS holiday_earnings,
                     COALESCE(tcga.split_hours, e.pay_units, 0) AS pension_hours,
                     invoice_group_pay_date,
                     work_start_date,
                     work_end_date,
                     work_state,
                     schedule_occupation_id,
                     occ_code,
                     occ_description,
                     e.idpay_type,
                     e.pay_type,
                     pay_type_description,
                     pay_type_scale,
                     pay_type_is_taxable,
                     pay_type_is_fringeable,
                     pay_type_is_regular_pay,
                     pay_type_is_overtime_pay,
                     pay_type_is_vacation,
                     pay_type_is_holiday,
                     pay_type_is_expense,
                     pay_type_is_other_pay,
                     union_local_id,
                     union_id,
                     union_description,
                     contract_id,
                     contract_name,
                     contract_description,
                     contract_type,
                     project_employee_id,
                     eor_employee_id,
                     eor_employee_last_name,
                     eor_employee_first_name,
                     eor_employee_middle_initial,
                     eor_employee_ssn,
                     eor_loan_out_corp_name,
                     eor_loan_out_corp_fed_id,
                     am_employee_num,
                     pay_card_is_corp,
                     eor_id,
                     eor_corp_code,
                     eor_corp_name,
                     office_id,
                     invoice_office_id,
                     office_process_center_name,
                     office_addr_line_1,
                     office_addr_line_2,
                     office_addr_city,
                     office_addr_state,
                     office_addr_zip,
                     office_addr_country,
                     office_phone,
                     client_id,
                     client_name,
                     cost_group_id,
                     project_id,
                     proj_name,
                     job_number,
                     client_prod_job_num_id,
                     client_prod_job_num,
                     client_prod_job_description,
                     signatory_id,
                     signatory_number,
                     signatory_name,
                     e.is_fringeable,
                     is_checks_printed,
                     is_sent_to_accounting,
                     invoice_group_finalized_date,
                     e.timecard_gross_id
          INTO       #stt_earnings_clone
          FROM       #stt_earnings_clone1 e
          INNER JOIN Capspay.Pr_Pay_Type payType ON e.idpay_type = payType.pay_type_id
                                                    AND payType.is_deleted = 0
          LEFT JOIN  CapsPay.tc_timecard_gross_Alloc tcga ON tcga.timecard_gross_id = e.timecard_gross_id
                                                             AND tcga.is_deleted = 0;

          TRUNCATE TABLE #stt_earnings;

          ALTER TABLE #stt_earnings_clone1
            DROP COLUMN timecard_gross_id;

          ALTER TABLE #stt_earnings_clone
            DROP COLUMN timecard_gross_id;

          INSERT INTO #stt_earnings
          SELECT *
          FROM   #stt_earnings_clone;

          IF OBJECT_ID('tempdb..#stt_earnings_clone') IS NOT NULL
            DROP TABLE #stt_earnings_clone;

          IF OBJECT_ID('tempdb..#stt_earnings_clone1') IS NOT NULL
            DROP TABLE #stt_earnings_clone1;
      END TRY

      BEGIN CATCH
          SELECT ERROR_NUMBER() AS ErrorNumber,
                 ERROR_SEVERITY() AS ErrorSeverity,
                 ERROR_STATE() AS ErrorState,
                 ERROR_PROCEDURE() AS ErrorProcedure,
                 ERROR_LINE() AS ErrorLine,
                 ERROR_MESSAGE() AS ErrorMessage;
      END CATCH
  END

GO 
