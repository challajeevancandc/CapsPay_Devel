IF NOT EXISTS(SELECT 1
              FROM   CapsPay.Rp_Report
              WHERE  report_name = 'Batch Entry Audit Features - Sharp')
  BEGIN
      INSERT INTO CapsPay.Rp_Report
                  (report_code,
                   report_name,
                   is_usercol,
                   is_kodak_report,
                   export_dir,
                   child_report_code,
                   is_exportpdf,
                   is_check,
                   is_run_by_invoice,
                   is_run_by_cpjn,
                   is_generic_disk_export,
                   is_deleted,
                   update_count,
                   updated_on,
                   updated_by,
                   is_crystal,
                   file_name,
                   output_file_name_style,
                   is_database_connection,
                   report_formats,
                   sproc)
      SELECT 'TJ_TRANSAUDIT_FEATURES_SHARP' AS Report_Code,
             'Batch Entry Audit Features - Sharp' AS Report_Name,
             is_usercol,
             is_kodak_report,
             export_dir,
             child_report_code,
             is_exportpdf,
             is_check,
             is_run_by_invoice,
             is_run_by_cpjn,
             is_generic_disk_export,
             is_deleted,
             update_count,
             GETDATE() Updated_On,
             10347 Updated_By,
             is_crystal,
             'batch_entry_audit_features_sharp.jasper' AS File_Name,
             output_file_name_style,
             is_database_connection,
             report_formats,
             sproc
      FROM   CapsPay.Rp_Report rpt
      WHERE  rpt.report_id = 984

      DECLARE @report_id BIGINT=(SELECT report_id
        FROM   CapsPay.Rp_Report
        WHERE  report_name = 'Batch Entry Audit Features - Sharp')

      INSERT INTO CapsPay.Rp_Report_Param
                  (report_id,
                   param_id,
                   display_order,
                   param_code,
                   param_prompt,
                   source_sql,
                   default_sql,
                   is_required,
                   is_ignore_if_empty,
                   is_deleted,
                   update_count,
                   updated_on,
                   updated_by)
      SELECT @report_id AS Report_Id,
             param_id,
             display_order,
             param_code,
             param_prompt,
             source_sql,
             default_sql,
             is_required,
             is_ignore_if_empty,
             0 AS Is_Deleted,
             0 AS Update_Count,
             GETDATE() AS Updated_On,
             10347 AS Updated_By
      FROM   CapsPay.Rp_Report_Param par
      WHERE  par.report_id = 984
  END
ELSE
  BEGIN
      SELECT 'script already executed'
  END