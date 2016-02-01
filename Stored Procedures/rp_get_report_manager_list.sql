DROP PROCEDURE rp_get_report_manager_list

GO

CREATE PROCEDURE rp_get_report_manager_list (@p_Report_Inteval SMALLINT,-- 0-Today, 5-Last 5 Days, 30-Last month, 90-Last 3 months, 365-Last year,1-All time,
                                             @p_based_on       VARCHAR(15),
                                             @p_based_on_id    BIGINT,
                                             @p_report_types   VARCHAR(10),
                                             @p_program_types  BIT,-- 1-Crystal, 0-Jasper, NULL-All,
                                             @p_User_Id        INT)
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
  BEGIN
      SELECT    rp.report_audit_id AS reportAuditId,
                rp.report_name_id AS reportNameId,
                rp.file_name AS fileName,
                rp.file_name AS fileExt,
                rp.report_id AS reportId,
                rp.security_user_id AS userId,
                rp.eor_id AS eorId,
                rp.invoice_group_id AS invoiceGroupId,
                rp.report_params AS params,
                rp.created_on AS createDatetime,
                rp.report_complete_datetime AS reportCompleteDatetime,
                rp.build_elap_time AS buildElapTime,
                --,rp.id_file_server as fileServerId
                rp.report_submit_type AS reportSubmitType,
                rp.is_crystal AS isCrystal,
                rp.is_pdf_only AS pdfOnly,
                rp.is_user_viewable AS userViewable,
                rp.viewed_datetime AS viewedDateTime,
                rp.viewer_id AS viewerId,
                rp.viewed_count AS viewedCount,
                rp.remove_datetime AS removeDatetime,
                rp.report_group_id AS reportGroupId,
                rp.project_id AS projectId,
                rp.batch_id AS batchId,
                rp.is_error AS isError
      FROM      capspay.rp_report_audit rp WITH ( NOLOCK )
      LEFT JOIN capspay.pr_invoice_group invGrp WITH ( NOLOCK ) ON invGrp.invoice_group_id = rp.invoice_group_id
      LEFT JOIN capspay.pa_batch paBch WITH ( NOLOCK ) ON paBch.batch_id = rp.batch_id
      WHERE     rp.security_user_id = @p_User_Id
                AND rp.is_user_viewable = 1
                AND rp.remove_datetime IS NULL
                AND (@p_Report_Inteval = 0
                     AND CONVERT(DATE, rp.Created_On) = CONVERT(DATE, GETDATE())
                      OR (@p_Report_Inteval = 5
                          AND CONVERT(DATE, rp.Created_On) >= DATEADD(DAY, -5, GETDATE()))
                      OR (@p_Report_Inteval = 30
                          AND CONVERT(DATE, rp.Created_On) >= DATEADD(MONTH, -1, GETDATE()))
                      OR (@p_Report_Inteval = 90
                          AND CONVERT(DATE, rp.Created_On) >= DATEADD(MONTH, -3, GETDATE()))
                      OR (@p_Report_Inteval = 365
                          AND CONVERT(DATE, rp.Created_On) >= DATEADD(YEAR, -1, GETDATE())))
                AND iif(@p_based_on = 'Batch', rp.batch_id, iif(@p_based_on = 'Invoice Group', rp.invoice_group_id, iif(@p_based_on = 'Client', invGrp.client_id, @p_based_on_id))) = @p_based_on_id
                AND (@p_report_types IS NULL
                      OR rp.report_submit_type = @p_report_types)
                AND (@p_program_types IS NULL
                      OR rp.is_crystal = @p_program_types)
  END

GO