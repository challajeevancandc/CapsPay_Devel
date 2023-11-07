DROP TABLE IF EXISTS #employees;
SELECT DISTINCT IIF(ig.Eor_Id=1,'CAPS',IIF(ig.Eor_Id=3,'PAI','NONE')) AS EOR,ps.Ssn AS [EE SSN],CONCAT(ps.Last_Name,', ',ps.First_Name) AS [EE NAME],ps.Eor_Employee_Id AS [EOR EMPLOYEE ID]
INTO #employees
FROM CapsPay.Tc_Timecard_Deduction tc_ded
    INNER JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Timecard_Header_Id = tc_ded.Timecard_Header_Id
           AND tch.Is_Deleted = 0
    INNER JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
    INNER JOIN CapsPay.Pr_Invoice_Group ig
        ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
           AND ig.Is_Checks_Printed = 1
    INNER JOIN CapsPay.Pr_Deduction_Type ded_type
        ON ded_type.Deduction_Type_Id = tc_ded.Deduction_Type_Id
WHERE tc_ded.Is_Deleted = 0
      AND COALESCE(ps.Pay_Year, 2011) = 2023
      AND ded_type.Short_Description LIKE '%401k%'

DROP TABLE IF EXISTS #gross;
SELECT t.EOR,t.[EE SSN],t.[EE NAME],t.[EOR EMPLOYEE ID],SUM(tcg.G_Gross) AS "TOTAL GROSS WAGES",SUM(IIF(tcg.Is_Taxable=1,tcg.G_Gross,0.00)) AS "TAXABLE GROSS WAGES"
INTO #gross
FROM #employees t
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Eor_Employee_Id = t.[EOR EMPLOYEE ID] AND ps.Is_Deleted=0 AND YEAR(ps.Pay_Date)=2023
JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted=0
JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id AND tcg.Is_Deleted=0
JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted=0 AND ig.Is_Checks_Printed=1
GROUP BY t.EOR,t.[EE SSN],t.[EE NAME],t.[EOR EMPLOYEE ID]

DROP TABLE IF EXISTS #expenses;
SELECT t.EOR,t.[EE SSN],t.[EE NAME],t.[EOR EMPLOYEE ID],SUM(tcg.Expense_Amount) AS "TOTAL GROSS WAGES",SUM(IIF(tcg.Is_Taxable=1,tcg.Expense_Amount,0.00)) AS "TAXABLE GROSS WAGES"
INTO #expenses
FROM #employees t
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Eor_Employee_Id = t.[EOR EMPLOYEE ID] AND ps.Is_Deleted=0 AND YEAR(ps.Pay_Date)=2023
JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted=0
JOIN CapsPay.Tc_Expense tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id AND tcg.Is_Deleted=0
JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted=0 AND ig.Is_Checks_Printed=1
GROUP BY t.EOR,t.[EE SSN],t.[EE NAME],t.[EOR EMPLOYEE ID]

DROP TABLE IF EXISTS #otherpay;
SELECT t.EOR,t.[EE SSN],t.[EE NAME],t.[EOR EMPLOYEE ID],SUM(tcg.Other_Pay_Total_Gross) AS "TOTAL GROSS WAGES",SUM(IIF(tcg.Is_Taxable=1,tcg.Other_Pay_Total_Gross,0.00)) AS "TAXABLE GROSS WAGES"
INTO #otherpay
FROM #employees t
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Eor_Employee_Id = t.[EOR EMPLOYEE ID] AND ps.Is_Deleted=0 AND YEAR(ps.Pay_Date)=2023
JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted=0
JOIN CapsPay.Tc_Other_Pay tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id AND tcg.Is_Deleted=0
JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted=0 AND ig.Is_Checks_Printed=1
GROUP BY t.EOR,t.[EE SSN],t.[EE NAME],t.[EOR EMPLOYEE ID]


