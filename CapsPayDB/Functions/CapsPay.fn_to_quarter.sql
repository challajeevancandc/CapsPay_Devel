SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		Name
-- Create date: 2015-05-15
-- Description:	
-- =============================================
CREATE FUNCTION [CapsPay].[fn_to_quarter] 
(
	-- Add the parameters for the function here
	@pay_year_month int
)
RETURNS int
AS
BEGIN
/*
	SELECT dbo.QUARTER(201512);
	SELECT dbo.QUARTER(201509);
	SELECT dbo.QUARTER(201502);
	SELECT dbo.QUARTER(201501);
	SELECT DISTINCT pay_year_month FROM ps_eor_tax;

*/
	DECLARE @Result int
	DECLARE @year CHAR(4), @month CHAR(2);
	DECLARE @cpay_year_month CHAR(10);
	-- SET @year = CONVERT(CHAR(4), @pay_year_month);
	SET @cpay_year_month = CONVERT(CHAR(10), @pay_year_month);
	SET @year = CONVERT(CHAR(4), SUBSTRING(@cpay_year_month, 1, 4));
	SET @month = CONVERT(CHAR(2), SUBSTRING(@cpay_year_month, 5, 2))
	IF @month = 1 SET @Result = 1;
	IF @month = 2 SET @Result = 1;
	IF @month = 3 SET @Result = 1;
	IF @month = 4 SET @Result = 2;
	IF @month = 5 SET @Result = 2;
	IF @month = 6 SET @Result = 2;
	IF @month = 7 SET @Result = 3;
	IF @month = 8 SET @Result = 3;
	IF @month = 9 SET @Result = 3;
	IF @month = 10 SET @Result = 4;
	IF @month = 11 SET @Result = 4;
	IF @month = 12 SET @Result = 4;
	SET @Result = CONVERT(INT, @year + RIGHT('00' + CONVERT(VARCHAR, @Result * 3), 2));
	RETURN @Result;
END








GO
