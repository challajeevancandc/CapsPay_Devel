SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_get_client_disk_report] @P_Invoice_Num BIGINT,
                                                        @P_Eor_Id      TINYINT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @V_Disk_Format VARCHAR(20)
      DECLARE @V_Sql NVARCHAR(Max)

      SELECT     TOP(1) @V_Disk_Format = COALESCE(prjDf.disk_format, clDsik.disk_format)
      FROM       Capspay.Ax_Disk_Format clDsik
      INNER JOIN Capspay.Cl_Client cl ON cl.disk_format_id = clDsik.disk_format_id
                                         AND cl.is_deleted = 0
      INNER JOIN Capspay.Cl_Project cp ON cp.client_id = cl.client_id
                                          AND cp.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch pb ON pb.project_id = cp.project_id
                                        AND pb.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                AND ig.is_deleted = 0
      LEFT JOIN  Capspay.Ax_Disk_Format prjDf ON prjDf.disk_format_id = cp.disk_format_id
      WHERE      @P_Eor_Id = ig.eor_id
                 AND @P_Invoice_Num = inv.invoice_num

      SET @V_Disk_Format = REPLACE(COALESCE(RTRIM(LTRIM(REPLACE(COALESCE(@V_Disk_Format, ''), '-', '_'))), ''), ' ', '_')

      IF (isnull(@V_Disk_Format, '') = '')
        SET @V_Disk_Format = 'Lajit'

      SET @V_Sql = RTRIM(LTRIM('TJ_COST_CODE_EXPORT_' )
                         + @V_Disk_Format)

      SELECT    rpt.report_id AS idReport,
                rpt.report_code AS reportCode,
                rpt.report_name AS reportName,
                rpt.is_usercol AS isUsercol,
                rpt.is_kodak_report AS isKodakReport,
                rpt.export_dir AS exportDir,
                rpt.child_report_code AS childReportCode,
                rpt.is_exportpdf AS isExportPdf,
                rpt.is_crystal AS isCrystal,
                rpt.output_file_name_style AS outputFileNameStyle,
                rpt.is_database_connection AS databaseConnectionNumber,
                rpt.is_check AS isCheck,
                rpt.is_run_by_invoice AS isRunByInvoice,
                rpt.is_run_by_cpjn AS isRunByCPJN,
                rpt.is_generic_disk_export AS isGenericDiskExport,
                rpt.file_name AS fileName,
                rpt.report_formats AS reportFormats,
                rpt.sproc AS sproc,
                0 AS child,
                0 AS diskExport,
                rpt.is_deleted AS deleted,
                rpt.update_count AS updateCount,
                rpt.updated_by AS updateUser,
                usr.user_id AS updateUserid,
                rpt.updated_on AS updateDatetime
      FROM      Capspay.Rp_Report rpt
      LEFT JOIN Capspay.Sys_Security_User usr ON usr.security_user_id = rpt.updated_by
      WHERE     rpt.is_deleted = 0
                AND rpt.report_code = @V_Sql
  END





GO
