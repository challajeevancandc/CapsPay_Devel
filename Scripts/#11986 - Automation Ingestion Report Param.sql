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
SELECT   rp.report_id, -- Report_Id - int
          (SELECT Param_Id FROM CapsPay.Rp_Param WHERE Param_Name = 'pBatch') , -- Param_Id - smallint
          50 , -- Display_Order - smallint
          NULL , -- Param_Code - varchar(255)
          NULL , -- Param_Prompt - varchar(255)
          NULL, -- Source_Sql - varchar(4000)
          NULL, -- Default_Sql - varchar(4000)
          0 , -- Is_Required - bit
          NULL , -- Is_Ignore_If_Empty - bit
          0 , -- Is_Deleted - bit
          0 , -- Update_Count - int
          GETDATE() , -- Updated_On - datetime
          10347  -- Updated_By - int   
FROM CapsPay.Rp_Report rp WHERE report_name = 'Automation Ingestion Report' AND rp.Is_Deleted = 0