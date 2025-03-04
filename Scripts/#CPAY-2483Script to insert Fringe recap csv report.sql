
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
           ('TJ_INVEMPDTL_FR_CSV'
           ,'Fringe Recap Report (CSV)'
           ,0
           ,0
           ,NULL
           ,NULL
           ,0
           ,0
           ,1
           ,1
           ,0
           ,0
           ,0
           ,GETDATE()
           ,10347
           ,0
           ,'fringe_recap_report_csv.jasper'
           ,0
           ,0
           ,'CSV'
           ,NULL)

INSERT INTO [CapsPay].[Rp_Report_Param]
            ([Report_Id],
             [Param_Id],
             [display_order],
           --  [param_code],
             [param_prompt],
             [source_sql],
             [default_sql],
             [is_required],
             [Is_Ignore_If_Empty],
             [Is_Deleted],
             [update_count],
             [Updated_On],
             [Updated_By])
SELECT       (SELECT Report_Id FROM CapsPay.rp_report WHERE report_code = 'TJ_INVEMPDTL_FR_CSV'),
             [Param_Id],
             5,           
             NULL AS [param_prompt],
             NULL AS [source_sql],
             NULL AS [default_sql],
             0 AS [is_required],
             NULL AS [Is_Ignore_If_Empty],
             0,
             0,
             GETDATE(),
             10347
FROM CapsPay.Rp_Param AS rrp
WHERE Param_Id =2

UNION ALL
SELECT       (SELECT Report_Id FROM CapsPay.rp_report WHERE report_code = 'TJ_INVEMPDTL_FR_CSV'),
             [Param_Id],
             10,           
             NULL AS [param_prompt],
             NULL AS [source_sql],
             NULL AS [default_sql],
             0 AS [is_required],
             NULL AS [Is_Ignore_If_Empty],
             0,
             0,
             GETDATE(),
             10347
FROM CapsPay.Rp_Param AS rrp
WHERE Param_Id =92

UNION ALL
SELECT       (SELECT Report_Id FROM CapsPay.rp_report WHERE report_code = 'TJ_INVEMPDTL_FR_CSV'),
             [Param_Id],
             15,           
             NULL AS [param_prompt],
             NULL AS [source_sql],
             NULL AS [default_sql],
             0 AS [is_required],
             NULL AS [Is_Ignore_If_Empty],
             0,
             0,
             GETDATE(),
             10347
FROM CapsPay.Rp_Param AS rrp
WHERE Param_Id =4

UNION ALL
SELECT       (SELECT Report_Id FROM CapsPay.rp_report WHERE report_code = 'TJ_INVEMPDTL_FR_CSV'),
             [Param_Id],
             17,           
             NULL AS [param_prompt],
             NULL AS [source_sql],
             NULL AS [default_sql],
             0 AS [is_required],
             NULL AS [Is_Ignore_If_Empty],
             0,
             0,
             GETDATE(),
             10347
FROM CapsPay.Rp_Param AS rrp
WHERE Param_Id =60

UNION ALL
SELECT       (SELECT Report_Id FROM CapsPay.rp_report WHERE report_code = 'TJ_INVEMPDTL_FR_CSV'),
             [Param_Id],
             20,           
             NULL AS [param_prompt],
             NULL AS [source_sql],
             NULL AS [default_sql],
             0 AS [is_required],
             NULL AS [Is_Ignore_If_Empty],
             0,
             0,
             GETDATE(),
             10347
FROM CapsPay.Rp_Param AS rrp
WHERE Param_Id =18

UNION ALL
SELECT       (SELECT Report_Id FROM CapsPay.rp_report WHERE report_code = 'TJ_INVEMPDTL_FR_CSV'),
             [Param_Id],
             25,           
             NULL AS [param_prompt],
             NULL AS [source_sql],
             NULL AS [default_sql],
             0 AS [is_required],
             NULL AS [Is_Ignore_If_Empty],
             0,
             0,
             GETDATE(),
             10347
