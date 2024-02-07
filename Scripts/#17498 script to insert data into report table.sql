IF NOT EXISTS(SELECT 1
              FROM   CapsPay.Rp_Report
              WHERE  report_name = 'Batch Entry Audit(Excel)')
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
         VALUES
         (   'TJ_TRANSAUDIT_excel',    -- Report_Code - varchar(50)
             'Batch Entry Audit(Excel)',    -- Report_Name - varchar(100)
             0, -- Is_Usercol - bit
             0, -- Is_Kodak_Report - bit
             NULL,    -- Export_Dir - varchar(100)
             NULL,    -- Child_Report_Code - varchar(50)
             0, -- Is_Exportpdf - bit
             0, -- Is_Check - bit
             0, -- Is_Run_By_Invoice - bit
             0, -- Is_Run_By_Cpjn - bit
             0, -- Is_Generic_Disk_Export - bit
             0, -- Is_Deleted - bit
             0, -- Update_Count - int
             GETDATE(),    -- Updated_On - datetime
             10347,    -- Updated_By - int
             0, -- Is_Crystal - bit
             NULL,    -- File_Name - varchar(100)
             0, -- Output_File_Name_Style - smallint
             0, -- Is_Database_Connection - bit
             'CSV',    -- Report_Formats - varchar(45)
             'rp_batch_entry_audit_excel'     -- Sproc - varchar(45)
             )

      DECLARE @report_id BIGINT=(SELECT report_id
        FROM   CapsPay.Rp_Report
        WHERE  report_name = 'Batch Entry Audit(Excel)')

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
      WHERE  par.report_id = 391 AND par.Is_Deleted=0
  END
ELSE
  BEGIN
      SELECT 'script already executed'
  END