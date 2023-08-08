

DROP TABLE IF EXISTS #tmprpt;
SELECT DISTINCT rg.Report_Group_Id,rg.Report_Group_Code,rpt.Report_Name
INTO #tmprpt
FROM CapsPay.Rp_Report rpt
JOIN CapsPay.Rp_Report_Group_Detail rgd ON rgd.Report_Id = rpt.Report_Id AND rgd.Is_Deleted=0
JOIN CapsPay.Rp_Report_Group rg ON rg.Report_Group_Id = rgd.Report_Group_Id AND rg.Is_Deleted=0
WHERE rpt.Is_Check=1
AND rpt.Report_Name IN ('Payroll Check Generic - Static Pay Period',
'Payroll Check Generic -Semi-monthly',
'Payroll Check Generic - Biweekly',
'Payroll Check Generic - Weekly (Mon-Sun)',
'Payroll Check Generic - Biweekly2')
AND rpt.Is_Deleted=0



DROP TABLE IF EXISTS #tmp_pre_results
SELECT DISTINCT t.Report_Group_Code,t.Report_Name, cl.Am_Customer_Num,cl.Client_Name,proj.Project_Id,proj.Proj_Name,ig.Invoice_Group_Id,pb.Batch_Id,ps.Check_Number,ps.Pay_Date,ps.Net_Amount,ig.Hold_Release_On
INTO #tmp_pre_results
FROM CapsPay.Pr_Invoice_Group ig
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id AND ps.Is_Deleted=0
JOIN CapsPay.Ps_Payment pp ON pp.Pay_Sheet_Id = ps.Pay_Sheet_Id AND pp.Is_Deleted=0
JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted=0
JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id AND pb.Is_Deleted=0
JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id AND proj.Is_Deleted=0
JOIN CapsPay.Cl_Client cl ON cl.Client_Id = proj.Client_Id AND cl.Is_Deleted=0
JOIN #tmprpt t ON t.Report_Group_Id = ISNULL(proj.Report_Group_Id,cl.Report_Group_Id)
WHERE DATEADD(d,DATEDIFF(d,0,ig.Hold_Release_On),0)>'03/27/2022'
AND DATEADD(d,DATEDIFF(d,0,ig.Hold_Release_On),0)<'03/06/2023'
AND ig.Is_Sent_To_Accounting=1
AND ps.Check_Number IS NOT NULL
AND ISNULL(pp.Payment_Status,'')!='V'
AND ig.Is_Deleted=0





DROP TABLE IF EXISTS #tmp
SELECT DISTINCT ps.Check_Number,CONVERT(VARCHAR(50),'list1') AS folder
INTO #tmp
FROM CapsPay.Cl_Client cl
JOIN CapsPay.Cl_Project proj ON proj.Client_Id = cl.Client_Id AND proj.Is_Deleted=0
JOIN CapsPay.Pa_Batch pb ON pb.Project_Id = proj.Project_Id AND pb.Is_Deleted=0
JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Id = pb.Invoice_Id AND inv.Is_Deleted=0
JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = inv.Invoice_Group_Id AND ig.Is_Deleted=0
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id AND ps.Is_Deleted=0
WHERE cl.Am_Customer_Num IN ('BISC01','BISC02','BISC03','BLAC02','CMSP17','EPOC06','GRAF01','PRET01','RDIN01','RSAU01','RSAU02','TOOL01','VENT02') AND
CONVERT(DATE,ig.Hold_Release_On)<'04/02/2022'
 AND CONVERT(DATE,ig.Hold_Release_On)>'03/27/2022'
 AND ps.Check_Number IS NOT NULL



 
INSERT INTO #tmp
SELECT DISTINCT ps.Check_Number,'list2' AS folder

