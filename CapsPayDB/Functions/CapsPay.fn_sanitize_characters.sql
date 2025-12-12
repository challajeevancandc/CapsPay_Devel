CREATE FUNCTION CapsPay.fn_sanitize_characters
(
    @Value NVARCHAR(MAX)
)
RETURNS NVARCHAR(MAX)
AS
BEGIN
    IF @Value IS NULL 
        SET @Value = '';

    ------------------------------------------------------------
    -- 1. Remove unwanted characters
    ------------------------------------------------------------
    SET @Value = REPLACE(@Value, '&', '');
    SET @Value = REPLACE(@Value, '''', '');   -- single quote
    SET @Value = REPLACE(@Value, '"', '');    -- double quote
    SET @Value = REPLACE(@Value, '|', '');

    ------------------------------------------------------------
    -- 2. Remove ALL ASCII control characters (0–31)
    ------------------------------------------------------------
    DECLARE @i INT = 0;
    WHILE @i <= 31
    BEGIN
        SET @Value = REPLACE(@Value, CHAR(@i), '');
        SET @i += 1;
    END

    ------------------------------------------------------------
    -- 3. Final trim (keeps inner spaces)
    ------------------------------------------------------------
    SET @Value = LTRIM(RTRIM(@Value));

    RETURN @Value;
END;
GO