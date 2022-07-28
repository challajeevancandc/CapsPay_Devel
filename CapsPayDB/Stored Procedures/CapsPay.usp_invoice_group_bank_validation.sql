SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
GO
ALTER  PROCEDURE CapsPay.usp_invoice_group_bank_validation
(@P_Invoice_Group_Id BIGINT)
AS
BEGIN
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

DROP TABLE IF EXISTS #tmp;

SELECT NULL Invoice_Id,
       NULL Invoice_Sheet_Id,
       'GTN-CHECK' Message_Type,
       CONCAT('**ERROR** invoice group: ', @P_Invoice_Group_Id, ' has incorrect bank details. Please provide valid bank details ') Message,
       0 Is_Deleted,
       GETDATE() Created_On,
       0 Created_By,
       @P_Invoice_Group_Id Invoice_Group_Id,
       'E' Severity
	   INTO #tmp
FROM CapsPay.Pr_Invoice_Group ig WITH (NOLOCK)
    INNER JOIN CapsPay.Office_Bank_Mapping om WITH (NOLOCK)
        ON ig.Eor_Id = om.Eor_Id
           AND ig.Office_Id = om.Office_Id
           AND ig.Is_Deleted = 0
WHERE ig.Invoice_Group_Id = @P_Invoice_Group_Id
      AND ISNULL(om.Bank_Id, 0) != ISNULL(ig.Bank_Id, 0)
      AND ig.Is_Auto_Mode = 1
      AND ig.Is_Deleted = 0;

INSERT INTO CapsPay.Pr_Invoice_Messages
(
    Invoice_Id,
    Invoice_Sheet_Id,
    Message_Type,
    Message,
    Is_Deleted,
    Created_On,
    Created_By,
    Invoice_Group_Id,
    Severity
)
SELECT Invoice_Id,
    Invoice_Sheet_Id,
    Message_Type,
    Message,
    Is_Deleted,
    Created_On,
    Created_By,
    Invoice_Group_Id,
    Severity
FROM #tmp

UPDATE ig
SET ig.Status = 'ERRORED'
FROM CapsPay.Pr_Invoice_Group ig
JOIN #tmp t ON t.Invoice_Group_Id = ig.Invoice_Group_Id
WHERE ig.Invoice_Group_Id = @P_Invoice_Group_Id;

SELECT 1 AS invalidBankStatus
WHERE EXISTS(
SELECT 1 AS invalidBankStatus
FROM #tmp)
UNION ALL
SELECT 0 AS invalidBankStatus
WHERE NOT EXISTS(
SELECT 1 AS invalidBankStatus
FROM #tmp)

END
GO