FROM CapsPay.Cl_Client cl
JOIN CapsPay.Cl_Project proj ON proj.Client_Id = cl.Client_Id AND proj.Is_Deleted=0
JOIN CapsPay.Pa_Batch pb ON pb.Project_Id = proj.Project_Id AND pb.Is_Deleted=0
JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Id = pb.Invoice_Id AND inv.Is_Deleted=0
JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = inv.Invoice_Group_Id AND ig.Is_Deleted=0
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id AND ps.Is_Deleted=0
WHERE cl.Am_Customer_Num IN ('PRET01','TOOL01','VENT02') 
AND CONVERT(DATE,ig.Hold_Release_On)>'04/01/2022'
AND ps.Check_Number IS NOT NULL
--AND DATEADD(d,DATEDIFF(d,0,ig.Hold_Release_On),0)<'03/06/2023'
AND DATEADD(d,DATEDIFF(d,0,ig.Hold_Release_On),0)<'01/11/2023'



INSERT INTO #tmp
SELECT DISTINCT ps.Check_Number,'list3' AS folder

FROM CapsPay.Cl_Client cl
JOIN CapsPay.Cl_Project proj ON proj.Client_Id = cl.Client_Id AND proj.Is_Deleted=0
JOIN CapsPay.Pa_Batch pb ON pb.Project_Id = proj.Project_Id AND pb.Is_Deleted=0
JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Id = pb.Invoice_Id AND inv.Is_Deleted=0
JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = inv.Invoice_Group_Id AND ig.Is_Deleted=0
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id AND ps.Is_Deleted=0
WHERE cl.Am_Customer_Num IN ('BISC01','BISC02','BISC03','CMSP17','GRAF01')
AND CONVERT(DATE,ig.Hold_Release_On)>'05/13/2022'
AND ps.Check_Number IS NOT NULL
AND DATEADD(d,DATEDIFF(d,0,ig.Hold_Release_On),0)<'01/11/2023'



INSERT INTO #tmp
SELECT DISTINCT ps.Check_Number,'list4static' AS folder

FROM CapsPay.Cl_Client cl
JOIN CapsPay.Cl_Project proj ON proj.Client_Id = cl.Client_Id AND proj.Is_Deleted=0
JOIN CapsPay.Pa_Batch pb ON pb.Project_Id = proj.Project_Id AND pb.Is_Deleted=0
JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Id = pb.Invoice_Id AND inv.Is_Deleted=0
JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = inv.Invoice_Group_Id AND ig.Is_Deleted=0
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id AND ps.Is_Deleted=0
WHERE cl.Am_Customer_Num IN ('BLAC02','EPOC06','RDIN01','RSAU01','RSAU02') 
AND CONVERT(DATE,ig.Hold_Release_On)>'12/30/2022'
AND ps.Check_Number IS NOT NULL
AND DATEADD(d,DATEDIFF(d,0,ig.Hold_Release_On),0)<'01/11/2023'
AND  EXISTS (SELECT
1 FROM CapsPay.Tc_Timecard_Gross tcg JOIN CapsPay.Tc_Timecard_Header tch
ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
AND tch.Pay_Sheet_Id=ps.Pay_Sheet_Id
--JOIN CapsPay.Pr_Invoice_Group ig ON 
WHERE CONVERT(DATE,ig.Hold_Release_On)>'12/30/2022'
AND (tcg.Work_Start_Date <'01/01/2023' OR tcg.Work_End_Date <'01/01/2023'))


INSERT INTO #tmp
SELECT DISTINCT ps.Check_Number,'list4B' AS folder

FROM CapsPay.Cl_Client cl
JOIN CapsPay.Cl_Project proj ON proj.Client_Id = cl.Client_Id AND proj.Is_Deleted=0
JOIN CapsPay.Pa_Batch pb ON pb.Project_Id = proj.Project_Id AND pb.Is_Deleted=0
JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Id = pb.Invoice_Id AND inv.Is_Deleted=0
JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = inv.Invoice_Group_Id AND ig.Is_Deleted=0
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id AND ps.Is_Deleted=0
WHERE cl.Am_Customer_Num IN ('BLAC02','EPOC06','RDIN01','RSAU01','RSAU02') 
AND CONVERT(DATE,ig.Hold_Release_On)>'12/30/2022'
AND ps.Check_Number IS NOT NULL
AND DATEADD(d,DATEDIFF(d,0,ig.Hold_Release_On),0)<'01/11/2023'
AND NOT EXISTS (SELECT
1 FROM CapsPay.Tc_Timecard_Gross tcg JOIN CapsPay.Tc_Timecard_Header tch
ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
AND tch.Pay_Sheet_Id=ps.Pay_Sheet_Id
--JOIN CapsPay.Pr_Invoice_Group ig ON 
WHERE CONVERT(DATE,ig.Hold_Release_On)>'12/30/2022'
AND (tcg.Work_Start_Date <'01/01/2023' OR tcg.Work_End_Date <'01/01/2023'))


