
/*
SELECT   *
FROM capspay.File_Formats AS ff
*/


INSERT INTO capspay.File_Formats
(
    Category,
    File_Format_Type,
    Is_Deleted,
    Created_On,
    Created_By,
    App_Format
)
VALUES
--(   DEFAULT, -- Category - varchar(50)
--    DEFAULT, -- File_Format_Type - varchar(10)
--    DEFAULT, -- Is_Deleted - bit
--    DEFAULT, -- Created_On - datetime
--    DEFAULT, -- Created_By - int
--    DEFAULT  -- App_Format - varchar(150)
--    )

(
'Batch',
'eml',
0,
GETDATE(),
10347,
'message/rfc822'
)