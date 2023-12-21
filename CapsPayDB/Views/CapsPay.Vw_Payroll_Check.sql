SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

CREATE VIEW [CapsPay].[Vw_Payroll_Check]
AS
  SELECT ig.eor_id,
         eor.corp_name,
         ig.invoice_group_id,
         inv.invoice_num,
         ba.batch_id,
         ps.pay_date,
         ps.check_number,
         SUM(tcg.g_gross) AS amount,
         SUBSTRING(concat('gross_pay', SPACE(20)), 1, 20) AS record_type,
         1 AS Invoice,
         1 AS Paycheck,
         ig.is_sent_to_accounting,
		 inv.invoice_id
  FROM   Capspay.Pr_Invoice_Group ig (NOLOCK)
  JOIN   Capspay.Pr_Invoice inv (NOLOCK) ON ig.invoice_group_id = inv.invoice_group_id
                                   AND ig.is_deleted = 0
                                   AND inv.is_deleted = 0
  JOIN   Capspay.Pa_Batch ba (NOLOCK) ON inv.invoice_id = ba.invoice_id
                                AND ba.is_deleted = 0
  JOIN   Capspay.Tc_Timecard_Header tch (NOLOCK) ON tch.batch_id = ba.batch_id
                                           AND tch.is_deleted = 0
  JOIN   Capspay.Ps_Pay_Sheet ps (NOLOCK) ON tch.pay_sheet_id = ps.pay_sheet_id
                                    AND ps.is_deleted = 0
  JOIN   Capspay.Tc_Timecard_Gross tcg (NOLOCK) ON tch.timecard_header_id = tcg.timecard_header_id
                                          AND tcg.is_deleted = 0
  JOIN   Capspay.Pr_Pay_Type pt (NOLOCK) ON pt.pay_type_id = tcg.pay_type_id
                                   AND pt.is_deleted = 0
  JOIN   Capspay.Aa_Eor eor (NOLOCK) ON ig.eor_id = eor.eor_id
                               AND ig.is_deleted = 0
  GROUP  BY
    eor.corp_name,
    ig.eor_id,
    ig.invoice_group_id,
    inv.invoice_num,
    ba.batch_id,
    ps.check_number,
    ps.pay_date,
    ig.is_sent_to_accounting,
	inv.invoice_id
  UNION ALL
  SELECT ig.eor_id,
         eor.corp_name,
         ig.invoice_group_id,
         CONVERT(BIGINT, -1) AS invoice_num,
         CONVERT(BIGINT, -1) AS batch_id,
         ps.pay_date,
         ps.check_number,
         -SUM(chk.amount) AS amount,
         SUBSTRING(concat('net_pay', SPACE(20)), 1, 20) AS record_type,
         1 AS Invoice,
         1 AS Paycheck,
         ig.is_sent_to_accounting,
		 CONVERT(BIGINT, -1) AS invoice_id
  FROM   Capspay.Pr_Invoice_Group ig (NOLOCK)
  --  JOIN   Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
  --                                   AND ig.is_deleted = 0
  --                                   AND inv.is_deleted = 0
  --  JOIN   CapsPay.Pa_batch ba on inv.invoice_id = ba.invoice_id
  --								   AND ba.is_deleted = 0
  JOIN   Capspay.Ps_Pay_Sheet ps  (NOLOCK) ON ig.invoice_group_id = ps.invoice_group_id
                                    AND ps.is_deleted = 0
  JOIN   Capspay.Ps_Payment chk (NOLOCK) ON ps.pay_sheet_id = chk.pay_sheet_id
                                   AND chk.is_deleted = 0
                                   AND chk.check_number IS NOT NULL
  JOIN   Capspay.Aa_Eor eor (NOLOCK) ON ig.eor_id = eor.eor_id
                               AND ig.is_deleted = 0
  GROUP  BY
    eor.corp_name,
    ig.eor_id,
    ig.invoice_group_id,
    ps.check_number,
    chk.check_number,
    ps.pay_date,
    ig.is_sent_to_accounting
  UNION ALL
  SELECT ig.eor_id,
         eor.corp_name,
         ig.invoice_group_id,
         inv.invoice_num,
         ba.batch_id,
         ps.pay_date,
         ps.check_number,
         SUM(tcg.expense_amount) AS amount,
         SUBSTRING(concat('expense_pay', SPACE(20)), 1, 20) AS record_type,
         1 AS Invoice,
         1 AS Paycheck,
         ig.is_sent_to_accounting,
		 inv.invoice_id
  FROM   Capspay.Pr_Invoice_Group ig (NOLOCK)
  JOIN   Capspay.Pr_Invoice inv (NOLOCK) ON ig.invoice_group_id = inv.invoice_group_id
                                   AND ig.is_deleted = 0
                                   AND inv.is_deleted = 0
  JOIN   Capspay.Pa_Batch ba (NOLOCK) ON inv.invoice_id = ba.invoice_id
                                AND ba.is_deleted = 0
  JOIN   Capspay.Tc_Timecard_Header tch (NOLOCK) ON tch.batch_id = ba.batch_id
                                           AND tch.is_deleted = 0 AND tch.Timecard_Type_Id <> 5 -- #17409, exclude HRC timecard Tc_Expenses
  JOIN   Capspay.Ps_Pay_Sheet ps (NOLOCK) ON tch.pay_sheet_id = ps.pay_sheet_id
                                    AND ps.is_deleted = 0
  JOIN   Capspay.Tc_Expense tcg (NOLOCK) ON tch.timecard_header_id = tcg.timecard_header_id
                                   AND tcg.is_deleted = 0
  JOIN   Capspay.Pr_Pay_Type pt (NOLOCK) ON pt.pay_type_id = tcg.pay_type_id
                                   AND pt.is_deleted = 0
  JOIN   Capspay.Aa_Eor eor (NOLOCK) ON ig.eor_id = eor.eor_id
                               AND ig.is_deleted = 0
  GROUP  BY
    eor.corp_name,
    ig.eor_id,
    ig.invoice_group_id,
    inv.invoice_num,
    ba.batch_id,
    ps.pay_date,
    ps.check_number,
    ps.pay_date,
    ig.is_sent_to_accounting,
	inv.invoice_id
  UNION ALL
  SELECT ig.eor_id,
         eor.corp_name,
         ig.invoice_group_id,
         inv.invoice_num,
         ba.batch_id,
         ps.pay_date,
         ps.check_number,
         SUM(tcg.other_pay_total_gross) AS amount,
         SUBSTRING(concat('other_pay', SPACE(20)), 1, 20) AS record_type,
         1 AS Invoice,
         1 AS Paycheck,
         ig.is_sent_to_accounting,
		 inv.invoice_id
  FROM   Capspay.Pr_Invoice_Group ig (NOLOCK)
  JOIN   Capspay.Pr_Invoice inv (NOLOCK) ON ig.invoice_group_id = inv.invoice_group_id
                                   AND ig.is_deleted = 0
                                   AND inv.is_deleted = 0
  JOIN   Capspay.Pa_Batch ba (NOLOCK) ON inv.invoice_id = ba.invoice_id
                                AND ba.is_deleted = 0
  JOIN   Capspay.Tc_Timecard_Header tch (NOLOCK) ON tch.batch_id = ba.batch_id
                                           AND tch.is_deleted = 0
  JOIN   Capspay.Ps_Pay_Sheet ps (NOLOCK) ON tch.pay_sheet_id = ps.pay_sheet_id
                                    AND ps.is_deleted = 0
  JOIN   Capspay.Tc_Other_Pay tcg (NOLOCK) ON tch.timecard_header_id = tcg.timecard_header_id
                                     AND tcg.is_deleted = 0
  JOIN   Capspay.Pr_Pay_Type pt (NOLOCK) ON pt.pay_type_id = tcg.pay_type_id
                                   AND pt.is_deleted = 0
  JOIN   Capspay.Aa_Eor eor (NOLOCK) ON ig.eor_id = eor.eor_id
                               AND ig.is_deleted = 0
  GROUP  BY
    eor.corp_name,
    ig.eor_id,
    ig.invoice_group_id,
    inv.invoice_num,
    ba.batch_id,
    ps.check_number,
    ps.pay_date,
    ig.is_sent_to_accounting,
	inv.invoice_id
  UNION ALL
  SELECT ig.eor_id,
         eor.corp_name,
         ig.invoice_group_id,
         inv.invoice_num,
         ba.batch_id,
         ps.pay_date,
         ps.check_number,
         -SUM(tax.amount) AS amount,
         SUBSTRING(concat(tt.description, SPACE(20)), 1, 20) AS record_type,
         0 AS Invoice,
         1 AS Paycheck,
         ig.is_sent_to_accounting,
		 inv.invoice_id
  FROM   Capspay.Pr_Invoice_Group ig (NOLOCK)
  JOIN   Capspay.Pr_Invoice inv (NOLOCK) ON ig.invoice_group_id = inv.invoice_group_id
                                   AND ig.is_deleted = 0
                                   AND inv.is_deleted = 0
  JOIN   Capspay.Pa_Batch ba (NOLOCK) ON inv.invoice_id = ba.invoice_id
                                AND ba.is_deleted = 0
  JOIN   Capspay.Tc_Timecard_Header tch (NOLOCK) ON tch.batch_id = ba.batch_id
                                           AND tch.is_deleted = 0
  JOIN   Capspay.Ps_Pay_Sheet ps (NOLOCK) ON tch.pay_sheet_id = ps.pay_sheet_id
                                    AND ps.is_deleted = 0
  JOIN   Capspay.Ps_Eor_Tax tax (NOLOCK) ON tch.timecard_header_id = tax.timecard_header_id
                                   AND tax.is_deleted = 0
  JOIN   Capspay.Pr_Tax_Type tt (NOLOCK) ON tax.tax_type_id = tt.tax_type_id
                                   AND tt.is_employer = 0
  JOIN   Capspay.Aa_Eor eor (NOLOCK) ON ig.eor_id = eor.eor_id
                               AND ig.is_deleted = 0
  GROUP  BY
    eor.corp_name,
    ig.eor_id,
    ig.invoice_group_id,
    inv.invoice_num,
    ba.batch_id,
    ps.check_number,
    tt.description,
    ps.pay_date,
    ig.is_sent_to_accounting,
	inv.invoice_id
  UNION ALL
  SELECT ig.eor_id,
         eor.corp_name,
         ig.invoice_group_id,
         inv.invoice_num,
         ba.batch_id,
         ps.pay_date,
         ps.check_number,
         -SUM(d.amount) AS amount,
         SUBSTRING(concat(dt.description, SPACE(20)), 1, 20) AS record_type,
         0 AS Invoice,
         1 AS Paycheck,
         ig.is_sent_to_accounting,
		 inv.invoice_id
  FROM   Capspay.Pr_Invoice_Group ig (NOLOCK)
  JOIN   Capspay.Pr_Invoice inv (NOLOCK) ON ig.invoice_group_id = inv.invoice_group_id
                                   AND ig.is_deleted = 0
                                   AND inv.is_deleted = 0
  JOIN   Capspay.Pa_Batch ba (NOLOCK) ON inv.invoice_id = ba.invoice_id
                                AND ba.is_deleted = 0
  JOIN   Capspay.Tc_Timecard_Header tch (NOLOCK) ON tch.batch_id = ba.batch_id
                                           AND tch.is_deleted = 0
  JOIN   Capspay.Ps_Pay_Sheet ps (NOLOCK) ON tch.pay_sheet_id = ps.pay_sheet_id
                                    AND ps.is_deleted = 0
  JOIN   Capspay.Tc_Timecard_Deduction d (NOLOCK) ON tch.timecard_header_id = d.timecard_header_id
                                            AND d.is_deleted = 0
  JOIN   Capspay.Pr_Deduction_Type dt (NOLOCK) ON d.deduction_type_id = dt.deduction_type_id
                                         AND dt.is_deleted = 0
  JOIN   Capspay.Aa_Eor eor (NOLOCK) ON ig.eor_id = eor.eor_id
                               AND ig.is_deleted = 0
  GROUP  BY
    eor.corp_name,
    ig.eor_id,
    ig.invoice_group_id,
    inv.invoice_num,
    ba.batch_id,
    ps.check_number,
    dt.description,
    ps.pay_date,
    ig.is_sent_to_accounting,
	inv.invoice_id
  UNION ALL
  SELECT ig.eor_id,
         eor.corp_name,
         ig.invoice_group_id,
         inv.invoice_num,
         -1 AS batch_id,
         ps.pay_date,
         ps.check_number,
         -SUM(d.amount) AS amount,
         SUBSTRING(concat('paysheet_deduction', SPACE(20)), 1, 20) AS record_type,
         0 AS Invoice,
         1 AS Paycheck,
         ig.is_sent_to_accounting,
		 inv.invoice_id
  FROM   Capspay.Pr_Invoice_Group ig (NOLOCK)
  JOIN   Capspay.Pr_Invoice inv (NOLOCK) ON ig.invoice_group_id = inv.invoice_group_id
                                   AND ig.is_deleted = 0
                                   AND inv.is_deleted = 0
  JOIN   Capspay.Ps_Pay_Sheet ps (NOLOCK) ON ig.invoice_group_id = ps.invoice_group_id
                                    AND ps.is_deleted = 0
  JOIN   Capspay.Ps_Deduction d (NOLOCK) ON ps.pay_sheet_id = d.pay_sheet_id
                                   AND d.is_deleted = 0
  JOIN   Capspay.Aa_Eor eor (NOLOCK) ON ig.eor_id = eor.eor_id
                               AND ig.is_deleted = 0
  GROUP  BY
    eor.corp_name,
    ig.eor_id,
    ig.invoice_group_id,
    inv.invoice_num,
	inv.invoice_id,
    ps.check_number,
    ps.pay_date,
    ig.is_sent_to_accounting

GO
