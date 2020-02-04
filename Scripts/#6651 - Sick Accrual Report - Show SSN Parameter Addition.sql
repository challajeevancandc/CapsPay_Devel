INSERT INTO CapsPay.Rp_Param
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
<<<<<<< HEAD
VALUES  ( 'pClientSickPoolIds' , -- Param_Name - varchar(50)
          'Client Sick Pool' , -- Param_Prompt - varchar(255)
=======
VALUES  ( 'pSickPool' , -- Param_Name - varchar(50)
          'Sick Pool Name' , -- Param_Prompt - varchar(255)
>>>>>>> c0350e40b... #6651 pool sick time changes for new parameters
          'LOOKUPRANGE' , -- Param_Type - varchar(100)
          'java.lang.String' , -- Param_Java_Type - varchar(100)
          'Cl_Client_Sick_Time_Pool.Client_Sick_Time_Pool_Id' , -- Filter - varchar(255)
          '' , -- Source_Sql - varchar(4000)
          'Cl_Client_Sick_Time_Pool' , -- Source_Table - varchar(50)
          'Pool_Name' , -- Source_Display_Value - varchar(50)
          'Client_Sick_Time_Pool_Id' , -- Source_Report_Value - varchar(50)
          '' , -- Default_Sql - varchar(4000)
          '' , -- Param_Dependent - varchar(50)
          0 , -- Is_Fixed_Dependent - bit
          0 , -- Is_Ignore_If_Empty - bit
          0 , -- Is_Deleted - bit
          0 , -- Update_Count - int
          GETDATE() , -- Updated_On - datetime
          10347  -- Updated_By - int
        );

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
VALUES  ( 1010 , -- Report_Id - int
          21 , -- Param_Id - smallint
          46 , -- Display_Order - smallint
          NULL , -- Param_Code - varchar(255)
          NULL , -- Param_Prompt - varchar(255)
          NULL , -- Source_Sql - varchar(4000)
          'SELECT ''false'' AS sourceReportValue' , -- Default_Sql - varchar(4000)
          1 , -- Is_Required - bit
          0 , -- Is_Ignore_If_Empty - bit
          0 , -- Is_Deleted - bit
          0 , -- Update_Count - int
          GETDATE() , -- Updated_On - datetime
          10437  -- Updated_By - int
        )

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
VALUES  ( 1014 , -- Report_Id - int
          21 , -- Param_Id - smallint
          46 , -- Display_Order - smallint
          NULL , -- Param_Code - varchar(255)
          NULL , -- Param_Prompt - varchar(255)
          NULL , -- Source_Sql - varchar(4000)
          'SELECT ''false'' AS sourceReportValue' , -- Default_Sql - varchar(4000)
          1 , -- Is_Required - bit
          0 , -- Is_Ignore_If_Empty - bit
          0 , -- Is_Deleted - bit
          0 , -- Update_Count - int
          GETDATE() , -- Updated_On - datetime
          10437  -- Updated_By - int
        )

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
SELECT   1010 AS Report_Id ,
          Param_Id ,
          4 AS Display_Order ,
          NULL AS Param_Code ,
          NULL AS Param_Prompt ,
          NULL AS Source_Sql ,
          NULL AS Default_Sql ,
          0 AS Is_Required ,
          NULL AS Is_Ignore_If_Empty ,
          0 AS Is_Deleted ,
          0 AS Update_Count ,
          GETDATE() AS Updated_On ,
          10347 Updated_By
FROM CapsPay.Rp_Param par
<<<<<<< HEAD
WHERE par.Param_Name='pClientSickPoolIds'
=======
WHERE par.Param_Name='pSickPool'
>>>>>>> c0350e40b... #6651 pool sick time changes for new parameters
UNION ALL
SELECT   1014 AS Report_Id ,
          Param_Id ,
          4 AS Display_Order ,
          NULL AS Param_Code ,
          NULL AS Param_Prompt ,
          NULL AS Source_Sql ,
          NULL AS Default_Sql ,
          0 AS Is_Required ,
          NULL AS Is_Ignore_If_Empty ,
          0 AS Is_Deleted ,
          0 AS Update_Count ,
          GETDATE() AS Updated_On ,
          10347 Updated_By
FROM CapsPay.Rp_Param par
<<<<<<< HEAD
WHERE par.Param_Name='pClientSickPoolIds';
=======
WHERE par.Param_Name='pSickPool';
>>>>>>> c0350e40b... #6651 pool sick time changes for new parameters
