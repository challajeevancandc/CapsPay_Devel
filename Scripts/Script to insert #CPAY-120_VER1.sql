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
	 

	SELECT 
	   'TJ_PHBP_VER1' Report_Code,
       'ASO Report (Ver 1)' Report_Name,
        Is_Usercol,
        Is_Kodak_Report,
        Export_Dir,
        Child_Report_Code,
        Is_Exportpdf,
        Is_Check,
        Is_Run_By_Invoice,
        Is_Run_By_Cpjn,
        Is_Generic_Disk_Export,
        0 AS Is_Deleted,
        0 AS Update_Count,
        GETDATE() AS Updated_On,
        10347 AS Updated_By,
        Is_Crystal,
        'aso_phbp_report _ver1.jasper' File_Name,
        Output_File_Name_Style,
        Is_Database_Connection,
        Report_Formats,
        Sproc
 FROM CapsPay.rp_report WHERE Report_Id =706


DECLARE @reportid INT=(SELECT Report_Id FROM CapsPay.Rp_Report WHERE Report_Code='TJ_PHBP_VER1')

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

	SELECT 
           @reportid AS  Report_Id,
           Param_Id,
           Display_Order,
           Param_Code,
           Param_Prompt,
           Source_Sql,
           Default_Sql,
           Is_Required,
           Is_Ignore_If_Empty,
           0 AS Is_Deleted,
           0 AS Update_Count,
           GETDATE() AS Updated_On,
           10347 AS Updated_By
		   FROM 
		   CapsPay.Rp_Report_Param WHERE Report_Id=706 