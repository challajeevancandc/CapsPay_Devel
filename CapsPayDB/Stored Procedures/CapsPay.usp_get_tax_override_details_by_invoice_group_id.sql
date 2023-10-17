SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE CapsPay.usp_get_tax_override_details_by_invoice_group_id @P_Invoice_Group_Id BIGINT
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN
    SELECT ps.Invoice_Group_Id,
           ps.Eor_Employee_Id,
           tch.Timecard_Header_Id,
           tax_override.Tax_Type_Id,
           tax_override.Tax_Override_Amount
    FROM CapsPay.Ps_Pay_Sheet ps
        JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        JOIN CapsPay.Tc_Tax_Override tax_override
            ON tax_override.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tax_override.Is_Deleted = 0
    WHERE ps.Invoice_Group_Id = @P_Invoice_Group_Id
          AND ps.Is_Deleted = 0
          AND ISNULL(tax_override.Tax_Override_Amount, 0) != 0;
END;



