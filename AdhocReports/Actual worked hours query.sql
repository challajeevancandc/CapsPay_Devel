
SET ANSI_NULLS ON 
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED 


--SELECT tch.Created_On,tch.Created_By,tch.Source,tch.Updated_On,tch.Updated_By
--FROM CapsPay.Tc_Timecard_Header tch
--JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id AND pb.Is_Deleted=0
--WHERE tch.Timecard_Header_Id=10529166 AND tch.Is_Deleted=0


SELECT --TOP 10 tcg.Timecard_Header_Id
tcg.Pay_Type_Code,tcg.Pay_Type,tcg.Is_Actual_Work,COUNT(*)
--cl.Client_Id,cl.Am_Customer_Num,--,proj.Project_Id,proj.Proj_Name,
--CONVERT(DATE,tch.created_on) AS dt,
--tcg.Pay_Type_Code,
--COUNT(*)
--tcg.Timecard_Header_Id,tcg.Timecard_Gross_Id,
--DISTINCT tcg.pay_type_code,tcg.pay_type,tcg.pay_type_id
--tch.Batch_Id,tcg.*
FROM CapsPay.Tc_Timecard_Header tch 
JOIN CapsPay.Tc_Timecard_Gross tcg 
ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
AND tch.Is_Deleted=0
JOIN CapsPay.Pr_Pay_Type pt 
ON pt.Pay_Type_Id = tcg.Pay_Type_Id
AND pt.Is_Deleted=0
JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id AND pb.Is_Deleted=0
JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id AND proj.Is_Deleted=0
JOIN CapsPay.Cl_Client cl ON cl.Client_Id = proj.Client_Id AND cl.Is_Deleted=0
where tcg.Is_Deleted=0 AND ISNULL(tcg.Actual_Work_Hours,0)=0 
AND tcg.G_Hours>0
AND tcg.Pay_Type_Code NOT IN ('MP','NP','LD','SICK','383',
'TIPS',
'TRAINING BONUS',
'TRAVEL',
'TRAVEL REIMBURSEMENT-NON-TAX',
'TRVD',
'TRVT',
'VACATION NON-PEN',
'VACATION NON-PENSIONABLE',
'VACATION PAYOUT- BMP',
'VACATION-NON PENSIONABLE',
'REHEARSAL',
'REIMBURSEMENT NON-TAX',
'RESTV',
'RETRO',
'RETRO PAY',
'SALARY',
'SALARY ADVANCE',
'SETTLEMENT - AGREEMENT',
'SICK TIME PAY',
'HOLPAY'

)
AND tcg.Pay_Type_Code NOT LIKE 'FR-%'
--AND tcg.pay
AND tch.Timecard_Type_Id=3 --AND tch.created_on BETWEEN GETDATE()-30 AND GETDATE()
--AND tcg.pay_type_code='REG'
and tch.created_on>='01/01/2023'
GROUP BY tcg.Pay_Type_Code,tcg.Pay_Type,tcg.Is_Actual_Work
--GROUP BY cl.Client_Id,cl.Am_Customer_Num--,proj.Project_Id,proj.Proj_Name
ORDER BY 1 DESC