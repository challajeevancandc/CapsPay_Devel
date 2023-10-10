SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE CapsPay.usp_get_tax_override_details_by_invoice_group_id @P_Invoice_Group_Id BIGINT
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN
    SELECT tch.Eor_Employee_Id AS eorEmployeeId,
           pay.Tax_Type AS taxType,
           SUM(taxover.Tax_Override_Amount) AS taxOverrideAmount
    FROM CapsPay.Pr_Invoice inv
        JOIN CapsPay.Pa_Batch pb
            ON pb.Invoice_Id = inv.Invoice_Id
               AND pb.Is_Deleted = 0
        JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Batch_Id = pb.Batch_Id
               AND tch.Is_Deleted = 0
        JOIN CapsPay.Tc_Tax_Override taxover
            ON taxover.Timecard_Header_Id = tch.Timecard_Header_Id
               AND taxover.Is_Deleted = 0
        JOIN CapsPay.Pr_Tax_Type pay
            ON pay.Tax_Type_Id = taxover.Tax_Type_Id
               AND pay.Is_Deleted = 0
    WHERE inv.Invoice_Group_Id = @P_Invoice_Group_Id
    GROUP BY tch.Eor_Employee_Id,
             pay.Tax_Type;
END;



