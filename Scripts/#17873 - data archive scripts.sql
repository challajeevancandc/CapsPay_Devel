DECLARE @dt DATE=DATEADD(YEAR,-10,GETDATE())

DROP TABLE IF EXISTS #tmpig
CREATE TABLE #tmpig
(Invoice_Group_Id BIGINT)

INSERT INTO #tmpig
(
    Invoice_Group_Id
)
SELECT ig.Invoice_Group_Id
FROM CapsPay.Pr_Invoice_Group ig
WHERE CONVERT(DATE,ISNULL(ig.Hold_Release_On,ig.Pay_Date))<=@dt
AND ig.Is_Deleted=0



SELECT aa.Bank_Check_Num_Audit_Id
FROM CapsPay.Aa_Bank_Check_Num_Audit aa
JOIN #tmpig ig ON ig.Invoice_Group_Id = aa.Invoice_Group_Id


DROP TABLE IF EXISTS #tmpps
SELECT ps.Pay_Sheet_Id,ps.Invoice_Group_Id
INTO #tmpps
FROM CapsPay.Ps_Pay_Sheet ps
JOIN #tmpig ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
WHERE ps.Is_Deleted=0

SELECT psw4state.Eor_Employee_Pay_Sheet_W4__Id
FROM CapsPay.Eo_Eor_Employee_Pay_Sheet_W4_State psw4state
JOIN #tmpps ps ON ps.Pay_Sheet_Id = psw4state.Pay_sheet_id
WHERE psw4state.Is_Deleted=0


SELECT *
FROM CapsPay.Tc_Timecard_Header
WHERE Is_Deleted=0
--AND Pay_Sheet_Id IS NULL
AND Batch_Id IS NULL