INSERT INTO #tmp
SELECT DISTINCT ps.Check_Number,'list5' AS folder

FROM CapsPay.Cl_Client cl
JOIN CapsPay.Cl_Project proj ON proj.Client_Id = cl.Client_Id AND proj.Is_Deleted=0
JOIN CapsPay.Pa_Batch pb ON pb.Project_Id = proj.Project_Id AND pb.Is_Deleted=0
JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Id = pb.Invoice_Id AND inv.Is_Deleted=0
JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = inv.Invoice_Group_Id AND ig.Is_Deleted=0
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id AND ps.Is_Deleted=0
WHERE cl.Am_Customer_Num IN ('BISC01','BISC02','BISC03','CMSP17','GRAF01') 
AND CONVERT(DATE,ig.Hold_Release_On)>'04/01/2022'
AND ps.Check_Number IS NOT NULL
AND DATEADD(d,DATEDIFF(d,0,ig.Hold_Release_On),0)<'05/14/2022'

INSERT INTO #tmp
SELECT DISTINCT ps.Check_Number,'list6' AS folder

FROM CapsPay.Cl_Client cl
JOIN CapsPay.Cl_Project proj ON proj.Client_Id = cl.Client_Id AND proj.Is_Deleted=0
JOIN CapsPay.Pa_Batch pb ON pb.Project_Id = proj.Project_Id AND pb.Is_Deleted=0
JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Id = pb.Invoice_Id AND inv.Is_Deleted=0
JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = inv.Invoice_Group_Id AND ig.Is_Deleted=0
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id AND ps.Is_Deleted=0
WHERE cl.Am_Customer_Num IN ('BLAC02','EPOC06','RDIN01','RSAU01','RSAU02') 
AND CONVERT(DATE,ig.Hold_Release_On)>'04/01/2022'
AND ps.Check_Number IS NOT NULL
AND DATEADD(d,DATEDIFF(d,0,ig.Hold_Release_On),0)<'12/31/2022'


INSERT INTO #tmp
SELECT DISTINCT ps.Check_Number,'list7' AS folder

FROM CapsPay.Cl_Client cl
JOIN CapsPay.Cl_Project proj ON proj.Client_Id = cl.Client_Id AND proj.Is_Deleted=0
JOIN CapsPay.Pa_Batch pb ON pb.Project_Id = proj.Project_Id AND pb.Is_Deleted=0
JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Id = pb.Invoice_Id AND inv.Is_Deleted=0
JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = inv.Invoice_Group_Id AND ig.Is_Deleted=0
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id AND ps.Is_Deleted=0
JOIN #tmp_pre_results t ON t.Check_Number=ps.Check_Number
WHERE cl.Am_Customer_Num NOT IN ('BISC01','BISC02','BISC03','BLAC02','CMSP17','EPOC06','GRAF01','PRET01','RDIN01','RSAU01','RSAU02','TOOL01','VENT02') 
AND CONVERT(DATE,ig.Hold_Release_On)>'03/27/2022'
AND ps.Check_Number IS NOT NULL
AND DATEADD(d,DATEDIFF(d,0,ig.Hold_Release_On),0)<'01/11/2023'


INSERT INTO #tmp
SELECT DISTINCT ps.Check_Number,'list8' AS folder

