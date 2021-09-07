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
SELECT   rp.Report_Id , -- Report_Id - int
          (SELECT Param_Id FROM CapsPay.Rp_Param WHERE Param_Name = 'pIsGTN') , -- Param_Id - smallint
          50 , -- Display_Order - smallint
          NULL , -- Param_Code - varchar(255)
          'Is GTN?' , -- Param_Prompt - varchar(255)
          'SELECT ''Yes'' AS sourceDisplayValue, ''true'' AS sourceReportValue 
            UNION SELECT ''No'', ''false''' , -- Source_Sql - varchar(4000)
          'SELECT ''false'' AS paramDefaultValue' , -- Default_Sql - varchar(4000)
          0 , -- Is_Required - bit
          NULL , -- Is_Ignore_If_Empty - bit
          0 , -- Is_Deleted - bit
          0 , -- Update_Count - int
          GETDATE() , -- Updated_On - datetime
          10347  -- Updated_By - int   
FROM CapsPay.Rp_Report rp WHERE rp.Is_Check = 1 AND rp.Is_Deleted = 0