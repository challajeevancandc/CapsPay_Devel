SET Ansi_nulls ON

Go

SET Quoted_identifier ON

Go

DROP PROCEDURE [CapsPay].[usp_reissue_check_pay_sheets]

Go

CREATE PROCEDURE [CapsPay].[usp_reissue_check_pay_sheets] (@P_Invoice_Group_Id BIGINT,
                                                           @P_Pay_Date         DATE,
                                                           @P_User_Id          INT)
AS
    SET Nocount ON;

  BEGIN
      IF @P_Invoice_Group_Id IS NULL
          OR @P_User_Id IS NULL
        RETURN;

      BEGIN Try
          SELECT     DISTINCT
                     pb.batch_id AS reissue_batch_id,
                     pb_orig.batch_id AS orig_batch_id,
                     NULL AS reissue_pay_sheet_id,
                     tch_Orig.pay_sheet_id AS orig_pay_sheet_id
          INTO       #tmp_keys
          FROM       Capspay.Pr_Invoice inv
          INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                       AND tch.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch_Orig ON tch_orig.timecard_header_id = tch.timecard_header_adjusted_from_id
                                                            AND tch_orig.is_deleted = 0
          INNER JOIN Capspay.Pa_Batch pb_orig ON pb_orig.batch_id = tch_Orig.batch_id
                                                 AND pb_orig.is_deleted = 0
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
                       is_paper_less)
          SELECT @P_Invoice_Group_Id,
                 eor_employee_id,
                 employee_type_id,
                 NULL AS pay_sheet_reprint_id,
                 @P_Pay_Date AS pay_date,
                 state_w4_effective_date,
                 YEAR(@P_Pay_Date) AS pay_year,
                 YEAR(@P_Pay_Date)
                 + format(MONTH(@P_Pay_Date), '00') AS pay_year_month,
                 YEAR(@P_Pay_Date)
                 + DATEPART(Dd, @P_Pay_Date) AS pay_period_d,
                 YEAR(@P_Pay_Date)
                 + DATEPART(Wk, @P_Pay_Date) AS pay_period_w,
                 YEAR(@P_Pay_Date)
                 + FLOOR(DATEPART(Wk, @P_Pay_Date) / 2) + DATEPART(Wk, @P_Pay_Date) % 2 AS pay_period_bw,
                 YEAR(@P_Pay_Date) + CASE WHEN DATEPART(Dd, @P_Pay_Date) <= 15 THEN ((DATEPART(Mm, @P_Pay_Date) * 2) - 1) ELSE (DATEPART(Mm, @P_Pay_Date) * 2) END AS pay_period_sm,
                 YEAR(@P_Pay_Date)
                 + format(MONTH(@P_Pay_Date), '00') AS pay_period_m,
                 YEAR(@P_Pay_Date)
                 + DATEPART(Qq, @P_Pay_Date) AS pay_period_q,
                 YEAR(@P_Pay_Date) + CASE WHEN DATEPART(Mm, @P_Pay_Date) < 7 THEN 1 ELSE 2 END AS pay_period_sa,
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
                 -net_amount,
                 NULL AS expense_check_number,
                 NULL AS check_number,
                 0 AS is_error,
                 0 AS is_deleted,
                 0 AS update_count,
                 GETDATE() AS created_on,
                 GETDATE() AS updated_on,
                 @P_User_Id AS updated_by,
                 NULL AS is_paper_less
          FROM   Capspay.Ps_Pay_Sheet ps
          JOIN   #tmp_keys ON #tmp_Keys.orig_pay_sheet_id = ps.pay_sheet_id
          WHERE  ps.is_deleted = 0

          UPDATE #tmp_keys
          SET    reissue_pay_sheet_id = tch.pay_sheet_id
          FROM   Capspay.Pr_Invoice inv
                 INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                 INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                              AND tch.is_deleted = 0
          WHERE  inv.invoice_group_id = @P_Invoice_Group_Id
                 AND inv.is_deleted = 0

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
          SELECT     #tmp_Keys.reissue_pay_sheet_id,
                     bank_id,
                     pp.ps_payment_id AS ps_payment_void_from_id,
                     NULL AS ps_payment_reissue_from_id,
                     'C' AS payment_type,
                     is_sep_expense,
                     'V' AS payment_status,
                     payment_number,
                     -amount,
                     check_number,
                     NULL AS bank_name,
                     NULL AS bank_route,
                     NULL AS acct_type,
                     NULL AS bank_acct,
                     -limit_amount,
                     NULL AS memo_line,
                     0 AS is_deleted,
                     0 AS update_count,
                     GETDATE() AS created_on,
                     NULL AS cleared_datetime,
                     GETDATE() AS updated_on,
                     @P_User_Id AS updated_by,
                     timecard_header_void_id
          FROM       Capspay.Ps_Payment pp
          INNER JOIN #tmp_keys ON #tmp_Keys.orig_pay_sheet_id = pp.pay_sheet_id
          WHERE      pp.is_deleted = 0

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
          SELECT     #tmp_Keys.reissue_pay_sheet_id,
                     bank_id,
                     NULL AS ps_payment_void_from_id,
                     pp.ps_payment_id AS ps_payment_reissue_from_id,
                     'C' AS payment_type,
                     is_sep_expense,
                     NULL AS payment_status,
                     payment_number,
                     amount,
                     NULL AS check_number,
                     NULL AS bank_name,
                     NULL AS bank_route,
                     NULL AS acct_type,
                     NULL AS bank_acct,
                     limit_amount,
                     NULL AS memo_line,
                     0 AS is_deleted,
                     0 AS update_count,
                     GETDATE() AS created_on,
                     NULL AS cleared_datetime,
                     GETDATE() AS updated_on,
                     @P_User_Id AS updated_by,
                     timecard_header_void_id
          FROM       Capspay.Ps_Payment pp
          INNER JOIN #tmp_keys ON #tmp_Keys.orig_pay_sheet_id = pp.pay_sheet_id
          WHERE      pp.is_deleted = 0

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
          SELECT     #tmp_Keys.reissue_pay_sheet_id,
                     NULL AS eor_employee_garnishment_id,
                     NULL AS eor_employee_minor_trust_fund_id,
                     deduction_date,
                     -amount,
                     calc_by,
                     -amount_calculated_on,
                     is_not_taken,
                     0 AS is_deleted,
                     0 AS update_count,
                     GETDATE() AS created_on,
                     GETDATE() AS updated_on,
                     @P_User_Id AS updated_by
          FROM       Capspay.Ps_Deduction pd
          INNER JOIN #tmp_keys ON #tmp_Keys.orig_pay_sheet_id = pd.pay_sheet_id
          WHERE      pd.is_deleted = 0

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
          SELECT     #tmp_Keys.reissue_pay_sheet_id,
                     NULL AS eor_employee_garnishment_id,
                     NULL AS eor_employee_minor_trust_fund_id,
                     deduction_date,
                     amount,
                     calc_by,
                     amount_calculated_on,
                     is_not_taken,
                     0 AS is_deleted,
                     0 AS update_count,
                     GETDATE() AS created_on,
                     GETDATE() AS updated_on,
                     @P_User_Id AS updated_by
          FROM       Capspay.Ps_Deduction pd
          INNER JOIN #tmp_keys ON #tmp_Keys.orig_pay_sheet_id = pd.pay_sheet_id
          WHERE      pd.is_deleted = 0;
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

Go 
