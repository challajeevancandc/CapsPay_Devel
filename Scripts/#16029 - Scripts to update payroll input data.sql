IF NOT EXISTS
(
    SELECT 1
    FROM CapsPay.Rp_Report
    WHERE Report_Name IN ( 'Automation Ingestion Payload' )
          AND Is_Deleted = 0
)
BEGIN
    DECLARE @Report_Name VARCHAR(50) = 'Automation Ingestion Payload',
            @Report_Code VARCHAR(50) = 'AUTOMATION_INGESTION_PAYLOAD';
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
    (   @Report_Code,                       -- Report_Code - varchar(50)
        @Report_Name,                       -- Report_Name - varchar(100)
        0,                                  -- Is_Usercol - bit
        0,                                  -- Is_Kodak_Report - bit
        NULL,                               -- Export_Dir - varchar(100)
        NULL,                               -- Child_Report_Code - varchar(50)
        NULL,                               -- Is_Exportpdf - bit
        0,                                  -- Is_Check - bit
        NULL,                               -- Is_Run_By_Invoice - bit
        0,                                  -- Is_Run_By_Cpjn - bit
        0,                                  -- Is_Generic_Disk_Export - bit
        0,                                  -- Is_Deleted - bit
        0,                                  -- Update_Count - int
        GETDATE(),                          -- Updated_On - datetime
        10347,                              -- Updated_By - int
        0,                                  -- Is_Crystal - bit
        'timecard_payload_creation.jasper', -- File_Name - varchar(100)
        0,                                  -- Output_File_Name_Style - smallint
        0,                                  -- Is_Database_Connection - bit
        'XLS',                              -- Report_Formats - varchar(45)
        NULL); -- Sproc - varchar(45)


    DECLARE @P_Report_id INT =
            (
                SELECT Report_Id
                FROM CapsPay.Rp_Report
                WHERE Report_Name = @Report_Name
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
    SELECT @P_Report_id,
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
           GETDATE(),
           10347
    FROM CapsPay.Rp_Report_Param rp
    WHERE Param_Id =
    (
        SELECT Param_Id
        FROM CapsPay.Rp_Param
        WHERE Param_Name = 'p_Batch'
              AND Is_Deleted = 0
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
    WHERE Report_Code = 'TJ_TIMECARD_CREATION_PAYLOAD'
          AND Sproc = 'rp_payroll_input_data'
)
BEGIN

    UPDATE rpt
    SET rpt.File_Name = NULL,
        rpt.Sproc = 'rp_payroll_input_data',
        rpt.Report_Formats = 'xlsx'
    FROM CapsPay.Rp_Report rpt
    WHERE rpt.Report_Code = 'TJ_TIMECARD_CREATION_PAYLOAD';


END;
ELSE
BEGIN
    PRINT 'Already EXISTS';
END;


UPDATE CapsPay.Rp_Param
SET Param_Prompt = 'Batch Number'
WHERE Param_Id = 107;

UPDATE rpt
SET rpt.Report_Formats = 'XLSX'
FROM CapsPay.Rp_Report rpt
WHERE rpt.Report_Code = 'TJ_TIMECARD_CREATION_PAYLOAD';

