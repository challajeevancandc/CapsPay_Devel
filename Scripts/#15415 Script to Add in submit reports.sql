DECLARE @Report_Code VARCHAR(100) = 'TJ_COSTCD_MS_NEW',
        @Report_Name VARCHAR(100) = 'Cost Code Report MS';

IF NOT EXISTS
(
    SELECT 1
    FROM CapsPay.Rp_Report
    WHERE Report_Name = @Report_Name
          AND Is_Deleted = 0
)
BEGIN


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
    (   @Report_Code,                     -- Report_Code - varchar(50)
        @Report_Name,                     -- Report_Name - varchar(100)
        DEFAULT,                          -- Is_Usercol - bit
        DEFAULT,                          -- Is_Kodak_Report - bit
        NULL,                             -- Export_Dir - varchar(100)
        NULL,                             -- Child_Report_Code - varchar(50)
        DEFAULT,                          -- Is_Exportpdf - bit
        DEFAULT,                          -- Is_Check - bit
        DEFAULT,                          -- Is_Run_By_Invoice - bit
        DEFAULT,                          -- Is_Run_By_Cpjn - bit
        DEFAULT,                          -- Is_Generic_Disk_Export - bit
        DEFAULT,                          -- Is_Deleted - bit
        DEFAULT,                          -- Update_Count - int
        GETDATE(),                        -- Updated_On - datetime
        10347,                            -- Updated_By - int
        0,                                -- Is_Crystal - bit
        'cost_code_report_MS_NEW.jasper', -- File_Name - varchar(100)
        DEFAULT,                          -- Output_File_Name_Style - smallint
        DEFAULT,                          -- Is_Database_Connection - bit
        'PDF,XLS,CSV',                    -- Report_Formats - varchar(45)
        NULL                              -- Sproc - varchar(45)
        );
    -----------------------------------------------------------------------------------------
    DECLARE @report_id INT =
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
    SELECT DISTINCT
           @report_id,
           Param_Id,
           Display_Order,
           Param_Code,
           Param_Prompt,
           Source_Sql,
           Default_Sql,
           Is_Required,
           Is_Ignore_If_Empty,
           rrp.Is_Deleted,
           rrp.Update_Count,
           GETDATE(),
           10347
    FROM CapsPay.Rp_Report_Param AS rrp
        LEFT JOIN CapsPay.Rp_Report rpr
            ON rpr.Report_Id = rrp.Report_Id
    WHERE rpr.Report_Name = 'Cost Code Report'
          AND rpr.Is_Deleted = 0
          AND rrp.Is_Deleted = 0
          AND EXISTS
    (
        SELECT 1
        FROM CapsPay.Rp_Report
        WHERE Report_Id = @report_id
              AND Is_Deleted = 0
    );
END;
ELSE
BEGIN
    PRINT 'Already EXISTS';
END;





