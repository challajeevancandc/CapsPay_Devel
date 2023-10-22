IF NOT EXISTS
(
    SELECT *
    FROM CapsPay.Upload_Reports
    WHERE Report_Id = 1061
          AND Is_Upload_To_FMS = 1
          AND Is_Deleted = 0
)
BEGIN
    INSERT CapsPay.Upload_Reports
    (
        Report_Id,
        Is_Upload_To_FMS,
        Is_Deleted,
        Created_On,
        Created_By,
        Updated_On,
        Updated_By
    )
    VALUES
    (   1061,      -- Report_Id - int
        1,         -- Is_Upload_To_FMS - bit
        0,         -- Is_Deleted - bit
        GETDATE(), -- Created_On - datetime
        10347,     -- Created_By - int
        NULL,      -- Updated_On - datetime
        NULL       -- Updated_By - int
        );
END;
ELSE
BEGIN
    SELECT 'Already exists';
END;

IF NOT EXISTS
(
    SELECT *
    FROM CapsPay.Upload_Reports
    WHERE Report_Id = 391
          AND Is_Upload_To_FMS = 1
          AND Is_Deleted = 0
)
BEGIN
    INSERT CapsPay.Upload_Reports
    (
        Report_Id,
        Is_Upload_To_FMS,
        Is_Deleted,
        Created_On,
        Created_By,
        Updated_On,
        Updated_By
    )
    VALUES
    (   391,       -- Report_Id - int
        1,         -- Is_Upload_To_FMS - bit
        0,         -- Is_Deleted - bit
        GETDATE(), -- Created_On - datetime
        10347,     -- Created_By - int
        NULL,      -- Updated_On - datetime
        NULL       -- Updated_By - int
        );
END;
ELSE
BEGIN
    SELECT 'Already exists';
END;




