USE [ADMINDB]
GO

/****** Object:  UserDefinedFunction [dbo].[ufn_rand_string]    Script Date: 11-09-2023 12:53:17 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE FUNCTION [dbo].[ufn_rand_string](@iterations INT)
RETURNS VARCHAR(500)
BEGIN
DECLARE @id TINYINT=1;
DECLARE @String VARCHAR(500)='';
DECLARE @alphabet VARCHAR(1)='';
DECLARE @rand INT=1;
WHILE(@id<=@iterations)
BEGIN
SET @rand =CONVERT(INT,(SELECT randnum FROM vw_random_number)*26);
SELECT @alphabet=CASE WHEN @rand=1 THEN 'a'
			WHEN @rand=2 THEN 'b'
			WHEN @rand=3 THEN 'c'
			WHEN @rand=4 THEN 'd'
			WHEN @rand=5 THEN 'e'
			WHEN @rand=6 THEN 'f'
			WHEN @rand=7 THEN 'g'
			WHEN @rand=8 THEN 'h'
			WHEN @rand=9 THEN 'i'
			WHEN @rand=10 THEN 'j'
			WHEN @rand=11 THEN 'k'
			WHEN @rand=12 THEN 'l'
			WHEN @rand=13 THEN 'm'
			WHEN @rand=14 THEN 'n'
			WHEN @rand=15 THEN 'o'
			WHEN @rand=16 THEN 'p'
			WHEN @rand=17 THEN 'q'
			WHEN @rand=18 THEN 'r'
			WHEN @rand=19 THEN 's'
			WHEN @rand=20 THEN 't'
			WHEN @rand=21 THEN 'u'
			WHEN @rand=22 THEN 'v'
			WHEN @rand=23 THEN 'w'
			WHEN @rand=24 THEN 'x'
			WHEN @rand=25 THEN 'y'
			WHEN @rand=26 THEN 'z' END
SET @String=CONCAT(@String,@alphabet);
SET @id=@id+1;
END
RETURN @String;
END
GO


