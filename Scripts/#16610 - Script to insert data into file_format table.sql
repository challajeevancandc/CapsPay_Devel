IF NOT EXISTS
(
    SELECT 1
    FROM CapsPay.File_Formats
    WHERE File_Format_Type IN ( 'ZIP', 'JPEG' )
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
    (   'Batch',                       -- Category - varchar(50)
        'ZIP',                         -- File_Format_Type - varchar(10)
        0,                             -- Is_Deleted - bit
        GETDATE(),                     -- Created_On - datetime
        10347,                         -- Created_By - int
        'application/x-zip-compressed' --- App_Format - varchar(150)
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
    (   'Batch',     -- Category - varchar(50)
        'JPEG',      -- File_Format_Type - varchar(10)
        0,           -- Is_Deleted - bit
        GETDATE(),   -- Created_On - datetime
        10347,       -- Created_By - int
        'image/jpeg' --- App_Format- varchar(150)
        );

END;
ELSE
BEGIN
    PRINT 'Already EXISTS';
END;