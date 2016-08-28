SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Author:		dwayne
-- Create date: 2016-08-27
-- Description:	<Description, ,>
-- =============================================
CREATE FUNCTION [CapsPay].[fn_get_scale_rate_by_Schedule_Occupation_ID] (@p_idScheduleOccupation BIGINT,
                                                                  @p_work_date            DATE)
RETURNS DECIMAL(20, 6)
AS
  BEGIN
  -- select [CapsPay].[fn_get_scale_rate_by_idScheduleOccupation](12345, '2016-01-01')
  
      DECLARE @return_scale_rate DECIMAL(20, 6);
      DECLARE @v_start_date DATE;
      DECLARE @v_end_date DATE;
	  SET @return_scale_rate = CONVERT(DECIMAL(20, 6), 0);

      SET @v_start_date = (SELECT MAX(sr.effective_date)
                           FROM   [CapsPay].hg_scale_rate sr  WITH (NOLOCK)
                           WHERE  sr.Schedule_Occupation_Id = @p_idScheduleOccupation
                                  AND @p_work_date >= sr.effective_date
                                  AND sr.Is_Deleted = 0)
      SET @v_end_date=(SELECT  MIN(sr.effective_date)
                       FROM   [CapsPay].hg_scale_rate sr WITH (NOLOCK)
                       WHERE  sr.Schedule_Occupation_Id = @p_idScheduleOccupation
                              AND sr.effective_date > @p_work_date
                              AND sr.Is_Deleted = 0)

      SET @return_scale_rate=(SELECT MAX(
					(CASE WHEN benefit_hourly_scale_rate IS NULL OR benefit_hourly_scale_rate = 0 THEN ISNULL(hourly_scale_rate, 0) ELSE benefit_hourly_scale_rate END ) 
					)

                              FROM   [CapsPay].hg_scale_rate sr WITH (NOLOCK)
                              WHERE  sr.Schedule_Occupation_Id = @p_idScheduleOccupation
                                     AND sr.effective_date BETWEEN @v_start_date AND @v_end_date
                                     AND sr.Is_Deleted = 0)

      IF @v_end_date IS NULL
        SET @return_scale_rate=(SELECT MAX((CASE WHEN benefit_hourly_scale_rate IS NULL OR benefit_hourly_scale_rate = 0 THEN ISNULL(hourly_scale_rate, 0) ELSE benefit_hourly_scale_rate END ) )
                                FROM   [CapsPay].hg_scale_rate sr WITH (NOLOCK)
                                WHERE  sr.Schedule_Occupation_Id = @p_idScheduleOccupation
                                       AND sr.effective_date = @v_start_date
                                       AND sr.Is_Deleted = 0)


      RETURN ISNULL(@return_scale_rate, CONVERT(DECIMAL(20,6), 0.00));
  END 








GO
