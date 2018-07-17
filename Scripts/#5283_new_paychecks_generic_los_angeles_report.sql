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
VALUES  ( 'CHECK_GENERIC_LOS_ANGELES' , -- Report_Code - varchar(50)
          'Payroll Check Generic Los Angeles' , -- Report_Name - varchar(100)
          0 , -- Is_Usercol - bit
          0 , -- Is_Kodak_Report - bit
          NULL , -- Export_Dir - varchar(100)
          NULL , -- Child_Report_Code - varchar(50)
          0 , -- Is_Exportpdf - bit
          1 , -- Is_Check - bit
          0 , -- Is_Run_By_Invoice - bit
          0 , -- Is_Run_By_Cpjn - bit
          0 , -- Is_Generic_Disk_Export - bit
          0 , -- Is_Deleted - bit
          0 , -- Update_Count - int
          GETDATE() , -- Updated_On - datetime
          6736, -- Updated_By - int
          0 , -- Is_Crystal - bit
          'paychecks_generic_los_angeles.jasper' , -- File_Name - varchar(100)
          0 , -- Output_File_Name_Style - smallint
          0 , -- Is_Database_Connection - bit
          'PDF' , -- Report_Formats - varchar(45)
          NULL  -- Sproc - varchar(45)
        )

		INSERT INTO [CapsPay].[Rp_Report_Param]
            ([Report_Id],
             [Param_Id],
             [display_order],
             [param_code],
             [param_prompt],
             [source_sql],
             [default_sql],
             [is_required],
             [Is_Ignore_If_Empty],
             [Is_Deleted],
             [update_count],
             [Updated_On],
             [Updated_By])
SELECT       (SELECT Report_Id FROM CapsPay.rp_report WHERE report_code = 'CHECK_GENERIC_LOS_ANGELES' AND is_deleted = 0),
             [Param_Id],
             [display_order],
             [param_code],
             [param_prompt],
             [source_sql],
             [default_sql],
             [is_required],
             [Is_Ignore_If_Empty],
             0,
             0,
             GETDATE(),
             '6736'
FROM         CapsPay.Rp_Report_Param
WHERE        Report_Id = (SELECT Report_Id FROM CapsPay.rp_report WHERE report_code = 'CHECK_GENERIC' AND is_deleted = 0)
             AND Is_Deleted = 0
