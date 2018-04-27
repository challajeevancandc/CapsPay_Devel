INSERT INTO CapsPay.Rp_Report (   Report_Code ,
                                  Report_Name ,
                                  Is_Usercol ,
                                  Is_Kodak_Report ,
                                  Export_Dir ,
                                  Child_Report_Code ,
                                  Is_Exportpdf ,
                                  Is_Check ,
                                  Is_Run_By_Invoice ,
                                  Is_Run_By_Cpjn ,
                                  Is_Generic_Disk_Export ,
                                  Is_Deleted ,
                                  Update_Count ,
                                  Updated_On ,
                                  Updated_By ,
                                  Is_Crystal ,
                                  File_Name ,
                                  Output_File_Name_Style ,
                                  Is_Database_Connection ,
                                  Report_Formats ,
                                  Sproc
                              )
VALUES (   'TJ_NYPFLELIGIBILITY_EXCEL' ,        -- Report_Code - varchar(50)
           'New York Paid Family Leave Eligibility Report' ,        -- Report_Name - varchar(100)
           0 ,      -- Is_Usercol - bit
           0 ,      -- Is_Kodak_Report - bit
           NULL ,        -- Export_Dir - varchar(100)
           NULL ,        -- Child_Report_Code - varchar(50)
           NULL ,      -- Is_Exportpdf - bit
           NULL ,      -- Is_Check - bit
           NULL ,      -- Is_Run_By_Invoice - bit
           NULL ,      -- Is_Run_By_Cpjn - bit
           NULL ,      -- Is_Generic_Disk_Export - bit
           0 ,      -- Is_Deleted - bit
           0 ,         -- Update_Count - int
           GETDATE() , -- Updated_On - datetime
           10347 ,         -- Updated_By - int
           0 ,      -- Is_Crystal - bit
           NULL ,        -- File_Name - varchar(100)
           0 ,         -- Output_File_Name_Style - smallint
           0 ,      -- Is_Database_Connection - bit
           'CSV' ,        -- Report_Formats - varchar(45)
           'rp_nypfl_eligibility_report'          -- Sproc - varchar(45)
       )

INSERT INTO CapsPay.Rp_Param (   Param_Name ,
                                 Param_Prompt ,
                                 Param_Type ,
                                 Param_Java_Type ,
                                 Filter ,
                                 Source_Sql ,
                                 Source_Table ,
                                 Source_Display_Value ,
                                 Source_Report_Value ,
                                 Default_Sql ,
                                 Param_Dependent ,
                                 Is_Fixed_Dependent ,
                                 Is_Ignore_If_Empty ,
                                 Is_Deleted ,
                                 Update_Count ,
                                 Updated_On ,
                                 Updated_By
                             )
VALUES (   'pOptOutEmployeesOnly' ,        -- Param_Name - varchar(50)
           'Show Opt Out Employees Only?' ,        -- Param_Prompt - varchar(255)
           'LOOKUPRADIO' ,        -- Param_Type - varchar(100)
           'java.lang.Boolean' ,        -- Param_Java_Type - varchar(100)
           NULL ,        -- Filter - varchar(255)
           'SELECT ''Yes'' AS sourceDisplayValue, ''true'' AS sourceReportValue UNION SELECT ''No'', ''false''' ,        -- Source_Sql - varchar(4000)
           NULL ,        -- Source_Table - varchar(50)
           NULL ,        -- Source_Display_Value - varchar(50)
           NULL ,        -- Source_Report_Value - varchar(50)
           'SELECT ''Yes'' AS sourceDisplayValue, ''true'' AS sourceReportValue' ,        -- Default_Sql - varchar(4000)
           NULL ,        -- Param_Dependent - varchar(50)
           NULL ,      -- Is_Fixed_Dependent - bit
           1 ,      -- Is_Ignore_If_Empty - bit
           0 ,      -- Is_Deleted - bit
           0 ,         -- Update_Count - int
           GETDATE() , -- Updated_On - datetime
           10347           -- Updated_By - int
       )

DECLARE @reportid INT=(SELECT Report_Id FROM CapsPay.Rp_Report WHERE Report_Name='New York Paid Family Leave Eligibility Report')


INSERT INTO CapsPay.Rp_Report_Param (   Report_Id ,
                                        Param_Id ,
                                        Display_Order ,
                                        Param_Code ,
                                        Param_Prompt ,
                                        Source_Sql ,
                                        Default_Sql ,
                                        Is_Required ,
                                        Is_Ignore_If_Empty ,
                                        Is_Deleted ,
                                        Update_Count ,
                                        Updated_On ,
                                        Updated_By
                                    )
SELECT @reportid,Param_Id,ROW_NUMBER()OVER(ORDER BY Param_Id) AS rownum,NULL,NULL,NULL,NULL,0,NULL,0,0,GETDATE(),10347
FROM CapsPay.Rp_Param
WHERE (Param_Id IN (1,9,51) OR Param_Name LIKE '%pOptOutEmployeesOnly%')


UPDATE rppar SET rppar.Default_Sql='SELECT ''false'' AS paramDefaultValue'
FROM CapsPay.Rp_Param par
JOIN CapsPay.Rp_Report_Param rppar ON rppar.Param_Id = par.Param_Id AND rppar.Is_Deleted=0
JOIN CapsPay.Rp_Report rpt ON rpt.Report_Id = rppar.Report_Id AND rpt.Is_Deleted=0
WHERE rpt.Report_Name='New York Paid Family Leave Eligibility Report'
AND par.Param_Name='pOptOutEmployeesOnly'