FROM CapsPay.Cl_Client cl
JOIN CapsPay.Cl_Project proj ON proj.Client_Id = cl.Client_Id AND proj.Is_Deleted=0
JOIN CapsPay.Pa_Batch pb ON pb.Project_Id = proj.Project_Id AND pb.Is_Deleted=0
JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Id = pb.Invoice_Id AND inv.Is_Deleted=0
JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = inv.Invoice_Group_Id AND ig.Is_Deleted=0
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id AND ps.Is_Deleted=0
JOIN #tmp_pre_results t ON t.Check_Number=ps.Check_Number
WHERE cl.Am_Customer_Num NOT IN ('BISC01','BISC02','BISC03','BLAC02','CMSP17','EPOC06','GRAF01','PRET01','RDIN01','RSAU01','RSAU02','TOOL01','VENT02') 
AND ps.Check_Number IS NOT NULL
AND DATEADD(d,DATEDIFF(d,0,ig.Hold_Release_On),0)>'01/10/2023'
AND DATEADD(d,DATEDIFF(d,0,ig.Hold_Release_On),0)<'02/01/2023'



INSERT INTO #tmp
SELECT DISTINCT ps.Check_Number,'list9' AS folder

FROM CapsPay.Cl_Client cl
JOIN CapsPay.Cl_Project proj ON proj.Client_Id = cl.Client_Id AND proj.Is_Deleted=0
JOIN CapsPay.Pa_Batch pb ON pb.Project_Id = proj.Project_Id AND pb.Is_Deleted=0
JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Id = pb.Invoice_Id AND inv.Is_Deleted=0
JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = inv.Invoice_Group_Id AND ig.Is_Deleted=0
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id AND ps.Is_Deleted=0
WHERE cl.Am_Customer_Num IN ('BISC01','BISC02','BISC03','CMSP17','GRAF01') 
AND ps.Check_Number IS NOT NULL
AND DATEADD(d,DATEDIFF(d,0,ig.Hold_Release_On),0)>'01/10/2023'
AND DATEADD(d,DATEDIFF(d,0,ig.Hold_Release_On),0)<'02/01/2023'


INSERT INTO #tmp
SELECT DISTINCT ps.Check_Number,'list10' AS folder

FROM CapsPay.Cl_Client cl
JOIN CapsPay.Cl_Project proj ON proj.Client_Id = cl.Client_Id AND proj.Is_Deleted=0
JOIN CapsPay.Pa_Batch pb ON pb.Project_Id = proj.Project_Id AND pb.Is_Deleted=0
JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Id = pb.Invoice_Id AND inv.Is_Deleted=0
JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = inv.Invoice_Group_Id AND ig.Is_Deleted=0
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id AND ps.Is_Deleted=0
WHERE cl.Am_Customer_Num IN ('BLAC02','EPOC06','RDIN01','RSAU01','RSAU02')
AND ps.Check_Number IS NOT NULL
AND DATEADD(d,DATEDIFF(d,0,ig.Hold_Release_On),0)>'01/10/2023'
AND DATEADD(d,DATEDIFF(d,0,ig.Hold_Release_On),0)<'02/01/2023'
INSERT INTO #tmp
SELECT DISTINCT ps.Check_Number,'list11' AS folder

FROM CapsPay.Cl_Client cl
JOIN CapsPay.Cl_Project proj ON proj.Client_Id = cl.Client_Id AND proj.Is_Deleted=0
JOIN CapsPay.Pa_Batch pb ON pb.Project_Id = proj.Project_Id AND pb.Is_Deleted=0
JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Id = pb.Invoice_Id AND inv.Is_Deleted=0
JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = inv.Invoice_Group_Id AND ig.Is_Deleted=0
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id AND ps.Is_Deleted=0
WHERE cl.Am_Customer_Num IN ('PRET01','TOOL01','VENT02') 
AND ps.Check_Number IS NOT NULL
AND DATEADD(d,DATEDIFF(d,0,ig.Hold_Release_On),0)>'01/10/2023'
AND DATEADD(d,DATEDIFF(d,0,ig.Hold_Release_On),0)<'02/01/2023'


INSERT INTO #tmp
SELECT DISTINCT ps.Check_Number,'list12' AS folder

