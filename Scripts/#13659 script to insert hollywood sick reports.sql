IF NOT EXISTS(SELECT * FROM CapsPay.Rp_Report WHERE Report_Name IN ('Sick Time Accrual (West Hollywood)','Sick Time Accrual Excel (West Hollywood)') AND Is_Deleted=0)

DECLARE @Report_Name VARCHAR(50)='Sick Time Accrual (West Hollywood)',
        @Report_Code VARCHAR(50)='Sick_Time_Accrual_West_Hollywood',
		@Report_Name_Excel VARCHAR(50)='Sick Time Accrual Excel (West Hollywood)',
        @Report_Code_Excel VARCHAR(50)='Sick_Time_Accrual_Excel_West_Holly'
BEGIN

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
SELECT  @Report_Code,
    @Report_Name,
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
    GETDATE(),
    10347,
    Is_Crystal,
    'employee_accruals_west_hollywood.jasper',
    Output_File_Name_Style,
    Is_Database_Connection,
    Report_Formats,
    Sproc FROM CapsPay.Rp_Report  WHERE Report_Name='Sick Time Accrual'

	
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

------------------insert script for Sick Time Accrual Excel------------------------------------------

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
SELECT  @Report_Code_Excel,
    @Report_Name_Excel,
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
    GETDATE(),
    10347,
    Is_Crystal,
    File_Name,
    Output_File_Name_Style,
    Is_Database_Connection,
    Report_Formats,
    'rp_sick_time_accrual_data_excel_west_holly' FROM CapsPay.Rp_Report  WHERE Report_Name='Sick Time Accrual Excel'

	
	INSERT INTO CapsPay.Rp_Report_Param
        ( Report_Id ,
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
SELECT  (SELECT Report_Id FROM CapsPay.Rp_Report WHERE Report_Name=@Report_Name_Excel) ,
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
FROM CapsPay.Rp_Report_Param rp WHERE Report_Id=(SELECT Report_Id FROM CapsPay.Rp_Report WHERE Report_Name='Sick Time Accrual Excel') AND rp.Is_Deleted = 0

END
