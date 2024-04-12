CREATE PROCEDURE CapsPay.usp_get_invoice_search_details_fms
    @P_Invoice_Group_Id BIGINT,
    @P_Invoice_Num BIGINT,
    @P_Batch_Id BIGINT,
    @P_Am_Customer_Num VARCHAR(15)
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN
    SELECT DISTINCT
           Batch_Id AS batchId,
           Invoice_Num AS invoiceNum,
           Invoice_Group_Id AS invoiceGroupId,
           amCustomerNum AS amCustomerNum
    FROM
    (
        SELECT pb.Batch_Id,
               inv.Invoice_Num,
               ig.Invoice_Group_Id,
               cl.Am_Customer_Num AS amCustomerNum
        FROM CapsPay.Pr_Invoice_Group ig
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
               cl.Am_Customer_Num AS amCustomerNum
        FROM CapsPay.Pr_Invoice_Group ig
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
               cl.Am_Customer_Num AS amCustomerNum
        FROM CapsPay.Pr_Invoice_Group ig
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
        UNION
        SELECT pb.Batch_Id,
               inv.Invoice_Num,
               ig.Invoice_Group_Id,
               cl.Am_Customer_Num AS amCustomerNum
        FROM CapsPay.Pr_Invoice_Group ig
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
              AND cl.Am_Customer_Num = @P_Am_Customer_Num
              AND
              (
                  @P_Invoice_Group_Id IS NULL
                  OR ig.Invoice_Group_Id = @P_Invoice_Group_Id
              )
              AND
              (
                  @P_Invoice_Num IS NULL
                  OR inv.Invoice_Num = @P_Invoice_Num
              )
              AND
              (
                  pb.Batch_Id = @P_Batch_Id
                  OR @P_Batch_Id IS NULL
              )
    ) a;
END;


