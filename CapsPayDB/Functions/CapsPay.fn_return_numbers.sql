CREATE FUNCTION [CapsPay].[ufn_return_numbers]
    (
        @input VARCHAR(100)
    )
RETURNS VARCHAR(100)
AS
    BEGIN
        DECLARE @i INT = 1;
        DECLARE @result VARCHAR(100) = '';
        DECLARE @char CHAR(1);

        WHILE @i <= LEN(@input)
            BEGIN
                SET @char = SUBSTRING(@input, @i, 1);

                IF ASCII(@char)
                   BETWEEN 48 AND 57 -- digits 0–9
                    SET @result = @result + @char;

                SET @i = @i + 1;
            END;

        RETURN @result;
    END;
GO
