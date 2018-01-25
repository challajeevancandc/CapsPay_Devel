SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Author:		Patil
-- Create date: 03/13/2015
-- --------------------------------------------------------------------------------
--
-- Description: Returns the episode number for EP interface file
--
-- Params:      pSourceValue - Source string from which we will extract the episode number
--
-- Test:        SELECT fn_get_ep_episode ('PAYROLL FOR 8/7/2013 NON UNION EXTRA EPISODE 103');
--				SELECT fn_get_ep_episode ('PAYROLL FOR 8/7/2013 NON UNION EXTRA EP 103');
--
-- History:     1/14/2014 - Jack Gaw Created function
--
-- --------------------------------------------------------------------------------
-- =============================================
CREATE FUNCTION [CapsPay].[fn_get_ep_episode] (@Psourcevalue VARCHAR(4096))
Returns VARCHAR(4096)
AS
  BEGIN
      DECLARE @Soriginal VARCHAR(4906)
      DECLARE @Sreturn VARCHAR(4906)
      DECLARE @Iposepisode1 INT
      DECLARE @Iposepisode2 INT
      DECLARE @Sepisode1 VARCHAR(4906)
      DECLARE @Sepisode2 VARCHAR(4906)
      DECLARE @Sepisode3 VARCHAR(4906)
      DECLARE @Imaxlen INT
      DECLARE @Icurpos INT
      DECLARE @Scurchar CHAR(1)
      DECLARE @Iexit INT

      SET @Soriginal = @Psourcevalue
      SET @Iposepisode1 = CHARINDEX('episode', @Soriginal)

      IF @Iposepisode1 > 0
        BEGIN
            SET @Sepisode1 = SUBSTRING(@Soriginal, @Iposepisode1 + LEN('episode'), LEN(@Soriginal))
            SET @Sepisode2 = REPLACE(@Sepisode1, ' ', '')
            SET @Icurpos = 1
            SET @Imaxlen = LEN(@Sepisode2)
            SET @Iexit = 0

            WHILE (@Icurpos <= @Imaxlen
                   AND @Iexit = 0)
              BEGIN
                  SET @Scurchar = SUBSTRING(@Sepisode2, @Icurpos, 1);

                  IF (ASCII(@Scurchar) >= 48
                      AND ASCII(@Scurchar) <= 57)
                    BEGIN
                        SET @Icurpos = @Icurpos + 1
                    END
                  ELSE
                    BEGIN
                        SET @Iexit = 1
                    END
              END

            SET @Sreturn=SUBSTRING(@Sepisode2, 0, @Icurpos - 1); --(after)kamal
        END
      --RETURN SUBSTRING(@sEpisode2, 0, @iCurPos - 1) --(before) kamal commented this to resolve the clepisode issue #4783
      ELSE
        BEGIN
            SET @Iposepisode1 = CHARINDEX('ep', @Soriginal)
            SET @Sepisode1 = SUBSTRING(@Soriginal, @Iposepisode1 + LEN('ep'), LEN(@Soriginal))
            SET @Sepisode2 = REPLACE(@Sepisode1, ' ', '')
            SET @Icurpos = 1;
            SET @Imaxlen = LEN(@Sepisode2);
            SET @Iexit = 0;

            WHILE (@Icurpos <= @Imaxlen
                   AND @Iexit = 0)
              BEGIN
                  SET @Scurchar = SUBSTRING(@Sepisode2, @Icurpos, 1)

                  IF (ASCII(@Scurchar) >= 48
                      AND ASCII(@Scurchar) <= 57)
                    BEGIN
                        SET @Icurpos = @Icurpos + 1
                    END
                  ELSE
                    BEGIN
                        SET @Iexit = 1;
                    END
              END

            SET @Sreturn=SUBSTRING(@Sepisode2, 1, @Icurpos - 1); --(after)kamal
        --RETURN SUBSTRING(@sEpisode2, 1, @iCurPos - 1) --(before) kamal commented this to resolve the clepisode issue #4783
        END

      RETURN @Sreturn;
  END 





GO
