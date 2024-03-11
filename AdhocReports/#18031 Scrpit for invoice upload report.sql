SELECT DATEADD(HOUR,8,CONVERT(DATETIME,CONVERT(DATE,GETDATE()))) AsOf,
COUNT(*) AS TotalPendingFiles, 
SUM(CASE WHEN ISNULL(ig.Sent_To_GL,ig.Hold_Release_On)>=DATEADD(DAY,-1,GETDATE()) THEN 1 ELSE 0 END) PendingLastDayFiles,
SUM(CASE WHEN ig.Is_Ready_To_Push_Fms=1 THEN 1 ELSE 0 END) AS PendingReadyToPushFiles
--,ig.invoice_group_id
--,ig.File_Reference_Id
--,ig.Is_Ready_To_Push_Fms
FROM CapsPay.Pr_Invoice_Group ig
WHERE ig.Is_Sent_To_Accounting=1 AND ig.Is_Deleted=0
AND ig.File_Reference_Id IS NULL AND ISNULL(ig.Sent_To_GL,ig.Hold_Release_On)>='03/01/2020'
AND ISNULL(ig.Sent_To_GL,ig.Hold_Release_On)<DATEADD(HOUR,8,CONVERT(DATETIME,CONVERT(DATE,GETDATE())))
--group by ig.invoice_group_id,ig.File_Reference_Id,ig.Is_Ready_To_Push_Fms