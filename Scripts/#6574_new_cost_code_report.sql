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
           ('TJ_COSTCD_PERF'
           ,'Cost Code Report Perf'
           ,0
           ,0
           ,NULL
           ,'TJ_COST_CODE_EXPORT_LAUNCHER'
           ,0
           ,0
           ,1
           ,1
           ,0
           ,0
           ,0
           ,GETDATE()
           ,6736
           ,0
           ,'cost_code_new.jasper'
           ,0
           ,0
           ,'PDF,XLS,CSV'
           ,null)
GO


INSERT INTO [CapsPay].[Rp_Report_Param]
            ([Report_Id],
             [Param_Id],
             [display_order],
             [param_code],
             [param_prompt],
             [source_sql],
             [default_sql],
             [is_required],
             [Is_Ignore_If_Empty],
             [Is_Deleted],
             [update_count],
             [Updated_On],
             [Updated_By])
SELECT       (SELECT Report_Id FROM CapsPay.rp_report WHERE report_code = 'TJ_COSTCD_PERF'),
             [Param_Id],
             [display_order],
             [param_code],
             [param_prompt],
             [source_sql],
             [default_sql],
             [is_required],
             [Is_Ignore_If_Empty],
             0,
             0,
             GETDATE(),
             '6736'
FROM         CapsPay.Rp_Report_Param
WHERE        Report_Id = (SELECT Report_Id FROM CapsPay.rp_report WHERE report_code = 'TJ_COSTCD')
             AND Is_Deleted = 0

/*added below scripts to merge cost code reports*/
UPDATE CapsPay.Rp_Report SET Is_Deleted=1 WHERE Report_Id=835


UPDATE CapsPay.Rp_Report
SET Report_Name='Cost Code Report',Report_Code='TJ_COSTCD'
WHERE Report_Name='Cost Code Report Perf'