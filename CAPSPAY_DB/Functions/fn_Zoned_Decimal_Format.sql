SET Ansi_nulls ON

Go

SET Quoted_identifier ON

Go

-- =============================================
-- Create date: 2017-05-11
-- Description:	IBM Zone Decimal Formatted Number (Z Format)
-- =============================================
CREATE FUNCTION Capspay.fn_zoned_decimal_format (@P_Number_In       DECIMAL (18, 4),
                                                 @P_Field_Width     SMALLINT,
                                                 @P_Decimal_Places  SMALLINT,
                                                 @P_Add_Lead_Zeroes SMALLINT)
Returns VARCHAR(40)
AS
  BEGIN
      DECLARE
        @Result         VARCHAR(40),
        @Rightchar      CHAR(1),
        @Newrightchar   CHAR(1),
        @Decimalfoundat INT,
        @Decimalpoints  INT

      /* 
      @P_Field_Width:  Field width may range from 1 to 40. 
      @P_Decimal_Places: Decimal places may range from 0 up to the field width, to a maximum of 16
      	The Z format is a “zoned decimal” format used on IBM mainframes. Z format encodes the sign 
      	as part of the final digit, which must be one of the following: 
         Numbers:
      0123456789
      {ABCDEFGHI  -- for positive numbers
      }JKLMNOPQR  -- for negative numbers
      example: -123.45 fn_Z_Format(-123.45, 8, 2, 1) returns 00123.4N
      SELECT CapsPay.fn_Zoned_Decimal_Format(-123.45, 8, 2, 1)
      */
      SET @Result = CONVERT(VARCHAR(40), ROUND(@P_Number_In, @P_Decimal_Places, CAST(@P_Number_In * POWER(10, @P_Decimal_Places) AS INT)%2));
      SET @Decimalfoundat = CHARINDEX('.', @Result);

      IF (@Decimalfoundat > 0)
        BEGIN
            SET @Decimalpoints = LEN(@Result) - @Decimalfoundat

            IF @Decimalpoints > @P_Decimal_Places
              SET @Result = LEFT(@Result, LEN(@Result) - (@Decimalpoints - @P_Decimal_Places))

            IF @P_Decimal_Places = 0
               AND RIGHT(@Result, 1) = '.'
              SET @Result = LEFT(@Result, LEN(@Result) - 1)
        END

      IF @P_Number_In < 0
        BEGIN
            SET @Rightchar = RIGHT(@Result, 1);
            SET @Newrightchar = CASE
                                  WHEN @Rightchar = '1' THEN
                                    'J'
                                  WHEN @Rightchar = '2' THEN
                                    'K'
                                  WHEN @Rightchar = '3' THEN
                                    'L'
                                  WHEN @Rightchar = '4' THEN
                                    'M'
                                  WHEN @Rightchar = '5' THEN
                                    'N'
                                  WHEN @Rightchar = '6' THEN
                                    'O'
                                  WHEN @Rightchar = '7' THEN
                                    'P'
                                  WHEN @Rightchar = '8' THEN
                                    'Q'
                                  WHEN @Rightchar = '9' THEN
                                    'R'
                                  ELSE
                                    '}'
                                END

            IF LEN(@Result) > 2
              SET @Result = concat(SUBSTRING(@Result, 2, LEN(@Result) - 2), @Newrightchar);
            ELSE
              SET @Result = concat(@Result, @Newrightchar);
        END

      IF (@P_Add_Lead_Zeroes = 1)
        SET @Result = RIGHT(concat(REPLICATE('0', @P_Field_Width), @Result), @P_Field_Width);
      ELSE
        SET @Result = RIGHT(concat(@Result, REPLICATE(' ', @P_Field_Width)), @P_Field_Width);

      RETURN @Result
  END

Go 
