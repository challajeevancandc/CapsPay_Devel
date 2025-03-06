CREATE PROCEDURE CapsPay.usp_gtn_report_group_details_by_ig 
								(@P_Invoice_Group_Id BIGINT)
AS
BEGIN
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

Declare @V_Invoice_Group_Id BIGINT = @P_Invoice_Group_Id;

;with igDetails
AS
(
SELECT ig.project_id AS projectId,
	   ig.client_id AS clientId,
	   ig.status AS status,
	   ig.pay_date AS payDate,
	   ig.bank_id AS bankId,
	   ig.Invoice_Group_Id AS invoiceGroupId
FROM   Capspay.Pr_Invoice_Group ig WITH (NOLOCK)
WHERE  ig.is_deleted = 0 
AND ig.Invoice_Group_Id = @V_Invoice_Group_Id),
reportGroupId
AS
(
SELECT  DISTINCT
                   COALESCE(pb.Report_Group_Id, proj.Report_Group_Id, cl.Report_Group_Id) AS reportGroupId,
                   ig.projectId,
                   ig.clientId,
                   proj_ig.Proj_Name                                                      AS projName,
                   ig.status,
                   ig.payDate,
                   ig.bankId,
                   ig.invoiceGroupId,
                   proj_ig.Disk_Format_Id                                                    AS projDiskFormatId,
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

		SELECT    DISTINCT  
			report.report_id AS reportId,
			report.report_name AS reportName,
			report.Is_Crystal AS isCrystal,
			report.file_name AS fileName,
			report.is_check AS isCheck,
			report.child_report_code AS childReportCode,
			report.is_generic_disk_export AS isGenericDiskExport,
			CASE
			  WHEN reportGroup.is_break_on_cpjn = 1 THEN
			    report.is_run_by_cpjn
			  ELSE
			    0
			END AS isRunByCPJN,
			CASE
			  WHEN reportGroup.is_break_on_cpjn = 0 THEN
			    report.is_run_by_invoice
			  ELSE
			    0
			END AS isRunByInvoice,
			groupDetail.report_group_id AS reportGroupId,
			reportGroupId.projectId AS projectId,
			CASE
			  WHEN COALESCE(reportGroup.is_edit_copies, 0) > 0 THEN
			    COALESCE(reportGroup.is_edit_copies, 0)
			  ELSE
			    1
			END AS isGroupEditCopies,
			CASE
			  WHEN COALESCE(reportGroup.invoice_copies, 0) > 0 THEN
			    COALESCE(reportGroup.invoice_copies, 0)
			  ELSE
			    1
			END AS isGroupInvoiceCopies,
			COALESCE(groupDetailProject.is_edit_copies, groupDetail.is_edit_copies) AS isEditCopies,
			COALESCE(groupDetailProject.invoice_copies, groupDetail.invoice_copies) AS isInvoiceCopies,
			COALESCE(groupDetailProject.is_batch_copies, groupDetail.is_batch_copies) AS isBatchCopies,
			COALESCE(groupDetailProject.report_order, groupDetail.report_order) AS reportOrder,
			reportGroupId.projName AS projectName,
			ax.Disk_Format AS diskFormat,
            reportGroupId.reportGroupId,
		    reportGroupId.projectId,
		    reportGroupId.clientId,
	        reportGroupId.status,
	        reportGroupId.payDate,
	        reportGroupId.bankId,
	        reportGroupId.invoiceGroupId
	    FROM       reportGroupId
		INNER JOIN 
		Capspay.Rp_Report_Group_Detail groupDetail WITH (NOLOCK) ON groupDetail.report_group_id = reportGroupId.reportGroupId
																	AND groupDetail.is_deleted = 0
	    INNER JOIN Capspay.Rp_Report_Group reportGroup  WITH (NOLOCK) ON groupDetail.report_group_id = reportGroup.report_group_id
	    INNER JOIN Capspay.Rp_Report report  WITH (NOLOCK) ON report.report_id = groupDetail.report_id AND report.is_deleted = 0
	    LEFT JOIN CapsPay.Ax_Disk_Format ax WITH (NOLOCK) ON ax.Disk_Format_Id = COALESCE(reportGroupId.projDiskFormatId, reportGroupId.clientDiskFormatId)
	    LEFT JOIN  Capspay.Rp_Report_Group_Detail_Project groupDetailProject  WITH (NOLOCK) ON report.report_id = groupDetailProject.report_id
	                                                                            AND groupDetailProject.project_id = reportGroupId.projectId
	                                                                            AND groupDetailProject.is_deleted = 0
	    ORDER      BY
	      reportOrder; 




END