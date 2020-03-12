CREATE PROCEDURE CapsPay.usp_consolidate_billing_fee_payment_line_by_Invoice_group
(@P_Invoice_Group_Id BIGINT)
AS
BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;
BEGIN TRY
                --------------------------------------------------------------------------------------------------
                /*#6636 changes to consolidate payment lines(tk - tracking keys)*/
                IF OBJECT_ID('tempdb..#tmp') IS NOT NULL
                  DROP TABLE #tmp

                SELECT     ft.rate_type,
                           tch.eor_employee_id,ISNULL(tcha.Is_Negative_Adjustment,0) AS Is_Negative_Adjustment,
                           tcbf.*
                INTO       #tmp
                FROM       CapsPay.Ps_Pay_Sheet ps
                INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                             AND tch.is_deleted = 0
                INNER JOIN CapsPay.Tc_Timecard_Billing_Fee tcbf ON tcbf.timecard_header_id = tch.timecard_header_id
                                                                   AND tcbf.is_deleted = 0
                INNER JOIN CapsPay.Cf_Fee_Type ft ON ft.fee_type_id = tcbf.fee_type_id
                                                     AND ft.is_deleted = 0
                LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id AND tcha.Is_Deleted=0
				WHERE      ps.invoice_group_id = @P_Invoice_Group_Id
                           AND ps.is_deleted = 0
                           AND isnull(ft.rate_type, '') != 'Percent'

                IF OBJECT_ID('tempdb..#tmp_keys') IS NOT NULL
                  DROP TABLE #tmp_keys

                SELECT rate_type,
                       eor_employee_id,Is_Negative_Adjustment,
                       fee_type_id,/*
                       wc_code_id,
                       wc_state_id,
                       fr_fringe_line_id,
                       line_type,
                       schedule_occupation_id,
                       work_date,
                       work_state,
                       description,
                       country,
                       state,
                       client_prod_job_num_id,*/
                       MIN(timecard_billing_fee_id) AS Timecard_Billing_Fee_Id
                INTO   #tmp_keys
                FROM   #tmp
                GROUP  BY
                  rate_type,
                  eor_employee_id,Is_Negative_Adjustment,
                  fee_type_id/*,
                  wc_code_id,
                  wc_state_id,
                  fr_fringe_line_id,
                  line_type,
                  schedule_occupation_id,
                  work_date,
                  work_state,
                  description,
                  country,
                  state,
                  client_prod_job_num_id*/

                IF OBJECT_ID('tempdb..#tmp_amounts') IS NOT NULL
                  DROP TABLE #tmp_amounts

                SELECT rate_type,
                       eor_employee_id,Is_Negative_Adjustment,
                       fee_type_id,/*
                       wc_code_id,
                       wc_state_id,
                       fr_fringe_line_id,
                       line_type,
                       schedule_occupation_id,
                       work_date,
                       work_state,
                       description,
                       country,
                       state,
                       client_prod_job_num_id,*/
                       SUM(amount_billed_on) AS Amount_Billed_On,
                       SUM(taxable_amount) AS Taxable_Amount,
                       SUM(amount) AS Amount
                INTO   #tmp_amounts
                FROM   #tmp
                GROUP  BY
                  rate_type,
                  eor_employee_id,Is_Negative_Adjustment,
                  fee_type_id/*,
                  wc_code_id,
                  wc_state_id,
                  fr_fringe_line_id,
                  line_type,
                  schedule_occupation_id,
                  work_date,
                  work_state,
                  description,
                  country,
                  state,
                  client_prod_job_num_id*/

                IF OBJECT_ID('tempdb..#tmp_consolidate') IS NOT NULL
                  DROP TABLE #tmp_consolidate

                SELECT     tk.*,
                           ta.amount_billed_on,
                           ta.taxable_amount,
                           ta.amount
                INTO       #tmp_consolidate
                FROM       #tmp_keys tk
                INNER JOIN #tmp_amounts ta ON isnull(ta.rate_type, '') = isnull(tk.rate_type, '')
                                              AND isnull(ta.eor_employee_id, 0) = isnull(tk.eor_employee_id, 0)
                                              AND isnull(ta.fee_type_id, 0) = isnull(tk.fee_type_id, 0)
											  AND ta.Is_Negative_Adjustment = tk.Is_Negative_Adjustment
                                              /*AND isnull(ta.wc_code_id, 0) = isnull(tk.wc_code_id, 0)
                                              AND isnull(ta.wc_state_id, 0) = isnull(tk.wc_state_id, 0)
                                              AND isnull(ta.fr_fringe_line_id, 0) = isnull(tk.fr_fringe_line_id, 0)
                                              AND isnull(ta.line_type, '') = isnull(tk.line_type, '')
                                              AND isnull(ta.schedule_occupation_id, 0) = isnull(tk.schedule_occupation_id, 0)
                                              AND isnull(ta.work_date, '') = isnull(tk.work_date, '')
                                              AND isnull(ta.work_state, '') = isnull(tk.work_state, '')
                                              AND isnull(ta.description, '') = isnull(tk.description, '')
                                              AND isnull(ta.country, '') = isnull(tk.country, '')
                                              AND isnull(ta.state, '') = isnull(tk.state, '')
                                              AND isnull(ta.client_prod_job_num_id, 0) = isnull(tk.client_prod_job_num_id, 0)*/

                UPDATE tcbf
                SET    tcbf.Is_Deleted = 199
                FROM   CapsPay.Tc_Timecard_Billing_Fee tcbf
                WHERE  Timecard_Billing_Fee_Id IN (SELECT timecard_billing_fee_id
                                                   FROM   #tmp)

                INSERT INTO CapsPay.Tc_Timecard_Billing_Fee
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
                SELECT     t.timecard_header_id,
                           t.fee_type_id,
                           t.wc_code_id,
                           t.wc_state_id,
                           t.fr_fringe_line_id,
                           t.line_type,
                           t.schedule_occupation_id,
                           t.work_date,
                           t.work_state,
                           t.is_flat,
                           tc.amount_billed_on,
                           tc.taxable_amount,
                           t.tax_rate,
                           t.calc_by,
                           tc.amount,
                           t.description,
                           t.country,
                           t.state,
                           t.client_prod_job_num_id,
                           t.tk1_val_fringe,
                           t.tk1_val,
                           t.tk2_val,
                           t.tk3_val,
                           t.tk4_val,
                           t.tk5_val,
                           t.tk6_val,
                           t.tk7_val,
                           t.tk8_val,
                           t.tk9_val,
                           t.tk10_val,
                           t.tk_work_state,
                           0 AS Is_Deleted,
                           0 AS Update_Count,
                           GETDATE() AS Created_On,
                           GETDATE() AS Updated_On,
                           t.updated_by,
                           NULL AS Temp_Id
                FROM       #tmp_consolidate tc
                INNER JOIN #tmp t ON t.timecard_billing_fee_id = tc.timecard_billing_fee_id
                --------------------------------------------------------------------------------------------------
END TRY
BEGIN CATCH
THROW;
END CATCH
END