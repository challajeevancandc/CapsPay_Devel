/*
--Query to provide deleted fringe line details

SELECT DISTINCT usr.User_Id AS deleted_user_id, frl.Updated_On AS deleted_on, cont.Contract_Name,unlocal.Union_Id,frtype.Fringe_Type,frtype.Fringe_Sub_Type,frl.*
FROM CapsPay.Tc_Fringe tcf
JOIN CapsPay.Fr_Fringe_Line frl ON frl.Fr_Fringe_Line_Id = tcf.Fr_Fringe_Line_Id AND frl.Is_Deleted=1
JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tcf.Timecard_Header_Id AND tch.Is_Deleted=0
JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id AND pb.Is_Deleted=0
JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Id = pb.Invoice_Id AND inv.Is_Deleted=0
JOIN CapsPay.Hg_Schedule_Occupation schedocc ON schedocc.Schedule_Occupation_Id = tcf.Schedule_Occupation_Id AND schedocc.Is_Deleted=0
JOIN CapsPay.Hg_Schedule sched ON sched.Schedule_Id = schedocc.Schedule_Id AND sched.Is_Deleted=0
JOIN CapsPay.Hg_Union_Contract uncont ON uncont.Union_Contract_Id = sched.Union_Contract_Id AND uncont.Is_Deleted=0
JOIN CapsPay.Hg_Contract cont ON cont.Contract_Id = uncont.Contract_Id AND cont.Is_Deleted=0
JOIN CapsPay.Ax_Union_Local unlocal ON unlocal.Union_Local_Id = uncont.Union_Local_Id AND unlocal.Is_Deleted=0
JOIN CapsPay.Fr_Fringe_Type frtype ON frtype.Fr_Fringe_Type_Id = frl.Fr_Fringe_Type_Id AND frtype.Is_Deleted=0
JOIN CapsPay.Sys_Security_User usr ON usr.Security_User_Id=frl.Updated_By
WHERE tcf.Is_Deleted=0 --AND inv.Invoice_Id=392886
ORDER BY frl.Fr_Fringe_Line_Id

*/

IF OBJECT_ID('tempdb..#tmp_ig') IS NOT NULL
DROP TABLE #tmp_ig

IF OBJECT_ID('tempdb..#tmp_invoicetotals') IS NOT NULL
DROP TABLE #tmp_invoicetotals

SELECT DISTINCT
ig.invoice_group_id
INTO #tmp_ig
FROM CapsPay.Tc_Fringe tcf
JOIN CapsPay.Fr_Fringe_Line frl ON frl.fr_fringe_line_id = tcf.fr_fringe_line_id
AND frl.is_deleted = 1
JOIN CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcf.timecard_header_id
AND tch.is_deleted = 0
JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
AND pb.is_deleted = 0
JOIN CapsPay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
AND inv.is_deleted = 0
JOIN CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
AND ig.is_deleted = 0
WHERE tcf.is_deleted = 0

