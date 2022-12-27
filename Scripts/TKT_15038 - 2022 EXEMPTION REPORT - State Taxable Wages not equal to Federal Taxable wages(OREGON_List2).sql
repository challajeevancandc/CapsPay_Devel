DROP TABLE IF EXISTS #tmp_gross
SELECT ps.Check_Number,ps.Eor_Employee_Id,tch.Timecard_Header_Id,pt.Description,tax.Amount,tax.Amount_Calculated_On,tax.Ps_Eor_Tax_Id,SUM(tcg.G_Gross) AS gross
INTO #tmp_gross
FROM CapsPay.Ps_Pay_Sheet ps
JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted=0
JOIN CapsPay.Ps_Eor_Tax tax ON tax.Timecard_Header_Id = tch.Timecard_Header_Id AND tax.Is_Deleted=0
JOIN CapsPay.Pr_Tax_Type pt ON pt.Tax_Type_Id = tax.Tax_Type_Id AND pt.Is_Deleted=0
JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id AND tcg.Is_Deleted=0
WHERE ps.Is_Deleted=0 AND tax.Is_Employee_Tax=1
AND tax.State='OR' AND tcg.Is_Taxable=1 and pt.Is_State=1
and tax.Tax_Type LIKE '%-SIT-%' AND pt.Description='Oregon State Tax'
AND ps.Check_Number IN (602646975,
602666882,
602683413,
602735582,
602742914,
602756248,
602791763,
602919326,
603012958,
603077082
)

GROUP BY ps.Check_Number,ps.Eor_Employee_Id,tch.Timecard_Header_Id,pt.Description,tax.Amount,tax.Amount_Calculated_On,tax.Ps_Eor_Tax_Id

DROP TABLE IF EXISTS #tmp_exp
SELECT ps.Check_Number,ps.Eor_Employee_Id,tch.Timecard_Header_Id,pt.Description,tax.Amount,tax.Amount_Calculated_On,tax.Ps_Eor_Tax_Id,SUM(tcg.Expense_Amount) AS gross
INTO #tmp_exp
FROM CapsPay.Ps_Pay_Sheet ps
JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted=0
JOIN CapsPay.Ps_Eor_Tax tax ON tax.Timecard_Header_Id = tch.Timecard_Header_Id AND tax.Is_Deleted=0
JOIN CapsPay.Pr_Tax_Type pt ON pt.Tax_Type_Id = tax.Tax_Type_Id AND pt.Is_Deleted=0
JOIN CapsPay.Tc_Expense tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id AND tcg.Is_Deleted=0
WHERE ps.Is_Deleted=0 AND tax.Is_Employee_Tax=1
AND tax.State='OR' AND tcg.Is_Taxable=1 and pt.Is_State=1
and tax.Tax_Type LIKE '%-SIT-%' AND pt.Description='Oregon State Tax'
AND ps.Check_Number IN (602646975,
602666882,
602683413,
602735582,
602742914,
602756248,
602791763,
602919326,
603012958,
603077082
)
GROUP BY ps.Check_Number,ps.Eor_Employee_Id,tch.Timecard_Header_Id,pt.Description,tax.Amount,tax.Amount_Calculated_On,tax.Ps_Eor_Tax_Id

/*
SELECT tcg.gross,exp.gross,tcg.Timecard_Header_Id,tcg.Ps_Eor_Tax_Id
FROM #tmp_gross tcg
LEFT JOIN #tmp_exp exp ON exp.Ps_Eor_Tax_Id = tcg.Ps_Eor_Tax_Id
*/

UPDATE tax SET tax.Amount_Calculated_On=tcg.gross+ISNULL(expen.gross,0)
FROM CapsPay.Ps_Eor_Tax tax
JOIN #tmp_gross tcg ON tax.Ps_Eor_Tax_Id=tcg.Ps_Eor_Tax_Id
LEFT JOIN #tmp_exp expen ON expen.Ps_Eor_Tax_Id = tax.Ps_Eor_Tax_Id