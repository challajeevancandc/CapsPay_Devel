IF NOT EXISTS
(
    SELECT 1
    FROM CapsPay.File_Formats
    WHERE File_Format_Type = 'MSG'
          AND App_Format = 'msg'
)
BEGIN

    UPDATE CapsPay.File_Formats
    SET App_Format = 'msg'
    WHERE File_Format_Type = 'MSG';


END;
ELSE
BEGIN
    PRINT 'Already EXISTS';
END;