SELECT invoice_group_id,
SUM(isnull(pay_amount, 0)) AS Pay_amount,
invoice_id
INTO #tmp_invoicetotals
FROM (SELECT invg.invoice_group_id,
tcg.g_gross AS Pay_amount,
inv.invoice_id
FROM CapsPay.Pr_Invoice_Group invg
INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = invg.invoice_group_id
AND inv.is_deleted = 0
INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
AND pb.is_deleted = 0
INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
AND tch.is_deleted = 0
INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
AND tcg.is_deleted = 0
WHERE invg.is_deleted = 0
AND invg.invoice_group_id IN (SELECT *
FROM #tmp_ig)
UNION ALL
-- Expenses
SELECT invg.invoice_group_id,
tce.expense_amount AS Expense_pay_amount,
inv.invoice_id
FROM CapsPay.Pr_Invoice_Group invg
INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = invg.invoice_group_id
AND inv.is_deleted = 0
INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
AND pb.is_deleted = 0
INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
AND tch.is_deleted = 0
AND tch.timecard_type_id != 5
INNER JOIN Capspay.Tc_Expense tce ON tce.timecard_header_id = tch.timecard_header_id
AND tce.is_deleted = 0
WHERE invg.is_deleted = 0
AND invg.invoice_group_id IN (SELECT *
FROM #tmp_ig)
UNION ALL
--Other Pay
SELECT invg.invoice_group_id,
tco.other_pay_total_gross AS Other_pay_amount,
inv.invoice_id
FROM CapsPay.Pr_Invoice_Group invg
LEFT JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = invg.invoice_group_id
AND inv.is_deleted = 0
INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
AND pb.is_deleted = 0
INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
AND tch.is_deleted = 0
AND tch.timecard_type_id != 5
INNER JOIN Capspay.Tc_Other_Pay tco ON tco.timecard_header_id = tch.timecard_header_id
AND tco.is_deleted = 0
WHERE invg.is_deleted = 0
AND invg.invoice_group_id IN (SELECT *
FROM #tmp_ig)
UNION ALL
-- Fringes
SELECT invg.invoice_group_id,
tcf.fringe_amount AS Pay_amount,
inv.invoice_id
FROM CapsPay.Pr_Invoice_Group invg
INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = invg.invoice_group_id
AND inv.is_deleted = 0
INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
AND pb.is_deleted = 0
INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
AND tch.is_deleted = 0
INNER JOIN Capspay.Tc_Fringe tcf ON tcf.timecard_header_id = tch.timecard_header_id
AND tcf.is_deleted = 0
INNER JOIN Capspay.Fr_Fringe_Line frl ON frl.fr_fringe_line_id = tcf.fr_fringe_line_id
JOIN CapsPay.Fr_Fringe_Type frt ON frt.Fr_Fringe_Type_Id = frl.Fr_Fringe_Type_Id AND frt.Is_Deleted=0
/*AND Frl.is_deleted = 0
removed is_deleted=0, because used fringe lines deleted */
AND frl.is_bill_to_client = 1
WHERE invg.is_deleted = 0
AND frt.Is_Holiday=0
AND frt.Is_Vacation=0
AND invg.invoice_group_id IN (SELECT *
FROM #tmp_ig)
UNION ALL
-- Billing
SELECT invg.invoice_group_id,
tcb.amount AS Pay_amount,
inv.invoice_id
FROM CapsPay.Pr_Invoice_Group invg
INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = invg.invoice_group_id
AND inv.is_deleted = 0
INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
AND pb.is_deleted = 0
INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
AND tch.is_deleted = 0
INNER JOIN Capspay.Vw_Timecard_Billing tcb ON tcb.timecard_header_id = tch.timecard_header_id
AND tcb.is_deleted = 0
WHERE invg.is_deleted = 0
AND invg.invoice_group_id IN (SELECT *
FROM #tmp_ig)
UNION ALL
-- batch fees
SELECT invg.invoice_group_id,
pb_billing.amount AS Pay_amount,
inv.invoice_id
FROM CapsPay.Pr_Invoice_Group invg
INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = invg.invoice_group_id
AND inv.is_deleted = 0
INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
AND pb.is_deleted = 0
INNER JOIN Capspay.Pa_Batch_Billing pb_billing ON pb_billing.batch_id = pb.batch_id
AND pb_billing.is_deleted = 0
WHERE invg.is_deleted = 0
AND invg.invoice_group_id IN (SELECT *
FROM #tmp_ig)) AS ac
GROUP BY
ac.invoice_group_id,
ac.invoice_id;

UPDATE invg
SET invg.Invoice_Amount = invt.pay_amount
FROM CapsPay.Pr_Invoice_Group invg
JOIN (SELECT invoice_group_id,
CONVERT(DECIMAL(36,2),SUM(pay_amount)) AS pay_amount
FROM #tmp_invoicetotals
GROUP BY
invoice_group_id) AS invt ON invg.invoice_group_id = invt.invoice_group_id
WHERE invg.invoice_amount != invt.pay_amount;