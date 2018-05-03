IF NOT EXISTS(SELECT *
              FROM   CapsPay.Cc_Benefit_Group
              WHERE  benefit_group = 'AFTRA'
                     AND is_deleted = 0)
  BEGIN
      INSERT INTO CapsPay.Cc_Benefit_Group
                  (benefit_group,
                   description,
                   addr_line_1,
                   addr_line_2,
                   city,
                   state,
                   zip,
                   country,
                   phone1,
                   email,
                   is_deleted,
                   update_count,
                   updated_on,
                   updated_by)
      VALUES      ( 'AFTRA',-- Benefit_Group - varchar(10)
                    'AMERICAN FEDERATION OF TV&RADIO ARTISTS',-- Description - varchar(40)
                    '',-- Addr_Line_1 - varchar(50)
                    '',-- Addr_Line_2 - varchar(40)
                    '',-- City - varchar(50)
                    '',-- State - varchar(15)
                    '',-- Zip - varchar(10)
                    '',-- Country - varchar(25)
                    '',-- Phone1 - varchar(20)
                    '',-- Email - varchar(90)
                    0,-- Is_Deleted - bit
                    0,-- Update_Count - int
                    GETDATE(),-- Updated_On - datetime
                    6737 -- Updated_By - int
      )
  END

IF NOT EXISTS(SELECT *
              FROM   CapsPay.Rp_Param
              WHERE  param_name = 'pBenefitGroupId'
                     AND is_deleted = 0)
  BEGIN
      INSERT INTO CapsPay.Rp_Param
                  (param_name,
                   param_prompt,
                   param_type,
                   param_java_type,
                   filter,
                   source_sql,
                   source_table,
                   source_display_value,
                   source_report_value,
                   default_sql,
                   param_dependent,
                   is_fixed_dependent,
                   is_ignore_if_empty,
                   is_deleted,
                   update_count,
                   updated_on,
                   updated_by)
      VALUES      ( 'pBenefitGroupId',-- Param_Name - varchar(50)
                    'Benefit Group Id',-- Param_Prompt - varchar(255)
                    'GENERICTEXT',-- Param_Type - varchar(100)
                    'java.lang.String',-- Param_Java_Type - varchar(100)
                    'Benefit_Group_Id',-- Filter - varchar(255)
                    NULL,-- Source_Sql - varchar(4000)
                    NULL,-- Source_Table - varchar(50)
                    NULL,-- Source_Display_Value - varchar(50)
                    NULL,-- Source_Report_Value - varchar(50)
                    NULL,-- Default_Sql - varchar(4000)
                    NULL,-- Param_Dependent - varchar(50)
                    0,-- Is_Fixed_Dependent - bit
                    0,-- Is_Ignore_If_Empty - bit
                    0,-- Is_Deleted - bit
                    0,-- Update_Count - int
                    GETDATE(),-- Updated_On - datetime
                    6737 -- Updated_By - int
      )
  END

IF NOT EXISTS(SELECT *
              FROM   CapsPay.Rp_Report_Param
              WHERE  report_id = 1037
                     AND param_id = 100
                     AND is_deleted = 0)
  BEGIN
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
      VALUES      ( 1037,-- Report_Id - int
                    100,-- Param_Id - smallint
                    13,-- Display_Order - smallint
                    NULL,-- Param_Code - varchar(255)
                    NULL,-- Param_Prompt - varchar(255)
                    NULL,-- Source_Sql - varchar(4000)
                    NULL,-- Default_Sql - varchar(4000)
                    0,-- Is_Required - bit
                    NULL,-- Is_Ignore_If_Empty - bit
                    0,-- Is_Deleted - bit
                    0,-- Update_Count - int
                    GETDATE(),-- Updated_On - datetime
                    6737 -- Updated_By - int
      )
  END

IF NOT EXISTS(SELECT *
              FROM   CapsPay.Rp_Report_Param
              WHERE  report_id = 698
                     AND param_id = 100
                     AND is_deleted = 0)
  BEGIN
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
      VALUES      ( 698,-- Report_Id - int
                    100,-- Param_Id - smallint
                    13,-- Display_Order - smallint
                    NULL,-- Param_Code - varchar(255)
                    NULL,-- Param_Prompt - varchar(255)
                    NULL,-- Source_Sql - varchar(4000)
                    NULL,-- Default_Sql - varchar(4000)
                    0,-- Is_Required - bit
                    NULL,-- Is_Ignore_If_Empty - bit
                    0,-- Is_Deleted - bit
                    0,-- Update_Count - int
                    GETDATE(),-- Updated_On - datetime
                    6737 -- Updated_By - int
      )
  END 
