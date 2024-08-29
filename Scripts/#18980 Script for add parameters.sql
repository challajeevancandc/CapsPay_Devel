IF NOT EXISTS
(
    SELECT 1
    FROM CapsPay.Rp_Param
    WHERE Param_Name IN ( 'pRuleName','PState')
          AND Is_Deleted = 0
)
BEGIN
    DECLARE @pRuleName_Id INT;
    DECLARE @PState_Id INT;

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
    (   'pRuleName',                      -- Param_Name - varchar(50)
        'Rule Name',                      -- Param_Prompt - varchar(255)
        'LOOKUPRANGE',                    -- Param_Type - varchar(100)
        'java.lang.String',               -- Param_Java_Type - varchar(100)
        'Sick_Time_Accrual_Rule.Rule_Id', -- Filter - varchar(255)
        '',                               -- Source_Sql - varchar(4000)
        'Sick_Time_Accrual_Rule',         -- Source_Table - varchar(50)
        'Rule_Name',                      -- Source_Display_Value - varchar(50)
        'Rule_Id',                        -- Source_Report_Value - varchar(50)
        NULL,                             -- Default_Sql - varchar(4000)
        NULL,                             -- Param_Dependent - varchar(50)
        NULL,                             -- Is_Fixed_Dependent - bit
        0,                                -- Is_Ignore_If_Empty - bit
        0,                                -- Is_Deleted - bit
        0,                                -- Update_Count - int
        GETDATE(),                        -- Updated_On - datetime
        10347                             -- Updated_By - int
        );

		INSERT INTO CapsPay.Rp_Param
(
    [Param_Name],
    [Param_Prompt],
    [Param_Type],
    [Param_Java_Type],
    [Filter],
    [Source_Sql],
    [Source_Table],
    [Source_Display_Value],
    [Source_Report_Value],
    [Default_Sql],
    [Param_Dependent],
    [Is_Fixed_Dependent],
    [Is_Ignore_If_Empty],
    [Is_Deleted],
    [Update_Count],
    [Updated_On],
    [Updated_By]
)
VALUES
('PState', 'State', 'LOOKUPRANGEV', 'java.lang.String', NULL,
 'SELECT DISTINCT loc_state  AS sourceDisplayValue, loc_state  AS sourceReportValue FROM CapsPay.su_location WHERE Loc_State<>'' '' ORDER BY loc_state',
 NULL, NULL, NULL, NULL, NULL, 0, 0, 0, 0, GETDATE(), 10347);

    SELECT @pRuleName_Id = Param_Id
    FROM CapsPay.Rp_Param
    WHERE Param_Name = 'pRuleName'
          AND Is_Deleted = 0;

    SELECT @PState_Id = Param_Id
    FROM CapsPay.Rp_Param
    WHERE Param_Name = 'PState'
          AND Is_Deleted = 0;

    INSERT INTO CapsPay.Rp_Report_Param
    (
        Report_Id,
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
    SELECT Report_Id,
           @pRuleName_Id,
           6 AS Display_Order,
           NULL AS Param_Code,
           NULL AS Param_Prompt,
           NULL AS Source_Sql,
           NULL AS Default_Sql,
           0 AS Is_Required,
           0 AS Is_Ignore_If_Empty,
           0 AS Is_Deleted,
           0 AS Update_Count,
           GETDATE() AS Updated_On,
           10347 AS Updated_By
    FROM CapsPay.Rp_Report
    WHERE Report_Name IN
							(
							'Sick Time Accrual',
							'Sick Time Accrual Excel',
							'Sick Time Accrual (West Hollywood)',
							'Sick Time Accrual Excel (West Hollywood)',
							'Sick Time Accrual Group'
							)
          AND Is_Deleted = 0;

    INSERT INTO CapsPay.Rp_Report_Param
    (
        Report_Id,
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
    SELECT Report_Id,
           @PState_Id,
           7 AS Display_Order,
           NULL AS Param_Code,
           NULL AS Param_Prompt,
           NULL AS Source_Sql,
           NULL AS Default_Sql,
           0 AS Is_Required,
           0 AS Is_Ignore_If_Empty,
           0 AS Is_Deleted,
           0 AS Update_Count,
           GETDATE() AS Updated_On,
           10347 AS Updated_By
    FROM CapsPay.Rp_Report
    WHERE Report_Name IN ( 'Sick Time Accrual', 'Sick Time Accrual Excel','Sick Time Accrual Group'
                         )
          AND Is_Deleted = 0;
END;
ELSE
BEGIN
    SELECT 'Already Exist';
END;
