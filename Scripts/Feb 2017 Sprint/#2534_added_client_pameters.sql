INSERT Capspay.Rp_Report_Param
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
VALUES ( 871,-- Report_Id - int
         92,-- Param_Id - smallint
         1,-- Display_Order - smallint
         NULL,-- Param_Code - varchar(255)
         NULL,-- Param_Prompt - varchar(255)
         NULL,-- Source_Sql - varchar(4000)
         NULL,-- Default_Sql - varchar(4000)
         NULL,-- Is_Required - bit
         NULL,-- Is_Ignore_If_Empty - bit
         0,-- Is_Deleted - bit
         0,-- Update_Count - int
         GETDATE(),-- Updated_On - datetime
         0 -- Updated_By - int
)

INSERT Capspay.Rp_Report_Param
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
VALUES ( 868,-- Report_Id - int
         92,-- Param_Id - smallint
         1,-- Display_Order - smallint
         NULL,-- Param_Code - varchar(255)
         NULL,-- Param_Prompt - varchar(255)
         NULL,-- Source_Sql - varchar(4000)
         NULL,-- Default_Sql - varchar(4000)
         NULL,-- Is_Required - bit
         NULL,-- Is_Ignore_If_Empty - bit
         0,-- Is_Deleted - bit
         0,-- Update_Count - int
         GETDATE(),-- Updated_On - datetime
         0 -- Updated_By - int
) 
