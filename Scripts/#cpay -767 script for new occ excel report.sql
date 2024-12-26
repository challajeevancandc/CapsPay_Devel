IF NOT EXISTS
(
    SELECT 1
    FROM CapsPay.Rp_Report
    WHERE Report_Name IN ( 'Cost Code Report - Occ (XLSX)' )
          AND Is_Deleted = 0
)
BEGIN
    DECLARE @Report_Name VARCHAR(50) = 'Cost Code Report - Occ (XLSX)',
            @Report_Code VARCHAR(50) = 'TJ_COST_CODE_REPORT_OCC_XLSX';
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
        0,            -- Is_Exportpdf - bit
        0,            -- Is_Check - bit
        1,            -- Is_Run_By_Invoice - bit
        0,            -- Is_Run_By_Cpjn - bit
        0,            -- Is_Generic_Disk_Export - bit
        0,            -- Is_Deleted - bit
        0,            -- Update_Count - int
        GETDATE(),    -- Updated_On - datetime
        10347,        -- Updated_By - int
        0,            -- Is_Crystal - bit
        '',           -- File_Name - varchar(100)
        0,            -- Output_File_Name_Style - smallint
        0,            -- Is_Database_Connection - bit
        'XLSX',       -- Report_Formats - varchar(45)
        'rp_cost_code_occ_new_xlsx'); -- Sproc - varchar(45)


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
    WHERE Report_Id =
    (
        SELECT Report_Id
        FROM CapsPay.Rp_Report
        WHERE Report_Name = 'Cost Code Report'
    )
          AND rp.Is_Deleted = 0;

END;
ELSE
BEGIN
    PRINT 'Already Exists';
END;