FROM CapsPay.Cl_Client cl
JOIN CapsPay.Cl_Project proj ON proj.Client_Id = cl.Client_Id AND proj.Is_Deleted=0
JOIN CapsPay.Pa_Batch pb ON pb.Project_Id = proj.Project_Id AND pb.Is_Deleted=0
JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Id = pb.Invoice_Id AND inv.Is_Deleted=0
JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = inv.Invoice_Group_Id AND ig.Is_Deleted=0
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id AND ps.Is_Deleted=0
WHERE cl.Am_Customer_Num IN ('BISC01','BISC02','BISC03','CMSP17','GRAF01') 
AND ps.Check_Number IS NOT NULL
AND CONVERT(DATE,ig.Hold_Release_On)>'01/31/2023'
AND DATEADD(d,DATEDIFF(d,0,ig.Hold_Release_On),0)<'03/06/2023'


INSERT INTO #tmp
SELECT DISTINCT ps.Check_Number,'list13' AS folder

FROM CapsPay.Cl_Client cl
JOIN CapsPay.Cl_Project proj ON proj.Client_Id = cl.Client_Id AND proj.Is_Deleted=0
JOIN CapsPay.Pa_Batch pb ON pb.Project_Id = proj.Project_Id AND pb.Is_Deleted=0
JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Id = pb.Invoice_Id AND inv.Is_Deleted=0
JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = inv.Invoice_Group_Id AND ig.Is_Deleted=0
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id AND ps.Is_Deleted=0
WHERE cl.Am_Customer_Num IN ('BLAC02','EPOC06','RDIN01','RSAU01','RSAU02') 
AND ps.Check_Number IS NOT NULL
AND CONVERT(DATE,ig.Hold_Release_On)>'01/31/2023'
AND DATEADD(d,DATEDIFF(d,0,ig.Hold_Release_On),0)<'03/06/2023'



INSERT INTO #tmp
SELECT DISTINCT ps.Check_Number,'list14' AS folder

FROM CapsPay.Cl_Client cl
JOIN CapsPay.Cl_Project proj ON proj.Client_Id = cl.Client_Id AND proj.Is_Deleted=0
JOIN CapsPay.Pa_Batch pb ON pb.Project_Id = proj.Project_Id AND pb.Is_Deleted=0
JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Id = pb.Invoice_Id AND inv.Is_Deleted=0
JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = inv.Invoice_Group_Id AND ig.Is_Deleted=0
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id AND ps.Is_Deleted=0
WHERE cl.Am_Customer_Num IN ('PRET01','TOOL01','VENT02') 
AND ps.Check_Number IS NOT NULL
AND CONVERT(DATE,ig.Hold_Release_On)>'01/31/2023'
AND DATEADD(d,DATEDIFF(d,0,ig.Hold_Release_On),0)<'03/06/2023'



--SELECT * FROM #tmp WHERE Check_Number=603139089
INSERT INTO #tmp
SELECT DISTINCT ps.Check_Number,'list15' AS folder

FROM CapsPay.Cl_Client cl
JOIN CapsPay.Cl_Project proj ON proj.Client_Id = cl.Client_Id AND proj.Is_Deleted=0
JOIN CapsPay.Pa_Batch pb ON pb.Project_Id = proj.Project_Id AND pb.Is_Deleted=0
JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Id = pb.Invoice_Id AND inv.Is_Deleted=0
JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = inv.Invoice_Group_Id AND ig.Is_Deleted=0
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id AND ps.Is_Deleted=0
JOIN #tmp_pre_results t ON t.Check_Number=ps.Check_Number
WHERE cl.Am_Customer_Num NOT IN ('BISC01','BISC02','BISC03','BLAC02','CMSP17','EPOC06','GRAF01','PRET01','RDIN01','RSAU01','RSAU02','TOOL01','VENT02') 
AND ps.Check_Number IS NOT NULL
AND DATEADD(d,DATEDIFF(d,0,ig.Hold_Release_On),0)>'01/31/2023'
AND DATEADD(d,DATEDIFF(d,0,ig.Hold_Release_On),0)<'03/06/2023'

SELECT COUNT(*) FROM #tmp

--SELECT * FROM  #tmp
