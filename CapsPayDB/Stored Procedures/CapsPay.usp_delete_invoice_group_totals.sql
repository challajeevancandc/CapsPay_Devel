
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE CapsPay.usp_delete_invoice_group_totals 
@P_Invoice_Group_Id BIGINT ,
@P_User_Id          INT
AS 
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
DROP TABLE IF EXISTS #tmp_Invoice_Group_Totals_Id
SELECT igt.Invoice_Group_Totals_Id
INTO #tmp_Invoice_Group_Totals_Id
    FROM CapsPay.Invoice_Group_Totals igt WITH (NOLOCK)
    WHERE igt.Invoice_Group_Id = @P_Invoice_Group_Id
          AND igt.Is_Deleted = 0

UPDATE IGT
SET IGT.Is_Deleted = 1,
IGT.Updated_On=GETDATE(),
IGT.Updated_By=@P_User_Id
FROM CapsPay.Invoice_Group_Totals IGT
    JOIN #tmp_Invoice_Group_Totals_Id ig
        ON ig.Invoice_Group_Totals_Id = IGT.Invoice_Group_Totals_Id
END 

