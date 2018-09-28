SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		Patil
-- Create date:  08/09/2016
-- Description:	Returns work period between start and end date.
-- =============================================
CREATE FUNCTION [CapsPay].[fn_get_work_period_list] (@P_Work_Start_Date DATE,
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
            SET @V_Date = DATEADD(DAY, -@P_Week_Start_Day, @V_Start_Date);

            DECLARE @tmp_dates_sequence TABLE
              (
                 work_date  DATE,
                 pay_period INT
              )

            INSERT INTO @tmp_dates_sequence
            SELECT @V_Start_Date,
                   CASE
                     WHEN @P_Pay_Frequence = 'W' THEN
                       DATEPART(Yyyy, @V_Date) * 100 + DATEPART(Wk, @V_Date)
                     WHEN @P_Pay_Frequence = 'BW' THEN
                       IIF((DATEPART(Yyyy, @V_Date) * 100 + FLOOR(DATEPART(Wk, @V_Date) / 2) + DATEPART(Wk, @V_Date) % 2) % 2 = 1, DATEPART(Yyyy, @V_Date) * 100 + FLOOR(DATEPART(Wk, @V_Date) / 2) + DATEPART(Wk, @V_Date) % 2, NULL)
                     WHEN @P_Pay_Frequence = 'SM' THEN
                       DATEPART(Yyyy, @V_Date) * 100 + CASE
                                                         WHEN DATEPART(Dd, @V_Date) <= 15 THEN
                                                           ((DATEPART(Mm, @V_Date) * 2) - 1)
                                                         ELSE
                                                           (DATEPART(Mm, @V_Date) * 2)
                                                       END
                     ELSE
                       CONCAT(DATEPART(Yyyy, @V_Date), FORMAT(DATEPART(MONTH, @V_Date), '00'))
                   END work_period

            SET @V_Start_Date=DATEADD(DAY, 1, @V_Start_Date)
            SET @V_Week_Increment=IIF(DATEPART(WEEKDAY, @V_Start_Date) = @P_Week_Start_Day, @V_Week_Increment + 1, @V_Week_Increment)
        END

      INSERT INTO @tmp_dates
      SELECT DISTINCT
             pay_period
      FROM   @tmp_dates_sequence
      WHERE  pay_period IS NOT NULL

      RETURN
  END
GO

