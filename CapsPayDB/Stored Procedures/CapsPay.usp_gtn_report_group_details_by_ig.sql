CREATE PROCEDURE CapsPay.usp_gtn_report_group_details_by_ig 
								(@P_Invoice_Group_Id BIGINT)
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    DECLARE @V_Invoice_Group_Id BIGINT = @P_Invoice_Group_Id;

    ;WITH igDetails
    AS (   SELECT
               ig.Project_Id       AS projectId,
               ig.Client_Id        AS clientId,
               ig.Status           AS status,
               ig.Pay_Date         AS payDate,
               ig.Bank_Id          AS bankId,
               ig.Invoice_Group_Id AS invoiceGroupId
           FROM
               CapsPay.Pr_Invoice_Group ig WITH (NOLOCK)
           WHERE
               ig.Is_Deleted = 0
               AND ig.Invoice_Group_Id = @V_Invoice_Group_Id),
          reportGroupId
    AS (   SELECT  DISTINCT
                   COALESCE(pb.Report_Group_Id, proj.Report_Group_Id, cl.Report_Group_Id) AS reportGroupId,
                   ig.projectId,
                   ig.clientId,
                   proj_ig.Proj_Name                                                      AS projName,
                   ig.status,
                   ig.payDate,
                   ig.bankId,
                   ig.invoiceGroupId,
                   proj.Disk_Format_Id                                                    AS projDiskFormatId,
                   cl.Disk_Format_Id                                                      AS clientDiskFormatId
           FROM
                   igDetails               ig
               JOIN
                   CapsPay.Pr_Invoice      inv
                       ON inv.Invoice_Group_Id = ig.invoiceGroupId
                          AND inv.Is_Deleted = 0
               JOIN
                   CapsPay.Cl_Project      proj_ig
                       ON proj_ig.Project_Id = ig.projectId
                          AND proj_ig.Is_Deleted = 0
               JOIN
                   CapsPay.Pa_Batch        pb
                       ON pb.Invoice_Id = inv.Invoice_Id
                          AND pb.Is_Deleted = 0
               JOIN
                   CapsPay.Cl_Project      proj
                       ON proj.Project_Id = pb.Project_Id
                          AND proj.Is_Deleted = 0
               JOIN
                   CapsPay.Cl_Client       cl
                       ON cl.Client_Id = proj.Client_Id
                          AND cl.Is_Deleted = 0
               JOIN
                   CapsPay.Rp_Report_Group rg
                       ON rg.Report_Group_Id = COALESCE(pb.Report_Group_Id, proj.Report_Group_Id, cl.Report_Group_Id)
                          AND rg.Is_Deleted = 0)
    SELECT
            report.Report_Id                                                          AS reportId,
            report.Report_Name                                                        AS reportName,
            report.Is_Crystal                                                         AS isCrystal,
            report.File_Name                                                          AS fileName,
            report.Is_Check                                                           AS isCheck,
            report.Child_Report_Code                                                  AS childReportCode,
            report.Is_Generic_Disk_Export                                             AS isGenericDiskExport,
            CASE
                WHEN reportGroup.Is_Break_On_Cpjn = 1
                    THEN
                    report.Is_Run_By_Cpjn
                ELSE
                    0
            END                                                                       AS isRunByCPJN,
            CASE
                WHEN reportGroup.Is_Break_On_Cpjn = 0
                    THEN
                    report.Is_Run_By_Invoice
                ELSE
                    0
            END                                                                       AS isRunByInvoice,
            groupDetail.Report_Group_Id                                               AS reportGroupId,
            reportGroupId.projectId                                                   AS projectId,
            CASE
                WHEN COALESCE(reportGroup.Is_Edit_Copies, 0) > 0
                    THEN
                    COALESCE(reportGroup.Is_Edit_Copies, 0)
                ELSE
                    1
            END                                                                       AS isGroupEditCopies,
            CASE
                WHEN COALESCE(reportGroup.Invoice_Copies, 0) > 0
                    THEN
                    COALESCE(reportGroup.Invoice_Copies, 0)
                ELSE
                    1
            END                                                                       AS isGroupInvoiceCopies,
            COALESCE(groupDetailProject.Is_Edit_Copies, groupDetail.Is_Edit_Copies)   AS isEditCopies,
            COALESCE(groupDetailProject.Invoice_Copies, groupDetail.Invoice_Copies)   AS isInvoiceCopies,
            COALESCE(groupDetailProject.Is_Batch_Copies, groupDetail.Is_Batch_Copies) AS isBatchCopies,
            COALESCE(groupDetailProject.Report_Order, groupDetail.Report_Order)       AS reportOrder,
            reportGroupId.projName                                                    AS projectName,
            ax.Disk_Format                                                            AS diskFormat,
            reportGroupId.reportGroupId,
            reportGroupId.projectId,
            reportGroupId.clientId,
            reportGroupId.status,
            reportGroupId.payDate,
            reportGroupId.bankId,
            reportGroupId.invoiceGroupId
    FROM
            reportGroupId
        INNER JOIN
            CapsPay.Rp_Report_Group_Detail         groupDetail WITH (NOLOCK)
                ON groupDetail.Report_Group_Id = reportGroupId.reportGroupId
                   AND groupDetail.Is_Deleted = 0
        INNER JOIN
            CapsPay.Rp_Report_Group                reportGroup WITH (NOLOCK)
                ON groupDetail.Report_Group_Id = reportGroup.Report_Group_Id
        INNER JOIN
            CapsPay.Rp_Report                      report WITH (NOLOCK)
                ON report.Report_Id = groupDetail.Report_Id
                   AND report.Is_Deleted = 0
        LEFT JOIN
            CapsPay.Ax_Disk_Format                 ax WITH (NOLOCK)
                ON ax.Disk_Format_Id = COALESCE(reportGroupId.projDiskFormatId, reportGroupId.clientDiskFormatId)
        LEFT JOIN
            CapsPay.Rp_Report_Group_Detail_Project groupDetailProject WITH (NOLOCK)
                ON report.Report_Id = groupDetailProject.Report_Id
                   AND groupDetailProject.Project_Id = reportGroupId.projectId
                   AND groupDetailProject.Is_Deleted = 0
    ORDER BY
            reportOrder;

END;