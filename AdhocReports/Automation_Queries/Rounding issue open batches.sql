/*open batches*/

SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
DROP TABLE IF EXISTS #tmp
SELECT cl.Am_Customer_Num,cl.Client_Id,cl.Client_Name,pb.Created_On,pb.Updated_On,pb.Source,tch.Source AS tchsource,tch.Batch_Id,tch.Timecard_Header_Id,tch.Paid_Gross,ISNULL(tch.Total_Gross,0.00)+ISNULL(tch.Total_Expenses,0.00)+ISNULL(tch.Total_Otherpay,0.00) AS Total_Gross
INTO #tmp
FROM CapsPay.Tc_Timecard_Header tch
JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id AND pb.Is_Deleted=0
JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id AND proj.Is_Deleted=0
JOIN CapsPay.Cl_Client cl ON cl.Client_Id = proj.Client_Id AND cl.Is_Deleted=0
WHERE tch.Is_Deleted=0
AND tch.Pay_Sheet_Id IS NULL AND cl.Client_Id!=8289
AND YEAR(pb.Created_On)>=2024

DROP TABLE IF EXISTS #gross
SELECT Batch_Id,Timecard_Header_Id,SUM(G_Gross) AS gross,SUM(fringes) AS fringes
INTO #gross
FROM (
SELECT t.Batch_Id,t.Timecard_Header_Id,tcg.G_Gross,CASE WHEN tcg.Pay_Type_Code LIKE 'FR-%' THEN tcg.G_Gross ELSE 0 END AS fringes
FROM #tmp t
JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = t.Timecard_Header_Id AND tcg.Is_Deleted=0
JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.Timecard_Day_Id = tcg.Timecard_Day_Id AND tcd.Timecard_Header_Id = tcg.Timecard_Header_Id
AND tcd.Is_Deleted=0
UNION ALL
SELECT t.Batch_Id,t.Timecard_Header_Id,tcg.Expense_Amount,0
FROM #tmp t
JOIN CapsPay.Tc_Expense tcg ON tcg.Timecard_Header_Id = t.Timecard_Header_Id AND tcg.Is_Deleted=0
UNION ALL
SELECT t.Batch_Id,t.Timecard_Header_Id,tcg.Other_Pay_Total_Gross,0
FROM #tmp t
JOIN CapsPay.Tc_Other_Pay tcg ON tcg.Timecard_Header_Id = t.Timecard_Header_Id AND tcg.Is_Deleted=0) AS a
GROUP BY Batch_Id,Timecard_Header_Id

SELECT 'open batches' AS batch_status,t.*,g.gross,t.Total_Gross-g.gross AS diff,g.fringes,IIF(t.Total_Gross=ROUND(g.gross,2),'Yes','No') AS roundworks
FROM #tmp t
JOIN #gross g ON g.Timecard_Header_Id = t.Timecard_Header_Id
WHERE t.Total_Gross!=g.gross
AND (t.Total_Gross-g.gross)+g.fringes>0
ORDER BY t.Batch_Id DESC