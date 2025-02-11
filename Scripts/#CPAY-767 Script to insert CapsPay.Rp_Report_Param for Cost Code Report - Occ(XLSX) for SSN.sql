IF NOT EXISTS
    (
        SELECT
            1
        FROM
            CapsPay.Rp_Report_Param (NOLOCK)
        WHERE
            Report_Id IN
                (
                    SELECT
                        Report_Id
                    FROM
                        CapsPay.Rp_Report
                    WHERE
                        Report_Code = 'TJ_COST_CODE_REPORT_OCC_XLSX'
                )
            AND Param_Id IN
                    (
                        SELECT
                            Param_Id
                        FROM
                            CapsPay.Rp_Param
                        WHERE
                            Param_Name = 'pShowSSN'
                            AND Param_Prompt = 'Show full SSN'
                    )
    )
    BEGIN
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
            (
                (
                    SELECT
                        Report_Id
                    FROM
                        CapsPay.Rp_Report
                    WHERE
                        Report_Code = 'TJ_COST_CODE_REPORT_OCC_XLSX'
                ),                                                                                                    -- Report_Id - int
                (
                    SELECT
                        Param_Id
                    FROM
                        CapsPay.Rp_Param
                    WHERE
                        Param_Name = 'pShowSSN'
                        AND Param_Prompt = 'Show full SSN'
                ),                                                                                                    -- Param_Id - smallint
                66,                                                                                                   -- Display_Order - smallint
                NULL,                                                                                                 -- Param_Code - varchar(255)
                NULL,                                                                                                 -- Param_Prompt - varchar(255)
                'SELECT ''No'' AS sourceDisplayValue, ''false'' AS sourceReportValue UNION SELECT ''Yes'', ''true''', -- Source_Sql - varchar(4000)
                'SELECT ''false'' AS sourceReportValue',                                                              -- Default_Sql - varchar(4000)
                DEFAULT,                                                                                              -- Is_Required - bit
                DEFAULT,                                                                                              -- Is_Ignore_If_Empty - bit
                DEFAULT,                                                                                              -- Is_Deleted - bit
                0,                                                                                                    -- Update_Count - int
                GETDATE(),                                                                                            -- Updated_On - datetime
                10347                                                                                                 -- Updated_By - int
            );

    END;