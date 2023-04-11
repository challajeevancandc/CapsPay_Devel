IF NOT EXISTS
(
    SELECT 1
    FROM CapsPay.File_Formats
    WHERE File_Format_Type IN ( 'TXT', 'CSV', 'PDF', 'DOC', 'DOCX', 'XLS', 'XLSX', 'MSG' )
)
BEGIN

    INSERT INTO CapsPay.File_Formats
    (
        Category,
        File_Format_Type,
        Is_Deleted,
        Created_On,
        Created_By,
        App_Format
    )
    VALUES
    (   'Batch',     -- Category - varchar(50)
        'TXT',       -- File_Format_Type - varchar(10)
        0,           -- Is_Deleted - bit
        GETDATE(),   -- Created_On - datetime
        10347,       -- Created_By - int
        'text/plain' --- App_Format - varchar(150)
        );

    INSERT INTO CapsPay.File_Formats
    (
        Category,
        File_Format_Type,
        Is_Deleted,
        Created_On,
        Created_By,
        App_Format
    )
    VALUES
    (   'Batch',   -- Category - varchar(50)
        'CSV',     -- File_Format_Type - varchar(10)
        0,         -- Is_Deleted - bit
        GETDATE(), -- Created_On - datetime
        10347,     -- Created_By - int
        'text/csv' --- App_Format- varchar(150)
        );

    INSERT INTO CapsPay.File_Formats
    (
        Category,
        File_Format_Type,
        Is_Deleted,
        Created_On,
        Created_By,
        App_Format
    )
    VALUES
    (   'Batch',          -- Category - varchar(50)
        'PDF',            -- File_Format_Type - varchar(10)
        0,                -- Is_Deleted - bit
        GETDATE(),        -- Created_On - datetime
        10347,            -- Created_By - int
        'application/pdf' --- App_Format- varchar(150)
        );

    INSERT INTO CapsPay.File_Formats
    (
        Category,
        File_Format_Type,
        Is_Deleted,
        Created_On,
        Created_By,
        App_Format
    )
    VALUES
    (   'Batch',             -- Category - varchar(50)
        'DOC',               -- File_Format_Type - varchar(10)
        0,                   -- Is_Deleted - bit
        GETDATE(),           -- Created_On - datetime
        10347,               -- Created_By - int
        'application/msword' --- App_Format- varchar(150)
        );



    INSERT INTO CapsPay.File_Formats
    (
        Category,
        File_Format_Type,
        Is_Deleted,
        Created_On,
        Created_By,
        App_Format
    )
    VALUES
    (   'Batch',                                                                  -- Category - varchar(50)
        'DOCX',                                                                   -- File_Format_Type - varchar(10)
        0,                                                                        -- Is_Deleted - bit
        GETDATE(),                                                                -- Created_On - datetime
        10347,                                                                    -- Created_By - int
        'application/vnd.openxmlformats-officedocument.wordprocessingml.document' --- App_Format- varchar(150)
        );

    INSERT INTO CapsPay.File_Formats
    (
        Category,
        File_Format_Type,
        Is_Deleted,
        Created_On,
        Created_By,
        App_Format
    )
    VALUES
    (   'Batch',                   -- Category - varchar(50)
        'XLS',                     -- File_Format_Type - varchar(10)
        0,                         -- Is_Deleted - bit
        GETDATE(),                 -- Created_On - datetime
        10347,                     -- Created_By - int
        'application/vnd.ms-excel' --- App_Format- varchar(150)
        );

    INSERT INTO CapsPay.File_Formats
    (
        Category,
        File_Format_Type,
        Is_Deleted,
        Created_On,
        Created_By,
        App_Format
    )
    VALUES
    (   'Batch',                                                            -- Category - varchar(50)
        'XLSX',                                                             -- File_Format_Type - varchar(10)
        0,                                                                  -- Is_Deleted - bit
        GETDATE(),                                                          -- Created_On - datetime
        10347,                                                              -- Created_By - int
        'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet' --- App_Format- varchar(150)
        );

    INSERT INTO CapsPay.File_Formats
    (
        Category,
        File_Format_Type,
        Is_Deleted,
        Created_On,
        Created_By,
        App_Format
    )
    VALUES
    (   'Batch',   -- Category - varchar(50)
        'MSG',     -- File_Format_Type - varchar(10)
        0,         -- Is_Deleted - bit
        GETDATE(), -- Created_On - datetime
        10347,     -- Created_By - int
        '');

END;
ELSE
BEGIN
    PRINT 'Already EXISTS';
END;