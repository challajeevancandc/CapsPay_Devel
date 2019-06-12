INSERT INTO [CapsPay].[Rp_Param]
           ([Param_Name]
           ,[Param_Prompt]
           ,[Param_Type]
           ,[Param_Java_Type]
           ,[Filter]
           ,[Source_Sql]
           ,[Source_Table]
           ,[Source_Display_Value]
           ,[Source_Report_Value]
           ,[Default_Sql]
           ,[Param_Dependent]
           ,[Is_Fixed_Dependent]
           ,[Is_Ignore_If_Empty]
           ,[Is_Deleted]
           ,[Update_Count]
           ,[Updated_On]
           ,[Updated_By])
     VALUES
           ('pCreatedOn'
           ,'Created On'
           , 'DATERANGE'
           ,'java.util.Date'
           ,null
           ,null
           ,null
           ,null
           ,null
           ,null
           ,null
           ,null
           ,0
           ,0
           ,0
           ,GETDATE()
           ,6736)
INSERT INTO [CapsPay].[Rp_Report]
           ([Report_Code]
           ,[Report_Name]
           ,[Is_Usercol]
           ,[Is_Kodak_Report]
           ,[Export_Dir]
           ,[Child_Report_Code]
           ,[Is_Exportpdf]
           ,[Is_Check]
           ,[Is_Run_By_Invoice]
           ,[Is_Run_By_Cpjn]
           ,[Is_Generic_Disk_Export]
           ,[Is_Deleted]
           ,[Update_Count]
           ,[Updated_On]
           ,[Updated_By]
           ,[Is_Crystal]
           ,[File_Name]
           ,[Output_File_Name_Style]
           ,[Is_Database_Connection]
           ,[Report_Formats]
           ,[Sproc])
     VALUES
           ('TJ_Timecard_Report'
           ,'Metrics Timecard Report'
           ,0
           ,0
           ,NULL
           ,NULL
           ,0
           ,0
           ,0
           ,0
           ,0
           ,0
           ,0
           ,GETDATE()
           ,6736
           ,0
           ,'Metrics_Timecard_Report.jasper'
           ,0
           ,0
           ,'XLS'
           ,NULL)
GO


INSERT INTO CapsPay.Rp_Report_Param
        ( Report_Id,
          Param_Id,
          Display_Order,
          Param_Code,
          Param_Prompt,
          Source_Sql,
          Default_Sql,
          Is_Required,
          Is_Ignore_If_Empty,
          Is_Deleted,
          Update_Count,
          Updated_On,
          Updated_By
        )
VALUES  ( (SELECT Report_Id FROM CapsPay.Rp_Report WHERE Report_Code='TJ_Timecard_Report'), -- Report_Id - int
          (SELECT Param_Id FROM CapsPay.Rp_Param WHERE Is_Deleted=0 AND Param_Prompt='Product Line'), -- Param_Id - smallint
          1, -- Display_Order - smallint
          null, -- Param_Code - varchar(255)
          null, -- Param_Prompt - varchar(255)
          null, -- Source_Sql - varchar(4000)
          null, -- Default_Sql - varchar(4000)
          0, -- Is_Required - bit
          NULL, -- Is_Ignore_If_Empty - bit
          0, -- Is_Deleted - bit
          0, -- Update_Count - int
          GETDATE(), -- Updated_On - datetime
          6736  -- Updated_By - int
        ),
		( (SELECT Report_Id FROM CapsPay.Rp_Report WHERE Report_Code='TJ_Timecard_Report'), -- Report_Id - int
          (SELECT Param_Id FROM CapsPay.Rp_Param WHERE Is_Deleted=0 AND Param_Prompt LIKE '%Created On%'), -- Param_Id - smallint
          1, -- Display_Order - smallint
          null, -- Param_Code - varchar(255)
          null, -- Param_Prompt - varchar(255)
          null, -- Source_Sql - varchar(4000)
          null, -- Default_Sql - varchar(4000)
          0, -- Is_Required - bit
          NULL, -- Is_Ignore_If_Empty - bit
          0, -- Is_Deleted - bit
          0, -- Update_Count - int
          GETDATE(), -- Updated_On - datetime
          6736  -- Updated_By - int
        )

INSERT INTO CapsPay.Sys_Security_Securable
        ( Securable_Name ,
          Description ,
          Is_Deleted ,
          Update_Count ,
          Updated_On ,
          Updated_By
        )
VALUES  ( 'Report_Metrics_Timecard_Report' , -- Securable_Name - varchar(45)
          'Metrics Timecard Report' , -- Description - varchar(255)
          0 , -- Is_Deleted - bit
          0 , -- Update_Count - int
          GETDATE() , -- Updated_On - datetime
          0  -- Updated_By - int
        ) 
 
GO


