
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
VALUES  ( 869 , -- Report_Id - int
          21 , -- Param_Id - smallint
          12 , -- Display_Order - smallint
          NULL , -- Param_Code - varchar(255)
          NULL , -- Param_Prompt - varchar(255)
          'SELECT ''No'' AS sourceDisplayValue, ''false'' AS sourceReportValue UNION SELECT ''Yes'',''true''' , -- Source_Sql - varchar(4000)
          'SELECT ''false'' AS paramDefaultValue' , -- Default_Sql - varchar(4000)
          NULL , -- Is_Required - bit
          NULL , -- Is_Ignore_If_Empty - bit
          0 , -- Is_Deleted - bit
          0 , -- Update_Count - int
          GETDATE() , -- Updated_On - datetime
          31741  -- Updated_By - int
        )

UPDATE CapsPay.Rp_Report_Param SET Display_Order = 13 WHERE Report_Param_Id = 8583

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
VALUES  ( 871 , -- Report_Id - int
          21 , -- Param_Id - smallint
          12 , -- Display_Order - smallint
          NULL , -- Param_Code - varchar(255)
          NULL , -- Param_Prompt - varchar(255)
          'SELECT ''No'' AS sourceDisplayValue, ''false'' AS sourceReportValue UNION SELECT ''Yes'',''true''' , -- Source_Sql - varchar(4000)
          'SELECT ''false'' AS paramDefaultValue' , -- Default_Sql - varchar(4000)
          NULL , -- Is_Required - bit
          NULL , -- Is_Ignore_If_Empty - bit
          0 , -- Is_Deleted - bit
          0 , -- Update_Count - int
          GETDATE() , -- Updated_On - datetime
          31741  -- Updated_By - int
        )

UPDATE CapsPay.Rp_Report_Param SET Display_Order = 13 WHERE Report_Param_Id = 8713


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
VALUES  ( 997 , -- Report_Id - int
          21 , -- Param_Id - smallint
          12 , -- Display_Order - smallint
          NULL , -- Param_Code - varchar(255)
          NULL , -- Param_Prompt - varchar(255)
          'SELECT ''No'' AS sourceDisplayValue, ''false'' AS sourceReportValue UNION SELECT ''Yes'',''true''' , -- Source_Sql - varchar(4000)
          'SELECT ''false'' AS paramDefaultValue' , -- Default_Sql - varchar(4000)
          NULL , -- Is_Required - bit
          NULL , -- Is_Ignore_If_Empty - bit
          0 , -- Is_Deleted - bit
          0 , -- Update_Count - int
          GETDATE() , -- Updated_On - datetime
          31741  -- Updated_By - int
        )

UPDATE CapsPay.Rp_Report_Param SET Display_Order = 13 WHERE Report_Param_Id = 10977

