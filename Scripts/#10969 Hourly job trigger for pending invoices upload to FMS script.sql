DECLARE @pendingList INT=(SELECT COUNT(*)
FROM CapsPay.Pr_Invoice_Group ig
WHERE ig.Is_Deleted=0 AND ig.Is_Sent_To_Accounting=1 AND ISNULL(ig.Is_Ready_To_Push_Fms,0)=1
AND ig.File_Reference_Id IS NULL AND ig.Pay_Date>='03/01/2020')
;WITH iguploadlist
AS
(SELECT ig.Invoice_Group_Id
FROM CapsPay.Pr_Invoice_Group ig
WHERE ig.Is_Deleted=0 AND ig.Is_Sent_To_Accounting=1 AND ISNULL(ig.Is_Ready_To_Push_Fms,0)=0
AND ig.File_Reference_Id IS NULL AND ig.Pay_Date>='03/01/2020' AND CONVERT(DATE,ig.hold_release_on)<DATEADD(DAY,-2,GETDATE())
AND DATEPART(HOUR, GETDATE()) IN (21,22,23,24,0,1,2,3,4,5,6,7)
ORDER BY CONVERT(DATE,ig.hold_release_on) DESC OFFSET 0 ROWS FETCH NEXT IIF(@pendingList>80,0,80-@pendingList) ROWS ONLY)


UPDATE ig SET ig.Is_Ready_To_Push_Fms=1
FROM CapsPay.Pr_Invoice_Group ig
JOIN iguploadlist iglist ON iglist.Invoice_Group_Id = ig.Invoice_Group_Id
