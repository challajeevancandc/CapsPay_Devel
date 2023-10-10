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
VALUES  ( 'TJ_PRODTAX_STATE_EXCEL' , -- Report_Code - varchar(50)
          'Production Tax Credit - STATE(Excel)' , -- Report_Name - varchar(100)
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
          'Production_tax_credit_STATE_EXCEL.jasper' , -- File_Name - varchar(100)
          0 , -- Output_File_Name_Style - smallint
          0 , -- Is_Database_Connection - bit
          'XLS,CSV' , -- Report_Formats - varchar(45)
          'rp_production_tax_credit_state'  -- Sproc - varchar(45)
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
SELECT       (SELECT Report_Id FROM CapsPay.rp_report WHERE report_code = 'TJ_PRODTAX_STATE_EXCEL' AND is_deleted = 0),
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
             '49108'
FROM         CapsPay.Rp_Report_Param
WHERE        Report_Id = (SELECT Report_Id FROM CapsPay.rp_report WHERE report_code = 'TJ_PRODTAX_STATE' AND is_deleted = 0)
             AND Is_Deleted = 0



			 UPDATE  CapsPay.Rp_Report 
			 SET Report_Formats='PDF'
			 WHERE Report_Name LIKE 'Production Tax Credit - STATE'