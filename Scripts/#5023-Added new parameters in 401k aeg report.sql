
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
		VALUES  ( 'pParent_Client' , -- Param_Name - varchar(50)
		          'Parent company' , -- Param_Prompt - varchar(255)
		          'LOOKUPRANGE' , -- Param_Type - varchar(100)
		          'java.lang.String' , -- Param_Java_Type - varchar(100)
		          'cl_client.client_id' , -- Filter - varchar(255)
		          'SELECT DISTINCT client_parent.Client_Name AS sourceDisplayValue, cl.Client_Parent_Id AS sourceReportValue FROM CapsPay.Cl_Client cl
JOIN CapsPay.Cl_Client client_parent ON client_parent.Client_Id = cl.Client_Parent_Id AND client_parent.Is_Deleted=0
WHERE cl.Client_Parent_Id IS NOT NULL AND cl.is_deleted = 0 ORDER BY client_parent.Client_Name ASC' , -- Source_Sql - varchar(4000)
		         null, -- Source_Table - varchar(50)
		         null, -- Source_Display_Value - varchar(50)
		         null, -- Source_Report_Value - varchar(50)
		         null, -- Default_Sql - varchar(4000)
		         null, -- Param_Dependent - varchar(50)
		          0 , -- Is_Fixed_Dependent - bit
		          0 , -- Is_Ignore_If_Empty - bit
		          0 , -- Is_Deleted - bit
		          0 , -- Update_Count - int
		          GETDATE() , -- Updated_On - datetime
		          0  -- Updated_By - int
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
VALUES  ( (SELECT Report_Id FROM CapsPay.Rp_Report WHERE Report_Code='TJ_AEG401K'), -- Report_Id - int
          (SELECT Param_Id FROM CapsPay.Rp_Param WHERE Param_Name='pParent_Client') , -- Param_Id - smallint
          0 , -- Display_Order - smallint
          null , -- Param_Code - varchar(255)
          null , -- Param_Prompt - varchar(255)
          'SELECT DISTINCT client_parent.Client_Name AS sourceDisplayValue, cl.Client_Parent_Id AS sourceReportValue FROM CapsPay.Cl_Client cl
JOIN CapsPay.Cl_Client client_parent ON client_parent.Client_Id = cl.Client_Parent_Id AND client_parent.Is_Deleted=0
WHERE cl.Client_Parent_Id IS NOT NULL AND cl.is_deleted = 0 ORDER BY client_parent.Client_Name ASC' , -- Source_Sql - varchar(4000)
          null , -- Default_Sql - varchar(4000)
          0 , -- Is_Required - bit
          0 , -- Is_Ignore_If_Empty - bit
          0 , -- Is_Deleted - bit
          0 , -- Update_Count - int
          GETDATE() , -- Updated_On - datetime
          6736  -- Updated_By - int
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
VALUES  ( (SELECT Report_Id FROM CapsPay.Rp_Report WHERE Report_Code='TJ_AEG401K'), -- Report_Id - int
          12 , -- Param_Id - smallint
          10 , -- Display_Order - smallint
          null , -- Param_Code - varchar(255)
          'Aggregate By' , -- Param_Prompt - varchar(255)
          'SELECT sourceDisplayValue,sourceReportValue FROM(SELECT 
  ''Invoice'' AS sourceDisplayValue,
  ''Invoice'' AS sourceReportValue,
  ''0'' AS columnValue
UNION
SELECT 
  ''Client'',
  ''Client'',
  ''1''
UNION
SELECT 
  ''Client/Prod Job Number'',
  ''CPJN'',
  ''2''
UNION
SELECT 
  ''Project'',
  ''Project'',
  ''3''
UNION
SELECT 
  ''Employee'',
  ''Employee'',
  ''4''
  ) tmp  
  ORDER BY columnValue' , -- Source_Sql - varchar(4000)
          'SELECT ''Invoice'' AS paramDefaultValue' , -- Default_Sql - varchar(4000)
          0 , -- Is_Required - bit
          0 , -- Is_Ignore_If_Empty - bit
          0 , -- Is_Deleted - bit
          0 , -- Update_Count - int
          GETDATE() , -- Updated_On - datetime
          6736  -- Updated_By - int
        )





