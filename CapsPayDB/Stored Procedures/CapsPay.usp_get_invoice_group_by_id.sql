SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE CapsPay.usp_get_invoice_group_by_id @P_Invoice_Group_Id BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    SELECT Invoice_Group_Id AS invoiceGroupId,
           Eor_Id AS eorId,
           Client_Id AS clientId,
           Project_Id AS projectId,
           Office_Id AS officeId,
           Invoice_Office_Id AS invoiceOfficeId,
           Wc_Group_Id AS wcGroupId,
           Due_Date AS dueDate,
           Pay_Date AS payDate,
           Status AS status,
           Is_Gtn_Ran AS isGtnRan,
           Is_Error AS isError,
           Is_Finalized AS isFinalized,
           Is_Check_Reissue AS isCheckReissue,
           Is_Check_Numbers_Assigned AS isCheckNumbersAssigned,
           Is_Checks_Printed AS isChecksPrinted,
           Is_Dd_Created AS isDdCreated,
           Is_Sent_To_Accounting AS isSentToAccounting,
           Is_On_Hold AS isOnHold,
           Is_Deleted AS isDeleted,
           Update_Count AS updateCount,
           Created_On AS createdOn,
           Finalized_Date AS finalizedDate,
           Updated_On AS updatedOn,
           Updated_By AS updatedBy,
           Bank_Id AS bankId,
           Bank_Dd_Id AS bankDdId,
           Is_Executive_Pay AS isExecutivePay,
           Is_Prior_Year_W2 AS isPriorYearW2,
           Is_Adjusted_Pre_Close_W2 AS isAdjustedPreCloseW2,
           Dd_Effective_Date AS ddEffectiveDate,
           Is_Invoice_Locked_For_ACH_Debit AS isInvoiceLockedForACHDebit,
           Is_ACH_Debit AS isAchDebit
    FROM CapsPay.Pr_Invoice_Group WITH (NOLOCK)
    WHERE Invoice_Group_Id = @P_Invoice_Group_Id
          AND Is_Deleted = 0;
END;


