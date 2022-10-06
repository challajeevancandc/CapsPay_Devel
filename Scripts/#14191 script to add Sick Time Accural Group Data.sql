IF NOT EXISTS(SELECT 1 FROM CapsPay.Rp_Report WHERE Report_Name IN ('Sick Time Accrual Group') AND Is_Deleted=0)

BEGIN
DECLARE @Report_Name VARCHAR(50)='Sick Time Accrual Group',
        @Report_Code VARCHAR(50)='SICK_TIME_ACCRUAL_GROUP'
INSERT INTO CapsPay.Rp_Report
(
    Report_Code,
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
    Sproc
)
VALUES (@Report_Code,    -- Report_Code - varchar(50)
	    @Report_Name,    -- Report_Name - varchar(100)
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
	    'Sick_Time_Accural_Group.jasper',    -- File_Name - varchar(100)
	    0, -- Output_File_Name_Style - smallint
	    0, -- Is_Database_Connection - bit
	    'PDF,CSV',    -- Report_Formats - varchar(45)
	     'CapsPay.rp_Sick_Time_Accural_Group') -- Sproc - varchar(45)

	INSERT INTO CapsPay.Rp_Param
(
    Param_Name,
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
    Updated_By
)
VALUES
(   'pSickAccural',    -- Param_Name - varchar(50)
    'Sick Report',    -- Param_Prompt - varchar(255)
    'LOOKUPCOMBO',    -- Param_Type - varchar(100)
    'java.lang.String',    -- Param_Java_Type - varchar(100)
    NULL,    -- Filter - varchar(255)
    'SELECT a.sourceDisplayValue,a.sourceReportValue FROM (  SELECT ''Sick Time Accural'' AS sourceDisplayValue, ''1'' AS sourceReportValue UNION SELECT 
	''West Hollywood'' AS sourceDisplayValue,''2'' AS sourceReportValue UNION SELECT ''General Sick Time'' AS sourceDisplayValue,''3'' AS sourceReportValue  ) 
	AS a ORDER BY a.sourceReportValue',    -- Source_Sql - varchar(4000)
    NULL,    -- Source_Table - varchar(50)
    NULL,    -- Source_Display_Value - varchar(50)
    NULL,    -- Source_Report_Value - varchar(50)
    'SELECT ''Sick Time Accural'' AS sourceDisplayValue, ''1'' AS sourceReportValue',    -- Default_Sql - varchar(4000)
    NULL,    -- Param_Dependent - varchar(50)
    0,    -- Is_Fixed_Dependent - bit
    1, -- Is_Ignore_If_Empty - bit
    0, -- Is_Deleted - bit
    0, -- Update_Count - int
    GETDATE(),    -- Updated_On - datetime
    10347     -- Updated_By - int
    )


	
	INSERT INTO CapsPay.Rp_Report_Param
        ( Report_Id ,
          Param_Id ,
          Display_Order,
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
SELECT  (SELECT Report_Id FROM CapsPay.Rp_Report WHERE Report_Name=@Report_Name) ,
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
          GETDATE() ,
          10347
FROM CapsPay.Rp_Report_Param rp WHERE Report_Id=(SELECT Report_Id FROM CapsPay.Rp_Report WHERE Report_Name='Sick Time Accrual') AND rp.Is_Deleted = 0

INSERT INTO CapsPay.Rp_Report_Param
(
    Report_Id,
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
    Updated_By
)
(SELECT  (SELECT Report_Id FROM CapsPay.Rp_Report WHERE Report_Name=@Report_Name AND Is_Deleted=0),    -- Report_Id - int
   (SELECT Param_Id FROM CapsPay.Rp_Param WHERE Param_Name='pSickAccural' AND Is_Deleted=0 ),    -- Param_Id - smallint
    3, -- Display_Order - smallint
    NULL,    -- Param_Code - varchar(255)
    NULL,    -- Param_Prompt - varchar(255)
    NULL,    -- Source_Sql - varchar(4000)
    NULL,    -- Default_Sql - varchar(4000)
    0, -- Is_Required - bit
    NULL, -- Is_Ignore_If_Empty - bit
    0, -- Is_Deleted - bit
    0, -- Update_Count - int
    GETDATE(),    -- Updated_On - datetime
    10347     -- Updated_By - int
    FROM CapsPay.Rp_Report WHERE Report_Name=@Report_Name AND Is_Deleted=0)

END
ELSE 
BEGIN
PRINT 'Already Exists'
END