FROM CapsPay.Rp_Param AS rrp
WHERE Param_Id =5
UNION ALL
SELECT       (SELECT Report_Id FROM CapsPay.rp_report WHERE report_code = 'TJ_INVEMPDTL_FR_CSV'),
             [Param_Id],
             30,           
             NULL AS [param_prompt],
             NULL AS [source_sql],
             NULL AS [default_sql],
             0 AS [is_required],
             NULL AS [Is_Ignore_If_Empty],
             0,
             0,
             GETDATE(),
             10347
FROM CapsPay.Rp_Param AS rrp
WHERE Param_Id =6
UNION ALL
SELECT       (SELECT Report_Id FROM CapsPay.rp_report WHERE report_code = 'TJ_INVEMPDTL_FR_CSV'),
             [Param_Id],
             35,           
             NULL AS [param_prompt],
             NULL AS [source_sql],
             NULL AS [default_sql],
             0 AS [is_required],
             NULL AS [Is_Ignore_If_Empty],
             0,
             0,
             GETDATE(),
             10347
FROM CapsPay.Rp_Param AS rrp
WHERE Param_Id =8

UNION ALL
SELECT       (SELECT Report_Id FROM CapsPay.rp_report WHERE report_code = 'TJ_INVEMPDTL_FR_CSV'),
             [Param_Id],
             40,           
             NULL AS [param_prompt],
             NULL AS [source_sql],
             NULL AS [default_sql],
             0 AS [is_required],
             NULL AS [Is_Ignore_If_Empty],
             0,
             0,
             GETDATE(),
             10347
FROM CapsPay.Rp_Param AS rrp
WHERE Param_Id =11

UNION ALL
SELECT       (SELECT Report_Id FROM CapsPay.rp_report WHERE report_code = 'TJ_INVEMPDTL_FR_CSV'),
             [Param_Id],
             45,           
             NULL AS [param_prompt],
             NULL AS [source_sql],
             NULL AS [default_sql],
             0 AS [is_required],
             NULL AS [Is_Ignore_If_Empty],
             0,
             0,
             GETDATE(),
             10347
FROM CapsPay.Rp_Param AS rrp
WHERE Param_Id =51

UNION ALL
SELECT       (SELECT Report_Id FROM CapsPay.rp_report WHERE report_code = 'TJ_INVEMPDTL_FR_CSV'),
             [Param_Id],
             50,           
             NULL AS [param_prompt],
             NULL AS [source_sql],
             NULL AS [default_sql],
             0 AS [is_required],
             NULL AS [Is_Ignore_If_Empty],
             0,
             0,
             GETDATE(),
             10347
FROM CapsPay.Rp_Param AS rrp
WHERE Param_Id =20

UNION ALL
SELECT       (SELECT Report_Id FROM CapsPay.rp_report WHERE report_code = 'TJ_INVEMPDTL_FR_CSV'),
             [Param_Id],
             55,           
             NULL AS [param_prompt],
             NULL AS [source_sql],
             NULL AS [default_sql],
             0 AS [is_required],
             NULL AS [Is_Ignore_If_Empty],
             0,
             0,
             GETDATE(),
             10347
FROM CapsPay.Rp_Param AS rrp
WHERE Param_Id =26

UNION ALL
SELECT       (SELECT Report_Id FROM CapsPay.rp_report WHERE report_code = 'TJ_INVEMPDTL_FR_CSV'),
             [Param_Id],
             60,           
             'Aggregate By' AS [param_prompt],
              'SELECT sourceDisplayValue,sourceReportValue FROM(SELECT     ''Invoice'' AS sourceDisplayValue,    ''Invoice'' AS sourceReportValue,    ''0'' AS columnValue  UNION  SELECT     ''Client/Prod Job Number'',    ''CPJN'',    ''1''
			  UNION  SELECT     ''Project'',    ''Project'',    ''2'' 
			  UNION  SELECT     ''Employee'',    ''Employee'',    ''3''    ) tmp      ORDER BY columnValue',
             'SELECT ''Invoice'' AS paramDefaultValue',
             0 AS [is_required],
             NULL AS [Is_Ignore_If_Empty],
             0,
             0,
             GETDATE(),
             10347
FROM CapsPay.Rp_Param AS rrp
WHERE Param_Id =12

