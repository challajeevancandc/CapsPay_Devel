SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE FUNCTION [CapsPay].[fn_get_psl_episode] (@Psourcevalue VARCHAR(4096))
Returns VARCHAR(4096)
AS
  BEGIN
      -- --------------------------------------------------------------------------------
      --
      -- Description: Returns the episode number for PSL interface file
      --
      -- Params:      pSourceValue - Source string from which we will extract the episode number
      --
      -- Test:        SELECT dbo.ufn_get_psl_episode ('PAYROLL FOR 8/7/2013 NON UNION EXTRA EPISODE 103');
      --
      -- History:     12/16/2013 - Jack Gaw Created function
      --
      -- --------------------------------------------------------------------------------
      DECLARE @Soriginal VARCHAR(4906);
      DECLARE @Sreturn VARCHAR(4906);
      DECLARE @Iposepisode1 INT;
      DECLARE @Iposepisode2 INT;
      DECLARE @Sepisode1 VARCHAR(4906);
      DECLARE @Sepisode2 VARCHAR(4906);
      DECLARE @Sepisode3 VARCHAR(4906);
      DECLARE @Imaxlen INT;
      DECLARE @Icurpos INT;
      DECLARE @Scurchar CHAR(1);
      DECLARE @Iexit INT;

      SET @Soriginal = @Psourcevalue;
      SET @Iposepisode1 = CHARINDEX('episode', @Soriginal, 1);
      SET @Sepisode1 = SUBSTRING(@Soriginal, @Iposepisode1 + LEN('episode'), LEN(@Soriginal) - @Iposepisode1);
      SET @Sepisode2 = REPLACE(@Sepisode1, ' ', '');
      SET @Icurpos = 1;
      SET @Imaxlen = LEN(@Sepisode2);
      SET @Iexit = 0;

      WHILE (@Icurpos <= @Imaxlen
             AND @Iexit = 0)
        BEGIN
            SET @Scurchar = SUBSTRING(@Sepisode2, @Icurpos, 1);

            IF (ASCII(@Scurchar) >= 48
                AND ASCII(@Scurchar) <= 57)
              BEGIN
                  SET @Icurpos = @Icurpos + 1;
              END
            ELSE
              BEGIN
                  SET @Iexit = 1;
              END
        END;

      SET @Sreturn = LEFT(@Sepisode2, @Icurpos - 1);

      RETURN @Sreturn;
  END 





GO
