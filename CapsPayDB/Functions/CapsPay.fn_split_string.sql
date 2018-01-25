SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE FUNCTION [CapsPay].[fn_split_string] (@Ssource    VARCHAR(255),
                                             @Sdelimiter VARCHAR(12),
                                             @Iposition  INT)
Returns VARCHAR(4096)
  BEGIN
      -- --------------------------------------------------------------------------------
      --
      -- Description: Returns the value of a string that is split
      --
      -- Params:      pSourceValue - Source string that we will split
      --				sDelimiter - the delimiter
      --				iPosition - the position of the word to get
      --
      -- Test:        SELECT ufn_split_string ('First Middle Last', ' ', 2);
      --
      -- History:     12/17/2013 - Jack Gaw Created function
      --
      -- --------------------------------------------------------------------------------
      DECLARE @Icurpos INT = 1
      DECLARE @Icurindex INT=1
      DECLARE @Scharfirstindex INT = CHARINDEX(@Sdelimiter, @Ssource, @Icurpos)
      DECLARE @Scharlastindex INT = 1

      WHILE (@Icurindex < @Iposition)
        BEGIN
            SET @Scharfirstindex = CHARINDEX(@Sdelimiter, @Ssource, @Icurpos)
            SET @Icurpos = @Scharfirstindex + 1
            SET @Icurindex = @Icurindex + 1
        END

      SET @Scharlastindex = CHARINDEX(@Sdelimiter, @Ssource, @Scharfirstindex + 1)

      RETURN SUBSTRING(@Ssource, @Scharfirstindex + 1, iif(@Scharlastindex = 0, LEN(@Ssource) - @Scharfirstindex, @Scharlastindex - @Scharfirstindex))
  END 





GO
