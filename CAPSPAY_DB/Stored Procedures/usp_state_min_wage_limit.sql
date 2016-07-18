CREATE PROCEDURE Capspay.usp_state_min_wage_limit(@P_Timecard_Header_Id BIGINT,
                                                  @P_Grid_Start_Date    DATE,
                                                  @P_Message            VARCHAR(255) Output)
AS
  BEGIN
  SET NOCOUNT ON;
  SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
      SELECT DISTINCT
             'Rate is less than state minimum wage of '
             + CONVERT(VARCHAR,min_wage) AS msg
      INTO   #tmp_results
      FROM   (SELECT     loc.state,
                         tcg.work_start_date,
                         st_min_wage.min_wage,
                         iif(tcg.hourly_pay_rate > 0, tcg.hourly_pay_rate, iif(tcd.hourly_pay_rate > 0, tcd.hourly_pay_rate, tch.hourly_pay_rate)) AS Negotian_Rate
              FROM       Capspay.Tc_Timecard_Header tch
              INNER JOIN Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                        AND tcd.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_day_id = tcd.timecard_day_id
                                                          AND tcg.is_deleted = 0
              INNER JOIN Capspay.Su_Location loc ON loc.location_id = isnull(tcd.location_id, tch.location_id)
              INNER JOIN Capspay.Hg_State_Min_Wage st_min_wage ON st_min_wage.state_code = loc.state
              WHERE      tch.timecard_header_id = @P_Timecard_Header_Id
                         AND tch.is_deleted = 0
              UNION ALL
              SELECT     loc.state,
                         tcg.work_start_date,
                         st_min_wage.Min_wage,
                         iif(tcg.hourly_pay_rate > 0, tcg.hourly_pay_rate, tch.hourly_pay_rate) AS Negotian_Rate
              FROM       Capspay.Tc_Timecard_Header tch
              INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                          AND tcg.is_deleted = 0
              INNER JOIN Capspay.Su_Location loc ON loc.location_id = isnull(tcg.location_id, tch.location_id)
              INNER JOIN Capspay.Hg_State_Min_Wage st_min_wage ON st_min_wage.state_code = loc.state
              WHERE      tch.timecard_header_id = @P_Timecard_Header_Id
                         AND tcg.timecard_day_id IS NULL
                         AND tch.is_deleted = 0) AS a
      WHERE  isnull(min_wage, 0.000000) <> isnull(negotian_rate, 0.000000)

      SELECT TOP 1 @P_Message = msg
      FROM   #tmp_results
  END