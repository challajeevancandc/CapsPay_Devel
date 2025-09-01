SET Ansi_nulls ON

Go

SET Quoted_identifier ON

Go

CREATE PROCEDURE [CapsPay].[usp_split_billing_by_invg] @P_Invoice_Group_Id  BIGINT,
                                                       @P_Is_Recalc_Billing BIT,
                                                       @P_User_Id           INT,
                                                       @P_Return_Code       INT Output,
                                                       @P_Error_Employees   VARCHAR(200) Output
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @V_Cl_Cost_Group_Count INT=0
      DECLARE @V_Invoice_Count INT
      DECLARE @V_Duplicate_Tch_Count INT;
      DECLARE @V_Cpjn_Count INT;
      DECLARE @V_New_Amt DECIMAL(18, 2)
      DECLARE @V_Old_Amt DECIMAL(18, 2)
      DECLARE @V_Error_Employees VARCHAR(8000)	  
	  DECLARE @V_Pay_Date DATE =(SELECT Pay_Date FROM CapsPay.Pr_Invoice_Group WHERE Is_Deleted=0 AND Invoice_Group_Id=@P_Invoice_Group_Id)

      SET @P_Return_Code = 0
      SET @P_Error_Employees = ''

      BEGIN Try
          IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
            DROP TABLE #tmp_gross_lines

          SELECT tcg.*
          INTO   #tmp_gross_lines
          FROM   (
                 --Gross
                 SELECT          cl.client_id,
                                 ig.invoice_group_id,
                                 inv.invoice_id,
                                 pb.batch_id,
                                 tch.timecard_header_id,
                                 tcd.timecard_day_id,
                                 tcg.timecard_gross_id,
                                 isnull(tcg.project_employee_id, tch.project_employee_id) AS Project_Employee_Id,
                                 tch.eor_employee_id,
                                 loc.location_id,
                                 proj_loc.project_location_id,
                                 COALESCE(tcg.client_prod_job_num_id, tcd.client_prod_job_num_id, tch.client_prod_job_num_id) AS Client_Prod_Job_Num_Id,
                                 sched_occ.schedule_occupation_id,
                                 isnull(tcg.work_start_date, tcd.g_date) AS Work_Start_Date,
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
                                 tcg.g_gross AS pay_amount,
                                 tcg.is_taxable,
                                 tcg.is_pensionable AS is_fringeable,
                                 tcg.is_feesable,
                                 ps.pay_sheet_id,
                                 tcg.is_deleted,
								 addr.State AS res_state
                 FROM            Capspay.Tc_Timecard_Header tch
                 INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                                AND tcd.is_deleted = 0
                 INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                  AND tcg.timecard_day_id = tcd.timecard_day_id
                                                                  AND tcg.is_deleted = 0
                 INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                        AND pb.is_deleted = 0
                 INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                            AND proj.is_deleted = 0
                 INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                                         AND cl.is_deleted = 0
                 INNER JOIN      Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                           AND inv.is_deleted = 0
                 INNER JOIN      Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                                AND ig.is_deleted = 0
                 INNER JOIN      Capspay.Em_Occupation occ ON occ.occupation_id = COALESCE(tcg.occupation_id, tcd.occupation_id, tch.occupation_id)
                                                              AND occ.is_deleted = 0
                 INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                             AND sched_occ.is_deleted = 0
                 INNER JOIN      Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = COALESCE(tcg.project_location_id, tcd.project_location_id, tch.project_location_id)
                                                                         AND proj_loc.is_deleted = 0
                 INNER JOIN      Capspay.Su_Location loc ON loc.location_id = COALESCE(proj_loc.location_id, tcd.location_id)
                                                            AND loc.is_deleted = 0
                 LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                         AND tch_tk.is_deleted = 0
                 INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                            AND ps.is_deleted = 0
                 LEFT JOIN       Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                               AND tcha.is_deleted = 0
                 INNER JOIN CapsPay.Eo_Eor_Employee_Address addr ON addr.Eor_Employee_Address_Id = ps.Eor_Employee_Address_Res_Id AND addr.Is_Deleted=0
				 WHERE           tch.is_deleted = 0
                                 AND ig.invoice_group_id = @P_Invoice_Group_Id
                                 AND isnull(tcha.is_negative_adjustment, 0) = 0
                 UNION ALL
                 --Hour card expenses with no timecard day
                 SELECT          cl.client_id,
                                 ig.invoice_group_id,
                                 inv.invoice_id,
                                 pb.batch_id,
                                 tch.timecard_header_id,
                                 NULL AS timecard_day_id,
                                 tcg.timecard_gross_id,
                                 isnull(tcg.project_employee_id, tch.project_employee_id) AS Project_Employee_Id,
                                 tch.eor_employee_id,
                                 loc.location_id,
                                 proj_loc.project_location_id,
                                 COALESCE(tcg.client_prod_job_num_id, tch.client_prod_job_num_id) AS Client_Prod_Job_Num_Id,
                                 sched_occ.schedule_occupation_id,
                                 tcg.work_start_date AS Work_Start_Date,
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
                                 tcg.g_gross AS pay_amount,
                                 tcg.is_taxable,
                                 tcg.is_pensionable AS is_fringeable,
                                 tcg.is_feesable,
                                 ps.pay_sheet_id,
                                 tcg.is_deleted,
								 addr.State
                 FROM            Capspay.Tc_Timecard_Header tch
                 INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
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
                 INNER JOIN      Capspay.Em_Occupation occ ON occ.occupation_id = COALESCE(tcg.occupation_id, tch.occupation_id)
                                                              AND occ.is_deleted = 0
                 INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                             AND sched_occ.is_deleted = 0
                 LEFT JOIN       Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = ISNULL(tcg.project_location_id, tch.project_location_id)
                                                                         AND proj_loc.is_deleted = 0
                 INNER JOIN      Capspay.Su_Location loc ON loc.location_id = proj_loc.location_id
                                                            AND loc.is_deleted = 0
                 LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                         AND tch_tk.is_deleted = 0
                 INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                            AND ps.is_deleted = 0
                 LEFT JOIN       Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                               AND tcha.is_deleted = 0
                 INNER JOIN CapsPay.Eo_Eor_Employee_Address addr ON addr.Eor_Employee_Address_Id = ps.Eor_Employee_Address_Res_Id AND addr.Is_Deleted=0
				 WHERE           tch.is_deleted = 0
                                 AND ig.invoice_group_id = @P_Invoice_Group_Id
                                 AND tcg.timecard_day_id IS NULL
                                 AND ISNULL(tcha.is_negative_adjustment, 0) = 0
                 --Expenses
                 UNION ALL
                 SELECT          cl.client_id,
                                 ig.invoice_group_id,
                                 inv.invoice_id,
                                 pb.batch_id,
                                 tch.timecard_header_id,
                                 NULL AS timecard_day_id,
                                 NULL AS timecard_gross_id,
                                 tch.project_employee_id AS Project_Employee_Id,
                                 tch.eor_employee_id,
                                 loc.location_id,
                                 proj_loc.project_location_id,
                                 COALESCE(tce.client_prod_job_num_id, tch.client_prod_job_num_id) AS Client_Prod_Job_Num_Id,
                                 sched_occ.schedule_occupation_id,
                                 tce.expense_date AS Work_Start_Date,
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
                                 tce.expense_amount AS pay_amount,
                                 tce.is_taxable,
                                 tce.is_fringeable AS is_fringeable,
                                 tce.is_feesable AS is_feesable,
                                 ps.pay_sheet_id,
                                 tce.is_deleted,
								 addr.State
                 FROM            Capspay.Tc_Timecard_Header tch
                 INNER JOIN      Capspay.Tc_Expense tce ON tce.timecard_header_id = tch.timecard_header_id
                                                           AND tce.is_deleted = 0
                 INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                        AND pb.is_deleted = 0
                 INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                            AND proj.is_deleted = 0
                 INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                                         AND cl.is_deleted = 0
                 INNER JOIN      Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                           AND inv.is_deleted = 0
                 INNER JOIN      Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                                AND ig.is_deleted = 0
                 INNER JOIN      Capspay.Em_Occupation occ ON occ.occupation_id = tch.occupation_id
                 INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                             AND sched_occ.is_deleted = 0
                 INNER JOIN      Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = ISNULL(tce.project_location_id, tch.project_location_id)
                                                                         AND proj_loc.is_deleted = 0
                 INNER JOIN      Capspay.Su_Location loc ON loc.location_id = COALESCE(tce.location_id, proj_loc.location_id, tch.location_id)
                                                            AND loc.is_deleted = 0
                 INNER JOIN      Capspay.As_Expense_Definition exp_def ON exp_def.expense_definition_id = tce.expense_definition_id
                                                                          AND exp_def.is_deleted = 0
                 LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                         AND tch_tk.is_deleted = 0
                 INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                            AND ps.is_deleted = 0
                 LEFT JOIN       Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                               AND tcha.is_deleted = 0
                 INNER JOIN CapsPay.Eo_Eor_Employee_Address addr ON addr.Eor_Employee_Address_Id = ps.Eor_Employee_Address_Res_Id AND addr.Is_Deleted=0
				 WHERE           tch.is_deleted = 0
                                 AND ig.invoice_group_id = @P_Invoice_Group_Id
                                 AND ISNULL(tch.timecard_type_id, 0) != 5
                                 AND ISNULL(tcha.is_negative_adjustment, 0) = 0
                  --  --Other Pay
                  UNION ALL
                  SELECT          cl.client_id,
                                  ig.invoice_group_id,
                                  inv.invoice_id,
                                  pb.batch_id,
                                  tch.timecard_header_id,
                                  NULL AS timecard_day_id,
                                  NULL AS timecard_gross_id,
                                  tch.project_employee_id AS Project_Employee_Id,
                                  tch.eor_employee_id,
                                  loc.location_id,
                                  proj_loc.project_location_id,
                                  tch.client_prod_job_num_id AS Client_Prod_Job_Num_Id,
                                  sched_occ.schedule_occupation_id,
                                  tco.other_pay_date AS Work_Start_Date,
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
                                  tco.other_pay_total_gross AS pay_amount,
                                  is_taxable AS is_taxable,
                                  is_fringeable is_fringeable,
                                  is_feesable AS is_feesable,
                                  ps.pay_sheet_id,
                                  tco.is_deleted,
								  addr.State
                  FROM            Capspay.Tc_Timecard_Header tch
                  INNER JOIN      Capspay.Tc_Other_Pay tco ON tco.timecard_header_id = tch.timecard_header_id
                                                              AND tco.is_deleted = 0
                  INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                         AND pb.is_deleted = 0
                  INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                             AND proj.is_deleted = 0
                  INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                                          AND cl.is_deleted = 0
                  INNER JOIN      Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                            AND inv.is_deleted = 0
                  INNER JOIN      Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                                 AND ig.is_deleted = 0
                  INNER JOIN      Capspay.Em_Occupation occ ON occ.occupation_id = tch.occupation_id
                  INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                              AND sched_occ.is_deleted = 0
                  INNER JOIN      Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = tch.project_location_id
                                                                          AND proj_loc.is_deleted = 0
                  INNER JOIN      Capspay.Su_Location loc ON loc.location_id = proj_loc.location_id
                                                             AND loc.is_deleted = 0
                  INNER JOIN      Capspay.As_Other_Pay_Definition other_pay_def ON other_pay_def.other_pay_definition_id = tco.other_pay_definition_id
                                                                                   AND other_pay_def.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                          AND tch_tk.is_deleted = 0
                  INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                             AND ps.is_deleted = 0
                  LEFT JOIN       Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                                AND tcha.is_deleted = 0
                  INNER JOIN CapsPay.Eo_Eor_Employee_Address addr ON addr.Eor_Employee_Address_Id = ps.Eor_Employee_Address_Res_Id AND addr.Is_Deleted=0
				  WHERE           tch.is_deleted = 0
                                  AND ig.invoice_group_id = @P_Invoice_Group_Id
                                  AND ISNULL(tch.timecard_type_id, 0) != 5
                                  AND ISNULL(tcha.is_negative_adjustment, 0) = 0) AS tcg

          CREATE INDEX Ix_#tmp_gross_lines_invoice_group_id
            ON #tmp_gross_lines(invoice_group_id)

          CREATE INDEX Ix_#tmp_gross_lines_timecard_header_id
            ON #tmp_gross_lines(timecard_header_id)

          CREATE INDEX Ix_#tmp_gross_lines_timecard_header_id_pay_sheet_id_tk1_val
            ON #tmp_gross_lines(timecard_header_id, pay_sheet_id, tk1_val)

          CREATE INDEX Ix_#tmp_gross_lines_timecard_header_id_timecard_day_id
            ON #tmp_gross_lines(timecard_header_id, timecard_day_id)

          --update the office ids on the invoice group from the batch
          UPDATE Capspay.Pr_Invoice_Group
          SET    office_id = pb.office_id,
                 invoice_office_id = pb.invoice_office_id,
                 wc_group_id = ISNULL(proj.wc_group_id, cl.wc_group_id)
          FROM   Capspay.Pr_Invoice_Group ig
                 INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                                      AND inv.is_deleted = 0
                 INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                   AND pb.is_deleted = 0
                 INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                       AND proj.is_deleted = 0
                 INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                    AND cl.is_deleted = 0
          WHERE  ig.invoice_group_id = @P_Invoice_Group_Id

          IF OBJECT_ID('tempdb..#tmp_work_billing1') IS NOT NULL
            DROP TABLE #tmp_work_billing1

          SELECT          DISTINCT
                          tch.timecard_header_id,
                          tch.batch_id,
                          proj.project_id,
                          proj.client_id,
                          ps.eor_employee_id,
                          CASE
                            WHEN(IIF(w4.is_specify_sui_state=1, 1, 0)
                                 + IIF(w4.is_sui_res_state=1, 1, 0)
                                 + IIF(cl.is_force_sui_on_res=1, 1, 0)
                                 + IIF(eor.is_force_sui_on_res=1, 1, 0)) > 0 THEN
                              1
                            ELSE
                              0
                          END AS is_force_sui,
                          CASE
                            WHEN ISNULL(w4.is_specify_sui_state, 0) > 0 THEN
                              ISNULL(w4.sui_state, '')
                            WHEN(IIF(w4.is_sui_res_state=1, 1, 0)
                                 + IIF(cl.is_force_sui_on_res=1, 1, 0)
                                 + IIF(eor.is_force_sui_on_res=1, 1, 0)) > 0 THEN
                              ISNULL(emp_addr.state, '')
                            ELSE
                              ''
                          END AS sui_state,
                          tch.work_period_w,
                          ISNULL(proj.cost_group_id, cl.cost_group_id) AS cost_group_id,
                          cl.eor_id
          INTO            #tmp_work_billing1
          FROM            Capspay.Pr_Invoice inv
          INNER JOIN      Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                 AND pb.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                        AND tcha.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                     AND proj.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = proj.client_id
          INNER JOIN      Capspay.Aa_Eor eor ON eor.eor_id = cl.eor_id
          LEFT OUTER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
          LEFT OUTER JOIN Capspay.Eo_Eor_Employee_W4_Fed w4 ON ps.eor_employee_w4_fed_id = w4.eor_employee_w4_fed_id
          LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Address emp_addr ON emp_addr.eor_employee_address_id = ps.eor_employee_address_res_id
          WHERE           inv.invoice_group_id = @P_Invoice_Group_Id
                          AND isnull(tcha.is_negative_adjustment, 0) = 0
                          AND inv.is_deleted = 0
                          AND tch.is_deleted = 0

          CREATE INDEX Ix_#tmp_work_billing1
            ON #tmp_work_billing1 (timecard_header_id)

          /*create a temp table of gross rows with no tracking keys,      
          
            where the timecard_day does have tracking keys*/
          IF OBJECT_ID('tempdb..#tmp_work_gross_tk1') IS NOT NULL
            DROP TABLE #tmp_work_gross_tk1

          SELECT     tcg.timecard_gross_id,
                     tcd.tk1_val,
                     tcd.tk2_val,
                     tcd.tk3_val,
                     tcd.tk4_val,
                     tcd.tk5_val,
                     tcd.tk6_val,
                     tcd.tk7_val,
                     tcd.tk8_val,
                     tcd.tk9_val,
                     tcd.tk10_val,
                     isnull(tcg.client_prod_job_num_id, tcd.client_prod_job_num_id) AS client_prod_job_num_id
          INTO       #tmp_work_gross_tk1
          FROM       #tmp_gross_lines tcg
          INNER JOIN #tmp_work_billing1 b1 ON tcg.timecard_header_id = b1.timecard_header_id
                                              AND tcg.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Day tcd ON tcd.timecard_day_id = tcg.timecard_day_id
          WHERE      isnull(tcg.tk1_val, '') = ''
                     AND isnull(tcd.tk1_val, '') > ''

          CREATE INDEX Ix_#tmp_work_gross_tk1
            ON #tmp_work_gross_tk1 (timecard_gross_id)

          /*update the tracking keys on the tcg rows*/
          UPDATE Capspay.Tc_Timecard_Gross
          SET    tk1_val = gtk.tk1_val,
                 tk2_val = gtk.tk2_val,
                 tk3_val = gtk.tk3_val,
                 tk4_val = gtk.tk4_val,
                 tk5_val = gtk.tk5_val,
                 tk6_val = gtk.tk6_val,
                 tk7_val = gtk.tk7_val,
                 tk8_val = gtk.tk8_val,
                 tk9_val = gtk.tk9_val,
                 tk10_val = gtk.tk10_val,
                 client_prod_job_num_id = gtk.client_prod_job_num_id
          FROM   Capspay.Tc_Timecard_Gross tcg
                 JOIN #tmp_work_gross_tk1 gtk ON tcg.timecard_gross_id = gtk.timecard_gross_id

          --updating temp table for reuse in the sp below
          UPDATE #tmp_gross_lines
          SET    tk1_val = gtk.tk1_val,
                 tk2_val = gtk.tk2_val,
                 tk3_val = gtk.tk3_val,
                 tk4_val = gtk.tk4_val,
                 tk5_val = gtk.tk5_val,
                 tk6_val = gtk.tk6_val,
                 tk7_val = gtk.tk7_val,
                 tk8_val = gtk.tk8_val,
                 tk9_val = gtk.tk9_val,
                 tk10_val = gtk.tk10_val,
                 client_prod_job_num_id = gtk.client_prod_job_num_id
          FROM   #tmp_gross_lines tcg
                 JOIN #tmp_work_gross_tk1 gtk ON tcg.timecard_gross_id = gtk.timecard_gross_id

          /*delete saved original rows from prev run*/
          UPDATE Capspay.Tc_Timecard_Billing_Deduction
          SET    is_deleted = 1
          FROM   Capspay.Tc_Timecard_Billing_Deduction tcb
                 JOIN #tmp_work_billing1 b1 ON b1.timecard_header_id = tcb.timecard_header_id
          WHERE  tcb.is_deleted IN (3, 4)

          UPDATE Capspay.Tc_Timecard_Billing_Fee
          SET    is_deleted = 1
          FROM   Capspay.Tc_Timecard_Billing_Fee tcb
                 JOIN #tmp_work_billing1 b1 ON tcb.timecard_header_id = b1.timecard_header_id
          WHERE  tcb.is_deleted IN (3, 4)

          UPDATE Capspay.Tc_Timecard_Billing_Tax
          SET    is_deleted = 1
          FROM   Capspay.Tc_Timecard_Billing_Tax tcb
                 JOIN #tmp_work_billing1 b1 ON tcb.timecard_header_id = b1.timecard_header_id
          WHERE  tcb.is_deleted IN (3, 4)

          UPDATE Capspay.Tc_Timecard_Billing_Workers_Comp
          SET    is_deleted = 1
          FROM   Capspay.Tc_Timecard_Billing_Workers_Comp tcb
                 JOIN #tmp_work_billing1 b1 ON tcb.timecard_header_id = b1.timecard_header_id
          WHERE  tcb.is_deleted IN (3, 4)

          --
          IF OBJECT_ID('tempdb..#tmp_timecard_billing') IS NOT NULL
            DROP TABLE #tmp_timecard_billing

          CREATE TABLE #tmp_timecard_billing
            (
               timecard_billing_id    BIGINT IDENTITY NOT NULL,
               eor_employee_id        INT NULL,
               work_period_w          INT NULL,
               timecard_header_id     BIGINT NOT NULL,
               fee_type_id            BIGINT DEFAULT NULL,
               tax_type_id            BIGINT DEFAULT NULL,
               wc_code_id             BIGINT DEFAULT NULL,
               fr_fringe_line_id      BIGINT DEFAULT NULL,
               deduction_type_id      BIGINT DEFAULT NULL,
               schedule_occupation_id INT DEFAULT NULL,
               work_date              DATE DEFAULT NULL,
               work_state             VARCHAR(2) DEFAULT NULL,
               line_type              CHAR(1) NOT NULL,
               is_flat                SMALLINT DEFAULT '0' NOT NULL,
               amount_billed_on       DECIMAL(18, 2) NOT NULL,
               taxable_amount         DECIMAL(18, 2) DEFAULT NULL,
               tax_rate               DECIMAL(9, 6) DEFAULT NULL,
               calc_by                VARCHAR(5) DEFAULT NULL,
               amount                 DECIMAL(18, 2) NOT NULL,
               [description]          VARCHAR(50),--NOT NULL,
               country                VARCHAR(2) DEFAULT 'US',
               [state]                VARCHAR(2) DEFAULT NULL,
               client_prod_job_num_id BIGINT DEFAULT NULL,
               tk1_val_fringe         VARCHAR(20) DEFAULT NULL,
               tk1_val                VARCHAR(20) DEFAULT NULL,
               tk2_val                VARCHAR(20) DEFAULT NULL,
               tk3_val                VARCHAR(20) DEFAULT NULL,
               tk4_val                VARCHAR(20) DEFAULT NULL,
               tk5_val                VARCHAR(20) DEFAULT NULL,
               tk6_val                VARCHAR(20) DEFAULT NULL,
               tk7_val                VARCHAR(20) DEFAULT NULL,
               tk8_val                VARCHAR(20) DEFAULT NULL,
               tk9_val                VARCHAR(20) DEFAULT NULL,
               tk10_val               VARCHAR(20) DEFAULT NULL,
               tk_work_state          VARCHAR(2) DEFAULT NULL,
               is_deleted             SMALLINT DEFAULT '0' NOT NULL,
               update_count           INT DEFAULT '0' NOT NULL,
               created_on             DATETIME DEFAULT NULL,
               updated_on             DATETIME DEFAULT NULL,
               updated_by             BIGINT DEFAULT NULL,
			  eor_Id TINYINT
               PRIMARY KEY(timecard_billing_id)

            )

          CREATE INDEX Ix_#tmp_timecard_billing
            ON #tmp_timecard_billing(timecard_header_id, line_type, work_state, [description])

          CREATE INDEX Ix_#tmp_timecard_billing_line_type
            ON #tmp_timecard_billing(line_type)

          -- check for multi-timecard situations
          IF OBJECT_ID('tempdb..#tmp_work_multi_tc_emp') IS NOT NULL
            DROP TABLE #tmp_work_multi_tc_emp

          SELECT zz.eor_employee_id,
                 zz.work_period_w
          INTO   #tmp_work_multi_tc_emp
          FROM   #tmp_work_billing1 zz
          WHERE  zz.eor_employee_id IS NOT NULL
          GROUP  BY
            zz.eor_employee_id,
            zz.work_period_w
          HAVING
            COUNT(*) > 1

          CREATE INDEX Ix_#tmp_work_multi_tc_emp
            ON #tmp_work_multi_tc_emp (eor_employee_id, work_period_w)

          SELECT @V_Invoice_Count = COUNT(*)
          FROM   Capspay.Pr_Invoice inv
          WHERE  inv.invoice_group_id = @P_Invoice_Group_Id
                 AND inv.is_deleted = 0

          SELECT @V_Duplicate_Tch_Count = COUNT(*)
          FROM   #tmp_work_multi_tc_emp;

          IF (@P_User_Id != -1)
             AND (@V_Invoice_Count = 1)
             AND (isnull(@V_Duplicate_Tch_Count, 0) > 0)
            BEGIN
                -- Do multi-TC proration
                IF OBJECT_ID('tempdb..#tmp_work_multi_tc') IS NOT NULL
                  DROP TABLE #tmp_work_multi_tc

                SELECT          tch.timecard_header_id,
                                dup.eor_employee_id
                INTO            #tmp_work_multi_tc
                FROM            Capspay.Tc_Timecard_Header tch
                INNER JOIN      #tmp_work_billing1 zz ON tch.timecard_header_id = zz.timecard_header_id
                INNER JOIN      #tmp_work_multi_tc_emp dup ON dup.eor_employee_id = zz.eor_employee_id
                                                              AND dup.work_period_w = tch.work_period_w
                LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                WHERE           isnull(tcha.is_negative_adjustment, 0) = 0
                                AND tch.is_deleted = 0

                IF OBJECT_ID('tempdb..#tmp_work_billing2') IS NOT NULL
                  DROP TABLE #tmp_work_billing2

                SELECT     zz.*
                INTO       #tmp_work_billing2
                FROM       #tmp_work_billing1 zz
                INNER JOIN #tmp_work_multi_tc z2 ON zz.timecard_header_id = z2.timecard_header_id

                TRUNCATE TABLE #tmp_work_billing1

                INSERT INTO #tmp_work_billing1
                SELECT *
                FROM   #tmp_work_billing2

                IF OBJECT_ID('tempdb..#tmp_work_billing2') IS NOT NULL
                  DROP TABLE #tmp_work_billing2

                --save original billing rows from mult-tcs for work
                UPDATE Capspay.Tc_Timecard_Billing_Tax
                SET    is_deleted = 3
                FROM   Capspay.Tc_Timecard_Billing_Tax tcb
                       JOIN #tmp_work_billing1 b1 ON tcb.timecard_header_id = b1.timecard_header_id
                WHERE  tcb.is_deleted = 0
                       AND @P_Is_Recalc_Billing = 0

                IF OBJECT_ID('tempdb..#tmp_timecard_billing_tax_Id') IS NOT NULL
                  DROP TABLE #tmp_timecard_billing_tax_id

                SELECT     tcb.timecard_billing_tax_id AS timecard_billing_id
                INTO       #tmp_timecard_billing_tax_id
                FROM       Capspay.Tc_Timecard_Billing_Tax tcb
                INNER JOIN #tmp_work_billing1 b1 ON tcb.timecard_header_id = b1.timecard_header_id
                                                    AND tcb.is_deleted = 3

                CREATE INDEX Ix_#tmp_timecard_billing_tax_id
                  ON #tmp_timecard_billing_tax_id (timecard_billing_id)

                --insert new split billing rows for tax billing rows for state taxes, by taxable gross TKs & dates
                INSERT INTO #tmp_timecard_billing
                            (eor_employee_id,
                             work_period_w,
                             timecard_header_id,
                             fee_type_id,
                             tax_type_id,
                             wc_code_id,
                             fr_fringe_line_id,
                             deduction_type_id,
                             schedule_occupation_id,
                             work_date,
                             work_state,
                             line_type,
                             is_flat,
                             calc_by,
                             taxable_amount,
                             amount_billed_on,
                             amount,
                             tax_rate,
                             [description],
                             country,
                             [state],
                             tk1_val_fringe,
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
                             tk_work_state,
                             client_prod_job_num_id,
                             is_deleted,
                             update_count,
                             created_on,
                             updated_on,
                             updated_by,
							 eor_Id)
                SELECT     tcb.eor_employee_id,
                           tcb.work_period_w,
                           rate.timecard_header_id,
                           tcb.fee_type_id,
                           tcb.tax_type_id,
                           tcb.wc_code_id,
                           tcb.fr_fringe_line_id,
                           tcb.deduction_type_id,
                           tcb.schedule_occupation_id AS schedule_occupation_id,
                           tcb.work_date AS work_date,
                           tcb.work_state,
                           tcb.line_type,
                           tcb.is_flat,
                           tcb.calc_by,
                           ROUND(isnull(taxable_amount, 0.00) * rate.[percent], 2) AS taxable,
                           ROUND(amount_billed_on * rate.[percent], 2) AS billed_on,
                           ROUND(amount * rate.[percent], 2) AS amount,
                           tcb.tax_rate,
                           tcb.[description],
                           tcb.country,
                           tcb.[state],
                           isnull(tcb.tk1_val, '') AS tk1_val_fringe,
                           isnull(tcb.tk1_val, '') AS tk1_val,
                           isnull(tcb.tk2_val, '') AS tk2_val,
                           isnull(tcb.tk3_val, '') AS tk3_val,
                           isnull(tcb.tk4_val, '') AS tk4_val,
                           isnull(tcb.tk5_val, '') AS tk5_val,
                           isnull(tcb.tk6_val, '') AS tk6_val,
                           isnull(tcb.tk7_val, '') AS tk7_val,
                           isnull(tcb.tk8_val, '') AS tk8_val,
                           isnull(tcb.tk9_val, '') AS tk9_val,
                           isnull(tcb.tk10_val, '') AS tk10_val,
                           rate.work_state AS tk_work_state,
                           CASE
                             WHEN tcb.client_prod_job_num_id = 0 THEN
                               NULL
                             ELSE
                               tcb.client_prod_job_num_id
                           END AS client_prod_job_num_id,
                           0 AS Deleted,
                           0 AS update_count,
                           tcb.create_datetime,
                           GETDATE() AS update_datetime,
                           @P_User_Id AS update_user,
						   tcb.eor_id
                FROM       (SELECT          tax_type.overhead_type AS overhead_type,
                                            b1.eor_employee_id,
                                            b1.work_period_w,
                                            NULL fee_type_id,
                                            tcb.tax_type_id tax_type_id,
                                            NULL wc_code_id,
                                            NULL fr_fringe_line_id,
                                            NULL deduction_type_id,
                                            tcb.schedule_occupation_id,
                                            tcb.work_date AS work_date,
                                            tcb.work_state AS work_state,
                                            'T' AS line_type,
                                            isnull(tcb.is_flat, 0) AS is_flat,
                                            tcb.[description],
                                            tcb.country,
                                            tcb.[state],
                                            tcb.calc_by,
                                            GETDATE() AS create_datetime,
                                            tk1_val AS tk1_val,
                                            tk2_val AS tk2_val,
                                            tk3_val AS tk3_val,
                                            tk4_val AS tk4_val,
                                            tk5_val AS tk5_val,
                                            tk6_val AS tk6_val,
                                            tk7_val AS tk7_val,
                                            tk8_val AS tk8_val,
                                            tk9_val AS tk9_val,
                                            tk10_val AS tk10_val,
                                            tcb.client_prod_job_num_id AS client_prod_job_num_id,
                                            SUM(tcb.amount_billed_on) AS Amount_Billed_On,
                                            SUM(tcb.taxable_amount) AS Taxable_Amount,
                                            SUM(tcb.amount) AS amount,
                                            tcb.tax_rate AS tax_rate,
                                            iif((tax_type.overhead_type = 'SUI'
                                                  OR tax_type.tax_type LIKE '%FUTA-SUP'), b1.is_force_sui, 0) AS is_force_sui,
                                            iif((tax_type.overhead_type = 'SUI'
                                                  OR tax_type.tax_type LIKE '%FUTA-SUP'), b1.sui_state, '') AS sui_state,
												  b1.Eor_Id
                            FROM            Capspay.Tc_Timecard_Billing_Tax tcb
                            INNER JOIN      #tmp_timecard_billing_tax_id zz3 ON tcb.timecard_billing_tax_id = zz3.timecard_billing_id
                            INNER JOIN      #tmp_work_billing1 b1 ON tcb.timecard_header_id = b1.timecard_header_id
                                                                     AND isnull(tcb.work_state, '') > ''
                                                                     AND tcb.is_deleted = 3
                            INNER JOIN      Capspay.Tc_Timecard_Header tch ON tcb.timecard_header_id = tch.timecard_header_id
                                                                              AND tch.is_deleted = 0
                            INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                                   AND pb.is_deleted = 0
                            INNER JOIN      Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                                      AND inv.is_deleted = 0
                                                                      AND inv.invoice_group_id = @P_Invoice_Group_Id
                            LEFT OUTER JOIN Capspay.Pr_Tax_Type tax_type ON tcb.tax_type_id = tax_type.tax_type_id
                            WHERE           isnull(tcb.work_date, '') = ''
                                            AND (b1.is_force_sui = 0
                                                  OR (tax_type.overhead_type != 'SUI'
                                                       OR tax_type.tax_type NOT LIKE '%FUTA-SUP'))
                            GROUP           BY
                             tax_type.overhead_type,
                             b1.eor_employee_id,
                             b1.work_period_w,
                             tcb.tax_type_id,
                             tcb.schedule_occupation_id,
                             tcb.work_date,
                             tcb.work_state,
                             isnull(tcb.is_flat, 0),
                             tcb.[description],
                             tcb.country,
                             tcb.[state],
                             tcb.calc_by,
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
                             tcb.client_prod_job_num_id,
                             tcb.tax_rate,							 
                             iif((tax_type.overhead_type = 'SUI'
                                   OR tax_type.tax_type LIKE '%FUTA-SUP'), b1.is_force_sui, 0),
                             iif((tax_type.overhead_type = 'SUI'
                                   OR tax_type.tax_type LIKE '%FUTA-SUP'), b1.sui_state, ''),
							  b1.Eor_Id	   ) tcb
                INNER JOIN(SELECT     emp.eor_employee_id,
                                      tch.work_period_w,
                                      tch.timecard_header_id,
                                      tcg.work_state AS work_state,
                                      SUM(tcg.pay_amount) AS pay_amount,
                                      MAX(tot.tot_taxable) AS tot_taxable,
                                      ROUND(SUM(tcg.pay_amount) / MAX(tot.tot_taxable), 8) AS [percent]
                           FROM       #tmp_gross_lines tcg
                           INNER JOIN Capspay.Tc_Timecard_Header tch ON tcg.timecard_header_id = tch.timecard_header_id
                                                                        AND tch.is_deleted = 0
                           INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                           INNER JOIN #tmp_work_billing1 b3 ON tcg.timecard_header_id = b3.timecard_header_id
                                                               AND tcg.is_deleted = 0
                           INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                           INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                           INNER JOIN Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = tcg.project_location_id
                           INNER JOIN Capspay.Su_Location loc ON proj_loc.location_id = loc.location_id
                           INNER JOIN(SELECT     emp.eor_employee_id,
                                                 SUM(tcg.pay_amount) AS tot_taxable,
                                                 tcg.work_state,
                                                 b2.work_period_w
                                      FROM       #tmp_gross_lines tcg
                                      INNER JOIN Capspay.Tc_Timecard_Header tch ON tcg.timecard_header_id = tch.timecard_header_id
                                                                                   AND tch.is_deleted = 0
                                      INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                      INNER JOIN #tmp_work_billing1 b2 ON tcg.timecard_header_id = b2.timecard_header_id
                                                                          AND tcg.is_deleted = 0
                                      WHERE      tcg.is_taxable = 1
                                      GROUP      BY
                                       emp.eor_employee_id,
                                       tcg.work_state,
                                       b2.work_period_w) tot ON tot.eor_employee_id = tch.eor_employee_id
                                                                AND tot.work_state = tcg.work_state
                                                                AND tot.work_period_w = tch.work_period_w
                           WHERE      tcg.is_taxable = 1
                                      AND tcg.is_deleted = 0
                           GROUP      BY
                            emp.eor_employee_id,
                            tch.work_period_w,
                            tch.timecard_header_id,
                            tcg.work_state) rate ON tcb.eor_employee_id = rate.eor_employee_id
                                                    AND (tcb.work_state = rate.work_state)
                                                    AND tcb.work_period_w = rate.work_period_w
                INNER JOIN Capspay.Tc_Timecard_Header tch ON rate.timecard_header_id = tch.timecard_header_id
                                                             AND tch.is_deleted = 0
                --/*below join CapsPay.Vw_Timecard_Billing tcb2 to handle same employee with multiple tc for same pay period, 
                --  as taxes will be loaded only with one of the timecard*/
                --INNER JOIN (SELECT DISTINCT
                --                   Tc_Timecard_Billing_Tax.timecard_header_id
                --            FROM   Capspay.Tc_Timecard_Billing_Tax
                --            -- INNER JOIN #tmp_work_billing1 ON #tmp_Work_Billing1.timecard_header_id = Tc_Timecard_Billing_Tax.timecard_header_id
                --            WHERE  is_deleted = 3) tcb2 ON tcb2.timecard_header_id = tch.timecard_header_id
                INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                  AND pb.is_deleted = 0
                INNER JOIN Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                     AND inv.is_deleted = 0
                                                     AND inv.invoice_group_id = @P_Invoice_Group_Id
                                                     AND @P_Is_Recalc_Billing = 0
                ORDER      BY
                  rate.timecard_header_id,
                  tcb.tax_type_id

                --insert new split billing rows for tax billing rows for fed taxes, by taxable gross TKs & dates
                INSERT INTO #tmp_timecard_billing
                            (eor_employee_id,
                             work_period_w,
                             timecard_header_id,
                             fee_type_id,
                             tax_type_id,
                             wc_code_id,
                             fr_fringe_line_id,
                             deduction_type_id,
                             schedule_occupation_id,
                             work_date,
                             work_state,
                             line_type,
                             is_flat,
                             calc_by,
                             taxable_amount,
                             amount_billed_on,
                             amount,
                             tax_rate,
                             [description],
                             country,
                             [state],
                             tk1_val_fringe,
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
                             tk_work_state,
                             client_prod_job_num_id,
                             is_deleted,
                             update_count,
                             created_on,
                             updated_on,
                             updated_by,
							 eor_Id)
                SELECT     tcb.eor_employee_id,
                           tcb.work_period_w,
                           rate.timecard_header_id,
                           tcb.fee_type_id,
                           tcb.tax_type_id,
                           tcb.wc_code_id,
                           tcb.fr_fringe_line_id,
                           tcb.deduction_type_id,
                           schedule_occupation_id,
                           work_date,
                           tcb.work_state,
                           tcb.line_type,
                           tcb.is_flat,
                           tcb.calc_by,
                           ROUND(isnull(taxable_amount, 0.00) * rate.[percent], 2) AS taxable,
                           ROUND(amount_billed_on * rate.[percent], 2) AS billed_on,
                           ROUND(amount * rate.[percent], 2) AS amount,
                           tcb.tax_rate,
                           tcb.[description],
                           tcb.country,
                           tcb.[state],
                           isnull(tcb.tk1_val, '') AS tk1_val_fringe,
                           isnull(tcb.tk1_val, '') AS tk1_val,
                           isnull(tcb.tk2_val, '') AS tk2_val,
                           isnull(tcb.tk3_val, '') AS tk3_val,
                           isnull(tcb.tk4_val, '') AS tk4_val,
                           isnull(tcb.tk5_val, '') AS tk5_val,
                           isnull(tcb.tk6_val, '') AS tk6_val,
                           isnull(tcb.tk7_val, '') AS tk7_val,
                           isnull(tcb.tk8_val, '') AS tk8_val,
                           isnull(tcb.tk9_val, '') AS tk9_val,
                           isnull(tcb.tk10_val, '') AS tk10_val,
                           tcb.work_state AS tk_work_state,
                           iif(tcb.client_prod_job_num_id = 0, NULL, tcb.client_prod_job_num_id) AS client_prod_job_num_id,
                           0 AS Deleted,
                           0 AS update_count,
                           tcb.create_datetime,
                           GETDATE() AS update_datetime,
                           @P_User_Id AS update_user,
						   tcb.eor_id
                FROM       (SELECT          tax_type.overhead_type AS overhead_type,
                                            b1.eor_employee_id,
                                            b1.work_period_w,
                                            tcb.fee_type_id,
                                            tcb.tax_type_id,
                                            tcb.wc_code_id,
                                            tcb.fr_fringe_line_id,
                                            tcb.deduction_type_id,
                                            tcb.schedule_occupation_id,
                                            tcb.work_date AS work_date,
                                            tcb.work_state AS work_state,
                                            tcb.line_type,
                                            isnull(tcb.is_flat, 0) AS is_flat,
                                            tcb.[description],
                                            tcb.country,
                                            tcb.[state],
                                            tcb.calc_by,
                                            GETDATE() AS create_datetime,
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
                                            tcb.client_prod_job_num_id AS client_prod_job_num_id,
                                            SUM(tcb.amount_billed_on) AS amount_billed_on,
                                            SUM(tcb.taxable_amount) AS taxable_amount,
                                            SUM(tcb.amount) AS amount,
                                            tcb.tax_rate AS tax_rate,
                                            iif((tax_type.overhead_type = 'SUI'
                                                  OR tax_type.tax_type LIKE '%FUTA-SUP'), b1.is_force_sui, 0) AS is_force_sui,
                                            iif((tax_type.overhead_type = 'SUI'
                                                  OR tax_type.tax_type LIKE '%FUTA-SUP'), b1.sui_state, '') AS sui_state,
												  b1.Eor_Id
                            FROM            Capspay.Pr_Invoice inv
                            INNER JOIN      Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                                   AND pb.is_deleted = 0
                            INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                                              AND tch.is_deleted = 0
                            INNER JOIN      Capspay.Vw_Timecard_Billing tcb ON tcb.timecard_header_id = tch.timecard_header_id
                                                                               AND tcb.is_deleted = 3
                                                                               AND tcb.line_type = 'T'
                            INNER JOIN      #tmp_timecard_billing_tax_id zz3 ON tcb.timecard_billing_id = zz3.timecard_billing_id
                            INNER JOIN      #tmp_work_billing1 b1 ON tcb.timecard_header_id = b1.timecard_header_id
                            LEFT OUTER JOIN Capspay.Pr_Tax_Type tax_type ON tcb.tax_type_id = tax_type.tax_type_id
                            WHERE           isnull(tcb.work_date, '') = ''
                                            AND inv.is_deleted = 0
                                            AND inv.invoice_group_id = @P_Invoice_Group_Id
                                            AND (isnull(tcb.work_state, '') = ''
                                                  OR (b1.is_force_sui = 1
                                                      AND (tax_type.overhead_type = 'SUI'
                                                            OR tax_type.tax_type LIKE '%FUTA-SUP')))
                            GROUP           BY
                             tax_type.overhead_type,
                             b1.eor_employee_id,
                             b1.work_period_w,
                             tcb.fee_type_id,
                             tcb.tax_type_id,
                             tcb.wc_code_id,
                             tcb.fr_fringe_line_id,
                             tcb.deduction_type_id,
                             tcb.schedule_occupation_id,
                             tcb.work_date,
                             tcb.work_state,
                             tcb.line_type,
                             isnull(tcb.is_flat, 0),
                             tcb.[description],
                             tcb.country,
                             tcb.[state],
                             tcb.calc_by,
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
                             tcb.client_prod_job_num_id,
                             tcb.tax_rate,
                             iif((tax_type.overhead_type = 'SUI'
                                   OR tax_type.tax_type LIKE '%FUTA-SUP'), b1.is_force_sui, 0),
                             iif((tax_type.overhead_type = 'SUI'
                                   OR tax_type.tax_type LIKE '%FUTA-SUP'), b1.sui_state, ''),								
							 b1.Eor_Id   ) tcb
                INNER JOIN(SELECT     tcg.eor_employee_id,
                                      tch.work_period_w,
                                      tcg.timecard_header_id,--tcg.work_state,
                                      SUM(pay_amount) AS pay_amount,
                                      MAX(tot.tot_taxable) AS tot_taxable,
                                      ROUND(SUM(pay_amount) / MAX(tot.tot_taxable), 8) AS [percent]
                           FROM       #tmp_gross_lines tcg
                           INNER JOIN Capspay.Tc_Timecard_Header tch ON tcg.timecard_header_id = tch.timecard_header_id
                                                                        AND tch.is_deleted = 0
                           INNER JOIN #tmp_work_billing1 b3 ON tcg.timecard_header_id = b3.timecard_header_id
                                                               AND tcg.is_deleted = 0
                           INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tcg.batch_id
                           INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                           INNER JOIN Capspay.Su_Location loc ON tcg.location_id = loc.location_id
                           INNER JOIN(SELECT     b2.eor_employee_id,
                                                 SUM(tcg.pay_amount) AS tot_taxable,
                                                 b2.work_period_w
                                      FROM       #tmp_gross_lines tcg
                                      INNER JOIN #tmp_work_billing1 b2 ON tcg.timecard_header_id = b2.timecard_header_id
                                                                          AND tcg.is_deleted = 0
                                      WHERE      tcg.is_taxable = 1
                                      GROUP      BY
                                       b2.eor_employee_id,
                                       b2.work_period_w) tot ON tot.eor_employee_id = tcg.eor_employee_id
                                                                AND tot.work_period_w = tch.work_period_w
                           WHERE      tcg.is_taxable = 1
                                      AND tcg.is_deleted = 0
                           GROUP      BY
                            tcg.eor_employee_id,
                            tch.work_period_w,
                            tcg.timecard_header_id) rate ON tcb.eor_employee_id = rate.eor_employee_id
                                                            AND tcb.work_period_w = rate.work_period_w
                INNER JOIN Capspay.Tc_Timecard_Header tch ON rate.timecard_header_id = tch.timecard_header_id
                                                             AND tch.is_deleted = 0
                --/*below join CapsPay.Vw_Timecard_Billing tcb2 to handle same employee with multiple tc for same pay period, 
                --  as taxes will be loaded only with one of the timecard*/
                --INNER JOIN (SELECT DISTINCT
                --                   Tc_Timecard_Billing_Tax.timecard_header_id
                --            FROM   Capspay.Tc_Timecard_Billing_Tax
                --            -- INNER JOIN #tmp_work_billing1 ON #tmp_Work_Billing1.timecard_header_id = Tc_Timecard_Billing_Tax.timecard_header_id
                --            WHERE  is_deleted = 3) tcb2 ON tcb2.timecard_header_id = tch.timecard_header_id
                INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                  AND pb.is_deleted = 0
                INNER JOIN Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                     AND inv.is_deleted = 0
                                                     AND inv.invoice_group_id = @P_Invoice_Group_Id
                                                     AND @P_Is_Recalc_Billing = 0
                ORDER      BY
                  rate.timecard_header_id,
                  tcb.tax_type_id

                IF OBJECT_ID('tempdb..#tmp_timecard_billing_diffs') IS NOT NULL
                  DROP TABLE #tmp_timecard_billing_diffs

                -- round up split billing rows to match original totals
                SELECT     n.timecard_billing_id,
                           n.eor_employee_id,
                           n.new_amount,
                           o.old_amount,
                           ROUND(o.old_amount - n.new_amount, 2) AS diff,
                           n.new_taxable,
                           o.old_taxable,
                           ROUND(o.old_taxable - n.new_taxable, 2) AS taxable_diff,
                           n.new_billed_on,
                           o.old_billed_on,
                           ROUND(o.old_billed_on - n.new_billed_on, 2) AS billed_diff
                INTO       #tmp_timecard_billing_diffs
                FROM       (SELECT          bill.eor_employee_id,
                                            bill.work_period_w,
                                            MAX(bill.timecard_billing_id) AS timecard_billing_id,
                                            MAX(bill.timecard_header_id) AS timecard_header_id,
                                            bill.line_type,
                                            isnull(bill.work_state, '') AS work_state,
                                            bill.[description],
                                            SUM(bill.taxable_amount) AS new_taxable,
                                            SUM(bill.amount_billed_on) AS new_billed_on,
                                            SUM(amount) AS new_amount
                            FROM            #tmp_timecard_billing bill
                            INNER JOIN      #tmp_work_billing1 b1 ON bill.timecard_header_id = b1.timecard_header_id
                                                                     AND bill.is_deleted = 0
                            INNER JOIN      Capspay.Tc_Timecard_Header tch ON bill.timecard_header_id = tch.timecard_header_id
                                                                              AND tch.is_deleted = 0
                            LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                                          AND tcha.is_deleted = 0
                            WHERE           bill.is_deleted = 0
                                            AND isnull(tcha.is_negative_adjustment, 0) = 0
                            GROUP           BY
                             bill.eor_employee_id,
                             bill.work_period_w,
                             --bill.timecard_billing_id,
                             --bill.timecard_header_id,
                             bill.line_type,
                             isnull(bill.work_state, ''),
                             bill.[description]) n
                INNER JOIN(SELECT     b1.eor_employee_id,--b1.Timecard_Header_Id,
                                      tch.work_period_w,
                                      bill.line_type,
                                      isnull(bill.work_state, '') AS work_state,
                                      bill.description,
                                      SUM(bill.taxable_amount) AS old_taxable,
                                      SUM(bill.amount_billed_on) AS old_billed_on,
                                      SUM(bill.amount) AS old_amount
                           FROM       Capspay.Vw_Timecard_Billing bill
                           INNER JOIN #tmp_timecard_billing_tax_id zz3 ON bill.timecard_billing_id = zz3.timecard_billing_id
                           INNER JOIN #tmp_work_billing1 b1 ON bill.timecard_header_id = b1.timecard_header_id
                           INNER JOIN Capspay.Tc_Timecard_Header tch ON bill.timecard_header_id = tch.timecard_header_id
                                                                        AND tch.is_deleted = 0
                           INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                             AND pb.is_deleted = 0
                           INNER JOIN Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                                AND inv.is_deleted = 0
                                                                AND inv.invoice_group_id = @P_Invoice_Group_Id
                           WHERE      bill.is_deleted = 3
                           GROUP      BY
                            b1.eor_employee_id,--b1.Timecard_Header_Id,
                            tch.work_period_w,
                            bill.line_type,
                            bill.work_state,
                            bill.[description]) o ON n.eor_employee_id = o.eor_employee_id
                                                     AND n.line_type = o.line_type
                                                     AND n.work_state = o.work_state
                                                     AND n.work_period_w = o.work_period_w
                                                     AND n.description = o.description
                --AND o.Timecard_Header_Id = n.timecard_header_id
                WHERE      ROUND(o.old_amount - n.new_amount, 2) != 0
                            OR ROUND(o.old_taxable - n.new_taxable, 2) != 0
                            OR ROUND(o.old_billed_on - n.new_billed_on, 2) != 0

                CREATE INDEX Ix_#tmp_timecard_billing_diffs
                  ON #tmp_timecard_billing_diffs (timecard_billing_id)

                UPDATE #tmp_timecard_billing
                SET    amount = tcb.amount + difs.diff,
                       taxable_amount = tcb.taxable_amount + taxable_diff,
                       amount_billed_on = tcb.amount_billed_on + billed_diff
                FROM   #tmp_timecard_billing tcb,
                       #tmp_timecard_billing_diffs difs
                WHERE  tcb.timecard_billing_id = difs.timecard_billing_id

				UPDATE tcb
				SET tcb.calc_by='H'
				FROM #tmp_timecard_billing tcb
				JOIN CapsPay.Pr_Tax_Non_Symmetry nonsymm
				ON nonsymm.Tax_Type_Id = tcb.tax_type_id
				AND tcb.eor_Id=nonsymm.Eor_Id
				AND nonsymm.Is_Deleted=0 AND nonsymm.Is_Active=1
				AND nonsymm.Calc_By='H' AND tcb.calc_by IS NULL
				AND tcb.line_type='T'

                --insert modified multi-tc taxes 
                INSERT INTO Capspay.Tc_Timecard_Billing_Tax
                            (timecard_header_id,
                             tax_type_id,
                             schedule_occupation_id,
                             work_date,
                             work_state,
                             is_flat,
                             amount_billed_on,
                             taxable_amount,
                             tax_rate,
                             calc_by,
                             amount,
                             [description],
                             country,
                             [state],
                             client_prod_job_num_id,
                             tk1_val_fringe,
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
                             tk_work_state,
                             is_deleted,
                             update_count,
                             created_on,
                             updated_on,
                             updated_by)
                SELECT timecard_header_id,
                       tax_type_id,
                       schedule_occupation_id,
                       work_date,
                       work_state,
                       is_flat,
                       amount_billed_on,
                       taxable_amount,
                       tax_rate,
                       calc_by,
                       amount,
                       [description],
                       country,
                       [state],
                       client_prod_job_num_id,
                       tk1_val_fringe,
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
                       RIGHT(isnull(tk_work_state, ''), 2) AS tk_work_state,
                       0 AS Deleted,
                       update_count,
                       created_on,
                       updated_on,
                       updated_by
                FROM   #tmp_timecard_billing

                --delete original rows from mult-tc taxes
                UPDATE Capspay.Tc_Timecard_Billing_Deduction
                SET    is_deleted = 1
                FROM   Capspay.Tc_Timecard_Billing_Deduction tcb
                       JOIN #tmp_work_billing1 b1 ON b1.timecard_header_id = tcb.timecard_header_id
                WHERE  tcb.is_deleted IN (3, 4)

                UPDATE Capspay.Tc_Timecard_Billing_Fee
                SET    is_deleted = 1
                FROM   Capspay.Tc_Timecard_Billing_Fee tcb
                       JOIN #tmp_work_billing1 b1 ON tcb.timecard_header_id = b1.timecard_header_id
                WHERE  tcb.is_deleted IN (3, 4)

                UPDATE Capspay.Tc_Timecard_Billing_Tax
                SET    is_deleted = 1
                FROM   Capspay.Tc_Timecard_Billing_Tax tcb
                       JOIN #tmp_work_billing1 b1 ON tcb.timecard_header_id = b1.timecard_header_id
                WHERE  tcb.is_deleted IN (3, 4)

                UPDATE Capspay.Tc_Timecard_Billing_Workers_Comp
                SET    is_deleted = 1
                FROM   Capspay.Tc_Timecard_Billing_Workers_Comp tcb
                       JOIN #tmp_work_billing1 b1 ON tcb.timecard_header_id = b1.timecard_header_id
                WHERE  tcb.is_deleted IN (3, 4)

                --recreate the temp table of the timecards in the batch
                TRUNCATE TABLE #tmp_work_billing1

                INSERT INTO #tmp_work_billing1
                SELECT          DISTINCT
                                tch.timecard_header_id,
                                tch.batch_id,
                                proj.project_id,
                                proj.client_id,
                                ps.eor_employee_id,
                                CASE
                                  WHEN(iif(w4.is_specify_sui_state=1, 1, 0)
                                       + iif(w4.is_sui_res_state=1, 1, 0)
                                       + iif(cl.is_force_sui_on_res=1, 1, 0)
                                       + iif(eor.is_force_sui_on_res=1, 1, 0)) > 0 THEN
                                    1
                                  ELSE
                                    0
                                END AS is_force_sui,
                                CASE
                                  WHEN isnull(w4.is_specify_sui_state, 0) > 0 THEN
                                    isnull(w4.sui_state, '')
                                  WHEN(iif(w4.is_sui_res_state=1, 1, 0)
                                       + iif(cl.is_force_sui_on_res=1, 1, 0)
                                       + iif(eor.is_force_sui_on_res=1, 1, 0)) > 0 THEN
                                    isnull(emp_addr.state, '')
                                  ELSE
                                    ''
                                END AS sui_state,
                                tch.work_period_w,
                                isnull(proj.cost_group_id, cl.cost_group_id) AS cost_group_id,
                                cl.eor_id
                FROM            Capspay.Pr_Invoice inv
                INNER JOIN      Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                       AND pb.is_deleted = 0
                INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                                  AND tch.is_deleted = 0
                LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                              AND tcha.is_deleted = 0
                INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                           AND proj.is_deleted = 0
                INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                INNER JOIN      Capspay.Aa_Eor eor ON eor.eor_id = cl.eor_id
                LEFT OUTER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                LEFT OUTER JOIN Capspay.Eo_Eor_Employee_W4_Fed w4 ON ps.eor_employee_w4_fed_id = w4.eor_employee_w4_fed_id
                LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Address emp_addr ON emp_addr.eor_employee_address_id = ps.eor_employee_address_res_id
                WHERE           inv.invoice_group_id = @P_Invoice_Group_Id
                                AND isnull(tcha.is_negative_adjustment, 0) = 0
                                AND inv.is_deleted = 0
            END

          -- end of mult-tc processing.  Now on with the main event 
          IF OBJECT_ID('tempdb..#tmp_work_billing2_1') IS NOT NULL
            DROP TABLE #tmp_work_billing2_1

          SELECT *
          INTO   #tmp_work_billing2_1
          FROM   #tmp_work_billing1

          CREATE INDEX Ix_#tmp_work_billing2_1
            ON #tmp_work_billing2_1(timecard_header_id)

          CREATE INDEX Ix_#tmp_work_billing2_1_timecard_header_id_cost_group_id
            ON #tmp_work_billing2_1(timecard_header_id, cost_group_id)

          --delete saved original rows from prev run
          UPDATE Capspay.Tc_Timecard_Billing_Deduction
          SET    is_deleted = 1
          FROM   Capspay.Tc_Timecard_Billing_Deduction tcb
                 JOIN #tmp_work_billing1 b1 ON b1.timecard_header_id = tcb.timecard_header_id
          WHERE  tcb.is_deleted IN (3, 4)

          UPDATE Capspay.Tc_Timecard_Billing_Fee
          SET    is_deleted = 1
          FROM   Capspay.Tc_Timecard_Billing_Fee tcb
                 JOIN #tmp_work_billing1 b1 ON tcb.timecard_header_id = b1.timecard_header_id
          WHERE  tcb.is_deleted IN (3, 4)

          UPDATE Capspay.Tc_Timecard_Billing_Tax
          SET    is_deleted = 1
          FROM   Capspay.Tc_Timecard_Billing_Tax tcb
                 JOIN #tmp_work_billing1 b1 ON tcb.timecard_header_id = b1.timecard_header_id
          WHERE  tcb.is_deleted IN (3, 4)

          UPDATE Capspay.Tc_Timecard_Billing_Workers_Comp
          SET    is_deleted = 1
          FROM   Capspay.Tc_Timecard_Billing_Workers_Comp tcb
                 JOIN #tmp_work_billing1 b1 ON tcb.timecard_header_id = b1.timecard_header_id
          WHERE  tcb.is_deleted IN (3, 4)

          --save original billing rows for later
          UPDATE Capspay.Tc_Timecard_Billing_Fee
          SET    is_deleted = 3
          FROM   Capspay.Tc_Timecard_Billing_Fee tcb
                 JOIN #tmp_work_billing1 b1 ON tcb.timecard_header_id = b1.timecard_header_id
                                               AND tcb.is_deleted = 0

          --save original billing rows for later
          UPDATE Capspay.Tc_Timecard_Billing_Tax
          SET    is_deleted = 3
          FROM   Capspay.Tc_Timecard_Billing_Tax tcb
                 JOIN #tmp_work_billing1 b1 ON tcb.timecard_header_id = b1.timecard_header_id
                                               AND tcb.is_deleted = 0
                                               AND @P_Is_Recalc_Billing = 0

          IF OBJECT_ID('tempdb..#tmp_timecard_billing_tax_Id_1') IS NOT NULL
            DROP TABLE #tmp_timecard_billing_tax_id_1

          SELECT     timecard_billing_id,
                     tcb.line_type
          INTO       #tmp_timecard_billing_tax_id_1
          FROM       Capspay.Vw_Timecard_Billing tcb
          INNER JOIN #tmp_work_billing1 b1 ON tcb.timecard_header_id = b1.timecard_header_id
                                              AND tcb.is_deleted = 3

          CREATE INDEX Ix_#tmp_timecard_billing_tax_id_1
            ON #tmp_timecard_billing_tax_id_1(timecard_billing_id, line_type)

          IF OBJECT_ID('tempdb..#tmp_billing_taxes') IS NOT NULL
            DROP TABLE #tmp_billing_taxes

          SELECT          tax_type.overhead_type AS overhead_type,
                          tcb.timecard_header_id,
                          tcb.fee_type_id,
                          tcb.tax_type_id,
                          tcb.wc_code_id,
                          tcb.fr_fringe_line_id,
                          tcb.deduction_type_id,
                          tcb.schedule_occupation_id,
                          tcb.work_date AS work_date,
                          tcb.work_state AS work_state,
                          'T' AS line_type,
                          isnull(tcb.is_flat, 0) AS is_flat,
                          tcb.[description],
                          tcb.country,
                          tcb.[state],
                          tcb.calc_by,
                          GETDATE() AS create_datetime,
                          SUM(tcb.amount_billed_on) AS amount_billed_on,
                          SUM(tcb.taxable_amount) AS taxable_amount,
                          SUM(tcb.amount) AS amount,
                          tcb.tax_rate AS tax_rate,
                          iif((tax_type.overhead_type = 'SUI'
                                OR tax_type.tax_type LIKE '%FUTA-SUP'), b1.is_force_sui, 0) AS is_force_sui,
                          iif((tax_type.overhead_type = 'SUI'
                                OR tax_type.tax_type LIKE '%FUTA-SUP'), b1.sui_state, '') AS sui_state,
                          b1.Eor_Id
          INTO            #tmp_billing_taxes
          FROM            Capspay.Vw_Timecard_Billing tcb
          INNER JOIN      #tmp_timecard_billing_tax_id_1 zz3 ON tcb.timecard_billing_id = zz3.timecard_billing_id
          INNER JOIN      #tmp_work_billing1 b1 ON tcb.timecard_header_id = b1.timecard_header_id
                                                   AND zz3.line_type = 'T'
                                                   AND tcb.is_deleted = 3
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON tcb.timecard_header_id = tch.timecard_header_id
                                                            AND tch.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                 AND pb.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                    AND inv.is_deleted = 0
                                                    AND inv.invoice_group_id = @P_Invoice_Group_Id
          LEFT OUTER JOIN Capspay.Pr_Tax_Type tax_type ON tcb.tax_type_id = tax_type.tax_type_id
          GROUP           BY
            tax_type.overhead_type,
            tcb.timecard_header_id,
            tcb.fee_type_id,
            tcb.tax_type_id,
            tcb.wc_code_id,
            tcb.fr_fringe_line_id,
            tcb.deduction_type_id,
            tcb.schedule_occupation_id,
            tcb.work_date,
            tcb.work_state,
            isnull(tcb.is_flat, 0),
            tcb.[description],
            tcb.country,
            tcb.[state],
            tcb.calc_by,
            tcb.tax_rate,
            iif((tax_type.overhead_type = 'SUI'
                  OR tax_type.tax_type LIKE '%FUTA-SUP'), b1.is_force_sui, 0),
            iif((tax_type.overhead_type = 'SUI'
                  OR tax_type.tax_type LIKE '%FUTA-SUP'), b1.sui_state, ''),
            b1.Eor_Id

          CREATE INDEX Ix_#tmp_billing_taxes
            ON #tmp_billing_taxes (timecard_header_id, tax_type_id)

          IF OBJECT_ID('tempdb..#tmp_taxable_gross') IS NOT NULL
            DROP TABLE #tmp_taxable_gross

          SELECT          pb.batch_id,
                          tcg.timecard_header_id,
                          tcg.work_start_date,
                          tcg.schedule_occupation_id,
                          tcg.work_state AS work_state,
                          isnull(tcga.tk1_val, tcg.tk1_val) AS tk1_val,
                          isnull(tcga.tk2_val, tcg.tk2_val) AS tk2_val,
                          isnull(tcga.tk3_val, tcg.tk3_val) AS tk3_val,
                          isnull(tcga.tk4_val, tcg.tk4_val) AS tk4_val,
                          isnull(tcga.tk5_val, tcg.tk5_val) AS tk5_val,
                          isnull(tcga.tk6_val, tcg.tk6_val) AS tk6_val,
                          isnull(tcga.tk7_val, tcg.tk7_val) AS tk7_val,
                          isnull(tcga.tk8_val, tcg.tk8_val) AS tk8_val,
                          isnull(tcga.tk9_val, tcg.tk9_val) AS tk9_val,
                          isnull(tcga.tk10_val, tcg.tk10_val) AS tk10_val,
                          COALESCE(tcg.client_prod_job_num_id, pb.client_prod_job_num_id, proj.client_prod_job_num_id, 0) AS client_prod_job_num_id,
                          ROUND(SUM(isnull(tcga.split_gross, tcg.pay_amount)), 2) AS pay_amount,
                          cl.client_id,
						  tcg.res_state
          INTO            #tmp_taxable_gross
          FROM            Capspay.Tc_Timecard_Header tch
          INNER JOIN      #tmp_work_billing2_1 b2 ON tch.timecard_header_id = b2.timecard_header_id
          INNER JOIN      #tmp_gross_lines tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                  AND tcg.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Gross_Alloc tcga ON tcga.timecard_gross_id = tcg.timecard_gross_id
                                                                  AND tcga.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
          INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
          INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                                  AND cl.is_deleted = 0
          WHERE           tcg.is_taxable = 1
                          AND tch.is_deleted = 0
          GROUP           BY
            pb.batch_id,
            tcg.timecard_header_id,
            tcg.work_start_date,
            tcg.schedule_occupation_id,
            tcg.work_state,
            isnull(tcga.tk1_val, tcg.tk1_val),
            isnull(tcga.tk2_val, tcg.tk2_val),
            isnull(tcga.tk3_val, tcg.tk3_val),
            isnull(tcga.tk4_val, tcg.tk4_val),
            isnull(tcga.tk5_val, tcg.tk5_val),
            isnull(tcga.tk6_val, tcg.tk6_val),
            isnull(tcga.tk7_val, tcg.tk7_val),
            isnull(tcga.tk8_val, tcg.tk8_val),
            isnull(tcga.tk9_val, tcg.tk9_val),
            isnull(tcga.tk10_val, tcg.tk10_val),
            COALESCE(tcg.client_prod_job_num_id, pb.client_prod_job_num_id, proj.client_prod_job_num_id, 0),
            cl.client_id,
			tcg.res_state

          CREATE INDEX Ix_#tmp_taxable_gross
            ON #tmp_taxable_gross (batch_id, timecard_header_id)

          CREATE INDEX Ix_#tmp_taxable_gross2
            ON #tmp_taxable_gross (timecard_header_id, work_state)

          IF OBJECT_ID('tempdb..#tmp_taxable_gross_tot_by_state') IS NOT NULL
            DROP TABLE #tmp_taxable_gross_tot_by_state

          SELECT tcg.timecard_header_id,
                 SUM(pay_amount) AS tot_taxable,
                 tcg.work_state
          INTO   #tmp_taxable_gross_tot_by_state
          FROM   #tmp_taxable_gross tcg
          GROUP  BY
            tcg.timecard_header_id,
            tcg.work_state

          CREATE INDEX Ix_#tmp_taxable_gross_tot_by_state
            ON #tmp_taxable_gross_tot_by_state (timecard_header_id, work_state)

          IF OBJECT_ID('tempdb..#tmp_taxable_gross_no_state') IS NOT NULL
            DROP TABLE #tmp_taxable_gross_no_state

          SELECT tcg.timecard_header_id,
                 SUM(tot_taxable) AS tot_taxable
          INTO   #tmp_taxable_gross_no_state
          FROM   #tmp_taxable_gross_tot_by_state tcg
          GROUP  BY
            tcg.timecard_header_id

          CREATE INDEX Ix_#tmp_taxable_gross_no_state
            ON #tmp_taxable_gross_no_state (timecard_header_id)

          DELETE FROM #tmp_timecard_billing;

          --insert new split billing rows for tax billing rows for state taxes, by taxable gross TKs & dates
          INSERT INTO #tmp_timecard_billing
                      (timecard_header_id,
                       fee_type_id,
                       tax_type_id,
                       wc_code_id,
                       fr_fringe_line_id,
                       deduction_type_id,
                       schedule_occupation_id,
                       work_date,
                       work_state,
                       line_type,
                       is_flat,
                       calc_by,
                       taxable_amount,
                       amount_billed_on,
                       amount,
                       tax_rate,
                       [description],
                       country,
                       [state],
                       tk1_val_fringe,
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
                       tk_work_state,
                       client_prod_job_num_id,
                       is_deleted,
                       update_count,
                       created_on,
                       updated_on,
                       updated_by,
					   eor_Id)
          SELECT     tcb.timecard_header_id,
                     tcb.fee_type_id,
                     tcb.tax_type_id,
                     tcb.wc_code_id,
                     tcb.fr_fringe_line_id,
                     tcb.deduction_type_id,
                     isnull(tcb.schedule_occupation_id, rate.schedule_occupation_id) AS schedule_occupation_id,
                     rate.work_start_date AS work_date,
                     tcb.work_state,
                     tcb.line_type,
                     tcb.is_flat,
                     tcb.calc_by,    
					 IIF(tax.Tax_Type ='41-000-0000-ER_WC-000' OR tax.Tax_Type='41-000-0000-WC-000',tcb.taxable_amount, ROUND(isnull(tcb.taxable_amount, 0.00) * rate.[percent], 2)) AS taxable_amount,
                     IIF(tax.Tax_Type ='41-000-0000-ER_WC-000' OR tax.Tax_Type='41-000-0000-WC-000',tcb.amount_billed_on,ROUND(tcb.amount_billed_on * rate.[percent], 2)) AS amount_billed_on,
                     IIF(tax.Tax_Type ='41-000-0000-ER_WC-000' OR tax.Tax_Type='41-000-0000-WC-000',tcb.amount,ROUND(tcb.amount * rate.[percent], 2)) AS amount,
                     IIF(tax.Tax_Type ='41-000-0000-ER_WC-000' OR tax.Tax_Type='41-000-0000-WC-000',( SELECT taxlocal.resrate
                                                                                                       FROM CapsPay.Symmetry_Taxes_Tax_Locals taxlocal
                                                                                                       WHERE tax.Tax_Type = taxlocal.uTaxID
                                                                                                             AND taxlocal.taxEffectiveDate <= @V_Pay_Date
                                                                                                       ORDER BY taxlocal.taxEffectiveDate DESC OFFSET 0 ROWS FETCH NEXT 1 ROW ONLY
                                                                                                       ),tcb.tax_rate) AS tax_rate,
                     tcb.[description],
                     tcb.country,
                     tcb.[state],
                     isnull(rate.tk1_val, '') AS tk1_val_fringe,
                     isnull(rate.tk1_val, '') AS tk1_val,
                     isnull(rate.tk2_val, '') AS tk2_val,
                     isnull(rate.tk3_val, '') AS tk3_val,
                     isnull(rate.tk4_val, '') AS tk4_val,
                     isnull(rate.tk5_val, '') AS tk5_val,
                     isnull(rate.tk6_val, '') AS tk6_val,
                     isnull(rate.tk7_val, '') AS tk7_val,
                     isnull(rate.tk8_val, '') AS tk8_val,
                     isnull(rate.tk9_val, '') AS tk9_val,
                     isnull(rate.tk10_val, '') AS tk10_val,
                     rate.work_state AS tk_work_state,
                     CASE
                       WHEN rate.client_prod_job_num_id = 0 THEN
                         NULL
                       ELSE
                         rate.client_prod_job_num_id
                     END AS client_prod_job_num_id,
                     0 AS Deleted,
                     0 AS update_count,
                     tcb.create_datetime,
                     GETDATE() AS update_datetime,
                     @P_User_Id AS update_user,
					 tcb.Eor_Id
          FROM       #tmp_billing_taxes tcb
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tcb.timecard_header_id = tch.timecard_header_id
                                                       AND tch.is_deleted = 0
                                                       AND isnull(tcb.work_state, '') > ''
                                                       AND tcb.is_force_sui = 0
                                                       AND @P_Is_Recalc_Billing = 0          
		  INNER JOIN CapsPay.Pr_Tax_Type tax ON tax.Tax_Type_Id = tcb.Tax_Type_Id
												AND tax.Is_Deleted=0
		
          INNER JOIN(SELECT     tcg.batch_id,
                                tcg.timecard_header_id,
                                tcg.work_start_date,
                                tcg.schedule_occupation_id,
                                tcg.work_state AS work_state,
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
                                tcg.client_prod_job_num_id AS client_prod_job_num_id,
                                (pay_amount) AS pay_amount,
                                tot.tot_taxable,
                                ROUND((pay_amount) / tot.tot_taxable, 8) AS [percent],
                                tcg.client_id
                     FROM       #tmp_taxable_gross tcg
                     INNER JOIN #tmp_taxable_gross_tot_by_state tot ON tot.timecard_header_id = tcg.timecard_header_id
                                                                       AND tot.work_state = tcg.work_state
                                                                       AND tot.tot_taxable != 0) rate ON tcb.timecard_header_id = rate.timecard_header_id
                                                                                                         AND COALESCE(tcb.work_date, rate.work_start_date) = rate.work_start_date
                                                                                                         AND
          COALESCE(tcb.schedule_occupation_id, rate.schedule_occupation_id) = rate.schedule_occupation_id
                                                                                                         AND (tcb.work_state = rate.work_state)

          --insert new split billing rows for tax billing rows for state taxes, by taxable gross TKs & dates
          INSERT INTO #tmp_timecard_billing
                      (timecard_header_id,
                       fee_type_id,
                       tax_type_id,
                       wc_code_id,
                       fr_fringe_line_id,
                       deduction_type_id,
                       schedule_occupation_id,
                       work_date,
                       work_state,
                       line_type,
                       is_flat,
                       calc_by,
                       taxable_amount,
                       amount_billed_on,
                       amount,
                       tax_rate,
                       [description],
                       country,
                       [state],
                       tk1_val_fringe,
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
                       tk_work_state,
                       client_prod_job_num_id,
                       is_deleted,
                       update_count,
                       created_on,
                       updated_on,
                       updated_by,
					   eor_Id)
          SELECT     tcb.timecard_header_id,
                     tcb.fee_type_id,
                     tcb.tax_type_id,
                     tcb.wc_code_id,
                     tcb.fr_fringe_line_id,
                     tcb.deduction_type_id,
                     isnull(tcb.schedule_occupation_id, rate.schedule_occupation_id) AS schedule_occupation_id,
                     rate.work_start_date AS work_date,
                     tcb.work_state,
                     tcb.line_type,
                     tcb.is_flat,
                     tcb.calc_by,    
					 IIF(tax.Tax_Type ='41-000-0000-ER_WC-000' OR tax.Tax_Type='41-000-0000-WC-000',tcb.taxable_amount, ROUND(isnull(tcb.taxable_amount, 0.00) * rate.[percent], 2)) AS taxable_amount,
                     IIF(tax.Tax_Type ='41-000-0000-ER_WC-000' OR tax.Tax_Type='41-000-0000-WC-000',tcb.amount_billed_on,ROUND(tcb.amount_billed_on * rate.[percent], 2)) AS amount_billed_on,
                     IIF(tax.Tax_Type ='41-000-0000-ER_WC-000' OR tax.Tax_Type='41-000-0000-WC-000',tcb.amount,ROUND(tcb.amount * rate.[percent], 2)) AS amount,
                     IIF(tax.Tax_Type ='41-000-0000-ER_WC-000' OR tax.Tax_Type='41-000-0000-WC-000',( SELECT taxlocal.resrate
                                                                                                       FROM CapsPay.Symmetry_Taxes_Tax_Locals taxlocal
                                                                                                       WHERE tax.Tax_Type = taxlocal.uTaxID
                                                                                                             AND taxlocal.taxEffectiveDate <= @V_Pay_Date
                                                                                                       ORDER BY taxlocal.taxEffectiveDate DESC OFFSET 0 ROWS FETCH NEXT 1 ROW ONLY
                                                                                                       ),tcb.tax_rate) AS tax_rate,
                     tcb.[description],
                     tcb.country,
                     tcb.[state],
                     isnull(rate.tk1_val, '') AS tk1_val_fringe,
                     isnull(rate.tk1_val, '') AS tk1_val,
                     isnull(rate.tk2_val, '') AS tk2_val,
                     isnull(rate.tk3_val, '') AS tk3_val,
                     isnull(rate.tk4_val, '') AS tk4_val,
                     isnull(rate.tk5_val, '') AS tk5_val,
                     isnull(rate.tk6_val, '') AS tk6_val,
                     isnull(rate.tk7_val, '') AS tk7_val,
                     isnull(rate.tk8_val, '') AS tk8_val,
                     isnull(rate.tk9_val, '') AS tk9_val,
                     isnull(rate.tk10_val, '') AS tk10_val,
                     rate.work_state AS tk_work_state,
                     CASE
                       WHEN rate.client_prod_job_num_id = 0 THEN
                         NULL
                       ELSE
                         rate.client_prod_job_num_id
                     END AS client_prod_job_num_id,
                     0 AS Deleted,
                     0 AS update_count,
                     tcb.create_datetime,
                     GETDATE() AS update_datetime,
                     @P_User_Id AS update_user,
					 tcb.Eor_Id					 
          FROM       #tmp_billing_taxes tcb
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tcb.timecard_header_id = tch.timecard_header_id
                                                       AND tch.is_deleted = 0
                                                       AND isnull(tcb.work_state, '') > ''
                                                       AND tcb.is_force_sui = 0
                                                       AND @P_Is_Recalc_Billing = 0          
		  INNER JOIN CapsPay.Pr_Tax_Type tax ON tax.Tax_Type_Id = tcb.Tax_Type_Id
												AND tax.Is_Deleted=0
		
          INNER JOIN(SELECT     tcg.batch_id,
                                tcg.timecard_header_id,
                                tcg.work_start_date,
                                tcg.schedule_occupation_id,
                                tcg.work_state AS work_state,
								tcg.res_state,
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
                                tcg.client_prod_job_num_id AS client_prod_job_num_id,
                                (pay_amount) AS pay_amount,
                                tot.tot_taxable,
                                ROUND((pay_amount) / tot.tot_taxable, 8) AS [percent],
                                tcg.client_id
                     FROM       #tmp_taxable_gross tcg					 
                     INNER JOIN #tmp_taxable_gross_tot_by_state tot ON tot.timecard_header_id = tcg.timecard_header_id
                                                                       AND tot.work_state = tcg.work_state
                                                                       AND tot.tot_taxable != 0) rate ON tcb.timecard_header_id = rate.timecard_header_id
                                                                                                         AND COALESCE(tcb.work_date, rate.work_start_date) = rate.work_start_date
                                                                                                         AND
          COALESCE(tcb.schedule_occupation_id, rate.schedule_occupation_id) = rate.schedule_occupation_id
                                                                                                         AND (tcb.work_state != rate.work_state)
																										 AND tcb.State=rate.res_state
			WHERE tax.Tax_Type IN ('00-000-0000-ER_FUTA-SUP','00-000-0000-ER_FUTA-SUP-BCR')

          IF OBJECT_ID('tempdb..#tmp_missing_state_taxes') IS NOT NULL
            DROP TABLE #tmp_missing_state_taxes

          SELECT          b.timecard_header_id,
                          b.tax_type_id
          INTO            #tmp_missing_state_taxes
          FROM            (SELECT timecard_header_id,
                                  tax_type_id,
                                  SUM(amount) AS amount
                           FROM   #tmp_billing_taxes tcb
                           WHERE  isnull(tcb.work_state, '') > ''
                           GROUP  BY
                            timecard_header_id,
                            tax_type_id) b
          LEFT OUTER JOIN(SELECT timecard_header_id,
                                 tch.tax_type_id AS tax_type_id,
                                 SUM(amount) AS amount
                          FROM   #tmp_timecard_billing tch
                          WHERE  tch.line_type = 'T'
                          GROUP  BY
                           timecard_header_id,
                           tch.tax_type_id) a ON a.timecard_header_id = b.timecard_header_id
                                                 AND a.tax_type_id = b.tax_type_id
          WHERE           a.timecard_header_id IS NULL

          CREATE INDEX Ix_#tmp_missing_state_taxes
            ON #tmp_missing_state_taxes (timecard_header_id, tax_type_id)

          --insert new split billing rows for tax billing rows for fed taxes, by taxable gross TKs & dates
          INSERT INTO #tmp_timecard_billing
                      (timecard_header_id,
                       fee_type_id,
                       tax_type_id,
                       wc_code_id,
                       fr_fringe_line_id,
                       deduction_type_id,
                       schedule_occupation_id,
                       work_date,
                       work_state,
                       line_type,
                       is_flat,
                       calc_by,
                       taxable_amount,
                       amount_billed_on,
                       amount,
                       tax_rate,
                       [description],
                       country,
                       [state],
                       tk1_val_fringe,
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
                       tk_work_state,
                       client_prod_job_num_id,
                       is_deleted,
                       update_count,
                       created_on,
                       updated_on,
                       updated_by,
					   eor_Id)
          SELECT          tcb.timecard_header_id,
                          tcb.fee_type_id,
                          tcb.tax_type_id,
                          tcb.wc_code_id,
                          tcb.fr_fringe_line_id,
                          tcb.deduction_type_id,
                          isnull(tcb.schedule_occupation_id, rate.schedule_occupation_id) AS schedule_occupation_id,
                          rate.work_start_date AS work_date,
                          tcb.work_state,
                          tcb.line_type,
                          tcb.is_flat,
                          tcb.calc_by,
                          ROUND(isnull(taxable_amount, 0.00) * rate.[percent], 2) AS taxable,
                          ROUND(amount_billed_on * rate.[percent], 2) AS billed_on,
                          ROUND(amount * rate.[percent], 2) AS amount,
                          tcb.tax_rate,
                          tcb.[description],
                          tcb.country,
                          tcb.[state],
                          isnull(rate.tk1_val, '') AS tk1_val_fringe,
                          isnull(rate.tk1_val, '') AS tk1_val,
                          isnull(rate.tk2_val, '') AS tk2_val,
                          isnull(rate.tk3_val, '') AS tk3_val,
                          isnull(rate.tk4_val, '') AS tk4_val,
                          isnull(rate.tk5_val, '') AS tk5_val,
                          isnull(rate.tk6_val, '') AS tk6_val,
                          isnull(rate.tk7_val, '') AS tk7_val,
                          isnull(rate.tk8_val, '') AS tk8_val,
                          isnull(rate.tk9_val, '') AS tk9_val,
                          isnull(rate.tk10_val, '') AS tk10_val,
                          rate.work_state AS tk_work_state,
                          CASE
                            WHEN rate.client_prod_job_num_id = 0 THEN
                              NULL
                            ELSE
                              rate.client_prod_job_num_id
                          END AS client_prod_job_num_id,
                          0 AS Deleted,
                          0 AS update_count,
                          tcb.create_datetime,
                          GETDATE() AS update_datetime,
                          @P_User_Id AS update_user,
						  tcb.Eor_Id
          FROM            #tmp_billing_taxes tcb
          INNER JOIN      (SELECT     tcg.batch_id,
                                      tcg.timecard_header_id,
                                      tcg.work_start_date,
                                      tcg.schedule_occupation_id,
                                      tcg.work_state AS work_state,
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
                                      tcg.client_prod_job_num_id AS client_prod_job_num_id,
                                      pay_amount AS pay_amount,
                                      tot.tot_taxable,
                                      ROUND((pay_amount) / tot.tot_taxable, 8) AS [percent],
                                      tcg.client_id
                           FROM       #tmp_taxable_gross tcg
                           INNER JOIN #tmp_taxable_gross_no_state tot ON tot.timecard_header_id = tcg.timecard_header_id) rate ON tcb.timecard_header_id = rate.timecard_header_id
                                                                                                                                  AND @P_Is_Recalc_Billing = 0
                                                                                                                                  AND
          isnull(tcb.work_date, rate.work_start_date) = rate.work_start_date
                                                                                                                                  AND
                                                 isnull(tcb.schedule_occupation_id, rate.schedule_occupation_id) = rate.schedule_occupation_id
          LEFT OUTER JOIN #tmp_missing_state_taxes zzmiss ON tcb.timecard_header_id = zzmiss.timecard_header_id
                                                             AND tcb.tax_type_id = zzmiss.tax_type_id
          WHERE           (isnull(tcb.work_state, '') = ''
                            OR tcb.is_force_sui = 1
                            OR zzmiss.timecard_header_id IS NOT NULL)

          --insert new split billing rows for Fees on taxable gross only, by feesable/taxable gross TKs only - no postage
          INSERT INTO #tmp_timecard_billing
                      (timecard_header_id,
                       fee_type_id,
                       tax_type_id,
                       wc_code_id,
                       fr_fringe_line_id,
                       deduction_type_id,
                       schedule_occupation_id,
                       work_date,
                       work_state,
                       line_type,
                       is_flat,
                       calc_by,
                       taxable_amount,
                       amount_billed_on,
                       amount,
                       [description],
                       country,
                       [state],
                       tk1_val_fringe,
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
                       tk_work_state,
                       client_prod_job_num_id,
                       is_deleted,
                       update_count,
                       created_on,
                       updated_on,
                       updated_by,
					   eor_Id)
          SELECT     tcb.timecard_header_id,
                     tcb.fee_type_id,
                     tcb.tax_type_id,
                     tcb.wc_code_id,
                     tcb.fr_fringe_line_id,
                     tcb.deduction_type_id,
                     isnull(tcb.schedule_occupation_id, rate.schedule_occupation_id) AS schedule_occupation_id,
                     rate.work_start_date AS work_date,
                     tcb.work_state,
                     tcb.line_type,
                     tcb.is_flat,
                     tcb.calc_by,
                     ROUND(isnull(taxable_amount, 0.00) * rate.[percent], 2) AS taxable,
                     ROUND(amount_billed_on * rate.[percent], 2) AS billed_on,
                     ROUND(amount * rate.[percent], 2) AS amount,
                     tcb.[description],
                     tcb.country,
                     tcb.[state],
                     isnull(rate.tk1_val, '') AS tk1_val_fringe,
                     isnull(rate.tk1_val, '') AS tk1_val,
                     isnull(rate.tk2_val, '') AS tk2_val,
                     isnull(rate.tk3_val, '') AS tk3_val,
                     isnull(rate.tk4_val, '') AS tk4_val,
                     isnull(rate.tk5_val, '') AS tk5_val,
                     isnull(rate.tk6_val, '') AS tk6_val,
                     isnull(rate.tk7_val, '') AS tk7_val,
                     isnull(rate.tk8_val, '') AS tk8_val,
                     isnull(rate.tk9_val, '') AS tk9_val,
                     isnull(rate.tk10_val, '') AS tk10_val,
                     rate.work_state AS tk_work_state,
                     CASE
                       WHEN rate.client_prod_job_num_id = 0 THEN
                         NULL
                       ELSE
                         rate.client_prod_job_num_id
                     END AS client_prod_job_num_id,
                     0 AS Deleted,
                     0 AS update_count,
                     tcb.create_datetime,
                     GETDATE() AS update_datetime,
                     @P_User_Id AS update_user,
					 rate.eor_Id
          FROM       (SELECT          tax_type.overhead_type AS overhead_type,
                                      tcb.timecard_header_id,
                                      tcb.fee_type_id,
                                      tcb.tax_type_id,
                                      tcb.wc_code_id,
                                      tcb.fr_fringe_line_id,
                                      tcb.deduction_type_id,
                                      tcb.schedule_occupation_id,
                                      MAX(tcb.work_date) AS work_date,
                                      tcb.work_state,
                                      tcb.line_type,
                                      isnull(tcb.is_flat, 0) AS is_flat,
                                      tcb.[description],
                                      tcb.country,
                                      tcb.[state],
                                      tcb.calc_by,
                                      GETDATE() AS create_datetime,
                                      SUM(tcb.amount_billed_on) AS amount_billed_on,
                                      SUM(tcb.taxable_amount) AS taxable_amount,
                                      SUM(tcb.amount) AS amount
                      FROM            Capspay.Vw_Timecard_Billing tcb
                      INNER JOIN      #tmp_timecard_billing_tax_id_1 zz3 ON tcb.timecard_billing_id = zz3.timecard_billing_id
                                                                            AND zz3.line_type = tcb.line_type
                                                                            AND tcb.line_type IN('F', 'R')
                                                                            AND tcb.is_deleted = 3
                      INNER JOIN      Capspay.Tc_Timecard_Header tch ON tcb.timecard_header_id = tch.timecard_header_id
                                                                        AND tch.is_deleted = 0
                      INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                             AND pb.is_deleted = 0
                      INNER JOIN      Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                                AND inv.is_deleted = 0
                                                                AND inv.invoice_group_id = @P_Invoice_Group_Id
                      INNER JOIN      Capspay.Cf_Fee_Type ft ON ft.fee_type_id = tcb.fee_type_id
                                                                AND ft.is_calc_on_gross_taxable = 1
                                                                AND ft.is_calc_on_gross_nontaxable = 0
                                                                AND ft.[description] NOT LIKE '%POSTAGE%'
                      LEFT OUTER JOIN Capspay.Pr_Tax_Type tax_type ON tcb.tax_type_id = tax_type.tax_type_id
                      WHERE           isnull(tcb.work_date, '') > ''
                      GROUP           BY
                       tcb.timecard_header_id,
                       tcb.fee_type_id,
                       tcb.tax_type_id,
                       tcb.wc_code_id,
                       tcb.fr_fringe_line_id,
                       tcb.deduction_type_id,
                       tcb.schedule_occupation_id,
                       tcb.work_state,
                       tcb.line_type,
                       isnull(tcb.is_flat, 0),
                       tcb.[description],
                       tcb.country,
                       tcb.[state],
                       tcb.calc_by,
                       tax_type.overhead_type) tcb
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tcb.timecard_header_id = tch.timecard_header_id
                                                       AND tch.is_deleted = 0
                                                       AND tcb.line_type IN('F', 'R')
          INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                            AND pb.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                               AND inv.is_deleted = 0
                                               AND inv.invoice_group_id = @P_Invoice_Group_Id
          INNER JOIN(SELECT          tcg.timecard_header_id,
                                     tcg.batch_id,
                                     tcg.project_employee_id,
                                     tcg.work_start_date,
                                     tcg.schedule_occupation_id,
                                     loc.loc_state AS work_state,
                                     isnull(tcga.tk1_val, tcg.tk1_val) AS tk1_val,
                                     isnull(tcga.tk2_val, tcg.tk2_val) AS tk2_val,
                                     isnull(tcga.tk3_val, tcg.tk3_val) AS tk3_val,
                                     isnull(tcga.tk4_val, tcg.tk4_val) AS tk4_val,
                                     isnull(tcga.tk5_val, tcg.tk5_val) AS tk5_val,
                                     isnull(tcga.tk6_val, tcg.tk6_val) AS tk6_val,
                                     isnull(tcga.tk7_val, tcg.tk7_val) AS tk7_val,
                                     isnull(tcga.tk8_val, tcg.tk8_val) AS tk8_val,
                                     isnull(tcga.tk9_val, tcg.tk9_val) AS tk9_val,
                                     isnull(tcga.tk10_val, tcg.tk10_val) AS tk10_val,
                                     COALESCE(tcg.client_prod_job_num_id, pb.client_prod_job_num_id, proj.client_prod_job_num_id, 0) AS client_prod_job_num_id,
                                     ROUND(SUM(isnull(tcga.split_gross, tcg.pay_amount)), 2) AS pay_amount,
                                     MAX(tot.tot_taxable) AS tot_taxable,
                                     ROUND(SUM(isnull(tcga.split_gross, tcg.pay_amount)) / MAX(tot.tot_taxable), 8) AS [percent],
                                     tcg.client_id AS idclient,
									 b1.Eor_Id
                     FROM            #tmp_work_billing1 b1
                     INNER JOIN      #tmp_gross_lines tcg ON tcg.timecard_header_id = b1.timecard_header_id
                                                             AND tcg.is_deleted = 0
                     LEFT OUTER JOIN Capspay.Tc_Timecard_Gross_Alloc tcga ON tcga.timecard_gross_id = tcg.timecard_gross_id
                                                                             AND tcga.is_deleted = 0
                     INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tcg.batch_id
                     INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                     INNER JOIN      Capspay.Su_Location loc ON tcg.location_id = loc.location_id
                     INNER JOIN      (SELECT     tcg.timecard_header_id,
                                                 SUM(pay_amount) AS tot_taxable --, tcg.work_start_date
                                      FROM       #tmp_gross_lines tcg
                                      INNER JOIN #tmp_work_billing2_1 b2 ON tcg.timecard_header_id = b2.timecard_header_id
                                                                            AND tcg.is_deleted = 0
                                      WHERE      tcg.is_deleted = 0
                                                 AND tcg.is_feesable = 1
                                                 AND tcg.is_taxable = 1
                                      GROUP      BY
                                       tcg.timecard_header_id --, tcg.work_start_date
                                     ) tot ON tot.timecard_header_id = tcg.timecard_header_id -- and tot.work_start_date = tcg.work_start_date
                     WHERE           tcg.is_feesable = 1
                                     AND tcg.is_taxable = 1
                                     AND tcg.is_deleted = 0
                     GROUP           BY
                      tcg.timecard_header_id,
                      tcg.batch_id,
                      tcg.project_employee_id,
                      tcg.work_start_date,
                      tcg.schedule_occupation_id,
                      loc.loc_state,
                      isnull(tcga.tk1_val, tcg.tk1_val),
                      isnull(tcga.tk2_val, tcg.tk2_val),
                      isnull(tcga.tk3_val, tcg.tk3_val),
                      isnull(tcga.tk4_val, tcg.tk4_val),
                      isnull(tcga.tk5_val, tcg.tk5_val),
                      isnull(tcga.tk6_val, tcg.tk6_val),
                      isnull(tcga.tk7_val, tcg.tk7_val),
                      isnull(tcga.tk8_val, tcg.tk8_val),
                      isnull(tcga.tk9_val, tcg.tk9_val),
                      isnull(tcga.tk10_val, tcg.tk10_val),
                      COALESCE(tcg.client_prod_job_num_id, pb.client_prod_job_num_id, proj.client_prod_job_num_id, 0),
                      tcg.client_id,
					  b1.Eor_Id) rate ON tch.timecard_header_id = rate.timecard_header_id
                                             AND isnull(tcb.schedule_occupation_id, rate.schedule_occupation_id) = rate.schedule_occupation_id
                                             AND (isnull(tcb.work_state, '') = ''
                                                   OR tcb.work_state = tcb.[state]
                                                   OR tcb.work_state = rate.work_state)

          --insert new split billing rows for Fees on non-taxable gross only, by feesable/non-taxable gross TKs only - no postage
          INSERT INTO #tmp_timecard_billing
                      (timecard_header_id,
                       fee_type_id,
                       tax_type_id,
                       wc_code_id,
                       fr_fringe_line_id,
                       deduction_type_id,
                       schedule_occupation_id,
                       work_date,
                       work_state,
                       line_type,
                       is_flat,
                       calc_by,
                       taxable_amount,
                       amount_billed_on,
                       amount,
                       [description],
                       country,
                       [state],
                       tk1_val_fringe,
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
                       tk_work_state,
                       client_prod_job_num_id,
                       is_deleted,
                       update_count,
                       created_on,
                       updated_on,
                       updated_by,
					   eor_Id)
          SELECT     tcb.timecard_header_id,
                     tcb.fee_type_id,
                     tcb.tax_type_id,
                     tcb.wc_code_id,
                     tcb.fr_fringe_line_id,
                     tcb.deduction_type_id,
                     isnull(tcb.schedule_occupation_id, rate.schedule_occupation_id) AS schedule_occupation_id,
                     rate.work_start_date AS work_date,
                     tcb.work_state,
                     tcb.line_type,
                     tcb.is_flat,
                     tcb.calc_by,
                     ROUND(isnull(taxable_amount, 0.00) * rate.[percent], 2) AS taxable,
                     ROUND(amount_billed_on * rate.[percent], 2) AS billed_on,
                     ROUND(amount * rate.[percent], 2) AS amount,
                     tcb.[description],
                     tcb.country,
                     tcb.[state],
                     isnull(rate.tk1_val, '') AS tk1_val_fringe,
                     isnull(rate.tk1_val, '') AS tk1_val,
                     isnull(rate.tk2_val, '') AS tk2_val,
                     isnull(rate.tk3_val, '') AS tk3_val,
                     isnull(rate.tk4_val, '') AS tk4_val,
                     isnull(rate.tk5_val, '') AS tk5_val,
                     isnull(rate.tk6_val, '') AS tk6_val,
                     isnull(rate.tk7_val, '') AS tk7_val,
                     isnull(rate.tk8_val, '') AS tk8_val,
                     isnull(rate.tk9_val, '') AS tk9_val,
                     isnull(rate.tk10_val, '') AS tk10_val,
                     rate.work_state AS tk_work_state,
                     CASE
                       WHEN rate.client_prod_job_num_id = 0 THEN
                         NULL
                       ELSE
                         rate.client_prod_job_num_id
                     END AS client_prod_job_num_id,
                     0 AS Deleted,
                     0 AS update_count,
                     tcb.created_on,
                     GETDATE() AS update_datetime,
                     @P_User_Id AS update_user,
					 rate.eor_Id
          FROM       (SELECT          tax_type.overhead_type AS overhead_type,
                                      tcb.timecard_header_id,
                                      tcb.fee_type_id,
                                      tcb.tax_type_id,
                                      tcb.wc_code_id,
                                      tcb.fr_fringe_line_id,
                                      tcb.deduction_type_id,
                                      tcb.schedule_occupation_id,
                                      tcb.work_date AS work_date,
                                      tcb.work_state,
                                      tcb.line_type,
                                      isnull(tcb.is_flat, 0) AS is_flat,
                                      tcb.[description],
                                      tcb.country,
                                      tcb.[state],
                                      tcb.calc_by,
                                      GETDATE() AS created_on,
                                      SUM(tcb.amount_billed_on) AS amount_billed_on,
                                      SUM(tcb.taxable_amount) AS taxable_amount,
                                      SUM(tcb.amount) AS amount
                      FROM            Capspay.Vw_Timecard_Billing tcb
                      INNER JOIN      #tmp_timecard_billing_tax_id_1 zz3 ON tcb.timecard_billing_id = zz3.timecard_billing_id
                                                                            AND zz3.line_type = tcb.line_type
                                                                            AND tcb.line_type IN('F', 'R')
                                                                            AND tcb.is_deleted = 3
                      INNER JOIN      Capspay.Tc_Timecard_Header tch ON tcb.timecard_header_id = tch.timecard_header_id
                                                                        AND tch.is_deleted = 0
                      INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                             AND pb.is_deleted = 0
                      INNER JOIN      Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                                AND inv.is_deleted = 0
                                                                AND inv.invoice_group_id = @P_Invoice_Group_Id
                      INNER JOIN      Capspay.Cf_Fee_Type ft ON ft.fee_type_id = tcb.fee_type_id
                                                                AND ft.is_calc_on_gross_taxable = 0
                                                                AND ft.is_calc_on_gross_nontaxable = 1
                                                                AND ft.description NOT LIKE '%POSTAGE%'
                      LEFT OUTER JOIN Capspay.Pr_Tax_Type tax_type ON tcb.tax_type_id = tax_type.tax_type_id
                      WHERE           isnull(tcb.work_date, '') > ''
                      GROUP           BY
                       tax_type.overhead_type,
                       tcb.timecard_header_id,
                       tcb.fee_type_id,
                       tcb.tax_type_id,
                       tcb.wc_code_id,
                       tcb.fr_fringe_line_id,
                       tcb.deduction_type_id,
                       tcb.schedule_occupation_id,
                       tcb.work_date,
                       tcb.work_state,
                       tcb.line_type,
                       isnull(tcb.is_flat, 0),
                       tcb.[description],
                       tcb.country,
                       tcb.[state],
                       tcb.calc_by) tcb
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tcb.timecard_header_id = tch.timecard_header_id
                                                       AND tch.is_deleted = 0
                                                       AND tcb.line_type IN('F', 'R')
          INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                            AND pb.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                               AND inv.is_deleted = 0
                                               AND inv.invoice_group_id = @P_Invoice_Group_Id
          INNER JOIN(SELECT          tcg.timecard_header_id,
                                     tcg.batch_id,
                                     tcg.project_employee_id,
                                     tcg.work_start_date,
                                     tcg.schedule_occupation_id,
                                     loc.loc_state AS work_state,
                                     isnull(tcga.tk1_val, tcg.tk1_val) AS tk1_val,
                                     isnull(tcga.tk2_val, tcg.tk2_val) AS tk2_val,
                                     isnull(tcga.tk3_val, tcg.tk3_val) AS tk3_val,
                                     isnull(tcga.tk4_val, tcg.tk4_val) AS tk4_val,
                                     isnull(tcga.tk5_val, tcg.tk5_val) AS tk5_val,
                                     isnull(tcga.tk6_val, tcg.tk6_val) AS tk6_val,
                                     isnull(tcga.tk7_val, tcg.tk7_val) AS tk7_val,
                                     isnull(tcga.tk8_val, tcg.tk8_val) AS tk8_val,
                                     isnull(tcga.tk9_val, tcg.tk9_val) AS tk9_val,
                                     isnull(tcga.tk10_val, tcg.tk10_val) AS tk10_val,
                                     COALESCE(tcg.client_prod_job_num_id, pb.client_prod_job_num_id, proj.client_prod_job_num_id, 0) AS client_prod_job_num_id,
                                     ROUND(SUM(isnull(tcga.split_gross, tcg.pay_amount)), 2) AS pay_amount,
                                     MAX(tot.tot_taxable) AS tot_taxable,
                                     ROUND(SUM(isnull(tcga.split_gross, tcg.pay_amount)) / MAX(tot.tot_taxable), 8) AS [percent],
                                     MAX(tcg.client_id) AS idclient,
									 b1.Eor_Id
                     FROM            #tmp_gross_lines tcg
                     INNER JOIN      #tmp_work_billing1 b1 ON tcg.timecard_header_id = b1.timecard_header_id
                                                              AND tcg.is_deleted = 0
                     LEFT OUTER JOIN Capspay.Tc_Timecard_Gross_Alloc tcga ON tcga.timecard_gross_id = tcg.timecard_gross_id
                                                                             AND tcga.is_deleted = 0
                     INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tcg.batch_id
                     INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                     INNER JOIN      Capspay.Su_Location loc ON tcg.location_id = loc.location_id
                     INNER JOIN      (SELECT     tcg.timecard_header_id,
                                                 SUM(pay_amount) AS tot_taxable
                                      FROM       #tmp_gross_lines tcg
                                      INNER JOIN #tmp_work_billing2_1 b2 ON tcg.timecard_header_id = b2.timecard_header_id
                                                                            AND tcg.is_deleted = 0
                                      WHERE      tcg.is_deleted = 0
                                                 AND tcg.is_feesable = 1
                                                 AND tcg.is_taxable = 0
                                      GROUP      BY
                                       tcg.timecard_header_id) tot ON tot.timecard_header_id = tcg.timecard_header_id
                     WHERE           tcg.is_feesable = 1
                                     AND tcg.is_taxable = 0
                                     AND tcg.is_deleted = 0
                     GROUP           BY
                      tcg.timecard_header_id,
                      tcg.batch_id,
                      tcg.project_employee_id,
                      tcg.work_start_date,
                      tcg.schedule_occupation_id,
                      loc.loc_state,
                      COALESCE(tcg.client_prod_job_num_id, pb.client_prod_job_num_id, proj.client_prod_job_num_id, 0),
                      isnull(tcga.tk1_val, tcg.tk1_val),
                      isnull(tcga.tk2_val, tcg.tk2_val),
                      isnull(tcga.tk3_val, tcg.tk3_val),
                      isnull(tcga.tk4_val, tcg.tk4_val),
                      isnull(tcga.tk5_val, tcg.tk5_val),
                      isnull(tcga.tk6_val, tcg.tk6_val),
                      isnull(tcga.tk7_val, tcg.tk7_val),
                      isnull(tcga.tk8_val, tcg.tk8_val),
                      isnull(tcga.tk9_val, tcg.tk9_val),
                      isnull(tcga.tk10_val, tcg.tk10_val),
					  b1.Eor_Id) rate ON tch.timecard_header_id = rate.timecard_header_id
                                                                   AND isnull(tcb.schedule_occupation_id, rate.schedule_occupation_id) = rate.schedule_occupation_id
                                                                   AND (isnull(tcb.work_state, '') = ''
                                                                         OR tcb.work_state = tcb.state
                                                                         OR tcb.work_state = rate.work_state)

          --insert new split billing rows for Fees on both taxable and non-taxable gross, by feesable gross TKs only - no postage
          INSERT INTO #tmp_timecard_billing
                      (timecard_header_id,
                       fee_type_id,
                       tax_type_id,
                       wc_code_id,
                       fr_fringe_line_id,
                       deduction_type_id,
                       schedule_occupation_id,
                       work_date,
                       work_state,
                       line_type,
                       is_flat,
                       calc_by,
                       taxable_amount,
                       amount_billed_on,
                       amount,
                       [description],
                       country,
                       [state],
                       tk1_val_fringe,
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
                       tk_work_state,
                       client_prod_job_num_id,
                       is_deleted,
                       update_count,
                       created_on,
                       updated_on,
                       updated_by,
					   eor_Id)
          SELECT     tcb.timecard_header_id,
                     tcb.fee_type_id,
                     tcb.tax_type_id,
                     tcb.wc_code_id,
                     tcb.fr_fringe_line_id,
                     tcb.deduction_type_id,
                     isnull(tcb.schedule_occupation_id, rate.schedule_occupation_id) AS schedule_occupation_id,
                     rate.work_start_date AS work_date,
                     tcb.work_state,
                     tcb.line_type,
                     tcb.is_flat,
                     tcb.calc_by,
                     ROUND(isnull(taxable_amount, 0.00) * rate.[percent], 2) AS taxable,
                     ROUND(amount_billed_on * rate.[percent], 2) AS billed_on,
                     ROUND(amount * rate.[percent], 2) AS amount,
                     tcb.[description],
                     tcb.country,
                     tcb.[state],
                     isnull(rate.tk1_val, '') AS tk1_val_fringe,
                     isnull(rate.tk1_val, '') AS tk1_val,
                     isnull(rate.tk2_val, '') AS tk2_val,
                     isnull(rate.tk3_val, '') AS tk3_val,
                     isnull(rate.tk4_val, '') AS tk4_val,
                     isnull(rate.tk5_val, '') AS tk5_val,
                     isnull(rate.tk6_val, '') AS tk6_val,
                     isnull(rate.tk7_val, '') AS tk7_val,
                     isnull(rate.tk8_val, '') AS tk8_val,
                     isnull(rate.tk9_val, '') AS tk9_val,
                     isnull(rate.tk10_val, '') AS tk10_val,
                     rate.work_state AS tk_work_state,
                     CASE
                       WHEN rate.client_prod_job_num_id = 0 THEN
                         NULL
                       ELSE
                         rate.client_prod_job_num_id
                     END AS client_prod_job_num_id,
                     0 AS Deleted,
                     0 AS update_count,
                     tcb.create_datetime,
                     GETDATE() AS update_datetime,
                     @P_User_Id AS update_user,
					 rate.eor_Id
          FROM       (SELECT          tax_type.overhead_type AS overhead_type,
                                      tcb.timecard_header_id,
                                      tcb.fee_type_id,
                                      tcb.tax_type_id,
                                      tcb.wc_code_id,
                                      tcb.fr_fringe_line_id,
                                      tcb.deduction_type_id,
                                      tcb.schedule_occupation_id,
                                      tcb.work_date AS work_date,
                                      tcb.work_state,
                                      tcb.line_type,
                                      isnull(tcb.is_flat, 0) AS is_flat,
                                      tcb.[description],
                                      tcb.country,
                                      tcb.[state],
                                      tcb.calc_by,
                                      GETDATE() AS create_datetime,
                                      SUM(tcb.amount_billed_on) AS amount_billed_on,
                                      SUM(tcb.taxable_amount) AS taxable_amount,
                                      SUM(tcb.amount) AS amount
                      FROM            Capspay.Vw_Timecard_Billing tcb
                      INNER JOIN      #tmp_timecard_billing_tax_id_1 zz3 ON tcb.timecard_billing_id = zz3.timecard_billing_id
                                                                            AND tcb.line_type IN('F', 'R')
                                                                            AND tcb.is_deleted = 3
                      INNER JOIN      Capspay.Tc_Timecard_Header tch ON tcb.timecard_header_id = tch.timecard_header_id
                                                                        AND tch.is_deleted = 0
                      INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                             AND pb.is_deleted = 0
                      INNER JOIN      Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                                AND inv.is_deleted = 0
                                                                AND inv.invoice_group_id = @P_Invoice_Group_Id
                      INNER JOIN      Capspay.Cf_Fee_Type ft ON ft.fee_type_id = tcb.fee_type_id
                                                                AND ((ft.is_calc_on_gross_taxable = 1
                                                                      AND ft.is_calc_on_gross_nontaxable = 1)
                                                                      OR (ft.is_calc_on_gross_taxable = 0
                                                                          AND ft.is_calc_on_gross_nontaxable = 0))
                                                                AND ft.description NOT LIKE '%POSTAGE%'
                      LEFT OUTER JOIN Capspay.Pr_Tax_Type tax_type ON tcb.tax_type_id = tax_type.tax_type_id
                      WHERE           isnull(tcb.work_date, '') > ''
                      GROUP           BY
                       tax_type.overhead_type,
                       tcb.timecard_header_id,
                       tcb.fee_type_id,
                       tcb.tax_type_id,
                       tcb.wc_code_id,
                       tcb.fr_fringe_line_id,
                       tcb.deduction_type_id,
                       tcb.schedule_occupation_id,
                       tcb.work_date,
                       tcb.work_state,
                       tcb.line_type,
                       isnull(tcb.is_flat, 0),
                       tcb.[description],
                       tcb.country,
                       tcb.[state],
                       tcb.calc_by) tcb
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tcb.timecard_header_id = tch.timecard_header_id
                                                       AND tch.is_deleted = 0
                                                       AND tcb.line_type IN('F', 'R')
          INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                            AND pb.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                               AND inv.is_deleted = 0
                                               AND inv.invoice_group_id = @P_Invoice_Group_Id
          INNER JOIN(SELECT          tcg.timecard_header_id,
                                     tcg.batch_id,
                                     tcg.project_employee_id,
                                     tcg.work_start_date,
                                     tcg.schedule_occupation_id,
                                     loc.loc_state AS work_state,
                                     isnull(tcga.tk1_val, tcg.tk1_val) AS tk1_val,
                                     isnull(tcga.tk2_val, tcg.tk2_val) AS tk2_val,
                                     isnull(tcga.tk3_val, tcg.tk3_val) AS tk3_val,
                                     isnull(tcga.tk4_val, tcg.tk4_val) AS tk4_val,
                                     isnull(tcga.tk5_val, tcg.tk5_val) AS tk5_val,
                                     isnull(tcga.tk6_val, tcg.tk6_val) AS tk6_val,
                                     isnull(tcga.tk7_val, tcg.tk7_val) AS tk7_val,
                                     isnull(tcga.tk8_val, tcg.tk8_val) AS tk8_val,
                                     isnull(tcga.tk9_val, tcg.tk9_val) AS tk9_val,
                                     isnull(tcga.tk10_val, tcg.tk10_val) AS tk10_val,
                                     COALESCE(tcg.client_prod_job_num_id, pb.client_prod_job_num_id, proj.client_prod_job_num_id, 0) AS client_prod_job_num_id,
                                     ROUND(SUM(isnull(tcga.split_gross, tcg.pay_amount)), 2) AS pay_amount,
                                     MAX(tot.tot_taxable) AS tot_taxable,
                                     ROUND(SUM(isnull(tcga.split_gross, tcg.pay_amount)) / MAX(tot.tot_taxable), 8) AS [percent],
                                     MAX(tcg.client_id) AS idclient,
									 b1.Eor_Id
                     FROM            #tmp_gross_lines tcg
                     INNER JOIN      #tmp_work_billing1 b1 ON tcg.timecard_header_id = b1.timecard_header_id
                                                              AND tcg.is_deleted = 0
                     LEFT OUTER JOIN Capspay.Tc_Timecard_Gross_Alloc tcga ON tcga.timecard_gross_id = tcg.timecard_gross_id
                                                                             AND tcga.is_deleted = 0
                     INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tcg.batch_id
                     INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                     INNER JOIN      Capspay.Su_Location loc ON tcg.location_id = loc.location_id
                     INNER JOIN      (SELECT     tcg.timecard_header_id,
                                                 SUM(pay_amount) AS tot_taxable
                                      FROM       #tmp_gross_lines tcg
                                      INNER JOIN #tmp_work_billing2_1 b2 ON tcg.timecard_header_id = b2.timecard_header_id
                                                                            AND tcg.is_deleted = 0
                                      WHERE      tcg.is_deleted = 0
                                                 AND tcg.is_feesable = 1
                                      GROUP      BY
                                       tcg.timecard_header_id) tot ON tot.timecard_header_id = tcg.timecard_header_id
                     WHERE           tcg.is_feesable = 1
                                     AND tcg.is_deleted = 0
                     GROUP           BY
                      tcg.timecard_header_id,
                      tcg.batch_id,
                      tcg.project_employee_id,
                      tcg.work_start_date,
                      tcg.schedule_occupation_id,
                      loc.loc_state,
                      COALESCE(tcg.client_prod_job_num_id, pb.client_prod_job_num_id, proj.client_prod_job_num_id, 0),
                      isnull(tcga.tk1_val, tcg.tk1_val),
                      isnull(tcga.tk2_val, tcg.tk2_val),
                      isnull(tcga.tk3_val, tcg.tk3_val),
                      isnull(tcga.tk4_val, tcg.tk4_val),
                      isnull(tcga.tk5_val, tcg.tk5_val),
                      isnull(tcga.tk6_val, tcg.tk6_val),
                      isnull(tcga.tk7_val, tcg.tk7_val),
                      isnull(tcga.tk8_val, tcg.tk8_val),
                      isnull(tcga.tk9_val, tcg.tk9_val),
                      isnull(tcga.tk10_val, tcg.tk10_val),
					  b1.Eor_Id) rate ON tch.timecard_header_id = rate.timecard_header_id
                                                                   AND isnull(tcb.schedule_occupation_id, rate.schedule_occupation_id) = rate.schedule_occupation_id
                                                                   AND (isnull(tcb.work_state, '') = ''
                                                                         OR tcb.work_state = tcb.state
                                                                         OR tcb.work_state = rate.work_state)

          --insert new billing rows for Postage Fees, just taking the first TK value for the timecard
          INSERT INTO #tmp_timecard_billing
                      (timecard_header_id,
                       fee_type_id,
                       tax_type_id,
                       wc_code_id,
                       fr_fringe_line_id,
                       deduction_type_id,
                       schedule_occupation_id,
                       work_date,
                       work_state,
                       line_type,
                       is_flat,
                       calc_by,
                       taxable_amount,
                       amount_billed_on,
                       amount,
                       [description],
                       country,
                       [state],
                       tk1_val_fringe,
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
                       tk_work_state,
                       client_prod_job_num_id,
                       is_deleted,
                       update_count,
                       created_on,
                       updated_on,
                       updated_by,
					   eor_Id)
          SELECT     tcb.timecard_header_id,
                     tcb.fee_type_id,
                     tcb.tax_type_id,
                     tcb.wc_code_id,
                     tcb.fr_fringe_line_id,
                     tcb.deduction_type_id,
                     tcb.schedule_occupation_id,
                     tcb.work_date,
                     tcb.work_state,
                     tcb.line_type,
                     tcb.is_flat,
                     tcb.calc_by,
                     isnull(taxable_amount, 0.00) AS taxable,
                     ROUND(amount_billed_on, 2) AS billed_on,
                     ROUND(amount, 2) AS amount,
                     tcb.description,
                     tcb.country,
                     tcb.state,
                     isnull(rate.tk1_val, '') AS tk1_val_fringe,
                     isnull(rate.tk1_val, '') AS tk1_val,
                     isnull(rate.tk2_val, '') AS tk2_val,
                     isnull(rate.tk3_val, '') AS tk3_val,
                     isnull(rate.tk4_val, '') AS tk4_val,
                     isnull(rate.tk5_val, '') AS tk5_val,
                     isnull(rate.tk6_val, '') AS tk6_val,
                     isnull(rate.tk7_val, '') AS tk7_val,
                     isnull(rate.tk8_val, '') AS tk8_val,
                     isnull(rate.tk9_val, '') AS tk9_val,
                     isnull(rate.tk10_val, '') AS tk10_val,
                     tcb.work_state AS tk_work_state,
                     CASE
                       WHEN rate.client_prod_job_num_id = 0 THEN
                         NULL
                       ELSE
                         rate.client_prod_job_num_id
                     END AS client_prod_job_num_id,
                     0 AS Deleted,
                     0 AS update_count,
                     tcb.create_datetime,
                     GETDATE() AS update_datetime,
                     @P_User_Id AS update_user,
					 rate.eor_Id
          FROM       (SELECT          tax_type.overhead_type AS overhead_type,
                                      tcb.timecard_header_id,
                                      tcb.fee_type_id,
                                      tcb.tax_type_id,
                                      tcb.wc_code_id,
                                      tcb.fr_fringe_line_id,
                                      tcb.deduction_type_id,
                                      tcb.schedule_occupation_id,
                                      MAX(tcb.work_date) AS work_date,
                                      tcb.work_state,
                                      tcb.line_type,
                                      isnull(tcb.is_flat, 0) AS is_flat,
                                      tcb.description,
                                      tcb.country,
                                      tcb.state,
                                      tcb.calc_by,
                                      GETDATE() AS create_datetime,
                                      SUM(tcb.amount_billed_on) AS amount_billed_on,
                                      SUM(tcb.taxable_amount) AS taxable_amount,
                                      SUM(tcb.amount) AS amount
                      FROM            Capspay.Vw_Timecard_Billing tcb
                      INNER JOIN      #tmp_timecard_billing_tax_id_1 zz3 ON tcb.timecard_billing_id = zz3.timecard_billing_id
                                                                            AND tcb.line_type IN('F', 'R')
                                                                            AND tcb.is_deleted = 3
                      INNER JOIN      Capspay.Tc_Timecard_Header tch ON tcb.timecard_header_id = tch.timecard_header_id
                                                                        AND tch.is_deleted = 0
                      INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                             AND pb.is_deleted = 0
                      INNER JOIN      Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                                AND inv.is_deleted = 0
                                                                AND inv.invoice_group_id = @P_Invoice_Group_Id
                      INNER JOIN      Capspay.Cf_Fee_Type ft ON ft.fee_type_id = tcb.fee_type_id
                                                                AND ft.description LIKE '%POSTAGE%'
                      LEFT OUTER JOIN Capspay.Pr_Tax_Type tax_type ON tcb.tax_type_id = tax_type.tax_type_id
                                                                      AND tcb.line_type = 'T'
                      WHERE           isnull(tcb.work_date, '') > ''
                      GROUP           BY
                       tcb.timecard_header_id,
                       tcb.fee_type_id,
                       tcb.tax_type_id,
                       tcb.wc_code_id,
                       tcb.fr_fringe_line_id,
                       tcb.deduction_type_id,
                       tcb.schedule_occupation_id,
                       tcb.work_state,
                       tcb.line_type,
                       isnull(tcb.is_flat, 0),
                       tcb.description,
                       tcb.country,
                       tcb.state,
                       tcb.calc_by,
                       tax_type.overhead_type) tcb
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tcb.timecard_header_id = tch.timecard_header_id
                                                       AND tch.is_deleted = 0
                                                       AND tcb.line_type IN('F', 'R')
          INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                            AND pb.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                               AND inv.is_deleted = 0
                                               AND inv.invoice_group_id = @P_Invoice_Group_Id
          INNER JOIN(SELECT          DISTINCT
                                     tcg.timecard_header_id,
                                     isnull(tcga.tk1_val, tcg.tk1_val) AS tk1_val,
                                     isnull(tcga.tk2_val, tcg.tk2_val) AS tk2_val,
                                     isnull(tcga.tk3_val, tcg.tk3_val) AS tk3_val,
                                     isnull(tcga.tk4_val, tcg.tk4_val) AS tk4_val,
                                     isnull(tcga.tk5_val, tcg.tk5_val) AS tk5_val,
                                     isnull(tcga.tk6_val, tcg.tk6_val) AS tk6_val,
                                     isnull(tcga.tk7_val, tcg.tk7_val) AS tk7_val,
                                     isnull(tcga.tk8_val, tcg.tk8_val) AS tk8_val,
                                     isnull(tcga.tk9_val, tcg.tk9_val) AS tk9_val,
                                     isnull(tcga.tk10_val, tcg.tk10_val) AS tk10_val,
                                     isnull(tcg.client_prod_job_num_id, 0) AS client_prod_job_num_id,
                                     tcg.schedule_occupation_id,
									 b1.Eor_Id
                     FROM            #tmp_gross_lines tcg
                     INNER JOIN      #tmp_work_billing1 b1 ON tcg.timecard_header_id = b1.timecard_header_id
                                                              AND tcg.is_deleted = 0
                     LEFT OUTER JOIN Capspay.Tc_Timecard_Gross_Alloc tcga ON tcga.timecard_gross_id = tcg.timecard_gross_id
                                                                             AND tcga.is_deleted = 0
                     INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tcg.batch_id
                     INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                     INNER JOIN      Capspay.Su_Location loc ON tcg.location_id = loc.location_id
                     WHERE           tcg.is_feesable = 1
                                     AND tcg.is_deleted = 0
                    --GROUP  BY
                    -- tcg.timecard_header_id
                    ) rate ON tch.timecard_header_id = rate.timecard_header_id
                              AND isnull(rate.schedule_occupation_id, 0) = isnull(tcb.schedule_occupation_id, 0)

				UPDATE tcb
				SET tcb.calc_by='H'
				FROM #tmp_timecard_billing tcb
				JOIN CapsPay.Pr_Tax_Non_Symmetry nonsymm
				ON nonsymm.Tax_Type_Id = tcb.tax_type_id
				AND nonsymm.Eor_Id = tcb.eor_Id
				AND nonsymm.Is_Deleted=0 AND nonsymm.Is_Active=1
				AND nonsymm.Calc_By='H' AND tcb.calc_by IS NULL
				AND tcb.line_type = 'T'

          INSERT INTO Capspay.Tc_Timecard_Billing_Tax
                      (timecard_header_id,
                       tax_type_id,
                       schedule_occupation_id,
                       work_date,
                       work_state,
                       is_flat,
                       amount_billed_on,
                       taxable_amount,
                       tax_rate,
                       calc_by,
                       amount,
                       description,
                       country,
                       state,
                       client_prod_job_num_id,
                       tk1_val_fringe,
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
                       tk_work_state,
                       tax_type,
                       is_deleted,
                       update_count,
                       created_on,
                       updated_on,
                       updated_by)
          SELECT     t1.timecard_header_id,
                     t1.tax_type_id,
                     t1.schedule_occupation_id,
                     t1.work_date,
                     t1.work_state,
                     t1.is_flat,
                     t1.amount_billed_on,
                     t1.taxable_amount,
                     t1.tax_rate,
                     t1.calc_by,
                     t1.amount,
                     t1.description,
                     t1.country,
                     t1.state,
                     t1.client_prod_job_num_id,
                     t1.tk1_val_fringe,
                     t1.tk1_val,
                     t1.tk2_val,
                     t1.tk3_val,
                     t1.tk4_val,
                     t1.tk5_val,
                     t1.tk6_val,
                     t1.tk7_val,
                     t1.tk8_val,
                     t1.tk9_val,
                     t1.tk10_val,
                     RIGHT(isnull(t1.tk_work_state, ''), 2) AS tk_work_state,
                     pt.tax_type,
                     t1.is_deleted,
                     t1.update_count,
                     t1.created_on,
                     t1.updated_on,
                     t1.updated_by
          FROM       #tmp_timecard_billing t1
          INNER JOIN Capspay.Pr_Tax_Type pt ON pt.tax_type_id = t1.tax_type_id
          WHERE      line_type = 'T'

          INSERT INTO Capspay.Tc_Timecard_Billing_Fee
                      (timecard_header_id,
                       fee_type_id,
                       wc_code_id,
                       fr_fringe_line_id,
                       schedule_occupation_id,
                       line_type,
                       work_date,
                       work_state,
                       is_flat,
                       amount_billed_on,
                       taxable_amount,
                       tax_rate,
                       calc_by,
                       amount,
                       description,
                       country,
                       state,
                       client_prod_job_num_id,
                       tk1_val_fringe,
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
                       tk_work_state,
                       is_deleted,
                       update_count,
                       created_on,
                       updated_on,
                       updated_by)
          SELECT timecard_header_id,
                 fee_type_id,
                 wc_code_id,
                 fr_fringe_line_id,
                 schedule_occupation_id,
                 line_type,
                 work_date,
                 work_state,
                 is_flat,
                 amount_billed_on,
                 taxable_amount,
                 tax_rate,
                 calc_by,
                 amount,
                 description,
                 country,
                 state,
                 client_prod_job_num_id,
                 tk1_val_fringe,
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
                 RIGHT(isnull(tk_work_state, ''), 2) AS tk_work_state,
                 is_deleted,
                 update_count,
                 created_on,
                 updated_on,
                 updated_by
          FROM   #tmp_timecard_billing
          WHERE  line_type IN ('F', 'R')

          --round up split billing rows to match original totals
          IF OBJECT_ID('tempdb..#tmp_timecard_billing_diffs_1') IS NOT NULL
            DROP TABLE #tmp_timecard_billing_diffs_1

          SELECT MAX(bill.timecard_billing_id) AS timecard_billing_id,
                 bill.timecard_header_id,
                 bill.line_type,
                 isnull(bill.work_state, '') AS work_state,
                 bill.description,
                 SUM(bill.taxable_amount) AS new_taxable,
                 SUM(bill.amount_billed_on) AS new_billed_on,
                 SUM(amount) AS new_amount
          INTO   #tmp_new
          FROM   (SELECT          tcbd.timecard_billing_deduction_id AS timecard_billing_id,
                                  tcbd.timecard_header_id,
                                  'D' AS line_type,
                                  isnull(tcbd.work_state, '') AS work_state,
                                  tcbd.description,
                                  tcbd.taxable_amount AS taxable_amount,
                                  tcbd.amount_billed_on AS amount_billed_on,
                                  amount AS amount
                  FROM            Capspay.Tc_Timecard_Billing_Deduction tcbd
                  INNER JOIN      #tmp_work_billing1 b1 ON tcbd.timecard_header_id = b1.timecard_header_id
                                                           AND tcbd.is_deleted = 0
                  INNER JOIN      Capspay.Tc_Timecard_Header tch ON tcbd.timecard_header_id = tch.timecard_header_id
                                                                    AND tch.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                                AND tcha.is_deleted = 0
                  WHERE           tcbd.is_deleted = 0
                                  AND isnull(tcha.is_negative_adjustment, 0) = 0
                  UNION ALL
                  SELECT          tcbd.timecard_billing_fee_id AS timecard_billing_id,
                                  tcbd.timecard_header_id,
                                  tcbd.line_type,
                                  isnull(tcbd.work_state, '') AS work_state,
                                  tcbd.description,
                                  tcbd.taxable_amount,
                                  tcbd.amount_billed_on,
                                  amount
                  FROM            Capspay.Tc_Timecard_Billing_Fee tcbd
                  INNER JOIN      #tmp_work_billing1 b1 ON tcbd.timecard_header_id = b1.timecard_header_id
                                                           AND tcbd.is_deleted = 0
                  INNER JOIN      Capspay.Tc_Timecard_Header tch ON tcbd.timecard_header_id = tch.timecard_header_id
                                                                    AND tch.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                                AND tcha.is_deleted = 0
                  WHERE           tcbd.is_deleted = 0
                                  AND isnull(tcha.is_negative_adjustment, 0) = 0
                  UNION ALL
                  SELECT          tcbd.timecard_billing_tax_id AS timecard_billing_id,
                                  tcbd.timecard_header_id,
                                  'T' AS line_type,
                                  isnull(tcbd.work_state, '') AS work_state,
                                  tcbd.description,
                                  tcbd.taxable_amount,
                                  tcbd.amount_billed_on,
                                  amount
                  FROM            Capspay.Tc_Timecard_Billing_Tax tcbd
                  INNER JOIN      #tmp_work_billing1 b1 ON tcbd.timecard_header_id = b1.timecard_header_id
                                                           AND tcbd.is_deleted = 0
                  INNER JOIN      Capspay.Tc_Timecard_Header tch ON tcbd.timecard_header_id = tch.timecard_header_id
                                                                    AND tch.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                                AND tcha.is_deleted = 0
                  WHERE           tcbd.is_deleted = 0
                                  AND isnull(tcha.is_negative_adjustment, 0) = 0
                  UNION ALL
                  SELECT          tcbd.timecard_billing_workers_comp_id AS timecard_billing_id,
                                  tcbd.timecard_header_id,
                                  'W' AS line_type,
                                  isnull(tcbd.work_state, '') AS work_state,
                                  tcbd.description,
                                  tcbd.taxable_amount,
                                  tcbd.amount_billed_on,
                                  amount
                  FROM            Capspay.Tc_Timecard_Billing_Workers_Comp tcbd
                  INNER JOIN      #tmp_work_billing1 b1 ON tcbd.timecard_header_id = b1.timecard_header_id
                                                           AND tcbd.is_deleted = 0
                  INNER JOIN      Capspay.Tc_Timecard_Header tch ON tcbd.timecard_header_id = tch.timecard_header_id
                                                                    AND tch.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                                AND tcha.is_deleted = 0
                  WHERE           tcbd.is_deleted = 0
                                  AND isnull(tcha.is_negative_adjustment, 0) = 0) AS bill
          GROUP  BY
            bill.timecard_header_id,
            bill.line_type,
            bill.work_state,
            bill.description

          --#tmp_old
          SELECT bill.timecard_header_id,
                 bill.line_type,
                 isnull(bill.work_state, '') AS work_state,
                 bill.description,
                 SUM(bill.taxable_amount) AS old_taxable,
                 SUM(bill.amount_billed_on) AS old_billed_on,
                 SUM(bill.amount) AS old_amount
          INTO   #tmp_old
          FROM   (SELECT     tcbd.timecard_billing_deduction_id AS timecard_billing_id,
                             tcbd.timecard_header_id,
                             'D' AS line_type,
                             isnull(tcbd.work_state, '') AS work_state,
                             tcbd.description,
                             tcbd.taxable_amount,
                             tcbd.amount_billed_on,
                             amount
                  FROM       Capspay.Tc_Timecard_Billing_Deduction tcbd
                  INNER JOIN #tmp_timecard_billing_tax_id_1 zz3 ON tcbd.timecard_billing_deduction_id = zz3.timecard_billing_id
                  INNER JOIN Capspay.Tc_Timecard_Header tch ON tcbd.timecard_header_id = tch.timecard_header_id
                                                               AND tch.is_deleted = 0
                  INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                    AND pb.is_deleted = 0
                  INNER JOIN Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                       AND inv.is_deleted = 0
                                                       AND inv.invoice_group_id = @P_Invoice_Group_Id
                  WHERE      tcbd.is_deleted = 3
                             AND zz3.line_type = 'D'
                  UNION ALL
                  SELECT     tcbd.timecard_billing_fee_id AS timecard_billing_id,
                             tcbd.timecard_header_id,
                             tcbd.line_type,
                             isnull(tcbd.work_state, '') AS work_state,
                             tcbd.description,
                             tcbd.taxable_amount,
                             tcbd.amount_billed_on,
                             amount
                  FROM       Capspay.Tc_Timecard_Billing_Fee tcbd
                  INNER JOIN #tmp_timecard_billing_tax_id_1 zz3 ON tcbd.timecard_billing_fee_id = zz3.timecard_billing_id
                                                                   AND zz3.line_type = tcbd.line_type
                  INNER JOIN Capspay.Tc_Timecard_Header tch ON tcbd.timecard_header_id = tch.timecard_header_id
                                                               AND tch.is_deleted = 0
                  INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                    AND pb.is_deleted = 0
                  INNER JOIN Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                       AND inv.is_deleted = 0
                                                       AND inv.invoice_group_id = @P_Invoice_Group_Id
                  WHERE      tcbd.is_deleted = 3
                  UNION ALL
                  SELECT     tcbd.timecard_billing_tax_id AS timecard_billing_id,
                             tcbd.timecard_header_id,
                             'T' AS line_type,
                             isnull(tcbd.work_state, '') AS work_state,
                             tcbd.description,
                             tcbd.taxable_amount,
                             tcbd.amount_billed_on,
                             amount
                  FROM       Capspay.Tc_Timecard_Billing_Tax tcbd
                  INNER JOIN #tmp_timecard_billing_tax_id_1 zz3 ON tcbd.timecard_billing_tax_id = zz3.timecard_billing_id
                  INNER JOIN Capspay.Tc_Timecard_Header tch ON tcbd.timecard_header_id = tch.timecard_header_id
                                                               AND tch.is_deleted = 0
                  INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                    AND pb.is_deleted = 0
                  INNER JOIN Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                       AND inv.is_deleted = 0
                                                       AND inv.invoice_group_id = @P_Invoice_Group_Id
                  WHERE      tcbd.is_deleted = 3
                             AND zz3.line_type = 'T'
                  UNION ALL
                  SELECT     tcbd.timecard_billing_workers_comp_id AS timecard_billing_id,
                             tcbd.timecard_header_id,
                             'W' AS line_type,
                             isnull(tcbd.work_state, '') AS work_state,
                             tcbd.description,
                             tcbd.taxable_amount,
                             tcbd.amount_billed_on,
                             amount
                  FROM       Capspay.Tc_Timecard_Billing_Workers_Comp tcbd
                  INNER JOIN #tmp_timecard_billing_tax_id_1 zz3 ON tcbd.timecard_billing_workers_comp_id = zz3.timecard_billing_id
                  INNER JOIN Capspay.Tc_Timecard_Header tch ON tcbd.timecard_header_id = tch.timecard_header_id
                                                               AND tch.is_deleted = 0
                  INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                    AND pb.is_deleted = 0
                  INNER JOIN Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                       AND inv.is_deleted = 0
                                                       AND inv.invoice_group_id = @P_Invoice_Group_Id
                  WHERE      tcbd.is_deleted = 3
                             AND zz3.line_type = 'W') AS bill
          GROUP  BY
            bill.timecard_header_id,
            bill.line_type,
            bill.work_state,
            bill.description

          -- INSERT INTO #tmp_timecard_billing_diffs
          SELECT     n.timecard_billing_id,
                     n.line_type,
                     n.work_state,
                     n.description,
                     n.new_amount,
                     o.old_amount,
                     ROUND(o.old_amount - n.new_amount, 2) AS diff,
                     n.new_taxable,
                     o.old_taxable,
                     ROUND(o.old_taxable - n.new_taxable, 2) AS taxable_diff,
                     n.new_billed_on,
                     o.old_billed_on,
                     ROUND(o.old_billed_on - n.new_billed_on, 2) AS billed_diff
          INTO       #tmp_timecard_billing_diffs_1
          FROM       #tmp_new n
          INNER JOIN #tmp_old o ON n.timecard_header_id = o.timecard_header_id
                                   AND n.line_type = o.line_type
                                   AND n.work_state = o.work_state
                                   AND n.description = o.description
          WHERE      ROUND(o.old_amount - n.new_amount, 2) != 0
                      OR ROUND(o.old_taxable - n.new_taxable, 2) != 0
                      OR ROUND(o.old_billed_on - n.new_billed_on, 2) != 0

          CREATE INDEX Swi_zz_timecard_billing_diffs2
            ON #tmp_timecard_billing_diffs_1(timecard_billing_id)

          UPDATE Capspay.Tc_Timecard_Billing_Fee
          SET    amount = tcb.amount + difs.diff,
                 taxable_amount = tcb.taxable_amount + taxable_diff,
                 amount_billed_on = tcb.amount_billed_on + billed_diff
          FROM   Capspay.Tc_Timecard_Billing_Fee tcb,
                 #tmp_timecard_billing_diffs_1 difs
          WHERE  tcb.timecard_billing_fee_id = difs.timecard_billing_id
                 AND difs.line_type IN ('F', 'R')

          UPDATE Capspay.Tc_Timecard_Billing_Tax
          SET    amount = tcb.amount + difs.diff,
                 taxable_amount = tcb.taxable_amount + taxable_diff,
                 amount_billed_on = tcb.amount_billed_on + billed_diff
          FROM   Capspay.Tc_Timecard_Billing_Tax tcb,
                 #tmp_timecard_billing_diffs_1 difs
          WHERE  tcb.timecard_billing_tax_id = difs.timecard_billing_id
                 AND difs.line_type = 'T'

          UPDATE Capspay.Tc_Timecard_Billing_Workers_Comp
          SET    amount = tcb.amount + difs.diff,
                 taxable_amount = tcb.taxable_amount + taxable_diff,
                 amount_billed_on = tcb.amount_billed_on + billed_diff
          FROM   Capspay.Tc_Timecard_Billing_Workers_Comp tcb,
                 #tmp_timecard_billing_diffs_1 difs
          WHERE  tcb.timecard_billing_workers_comp_id = difs.timecard_billing_id
                 AND difs.line_type = 'W'

          UPDATE Capspay.Tc_Timecard_Billing_Deduction
          SET    amount = tcb.amount + difs.diff,
                 taxable_amount = tcb.taxable_amount + taxable_diff,
                 amount_billed_on = tcb.amount_billed_on + billed_diff
          FROM   Capspay.Tc_Timecard_Billing_Deduction tcb,
                 #tmp_timecard_billing_diffs_1 difs
          WHERE  tcb.timecard_billing_deduction_id = difs.timecard_billing_id
                 AND difs.line_type = 'D'

          -- check for null-cpjn rows, only if client uses cpjn.   
          SET @V_Cpjn_Count = 0

          SELECT     @V_Cpjn_Count = COUNT(*)
          FROM       Capspay.Cl_Client_Prod_Job_Num ccpj
          INNER JOIN #tmp_work_billing1 zz ON ccpj.client_id = zz.client_id
                                              AND ccpj.is_deleted = 0

          IF @V_Cpjn_Count > 0
            BEGIN
                IF OBJECT_ID('tempdb..#tmp_timecard_billing_cpjn') IS NOT NULL
                  DROP TABLE #tmp_timecard_billing_cpjn

                CREATE TABLE #tmp_timecard_billing_cpjn
                  (
                     timecard_header_id         BIGINT NOT NULL,
                     work_start_date            DATE DEFAULT NULL,
                     client_prod_job_num_id     BIGINT DEFAULT NULL,
                     client_prod_job_num_id_tcg BIGINT DEFAULT NULL,
                     tk1_val                    VARCHAR(20),
                     PRIMARY KEY(timecard_header_id, work_start_date)
                  )

                INSERT INTO #tmp_timecard_billing_cpjn
                            (timecard_header_id,
                             work_start_date,
                             client_prod_job_num_id,
                             client_prod_job_num_id_tcg,
                             tk1_val)
                SELECT     DISTINCT
                           zz.timecard_header_id,
                           tcg.work_start_date,
                           MAX(COALESCE(pb.client_prod_job_num_id, proj.client_prod_job_num_id)) AS client_prod_job_num_id,
                           MAX(tcg.client_prod_job_num_id) AS client_prod_job_num_id_tcg,
                           MAX(isnull(tcg.tk1_val, '')) AS tk1_val
                FROM       #tmp_work_billing1 zz
                INNER JOIN Capspay.Pa_Batch pb ON zz.batch_id = pb.batch_id
                INNER JOIN Capspay.Cl_Project proj ON zz.project_id = proj.project_id
                INNER JOIN Capspay.Cl_Client cl ON zz.client_id = cl.client_id
                INNER JOIN #tmp_gross_lines tcg ON zz.timecard_header_id = tcg.timecard_header_id
                WHERE      (COALESCE(tcg.client_prod_job_num_id, pb.client_prod_job_num_id, proj.client_prod_job_num_id, 0) > 0
                             OR isnull(tcg.tk1_val, '') > '')
                GROUP      BY
                  zz.timecard_header_id,
                  tcg.work_start_date

                UPDATE tcb
                SET    client_prod_job_num_id = CASE
                                                  WHEN tcb.work_date IS NULL THEN
                                                    zz.client_prod_job_num_id
                                                  WHEN zz.client_prod_job_num_id_tcg > 0 THEN
                                                    zz.client_prod_job_num_id_tcg
                                                  WHEN zz.client_prod_job_num_id > 0 THEN
                                                    zz.client_prod_job_num_id
                                                  ELSE
                                                    NULL
                                                END
                FROM   #tmp_timecard_billing_cpjn zz
                       INNER JOIN Capspay.Tc_Timecard_Billing_Deduction tcb ON tcb.timecard_header_id = zz.timecard_header_id
                                                                               AND (tcb.work_date = zz.work_start_date
                                                                                     OR tcb.work_date IS NULL)
                WHERE  tcb.is_deleted = 0
                       AND @P_Is_Recalc_Billing = 0
                       AND isnull(tcb.client_prod_job_num_id, 0) = 0
                       AND ((zz.client_prod_job_num_id_tcg > 0)
                             OR (zz.client_prod_job_num_id > 0))

                UPDATE tcb
                SET    client_prod_job_num_id = CASE
                                                  WHEN tcb.work_date IS NULL THEN
                                                    zz.client_prod_job_num_id
                                                  WHEN zz.client_prod_job_num_id_tcg > 0 THEN
                                                    zz.client_prod_job_num_id_tcg
                                                  WHEN zz.client_prod_job_num_id > 0 THEN
                                                    zz.client_prod_job_num_id
                                                  ELSE
                                                    NULL
                                                END
                FROM   #tmp_timecard_billing_cpjn zz
                       INNER JOIN Capspay.Tc_Timecard_Billing_Fee tcb ON tcb.timecard_header_id = zz.timecard_header_id
                                                                         AND (tcb.work_date = zz.work_start_date
                                                                               OR tcb.work_date IS NULL)
                WHERE  tcb.is_deleted = 0
                       AND @P_Is_Recalc_Billing = 0
                       AND isnull(tcb.client_prod_job_num_id, 0) = 0
                       AND ((zz.client_prod_job_num_id_tcg > 0)
                             OR (zz.client_prod_job_num_id > 0))

                UPDATE tcb
                SET    client_prod_job_num_id = CASE
                                                  WHEN tcb.work_date IS NULL THEN
                                                    zz.client_prod_job_num_id
                                                  WHEN zz.client_prod_job_num_id_tcg > 0 THEN
                                                    zz.client_prod_job_num_id_tcg
                                                  WHEN zz.client_prod_job_num_id > 0 THEN
                                                    zz.client_prod_job_num_id
                                                  ELSE
                                                    NULL
                                                END
                FROM   #tmp_timecard_billing_cpjn zz
                       INNER JOIN Capspay.Tc_Timecard_Billing_Tax tcb ON tcb.timecard_header_id = zz.timecard_header_id
                                                                         AND (tcb.work_date = zz.work_start_date
                                                                               OR tcb.work_date IS NULL)
                WHERE  tcb.is_deleted = 0
                       AND @P_Is_Recalc_Billing = 0
                       AND isnull(tcb.client_prod_job_num_id, 0) = 0
                       AND ((zz.client_prod_job_num_id_tcg > 0)
                             OR (zz.client_prod_job_num_id > 0))

                UPDATE tcb
                SET    client_prod_job_num_id = CASE
                                                  WHEN tcb.work_date IS NULL THEN
                                                    zz.client_prod_job_num_id
                                                  WHEN zz.client_prod_job_num_id_tcg > 0 THEN
                                                    zz.client_prod_job_num_id_tcg
                                                  WHEN zz.client_prod_job_num_id > 0 THEN
                                                    zz.client_prod_job_num_id
                                                  ELSE
                                                    NULL
                                                END
                FROM   #tmp_timecard_billing_cpjn zz
                       INNER JOIN Capspay.Tc_Timecard_Billing_Workers_Comp tcb ON tcb.timecard_header_id = zz.timecard_header_id
                                                                                  AND (tcb.work_date = zz.work_start_date
                                                                                        OR tcb.work_date IS NULL)
                WHERE  tcb.is_deleted = 0
                       AND @P_Is_Recalc_Billing = 0
                       AND isnull(tcb.client_prod_job_num_id, 0) = 0
                       AND ((zz.client_prod_job_num_id_tcg > 0)
                             OR (zz.client_prod_job_num_id > 0))

                UPDATE tcb
                SET    tk1_val = zz.tk1_val
                FROM   #tmp_timecard_billing_cpjn zz
                       INNER JOIN Capspay.Tc_Timecard_Billing_Deduction tcb ON tcb.timecard_header_id = zz.timecard_header_id
                                                                               AND (tcb.work_date = zz.work_start_date
                                                                                     OR tcb.work_date IS NULL)
                WHERE  tcb.is_deleted = 0
                       AND @P_Is_Recalc_Billing = 0
                       AND isnull(tcb.tk1_val, '') = ''
                       AND isnull(zz.tk1_val, '') > ''

                UPDATE tcb
                SET    tk1_val = zz.tk1_val
                FROM   #tmp_timecard_billing_cpjn zz
                       INNER JOIN Capspay.Tc_Timecard_Billing_Fee tcb ON tcb.timecard_header_id = zz.timecard_header_id
                                                                         AND (tcb.work_date = zz.work_start_date
                                                                               OR tcb.work_date IS NULL)
                WHERE  tcb.is_deleted = 0
                       AND @P_Is_Recalc_Billing = 0
                       AND isnull(tcb.tk1_val, '') = ''
                       AND isnull(zz.tk1_val, '') > ''

                UPDATE tcb
                SET    tk1_val = zz.tk1_val
                FROM   #tmp_timecard_billing_cpjn zz
                       INNER JOIN Capspay.Tc_Timecard_Billing_Tax tcb ON tcb.timecard_header_id = zz.timecard_header_id
                                                                         AND (tcb.work_date = zz.work_start_date
                                                                               OR tcb.work_date IS NULL)
                WHERE  tcb.is_deleted = 0
                       AND @P_Is_Recalc_Billing = 0
                       AND isnull(tcb.tk1_val, '') = ''
                       AND isnull(zz.tk1_val, '') > ''

                UPDATE tcb
                SET    tk1_val = zz.tk1_val
                FROM   #tmp_timecard_billing_cpjn zz
                       INNER JOIN Capspay.Tc_Timecard_Billing_Workers_Comp tcb ON tcb.timecard_header_id = zz.timecard_header_id
                                                                                  AND (tcb.work_date = zz.work_start_date
                                                                                        OR tcb.work_date IS NULL)
                WHERE  tcb.is_deleted = 0
                       AND @P_Is_Recalc_Billing = 0
                       AND isnull(tcb.tk1_val, '') = ''
                       AND isnull(zz.tk1_val, '') > ''
            END

          ------ ------------ now do fringes ------------
          IF OBJECT_ID('tempdb..#tmp_fringe') IS NOT NULL
            DROP TABLE #tmp_fringe

          CREATE TABLE #tmp_fringe
            (
               fr_fringe_line_id      BIGINT NOT NULL,
               timecard_header_id     BIGINT NOT NULL,
               timecard_day_id        BIGINT NOT NULL,
               schedule_occupation_id BIGINT DEFAULT NULL,
               multiplier_code        VARCHAR(20) DEFAULT '' NOT NULL,
               fringe_rate            DECIMAL(13, 6) DEFAULT '0.000000' NOT NULL,
               calc_by                VARCHAR(5) DEFAULT NULL,
               fringe_quantity        DECIMAL(13, 4) NOT NULL,
               fringe_amount          DECIMAL(13, 2) NOT NULL,
               client_prod_job_num_id BIGINT DEFAULT NULL,
               tk1_val_fringe         VARCHAR(20) DEFAULT NULL,
               tk1_val                VARCHAR(20) DEFAULT NULL,
               tk2_val                VARCHAR(20) NOT NULL,
               tk3_val                VARCHAR(20) NOT NULL,
               tk4_val                VARCHAR(20) NOT NULL,
               tk5_val                VARCHAR(20) NOT NULL,
               tk6_val                VARCHAR(20) DEFAULT NULL,
               tk7_val                VARCHAR(20) DEFAULT NULL,
               tk8_val                VARCHAR(20) DEFAULT NULL,
               tk9_val                VARCHAR(20) DEFAULT NULL,
               tk10_val               VARCHAR(20) DEFAULT NULL,
               --episode_val            VARCHAR(15) DEFAULT '' NOT NULL,
               --payout_pending         SMALLINT DEFAULT '0',
               fringe_effective_date  DATE NULL,
               deleted                SMALLINT NOT NULL,
               update_count           INT NOT NULL,
               update_datetime        DATETIME NOT NULL,
               update_user            BIGINT NOT NULL,
			   Er_Match_Max_Percent DECIMAL(11,6)
            )

          CREATE INDEX Swi_zz_fringe
            ON #tmp_fringe(timecard_header_id, timecard_day_id, fr_fringe_line_id, schedule_occupation_id)

          -- 
          --delete saved original rows from prev run
          --
          UPDATE Capspay.Tc_Fringe
          SET    is_deleted = 1
          FROM   Capspay.Tc_Fringe tcf,
                 #tmp_work_billing1 b1
          WHERE  tcf.timecard_header_id = b1.timecard_header_id
                 AND tcf.is_deleted IN(3, 4)

          --
          --create a temp table of the timecards in the batch
          --
          IF OBJECT_ID('tempdb..#tmp_work_fringe1') IS NOT NULL
            DROP TABLE #tmp_work_fringe1

          SELECT     DISTINCT
                     tcb.timecard_header_id
          INTO       #tmp_work_fringe1
          FROM       Capspay.Tc_Fringe tcb
          INNER JOIN #tmp_work_billing1 zz ON tcb.timecard_header_id = zz.timecard_header_id
                                              AND tcb.is_deleted = 0

          CREATE INDEX Swi_zz_work_fringe1
            ON #tmp_work_fringe1 (timecard_header_id)

          IF OBJECT_ID('tempdb..#tmp_work_fringe2') IS NOT NULL
            DROP TABLE #tmp_work_fringe2

          SELECT *
          INTO   #tmp_work_fringe2
          FROM   #tmp_work_fringe1

          CREATE INDEX Swi_zz_work_fringe2
            ON #tmp_work_fringe2 (timecard_header_id)

          --save original billing rows for later
          UPDATE Capspay.Tc_Fringe
          SET    is_deleted = 3
          FROM   Capspay.Tc_Fringe tcb,
                 #tmp_work_fringe1 b1,
                 Capspay.Fr_Fringe_Line fl
          WHERE  tcb.timecard_header_id = b1.timecard_header_id
                 AND tcb.is_deleted = 0
                 AND tcb.fr_fringe_line_id = fl.fr_fringe_line_id
                 AND fl.is_bill_to_client = 1
                 AND @P_Is_Recalc_Billing = 0

          --insert new split fringe rows, by fringeable gross TKs
          INSERT INTO #tmp_fringe
                      (timecard_header_id,
                       fr_fringe_line_id,
                       timecard_day_id,
                       schedule_occupation_id,
                       multiplier_code,
                       calc_by,
                       fringe_rate,
                       fringe_effective_date,
                       fringe_quantity,
                       fringe_amount,
                       tk1_val_fringe,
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
                       client_prod_job_num_id,
                       --episode_val,
                       --payout_pending,
                       deleted,
                       update_count,
                       update_datetime,
                       update_user,
					   Er_Match_Max_Percent)
          SELECT     DISTINCT
                     tcb.timecard_header_id,
                     tcb.fr_fringe_line_id,
                     tcb.timecard_day_id,
                     isnull(tcb.schedule_occupation_id, rate.schedule_occupation_id) AS schedule_occupation_id,
                     tcb.multiplier_code,
                     tcb.calc_by,
                     tcb.fringe_rate,
                     fringe_effective_date,
                     ROUND(fringe_quantity * rate.[percent], 2) AS fringe_quantity,
                     ROUND(fringe_amount * rate.[percent], 2) AS fringe_amount,
                     isnull(rate.tk1_val, '') AS tk1_val_fringe,
                     isnull(rate.tk1_val, '') AS tk1_val,
                     isnull(rate.tk2_val, '') AS tk2_val,
                     isnull(rate.tk3_val, '') AS tk3_val,
                     isnull(rate.tk4_val, '') AS tk4_val,
                     isnull(rate.tk5_val, '') AS tk5_val,
                     isnull(rate.tk6_val, '') AS tk6_val,
                     isnull(rate.tk7_val, '') AS tk7_val,
                     isnull(rate.tk8_val, '') AS tk8_val,
                     isnull(rate.tk9_val, '') AS tk9_val,
                     isnull(rate.tk10_val, '') AS tk10_val,
                     CASE
                       WHEN rate.client_prod_job_num_id = 0 THEN
                         NULL
                       ELSE
                         rate.client_prod_job_num_id
                     END AS client_prod_job_num_id,
                     --tcb.episode_val,
                     --tcb.payout_pending,
                     0 AS Deleted,
                     0 AS update_count,
                     GETDATE() AS update_datetime,
                     @P_User_Id AS update_user,
					 tcb.Er_Match_Max_Percent
          FROM       Capspay.Tc_Fringe tcb
		  INNER JOIN Capspay.Tc_Timecard_Day tcd ON tcb.timecard_day_id = tcd.timecard_day_id
                                                    AND tcd.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tcb.timecard_header_id = tch.timecard_header_id
                                                       AND tch.is_deleted = 0
                                                       AND tcb.is_deleted = 3
          INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                            AND pb.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                               AND inv.is_deleted = 0
                                               AND inv.invoice_group_id = @P_Invoice_Group_Id
                                               AND @P_Is_Recalc_Billing = 0
          INNER JOIN(SELECT          tcg.batch_id,
                                     tcg.timecard_header_id,
                                     tcg.timecard_day_id,
                                     tcg.work_start_date,
                                     tcg.schedule_occupation_id,
                                     isnull(tcga.tk1_val, tcg.tk1_val) AS tk1_val,
                                     isnull(tcga.tk2_val, tcg.tk2_val) AS tk2_val,
                                     isnull(tcga.tk3_val, tcg.tk3_val) AS tk3_val,
                                     isnull(tcga.tk4_val, tcg.tk4_val) AS tk4_val,
                                     isnull(tcga.tk5_val, tcg.tk5_val) AS tk5_val,
                                     isnull(tcga.tk6_val, tcg.tk6_val) AS tk6_val,
                                     isnull(tcga.tk7_val, tcg.tk7_val) AS tk7_val,
                                     isnull(tcga.tk8_val, tcg.tk8_val) AS tk8_val,
                                     isnull(tcga.tk9_val, tcg.tk9_val) AS tk9_val,
                                     isnull(tcga.tk10_val, tcg.tk10_val) AS tk10_val,
                                     COALESCE(tcg.client_prod_job_num_id, pb.client_prod_job_num_id, proj.client_prod_job_num_id, 0) AS client_prod_job_num_id,
                                     ROUND(SUM(isnull(tcga.split_gross, tcg.pay_amount)), 2) AS pay_amount,
                                     MAX(tot.tot_taxable) AS tot_taxable,
                                     CASE
                                       WHEN MAX(tot.tot_taxable) = 0 THEN
                                         0
                                       ELSE
                                         ROUND(SUM(isnull(tcga.split_gross, tcg.pay_amount)) / MAX(tot.tot_taxable), 8)
                                     END AS [percent],
                                     MAX(tcg.client_id) AS idclient
                     FROM            #tmp_gross_lines tcg
                     INNER JOIN      #tmp_work_fringe1 zz ON tcg.timecard_header_id = zz.timecard_header_id
                     INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tcg.batch_id
                     INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                     LEFT OUTER JOIN Capspay.Tc_Timecard_Gross_Alloc tcga ON tcga.timecard_gross_id = tcg.timecard_gross_id
                                                                             AND tcga.is_deleted = 0
                     INNER JOIN      (SELECT     tcg.timecard_header_id,
                                                 tcg.timecard_day_id,
                                                 tcg.schedule_occupation_id,
                                                 SUM(pay_amount) AS tot_taxable --, tcg.work_start_date
                                      FROM       #tmp_gross_lines tcg
                                      INNER JOIN #tmp_work_fringe2 zz ON tcg.timecard_header_id = zz.timecard_header_id
                                      INNER JOIN Capspay.Pa_Batch pb ON tcg.batch_id = pb.batch_id
                                                                        AND pb.is_deleted = 0
                                      INNER JOIN Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                                           AND inv.is_deleted = 0
                                      WHERE      inv.invoice_group_id = @P_Invoice_Group_Id
                                                 AND tcg.is_deleted = 0
                                                 AND tcg.is_fringeable = 1
                                                 AND (LEFT(isnull(tcg.pay_type_code, ''), 3) != 'FR-'
                                                       OR isnull(tcg.pay_type_code, '') = 'FR-')
                                      GROUP      BY
                                       tcg.batch_id,
                                       tcg.timecard_header_id,
                                       tcg.timecard_day_id,
                                       tcg.schedule_occupation_id --, tcg.work_start_date
                                     ) tot ON tot.timecard_header_id = tcg.timecard_header_id
                                              AND tot.timecard_day_id = tcg.timecard_day_id
                                              AND tot.schedule_occupation_id = tcg.schedule_occupation_id
                     --and tot.work_start_date = tcg.work_start_date
                     WHERE           tcg.is_fringeable = 1
                                     AND (LEFT(isnull(tcg.pay_type_code, ''), 3) != 'FR-'
                                           OR isnull(tcg.pay_type_code, '') = 'FR-')
                                     AND tcg.is_deleted = 0
                     GROUP           BY
                      tcg.batch_id,
                      tcg.timecard_header_id,
                      tcg.timecard_day_id,
                      tcg.work_start_date,
                      tcg.schedule_occupation_id,
                      COALESCE(tcg.client_prod_job_num_id, pb.client_prod_job_num_id, proj.client_prod_job_num_id, 0),
                      isnull(tcga.tk1_val, tcg.tk1_val),
                      isnull(tcga.tk2_val, tcg.tk2_val),
                      isnull(tcga.tk3_val, tcg.tk3_val),
                      isnull(tcga.tk4_val, tcg.tk4_val),
                      isnull(tcga.tk5_val, tcg.tk5_val),
                      isnull(tcga.tk6_val, tcg.tk6_val),
                      isnull(tcga.tk7_val, tcg.tk7_val),
                      isnull(tcga.tk8_val, tcg.tk8_val),
                      isnull(tcga.tk9_val, tcg.tk9_val),
                      isnull(tcga.tk10_val, tcg.tk10_val)) rate ON tcb.timecard_header_id = rate.timecard_header_id
                                                                   AND tcb.timecard_day_id = rate.timecard_day_id
                                                                   --and tcd.g_date = rate.work_start_date
                                                                   AND isnull(tcb.schedule_occupation_id, rate.schedule_occupation_id) = rate.schedule_occupation_id
          ORDER      BY
            tcb.timecard_header_id,
            tcb.fr_fringe_line_id,
            tcb.timecard_day_id

          INSERT INTO Capspay.Tc_Fringe
                      (timecard_header_id,
                       fr_fringe_line_id,
                       timecard_day_id,
                       schedule_occupation_id,
                       multiplier_code,
                       calc_by,
                       fringe_rate,
                       fringe_effective_date,
                       fringe_quantity,
                       fringe_amount,
                       tk1_val_fringe,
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
                       client_prod_job_num_id,
                       --episode_val,
                       --payout_pending,
                       is_deleted,
                       update_count,
                       updated_on,
                       updated_by,
					   Er_Match_Max_Percent)
          SELECT timecard_header_id,
                 fr_fringe_line_id,
                 timecard_day_id,
                 schedule_occupation_id,
                 multiplier_code,
                 calc_by,
                 fringe_rate,
                 fringe_effective_date,
                 fringe_quantity,
                 fringe_amount,
                 tk1_val_fringe,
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
                 client_prod_job_num_id,
                 --episode_val,
                 --payout_pending,
                 deleted,
                 update_count,
                 update_datetime,
                 update_user,
				 Er_Match_Max_Percent
          FROM   #tmp_fringe

          --round up split fringe rows to match original totals
          IF OBJECT_ID('tempdb..#tmp_timecard_fringe_diffs') IS NOT NULL
            DROP TABLE #tmp_timecard_fringe_diffs

          IF OBJECT_ID('tempdb..#n') IS NOT NULL
            DROP TABLE #n

          IF OBJECT_ID('tempdb..#o') IS NOT NULL
            DROP TABLE #o

          ----------------------------------------------------------------------------------------------------------------
          ----------------------------------------------------------------------------------------------------------------
          SELECT          MAX(bill.tc_fringe_id) AS tc_fringe_id,
                          bill.timecard_header_id,
                          bill.timecard_day_id,
                          bill.fr_fringe_line_id,
                          bill.schedule_occupation_id,
                          SUM(bill.fringe_quantity) AS new_fringe_quantity,
                          SUM(bill.fringe_amount) AS new_fringe_amount
          INTO            #n
          FROM            Capspay.Pr_Invoice inv
          INNER JOIN      Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                 AND pb.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                            AND tch.is_deleted = 0
          INNER JOIN      Capspay.Tc_Fringe bill ON bill.timecard_header_id = tch.timecard_header_id
                                                    AND bill.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = bill.timecard_header_id
                                                                        AND tcha.is_deleted = 0
          WHERE           inv.is_deleted = 0
                          AND inv.invoice_group_id = @P_Invoice_Group_Id
                          AND isnull(tcha.is_negative_adjustment, 0) = 0
          GROUP           BY
            bill.timecard_header_id,
            bill.timecard_day_id,
            bill.fr_fringe_line_id,
            bill.schedule_occupation_id

          CREATE INDEX Ix_n
            ON #n(timecard_header_id, timecard_day_id, fr_fringe_line_id, schedule_occupation_id)
            Include(Tc_fringe_id, New_fringe_quantity, New_fringe_amount)

          ---------------------------------------------------------------
          ---------------------------------------------------------------
          SELECT     bill.timecard_header_id,
                     bill.timecard_day_id,
                     bill.fr_fringe_line_id,
                     bill.schedule_occupation_id,
                     SUM(bill.fringe_quantity) AS old_fringe_quantity,
                     SUM(bill.fringe_amount) AS old_fringe_amount
          INTO       #o
          FROM       Capspay.Tc_Fringe bill
          INNER JOIN Capspay.Tc_Timecard_Header tch ON bill.timecard_header_id = tch.timecard_header_id
                                                       AND tch.is_deleted = 0
          INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                            AND pb.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                               AND inv.is_deleted = 0
                                               AND inv.invoice_group_id = @P_Invoice_Group_Id
          WHERE      bill.is_deleted = 3
          GROUP      BY
            bill.timecard_header_id,
            bill.timecard_day_id,
            bill.fr_fringe_line_id,
            bill.schedule_occupation_id

          CREATE INDEX Ix_o
            ON #o(timecard_header_id, timecard_day_id, fr_fringe_line_id, schedule_occupation_id)
            Include(Old_fringe_quantity, Old_fringe_amount)

          ----------------------------------------------------------------------------------------------------------------
          ----------------------------------------------------------------------------------------------------------------
          SELECT     n.tc_fringe_id,
                     --n.timecard_header_id, n.timecard_day_id, n.fr_fringe_line_id, n.schedule_occupation_id,
                     n.new_fringe_amount,
                     o.old_fringe_amount,
                     ROUND(o.old_fringe_amount - n.new_fringe_amount, 2) AS diff,
                     n.new_fringe_quantity,
                     o.old_fringe_quantity,
                     ROUND(o.old_fringe_quantity - n.new_fringe_quantity, 2) AS fringe_quantity_diff
          INTO       #tmp_timecard_fringe_diffs
          FROM       #n n
          INNER JOIN #o o ON n.timecard_header_id = o.timecard_header_id
                             AND n.timecard_day_id = o.timecard_day_id
                             AND n.fr_fringe_line_id = o.fr_fringe_line_id
                             AND n.schedule_occupation_id = isnull(o.schedule_occupation_id, n.schedule_occupation_id)
          WHERE      ROUND(o.old_fringe_amount - n.new_fringe_amount, 2) != 0
                      OR ROUND(o.old_fringe_quantity - n.new_fringe_quantity, 2) != 0

          CREATE INDEX Swi_zz_timecard_fringe_diffs
            ON #tmp_timecard_fringe_diffs (tc_fringe_id)

          --
          UPDATE Capspay.Tc_Fringe
          SET    fringe_amount = tcb.fringe_amount + difs.diff,
                 fringe_quantity = tcb.fringe_quantity
                                   + difs.fringe_quantity_diff
          FROM   Capspay.Tc_Fringe tcb,
                 #tmp_timecard_fringe_diffs difs
          WHERE  tcb.tc_fringe_id = difs.tc_fringe_id

          ----
          ----check that the new mapped tax billing rows sum to the same amount as the original rows
          ----
          SET @V_New_Amt = 0.0
          SET @V_Old_Amt = 0.0

          SELECT     @V_New_Amt = SUM(CASE
                                        WHEN tcb.is_deleted = 0 THEN
                                          tcb.amount
                                        ELSE
                                          0
                                      END),
                     @V_Old_Amt = SUM(CASE
                                        WHEN tcb.is_deleted = 3 THEN
                                          tcb.amount
                                        ELSE
                                          0
                                      END)
          FROM       Capspay.Tc_Timecard_Billing_Tax tcb
          INNER JOIN #tmp_work_billing1 b1 ON tcb.timecard_header_id = b1.timecard_header_id
          WHERE      tcb.is_deleted IN(0, 3)
                     AND @P_Is_Recalc_Billing = 0

          IF (isnull(@V_New_Amt, 0) != isnull(@V_Old_Amt, 0))
            --put back fringes
            --delete any undeleted rows from this run
            BEGIN
                SET @V_Error_Employees = ''

                IF OBJECT_ID('tempdb..#tmp_problem_employee') IS NOT NULL
                  DROP TABLE #tmp_problem_employee

                SELECT     b1.eor_employee_id,
                           SUM(CASE
                                 WHEN tcb.is_deleted = 0 THEN
                                   tcb.amount
                                 ELSE
                                   0
                               END) AS new_amt,
                           SUM(CASE
                                 WHEN tcb.is_deleted = 3 THEN
                                   tcb.amount
                                 ELSE
                                   0
                               END) AS old_amt
                INTO       #tmp_problem_employee
                FROM       Capspay.Tc_Timecard_Billing_Tax tcb
                INNER JOIN #tmp_work_billing1 b1 ON tcb.timecard_header_id = b1.timecard_header_id
                WHERE      tcb.is_deleted IN(0, 3)
                           AND @P_Is_Recalc_Billing = 0
                GROUP      BY
                  b1.eor_employee_id

                CREATE INDEX Ix_#tmp_problem_employee_eor_employee_id
                  ON #tmp_problem_employee (eor_employee_id)

                SELECT @V_Error_Employees = STUFF((SELECT     DISTINCT
                                                              concat(',', emp_m.last_name, ' ', emp_m.first_name)
                                                   FROM       Capspay.Eo_Eor_Employee eor
                                                   INNER JOIN #tmp_problem_employee t1 ON t1.eor_employee_id = eor.eor_employee_id
                                                   INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = eor.eor_employee_master_id
                                                                                                      AND emp_m.is_deleted = 0
                                                   WHERE      t1.new_amt != t1.old_amt
                                                   FOR Xml Path ('')), 1, 1, '')

                UPDATE Capspay.Tc_Fringe
                SET    is_deleted = 1
                FROM   Capspay.Tc_Fringe tcf,
                       #tmp_work_billing1 b1
                WHERE  tcf.timecard_header_id = b1.timecard_header_id
                       AND tcf.is_deleted = 0

                --undelete saved original rows from start of run
                UPDATE Capspay.Tc_Fringe
                SET    is_deleted = 0
                FROM   Capspay.Tc_Fringe tcf,
                       #tmp_work_billing1 b1
                WHERE  tcf.timecard_header_id = b1.timecard_header_id
                       AND tcf.is_deleted IN(3, 4)

                --
                SET @P_Return_Code = -1
                SET @P_Error_Employees = @V_Error_Employees

                INSERT INTO Capspay.Pr_Invoice_Messages
                            (invoice_id,
                             invoice_sheet_id,
                             message_type,
                             message,
                             is_deleted,
                             created_on,
                             created_by,
                             invoice_group_id,
                             severity)
                SELECT invoice_id,
                       NULL AS Invoice_Sheet_Id,
                       'GTN' AS Message_Type,
                       concat('Error while Prorating Billing of Taxes for Employees ', @V_Error_Employees),
                       0,
                       GETDATE() AS Created_On,
                       @P_User_Id AS Created_By,
                       @P_Invoice_Group_Id,
                       'E' AS Severity
                FROM   Capspay.Pr_Invoice
                WHERE  invoice_group_id = @P_Invoice_Group_Id

                RETURN;
            END

          ----check that the new mapped Fee rows sum to the same amount as the original rows
          SET @V_New_Amt = 0
          SET @V_Old_Amt = 0

          SELECT     @V_New_Amt = SUM(CASE
                                        WHEN tcb.is_deleted = 0 THEN
                                          tcb.amount
                                        ELSE
                                          0
                                      END),
                     @V_Old_Amt = SUM(CASE
                                        WHEN tcb.is_deleted = 3 THEN
                                          tcb.amount
                                        ELSE
                                          0
                                      END)
          FROM       Capspay.Tc_Timecard_Billing_Fee tcb
          INNER JOIN #tmp_work_billing1 b1 ON tcb.timecard_header_id = b1.timecard_header_id
          WHERE      --tcb.Line_type IN('F')
            --AND 
            tcb.is_deleted IN(0, 3)
            AND @P_Is_Recalc_Billing = 0

          IF (isnull(@V_New_Amt, 0) != isnull(@V_Old_Amt, 0))
            BEGIN
                SET @V_Error_Employees = ''

                IF OBJECT_ID('tempdb..#tmp_problem_employee_1') IS NOT NULL
                  DROP TABLE #tmp_problem_employee_1

                SELECT     b1.eor_employee_id,
                           SUM(CASE
                                 WHEN tcb.is_deleted = 0 THEN
                                   tcb.amount
                                 ELSE
                                   0
                               END) AS new_amt,
                           SUM(CASE
                                 WHEN tcb.is_deleted = 3 THEN
                                   tcb.amount
                                 ELSE
                                   0
                               END) AS old_amt
                INTO       #tmp_problem_employee_1
                FROM       Capspay.Tc_Timecard_Billing_Fee tcb
                INNER JOIN #tmp_work_billing1 b1 ON tcb.timecard_header_id = b1.timecard_header_id
                WHERE      --tcb.Line_type IN('F')
                  --AND 
                  tcb.is_deleted IN(0, 3)
                  AND @P_Is_Recalc_Billing = 0
                GROUP      BY
                  b1.eor_employee_id

                CREATE INDEX Ix_#tmp_problem_employee_1_eor_employee_id
                  ON #tmp_problem_employee_1 (eor_employee_id)

                SELECT @V_Error_Employees = STUFF((SELECT     DISTINCT
                                                              concat(',', emp_m.last_name, ' ', emp_m.first_name)
                                                   FROM       Capspay.Eo_Eor_Employee eor
                                                   INNER JOIN #tmp_problem_employee_1 t1 ON t1.eor_employee_id = eor.eor_employee_id
                                                   INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = eor.eor_employee_master_id
                                                                                                      AND emp_m.is_deleted = 0
                                                   WHERE      t1.new_amt != t1.old_amt
                                                   FOR Xml Path ('')), 1, 1, '')

                --put back fringes
                -- 
                --delete any undeleted rows from this run
                --
                UPDATE Capspay.Tc_Fringe
                SET    is_deleted = 1
                FROM   Capspay.Tc_Fringe tcf,
                       #tmp_work_billing1 b1
                WHERE  tcf.timecard_header_id = b1.timecard_header_id
                       AND tcf.is_deleted = 0

                --undelete saved original rows from start of run
                UPDATE Capspay.Tc_Fringe
                SET    is_deleted = 0
                FROM   Capspay.Tc_Fringe tcf,
                       #tmp_work_billing1 b1
                WHERE  tcf.timecard_header_id = b1.timecard_header_id
                       AND tcf.is_deleted IN(3, 4)

                SET @P_Return_Code = -2
                SET @P_Error_Employees = @V_Error_Employees

                INSERT INTO Capspay.Pr_Invoice_Messages
                            (invoice_id,
                             invoice_sheet_id,
                             message_type,
                             message,
                             is_deleted,
                             created_on,
                             created_by,
                             invoice_group_id,
                             severity)
                SELECT invoice_id,
                       NULL AS Invoice_Sheet_Id,
                       'GTN' AS Message_Type,
                       concat('Error while Prorating Billing of Fees for Employees ', @V_Error_Employees),
                       0,
                       GETDATE() AS Created_On,
                       @P_User_Id AS Created_By,
                       @P_Invoice_Group_Id,
                       'E' AS Severity
                FROM   Capspay.Pr_Invoice
                WHERE  invoice_group_id = @P_Invoice_Group_Id

                EXEC CapsPay.usp_consolidate_billing_fee_payment_line_by_invoice_group
                  @P_Invoice_Group_Id = @P_Invoice_Group_Id -- bigint				
                RETURN;
            END
          ELSE
            BEGIN
                EXEC CapsPay.usp_consolidate_billing_fee_payment_line_by_invoice_group
                  @P_Invoice_Group_Id = @P_Invoice_Group_Id -- bigint
            END

          ----check that the new mapped Fringe rows sum to the same amount as the original rows
          SET @V_New_Amt = 0;
          SET @V_Old_Amt = 0;

          SELECT     @V_New_Amt = SUM(CASE
                                        WHEN tcf.is_deleted = 0 THEN
                                          tcf.fringe_amount
                                        ELSE
                                          0
                                      END),
                     @V_Old_Amt = SUM(CASE
                                        WHEN tcf.is_deleted = 3 THEN
                                          tcf.fringe_amount
                                        ELSE
                                          0
                                      END)
          FROM       Capspay.Tc_Fringe tcf
          INNER JOIN #tmp_work_billing1 b1 ON tcf.timecard_header_id = b1.timecard_header_id
          INNER JOIN Capspay.Fr_Fringe_Line fl ON tcf.fr_fringe_line_id = fl.fr_fringe_line_id
          WHERE      tcf.is_deleted IN(0, 3)
                     AND fl.is_bill_to_client = 1
                     AND @P_Is_Recalc_Billing = 0

          IF (isnull(@V_New_Amt, 0) != isnull(@V_Old_Amt, 0))
            BEGIN
                SET @V_Error_Employees = ''

                IF OBJECT_ID('tempdb..#tmp_problem_employee_2') IS NOT NULL
                  DROP TABLE #tmp_problem_employee_2

                SELECT     b1.eor_employee_id,
                           SUM(CASE
                                 WHEN tcf.is_deleted = 0 THEN
                                   tcf.fringe_amount
                                 ELSE
                                   0
                               END) AS new_amt,
                           SUM(CASE
                                 WHEN tcf.is_deleted = 3 THEN
                                   tcf.fringe_amount
                                 ELSE
                                   0
                               END) AS old_amt
                INTO       #tmp_problem_employee_2
                FROM       Capspay.Tc_Fringe tcf
                INNER JOIN #tmp_work_billing1 b1 ON tcf.timecard_header_id = b1.timecard_header_id
                INNER JOIN Capspay.Fr_Fringe_Line fl ON tcf.fr_fringe_line_id = fl.fr_fringe_line_id
                WHERE      tcf.is_deleted IN(0, 3)
                           AND fl.is_bill_to_client = 1
                           AND @P_Is_Recalc_Billing = 0
                GROUP      BY
                  b1.eor_employee_id

                CREATE INDEX Ix_#tmp_problem_employee_2_eor_employee_id
                  ON #tmp_problem_employee_2 (eor_employee_id)

                SELECT @V_Error_Employees = STUFF((SELECT     DISTINCT
                                                              concat(',', emp_m.last_name, ' ', emp_m.first_name)
                                                   FROM       Capspay.Eo_Eor_Employee eor
                                                   INNER JOIN #tmp_problem_employee_2 t1 ON t1.eor_employee_id = eor.eor_employee_id
                                                   INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = eor.eor_employee_master_id
                                                                                                      AND emp_m.is_deleted = 0
                                                   WHERE      t1.new_amt != t1.old_amt
                                                   FOR Xml Path ('')), 1, 1, '')

                --put back fringes
                --delete any undeleted rows from this run
                UPDATE Capspay.Tc_Fringe
                SET    is_deleted = 1
                FROM   Capspay.Tc_Fringe tcf,
                       #tmp_work_billing1 b1
                WHERE  tcf.timecard_header_id = b1.timecard_header_id
                       AND tcf.is_deleted = 0
                       AND @P_User_Id != 1

                --undelete saved original rows from start of run
                UPDATE Capspay.Tc_Fringe
                SET    is_deleted = 0
                FROM   Capspay.Tc_Fringe tcf,
                       #tmp_work_billing1 b1
                WHERE  tcf.timecard_header_id = b1.timecard_header_id
                       AND tcf.is_deleted IN(3, 4)
                       AND @P_User_Id != 1

                SET @P_Return_Code = -3
                SET @P_Error_Employees = @V_Error_Employees

                INSERT INTO Capspay.Pr_Invoice_Messages
                            (invoice_id,
                             invoice_sheet_id,
                             message_type,
                             message,
                             is_deleted,
                             created_on,
                             created_by,
                             invoice_group_id,
                             severity)
                SELECT invoice_id,
                       NULL AS Invoice_Sheet_Id,
                       'GTN' AS Message_Type,
                       concat('Error while Prorating Billing of Union Fringes for Employees ', @V_Error_Employees),
                       0,
                       GETDATE() AS Created_On,
                       @P_User_Id AS Created_By,
                       @P_Invoice_Group_Id,
                       'E' AS Severity
                FROM   Capspay.Pr_Invoice
                WHERE  invoice_group_id = @P_Invoice_Group_Id

                RETURN;
            END

          ----
          ------ ------------ now replace TKs from cost-group mapping ------------
          ----
          --now check if the client has a cost-group
          SELECT     @V_Cl_Cost_Group_Count = MAX(COALESCE(proj.cost_group_id, cl.cost_group_id, 0))
          FROM       Capspay.Pr_Invoice_Group invg
          INNER JOIN Capspay.Pr_Invoice inv ON invg.invoice_group_id = inv.invoice_group_id
                                               AND inv.is_deleted = 0
          INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                            AND pb.is_deleted = 0
          INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                AND proj.is_deleted = 0
          INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id
          WHERE      invg.invoice_group_id = @P_Invoice_Group_Id

          IF (@V_Cl_Cost_Group_Count = 0)
            RETURN;

          IF OBJECT_ID('tempdb..#tmp_work_cost_group') IS NOT NULL
            DROP TABLE #tmp_work_cost_group

          SELECT     DISTINCT
                     cgd.cost_group_id,
                     cc.tk1_val,
                     cc.tk2_val,
                     cc.tk3_val,
                     cc.tk4_val,
                     cc.tk5_val,
                     cc.tk6_val,
                     cc.tk7_val,
                     cc.tk8_val,
                     cc.tk9_val,
                     cc.tk10_val,
                     cc.eor_id
          INTO       #tmp_work_cost_group
          FROM       #tmp_work_billing1 zz1
          INNER JOIN Capspay.Cc_Cost_Group_Detail cgd ON cgd.cost_group_id = zz1.cost_group_id
          INNER JOIN Capspay.Cc_Cost_Code cc ON cgd.cost_code_id = cc.cost_code_id
                                                AND cc.eor_id = zz1.eor_id
                                                AND cc.is_deleted = 0
                                                AND cgd.is_deleted = 0

          CREATE INDEX Ix_#tmp_work_cost_group_cost_group_id_tk1_val
            ON #tmp_work_cost_group (cost_group_id, tk1_val)

          SELECT     @V_Cl_Cost_Group_Count = (total_rows - matched_rows)
          FROM       (SELECT     ps.invoice_group_id,
                                 COUNT(*) AS total_rows
                      FROM       #tmp_gross_lines tcg
                      INNER JOIN #tmp_work_billing1 zz1 ON tcg.timecard_header_id = zz1.timecard_header_id
                      INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tcg.pay_sheet_id
                                                            AND ps.is_deleted = 0
                      WHERE      ps.invoice_group_id = @P_Invoice_Group_Id
                                 AND tcg.is_deleted = 0
                      GROUP      BY
                       ps.invoice_group_id) tot
          INNER JOIN (SELECT     ps.invoice_group_id,
                                 COUNT(*) AS matched_rows
                      FROM       #tmp_gross_lines tcg
                      INNER JOIN #tmp_work_billing2_1 zz2 ON tcg.timecard_header_id = zz2.timecard_header_id
                      INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tcg.pay_sheet_id
                                                            AND ps.is_deleted = 0
                      INNER JOIN #tmp_work_cost_group cc ON cc.cost_group_id = zz2.cost_group_id
                                                            AND isnull(cc.tk1_val, '') = isnull(tcg.tk1_val, '')
                      --AND isnull(cc.tk2_val, '') = isnull(tcg.tk2_val, '')
                      --AND isnull(cc.tk3_val, '') = isnull(tcg.tk3_val, '')
                      --AND isnull(cc.tk4_val, '') = isnull(tcg.tk4_val, '')
                      --AND isnull(cc.tk5_val, '') = isnull(tcg.tk5_val, '')
                      --AND isnull(cc.tk6_val, '') = isnull(tcg.tk6_val, '')
                      --AND isnull(cc.tk7_val, '') = isnull(tcg.tk7_val, '')
                      --AND isnull(cc.tk8_val, '') = isnull(tcg.tk8_val, '')
                      --AND isnull(cc.tk9_val, '') = isnull(tcg.tk9_val, '')
                      --AND isnull(cc.tk10_val, '') = isnull(tcg.tk10_val, '')
                      WHERE      ps.invoice_group_id = @P_Invoice_Group_Id
                      GROUP      BY
                       ps.invoice_group_id) mat ON tot.invoice_group_id = mat.invoice_group_id

          IF (@V_Cl_Cost_Group_Count != 0)
		  BEGIN
			  UPDATE tcb
			  SET    tk1_val_fringe = tcb.tk1_val
			  FROM   Capspay.Tc_Fringe tcb
			  WHERE tcb.Timecard_Header_Id IN (SELECT DISTINCT Timecard_Header_Id FROM #tmp_work_billing1)
														 AND tcb.is_deleted = 0
														 AND tcb.tk1_val_fringe IS NULL;
            RETURN;
		END

          --now re-map TK1 (costcode) on the billing - from the cost-group
          IF OBJECT_ID('tempdb..#tmp_work_billing') IS NOT NULL
            DROP TABLE #tmp_work_billing

          SELECT          tcb.timecard_billing_id,
                          tcb.timecard_header_id,
                          tcb.fee_type_id,
                          tcb.tax_type_id,
                          tcb.wc_code_id,
                          tcb.fr_fringe_line_id,
                          tcb.deduction_type_id,
                          tcb.schedule_occupation_id,
                          tcb.work_date,
                          tcb.work_state,
                          tcb.line_type,                
						              CASE WHEN coh.overhead_type='other' THEN  ISNULL(tcb.tk1_val, '')
					                ELSE	  ISNULL(cgo.tk1_val, '') END AS tk1_val,-----------------------------------------Added logic here for #CPY-142
                          coh.overhead_type,
                          tax_type.overhead_type AS tax_overhead_type,
                          tcb.description
          INTO            #tmp_work_billing
          FROM            (SELECT     t1.timecard_billing_deduction_id AS Timecard_Billing_Id,
                                      t1.timecard_header_id AS Timecard_Header_Id,
                                      NULL AS Fee_Type_Id,
                                      NULL AS Tax_Type_Id,
                                      NULL AS Wc_Code_Id,
                                      NULL AS Fr_Fringe_Line_Id,
                                      t1.deduction_type_id AS Deduction_Type_Id,
                                      t1.schedule_occupation_id AS Schedule_Occupation_Id,
                                      t1.work_date AS Work_Date,
                                      t1.work_state AS Work_State,
                                      t1.description AS Description,
                                      t1.tk1_val AS Tk1_Val,
                                      'D' AS Line_Type
                           FROM       Capspay.Tc_Timecard_Billing_Deduction t1
                           INNER JOIN #tmp_work_billing1 zz ON t1.timecard_header_id = zz.timecard_header_id
                                                               AND t1.is_deleted = 0
                           UNION ALL
                           SELECT     t2.timecard_billing_fee_id AS Timecard_Billing_Id,
                                      t2.timecard_header_id,
                                      t2.fee_type_id,
                                      NULL AS Tax_Type_Id,
                                      t2.wc_code_id,
                                      t2.fr_fringe_line_id,
                                      NULL AS Deduction_Type_Id,
                                      t2.schedule_occupation_id,
                                      t2.work_date,
                                      t2.work_state,
                                      t2.description,
                                      t2.tk1_val,
                                      t2.line_type AS Line_Type
                           FROM       Capspay.Tc_Timecard_Billing_Fee t2
                           INNER JOIN #tmp_work_billing1 zz ON t2.timecard_header_id = zz.timecard_header_id
                                                               AND t2.is_deleted = 0
                           UNION ALL
                           SELECT     t3.timecard_billing_tax_id AS Timecard_Billing_Id,
                                      t3.timecard_header_id,
                                      NULL AS Fee_Type_Id,
                                      t3.tax_type_id,
                                      NULL AS Wc_Code_Id,
                                      NULL AS Fr_Fringe_Line_Id,
                                      NULL AS Deduction_Type_Id,
                                      t3.schedule_occupation_id,
                                      t3.work_date,
                                      t3.work_state,
                                      t3.description,
                                      t3.tk1_val,
                                      'T' AS Line_Type
                           FROM       Capspay.Tc_Timecard_Billing_Tax t3
                           INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = t3.timecard_header_id
                                                                        AND tch.is_deleted = 0
                           INNER JOIN Capspay.Ps_Pay_Sheet sheet ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                                    AND sheet.is_deleted = 0
                                                                    AND t3.is_deleted = 0
                                                                    AND sheet.invoice_group_id = @P_Invoice_Group_Id
                           UNION ALL
                           SELECT     t4.timecard_billing_workers_comp_id AS Timecard_Billing_Id,
                                      t4.timecard_header_id,
                                      NULL AS Fee_Type_Id,
                                      NULL AS Tax_Type_Id,
                                      t4.wc_code_id,
                                      NULL AS Fr_Fringe_Line_Id,
                                      NULL AS Deduction_Type_Id,
                                      t4.schedule_occupation_id,
                                      t4.work_date,
                                      t4.work_state,
                                      t4.description,
                                      t4.tk1_val,
                                      'W' AS Line_Type
                           FROM       Capspay.Tc_Timecard_Billing_Workers_Comp t4
                           INNER JOIN #tmp_work_billing1 zz ON t4.timecard_header_id = zz.timecard_header_id
                                                               AND t4.is_deleted = 0) tcb
          INNER JOIN      #tmp_work_billing1 zz ON tcb.timecard_header_id = zz.timecard_header_id
          LEFT OUTER JOIN Capspay.Pr_Tax_Type tax_type ON tcb.tax_type_id = tax_type.tax_type_id
          INNER JOIN      Capspay.Cc_Overhead_Type coh ON coh.eor_id = zz.eor_id
                                                          AND ((tcb.line_type = 'T'
                                                                AND coh.overhead_type = isnull(tax_type.overhead_type, 'other')
                                                                AND @P_Is_Recalc_Billing = 0)
                                                                OR (tcb.line_type = 'W'
                                                                    AND coh.overhead_type = 'WC'
                                                                    AND @P_Is_Recalc_Billing = 0)
                                                                OR (tcb.line_type IN('F', 'R')
                                                                    AND coh.overhead_type = 'HAND')
                                                                OR (tcb.line_type = 'D'
                                                                    AND coh.overhead_type = 'OTHER'
                                                                    AND @P_Is_Recalc_Billing = 0))
                                                          AND coh.is_deleted = 0
          INNER JOIN      Capspay.Cc_Cost_Group_Overhead cgo ON cgo.eor_id = zz.eor_id
                                                                AND cgo.cost_group_id = zz.cost_group_id
                                                                AND coh.overhead_type_id = cgo.overhead_type_id
                                                                AND cgo.is_deleted = 0
          INNER JOIN      Capspay.Cc_Cost_Code cc ON zz.eor_id = cc.eor_id
                                                     AND cc.is_deleted = 0
                                                     AND cc.tk1_val = tcb.tk1_val
          INNER JOIN      Capspay.Cc_Cost_Group_Detail cgd ON cgd.cost_group_id = zz.cost_group_id
                                                              AND cc.cost_code_id = cgd.cost_code_id
                                                              AND cgo.cat_type_id = cgd.cat_type_id
                                                              AND cgo.is_deleted = 0
                                                              AND cgd.is_deleted = 0

          CREATE INDEX Ix_#tmp_work_billing_timecard_billing_id_line_type
            ON #tmp_work_billing (timecard_billing_id, timecard_header_id, tk1_val, line_type)

          UPDATE Capspay.Tc_Timecard_Billing_Workers_Comp
          SET    tk1_val_fringe = zz.tk1_val
          FROM   Capspay.Tc_Timecard_Billing_Workers_Comp tcb
                 INNER JOIN #tmp_work_billing zz ON tcb.timecard_billing_workers_comp_id = zz.timecard_billing_id
                                                    AND zz.timecard_header_id = tcb.timecard_header_id
          WHERE  isnull(tcb.tk1_val_fringe, '') != zz.tk1_val
                 AND zz.line_type = 'W'

          UPDATE Capspay.Tc_Timecard_Billing_Tax
          SET    tk1_val_fringe = zz.tk1_val
          FROM   Capspay.Tc_Timecard_Billing_Tax tcb
                 INNER JOIN #tmp_work_billing zz ON tcb.timecard_billing_tax_id = zz.timecard_billing_id
                                                    AND zz.timecard_header_id = tcb.timecard_header_id
          WHERE  isnull(tcb.tk1_val_fringe, '') != zz.tk1_val
                 AND zz.line_type = 'T'

          UPDATE Capspay.Tc_Timecard_Billing_Fee
          SET    tk1_val_fringe = zz.tk1_val
          FROM   Capspay.Tc_Timecard_Billing_Fee tcb
                 INNER JOIN #tmp_work_billing zz ON tcb.timecard_billing_fee_id = zz.timecard_billing_id
                                                    AND zz.timecard_header_id = tcb.timecard_header_id
          WHERE  isnull(tcb.tk1_val_fringe, '') != zz.tk1_val
                 AND zz.line_type IN ('F', 'R')

          UPDATE Capspay.Tc_Timecard_Billing_Deduction
          SET    tk1_val_fringe = zz.tk1_val
          FROM   Capspay.Tc_Timecard_Billing_Deduction tcb
                 INNER JOIN #tmp_work_billing zz ON tcb.timecard_billing_deduction_id = zz.timecard_billing_id
                                                    AND zz.timecard_header_id = tcb.timecard_header_id
          WHERE  isnull(tcb.tk1_val_fringe, '') != zz.tk1_val
                 AND zz.line_type = 'D'

          --now set TK1_val_fringe to TK1_val if after all this the TK1_val_fringe is still null
          UPDATE Capspay.Tc_Timecard_Billing_Deduction
          SET    tk1_val_fringe = tcb.tk1_val
          FROM   #tmp_work_billing1 zz
                 INNER JOIN Capspay.Tc_Timecard_Billing_Deduction tcb ON tcb.timecard_header_id = zz.timecard_header_id
                                                                         AND tcb.is_deleted = 0
          WHERE  tcb.tk1_val_fringe IS NULL

          UPDATE Capspay.Tc_Timecard_Billing_Fee
          SET    tk1_val_fringe = tcb.tk1_val
          FROM   #tmp_work_billing1 zz
                 INNER JOIN Capspay.Tc_Timecard_Billing_Fee tcb ON tcb.timecard_header_id = zz.timecard_header_id
                                                                   AND tcb.is_deleted = 0
          WHERE  tcb.tk1_val_fringe IS NULL

          --UPDATE Capspay.Tc_Timecard_Billing_Fringe
          --SET    tk1_val_fringe = tcb.tk1_val
          --FROM   #tmp_work_billing1 zz
          --       INNER JOIN Capspay.Tc_Timecard_Billing_Fringe tcb ON tcb.timecard_header_id = zz.timecard_header_id
          --                                                            AND tcb.is_deleted = 0
          --WHERE  tcb.tk1_val_fringe IS NULL
          UPDATE Capspay.Tc_Timecard_Billing_Tax
          SET    tk1_val_fringe = tcb.tk1_val
          FROM   #tmp_work_billing1 zz
                 INNER JOIN Capspay.Tc_Timecard_Billing_Tax tcb ON tcb.timecard_header_id = zz.timecard_header_id
                                                                   AND tcb.is_deleted = 0
          WHERE  tcb.tk1_val_fringe IS NULL

          UPDATE Capspay.Tc_Timecard_Billing_Workers_Comp
          SET    tk1_val_fringe = tcb.tk1_val
          FROM   #tmp_work_billing1 zz
                 INNER JOIN Capspay.Tc_Timecard_Billing_Workers_Comp tcb ON tcb.timecard_header_id = zz.timecard_header_id
                                                                            AND tcb.is_deleted = 0
          WHERE  tcb.tk1_val_fringe IS NULL

          IF OBJECT_ID('tempdb..#tmp_work_fringes') IS NOT NULL
            DROP TABLE #tmp_work_fringes

          SELECT     tcb.tc_fringe_id,
                     tcb.timecard_header_id,
                     tcb.fr_fringe_line_id,
                     tcb.timecard_day_id,
                     tcb.schedule_occupation_id,
                     tcb.multiplier_code,
                     tcb.calc_by,
                     tcb.fringe_rate,
                     isnull(cgo.tk1_val, '') AS tk1_val,
                     tcb.tk1_val AS orig_tk1_val,
                     coh.overhead_type
          INTO       #tmp_work_fringes
          FROM       #tmp_work_billing1 zz
          INNER JOIN Capspay.Tc_Fringe tcb ON tcb.timecard_header_id = zz.timecard_header_id
                                              AND tcb.is_deleted = 0
          INNER JOIN Capspay.Cc_Overhead_Type coh ON coh.eor_id = zz.eor_id
                                                     AND coh.overhead_type IN('FRINGE', 'PEN', 'OTHER')
                                                     AND coh.is_deleted = 0
          INNER JOIN Capspay.Cc_Cost_Group_Overhead cgo ON cgo.eor_id = zz.eor_id
                                                           AND cgo.cost_group_id = zz.cost_group_id
                                                           AND coh.overhead_type_id = cgo.overhead_type_id
                                                           AND cgo.is_deleted = 0
          INNER JOIN Capspay.Cc_Cost_Code cc ON zz.eor_id = cc.eor_id
                                                AND cc.is_deleted = 0
                                                AND cc.tk1_val = isnull(tcb.tk1_val, '')
          INNER JOIN Capspay.Cc_Cost_Group_Detail cgd ON cgd.cost_group_id = cgo.cost_group_id
                                                         AND cgd.is_deleted = 0
                                                         AND cgo.cat_type_id = cgd.cat_type_id
                                                         AND cgo.is_deleted = 0
                                                         AND cc.cost_code_id = cgd.cost_code_id
          WHERE      tcb.is_deleted = 0

          CREATE INDEX Ix_#tmp_work_fringes
            ON #tmp_work_fringes (tc_fringe_id)

          --now re-map TK1 (costcode) on the fringes - from the cost-group
          UPDATE Capspay.Tc_Fringe
          SET    tk1_val_fringe = zz.tk1_val,
                 updated_on = GETDATE(),
                 updated_by = @P_User_Id
          FROM   Capspay.Tc_Fringe tcb
                 INNER JOIN #tmp_work_fringes zz ON tcb.tc_fringe_id = zz.tc_fringe_id
          WHERE  isnull(tcb.tk1_val_fringe, '') != zz.tk1_val

          /*--now set TK1_val_fringe to TK1_val if after all this the TK1_val_fringe is still null*/
          UPDATE tcb
          SET    tk1_val_fringe = tcb.tk1_val
          FROM   Capspay.Tc_Fringe tcb
		  WHERE tcb.Timecard_Header_Id IN (SELECT DISTINCT Timecard_Header_Id FROM #tmp_work_billing1)
                                                     AND tcb.is_deleted = 0
                                                     AND tcb.tk1_val_fringe IS NULL
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END 
