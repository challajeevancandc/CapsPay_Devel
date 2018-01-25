SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE FUNCTION [CapsPay].[fn_rpt_number_to_word] (@Input DECIMAL (18, 2) -- Input number with as many as 18 digits
)
Returns VARCHAR(1000)
AS
  BEGIN
      DECLARE @Number NUMERIC(38, 0)

      SET @Number = @Input

      DECLARE @Cents AS BIGINT;

      SET @Cents = (@Input - FLOOR(@Input)) * 100;
      SET @Number = FLOOR(@Input);

      DECLARE @Inputnumber VARCHAR(38)
      DECLARE @Numberstable TABLE
        (
           number CHAR(2),
           word   VARCHAR(10)
        )
      DECLARE @Outputstring VARCHAR(8000)
      DECLARE @Length INT
      DECLARE @Counter INT
      DECLARE @Loops INT
      DECLARE @Position INT
      DECLARE @Chunk CHAR(3) -- for chunks of 3 numbers
      DECLARE @Tensones CHAR(2)
      DECLARE @Hundreds CHAR(1)
      DECLARE @Tens CHAR(1)
      DECLARE @Ones CHAR(1)

      -- IF @Number = 0 Return 'Zero'
      -- initialize the variables
      SELECT @Inputnumber = CONVERT(VARCHAR(38), @Number),
             @Outputstring = '',
             @Counter = 1

      SELECT @Length = LEN(@Inputnumber),
             @Position = LEN(@Inputnumber) - 2,
             @Loops = LEN(@Inputnumber) / 3

      -- make sure there is an extra loop added for the remaining numbers
      IF LEN(@Inputnumber) % 3 <> 0
        SET @Loops = @Loops + 1

      -- insert data for the numbers and words
      INSERT INTO @Numberstable
      SELECT '00',
             ''
      UNION ALL
      SELECT '01',
             'one'
      UNION ALL
      SELECT '02',
             'two'
      UNION ALL
      SELECT '03',
             'three'
      UNION ALL
      SELECT '04',
             'four'
      UNION ALL
      SELECT '05',
             'five'
      UNION ALL
      SELECT '06',
             'six'
      UNION ALL
      SELECT '07',
             'seven'
      UNION ALL
      SELECT '08',
             'eight'
      UNION ALL
      SELECT '09',
             'nine'
      UNION ALL
      SELECT '10',
             'ten'
      UNION ALL
      SELECT '11',
             'eleven'
      UNION ALL
      SELECT '12',
             'twelve'
      UNION ALL
      SELECT '13',
             'thirteen'
      UNION ALL
      SELECT '14',
             'fourteen'
      UNION ALL
      SELECT '15',
             'fifteen'
      UNION ALL
      SELECT '16',
             'sixteen'
      UNION ALL
      SELECT '17',
             'seventeen'
      UNION ALL
      SELECT '18',
             'eighteen'
      UNION ALL
      SELECT '19',
             'nineteen'
      UNION ALL
      SELECT '20',
             'twenty'
      UNION ALL
      SELECT '30',
             'thirty'
      UNION ALL
      SELECT '40',
             'forty'
      UNION ALL
      SELECT '50',
             'fifty'
      UNION ALL
      SELECT '60',
             'sixty'
      UNION ALL
      SELECT '70',
             'seventy'
      UNION ALL
      SELECT '80',
             'eighty'
      UNION ALL
      SELECT '90',
             'ninety'

      WHILE @Counter <= @Loops
        BEGIN
            -- get chunks of 3 numbers at a time, padded with leading zeros
            SET @Chunk = RIGHT('000' + SUBSTRING(@Inputnumber, @Position, 3), 3)

            IF @Chunk <> '000'
              BEGIN
                  SELECT @Tensones = SUBSTRING(@Chunk, 2, 2),
                         @Hundreds = SUBSTRING(@Chunk, 1, 1),
                         @Tens = SUBSTRING(@Chunk, 2, 1),
                         @Ones = SUBSTRING(@Chunk, 3, 1)

                  -- If twenty or less, use the word directly from @NumbersTable
                  IF CONVERT(INT, @Tensones) <= 20
                      OR @Ones = '0'
                    BEGIN
                        SET @Outputstring = (SELECT word
                                             FROM   @Numberstable
                                             WHERE  @Tensones = number)
                                            + CASE @Counter WHEN 1 THEN '' -- No name
                                            WHEN 2 THEN ' thousand ' WHEN 3 THEN ' million ' WHEN 4 THEN ' billion ' WHEN 5 THEN ' trillion ' WHEN 6 THEN ' quadrillion ' WHEN 7 THEN ' quintillion '
                                            WHEN
                                            8
                                            THEN
                                            ' sextillion '
                                            WHEN 9 THEN ' septillion ' WHEN 10 THEN ' octillion ' WHEN 11 THEN ' nonillion ' WHEN 12 THEN ' decillion ' WHEN 13 THEN ' undecillion ' ELSE '' END +
                                            @Outputstring
                    END
                  ELSE
                    BEGIN -- break down the ones and the tens separately
                        SET @Outputstring = ' '
                                            + (SELECT word
                                               FROM   @Numberstable
                                               WHERE  @Tens + '0' = number)
                                            + '-'
                                            + (SELECT word
                                               FROM   @Numberstable
                                               WHERE  '0' + @Ones = number)
                                            + CASE @Counter WHEN 1 THEN '' -- No name
                                            WHEN 2 THEN ' thousand ' WHEN 3 THEN ' million ' WHEN 4 THEN ' billion ' WHEN 5 THEN ' trillion ' WHEN 6 THEN ' quadrillion ' WHEN 7 THEN ' quintillion '
                                            WHEN
                                            8
                                            THEN
                                            ' sextillion '
                                            WHEN 9 THEN ' septillion ' WHEN 10 THEN ' octillion ' WHEN 11 THEN ' nonillion ' WHEN 12 THEN ' decillion ' WHEN 13 THEN ' undecillion ' ELSE '' END +
                                            @Outputstring
                    END

                  -- now get the hundreds
                  IF @Hundreds <> '0'
                    BEGIN
                        SET @Outputstring = (SELECT word
                                             FROM   @Numberstable
                                             WHERE  '0' + @Hundreds = number)
                                            + ' hundred ' + @Outputstring
                    END
              END

            SELECT @Counter = @Counter + 1,
                   @Position = @Position - 3
        END

      -- Remove any double spaces
      SET @Outputstring = LTRIM(RTRIM(REPLACE(@Outputstring, '  ', ' ')))
      SET @Outputstring = UPPER(LEFT(@Outputstring, 1))
                          + SUBSTRING(@Outputstring, 2, 8000)

      IF (@Number = 0)
        SET @Outputstring = UPPER(concat('ZERO AND ', RIGHT(concat('00', CONVERT(VARCHAR(20), @Cents)), 2), ' / 100 DOLLARS'));
      ELSE
        SET @Outputstring = UPPER(concat(@Outputstring, ' AND ', RIGHT(concat('00', CONVERT(VARCHAR(20), @Cents)), 2), ' / 100 DOLLARS'));

      RETURN @Outputstring;
  END






GO
