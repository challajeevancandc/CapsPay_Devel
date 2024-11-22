CREATE PROCEDURE CapsPay.get_invoice_numbers_for_sage_export
    (@P_Limit INT)
AS
    BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
        SELECT
                inv.Invoice_Num AS invoiceNum,
                ig.Eor_Id       AS eorId,
				inv.Invoice_Id AS invoiceId
        FROM
                CapsPay.Pr_Invoice_Group ig
            JOIN
                CapsPay.Pr_Invoice       inv
                    ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                       AND  inv.Is_Deleted  = 0
            JOIN
                CapsPay.Cl_Client        cl
                    ON cl.Client_Id         = ig.Client_Id
                       AND  cl.Is_Deleted   = 0
        WHERE
                ig.Is_Sent_To_Accounting = 1
                AND cl.Is_Sage_Export    = 1
                AND inv.Sage_Exported_On IS NULL
				AND ig.Hold_Release_On >= DATEADD(DAY,-7,GETDATE())
        ORDER BY
                inv.Invoice_Num DESC OFFSET 0 ROWS FETCH NEXT @P_Limit ROW ONLY;
    END;









