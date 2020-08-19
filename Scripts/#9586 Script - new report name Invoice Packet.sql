IF NOT EXISTS ( SELECT  1
                FROM    CapsPay.Rp_Report
                WHERE   Report_Code = 'TJ_INVPACKET'
                        AND Report_Name = 'Invoice Packet' )
    BEGIN
INSERT INTO CapsPay.Rp_Report ( Report_Code,
                                Report_Name,
                                Is_Usercol,
                                Is_Kodak_Report,
                                Export_Dir,
                                Child_Report_Code,
                                Is_Exportpdf,
                                Is_Check,
                                Is_Run_By_Invoice,
                                Is_Run_By_Cpjn,
                                Is_Generic_Disk_Export,
                                Is_Deleted,
                                Update_Count,
                                Updated_On,
                                Updated_By,
                                Is_Crystal,
                                File_Name,
                                Output_File_Name_Style,
                                Is_Database_Connection,
                                Report_Formats,
                                Sproc )
VALUES ( 'TJ_INVPACKET',        -- Report_Code - varchar(50)
         'Invoice Packet',        -- Report_Name - varchar(100)
         0,      -- Is_Usercol - bit
         0,      -- Is_Kodak_Report - bit
         NULL,        -- Export_Dir - varchar(100)
         NULL,        -- Child_Report_Code - varchar(50)
         0,      -- Is_Exportpdf - bit
         0,      -- Is_Check - bit
         0,      -- Is_Run_By_Invoice - bit
         1,      -- Is_Run_By_Cpjn - bit
         0,      -- Is_Generic_Disk_Export - bit
         0,      -- Is_Deleted - bit
         0,         -- Update_Count - int
         GETDATE(), -- Updated_On - datetime
         15201,         -- Updated_By - int
         0,      -- Is_Crystal - bit
         NULL,        -- File_Name - varchar(100)
         0,         -- Output_File_Name_Style - smallint
         0,      -- Is_Database_Connection - bit
         'PDF',        -- Report_Formats - varchar(45)
         NULL         -- Sproc - varchar(45)
    )
END;


IF NOT EXISTS ( SELECT  1
                FROM    CapsPay.Rp_Param
                WHERE   Param_Name = 'pReport_Group'
                        AND Param_Prompt = 'Report Group'
						AND Param_Type = 'LOOKUPCOMBO' )
    BEGIN
INSERT INTO CapsPay.Rp_Param ( Param_Name,
                               Param_Prompt,
                               Param_Type,
                               Param_Java_Type,
                               Filter,
                               Source_Sql,
                               Source_Table,
                               Source_Display_Value,
                               Source_Report_Value,
                               Default_Sql,
                               Param_Dependent,
                               Is_Fixed_Dependent,
                               Is_Ignore_If_Empty,
                               Is_Deleted,
                               Update_Count,
                               Updated_On,
                               Updated_By )
VALUES ( 'pReport_Group',        -- Param_Name - varchar(50)
         'Report Group',        -- Param_Prompt - varchar(255)
         'LOOKUPCOMBO',        -- Param_Type - varchar(100)
         'java.lang.String',        -- Param_Java_Type - varchar(100)
         'rp_report_group.report_group_code',        -- Filter - varchar(255)
         NULL,        -- Source_Sql - varchar(4000)
         'rp_report_group',        -- Source_Table - varchar(50)
         'report_group_code',        -- Source_Display_Value - varchar(50)
         'report_group_id',        -- Source_Report_Value - varchar(50)
         '',        -- Default_Sql - varchar(4000)
         '',        -- Param_Dependent - varchar(50)
         0,      -- Is_Fixed_Dependent - bit
         0,      -- Is_Ignore_If_Empty - bit
         0,      -- Is_Deleted - bit
         0,         -- Update_Count - int
         GETDATE(), -- Updated_On - datetime
         15201          -- Updated_By - int
    )
END;

IF NOT EXISTS ( SELECT  1
                FROM    CapsPay.Rp_Param
                WHERE   Param_Name = 'pInvoice_Group'
                        AND Param_Prompt = 'Invoice Group'
						AND Param_Type = 'GENERICTEXT' )
    BEGIN
INSERT INTO CapsPay.Rp_Param ( Param_Name,
                               Param_Prompt,
                               Param_Type,
                               Param_Java_Type,
                               Filter,
                               Source_Sql,
                               Source_Table,
                               Source_Display_Value,
                               Source_Report_Value,
                               Default_Sql,
                               Param_Dependent,
                               Is_Fixed_Dependent,
                               Is_Ignore_If_Empty,
                               Is_Deleted,
                               Update_Count,
                               Updated_On,
                               Updated_By )
