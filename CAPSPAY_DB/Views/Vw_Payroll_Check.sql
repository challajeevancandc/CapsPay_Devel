CREATE VIEW CapsPay.Vw_Payroll_Check
AS
-- SELECT * FROM Capspay.vw_payroll_check where check_number = 600402030
  SELECT ig.eor_id,
         ig.invoice_group_id,
         inv.invoice_num,
         ba.batch_id,
		 ps.check_number,
         SUM(tcg.g_gross) AS amount,
         SUBSTRING(concat('gross_pay', SPACE(20)), 1, 20) AS record_type,
         1 AS Invoice,
         1 AS Paycheck
  FROM   Capspay.Pr_Invoice_Group ig
  JOIN   Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                   AND ig.is_deleted = 0
                                   AND inv.is_deleted = 0
  JOIN   Capspay.Pa_Batch ba ON inv.invoice_id = ba.invoice_id
                                AND ba.is_deleted = 0
  JOIN   Capspay.Tc_Timecard_Header tch ON tch.batch_id = ba.batch_id
                                           AND tch.is_deleted = 0
  JOIN   CapsPay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
											AND ps.is_deleted = 0
  JOIN   Capspay.Tc_Timecard_Gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                          AND tcg.is_deleted = 0
  JOIN   Capspay.Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
                                   AND pt.is_deleted = 0
  GROUP  BY
    ig.eor_id,
    ig.invoice_group_id,
    inv.invoice_num,
    ba.batch_id,
	ps.check_number
  UNION ALL
  SELECT ig.eor_id,
         ig.invoice_group_id,
         MIN(inv.invoice_num) AS invoice_num,
         MIN(tch.batch_id) AS batch_id,
		 ps.check_number,
         -SUM(ps.Net_Amount) AS amount,
         SUBSTRING(concat('net_pay', SPACE(20)), 1, 20) AS record_type,
         1 AS Invoice,
         1 AS Paycheck
  FROM   Capspay.Pr_Invoice_Group ig
  JOIN   CapsPay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
											AND ps.is_deleted = 0
  JOIN   CapsPay.Tc_timecard_header tch on ps.pay_sheet_id = tch.pay_sheet_id
	AND tch.is_deleted = 0
  JOIN   CapsPay.pa_batch ba 
	on tch.batch_id = ba.batch_id
	AND ba.is_deleted = 0
  JOIN   Capspay.pr_invoice inv
	on ba.invoice_id = inv.invoice_id
	AND inv.is_deleted = 0
    GROUP  BY
    ig.eor_id,
    ig.invoice_group_id,
	ps.check_number
  UNION ALL
  SELECT ig.eor_id,
         ig.invoice_group_id,
         inv.invoice_num,
         ba.batch_id,
		 ps.check_number,
         SUM(tcg.expense_amount) AS amount,
         SUBSTRING(concat('expense_pay', SPACE(20)), 1, 20) AS record_type,
         1 AS Invoice,
         1 AS Paycheck
  FROM   Capspay.Pr_Invoice_Group ig
  JOIN   Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                   AND ig.is_deleted = 0
                                   AND inv.is_deleted = 0
  JOIN   Capspay.Pa_Batch ba ON inv.invoice_id = ba.invoice_id
                                AND ba.is_deleted = 0
  JOIN   Capspay.Tc_Timecard_Header tch ON tch.batch_id = ba.batch_id
                                           AND tch.is_deleted = 0
  JOIN   CapsPay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
											AND ps.is_deleted = 0
  JOIN   Capspay.Tc_Expense tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                   AND tch.is_deleted = 0
  JOIN   Capspay.Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
                                   AND pt.is_deleted = 0
  GROUP  BY
    ig.eor_id,
    ig.invoice_group_id,
    inv.invoice_num,
    ba.batch_id,
	ps.check_number
  UNION ALL
  SELECT ig.eor_id,
         ig.invoice_group_id,
         inv.invoice_num,
         ba.batch_id,
		 ps.check_number,
         SUM(tcg.other_pay_total_gross) AS amount,
         SUBSTRING(concat('other_pay', SPACE(20)), 1, 20) AS record_type,
         1 AS Invoice,
         1 AS Paycheck
  FROM   Capspay.Pr_Invoice_Group ig
  JOIN   Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                   AND ig.is_deleted = 0
                                   AND inv.is_deleted = 0
  JOIN   Capspay.Pa_Batch ba ON inv.invoice_id = ba.invoice_id
                                AND ba.is_deleted = 0
  JOIN   Capspay.Tc_Timecard_Header tch ON tch.batch_id = ba.batch_id
                                           AND tch.is_deleted = 0
  JOIN   CapsPay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
											AND ps.is_deleted = 0
  JOIN   Capspay.Tc_Other_Pay tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                     AND tch.is_deleted = 0
  JOIN   Capspay.Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
                                   AND pt.is_deleted = 0
  GROUP  BY
    ig.eor_id,
    ig.invoice_group_id,
    inv.invoice_num,
    ba.batch_id,
	ps.check_number
  UNION ALL
  SELECT ig.eor_id,
         ig.invoice_group_id,
         inv.invoice_num,
         ba.batch_id,
		 ps.check_number,
         -SUM(tax.amount) AS amount,
         SUBSTRING(concat(tt.description, SPACE(20)), 1, 20) AS record_type,
         0 AS Invoice,
         1 AS Paycheck
  FROM   Capspay.Pr_Invoice_Group ig
  JOIN   Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                   AND ig.is_deleted = 0
                                   AND inv.is_deleted = 0
  JOIN   Capspay.Pa_Batch ba ON inv.invoice_id = ba.invoice_id
                                AND ba.is_deleted = 0
  JOIN   Capspay.Tc_Timecard_Header tch ON tch.batch_id = ba.batch_id
                                           AND tch.is_deleted = 0
  JOIN   CapsPay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
											AND ps.is_deleted = 0
  JOIN   Capspay.Ps_Eor_Tax tax ON tch.timecard_header_id = tax.timecard_header_id
                                   AND tax.is_deleted = 0
  JOIN   Capspay.Pr_Tax_Type tt ON tax.tax_type_id = tt.tax_type_id
                                   AND tt.is_employer = 0
  GROUP  BY
    ig.eor_id,
    ig.invoice_group_id,
    inv.invoice_num,
    ba.batch_id,
	ps.check_number,
	tt.description
  UNION ALL
  SELECT ig.eor_id,
         ig.invoice_group_id,
         inv.invoice_num,
         ba.batch_id,
		 ps.check_number,
         -SUM(d.amount) AS amount,
         SUBSTRING(concat(dt.Description, SPACE(20)), 1, 20) AS record_type,
         0 AS Invoice,
         1 AS Paycheck
  FROM   Capspay.Pr_Invoice_Group ig
  JOIN   Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                   AND ig.is_deleted = 0
                                   AND inv.is_deleted = 0
  JOIN   Capspay.Pa_Batch ba ON inv.invoice_id = ba.invoice_id
                                AND ba.is_deleted = 0
  JOIN   Capspay.Tc_Timecard_Header tch ON tch.batch_id = ba.batch_id
                                           AND tch.is_deleted = 0
  JOIN   CapsPay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
											AND ps.is_deleted = 0
  JOIN   Capspay.Tc_Timecard_Deduction d ON tch.timecard_header_id = d.timecard_header_id
                                            AND d.is_deleted = 0
  JOIN   Capspay.Pr_Deduction_Type dt ON d.deduction_type_id = dt.deduction_type_id
                                         AND dt.is_deleted = 0
  GROUP  BY
    ig.eor_id,
    ig.invoice_group_id,
    inv.invoice_num,
    ba.batch_id,
	ps.check_number,
	dt.description
  UNION ALL
  SELECT ig.eor_id,
         ig.invoice_group_id,
         inv.invoice_num,
         ba.batch_id,
		 ps.check_number,
         -SUM(d.amount) AS amount,
         SUBSTRING(concat('paysheet_deduction', SPACE(20)), 1, 20) AS record_type,
         0 AS Invoice,
         1 AS Paycheck
  FROM   Capspay.Pr_Invoice_Group ig
  JOIN   Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                   AND ig.is_deleted = 0
                                   AND inv.is_deleted = 0
  JOIN   Capspay.Pa_Batch ba ON inv.invoice_id = ba.invoice_id
                                AND ba.is_deleted = 0
  JOIN   Capspay.Tc_Timecard_Header tch ON tch.batch_id = ba.batch_id
                                           AND tch.is_deleted = 0
  JOIN   CapsPay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
											AND ps.is_deleted = 0
  JOIN   Capspay.Ps_Deduction d ON tch.pay_sheet_id = d.pay_sheet_id
                                   AND d.is_deleted = 0
  GROUP  BY
    ig.eor_id,
    ig.invoice_group_id,
    inv.invoice_num,
    ba.batch_id,
	ps.check_number
