SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE PROCEDURE [CapsPay].[usp_get_invoice_groups_for_wire_deductions] @P_Invoice_Group_Id VARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    DECLARE @sql NVARCHAR(MAX);

    DROP TABLE IF EXISTS #tmp_invoice_group_id;

    CREATE TABLE #tmp_invoice_group_id
    (
        invoice_group_id INT
    );

    SET @sql = N'INSERT INTO #tmp_invoice_group_id Select ' + REPLACE(@P_Invoice_Group_Id, ',', ' UNION ALL Select ');
    EXEC sp_executesql @sql;

    SELECT DISTINCT
           ps.Invoice_Group_Id AS invoiceGroupId,
           pri.Invoice_Num AS invoiceNumber,
		   prig.Eor_Id As eorId
    FROM #tmp_invoice_group_id tempInv
        JOIN CapsPay.Ps_Pay_Sheet ps WITH (NOLOCK)
            ON tempInv.invoice_group_id = ps.Invoice_Group_Id
               AND ps.Is_Deleted = 0
        JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        JOIN CapsPay.Tc_Timecard_Deduction ded
            ON ded.Timecard_Header_Id = tch.Timecard_Header_Id
               AND ded.Is_Deleted = 0
        JOIN CapsPay.Pr_Deduction_Type ded_type
            ON ded_type.Deduction_Type_Id = ded.Deduction_Type_Id
               AND ded_type.Is_Active = 1
			   AND ded_type.Is_Deleted = 0
        JOIN CapsPay.Pr_Invoice pri
            ON pri.Invoice_Group_Id = tempInv.invoice_group_id
               AND pri.Is_Deleted = 0
		JOIN CapsPay.Pr_Invoice_Group prig
			ON prig.Invoice_Group_Id = tempInv.invoice_group_id
			AND prig.Is_Deleted = 0
    WHERE ded_type.Deduction_Type LIKE 'wire%'
          AND ded_type.Deduction_Type != 'WIREFEE'
    ORDER BY ps.Invoice_Group_Id DESC;

END;