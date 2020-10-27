IF NOT EXISTS(SELECT 1 FROM CapsPay.Rp_Report_Param WHERE Report_Id=499 AND Param_Id=36)
BEGIN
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
VALUES  ( 499 , -- Report_Id - int
          36 , -- Param_Id - smallint
          21 , -- Display_Order - smallint
          NULL , -- Param_Code - varchar(255)
          NULL , -- Param_Prompt - varchar(255)
          NULL , -- Source_Sql - varchar(4000)
          NULL , -- Default_Sql - varchar(4000)
          0 , -- Is_Required - bit
          NULL , -- Is_Ignore_If_Empty - bit
          0 , -- Is_Deleted - bit
          0 , -- Update_Count - int
          GETDATE() , -- Updated_On - datetime
          10347  -- Updated_By - int
        )
END;
IF NOT EXISTS(SELECT 1 FROM CapsPay.Rp_Report_Param WHERE Report_Id=499 AND Param_Id=37)
BEGIN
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
VALUES  ( 499 , -- Report_Id - int
          37 , -- Param_Id - smallint
          22 , -- Display_Order - smallint
          NULL , -- Param_Code - varchar(255)
          NULL , -- Param_Prompt - varchar(255)
          NULL , -- Source_Sql - varchar(4000)
          NULL , -- Default_Sql - varchar(4000)
          0 , -- Is_Required - bit
          NULL , -- Is_Ignore_If_Empty - bit
          0 , -- Is_Deleted - bit
          0 , -- Update_Count - int
          GETDATE() , -- Updated_On - datetime
          10347  -- Updated_By - int
        )
END;
IF NOT EXISTS(SELECT 1 FROM CapsPay.Rp_Report_Param WHERE Report_Id=877 AND Param_Id=36)
BEGIN		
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
VALUES  ( 877 , -- Report_Id - int
          36 , -- Param_Id - smallint
          21 , -- Display_Order - smallint
          NULL , -- Param_Code - varchar(255)
          NULL , -- Param_Prompt - varchar(255)
          NULL , -- Source_Sql - varchar(4000)
          NULL , -- Default_Sql - varchar(4000)
          0 , -- Is_Required - bit
          NULL , -- Is_Ignore_If_Empty - bit
          0 , -- Is_Deleted - bit
          0 , -- Update_Count - int
          GETDATE() , -- Updated_On - datetime
          10347  -- Updated_By - int
        )
END;
IF NOT EXISTS(SELECT 1 FROM CapsPay.Rp_Report_Param WHERE Report_Id=877 AND Param_Id=37)
BEGIN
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
VALUES  ( 877 , -- Report_Id - int
          37 , -- Param_Id - smallint
          22 , -- Display_Order - smallint
          NULL, -- Param_Code - varchar(255)
          NULL , -- Param_Prompt - varchar(255)
          NULL , -- Source_Sql - varchar(4000)
          NULL , -- Default_Sql - varchar(4000)
          0 , -- Is_Required - bit
          NULL , -- Is_Ignore_If_Empty - bit
          0 , -- Is_Deleted - bit
          0 , -- Update_Count - int
          GETDATE() , -- Updated_On - datetime
          10347  -- Updated_By - int
        )
END;					