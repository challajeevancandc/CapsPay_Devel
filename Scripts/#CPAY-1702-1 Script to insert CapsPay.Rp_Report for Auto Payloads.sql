IF NOT EXISTS
    (
        SELECT
            1
        FROM
            CapsPay.Rp_Report (NOLOCK)
        WHERE
            Report_Code = 'TJ_AUTOMATIONPAYLOADS'
            AND Report_Name = 'Automation Payloads'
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
            (
                'TJ_AUTOMATIONPAYLOADS', -- Report_Code - varchar(50)
                'Automation Payloads',   -- Report_Name - varchar(100)
                0,                       -- Is_Usercol - bit
                0,                       -- Is_Kodak_Report - bit
                NULL,                    -- Export_Dir - varchar(100)
                NULL,                    -- Child_Report_Code - varchar(50)
                0,                       -- Is_Exportpdf - bit
                0,                       -- Is_Check - bit
                0,                       -- Is_Run_By_Invoice - bit
                0,                       -- Is_Run_By_Cpjn - bit
                0,                       -- Is_Generic_Disk_Export - bit
                0,                       -- Is_Deleted - bit
                0,                       -- Update_Count - int
                GETDATE(),               -- Updated_On - datetime
                10347,                   -- Updated_By - int
                0,                       -- Is_Crystal - bit
                NULL,                    -- File_Name - varchar(100)
                0,                       -- Output_File_Name_Style - smallint
                0,                       -- Is_Database_Connection - bit
                'XLS,CSV',               -- Report_Formats - varchar(45)
                'rp_automation_payloads' -- Sproc - varchar(45)
            );

    END;