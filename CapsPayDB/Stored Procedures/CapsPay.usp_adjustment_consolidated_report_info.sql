SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE [CapsPay].[usp_Adjustment_consolidated_report_info] @P_Invoice_Group_Id BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    SELECT DISTINCT
           ig.Invoice_Group_Id AS invoiceGroupId,
           ig.Eor_Id AS eorId
    FROM CapsPay.Pr_Invoice_Group AS ig
        INNER JOIN CapsPay.Pr_Invoice AS inv
            ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
               AND inv.Is_Deleted = 0
        INNER JOIN CapsPay.Pa_Batch AS pb
            ON pb.Invoice_Id = inv.Invoice_Id
               AND pb.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project AS proj
            ON proj.Project_Id = pb.Project_Id
               AND proj.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Client cl
            ON cl.Client_Id = proj.Client_Id
               AND cl.Is_Deleted = 0
    WHERE ig.Is_Deleted = 0
          AND ig.Invoice_Group_Id = @P_Invoice_Group_Id
          AND pb.Batch_Type = 'Adjustment'
    GROUP BY ig.Invoice_Group_Id,
             ig.Eor_Id
    HAVING (
               COUNT(DISTINCT ISNULL(proj.Project_Id, 0)) > 1
               OR COUNT(DISTINCT ISNULL(cl.Client_Id, 0)) > 1
           );

END;

GO