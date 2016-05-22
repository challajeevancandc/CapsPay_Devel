SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [CapsPay].[RPAD]
(
	@pad_value varchar(MAX),
	@pad_length int,
	@pad_with varchar(10)
)
returns varchar(5000)
as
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
	Declare @valueResult varchar(MAX)
	 --select @valueResult=@pad_value+replace(replace(str(@pad_value,@pad_length),' ',@pad_with),@pad_value,'')
	SET @valueResult = SUBSTRING(ISNULL(@pad_value, '') + REPLICATE(@pad_with, @pad_length), 1, @pad_length);
	return @valueResult
END
GO
