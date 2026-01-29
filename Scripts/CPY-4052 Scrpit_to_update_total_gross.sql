

DROP TABLE IF EXISTS #Grossupdate

SELECT tch.Batch_Id,tch.Timecard_Header_Id,tch.Created_On,tch.Total_Gross,ROUND(SUM(tcg.G_Gross),2) AS G_Gross
INTO #Grossupdate
FROM CapsPay.Tc_Timecard_Header tch
JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id AND tcd.Is_Deleted=0
JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
AND tcg.Is_Deleted=0
--JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id AND tch.Is_Deleted=0
WHERE tch.Is_Deleted=0
AND tch.Created_On>='01/01/2025'
GROUP BY tch.Timecard_Header_Id,tch.Created_On,tch.Total_Gross,tch.Batch_Id
HAVING ROUND(SUM(tcg.G_Gross),2)!=tch.Total_Gross




UPDATE tch
SET tch.Total_Gross=G_Gross,
tch.Updated_On=GETDATE(),
tch.Updated_By=53042
FROM #Grossupdate t 
JOIN CapsPay.Tc_Timecard_Header tch
ON tch.Timecard_Header_Id = t.Timecard_Header_Id
AND tch.Is_Deleted=0

DROP TABLE IF EXISTS #expenseupdate
SELECT tch.Batch_Id,tch.Timecard_Header_Id,tch.Created_On,tch.Total_Expenses,ROUND(SUM(tcg.Expense_Amount),2) AS Expense_Amount
INTO #expenseupdate
FROM CapsPay.Tc_Timecard_Header tch
--JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id AND tcd.Is_Deleted=0
JOIN CapsPay.Tc_Expense tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
AND tcg.Is_Deleted=0
--JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id AND tch.Is_Deleted=0
WHERE tch.Is_Deleted=0 AND ISNULL(tch.Timecard_Type_Id,0)!=5
--AND tch.Created_On>='01/01/2025'
GROUP BY tch.Timecard_Header_Id,tch.Created_On,tch.Total_Expenses,tch.Batch_Id
HAVING ROUND(SUM(tcg.Expense_Amount),2)!=tch.Total_Expenses


UPDATE tch
SET tch.Total_Expenses=Expense_Amount,
tch.Updated_On=GETDATE(),
tch.Updated_By=53042
FROM #expenseupdate t 
JOIN CapsPay.Tc_Timecard_Header tch
ON tch.Timecard_Header_Id = t.Timecard_Header_Id
AND tch.Is_Deleted=0
/*
SELECT tch.Batch_Id,tch.Timecard_Header_Id,tch.Created_On,tch.Total_Otherpay,ROUND(SUM(tcg.Other_Pay_Total_Gross),2)
FROM CapsPay.Tc_Timecard_Header tch
JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id AND tcd.Is_Deleted=0
JOIN CapsPay.Tc_Other_Pay tcg ON tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
AND tcg.Is_Deleted=0
WHERE tch.Is_Deleted=0
AND tch.Created_On>='01/01/2025'
GROUP BY tch.Timecard_Header_Id,tch.Created_On,tch.Total_Otherpay,tch.Batch_Id
HAVING ROUND(SUM(tcg.Other_Pay_Total_Gross),2)!=tch.Total_Otherpay
*/


