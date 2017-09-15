SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON

GO

CREATE FUNCTION [CapsPay].[fn_get_work_period_list_bw] (@P_Work_Start_Date DATE,
                                                       @P_Work_End_Date   DATE)
RETURNS @tmp_dates TABLE (
  work_period INT )
AS
  BEGIN
      IF DATEDIFF(DAY, @P_Work_Start_Date, @P_Work_End_Date) > 7
        WITH cte
             AS (SELECT Date = @P_Work_Start_Date
                 UNION ALL
                 SELECT DATEADD(DAY, 7, date)
                 FROM   cte
                 WHERE  DATEADD(DAY, 7, date) <= @P_Work_End_Date)
        INSERT INTO @tmp_dates
        SELECT DATEPART(Yyyy, date) * 100 + (DATEPART(ww, date) / 2) + 1
        FROM   cte
        OPTION(MAXRECURSION 0)

        DELETE TOP (1) FROM @tmp_dates
      RETURN
  END

GO
