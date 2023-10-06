IF NOT EXISTS
(
    SELECT 1
    FROM CapsPay.Rp_Report
    WHERE Report_Name IN ( 'Automation Ingestion Payload' )
          AND Report_Code IN ( 'TJ_TIMECARD_CREATION_PAYLOAD' )
          AND Is_Deleted = 0
)
BEGIN
    DECLARE @Report_Name VARCHAR(50) = 'Automation Ingestion Payload',
            @Report_Code VARCHAR(50) = 'TJ_TIMECARD_CREATION_PAYLOAD';
    INSERT INTO CapsPay.Rp_Report
    (
        Report_Code,
        Report_Name,
        Is_Usercol,
        Is_Kodak_Report,
        Export_Dir,
        Child_Report_Code,
        Is_Exportpdf,
        Is_Check,
        Is_Run_By_Invoice,
        Is_Run_By_Cpjn,
        Is_Generic_Disk_Export,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By,
        Is_Crystal,
        File_Name,
        Output_File_Name_Style,
        Is_Database_Connection,
        Report_Formats,
        Sproc
    )
    VALUES
    (   @Report_Code, -- Report_Code - varchar(50)
        @Report_Name, -- Report_Name - varchar(100)
        0,            -- Is_Usercol - bit
        0,            -- Is_Kodak_Report - bit
        NULL,         -- Export_Dir - varchar(100)
        NULL,         -- Child_Report_Code - varchar(50)
        NULL,         -- Is_Exportpdf - bit
        0,            -- Is_Check - bit
        NULL,         -- Is_Run_By_Invoice - bit
        0,            -- Is_Run_By_Cpjn - bit
        0,            -- Is_Generic_Disk_Export - bit
        0,            -- Is_Deleted - bit
        0,            -- Update_Count - int
        GETDATE(),    -- Updated_On - datetime
        10347,        -- Updated_By - int
        0,            -- Is_Crystal - bit
        NULL,         -- File_Name - varchar(100)
        0,            -- Output_File_Name_Style - smallint
        0,            -- Is_Database_Connection - bit
        'XLSX',       -- Report_Formats - varchar(45)
        'rp_payroll_input_data'); -- Sproc - varchar(45)
END;
ELSE
BEGIN
    PRINT 'Already Exists';
END;

IF NOT EXISTS
(
    SELECT 1
    FROM CapsPay.Rp_Param
    WHERE Param_Name = 'p_Batch'
          AND Param_Prompt = 'Batch Number'
          AND Param_Type = 'GENERICTEXT'
          AND Is_Deleted = 0
)
BEGIN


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
    (   'p_Batch',           -- Param_Name - varchar(50)
        'Batch Number',      -- Param_Prompt - varchar(255)
        'GENERICTEXT',       -- Param_Type - varchar(100)
        'java.lang.Long',    -- Param_Java_Type - varchar(100)
        'pa_batch.batch_id', -- Filter - varchar(255)
        NULL,                -- Source_Sql - varchar(4000)
        'pa_batch',          -- Source_Table - varchar(50)
        'batch_id',          -- Source_Display_Value - varchar(50)
        'batch_id',          -- Source_Report_Value - varchar(50)
        0,                   -- Default_Sql - varchar(4000)
        'pClient',           -- Param_Dependent - varchar(50)
        0,                   -- Is_Fixed_Dependent - bit
        DEFAULT,             -- Is_Ignore_If_Empty - bit
        DEFAULT,             -- Is_Deleted - bit
        DEFAULT,             -- Update_Count - int
        GETDATE(),           -- Updated_On - datetime
        10347                -- Updated_By - int
        );
END;
ELSE
BEGIN
    PRINT 'Already Exists';
END;

IF NOT EXISTS
(
    SELECT 1
    FROM CapsPay.Rp_Report
    WHERE Report_Name IN ( 'Automation Ingestion Payload' )
          AND Report_Code IN ( 'TJ_TIMECARD_CREATION_PAYLOAD' )
          AND Is_Deleted = 0
)
BEGIN


    DECLARE @P_Report_id INT =
            (
                SELECT Report_Id
                FROM CapsPay.Rp_Report
                WHERE Report_Name = 'Automation Ingestion Payload'
                      AND Report_Code = 'TJ_TIMECARD_CREATION_PAYLOAD'
                      AND Is_Deleted = 0
            );

    DECLARE @P_Param_id INT =
            (
                SELECT Param_Id
                FROM CapsPay.Rp_Param
                WHERE Param_Name = 'p_Batch'
                      AND Is_Deleted = 0
            );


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
    VALUES
    (   @P_Report_id, -- Report_Id - int
        @P_Param_id,  -- Param_Id - smallint
        DEFAULT,      -- Display_Order - smallint
        NULL,         -- Param_Code - varchar(255)
        NULL,         -- Param_Prompt - varchar(255)
        NULL,         -- Source_Sql - varchar(4000)
        NULL,         -- Default_Sql - varchar(4000)
        DEFAULT,      -- Is_Required - bit
        DEFAULT,      -- Is_Ignore_If_Empty - bit
        DEFAULT,      -- Is_Deleted - bit
        DEFAULT,      -- Update_Count - int
        GETDATE(),    -- Updated_On - datetime
        10347         -- Updated_By - int
        );
END;
ELSE
BEGIN
    PRINT 'Already Exists';
END;

