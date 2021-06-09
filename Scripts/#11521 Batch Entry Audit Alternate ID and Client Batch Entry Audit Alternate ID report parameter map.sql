IF NOT EXISTS(SELECT 1 FROM CapsPay.Rp_Report_Param WHERE Report_Id IN (SELECT rp.Report_Id FROM CapsPay.Rp_Report rp WHERE rp.Report_Name IN ('Batch Entry Audit Alternate ID')))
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
  SELECT  (SELECT rp.Report_Id FROM CapsPay.Rp_Report rp WHERE rp.Report_Name IN ('Batch Entry Audit Alternate ID')) , -- Report_Id - int
          par.Param_Id, -- Param_Id - smallint
          par.Display_Order , -- Display_Order - smallint
          par.Param_Code , -- Param_Code - varchar(255)
          par.Param_Prompt , -- Param_Prompt - varchar(255)
          par.Source_Sql , -- Source_Sql - varchar(4000)
          par.Default_Sql , -- Default_Sql - varchar(4000)
          par.Is_Required , -- Is_Required - bit
          par.Is_Ignore_If_Empty , -- Is_Ignore_If_Empty - bit
          0 , -- Is_Deleted - bit
          0 , -- Update_Count - int
          GETDATE() , -- Updated_On - datetime
          10347  -- Updated_By - int
 FROM CapsPay.Rp_Report_Param par WHERE par.Report_Id IN (SELECT rp.Report_Id FROM CapsPay.Rp_Report rp WHERE rp.Report_Name IN ('Batch Entry Audit')) AND par.Is_Deleted = 0;
 END;

 IF NOT EXISTS(SELECT 1 FROM CapsPay.Rp_Report_Param WHERE Report_Id IN (SELECT rp.Report_Id FROM CapsPay.Rp_Report rp WHERE rp.Report_Name IN ('Client Batch Entry Audit Alternate ID')))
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
  SELECT  (SELECT rp.Report_Id FROM CapsPay.Rp_Report rp WHERE rp.Report_Name IN ('Client Batch Entry Audit Alternate ID')) , -- Report_Id - int
          par.Param_Id, -- Param_Id - smallint
          par.Display_Order , -- Display_Order - smallint
          par.Param_Code , -- Param_Code - varchar(255)
          par.Param_Prompt , -- Param_Prompt - varchar(255)
          par.Source_Sql , -- Source_Sql - varchar(4000)
          par.Default_Sql , -- Default_Sql - varchar(4000)
          par.Is_Required , -- Is_Required - bit
          par.Is_Ignore_If_Empty , -- Is_Ignore_If_Empty - bit
          0 , -- Is_Deleted - bit
          0 , -- Update_Count - int
          GETDATE() , -- Updated_On - datetime
          10347  -- Updated_By - int
 FROM CapsPay.Rp_Report_Param par WHERE par.Report_Id IN (SELECT rp.Report_Id FROM CapsPay.Rp_Report rp WHERE rp.Report_Name IN ('Client Batch Entry Audit')) AND par.Is_Deleted = 0;
 END;