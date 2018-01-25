SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE FUNCTION [CapsPay].[rpad] (@Pad_Value  VARCHAR(Max),
                                  @Pad_Length INT,
                                  @Pad_With   VARCHAR(10))
Returns VARCHAR(5000)
AS
  BEGIN
      /* ********************************************************************************************
      	2015-04-08 Dwayne, create a string function that emulates the Mysql RPAD function for MSSQL
      
      	TEST:
      		SELECT dbo.RPAD('123', 12, ' '); -- returns '123         '
      		SELECT dbo.RPAD('12345.', 14, '0'); -- returns '12345.00000000'
      		SELECT dbo.RPAD('12345678.9', 14, '0'); -- returns '12345678.90000'
      		SELECT dbo.RPAD('abc', 25, ' '); -- returns 'abc                      '
      		SELECT dbo.RPAD('123456789', 10, ' ');  -- returns '123456789 '
      		SELECT dbo.RPAD('123456789', 9, ' '); -- returns '123456789'
      		SELECT dbo.RPAD('123456789', 8, ' ');  -- returns '12345678'
      		SELECT dbo.RPAD('123456789', 7, ' ');  --  returns '1234567'
      		 
      */
      DECLARE @Valueresult VARCHAR(Max)

      --select @valueResult=@pad_value+replace(replace(str(@pad_value,@pad_length),' ',@pad_with),@pad_value,'')
      SET @Valueresult = SUBSTRING(isnull(@Pad_Value, '')
                                   + REPLICATE(@Pad_With, @Pad_Length), 1, @Pad_Length);

      RETURN @Valueresult
  END






GO
