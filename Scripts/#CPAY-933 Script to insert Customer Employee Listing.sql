INSERT INTO CapsPay.Rp_Param
(
    Param_Name,
    Param_Prompt,
    Param_Type,
    Param_Java_Type,
    Filter,
    Source_Sql,
    Source_Table,
    Source_Display_Value,
    Source_Report_Value,
    Default_Sql,
    Param_Dependent,
    Is_Fixed_Dependent,
    Is_Ignore_If_Empty,
    Is_Deleted,
    Update_Count,
    Updated_On,
    Updated_By
)
VALUES
(   'pShowPII', 
    'Show PII', 
    'LOOKUPRADIO',
    'java.lang.Boolean', 
     null, 
    'SELECT ''No'' AS sourceDisplayValue, ''false'' AS sourceReportValue UNION SELECT ''Yes'', ''true''',  
    NULL,  
    NULL,
    NULL, 
    'SELECT ''No'' AS paramDefaultValue',   
    NULL, 
    NULL,  
    1, 
    0, 
    0, 
    GETDATE(),  
    10347    
    )
	
	
	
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
SELECT       (SELECT Report_Id FROM CapsPay.rp_report WHERE report_code = 'TJ_CUSTEMP'),
             [Param_Id],
             76,
             NULL,
             NULL,
             NULL,
             'SELECT ''false'' AS paramDefaultValue',
             1 AS [is_required],
             0,
             0,
             0,
             GETDATE(),
             10347
FROM CapsPay.Rp_Param AS rrp
where
Param_name ='pShowPII'
GO			
