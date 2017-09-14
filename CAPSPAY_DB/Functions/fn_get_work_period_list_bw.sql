SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON

GO

CREATE FUNCTION [CapsPay].[fn_get_work_period_list_bw] (@P_Work_Start_Date DATE,
                                                       @P_Work_End_Date   DATE,
                                                       @P_Week_Start_Day  TINYINT=0,
                                                       @P_Pay_Frequence   VARCHAR(2))
RETURNS @tmp_dates TABLE (
  work_period INT )
AS
  BEGIN
      DECLARE @V_Start_Date DATE=@P_Work_Start_Date
      DECLARE @V_Date DATE;
      DECLARE @V_Week_Increment INT=1

      WHILE (@V_Start_Date <= @P_Work_End_Date)
        BEGIN
            SET @V_Date = DATEADD(Day, -@P_Week_Start_Day, @V_Start_Date);

            DECLARE @tmp_dates_sequence TABLE
              (
                 work_date  DATE,
                 pay_period INT
              )

            INSERT INTO @tmp_dates_sequence
            SELECT @V_Start_Date,
                   DATEPART(Yyyy, @V_Date) * 100 + DATEPART(DAY, DATEADD(DAY, DATEDIFF(DAY, @P_Week_Start_Day, @V_Date) / 14 * 14, 0)) work_period

            SET @V_Start_Date=DATEADD(Day, 1, @V_Start_Date)
            SET @V_Week_Increment=iif(DATEPART(Weekday, @V_Start_Date) = @P_Week_Start_Day, @V_Week_Increment + 1, @V_Week_Increment)
        END

      INSERT INTO @tmp_dates
      SELECT DISTINCT
             pay_period
      FROM   @tmp_dates_sequence

      RETURN
  END

GO 
