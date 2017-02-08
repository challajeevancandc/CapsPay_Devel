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
           ('TJ_MOUNION_EXCEL'
           ,'Monthly Union Report(Excel)'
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
           ,10347
           ,0
           ,NULL
           ,0
           ,0
           ,'CSV'
           ,'rp_union_new_excel')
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
SELECT       (SELECT Report_Id FROM CapsPay.rp_report WHERE report_code = 'TJ_MOUNION_EXCEL'),
             [Param_Id],
             IIF([display_order]>=9,[display_order]+1,[display_order]) AS [display_order],
             [param_code],
             [param_prompt],
             [source_sql],
             [default_sql],
             [is_required],
             [Is_Ignore_If_Empty],
             0,
             0,
             GETDATE(),
             '10347'
FROM         CapsPay.Rp_Report_Param
WHERE        Report_Id = 889
             AND Is_Deleted = 0
		   AND Param_Id NOT IN (18)
UNION ALL
SELECT       (SELECT Report_Id FROM CapsPay.rp_report WHERE report_code = 'TJ_MOUNION_EXCEL'),
              51 AS [Param_Id],
             9 AS [display_order],
             NULL AS [param_code],
             NULL AS [param_prompt],
             NULL AS [source_sql],
             NULL AS [default_sql],
             NULL AS [is_required],
             NULL AS [Is_Ignore_If_Empty],
             0,
             0,
             GETDATE(),
             '10347'
