CREATE PROCEDURE CapsPay.usp_get_invoice_search_details_fms
    @P_Invoice_Group_Id BIGINT,
    @P_Invoice_Num BIGINT,
    @P_Batch_Id BIGINT
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN
    SELECT DISTINCT
           Batch_Id AS batchId,
           Invoice_Num AS invoiceNum,
           Invoice_Group_Id AS invoiceGroupId,
		   Check_number AS chknumber
    FROM
    (
        SELECT pb.Batch_Id,
               inv.Invoice_Num,
               ig.Invoice_Group_Id,
			   ps.check_number
        FROM CapsPay.Pr_Invoice_Group ig
		    JOIN capspay.Ps_Pay_Sheet ps
		         ON ps.Invoice_Group_Id=ig.Invoice_Group_Id
		           AND ps.Is_Deleted=0
            JOIN CapsPay.Cl_Client cl
                 ON cl.Client_Id = ig.Client_Id
                   AND cl.Is_Deleted = 0
            JOIN CapsPay.Pr_Invoice inv
                 ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                   AND inv.Is_Deleted = 0
            JOIN CapsPay.Pa_Batch pb
                 ON pb.Invoice_Id = inv.Invoice_Id
                   AND pb.Is_Deleted = 0
        WHERE ig.Is_Deleted = 0
              AND ig.Is_Sent_To_Accounting = 1
              AND ig.File_Reference_Id IS NOT NULL
              AND ig.Invoice_Group_Id = @P_Invoice_Group_Id
        UNION ALL
        SELECT pb.Batch_Id,
               inv.Invoice_Num,
               ig.Invoice_Group_Id,
			   ps.check_number
          FROM CapsPay.Pr_Invoice_Group ig
		    JOIN capspay.Ps_Pay_Sheet ps
		        ON ps.Invoice_Group_Id=ig.Invoice_Group_Id
		           AND ps.Is_Deleted=0
            JOIN CapsPay.Cl_Client cl
                ON cl.Client_Id = ig.Client_Id
                   AND cl.Is_Deleted = 0
            JOIN CapsPay.Pr_Invoice inv
                ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                   AND inv.Is_Deleted = 0
            JOIN CapsPay.Pa_Batch pb
                ON pb.Invoice_Id = inv.Invoice_Id
                   AND pb.Is_Deleted = 0
        WHERE ig.Is_Deleted = 0
              AND ig.Is_Sent_To_Accounting = 1
              AND ig.File_Reference_Id IS NOT NULL
              AND inv.Invoice_Num = @P_Invoice_Num
        UNION ALL
        SELECT pb.Batch_Id,
               inv.Invoice_Num,
               ig.Invoice_Group_Id,
			   ps.check_number
         FROM CapsPay.Pr_Invoice_Group ig
		   JOIN capspay.Ps_Pay_Sheet ps
		        ON ps.Invoice_Group_Id=ig.Invoice_Group_Id
		           AND ps.Is_Deleted=0
            JOIN CapsPay.Cl_Client cl
                ON cl.Client_Id = ig.Client_Id
                   AND cl.Is_Deleted = 0
            JOIN CapsPay.Pr_Invoice inv
                ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                   AND inv.Is_Deleted = 0
            JOIN CapsPay.Pa_Batch pb
                ON pb.Invoice_Id = inv.Invoice_Id
                   AND pb.Is_Deleted = 0
        WHERE ig.Is_Deleted = 0
              AND ig.Is_Sent_To_Accounting = 1
              AND ig.File_Reference_Id IS NOT NULL
              AND pb.Batch_Id = @P_Batch_Id
     
    ) a;
END;



