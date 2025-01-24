IF NOT EXISTS
    (
        SELECT
            1
        FROM
            CapsPay.Rp_Param (NOLOCK)
        WHERE
            Param_Name = 'pCreatedDate'
            AND Param_Prompt = 'Created Date'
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
            (
                'pCreatedDate',   -- Param_Name - varchar(50)
                'Created Date',   -- Param_Prompt - varchar(255)
                'DATERANGE',      -- Param_Type - varchar(100)
                'java.util.Date', -- Param_Java_Type - varchar(100)
                NULL,             -- Filter - varchar(255)
                NULL,             -- Source_Sql - varchar(4000)
                NULL,             -- Source_Table - varchar(50)
                NULL,             -- Source_Display_Value - varchar(50)
                NULL,             -- Source_Report_Value - varchar(50)
                NULL,             -- Default_Sql - varchar(4000)
                NULL,             -- Param_Dependent - varchar(50)
                NULL,             -- Is_Fixed_Dependent - bit
                DEFAULT,          -- Is_Ignore_If_Empty - bit
                0,                -- Is_Deleted - bit
                0,                -- Update_Count - int
                GETDATE(),        -- Updated_On - datetime
                10347             -- Updated_By - int
            );

    END;

IF NOT EXISTS
    (
        SELECT
            1
        FROM
            CapsPay.Rp_Param (NOLOCK)
        WHERE
            Param_Name = 'pPayLoadType'
            AND Param_Prompt = 'Payload Type'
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
            (
                'pPayLoadType',          -- Param_Name - varchar(50)
                'Payload Type',          -- Param_Prompt - varchar(255)
                'LOOKUPRADIO',           -- Param_Type - varchar(100)
                'java.lang.String',      -- Param_Java_Type - varchar(100)
                NULL,                    -- Filter - varchar(255)
                'SELECT sourceDisplayValue,sourceReportValue FROM 
		(SELECT ''I9'' AS sourceDisplayValue, 1 AS sourceReportValue
		UNION SELECT ''W4'', 2
		UNION SELECT ''W9'', 3
		UNION SELECT ''DD'', 4
		) tmp
		ORDER BY tmp.sourceReportValue', -- Source_Sql - varchar(4000)
                NULL,                    -- Source_Table - varchar(50)
                NULL,                    -- Source_Display_Value - varchar(50)
                NULL,                    -- Source_Report_Value - varchar(50)
                'SELECT sourceDisplayValue,sourceReportValue FROM 
		(SELECT ''I9'' AS sourceDisplayValue, 1 AS sourceReportValue

		) tmp
		ORDER BY tmp.sourceReportValue', -- Default_Sql - varchar(4000)
                NULL,                    -- Param_Dependent - varchar(50)
                NULL,                    -- Is_Fixed_Dependent - bit
                DEFAULT,                 -- Is_Ignore_If_Empty - bit
                0,                       -- Is_Deleted - bit
                0,                       -- Update_Count - int
                GETDATE(),               -- Updated_On - datetime
                10347                    -- Updated_By - int
            );
    END;