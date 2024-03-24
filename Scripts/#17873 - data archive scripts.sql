DECLARE @archivedate DATE=DATEADD(YEAR,-10,GETDATE());

DROP TABLE IF EXISTS #invoicegroups
SELECT s.Invoice_Group_Id
INTO #invoicegroups

FROM capspay.pr_invoice_group s
WHERE s.Pay_Date<@archivedate
AND s.Is_Deleted=0

DROP TABLE IF EXISTS #invoice
SELECT s.Invoice_Id
INTO #invoice
FROM CapsPay.Pr_Invoice s
JOIN #invoicegroups t ON s.Invoice_Group_Id = t.Invoice_Group_Id
WHERE s.Is_Deleted=0
--AND CONVERT(DATE,inv.Created_On)>@archivedate

DROP TABLE IF EXISTS #batch
SELECT s.Batch_Id
INTO #batch
FROM CapsPay.Pa_Batch s
JOIN #invoice t ON s.Invoice_Id = t.Invoice_Id
WHERE s.Is_Deleted=0
--AND CONVERT(DATE,ISNULL(pb.Created_On,pb.Updated_On))>@archivedate

DROP TABLE IF EXISTS #timecard_header
SELECT s.Timecard_Header_Id--,s.Updated_On,@archivedate
INTO #timecard_header
FROM CapsPay.Tc_Timecard_Header s
JOIN #batch t ON s.Batch_Id = t.Batch_Id
WHERE s.Is_Deleted=0
AND CONVERT(DATE,ISNULL(s.Created_On,s.Updated_On))>@archivedate

DROP TABLE IF EXISTS #timecard_day
SELECT s.Timecard_Day_Id--,s.Updated_On,@archivedate
INTO #timecard_day
FROM CapsPay.Tc_Timecard_Day s
JOIN #timecard_header t ON s.Timecard_Header_Id = t.Timecard_Header_Id
WHERE s.Is_Deleted=0
--AND CONVERT(DATE,s.Updated_On)>@archivedate

DROP TABLE IF EXISTS #timecard_gross
SELECT s.Timecard_Gross_Id--,s.Updated_On,@archivedate AS priorto10years
INTO #timecard_gross
FROM CapsPay.Tc_Timecard_Gross s
JOIN #timecard_day t ON s.Timecard_Day_Id = t.Timecard_Day_Id
WHERE s.Is_Deleted=0
AND CONVERT(DATE,s.Updated_On)>@archivedate

DROP TABLE IF EXISTS #timecard_gross_alloc
SELECT s.Timecard_Gross_Alloc_Id,s.Updated_On,@archivedate AS priorto10years
INTO #timecard_gross_alloc
FROM CapsPay.Tc_Timecard_Gross_Alloc s
JOIN #timecard_gross t ON s.Timecard_Gross_Id = t.Timecard_Gross_Id
WHERE s.Is_Deleted=0
--AND CONVERT(DATE,ISNULL(s.Created_On,s.Updated_On))>@archivedate