DROP TABLE IF EXISTS #federal;
SELECT t.EOR,t.[EE SSN],t.[EE NAME],t.[EOR EMPLOYEE ID],SUM(tcg.Amount_Calculated_On) AS "TOTAL FEDERAL WAGES"
INTO #federal
FROM #employees t
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Eor_Employee_Id = t.[EOR EMPLOYEE ID] AND ps.Is_Deleted=0 AND YEAR(ps.Pay_Date)=2023
JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted=0
JOIN CapsPay.Ps_Eor_Tax tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id AND tcg.Is_Deleted=0 AND tcg.Tax_Type_Id=4529
JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted=0 AND ig.Is_Checks_Printed=1
GROUP BY t.EOR,t.[EE SSN],t.[EE NAME],t.[EOR EMPLOYEE ID]



--DROP TABLE IF EXISTS #state;
--SELECT t.EOR,t.[EE SSN],t.[EE NAME],t.[EOR EMPLOYEE ID],SUM(tcg.Amount_Calculated_On) AS "TOTAL STATE WAGES"
--INTO #state
--FROM #employees t
--JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Eor_Employee_Id = t.[EOR EMPLOYEE ID] AND ps.Is_Deleted=0 AND YEAR(ps.Pay_Date)=2023
--JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted=0
--JOIN CapsPay.Ps_Eor_Tax tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id AND tcg.Is_Deleted=0 AND tcg.Tax_Type LIKE '%-SIT-%'
--JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted=0 AND ig.Is_Checks_Printed=1
--GROUP BY t.EOR,t.[EE SSN],t.[EE NAME],t.[EOR EMPLOYEE ID]


DROP TABLE IF EXISTS #stateBy;
SELECT t.EOR,t.[EE SSN],t.[EE NAME],t.[EOR EMPLOYEE ID],tcg.State,SUM(tcg.Amount_Calculated_On) AS "TOTAL STATE WAGES"
INTO #stateBy
FROM #employees t
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Eor_Employee_Id = t.[EOR EMPLOYEE ID] AND ps.Is_Deleted=0 AND YEAR(ps.Pay_Date)=2023
JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted=0
JOIN CapsPay.Ps_Eor_Tax tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id AND tcg.Is_Deleted=0 AND tcg.Tax_Type LIKE '%-SIT-%'
JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted=0 AND ig.Is_Checks_Printed=1
GROUP BY t.EOR,t.[EE SSN],t.[EE NAME],t.[EOR EMPLOYEE ID],tcg.State



DROP TABLE IF EXISTS #deductions;
SELECT 
       ps.Eor_Employee_Id AS "EOR EMPLOYEE ID",
       ded_type.Deduction_Type AS "401K DED TYPE",
       ded_type.Short_Description AS "401K DED Short Desc",
       SUM(tc_ded.Amount) AS "401K DED AMOUNT"
INTO #deductions
FROM CapsPay.Tc_Timecard_Deduction tc_ded
    INNER JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Timecard_Header_Id = tc_ded.Timecard_Header_Id
           AND tch.Is_Deleted = 0
    INNER JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
    INNER JOIN CapsPay.Pr_Invoice_Group ig
        ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
           AND ig.Is_Checks_Printed = 1
    INNER JOIN CapsPay.Pr_Deduction_Type ded_type
        ON ded_type.Deduction_Type_Id = tc_ded.Deduction_Type_Id
WHERE tc_ded.Is_Deleted = 0
      AND COALESCE(ps.Pay_Year, 2011) = 2023
      AND ded_type.Short_Description LIKE '%401k%'
GROUP BY
         ded_type.Deduction_Type,
         ded_type.Short_Description,
         ps.Eor_Employee_Id

DROP TABLE IF EXISTS #otherPreDeductions;
SELECT 
       ps.Eor_Employee_Id AS "EOR EMPLOYEE ID",
       --ded_type.Deduction_Type AS "OTHER PRE DED TYPE",
       --ded_type.Short_Description AS "OTHER PRE DED Short Desc",
       SUM(tc_ded.Amount) AS "OTHER PRE DED AMOUNT"
