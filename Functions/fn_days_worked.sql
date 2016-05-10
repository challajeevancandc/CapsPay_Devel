SELECT *
FROM CapsPay.Tc_Timecard_Day
WHERE Timecard_Header_Id=2203091 AND Is_Deleted=0

DROP FUNCTION [CapsPay].[fn_days_worked]

Go

CREATE FUNCTION [CapsPay].[fn_days_worked] (@P_Timecard_Header_Id INT)
Returns VARCHAR(Max)
AS
  BEGIN
      DECLARE @Days_Worked VARCHAR(Max)
      DECLARE
        @Vmth  VARCHAR(40),
        @Vday  VARCHAR(40),
        @Vyear VARCHAR(40);
      DECLARE
        @Returnstr VARCHAR(100),
        @Mthtrack  VARCHAR(100),
        @Yrtrack   VARCHAR(100);
      DECLARE @Iter INT;
      /*
      select Capspay.fn_days_worked (2203091);
      */
      DECLARE Workdays CURSOR FOR
        SELECT DATEPART(Month, tcd.g_date) cMth,
               DATEPART(Day, tcd.g_date) cDay,
               DATEPART(Year, tcd.g_date) cYear
        FROM   CapsPay.Tc_Timecard_Day tcd WITH (Nolock)
        WHERE  tcd.Timecard_Header_Id = @P_Timecard_Header_Id
               AND tcd.G_Is_Work = 1
               AND tcd.Is_Deleted = 0
        GROUP  BY
          tcd.g_date
        ORDER  BY
          tcd.g_date;

      SET @Returnstr = '';
      SET @Mthtrack = '';
      SET @Yrtrack = '';

      OPEN Workdays;

      FETCH Next FROM Workdays INTO @Vmth, @Vday, @Vyear;

      WHILE (@@FETCH_STATUS = 0)
        BEGIN
            IF @Mthtrack <> @Vmth
              BEGIN
                  IF @Iter <> 1
                    SET @Returnstr = concat(@Returnstr, ',', @Vmth, '/', @Vday);
                  ELSE
                    SET @Returnstr = concat(@Returnstr, @Vmth, '/', @Vday);
              END
            ELSE
              SET @Returnstr = concat(@Returnstr, ',', @Vday);

            IF @Yrtrack <> @Vyear
               AND @Iter <> 1
              BEGIN
                  SET @Returnstr = concat(@Returnstr, @Vmth, '/', @Vday, '/', @Vyear);
              END

            IF @Iter = 1
              BEGIN
                  SET @Yrtrack = @Vyear;
              END

            SET @Mthtrack = @Vmth;
            SET @Iter = @Iter + 1;

            FETCH Next FROM Workdays INTO @Vmth, @Vday, @Vyear;
        END

      CLOSE Workdays;

      DEALLOCATE Workdays;

      IF @Yrtrack = @Vyear
        SET @Returnstr = concat(@Returnstr, '/', @Vyear);

      RETURN @Returnstr;
  END

Go 
