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
VALUES      ( 'TJ_VENDOR_DEDUCTION_AUDIT',-- Report_Code - varchar(50)
              'Vendor Deduction Report - Audit',-- Report_Name - varchar(100)
              NULL,-- Is_Usercol - bit
              NULL,-- Is_Kodak_Report - bit
              '',-- Export_Dir - varchar(100)
              '',-- Child_Report_Code - varchar(50)
              NULL,-- Is_Exportpdf - bit
              NULL,-- Is_Check - bit
              NULL,-- Is_Run_By_Invoice - bit
              NULL,-- Is_Run_By_Cpjn - bit
              NULL,-- Is_Generic_Disk_Export - bit
              0,-- Is_Deleted - bit
              0,-- Update_Count - int
              GETDATE(),-- Updated_On - datetime
              6736,-- Updated_By - int
              0,-- Is_Crystal - bit
              'Vendor_deduction_report_audit.jasper',-- File_Name - varchar(100)
              0,-- Output_File_Name_Style - smallint
              0,-- Is_Database_Connection - bit
              'XLS,CSV',-- Report_Formats - varchar(45)
              NULL -- Sproc - varchar(45)
)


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
VALUES      ((SELECT report_id
              FROM   CapsPay.Rp_Report
              WHERE  report_code = 'TJ_VENDOR_DEDUCTION_AUDIT'),-- Report_Id - int
             92,-- Param_Id - smallint
             1,-- Display_Order - smallint
             'Customer#',-- Param_Code - varchar(255)
             'Customer#',-- Param_Prompt - varchar(255)
             '',-- Source_Sql - varchar(4000)
             '',-- Default_Sql - varchar(4000)
             0,-- Is_Required - bit
             NULL,-- Is_Ignore_If_Empty - bit
             0,-- Is_Deleted - bit
             0,-- Update_Count - int
             GETDATE(),-- Updated_On - datetime
             6736 -- Updated_By - int
),
            ( (SELECT report_id
               FROM   CapsPay.Rp_Report
               WHERE  report_code = 'TJ_VENDOR_DEDUCTION_AUDIT'),-- Report_Id - int
              4,-- Param_Id - smallint
              2,-- Display_Order - smallint
              NULL,-- Param_Code - varchar(255)
              NULL,-- Param_Prompt - varchar(255)
              '',-- Source_Sql - varchar(4000)
              '',-- Default_Sql - varchar(4000)
              0,-- Is_Required - bit
              NULL,-- Is_Ignore_If_Empty - bit
              0,-- Is_Deleted - bit
              0,-- Update_Count - int
              GETDATE(),-- Updated_On - datetime
              6736 -- Updated_By - int
),
            ( (SELECT report_id
               FROM   CapsPay.Rp_Report
               WHERE  report_code = 'TJ_VENDOR_DEDUCTION_AUDIT'),-- Report_Id - int
              72,-- Param_Id - smallint
              3,-- Display_Order - smallint
              NULL,-- Param_Code - varchar(255)
              NULL,-- Param_Prompt - varchar(255)
              '',-- Source_Sql - varchar(4000)
              '',-- Default_Sql - varchar(4000)
              0,-- Is_Required - bit
              NULL,-- Is_Ignore_If_Empty - bit
              0,-- Is_Deleted - bit
              0,-- Update_Count - int
              GETDATE(),-- Updated_On - datetime
              6736 -- Updated_By - int
), ( (SELECT report_id
               FROM   CapsPay.Rp_Report
               WHERE  report_code = 'TJ_VENDOR_DEDUCTION_AUDIT'),-- Report_Id - int
              5,-- Param_Id - smallint
              4,-- Display_Order - smallint
              NULL,-- Param_Code - varchar(255)
              NULL,-- Param_Prompt - varchar(255)
              '',-- Source_Sql - varchar(4000)
              '',-- Default_Sql - varchar(4000)
              0,-- Is_Required - bit
              NULL,-- Is_Ignore_If_Empty - bit
              0,-- Is_Deleted - bit
              0,-- Update_Count - int
              GETDATE(),-- Updated_On - datetime
              6736 -- Updated_By - int
),
( (SELECT report_id
               FROM   CapsPay.Rp_Report
               WHERE  report_code = 'TJ_VENDOR_DEDUCTION_AUDIT'),-- Report_Id - int
              6,-- Param_Id - smallint
              5,-- Display_Order - smallint
              NULL,-- Param_Code - varchar(255)
              NULL,-- Param_Prompt - varchar(255)
              '',-- Source_Sql - varchar(4000)
              '',-- Default_Sql - varchar(4000)
              0,-- Is_Required - bit
              NULL,-- Is_Ignore_If_Empty - bit
              0,-- Is_Deleted - bit
              0,-- Update_Count - int
              GETDATE(),-- Updated_On - datetime
              6736 -- Updated_By - int
),
 ((SELECT report_id
               FROM   CapsPay.Rp_Report
               WHERE  report_code = 'TJ_VENDOR_DEDUCTION_AUDIT'),-- Report_Id - int
              55,-- Param_Id - smallint
              6,-- Display_Order - smallint
              NULL,-- Param_Code - varchar(255)
              NULL,-- Param_Prompt - varchar(255)
              '',-- Source_Sql - varchar(4000)
              '',-- Default_Sql - varchar(4000)
              0,-- Is_Required - bit
              NULL,-- Is_Ignore_If_Empty - bit
              0,-- Is_Deleted - bit
              0,-- Update_Count - int
              GETDATE(),-- Updated_On - datetime
              6736 -- Updated_By - int
),
 ((SELECT report_id
               FROM   CapsPay.Rp_Report
               WHERE  report_code = 'TJ_VENDOR_DEDUCTION_AUDIT'),-- Report_Id - int
              51,-- Param_Id - smallint
              7,-- Display_Order - smallint
              NULL,-- Param_Code - varchar(255)
              NULL,-- Param_Prompt - varchar(255)
              '',-- Source_Sql - varchar(4000)
              '',-- Default_Sql - varchar(4000)
              0,-- Is_Required - bit
              NULL,-- Is_Ignore_If_Empty - bit
              0,-- Is_Deleted - bit
              0,-- Update_Count - int
              GETDATE(),-- Updated_On - datetime
              6736 -- Updated_By - int
),
            ( (SELECT report_id
               FROM   CapsPay.Rp_Report
               WHERE  report_code = 'TJ_VENDOR_DEDUCTION_AUDIT'),-- Report_Id - int
              8,-- Param_Id - smallint
              8,-- Display_Order - smallint
              NULL,-- Param_Code - varchar(255)
              NULL,-- Param_Prompt - varchar(255)
              '',-- Source_Sql - varchar(4000)
              '',-- Default_Sql - varchar(4000)
              0,-- Is_Required - bit
              NULL,-- Is_Ignore_If_Empty - bit
              0,-- Is_Deleted - bit
              0,-- Update_Count - int
              GETDATE(),-- Updated_On - datetime
              6736 -- Updated_By - int
),
            ( (SELECT report_id
               FROM   CapsPay.Rp_Report
               WHERE  report_code = 'TJ_VENDOR_DEDUCTION_AUDIT'),-- Report_Id - int
              9,-- Param_Id - smallint
              9,-- Display_Order - smallint
              NULL,-- Param_Code - varchar(255)
              NULL,-- Param_Prompt - varchar(255)
              '',-- Source_Sql - varchar(4000)
              '',-- Default_Sql - varchar(4000)
              0,-- Is_Required - bit
              NULL,-- Is_Ignore_If_Empty - bit
              0,-- Is_Deleted - bit
              0,-- Update_Count - int
              GETDATE(),-- Updated_On - datetime
              6736 -- Updated_By - int
),
            ( (SELECT report_id
               FROM   CapsPay.Rp_Report
               WHERE  report_code = 'TJ_VENDOR_DEDUCTION_AUDIT'),-- Report_Id - int
              11,-- Param_Id - smallint
              10,-- Display_Order - smallint
              NULL,-- Param_Code - varchar(255)
              NULL,-- Param_Prompt - varchar(255)
              '',-- Source_Sql - varchar(4000)
              '',-- Default_Sql - varchar(4000)
              0,-- Is_Required - bit
              NULL,-- Is_Ignore_If_Empty - bit
              0,-- Is_Deleted - bit
              0,-- Update_Count - int
              GETDATE(),-- Updated_On - datetime
              6736 -- Updated_By - int
),
            ( (SELECT report_id
               FROM   CapsPay.Rp_Report
               WHERE  report_code = 'TJ_VENDOR_DEDUCTION_AUDIT'),-- Report_Id - int
              12,-- Param_Id - smallint
              11,-- Display_Order - smallint
              NULL,-- Param_Code - varchar(255)
              NULL,-- Param_Prompt - varchar(255)
              'SELECT sourceDisplayValue,sourceReportValue FROM 
				(SELECT ''Vendor'' AS sourceDisplayValue, ''Vendor'' AS sourceReportValue, ''0'' AS columnValue
				UNION SELECT ''Client'', ''Client'' ,''1''
				UNION SELECT ''Project'', ''Project'',''2''
				UNION SELECT ''Deduction Code'', ''Deduction Code'',''3'') tmp
				ORDER BY columnValue',-- Source_Sql - varchar(4000)
              'SELECT ''Vendor'' AS paramDefaultValue',-- Default_Sql - varchar(4000)
              0,-- Is_Required - bit
              NULL,-- Is_Ignore_If_Empty - bit
              0,-- Is_Deleted - bit
              0,-- Update_Count - int
              GETDATE(),-- Updated_On - datetime
              6736 -- Updated_By - int
) 


