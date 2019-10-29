SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:			Jirire Petrossian 
-- Create date:  	10/29/2019
-- Description:		Returns timecard cycle time.
-- =============================================

CREATE FUNCTION [fmsplus].[get_cycletime](
    @from_date_time datetime, @to_date_time datetime
)
RETURNS varchar(50)
AS
BEGIN

DECLARE @start_date DATETIME
DECLARE @end_date DATETIME
DECLARE @weekend_count INT
DECLARE @hh INT
DECLARE @mm INT
DECLARE @from_date DATETIME
DECLARE @to_date DATETIME
SELECT @from_date = CAST(@from_date_time as date)
SELECT @to_date = CAST(@to_date_time as date)

   select @start_date =
        CASE
            WHEN (DATENAME(WEEKDAY, @from_date)='Friday' AND DATEPART (HOUR, @from_date) > 18)
                THEN DATEADD(HOUR, 77, @from_date_time)
            WHEN DATENAME(WEEKDAY, @from_date)='Saturday'
                THEN DATEADD(HOUR, 53, @from_date_time)
            WHEN DATENAME(WEEKDAY, @from_date)='Sunday'
                THEN DATEADD(HOUR, 29, @from_date_time)
            WHEN (DATENAME(WEEKDAY, @from_date)='Monday' AND DATEPART(HOUR, @from_date_time) <= 4 AND (DATEPART (MINUTE, @from_date_time) between 0 and 59))
                THEN DATEADD(HOUR, 5, @from_date)
              ELSE @from_date_time END

   select @end_date =
        CASE
            WHEN (DATENAME(WEEKDAY, @to_date)='Friday' AND DATEPART (HOUR, @from_date) > 18)
                THEN DATEADD(HOUR, 77, @to_date_time)
            WHEN DATENAME(WEEKDAY, @to_date)='Saturday'
                THEN DATEADD(HOUR, 53, @to_date_time)
            WHEN DATENAME(WEEKDAY, @to_date)='Sunday'
                THEN DATEADD(HOUR, 29, @to_date_time)
                    WHEN (DATENAME(WEEKDAY, @to_date)='Monday' AND DATEPART(HOUR, @to_date_time) <= 4 AND (DATEPART (MINUTE, @to_date_time) between 0 and 59))
                THEN DATEADD(HOUR, 5, @to_date)
              ELSE @to_date_time END

SELECT @weekend_count = DateDiff(ww, @start_date, @end_date)

SELECT @hh = (DATEDIFF ( mi , @start_date , @end_date )/ 60) - (59 * @weekend_count)
SELECT @mm = DATEDIFF ( mi ,  @start_date , @end_date )% 60

    RETURN cast(@hh as varchar(10)) + '.' + cast(@mm as varchar(10));
END;

GO