VALUES ( 'pInvoice_Group',        -- Param_Name - varchar(50)
         'Invoice Group',        -- Param_Prompt - varchar(255)
         'GENERICTEXT',        -- Param_Type - varchar(100)
         'java.lang.Long',        -- Param_Java_Type - varchar(100)
         'pr_invoice_group.Invoice_group_id',        -- Filter - varchar(255)
         NULL,        -- Source_Sql - varchar(4000)
         'pr_invoice_group',        -- Source_Table - varchar(50)
         'Invoice_group_id',        -- Source_Display_Value - varchar(50)
         'Invoice_group_id',        -- Source_Report_Value - varchar(50)
         NULL,        -- Default_Sql - varchar(4000)
         'pClient',        -- Param_Dependent - varchar(50)
         0,      -- Is_Fixed_Dependent - bit
         0,      -- Is_Ignore_If_Empty - bit
         0,      -- Is_Deleted - bit
         0,         -- Update_Count - int
         GETDATE(), -- Updated_On - datetime
         15201          -- Updated_By - int
    )
END;

DECLARE @Report_Id INT = (SELECT TOP 1 Report_Id
                                          FROM   CapsPay.Rp_Report
                                          WHERE  Report_Name = 'Invoice Packet'
												 AND Report_Code = 'TJ_INVPACKET');
DECLARE @Param_Id INT = (SELECT TOP 1 Param_Id
                                          FROM   CapsPay.Rp_Param
                                          WHERE  Param_Name = 'pReport_Group'
												 AND Param_Prompt = 'Report Group'
												 AND Param_Type = 'LOOKUPCOMBO');
DECLARE @Inv_Param_Id INT = (SELECT TOP 1 Param_Id
                                          FROM   CapsPay.Rp_Param
                                          WHERE  Param_Name = 'pInvoice_Group'
												 AND Param_Prompt = 'Invoice Group'
												 AND Param_Type = 'GENERICTEXT');
DECLARE @Inv_Num_Param_Id INT = (SELECT TOP 1 Param_Id
                                          FROM   CapsPay.Rp_Param
                                          WHERE  Param_Name = 'pInvoice'
												 AND Param_Prompt = 'Invoice Number'
												 AND Param_Type = 'GENERICTEXT');
IF NOT EXISTS (SELECT 1
               FROM   CapsPay.Rp_Report_Param
               WHERE  Report_Id = @Report_Id)
BEGIN
INSERT INTO CapsPay.Rp_Report_Param ( Report_Id,
                                      Param_Id,
                                      Display_Order,
                                      Param_Code,
                                      Param_Prompt,
                                      Source_Sql,
                                      Default_Sql,
                                      Is_Required,
                                      Is_Ignore_If_Empty,
                                      Is_Deleted,
                                      Update_Count,
                                      Updated_On,
                                      Updated_By )
VALUES ( @Report_Id,         -- Report_Id - int
         @Param_Id,         -- Param_Id - smallint
         5,         -- Display_Order - smallint
         NULL,        -- Param_Code - varchar(255)
         NULL,        -- Param_Prompt - varchar(255)
         NULL,        -- Source_Sql - varchar(4000)
         NULL,        -- Default_Sql - varchar(4000)
         0,      -- Is_Required - bit
         NULL,      -- Is_Ignore_If_Empty - bit
         0,      -- Is_Deleted - bit
         0,         -- Update_Count - int
         GETDATE(), -- Updated_On - datetime
         15201          -- Updated_By - int
    ), 
	( @Report_Id,         -- Report_Id - int
         @Inv_Param_Id,         -- Param_Id - smallint
         10,         -- Display_Order - smallint
         NULL,        -- Param_Code - varchar(255)
         NULL,        -- Param_Prompt - varchar(255)
         NULL,        -- Source_Sql - varchar(4000)
         NULL,        -- Default_Sql - varchar(4000)
         0,      -- Is_Required - bit
         NULL,      -- Is_Ignore_If_Empty - bit
         0,      -- Is_Deleted - bit
         0,         -- Update_Count - int
         GETDATE(), -- Updated_On - datetime
         15201          -- Updated_By - int
    ), 
	( @Report_Id,         -- Report_Id - int
         @Inv_Num_Param_Id,         -- Param_Id - smallint
         10,         -- Display_Order - smallint
         NULL,        -- Param_Code - varchar(255)
         NULL,        -- Param_Prompt - varchar(255)
         NULL,        -- Source_Sql - varchar(4000)
         NULL,        -- Default_Sql - varchar(4000)
         0,      -- Is_Required - bit
         NULL,      -- Is_Ignore_If_Empty - bit
         0,      -- Is_Deleted - bit
         0,         -- Update_Count - int
         GETDATE(), -- Updated_On - datetime
         15201          -- Updated_By - int
    )
END;