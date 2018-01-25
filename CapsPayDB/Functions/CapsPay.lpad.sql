SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE FUNCTION [CapsPay].[lpad] (@Pad_Value  VARCHAR(Max),
                                  @Pad_Length INT,
                                  @Pad_With   VARCHAR(10))
Returns VARCHAR(5000)
AS
  BEGIN
      /* ********************************************************************************************
      	2015-04-08 Dwayne, create a string function that emulates the Mysql LPAD function for MSSQL
      
      	TEST:
      		SELECT dbo.LPAD('123', 12, ' '); -- returns '         123'
      		SELECT dbo.LPAD('123', 12, '0'); -- returns '000000000123'
      		SELECT dbo.LPAD('123.45', 12, ' ');  -- returns  '      123.45'
      		SELECT dbo.LPAD('123.45', 12, '0');  -- returns '000000123.45'
      		SELECT dbo.LPAD('123456789', 10, ' ');  -- returns '123456789 '
      		SELECT dbo.LPAD('123456789', 9, ' '); -- returns '123456789'
      		SELECT dbo.LPAD('123456789', 8, ' ');  -- returns '12345678'
      		SELECT dbo.LPAD('123456789', 7, ' ');  --  returns '1234567'
      		 
      *************************************************************************************************  */
      DECLARE @Valueresult VARCHAR(Max);
      DECLARE @Num_Of_Characters INT;

      -- select @valueResult=@pad_value+replace(replace(str(@pad_value,@pad_length),' ',@pad_with),@pad_value,'')
      SET @Num_Of_Characters = @Pad_Length - LEN(isnull(@Pad_Value, ''));

      IF (@Num_Of_Characters > 0)
        BEGIN
            SET @Valueresult = concat(SUBSTRING(REPLICATE(@Pad_With, @Pad_Length), 1, @Num_Of_Characters), isnull(@Pad_Value, ''));
        END;
      ELSE
        SET @Valueresult = SUBSTRING(@Pad_Value, 1, @Pad_Length);

      RETURN @Valueresult;
  END 





GO