--- Scrpit for select statement
/*
 DROP TABLE IF EXISTS #GrossByTimecard;

SELECT
    tcd.Timecard_Header_Id,
    ROUND(SUM(tcg.G_Gross), 2) AS Calc_Gross
INTO #GrossByTimecard
FROM CapsPay.Tc_Timecard_Day tcd
JOIN CapsPay.Tc_Timecard_Gross tcg
    ON tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
   AND tcg.Is_Deleted = 0
WHERE tcd.Is_Deleted = 0
GROUP BY tcd.Timecard_Header_Id;


 DROP TABLE IF EXISTS #tmp
 SELECT DISTINCT  tch.Batch_Id,tch.Timecard_Header_Id,(tch.Total_Gross+ISNULL(tch.Total_Expenses,0)+ISNULL(tch.Total_Otherpay,0)) AS Before_Total_Gross,ROUND((tt.Calc_Gross),2)+ISNULL(tch.Total_Expenses,0)+ISNULL(tch.Total_Otherpay,0) AS After_Total_Gross
 INTO #tmp
FROM CapsPay.Tc_Timecard_Header tch
JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id AND tcd.Is_Deleted=0
JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
AND tcg.Is_Deleted=0
JOIN #GrossByTimecard tt 
ON tt.Timecard_Header_Id = tch.Timecard_Header_Id
--JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id AND tch.Is_Deleted=0
WHERE tch.Is_Deleted=0
AND tch.Created_On>='01/01/2025'
--AND tch.Batch_Id=1875728 
--GROUP BY tch.Timecard_Header_Id,tch.Created_On,tch.Total_Gross,tch.Batch_Id
--HAVING ROUND(SUM(tcg.G_Gross),2)!=tch.Total_Gross
AND tch.Total_Gross!=tt.Calc_Gross



SELECT DISTINCT cl.Client_Id,
       cl.Client_Name,
       cl.Am_Customer_Num,
	   ig.Invoice_Group_Id,
       tch.Batch_Id,
       tch.Timecard_Header_Id,
	   RIGHT(ps.Ssn,4)  AS last4ssn,
	   ps.Last_Name,
	   ps.First_Name,
	   ps.Pay_Date,
	   t.Before_Total_Gross,
	   t.After_Total_Gross
FROM #tmp t 
JOIN CapsPay.Tc_Timecard_Header tch 
ON tch.Timecard_Header_Id = t.Timecard_Header_Id
AND tch.Is_Deleted=0
JOIN CapsPay.Ps_Pay_Sheet ps 
ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
AND ps.Is_Deleted=0
JOIN CapsPay.Pr_Invoice_Group ig 
ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
AND ig.Is_Deleted=0
JOIN CapsPay.Cl_Client cl 
ON cl.Client_Id = ig.Client_Id
AND cl.Is_Deleted=0
ORDER BY ps.Pay_Date



DROP TABLE IF EXISTS #expenses
SELECT tch.Timecard_Header_Id,
(tch.Total_Gross+ISNULL(tch.Total_Expenses,0)+ISNULL(tch.Total_Otherpay,0)) AS Before_Total_Gross,tch.Total_Gross +ROUND(SUM(tcg.Expense_Amount),2)+ISNULL(tch.Total_Otherpay,0) AS After_Total_Gross
INTO #expenses
FROM CapsPay.Tc_Timecard_Header tch
--JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id AND tcd.Is_Deleted=0
JOIN CapsPay.Tc_Expense tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
AND tcg.Is_Deleted=0
--JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id AND tch.Is_Deleted=0
WHERE tch.Is_Deleted=0 AND ISNULL(tch.Timecard_Type_Id,0)!=5
AND tch.Created_On>='01/01/2025'
GROUP BY tch.Timecard_Header_Id,tch.Total_Otherpay,tch.Total_Gross,tch.Total_Expenses
HAVING ROUND(SUM(tcg.Expense_Amount),2)!=(tch.Total_Expenses)
 
 

SELECT DISTINCT cl.Client_Id,
       cl.Client_Name,
       cl.Am_Customer_Num,
	   ig.Invoice_Group_Id,
       tch.Batch_Id,
       tch.Timecard_Header_Id,
	   RIGHT(ps.Ssn,4)  AS last4ssn,
	   ps.Last_Name,
	   ps.First_Name,
	   ps.Pay_Date,
	   t.Before_Total_Gross,
	   t.After_Total_Gross
	   --SELECT 1
FROM #expenses t 
JOIN CapsPay.Tc_Timecard_Header tch 
ON tch.Timecard_Header_Id = t.Timecard_Header_Id
AND tch.Is_Deleted=0
JOIN CapsPay.Ps_Pay_Sheet ps 
ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
AND ps.Is_Deleted=0
JOIN CapsPay.Pr_Invoice_Group ig 
ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
AND ig.Is_Deleted=0
JOIN CapsPay.Cl_Client cl 
ON cl.Client_Id = ig.Client_Id
AND cl.Is_Deleted=0
ORDER BY ps.Pay_Date*/

