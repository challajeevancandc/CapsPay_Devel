

SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
DROP TABLE IF EXISTS #tmp
SELECT ps.Invoice_Group_Id,ig.Is_Sent_To_Accounting,ig.Is_Checks_Printed,ig.Is_Finalized,ig.Hold_Release_On,ig.Pay_Date,pb.Source,tch.Source AS tchsource,ps.Pay_Sheet_Id,tch.Batch_Id,tch.Timecard_Header_Id,tch.Paid_Gross,ISNULL(tch.Total_Gross,0.00)+ISNULL(tch.Total_Expenses,0.00)+ISNULL(tch.Total_Otherpay,0.00) AS Total_Gross
INTO #tmp
FROM CapsPay.Ps_Pay_Sheet ps
JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted=0
JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted=0
JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id AND pb.Is_Deleted=0
WHERE ps.Is_Deleted=0
--AND ig.Hold_Release_On>=DATEADD(DAY,-10,GETDATE())
AND YEAR(ps.Pay_Date)>=2024 

DROP TABLE IF EXISTS #gross
SELECT Invoice_Group_Id,Pay_Sheet_Id,Batch_Id,Timecard_Header_Id,SUM(G_Gross) AS gross,SUM(fringes) AS fringes
INTO #gross
FROM (
SELECT t.Invoice_Group_Id,t.Pay_Sheet_Id,t.Batch_Id,t.Timecard_Header_Id,tcg.G_Gross,CASE WHEN tcg.Pay_Type_Code LIKE 'FR-%' THEN tcg.G_Gross ELSE 0 END AS fringes
FROM #tmp t
JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = t.Timecard_Header_Id AND tcg.Is_Deleted=0
JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.Timecard_Day_Id = tcg.Timecard_Day_Id AND tcd.Timecard_Header_Id = tcg.Timecard_Header_Id
AND tcd.Is_Deleted=0
--WHERE tcg.Pay_Type_Code NOT LIKE 'FR-%'
UNION ALL
SELECT t.Invoice_Group_Id,t.Pay_Sheet_Id,t.Batch_Id,t.Timecard_Header_Id,tcg.Expense_Amount,0
FROM #tmp t
JOIN CapsPay.Tc_Expense tcg ON tcg.Timecard_Header_Id = t.Timecard_Header_Id AND tcg.Is_Deleted=0
UNION ALL
SELECT t.Invoice_Group_Id,t.Pay_Sheet_Id,t.Batch_Id,t.Timecard_Header_Id,tcg.Other_Pay_Total_Gross,0
FROM #tmp t
JOIN CapsPay.Tc_Other_Pay tcg ON tcg.Timecard_Header_Id = t.Timecard_Header_Id AND tcg.Is_Deleted=0) AS a
GROUP BY Invoice_Group_Id,Pay_Sheet_Id,Batch_Id,Timecard_Header_Id

SELECT 'paid batches' AS batch_status,t.*,g.gross,t.Total_Gross-g.gross AS diff,g.fringes,IIF(t.Total_Gross=ROUND(g.gross,2),'Yes','No') AS roundworks
FROM #tmp t
JOIN #gross g ON g.Timecard_Header_Id = t.Timecard_Header_Id
WHERE t.Total_Gross!=g.gross
AND ((t.Total_Gross-g.gross)+g.fringes>0
AND (t.Total_Gross-g.gross)!=g.fringes)
ORDER BY g.Batch_Id