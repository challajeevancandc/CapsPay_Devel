SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON 
GO 
CREATE PROCEDURE CapsPay.rp_hot_budget_export 
(
   @P_Batch_Id BIGINT,
   @P_Invoice_Num BIGINT,
   @P_Invoice_Group_Id BIGINT,
   @P_Report_Format VARCHAR(20),
   @P_User_Id INT
)
AS
BEGIN
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;


SELECT '001' AS [Line Number], 
'test employee' AS Payee


END

