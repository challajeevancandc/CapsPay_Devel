INSERT INTO CapsPay.Rp_Report
        ( Report_Code ,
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
VALUES  ( 'TJ_TIME_SHEET' , -- Report_Code - varchar(50)
          'Timesheet Report' , -- Report_Name - varchar(100)
          NULL , -- Is_Usercol - bit
          NULL , -- Is_Kodak_Report - bit
          '' , -- Export_Dir - varchar(100)
          '' , -- Child_Report_Code - varchar(50)
          NULL , -- Is_Exportpdf - bit
          NULL , -- Is_Check - bit
          NULL , -- Is_Run_By_Invoice - bit
          NULL , -- Is_Run_By_Cpjn - bit
          NULL , -- Is_Generic_Disk_Export - bit
          0 , -- Is_Deleted - bit
          0 , -- Update_Count - int
          GETDATE() , -- Updated_On - datetime
          6736 , -- Updated_By - int
          0 , -- Is_Crystal - bit
          '' , -- File_Name - varchar(100)
          0 , -- Output_File_Name_Style - smallint
          0 , -- Is_Database_Connection - bit
          'CSV' , -- Report_Formats - varchar(45)
          'rp_time_sheet'  -- Sproc - varchar(45)
        )

 
  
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
	VALUES  
		  ( (SELECT Report_Id FROM CapsPay.Rp_Report WHERE Report_Code='TJ_TIME_SHEET'), -- Report_Id - int
	          92 , -- Param_Id - smallint
	          1 , -- Display_Order - smallint
	          'Customer#' , -- Param_Code - varchar(255)
	          'Customer#' , -- Param_Prompt - varchar(255)
	          '' , -- Source_Sql - varchar(4000)
	          '' , -- Default_Sql - varchar(4000)
	          0 , -- Is_Required - bit
	          NULL , -- Is_Ignore_If_Empty - bit
	          0 , -- Is_Deleted - bit
	          0 , -- Update_Count - int
	          GETDATE() , -- Updated_On - datetime
	          6736  -- Updated_By - int
	        ),
	( (SELECT Report_Id FROM CapsPay.Rp_Report WHERE Report_Code='TJ_TIME_SHEET'), -- Report_Id - int
	          93 , -- Param_Id - smallint
	          2 , -- Display_Order - smallint
	          null , -- Param_Code - varchar(255)
	          null , -- Param_Prompt - varchar(255)
	          '' , -- Source_Sql - varchar(4000)
	          '' , -- Default_Sql - varchar(4000)
	          0 , -- Is_Required - bit
	          NULL , -- Is_Ignore_If_Empty - bit
	          0 , -- Is_Deleted - bit
	          0 , -- Update_Count - int
	          GETDATE() , -- Updated_On - datetime
	          6736  -- Updated_By - int
	        ),
	 ( (SELECT Report_Id FROM CapsPay.Rp_Report WHERE Report_Code='TJ_TIME_SHEET'), -- Report_Id - int
	          18 , -- Param_Id - smallint
	          3 , -- Display_Order - smallint
	          null , -- Param_Code - varchar(255)
	          null , -- Param_Prompt - varchar(255)
	          '' , -- Source_Sql - varchar(4000)
	          '' , -- Default_Sql - varchar(4000)
	          0 , -- Is_Required - bit
	          NULL , -- Is_Ignore_If_Empty - bit
	          0 , -- Is_Deleted - bit
	          0 , -- Update_Count - int
	          GETDATE() , -- Updated_On - datetime
	          6736  -- Updated_By - int
	        ),
				 ( (SELECT Report_Id FROM CapsPay.Rp_Report WHERE Report_Code='TJ_TIME_SHEET'), -- Report_Id - int
	          5 , -- Param_Id - smallint
	          4 , -- Display_Order - smallint
	          null , -- Param_Code - varchar(255)
	          null , -- Param_Prompt - varchar(255)
	          '' , -- Source_Sql - varchar(4000)
	          '' , -- Default_Sql - varchar(4000)
	          0 , -- Is_Required - bit
	          NULL , -- Is_Ignore_If_Empty - bit
	          0 , -- Is_Deleted - bit
	          0 , -- Update_Count - int
	          GETDATE() , -- Updated_On - datetime
	          6736  -- Updated_By - int
	        ),
			( (SELECT Report_Id FROM CapsPay.Rp_Report WHERE Report_Code='TJ_TIME_SHEET'), -- Report_Id - int
	          6 , -- Param_Id - smallint
	          5 , -- Display_Order - smallint
	          null , -- Param_Code - varchar(255)
	          null , -- Param_Prompt - varchar(255)
	          '' , -- Source_Sql - varchar(4000)
	          '' , -- Default_Sql - varchar(4000)
	          0 , -- Is_Required - bit
	          NULL , -- Is_Ignore_If_Empty - bit
	          0 , -- Is_Deleted - bit
	          0 , -- Update_Count - int
	          GETDATE() , -- Updated_On - datetime
	          6736  -- Updated_By - int
	        ),
				 ( (SELECT Report_Id FROM CapsPay.Rp_Report WHERE Report_Code='TJ_TIME_SHEET'), -- Report_Id - int
	          8 , -- Param_Id - smallint
	          6 , -- Display_Order - smallint
	          null , -- Param_Code - varchar(255)
	          null , -- Param_Prompt - varchar(255)
	          '' , -- Source_Sql - varchar(4000)
	          '' , -- Default_Sql - varchar(4000)
	          0 , -- Is_Required - bit
	          NULL , -- Is_Ignore_If_Empty - bit
	          0 , -- Is_Deleted - bit
	          0 , -- Update_Count - int
	          GETDATE() , -- Updated_On - datetime
	          6736  -- Updated_By - int
	        ),
			 ( (SELECT Report_Id FROM CapsPay.Rp_Report WHERE Report_Code='TJ_TIME_SHEET'), -- Report_Id - int
	          51 , -- Param_Id - smallint
	          7 , -- Display_Order - smallint
	          null , -- Param_Code - varchar(255)
	          null , -- Param_Prompt - varchar(255)
	          '' , -- Source_Sql - varchar(4000)
	          '' , -- Default_Sql - varchar(4000)
	          0 , -- Is_Required - bit
	          NULL , -- Is_Ignore_If_Empty - bit
	          0 , -- Is_Deleted - bit
	          0 , -- Update_Count - int
	          GETDATE() , -- Updated_On - datetime
	          6736  -- Updated_By - int
	        )


