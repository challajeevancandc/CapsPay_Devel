SELECT DISTINCT tcg.Timecard_Gross_Id
INTO #Timecard_Gross_Id
FROM CapsPay.Pr_Invoice_Group ig
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
AND ps.Is_Deleted=0
JOIN CapsPay.Tc_Timecard_Header tch 
ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
AND tch.Is_Deleted=0
JOIN CapsPay.Tc_Timecard_Gross tcg 
ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
AND tcg.Is_Deleted=0
JOIN CapsPay.Pr_Pay_Type pay 
ON pay.Pay_Type_Id = tcg.Pay_Type_Id
AND pay.Is_Deleted=0
WHERE ig.Is_Deleted=0 AND YEAR(ig.Pay_Date)=YEAR(GETDATE()) AND pay.Is_Sick_Pay=1


UPDATE tcg
SET tcg.Is_Sick_Pay = 1
FROM #Timecard_Gross_Id t JOIN 
CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Gross_Id = t.Timecard_Gross_Id
AND tcg.Is_Deleted=0
    
