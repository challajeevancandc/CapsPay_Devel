IF NOT EXISTS
    (
        SELECT
            1
        FROM
            CapsPay.Rp_Report
        WHERE
            Report_Name    = 'Vacation Accrual Report Excel'
            AND Is_Deleted = 0
    )
    BEGIN
        DECLARE @P_Report INT;
        DECLARE @P_Old_Report_id INT =
                    (
                        SELECT
                            Report_Id
                        FROM
                            CapsPay.Rp_Report
                        WHERE
                            Report_Code    = 'SICK_TIME_ACCRUAL_EXCEL'
                            AND Is_Deleted = 0
                    );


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
                'Vacation_Accrual_Excel',           -- Report_Code - varchar(50)
                'Vacation Accrual Report Excel',    -- Report_Name - varchar(100)
                DEFAULT,                            -- Is_Usercol - bit
                DEFAULT,                            -- Is_Kodak_Report - bit
                NULL,                               -- Export_Dir - varchar(100)
                NULL,                               -- Child_Report_Code - varchar(50)
                0,                                  -- Is_Exportpdf - bit
                0,                                  -- Is_Check - bit
                0,                                  -- Is_Run_By_Invoice - bit
                0,                                  -- Is_Run_By_Cpjn - bit
                0,                                  -- Is_Generic_Disk_Export - bit
                0,                                  -- Is_Deleted - bit
                0,                                  -- Update_Count - int
                GETDATE(),                          -- Updated_On - datetime
                10347,                              -- Updated_By - int
                0,                                  -- Is_Crystal - bit
                NULL,                               -- File_Name - varchar(100)
                0,                                  -- Output_File_Name_Style - smallint
                0,                                  -- Is_Database_Connection - bit
                'CSV',                              -- Report_Formats - varchar(45)
                'rp_vacation_accrual_data_Excel'    -- Sproc - varchar(45)
            );

        SET @P_Report =
            (
                SELECT
                    Report_Id
                FROM
                    CapsPay.Rp_Report
                WHERE
                    Report_Name    = 'Vacation Accrual Report Excel'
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
                    SELECT
                            @P_Report,
                            rppar.Param_Id,
                            rppar.Display_Order,
                            rppar.Param_Code,
                            rppar.Param_Prompt,
                            rppar.Source_Sql,
                            rppar.Default_Sql,
                            rppar.Is_Required,
                            rppar.Is_Ignore_If_Empty,
                            0         AS Is_Deleted,
                            0         AS Update_Count,
                            GETDATE() AS Updated_On,
                            10347     AS Updated_By
                    FROM
                            CapsPay.Rp_Report_Param rppar
                        JOIN
                            CapsPay.Rp_Param        parm
                                ON parm.Param_Id        = rppar.Param_Id
                                   AND  parm.Is_Deleted = 0
                    WHERE
                            parm.Param_Name IN (
                                                   'pClient', 'pSSN', 'pShowSSN'
                                               )
                            AND rppar.Report_Id = @P_Old_Report_id;


    END;
ELSE
    BEGIN

        SELECT
            'Already Exists';
    END;

