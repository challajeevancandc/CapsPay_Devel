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
                        Report_Code = 'TJ_AUTOMATIONPAYLOADS'
                )
            AND Param_Id IN
                    (
                        SELECT
                            Param_Id
                        FROM
                            CapsPay.Rp_Param
                        WHERE
                            Param_Name = 'pClient'
                            AND Param_Prompt = 'Client/Customer'
                    )
            AND Param_Id IN
                    (
                        SELECT
                            Param_Id
                        FROM
                            CapsPay.Rp_Param
                        WHERE
                            Param_Name = 'pProject'
                            AND Param_Prompt = 'Project/Job'
                    )
            AND Param_Id IN
                    (
                        SELECT
                            Param_Id
                        FROM
                            CapsPay.Rp_Param
                        WHERE
                            Param_Name = 'pBatch'
                            AND Param_Prompt = 'Batch Number'
                    )
            AND Param_Id IN
                    (
                        SELECT
                            Param_Id
                        FROM
                            CapsPay.Rp_Param
                        WHERE
                            Param_Name = 'pSSN'
                            AND Param_Prompt = 'SSN'
                    )
            AND Param_Id IN
                    (
                        SELECT
                            Param_Id
                        FROM
                            CapsPay.Rp_Param
                        WHERE
                            Param_Name = 'pCreatedDate'
                            AND Param_Prompt = 'Created Date'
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
            AND Param_Id IN
                    (
                        SELECT
                            Param_Id
                        FROM
                            CapsPay.Rp_Param
                        WHERE
                            Param_Name = 'pPayLoadType'
                            AND Param_Prompt = 'Payload Type'
                    )
    )
    BEGIN
        DECLARE @Report_Id_Temp INT;
        SELECT
            @Report_Id_Temp = Report_Id
        FROM
            CapsPay.Rp_Report
        WHERE
            Report_Code = 'TJ_AUTOMATIONPAYLOADS';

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
                @Report_Id_Temp, -- Report_Id - int 
                (
                    SELECT
                        Param_Id
                    FROM
                        CapsPay.Rp_Param
                    WHERE
                        Param_Name = 'pClient'
                        AND Param_Prompt = 'Client/Customer'
                ),               -- Param_Id - smallint
                1,               -- Display_Order - smallint
                NULL,            -- Param_Code - varchar(255)
                NULL,            -- Param_Prompt - varchar(255)
                NULL,            -- Source_Sql - varchar(4000)
                NULL,            -- Default_Sql - varchar(4000)
                DEFAULT,         -- Is_Required - bit
                DEFAULT,         -- Is_Ignore_If_Empty - bit
                DEFAULT,         -- Is_Deleted - bit
                0,               -- Update_Count - int
                GETDATE(),       -- Updated_On - datetime
                10347            -- Updated_By - int
            ),
            (
                @Report_Id_Temp, -- Report_Id - int
                (
                    SELECT
                        Param_Id
                    FROM
                        CapsPay.Rp_Param
                    WHERE
                        Param_Name = 'pProject'
                        AND Param_Prompt = 'Project/Job'
                ),               -- Param_Id - smallint
                2,               -- Display_Order - smallint
                NULL,            -- Param_Code - varchar(255)
                NULL,            -- Param_Prompt - varchar(255)
                NULL,            -- Source_Sql - varchar(4000)
                NULL,            -- Default_Sql - varchar(4000)		
                DEFAULT,         -- Is_Required - bit
                DEFAULT,         -- Is_Ignore_If_Empty - bit
                DEFAULT,         -- Is_Deleted - bit
                0,               -- Update_Count - int
                GETDATE(),       -- Updated_On - datetime
                10347            -- Updated_By - int
            ),
            (
                @Report_Id_Temp, -- Report_Id - int
                (
                    SELECT
                        Param_Id
                    FROM
                        CapsPay.Rp_Param
                    WHERE
                        Param_Name = 'pBatch'
                        AND Param_Prompt = 'Batch Number'
                ),               -- Param_Id - smallint
                3,               -- Display_Order - smallint
                NULL,            -- Param_Code - varchar(255)
                NULL,            -- Param_Prompt - varchar(255)
                NULL,            -- Source_Sql - varchar(4000)	
                NULL,            -- Default_Sql - varchar(4000)
                DEFAULT,         -- Is_Required - bit
                DEFAULT,         -- Is_Ignore_If_Empty - bit
                DEFAULT,         -- Is_Deleted - bit
                0,               -- Update_Count - int
                GETDATE(),       -- Updated_On - datetime
                10347            -- Updated_By - int
            ),
            (
                @Report_Id_Temp, -- Report_Id - int
                (
                    SELECT
                        Param_Id
                    FROM
                        CapsPay.Rp_Param
                    WHERE
                        Param_Name = 'pSSN'
                        AND Param_Prompt = 'SSN'
                ),               -- Param_Id - smallint
                4,               -- Display_Order - smallint
                NULL,            -- Param_Code - varchar(255)
                NULL,            -- Param_Prompt - varchar(255)
                NULL,            -- Source_Sql - varchar(4000)
                NULL,            -- Default_Sql - varchar(4000)
                DEFAULT,         -- Is_Required - bit
                DEFAULT,         -- Is_Ignore_If_Empty - bit
                DEFAULT,         -- Is_Deleted - bit
                0,               -- Update_Count - int
                GETDATE(),       -- Updated_On - datetime
                10347            -- Updated_By - int
            ),
            (
                @Report_Id_Temp, -- Report_Id - int
                (
                    SELECT
                        Param_Id
                    FROM
                        CapsPay.Rp_Param
                    WHERE
                        Param_Name = 'pCreatedDate'
                        AND Param_Prompt = 'Created Date'
                ),               -- Param_Id - smallint
                5,               -- Display_Order - smallint
                NULL,            -- Param_Code - varchar(255)
                NULL,            -- Param_Prompt - varchar(255)
                NULL, NULL,      -- Default_Sql - varchar(4000)
                DEFAULT,         -- Is_Required - bit
                DEFAULT,         -- Is_Ignore_If_Empty - bit
                DEFAULT,         -- Is_Deleted - bit
                0,               -- Update_Count - int
                GETDATE(),       -- Updated_On - datetime
                10347            -- Updated_By - int
            ),
            (
                @Report_Id_Temp,                                                                                      -- Report_Id - int
                (
                    SELECT
                        Param_Id
                    FROM
                        CapsPay.Rp_Param
                    WHERE
                        Param_Name = 'pShowSSN'
                        AND Param_Prompt = 'Show full SSN'
                ),                                                                                                    -- Param_Id - smallint
                6,                                                                                                    -- Display_Order - smallint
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
            ),
            (
                @Report_Id_Temp,                       -- Report_Id - int
                (
                    SELECT
                        Param_Id
                    FROM
                        CapsPay.Rp_Param
                    WHERE
                        Param_Name = 'pPayLoadType'
                        AND Param_Prompt = 'Payload Type'
                ),                                     -- Param_Id - smallint
                6,                                     -- Display_Order - smallint
                NULL,                                  -- Param_Code - varchar(255)
                NULL,                                  -- Param_Prompt - varchar(255)
                NULL, 'SELECT 1 AS sourceReportValue', -- Default_Sql - varchar(4000)
                DEFAULT,                               -- Is_Required - bit
                DEFAULT,                               -- Is_Ignore_If_Empty - bit
                DEFAULT,                               -- Is_Deleted - bit
                0,                                     -- Update_Count - int
                GETDATE(),                             -- Updated_On - datetime
                10347                                  -- Updated_By - int
            );

    END;