INTO #otherPreDeductions
FROM CapsPay.Tc_Timecard_Deduction tc_ded
    INNER JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Timecard_Header_Id = tc_ded.Timecard_Header_Id
           AND tch.Is_Deleted = 0
    INNER JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
    INNER JOIN CapsPay.Pr_Invoice_Group ig
        ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
           AND ig.Is_Checks_Printed = 1
    INNER JOIN CapsPay.Pr_Deduction_Type ded_type
        ON ded_type.Deduction_Type_Id = tc_ded.Deduction_Type_Id
	INNER JOIN CapsPay.Pr_Deduction_Class dedclass ON dedclass.Deduction_Class_Id = ded_type.Deduction_Class_Id AND dedclass.Is_Deleted=0
WHERE tc_ded.Is_Deleted = 0
      AND COALESCE(ps.Pay_Year, 2011) = 2023
	  AND dedclass.Symmetry_Tax_Id>0
      AND ded_type.Short_Description NOT LIKE '%401k%'
GROUP BY
         --ded_type.Deduction_Type,
         --ded_type.Short_Description,
         ps.Eor_Employee_Id


select e.*,d."401K DED TYPE",d."401K DED Short Desc","401K DED AMOUNT",ISNULL(opd.[OTHER PRE DED AMOUNT],0.00) AS [OTHER PRE DED AMOUNT],ISNULL(g."TOTAL GROSS WAGES",0)+ISNULL(expenses."TOTAL GROSS WAGES",0)+ISNULL(o."TOTAL GROSS WAGES",0) as "TOTAL GROSS WAGES",ISNULL(g."TAXABLE GROSS WAGES",0)+ISNULL(expenses."TAXABLE GROSS WAGES",0)+ISNULL(o."TAXABLE GROSS WAGES",0) as "TAXABLE GROSS WAGES",f."TOTAL FEDERAL WAGES"

From #employees e
left join #gross g on e.[eor employee id]=g.[eor employee id]
left join #expenses expenses on  e.[eor employee id]=expenses.[eor employee id] 
left join #otherpay o on  e.[eor employee id]=o.[eor employee id] 
left join #federal f on e.[eor employee id]=f.[eor employee id]
left join #deductions d on e.[eor employee id]=d.[eor employee id]
LEFT JOIN #otherPreDeductions opd ON opd.[EOR EMPLOYEE ID] = d.[EOR EMPLOYEE ID]
Order by 1,2,3,4,5

select e.*,d."401K DED TYPE",d."401K DED Short Desc","401K DED AMOUNT",ISNULL(opd.[OTHER PRE DED AMOUNT],0.00) AS [OTHER PRE DED AMOUNT],ISNULL(g."TOTAL GROSS WAGES",0)+ISNULL(expenses."TOTAL GROSS WAGES",0)+ISNULL(o."TOTAL GROSS WAGES",0) as "TOTAL GROSS WAGES",ISNULL(g."TAXABLE GROSS WAGES",0)+ISNULL(expenses."TAXABLE GROSS WAGES",0)+ISNULL(o."TAXABLE GROSS WAGES",0) as "TAXABLE GROSS WAGES",f."TOTAL FEDERAL WAGES",s.State,s.[TOTAL STATE WAGES]

From #employees e
left join #gross g on e.[eor employee id]=g.[eor employee id]
left join #expenses expenses on  e.[eor employee id]=expenses.[eor employee id] 
left join #otherpay o on  e.[eor employee id]=o.[eor employee id] 
left join #federal f on e.[eor employee id]=f.[eor employee id]
left join #stateBy s on e.[eor employee id]=s.[eor employee id]
left join #deductions d on e.[eor employee id]=d.[eor employee id]
LEFT JOIN #otherPreDeductions opd ON opd.[EOR EMPLOYEE ID] = d.[EOR EMPLOYEE ID]
Order by 1,2,3,4,5