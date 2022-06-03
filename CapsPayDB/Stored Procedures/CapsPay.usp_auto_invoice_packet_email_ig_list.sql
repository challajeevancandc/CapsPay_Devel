CREATE PROCEDURE CapsPay.usp_auto_invoice_packet_email_ig_list
AS
BEGIN
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
SET NOCOUNT ON;

DECLARE @sort VARCHAR(10)= IIF(DATEPART(MINUTE,GETDATE())<30, 'ASC','DESC');
DECLARE @sql NVARCHAR(MAX)=
'SELECT
        MAX(inv.Invoice_Num)                           AS invoiceNumber,
        inv_grp.Invoice_Group_Id                       AS invoiceGroupId,
        inv_grp.Client_Id                              AS clientId,
        ISNULL(inv_grp.Is_Sent_To_Accounting, 0)       AS isSentToAccounting,
        cl.Auto_Invoice_Report_Group_Id                AS autoInvoiceReportGroupId,
        ISNULL(inv_grp.Is_Auto_Invoice_Report_Sent, 0) AS isInvoiceReportSent,
        igclient.Am_Customer_Num                       AS amCustNum,
        inv_grp.Invoice_Rpt_Name                       AS reportName,
        inv_grp.Eor_Id                                 AS eorId,
        cp.Other_Invoice_Delivery                      AS otherInvoiceDelivery,
        inv_grp.Updated_By                             AS updatedBy
FROM
        CapsPay.Pr_Invoice_Group   inv_grp WITH (NOLOCK)
    INNER JOIN
        CapsPay.Pr_Invoice         inv WITH (NOLOCK)
            ON inv.Invoice_Group_Id     = inv_grp.Invoice_Group_Id
               AND  inv.Is_Deleted      = 0
    INNER JOIN
        CapsPay.Pa_Batch           b WITH (NOLOCK)
            ON b.Invoice_Id             = inv.Invoice_Id
               AND  b.Is_Deleted        = 0
    INNER JOIN
        CapsPay.Cl_Project         pr WITH (NOLOCK)
            ON pr.Project_Id            = b.Project_Id
               AND  pr.Is_Deleted       = 0
    INNER JOIN
        CapsPay.Cl_Client          cl WITH (NOLOCK)
            ON cl.Client_Id             = pr.Client_Id
               AND  cl.Is_Deleted       = 0
    LEFT JOIN
        CapsPay.Cl_Client_Protocol cp WITH (NOLOCK)
            ON cp.Client_Id             = cl.Client_Id
               AND  cp.Is_Deleted       = 0
    INNER JOIN
        CapsPay.Cl_Client          igclient
            ON igclient.Client_Id       = inv_grp.Client_Id
               AND  igclient.Is_Deleted = 0
WHERE
        ISNULL(inv_grp.Is_Auto_Invoice_Report_Sent, 0) = 0
        AND ISNULL(inv_grp.Is_Sent_To_Accounting, 0)   = 1
        AND ISNULL(cl.Is_Auto_Send_Invoice, 0)         = 1
        AND ISNULL(cl.Auto_Invoice_Report_Group_Id, 0) != 0
        AND CONVERT(DATE, inv_grp.Hold_Release_On)     >= DATEADD(DAY, -1, CONVERT(DATE, GETDATE()))
GROUP BY
        inv_grp.Invoice_Group_Id,
        inv_grp.Client_Id,
        ISNULL(inv_grp.Is_Sent_To_Accounting, 0),
        cl.Auto_Invoice_Report_Group_Id,
        ISNULL(inv_grp.Is_Auto_Invoice_Report_Sent, 0),
        igclient.Am_Customer_Num,
        inv_grp.Invoice_Rpt_Name,
        inv_grp.Eor_Id,
        cp.Other_Invoice_Delivery,
        inv_grp.Updated_By
ORDER BY
        invoiceGroupId '+@sort+' OFFSET 0 ROWS FETCH NEXT 30 ROWS ONLY';
--PRINT @sql;
EXEC sys.sp_executesql @sql;
END;


