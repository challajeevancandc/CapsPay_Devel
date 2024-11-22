SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_process_pension_adjustments] (@P_Invoice_Group_Id BIGINT,
                                                              @P_Pay_Date         DATE,
                                                              @P_User_Id          INT)
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

  BEGIN
      IF @P_Invoice_Group_Id IS NULL
          OR @P_User_Id IS NULL
        RETURN;

      BEGIN TRY

          SELECT     NULL AS pension_adj_pay_sheet_id,
                     tch_Orig.pay_sheet_id AS orig_pay_sheet_id,
                     MAX(iif(tcha.is_negative_adjustment = 0, tcha.timecard_header_id, NULL)) AS positive_timecard_header_id,
                     MAX(iif(tcha.is_negative_adjustment = 1, tcha.timecard_header_id, NULL)) AS negative_timecard_header_id,
                     MAX(tch_Orig.timecard_header_id) AS orig_timecard_header_id,
					 0 AS Is_Void_Check,
					 proj_emp.Is_Pay_To_Agent,
					 proj_emp.Agent_Id
          INTO       #tmp_keys
          FROM       Capspay.Pr_Invoice inv
          INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                       AND tch.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch_Orig ON tch_orig.timecard_header_id = tch.timecard_header_adjusted_from_id
                                                            AND tch_orig.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                   AND tcha.is_deleted = 0
          INNER JOIN Capspay.Pa_Batch pb_orig ON pb_orig.batch_id = tch_Orig.batch_id
                                                 AND pb_orig.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice inv_orig ON inv_orig.invoice_id = pb_orig.invoice_id
                                                    AND inv_orig.is_deleted = 0
          INNER JOIN CapsPay.Em_Project_Employee proj_emp ON proj_emp.Project_Employee_Id = tch.Project_Employee_Id
													AND proj_emp.Is_Deleted=0
          WHERE      inv.invoice_group_id = @P_Invoice_Group_Id
                     AND inv.is_deleted = 0
          GROUP      BY
            tch_Orig.pay_sheet_id,
			proj_emp.Is_Pay_To_Agent,
					 proj_emp.Agent_Id

			UPDATE tk SET tk.Is_Void_Check=tcha.Is_Void_Check
			FROM #tmp_keys tk
			INNER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tk.negative_timecard_header_id=tcha.Timecard_Header_Id AND tcha.Is_Deleted=0
			
          SELECT     DISTINCT
                     pb.batch_id AS pension_adj_batch_id,
                     pb_orig.batch_id AS orig_batch_id,
                     NULL AS pension_adj_pay_sheet_id,
                     tch_Orig.pay_sheet_id AS orig_pay_sheet_id,
                     tch.eor_employee_id,
                     inv_orig.invoice_group_id AS orig_invoice_group_id,
                     inv.invoice_group_id AS reissue_invoice_group_id,
                     tch.timecard_header_id AS pension_adj_timecard_header_id,
                     tch_Orig.timecard_header_id AS orig_timecard_header_id,
                     0 AS is_negative
          INTO       #tmp_all_keys
          FROM       Capspay.Pr_Invoice inv
          INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                       AND tch.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch_Orig ON tch_orig.timecard_header_id = tch.timecard_header_adjusted_from_id
                                                            AND tch_orig.is_deleted = 0
          INNER JOIN Capspay.Pa_Batch pb_orig ON pb_orig.batch_id = tch_Orig.batch_id
                                                 AND pb_orig.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice inv_orig ON inv_orig.invoice_id = pb_orig.invoice_id
                                                    AND inv_orig.is_deleted = 0
          WHERE      inv.invoice_group_id = @P_Invoice_Group_Id
                     AND inv.is_deleted = 0
					
          INSERT INTO Capspay.Ps_Pay_Sheet
                      (invoice_group_id,
                       eor_employee_id,
                       employee_type_id,
                       pay_sheet_reprint_id,
                       pay_date,
                       state_w4_effective_date,
                       pay_year,
                       pay_year_month,
                       pay_period_d,
                       pay_period_w,
                       pay_period_bw,
                       pay_period_sm,
                       pay_period_m,
                       pay_period_q,
                       pay_period_sa,
                       project_employee_id,
                       ssn,
                       eor_loan_out_corp_id,
                       is_pay_to_agent,
                       agent_id,
                       pay_frequency,
                       last_name,
                       first_name,
                       middle_initial,
                       payee,
                       eor_employee_address_res_id,
                       eor_employee_address_mail_id,
                       eor_employee_w4_fed_id,
                       net_amount,
                       expense_check_number,
                       check_number,
                       is_error,
                       is_deleted,
                       update_count,
                       created_on,
                       updated_on,
                       updated_by,
                       is_paper_less,
                       check_memo)
          SELECT     DISTINCT
                     @P_Invoice_Group_Id,
                     ps.eor_employee_id,
                     ps.employee_type_id,
                     #tmp_Keys.orig_pay_sheet_id AS pay_sheet_reprint_id,
                     @P_Pay_Date AS pay_date,
                     state_w4_effective_date,
                     YEAR(@P_Pay_Date) AS pay_year,
                     concat(DATEPART(Yyyy, @P_Pay_Date), format(DATEPART(MONTH, @P_Pay_Date), '00')) AS pay_year_month,
                     DATEPART(Yyyy, @P_Pay_Date) * 1000 + DATEPART(Dd, @P_Pay_Date) AS pay_period_d,
                     DATEPART(Yyyy, @P_Pay_Date) * 100 + DATEPART(Wk, @P_Pay_Date) AS pay_period_w,
                     DATEPART(Yyyy, @P_Pay_Date) * 100 + FLOOR(DATEPART(Wk, @P_Pay_Date) / 2) + DATEPART(Wk, @P_Pay_Date) % 2 AS pay_period_bw,
                     DATEPART(Yyyy, @P_Pay_Date) * 100 + CASE
                                                           WHEN DATEPART(Dd, @P_Pay_Date) <= 15 THEN
                                                             ((DATEPART(Mm, @P_Pay_Date) * 2) - 1)
                                                           ELSE
                                                             (DATEPART(Mm, @P_Pay_Date) * 2)
                                                         END AS pay_period_sm,
                     concat(DATEPART(Yyyy, @P_Pay_Date), DATEPART(MONTH, @P_Pay_Date)) AS pay_period_m,
                     DATEPART(Yyyy, @P_Pay_Date) * 100 + DATEPART(Qq, @P_Pay_Date) AS pay_period_q,
                     DATEPART(Yyyy, @P_Pay_Date) * 100 + CASE
                                                           WHEN DATEPART(Mm, @P_Pay_Date) < 7 THEN
                                                             1
                                                           ELSE
                                                             2
                                                         END AS pay_period_sa,
                     ps.project_employee_id,
                     emp_m.ssn,
                     ps.eor_loan_out_corp_id,
					 ISNULL(#tmp_keys.Is_Pay_To_Agent, emp.Is_Pay_To_Agent) AS is_pay_to_agent,
                     IIF(#tmp_keys.Is_Pay_To_Agent = 1, #tmp_keys.Agent_Id, emp.Agent_Id) AS agent_id,
                     ps.pay_frequency,
                     emp_m.last_name,
                     emp_m.first_name,
                     emp_m.middle_initial,
                     iif(emp.employee_type_id = 2, concat(isnull(loc_corp.corp_name, ''), ' /FSO ', emp_m.first_name, ' ', emp_m.middle_initial, ' ', emp_m.last_name),
                     concat(emp_m.first_name, ' ', emp_m.middle_initial, ' ', emp_m.last_name)) AS Payee,
                     res_address.eor_employee_address_id AS eor_employee_address_res_id,
                     mail_address.eor_employee_address_id AS eor_employee_address_mail_id,
                     ps.eor_employee_w4_fed_id,
                     IIF(#tmp_keys.Is_Void_Check=1,ps.Net_Amount,0) AS net_amount,
                     NULL AS expense_check_number,
                     NULL AS check_number,
                     0 AS is_error,
                     0 AS is_deleted,
                     0 AS update_count,
                     GETDATE() AS created_on,
                     GETDATE() AS updated_on,
                     @P_User_Id AS updated_by,
                     ps.is_paper_less AS is_paper_less,
                     ps.check_memo
          FROM       Capspay.Ps_Pay_Sheet ps
          JOIN       #tmp_keys ON #tmp_Keys.orig_pay_sheet_id = ps.pay_sheet_id
          INNER JOIN CapsPay.Eo_Eor_Employee emp ON emp.eor_employee_id = ps.eor_employee_id
                                                    AND emp.is_deleted = 0
          INNER JOIN CapsPay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                             AND emp_m.is_deleted = 0
          LEFT JOIN  Capspay.Eo_Eor_Employee_Address res_address ON res_address.eor_employee_id = ps.eor_employee_id
                                                                    AND res_address.is_deleted = 0
                                                                    AND res_address.is_latest = 1
                                                                    AND res_address.addr_type = 'P'
          LEFT JOIN  Capspay.Eo_Eor_Employee_Address mail_address ON mail_address.eor_employee_id = ps.eor_employee_id
                                                                     AND mail_address.is_deleted = 0
                                                                     AND mail_address.is_latest = 1
                                                                     AND mail_address.addr_type = 'M'
                                                                     AND mail_address.is_mailing_active = 1
          LEFT JOIN  CapsPay.Eo_Eor_Loan_Out_Corp loc_corp ON loc_corp.eor_loan_out_corp_id = emp.eor_loan_out_corp_id
                                                              AND loc_corp.is_deleted = 0	
          WHERE      ps.is_deleted = 0

          --Updating temp table with reissued pay_sheet_id
          UPDATE #tmp_keys
          SET    pension_adj_pay_sheet_id = ps_reissue.pay_sheet_id
          FROM   #tmp_keys
                 INNER JOIN Capspay.Ps_Pay_Sheet ps_reissue ON ps_reissue.pay_sheet_reprint_id = #tmp_Keys.orig_pay_sheet_id
          WHERE  ps_reissue.invoice_group_id = @P_Invoice_Group_Id

          UPDATE #tmp_all_keys
          SET    pension_adj_pay_sheet_id = ps_reissue.pay_sheet_id
          FROM   #tmp_all_keys
                 INNER JOIN Capspay.Ps_Pay_Sheet ps_reissue ON ps_reissue.pay_sheet_reprint_id = #tmp_All_Keys.orig_pay_sheet_id
                                                               AND ps_reissue.is_deleted = 0
          WHERE  ps_reissue.invoice_group_id = @P_Invoice_Group_Id

          UPDATE ps
          SET    ps.pay_sheet_reprint_id = NULL
          FROM   CapsPay.Ps_Pay_Sheet ps
          WHERE  Invoice_Group_Id = @P_Invoice_Group_Id

          UPDATE #tmp_all_keys
          SET    is_negative = 1
          FROM   #tmp_all_keys
                 INNER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = #tmp_All_Keys.pension_adj_timecard_header_id
                                                                          AND tcha.is_deleted = 0
          WHERE  isnull(tcha.is_negative_adjustment, 0) = 1

          --Updating timecard table with reissued pay_sheet_id
          UPDATE tch
          SET    Pay_Sheet_Id = #tmp_All_Keys.pension_adj_pay_sheet_id
          FROM   Capspay.Tc_Timecard_Header tch
                 --INNER JOIN #tmp_keys ON tch.Timecard_Header_Id=#tmp_keys.positive_timecard_header_id
                 INNER JOIN #tmp_all_keys ON #tmp_All_Keys.pension_adj_timecard_header_id = tch.timecard_header_id

		  --Negative Line
          INSERT INTO Capspay.Ps_Payment
                      (pay_sheet_id,
                       bank_id,
                       ps_payment_void_from_id,
                       ps_payment_reissue_from_id,
                       payment_type,
                       is_sep_expense,
                       payment_status,
                       payment_number,
                       amount,
                       check_number,
                       bank_name,
                       bank_route,
                       acct_type,
                       bank_acct,
                       limit_amount,
                       memo_line,
                       is_deleted,
                       update_count,
                       created_on,
                       cleared_datetime,
                       updated_on,
                       updated_by,
                       timecard_header_void_id)					   
          SELECT     DISTINCT
                     #tmp_Keys.pension_adj_pay_sheet_id,
                     bank_id,
                     pp.Ps_Payment_Id AS ps_payment_void_from_id,
                     NULL AS ps_payment_reissue_from_id,
                     pp.payment_type AS payment_type,
                     is_sep_expense,
                     'V' AS payment_status,
                     payment_number,
                     -pp.Amount AS amount,
                     NULL AS check_number,
                     bank_name,
                     bank_route,
                     acct_type,
                     bank_acct,
                     limit_amount,
                     memo_line,
                     0 AS is_deleted,
                     0 AS update_count,
                     GETDATE() AS created_on,
                     NULL AS cleared_datetime,
                     GETDATE() AS updated_on,
                     @P_User_Id AS updated_by,
                     NULL AS timecard_header_void_id
          FROM       Capspay.Ps_Payment pp
          INNER JOIN #tmp_keys ON #tmp_Keys.orig_pay_sheet_id = pp.pay_sheet_id
          WHERE      pp.is_deleted = 0
                     AND pp.amount > 0
					 AND Is_Void_Check=1;

		  --Positive Line
          INSERT INTO Capspay.Ps_Payment
                      (pay_sheet_id,
                       bank_id,
                       ps_payment_void_from_id,
                       ps_payment_reissue_from_id,
                       payment_type,
                       is_sep_expense,
                       payment_status,
                       payment_number,
                       amount,
                       check_number,
                       bank_name,
                       bank_route,
                       acct_type,
                       bank_acct,
                       limit_amount,
                       memo_line,
                       is_deleted,
                       update_count,
                       created_on,
                       cleared_datetime,
                       updated_on,
                       updated_by,
                       timecard_header_void_id)
          SELECT     DISTINCT
                     #tmp_Keys.pension_adj_pay_sheet_id,
                     bank_id,
                     NULL AS ps_payment_void_from_id,
                     NULL AS ps_payment_reissue_from_id,
                     pp.payment_type AS payment_type,
                     is_sep_expense,
                     'C' AS payment_status,
                     payment_number,
                     IIF(#tmp_keys.Is_Void_Check=1,pp.Amount,0) AS amount,
                     NULL AS check_number,
                     bank_name,
                     bank_route,
                     acct_type,
                     bank_acct,
                     limit_amount,
                     memo_line,
                     0 AS is_deleted,
                     0 AS update_count,
                     GETDATE() AS created_on,
                     NULL AS cleared_datetime,
                     GETDATE() AS updated_on,
                     @P_User_Id AS updated_by,
                     NULL AS timecard_header_void_id
          FROM       Capspay.Ps_Payment pp
          INNER JOIN #tmp_keys ON #tmp_Keys.orig_pay_sheet_id = pp.pay_sheet_id
          WHERE      pp.is_deleted = 0
                     AND pp.amount > 0;

          --Positive Deduction Lines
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
                       updated_by,
                       work_period,
                       ps_deduction_adjustment_from_id)
          SELECT     DISTINCT
                     #tmp_Keys.pension_adj_pay_sheet_id,
                     pd.eor_employee_garnishment_id AS eor_employee_garnishment_id,
                     pd.eor_employee_minor_trust_fund_id AS eor_employee_minor_trust_fund_id,
                     deduction_date,
                     amount,
                     calc_by,
                     amount_calculated_on,
                     is_not_taken,
                     0 AS is_deleted,
                     0 AS update_count,
                     GETDATE() AS created_on,
                     GETDATE() AS updated_on,
                     @P_User_Id AS updated_by,
                     pd.work_period,
                     NULL
          FROM       Capspay.Ps_Deduction pd
          INNER JOIN #tmp_keys ON #tmp_Keys.orig_pay_sheet_id = pd.pay_sheet_id
          WHERE      pd.is_deleted = 0
                     AND pd.amount > 0;

          --Negative Deduction Lines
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
                       updated_by,
                       work_period,
                       ps_deduction_adjustment_from_id)
          SELECT     DISTINCT
                     #tmp_Keys.pension_adj_pay_sheet_id,
                     pd.eor_employee_garnishment_id AS eor_employee_garnishment_id,
                     pd.eor_employee_minor_trust_fund_id AS eor_employee_minor_trust_fund_id,
                     deduction_date,
                     -amount,
                     calc_by,
                     -amount_calculated_on,
                     is_not_taken,
                     0 AS is_deleted,
                     0 AS update_count,
                     GETDATE() AS created_on,
                     GETDATE() AS updated_on,
                     @P_User_Id AS updated_by,
                     pd.work_period,
                     pd.ps_deduction_id
          FROM       Capspay.Ps_Deduction pd
          INNER JOIN #tmp_keys ON #tmp_Keys.orig_pay_sheet_id = pd.pay_sheet_id
          WHERE      pd.is_deleted = 0
                     AND pd.amount > 0;

      ;
          WITH pos_eor_tax
               AS (SELECT     DISTINCT
                              eor_tax.ps_eor_tax_id,
                              #tmp_All_Keys.pension_adj_timecard_header_id,
                              eor_tax.tax_type_id,
                              eor_tax.state_w4_effective_date,
                              eor_tax.is_employee_tax,
                              eor_tax.is_supplemental_pay,
                              eor_tax.is_pending,
                              eor_tax.country,
                              eor_tax.state,
                              eor_tax.amount,
                              eor_tax.amount_calculated_on,
                              eor_tax.taxable_amount,
                              eor_tax.tax_rate,
                              eor_tax.geocode,
                              eor_tax.pay_year_month,
                              eor_tax.orig_pay_year_month,
                              eor_tax.tax_type,
                              0 AS Is_Deleted,
                              0 AS Update_Count,
                              GETDATE() AS Created_On,
                              GETDATE() AS Updated_On,
                              @P_User_Id AS Updated_By,
                              NULL AS Timecard_Header_Void_Id,
							  eor_tax.Is_Courtesy_Tax
                   FROM       #tmp_all_keys
                   INNER JOIN Capspay.Ps_Eor_Tax eor_tax ON eor_tax.timecard_header_id = #tmp_All_Keys.orig_timecard_header_id
                                                            AND eor_tax.is_deleted = 0
                   WHERE      is_negative = 0)
          INSERT INTO Capspay.Ps_Eor_Tax
                      (timecard_header_id,
                       tax_type_id,
                       state_w4_effective_date,
                       is_employee_tax,
                       is_supplemental_pay,
                       is_pending,
                       country,
                       state,
                       amount,
                       amount_calculated_on,
                       taxable_amount,
                       tax_rate,
                       geocode,
                       pay_year_month,
                       orig_pay_year_month,
                       tax_type,
                       is_deleted,
                       update_count,
                       created_on,
                       updated_on,
                       updated_by,
                       timecard_header_void_id,
					   Is_Courtesy_Tax)
          SELECT DISTINCT
                 pension_adj_timecard_header_id,
                 tax_type_id,
                 state_w4_effective_date,
                 is_employee_tax,
                 is_supplemental_pay,
                 is_pending,
                 country,
                 state,
                 amount,
                 amount_calculated_on,
                 taxable_amount,
                 tax_rate,
                 geocode,
                 pay_year_month,
                 orig_pay_year_month,
                 tax_type,
                 is_deleted,
                 update_count,
                 created_on,
                 updated_on,
                 updated_by,
                 timecard_header_void_id,
				 pos_eor_tax.Is_Courtesy_Tax
          FROM   pos_eor_tax;

      ;
          WITH neg_eor_tax
               AS (SELECT     DISTINCT
                              eor_tax.ps_eor_tax_id,
                              pension_adj_timecard_header_id,
                              eor_tax.tax_type_id,
                              eor_tax.state_w4_effective_date,
                              eor_tax.is_employee_tax,
                              eor_tax.is_supplemental_pay,
                              eor_tax.is_pending,
                              eor_tax.country,
                              eor_tax.state,
                              -eor_tax.amount AS amount,
                              -eor_tax.amount_calculated_on AS amount_calculated_on,
                              -eor_tax.taxable_amount AS taxable_amount,
                              -eor_tax.tax_rate AS tax_rate,
                              eor_tax.geocode,
                              eor_tax.pay_year_month,
                              eor_tax.orig_pay_year_month,
                              eor_tax.tax_type,
                              0 AS Is_Deleted,
                              0 AS Update_Count,
                              GETDATE() AS Created_On,
                              GETDATE() AS Updated_On,
                              @P_User_Id AS Updated_By,
                              pension_adj_timecard_header_id AS timecard_header_void_id,
							  eor_tax.Is_Courtesy_Tax
                   FROM       #tmp_all_keys
                   INNER JOIN Capspay.Ps_Eor_Tax eor_tax ON eor_tax.timecard_header_id = #tmp_All_Keys.orig_timecard_header_id
                                                            AND eor_tax.is_deleted = 0
                   WHERE      is_negative = 1)
          INSERT INTO Capspay.Ps_Eor_Tax
                      (timecard_header_id,
                       tax_type_id,
                       state_w4_effective_date,
                       is_employee_tax,
                       is_supplemental_pay,
                       is_pending,
                       country,
                       state,
                       amount,
                       amount_calculated_on,
                       taxable_amount,
                       tax_rate,
                       geocode,
                       pay_year_month,
                       orig_pay_year_month,
                       tax_type,
                       is_deleted,
                       update_count,
                       created_on,
                       updated_on,
                       updated_by,
                       timecard_header_void_id,
					   Is_Courtesy_Tax)
          SELECT DISTINCT
                 pension_adj_timecard_header_id,
                 tax_type_id,
                 state_w4_effective_date,
                 is_employee_tax,
                 is_supplemental_pay,
                 is_pending,
                 country,
                 state,
                 amount,
                 amount_calculated_on,
                 taxable_amount,
                 tax_rate,
                 geocode,
                 pay_year_month,
                 orig_pay_year_month,
                 tax_type,
                 is_deleted,
                 update_count,
                 created_on,
                 updated_on,
                 updated_by,
                 timecard_header_void_id,
				 neg_eor_tax.Is_Courtesy_Tax
          FROM   neg_eor_tax

          INSERT INTO Capspay.Tc_Timecard_Billing_Deduction
                      (timecard_header_id,
                       deduction_type_id,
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
                       is_deleted,
                       update_count,
                       created_on,
                       updated_on,
                       updated_by,
                       temp_id)
          SELECT     #tmp_All_Keys.pension_adj_timecard_header_id AS positive_timecard_header_id,
                     tcb_ded.deduction_type_id,
                     tcb_ded.schedule_occupation_id,
                     tcb_ded.work_date,
                     tcb_ded.work_state,
                     tcb_ded.is_flat,
                     tcb_ded.amount_billed_on,
                     tcb_ded.taxable_amount,
                     tcb_ded.tax_rate,
                     tcb_ded.calc_by,
                     tcb_ded.amount,
                     tcb_ded.description,
                     tcb_ded.country,
                     tcb_ded.state,
                     tcb_ded.client_prod_job_num_id,
                     tcb_ded.tk1_val_fringe,
                     tcb_ded.tk1_val,
                     tcb_ded.tk2_val,
                     tcb_ded.tk3_val,
                     tcb_ded.tk4_val,
                     tcb_ded.tk5_val,
                     tcb_ded.tk6_val,
                     tcb_ded.tk7_val,
                     tcb_ded.tk8_val,
                     tcb_ded.tk9_val,
                     tcb_ded.tk10_val,
                     tcb_ded.tk_work_state,
                     0 AS Is_Deleted,
                     0 AS Update_Count,
                     GETDATE() AS Created_On,
                     GETDATE() AS Updated_On,
                     @P_User_Id AS Updated_By,
                     NULL AS Temp_Id
          FROM       Capspay.Tc_Timecard_Billing_Deduction tcb_ded
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcb_ded.timecard_header_id
                                                       AND tch.is_deleted = 0
          INNER JOIN #tmp_all_keys ON #tmp_All_Keys.orig_timecard_header_id = tch.timecard_header_id
          WHERE      tcb_ded.is_deleted = 0
                     AND is_negative = 0

          INSERT INTO Capspay.Tc_Timecard_Billing_Deduction
                      (timecard_header_id,
                       deduction_type_id,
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
                       is_deleted,
                       update_count,
                       created_on,
                       updated_on,
                       updated_by,
                       temp_id)
          SELECT     #tmp_All_Keys.pension_adj_timecard_header_id,
                     tcb_ded.deduction_type_id,
                     tcb_ded.schedule_occupation_id,
                     tcb_ded.work_date,
                     tcb_ded.work_state,
                     tcb_ded.is_flat,
                     -tcb_ded.amount_billed_on,
                     -tcb_ded.taxable_amount,
                     -tcb_ded.tax_rate,
                     tcb_ded.calc_by,
                     -tcb_ded.amount,
                     tcb_ded.description,
                     tcb_ded.country,
                     tcb_ded.state,
                     tcb_ded.client_prod_job_num_id,
                     tcb_ded.tk1_val_fringe,
                     tcb_ded.tk1_val,
                     tcb_ded.tk2_val,
                     tcb_ded.tk3_val,
                     tcb_ded.tk4_val,
                     tcb_ded.tk5_val,
                     tcb_ded.tk6_val,
                     tcb_ded.tk7_val,
                     tcb_ded.tk8_val,
                     tcb_ded.tk9_val,
                     tcb_ded.tk10_val,
                     tcb_ded.tk_work_state,
                     0 AS Is_Deleted,
                     0 AS Update_Count,
                     GETDATE() AS Created_On,
                     GETDATE() AS Updated_On,
                     @P_User_Id AS Updated_By,
                     NULL AS Temp_Id
          FROM       Capspay.Tc_Timecard_Billing_Deduction tcb_ded
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcb_ded.timecard_header_id
                                                       AND tch.is_deleted = 0
          INNER JOIN #tmp_all_keys ON #tmp_All_Keys.orig_timecard_header_id = tch.timecard_header_id
          WHERE      tcb_ded.is_deleted = 0
                     AND is_negative = 1

          INSERT INTO Capspay.Tc_Timecard_Billing_Fee
                      (timecard_header_id,
                       fee_type_id,
                       wc_code_id,
                       wc_state_id,
                       fr_fringe_line_id,
                       line_type,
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
                       is_deleted,
                       update_count,
                       created_on,
                       updated_on,
                       updated_by,
                       temp_id)
          SELECT     #tmp_All_Keys.pension_adj_timecard_header_id AS positive_timecard_header_id,
                     tcb_fee.fee_type_id,
                     tcb_fee.wc_code_id,
                     tcb_fee.wc_state_id,
                     tcb_fee.fr_fringe_line_id,
                     tcb_fee.line_type,
                     tcb_fee.schedule_occupation_id,
                     tcb_fee.work_date,
                     tcb_fee.work_state,
                     tcb_fee.is_flat,
                     tcb_fee.amount_billed_on,
                     tcb_fee.taxable_amount,
                     tcb_fee.tax_rate,
                     tcb_fee.calc_by,
                     tcb_fee.amount,
                     tcb_fee.description,
                     tcb_fee.country,
                     tcb_fee.state,
                     tcb_fee.client_prod_job_num_id,
                     tcb_fee.tk1_val_fringe,
                     tcb_fee.tk1_val,
                     tcb_fee.tk2_val,
                     tcb_fee.tk3_val,
                     tcb_fee.tk4_val,
                     tcb_fee.tk5_val,
                     tcb_fee.tk6_val,
                     tcb_fee.tk7_val,
                     tcb_fee.tk8_val,
                     tcb_fee.tk9_val,
                     tcb_fee.tk10_val,
                     tcb_fee.tk_work_state,
                     0 AS Is_Deleted,
                     0 AS Update_Count,
                     GETDATE() AS Created_On,
                     GETDATE() AS Updated_On,
                     @P_User_Id AS Updated_By,
                     NULL AS Temp_Id
          FROM       Capspay.Tc_Timecard_Billing_Fee tcb_fee
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcb_fee.timecard_header_id
                                                       AND tch.is_deleted = 0
          INNER JOIN #tmp_all_keys ON #tmp_All_Keys.orig_timecard_header_id = tch.timecard_header_id
          WHERE      tcb_fee.is_deleted = 0
                     AND is_negative = 0

          INSERT INTO Capspay.Tc_Timecard_Billing_Fee
                      (timecard_header_id,
                       fee_type_id,
                       wc_code_id,
                       wc_state_id,
                       fr_fringe_line_id,
                       line_type,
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
                       is_deleted,
                       update_count,
                       created_on,
                       updated_on,
                       updated_by,
                       temp_id)
          SELECT     #tmp_All_Keys.pension_adj_timecard_header_id,
                     tcb_fee.fee_type_id,
                     tcb_fee.wc_code_id,
                     tcb_fee.wc_state_id,
                     tcb_fee.fr_fringe_line_id,
                     tcb_fee.line_type,
                     tcb_fee.schedule_occupation_id,
                     tcb_fee.work_date,
                     tcb_fee.work_state,
                     tcb_fee.is_flat,
                     -tcb_fee.amount_billed_on,
                     -tcb_fee.taxable_amount,
                     -tcb_fee.tax_rate,
                     tcb_fee.calc_by,
                     -tcb_fee.amount,
                     tcb_fee.description,
                     tcb_fee.country,
                     tcb_fee.state,
                     tcb_fee.client_prod_job_num_id,
                     tcb_fee.tk1_val_fringe,
                     tcb_fee.tk1_val,
                     tcb_fee.tk2_val,
                     tcb_fee.tk3_val,
                     tcb_fee.tk4_val,
                     tcb_fee.tk5_val,
                     tcb_fee.tk6_val,
                     tcb_fee.tk7_val,
                     tcb_fee.tk8_val,
                     tcb_fee.tk9_val,
                     tcb_fee.tk10_val,
                     tcb_fee.tk_work_state,
                     0 AS Is_Deleted,
                     0 AS Update_Count,
                     GETDATE() AS Created_On,
                     GETDATE() AS Updated_On,
                     @P_User_Id AS Updated_By,
                     NULL AS Temp_Id
          FROM       Capspay.Tc_Timecard_Billing_Fee tcb_fee
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcb_fee.timecard_header_id
                                                       AND tch.is_deleted = 0
          INNER JOIN #tmp_all_keys ON #tmp_All_Keys.orig_timecard_header_id = tch.timecard_header_id
          WHERE      tcb_fee.is_deleted = 0
                     AND is_negative = 1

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
                       updated_by,
                       temp_id)
          SELECT     #tmp_All_Keys.pension_adj_timecard_header_id AS positive_timecard_header_id,
                     tcb_tax.tax_type_id,
                     tcb_tax.schedule_occupation_id,
                     tcb_tax.work_date,
                     tcb_tax.work_state,
                     tcb_tax.is_flat,
                     tcb_tax.amount_billed_on,
                     tcb_tax.taxable_amount,
                     tcb_tax.tax_rate,
                     tcb_tax.calc_by,
                     tcb_tax.amount,
                     tcb_tax.description,
                     tcb_tax.country,
                     tcb_tax.state,
                     tcb_tax.client_prod_job_num_id,
                     tcb_tax.tk1_val_fringe,
                     tcb_tax.tk1_val,
                     tcb_tax.tk2_val,
                     tcb_tax.tk3_val,
                     tcb_tax.tk4_val,
                     tcb_tax.tk5_val,
                     tcb_tax.tk6_val,
                     tcb_tax.tk7_val,
                     tcb_tax.tk8_val,
                     tcb_tax.tk9_val,
                     tcb_tax.tk10_val,
                     tcb_tax.tk_work_state,
                     tcb_tax.tax_type,
                     0 AS Is_Deleted,
                     0 AS Update_Count,
                     GETDATE() AS Created_On,
                     GETDATE() AS Updated_On,
                     @P_User_Id AS Updated_By,
                     NULL AS Temp_Id
          FROM       Capspay.Tc_Timecard_Billing_Tax tcb_tax
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcb_tax.timecard_header_id
                                                       AND tch.is_deleted = 0
          INNER JOIN #tmp_all_keys ON #tmp_All_Keys.orig_timecard_header_id = tch.timecard_header_id
          WHERE      tcb_tax.is_deleted = 0
                     AND is_negative = 0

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
                       updated_by,
                       temp_id)
          SELECT     #tmp_All_Keys.pension_adj_timecard_header_id,
                     tcb_tax.tax_type_id,
                     tcb_tax.schedule_occupation_id,
                     tcb_tax.work_date,
                     tcb_tax.work_state,
                     tcb_tax.is_flat,
                     -tcb_tax.amount_billed_on,
                     -tcb_tax.taxable_amount,
                     -tcb_tax.tax_rate,
                     tcb_tax.calc_by,
                     -tcb_tax.amount,
                     tcb_tax.description,
                     tcb_tax.country,
                     tcb_tax.state,
                     tcb_tax.client_prod_job_num_id,
                     tcb_tax.tk1_val_fringe,
                     tcb_tax.tk1_val,
                     tcb_tax.tk2_val,
                     tcb_tax.tk3_val,
                     tcb_tax.tk4_val,
                     tcb_tax.tk5_val,
                     tcb_tax.tk6_val,
                     tcb_tax.tk7_val,
                     tcb_tax.tk8_val,
                     tcb_tax.tk9_val,
                     tcb_tax.tk10_val,
                     tcb_tax.tk_work_state,
                     tcb_tax.tax_type,
                     0 AS Is_Deleted,
                     0 AS Update_Count,
                     GETDATE() AS Created_On,
                     GETDATE() AS Updated_On,
                     @P_User_Id AS Updated_By,
                     NULL AS Temp_Id
          FROM       Capspay.Tc_Timecard_Billing_Tax tcb_tax
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcb_tax.timecard_header_id
                                                       AND tch.is_deleted = 0
          INNER JOIN #tmp_all_keys ON #tmp_All_Keys.orig_timecard_header_id = tch.timecard_header_id
          WHERE      tcb_tax.is_deleted = 0
                     AND is_negative = 1

          INSERT INTO Capspay.Tc_Timecard_Billing_Workers_Comp
                      (timecard_header_id,
                       wc_code_id,
                       wc_state_id,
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
                       is_deleted,
                       update_count,
                       created_on,
                       updated_on,
                       updated_by,
                       temp_id)
          SELECT     #tmp_All_Keys.pension_adj_timecard_header_id AS positive_timecard_header_id,
                     tcb_wcomp.wc_code_id,
                     tcb_wcomp.wc_state_id,
                     tcb_wcomp.schedule_occupation_id,
                     tcb_wcomp.work_date,
                     tcb_wcomp.work_state,
                     tcb_wcomp.is_flat,
                     tcb_wcomp.amount_billed_on,
                     tcb_wcomp.taxable_amount,
                     tcb_wcomp.tax_rate,
                     tcb_wcomp.calc_by,
                     tcb_wcomp.amount,
                     tcb_wcomp.description,
                     tcb_wcomp.country,
                     tcb_wcomp.state,
                     tcb_wcomp.client_prod_job_num_id,
                     tcb_wcomp.tk1_val_fringe,
                     tcb_wcomp.tk1_val,
                     tcb_wcomp.tk2_val,
                     tcb_wcomp.tk3_val,
                     tcb_wcomp.tk4_val,
                     tcb_wcomp.tk5_val,
                     tcb_wcomp.tk6_val,
                     tcb_wcomp.tk7_val,
                     tcb_wcomp.tk8_val,
                     tcb_wcomp.tk9_val,
                     tcb_wcomp.tk10_val,
                     tcb_wcomp.tk_work_state,
                     0 AS Is_Deleted,
                     0 AS Update_Count,
                     GETDATE() AS Created_On,
                     GETDATE() AS Updated_On,
                     @P_User_Id AS Updated_By,
                     NULL AS Temp_Id
          FROM       Capspay.Tc_Timecard_Billing_Workers_Comp tcb_wcomp
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcb_wcomp.timecard_header_id
                                                       AND tch.is_deleted = 0
          INNER JOIN #tmp_all_keys ON #tmp_All_Keys.orig_timecard_header_id = tch.timecard_header_id
          WHERE      tcb_wcomp.is_deleted = 0
                     AND is_negative = 0

          INSERT INTO Capspay.Tc_Timecard_Billing_Workers_Comp
                      (timecard_header_id,
                       wc_code_id,
                       wc_state_id,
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
                       is_deleted,
                       update_count,
                       created_on,
                       updated_on,
                       updated_by,
                       temp_id)
          SELECT     #tmp_All_Keys.pension_adj_timecard_header_id,
                     tcb_wcomp.wc_code_id,
                     tcb_wcomp.wc_state_id,
                     tcb_wcomp.schedule_occupation_id,
                     tcb_wcomp.work_date,
                     tcb_wcomp.work_state,
                     tcb_wcomp.is_flat,
                     -tcb_wcomp.amount_billed_on,
                     -tcb_wcomp.taxable_amount,
                     -tcb_wcomp.tax_rate,
                     tcb_wcomp.calc_by,
                     -tcb_wcomp.amount,
                     tcb_wcomp.description,
                     tcb_wcomp.country,
                     tcb_wcomp.state,
                     tcb_wcomp.client_prod_job_num_id,
                     tcb_wcomp.tk1_val_fringe,
                     tcb_wcomp.tk1_val,
                     tcb_wcomp.tk2_val,
                     tcb_wcomp.tk3_val,
                     tcb_wcomp.tk4_val,
                     tcb_wcomp.tk5_val,
                     tcb_wcomp.tk6_val,
                     tcb_wcomp.tk7_val,
                     tcb_wcomp.tk8_val,
                     tcb_wcomp.tk9_val,
                     tcb_wcomp.tk10_val,
                     tcb_wcomp.tk_work_state,
                     0 AS Is_Deleted,
                     0 AS Update_Count,
                     GETDATE() AS Created_On,
                     GETDATE() AS Updated_On,
                     @P_User_Id AS Updated_By,
                     NULL AS Temp_Id
          FROM       Capspay.Tc_Timecard_Billing_Workers_Comp tcb_wcomp
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcb_wcomp.timecard_header_id
                                                       AND tch.is_deleted = 0
          INNER JOIN #tmp_all_keys ON #tmp_All_Keys.orig_timecard_header_id = tch.timecard_header_id
          WHERE      tcb_wcomp.is_deleted = 0
                     AND is_negative = 1

		/*below update command is to fix the nulls in tk1_val_fringe - #8090*/
		UPDATE tcf SET tcf.Tk1_Val_Fringe=tcf.Tk1_Val
		FROM CapsPay.Ps_Pay_Sheet ps
		JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted=0
		JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id AND tcha.Is_Deleted=0
		JOIN CapsPay.Tc_Fringe tcf ON tcf.Timecard_Header_Id = tch.Timecard_Header_Id AND tcf.Is_Deleted=0
		WHERE tcha.Is_Negative_Adjustment=0 AND ps.Is_Deleted=0 AND ps.Invoice_Group_Id=@P_Invoice_Group_Id
		AND tcf.Tk1_Val_Fringe IS NULL AND tcf.Tk1_Val IS NOT NULL

          -------------------------Updating Invoice---------------------------------------
          --------------------------------------------------------------------------------
          -- update totals
          UPDATE invg
          SET    invg.Net_Amount = a.netamount,
                 invg.Check_Count = a.checkscount
          FROM   CapsPay.Pr_Invoice_Group invg
                 JOIN (SELECT          isnull(SUM(Ps.net_amount), 0.00) AS netAmount,
                                       ps.invoice_group_id,
                                       COALESCE(COUNT(*)
                                                + SUM(COALESCE(Pp.is_sep_expense, 0)), 0) AS checksCount
                       FROM            CapsPay.Ps_Pay_Sheet ps
                       LEFT OUTER JOIN CapsPay.Ps_Payment pp ON pp.pay_sheet_id = ps.pay_sheet_id
                                                                AND pp.is_deleted = 0
                                                                AND pp.is_sep_expense = 1
                                                                AND pp.amount >= 0
                                                                --AND pp.payment_status != 'V'
                       WHERE           ps.is_deleted = 0
                                       AND ps.invoice_group_id = @P_Invoice_Group_Id
                                       AND Ps.net_amount >= 0
                       GROUP           BY
                        ps.invoice_group_id) AS a ON a.invoice_group_id = invg.invoice_group_id
                                                     AND invg.is_deleted = 0
                                                     AND invg.invoice_group_id = @P_Invoice_Group_Id;

          SELECT invoice_group_id,
                 SUM(ISNULL(pay_amount, 0)) AS Pay_amount,
                 invoice_id
          INTO   #tmp_invoicetotals
          FROM   (SELECT     invg.invoice_group_id,
                             tcg.g_gross AS Pay_amount,
                             inv.invoice_id
                  FROM       CapsPay.Pr_Invoice_Group invg
                  INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = invg.invoice_group_id
                                                       AND inv.is_deleted = 0
                  INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                    AND pb.is_deleted = 0
                  INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                               AND tch.is_deleted = 0
                  INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                              AND tcg.is_deleted = 0
                  WHERE      invg.is_deleted = 0
                             AND invg.invoice_group_id = @P_Invoice_Group_Id
                  UNION ALL
                  -- Expenses
                  SELECT     invg.invoice_group_id,
                             tce.expense_amount AS Expense_pay_amount,
                             inv.invoice_id
                  FROM       CapsPay.Pr_Invoice_Group invg
                  INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = invg.invoice_group_id
                                                       AND inv.is_deleted = 0
                  INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                    AND pb.is_deleted = 0
                  INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                               AND tch.is_deleted = 0
                                                               AND tch.timecard_type_id != 5
                  INNER JOIN CapsPay.vw_tc_expense tce ON tce.timecard_header_id = tch.timecard_header_id
                                                       AND tce.is_deleted = 0
                  WHERE      invg.is_deleted = 0
                             AND invg.invoice_group_id = @P_Invoice_Group_Id
                  UNION ALL
                  --Other Pay
                  SELECT     invg.invoice_group_id,
                             tco.other_pay_total_gross AS Other_pay_amount,
                             inv.invoice_id
                  FROM       CapsPay.Pr_Invoice_Group invg
                  LEFT JOIN  Capspay.Pr_Invoice inv ON inv.invoice_group_id = invg.invoice_group_id
                                                       AND inv.is_deleted = 0
                  INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                    AND pb.is_deleted = 0
                  INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                               AND tch.is_deleted = 0
                                                               AND tch.timecard_type_id != 5
                  INNER JOIN CapsPay.vw_Tc_Other_Pay tco ON tco.timecard_header_id = tch.timecard_header_id
                                                         AND tco.is_deleted = 0
                  WHERE      invg.is_deleted = 0
                             AND invg.invoice_group_id = @P_Invoice_Group_Id
                  UNION ALL
                  -- Fringes
                  SELECT     invg.invoice_group_id,
                             tcf.fringe_amount AS Pay_amount,
                             inv.invoice_id
                  FROM       CapsPay.Pr_Invoice_Group invg
                  INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = invg.invoice_group_id
                                                       AND inv.is_deleted = 0
                  INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                    AND pb.is_deleted = 0
                  INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                               AND tch.is_deleted = 0
                  INNER JOIN Capspay.Tc_Fringe tcf ON tcf.timecard_header_id = tch.timecard_header_id
                                                      AND tcf.is_deleted = 0
                  INNER JOIN Capspay.Fr_Fringe_Line frl ON frl.fr_fringe_line_id = tcf.fr_fringe_line_id AND frl.Is_Info_Only=0
                                                           --AND Frl.is_deleted = 0
                                                           /*removed is_deleted=0, because used fringe lines deleted */
                                                           AND frl.is_bill_to_client = 1
                  WHERE      invg.is_deleted = 0
                             AND invg.invoice_group_id = @P_Invoice_Group_Id
                  UNION ALL
                  -- Billing
                  SELECT     invg.invoice_group_id,
                             tcb.amount AS Pay_amount,
                             inv.invoice_id
                  FROM       CapsPay.Pr_Invoice_Group invg
                  INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = invg.invoice_group_id
                                                       AND inv.is_deleted = 0
                  INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                    AND pb.is_deleted = 0
                  INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                               AND tch.is_deleted = 0
                  INNER JOIN Capspay.Vw_Timecard_Billing tcb ON tcb.timecard_header_id = tch.timecard_header_id
                                                                AND tcb.is_deleted = 0
                  WHERE      invg.is_deleted = 0
                             AND invg.invoice_group_id = @P_Invoice_Group_Id
                  UNION ALL
                  -- batch fees
                  SELECT     invg.invoice_group_id,
                             pb_billing.amount AS Pay_amount,
                             inv.invoice_id
                  FROM       CapsPay.Pr_Invoice_Group invg
                  INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = invg.invoice_group_id
                                                       AND inv.is_deleted = 0
                  INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                    AND pb.is_deleted = 0
                  INNER JOIN Capspay.Pa_Batch_Billing pb_billing ON pb_billing.batch_id = pb.batch_id
                                                                    AND pb_billing.is_deleted = 0
                  WHERE      invg.is_deleted = 0
                             AND invg.invoice_group_id = @P_Invoice_Group_Id) AS ac
          GROUP  BY
            ac.invoice_group_id,
            ac.invoice_id;

          -- Update Invoice Amount
          UPDATE invg
          SET    invg.Invoice_Amount = invt.pay_amount
          FROM   CapsPay.Pr_Invoice_Group invg
                 JOIN (SELECT invoice_group_id,
                              SUM(pay_amount) AS pay_amount
                       FROM   #tmp_invoicetotals
                       GROUP  BY
                        invoice_group_id) AS invt ON invg.invoice_group_id = invt.invoice_group_id;

          -- Update Invoice Balance 
          UPDATE inv
          SET    inv.invoice_balance = invt.pay_amount
          FROM   CapsPay.Pr_Invoice inv
                 JOIN #tmp_invoicetotals invt ON inv.invoice_id = invt.invoice_id;
      --------------------------------------------------------------------------------
      --------------------------------------------------------------------------------
/*consolidate payment lines*/
EXEC CapsPay.usp_consolidate_billing_fee_payment_line_by_Invoice_group @P_Invoice_Group_Id

EXEC CapsPay.usp_update_invoice_total @P_Invoice_Group_Id

EXEC CapsPay.usp_update_invoice_net @P_Invoice_Group_Id;

      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END 
GO