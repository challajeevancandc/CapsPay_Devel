IF NOT EXISTS(SELECT 1 FROM CapsPay.Rp_Report WHERE Report_Name IN ('Batch Entry Audit Alternate ID','Client Batch Entry Audit Alternate ID'))
BEGIN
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
VALUES  ( 'Batch_Entry_Audit_Alternate_ID' , -- Report_Code - varchar(50)
          'Batch Entry Audit Alternate ID' , -- Report_Name - varchar(100)
          0 , -- Is_Usercol - bit
          0 , -- Is_Kodak_Report - bit
          NULL , -- Export_Dir - varchar(100)
          NULL , -- Child_Report_Code - varchar(50)
          0 , -- Is_Exportpdf - bit
          0 , -- Is_Check - bit
          0 , -- Is_Run_By_Invoice - bit
          0 , -- Is_Run_By_Cpjn - bit
          0 , -- Is_Generic_Disk_Export - bit
          0 , -- Is_Deleted - bit
          0 , -- Update_Count - int
          GETDATE() , -- Updated_On - datetime
          10347, -- Updated_By - int
          0 , -- Is_Crystal - bit
          'batch_entry_audit_alternate_id.jasper' , -- File_Name - varchar(100)
          0 , -- Output_File_Name_Style - smallint
          0 , -- Is_Database_Connection - bit
          'PDF,XLS,CSV' , -- Report_Formats - varchar(45)
          NULL  -- Sproc - varchar(45)
        ),
		( 'Client_Batch_Entry_Audit_Alternate_ID' , -- Report_Code - varchar(50)
          'Client Batch Entry Audit Alternate ID' , -- Report_Name - varchar(100)
          0 , -- Is_Usercol - bit
          0 , -- Is_Kodak_Report - bit
          NULL , -- Export_Dir - varchar(100)
          NULL , -- Child_Report_Code - varchar(50)
          0 , -- Is_Exportpdf - bit
          0 , -- Is_Check - bit
          0 , -- Is_Run_By_Invoice - bit
          0 , -- Is_Run_By_Cpjn - bit
          0 , -- Is_Generic_Disk_Export - bit
          0 , -- Is_Deleted - bit
          0 , -- Update_Count - int
          GETDATE() , -- Updated_On - datetime
          10347, -- Updated_By - int
          0 , -- Is_Crystal - bit
          'client_batch_entry_audit_alternate_id.jasper' , -- File_Name - varchar(100)
          0 , -- Output_File_Name_Style - smallint
          0 , -- Is_Database_Connection - bit
          'PDF,XLS,CSV' , -- Report_Formats - varchar(45)
          NULL  -- Sproc - varchar(45)
        )
END;