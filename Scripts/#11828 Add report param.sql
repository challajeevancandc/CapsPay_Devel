IF NOT EXISTS(SELECT * FROM CapsPay.Rp_Param WHERE Param_Name IN ('pIsGTN'))
BEGIN
INSERT CapsPay.Rp_Param
        ( Param_Name ,
          Param_Prompt ,
          Param_Type ,
          Param_Java_Type ,
          Filter ,
          Source_Sql ,
          Source_Table ,
          Source_Display_Value ,
          Source_Report_Value ,
          Default_Sql ,
          Param_Dependent ,
          Is_Fixed_Dependent ,
          Is_Ignore_If_Empty ,
          Is_Deleted ,
          Update_Count ,
          Updated_On ,
          Updated_By
        )
VALUES  ( 'pIsGTN' , -- Param_Name - varchar(50)
          'Is GTN' , -- Param_Prompt - varchar(255)
          'LOOKUPRADIO' , -- Param_Type - varchar(100)
          'java.lang.String' , -- Param_Java_Type - varchar(100)
          NULL , -- Filter - varchar(255)
          'SELECT ''Yes'' AS sourceDisplayValue, ''true'' AS sourceReportValue UNION SELECT ''No'', ''false''' , -- Source_Sql - varchar(4000)
          NULL , -- Source_Table - varchar(50)
          NULL , -- Source_Display_Value - varchar(50)
          NULL , -- Source_Report_Value - varchar(50)
          'SELECT ''No'' AS paramDefaultValue' , -- Default_Sql - varchar(4000)
          NULL , -- Param_Dependent - varchar(50)
          NULL , -- Is_Fixed_Dependent - bit
          1 , -- Is_Ignore_If_Empty - bit
          0 , -- Is_Deleted - bit
          0 , -- Update_Count - int
          GETDATE() , -- Updated_On - datetime
          10347  -- Updated_By - int
        )
END