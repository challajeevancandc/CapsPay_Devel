IF EXISTS(SELECT 1 FROM CapsPay.rp_report WHERE report_code = 'TJ_Timecard_Review' AND Is_Deleted = 0)
BEGIN
    PRINT 'Not adding: Rp_Timecard_2022 already exists in rp_report';
END
ELSE

INSERT CapsPay.Rp_Report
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
    VALUES  ( 'TJ_Timecard_Review' , -- Report_Code - varchar(50)
              'Auto_Timecard_Review_Report' , -- Report_Name - varchar(100)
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
              0 , -- Updated_By - int
              0 , -- Is_Crystal - bit
              'Auto_Timecard_Review_Report.jasper' , -- File_Name - varchar(100)
              0 , -- Output_File_Name_Style - smallint
              0 , -- Is_Database_Connection - bit
              'PDF' , -- Report_Formats - varchar(45)
              ''  -- Sproc - varchar(45)
            )