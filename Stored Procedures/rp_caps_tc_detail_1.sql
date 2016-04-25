DROP PROCEDURE [CapsPay].[rp_caps_tc_detail_1]

Go

CREATE PROCEDURE [CapsPay].[rp_caps_tc_detail_1] (@Detail_Header_Key INT)
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      SELECT          tc_timecard_detail. g_date AS tc_timecard_detail_g_Date,
                      tc_timecard_detail. g_grid_index AS tc_timecard_detail_g_gridIndex,
                      tc_timecard_detail. g_work_zone AS tc_timecard_detail_g_WorkLocation,
                      tc_timecard_detail. g_waivemp1 AS tc_timecard_detail_g_waiveMP1,
                      tc_timecard_detail. g_waivemp2 AS tc_timecard_detail_g_waiveMP2,
                      tc_timecard_detail. g_work AS tc_timecard_detail_g_Work,
                      tc_timecard_detail. g_idle AS tc_timecard_detail_g_Idle,
                      tc_timecard_detail. g_holiday AS tc_timecard_detail_g_Holiday,
                      tc_timecard_detail. g_travel AS tc_timecard_detail_g_Travel,
                      tc_timecard_detail. g_ndb AS tc_timecard_detail_g_ndb,
                      tc_timecard_detail.travel_to_leave AS tc_timecard_detail_travel_to_leave,
                      tc_timecard_detail.travel_to_arrive AS tc_timecard_detail_travel_to_arrive,
                      tc_timecard_detail.sag_makeup_ward_to_in AS tc_timecard_detail_sag_makeup_ward_to_in,
                      tc_timecard_detail.sag_makeup_ward_to_out AS tc_timecard_detail_sag_makeup_ward_to_out,
                      tc_timecard_detail. g_time_in AS tc_timecard_detail_g_In,
                      tc_timecard_detail. g_time_m1_out AS tc_timecard_detail_g_m1_Out,
                      tc_timecard_detail. g_time_m1_in AS tc_timecard_detail_g_m1_In,
                      tc_timecard_detail. g_time_m2_out AS tc_timecard_detail_g_m2_Out,
                      tc_timecard_detail. g_time_m2_in AS tc_timecard_detail_g_m2_In,
                      tc_timecard_detail. g_time_out AS tc_timecard_detail_g_Out,
                      tc_timecard_detail. g_time_set_dismissal AS tc_timecard_detail_g_time_set_dismissal,
                      tc_timecard_detail.sag_makeup_ward_from_in AS tc_timecard_detail_sag_makeup_ward_from_in,
                      tc_timecard_detail.sag_makeup_ward_from_out AS tc_timecard_detail_sag_makeup_ward_from_out,
                      tc_timecard_detail.travel_from_leave AS tc_timecard_detail_travel_from_leave,
                      tc_timecard_detail.travel_from_arrive AS tc_timecard_detail_travel_from_arrive,
                      COALESCE(card_has_set_dismissal, '') AS card_has_set_dismissal,
                      w_status,
                      CASE
                        WHEN isnull(gross.g_gross, 0) = 0 THEN
                          iif(tc_timecard_detail.timecard_day_id IS NOT NULL, 0, NULL)
                        ELSE
                          pay_rate
                      END AS pay_rate,
                      cost_code AS Cost_Code
      FROM            (SELECT     days.timecard_header_id,
                                  tcd.timecard_day_id,
                                  g_grid_index,
                                  day_date AS g_date,
                                  tcd.pay_rate,
                                  tcd.g_is_waive_mp1 AS g_waivemp1,
                                  tcd.g_is_waive_mp2 AS g_waivemp2,
                                  tcd.g_is_work AS g_work,
                                  tcd.work_status AS w_status,
                                  tcd.g_is_idle AS g_idle,
                                  tcd.g_is_holiday AS g_holiday,
                                  tcd.g_is_travel AS g_travel,
                                  isnull(tcd.g_is_ndb, 0) AS g_ndb,
                                  tcd.g_work_zone,
                                  tcd.travel_to_leave,
                                  tcd.travel_to_arrive,
                                  tcd.sag_makeup_ward_to_in,
                                  tcd.sag_makeup_ward_to_out,
                                  tcd.g_time_in,
                                  tcd.g_time_m1_out,
                                  tcd.g_time_m1_in,
                                  tcd.g_time_m2_out,
                                  tcd.g_time_m2_in,
                                  tcd.g_time_out,
                                  tcd.g_time_set_dismissal,
                                  tcd.sag_makeup_ward_from_in,
                                  tcd.sag_makeup_ward_from_out,
                                  tcd.travel_from_leave,
                                  tcd.travel_from_arrive,
                                  concat(COALESCE(tcd.tk1_val, ''), CASE
                                                                     WHEN (COALESCE(tcd.tk2_val, '') = '') THEN
                                                                       ''
                                                                     ELSE
                                                                       concat('.', COALESCE(tcd.tk2_val, ''))
                                                                   END, CASE
                                                                          WHEN (COALESCE(tcd.tk3_val, '') = '') THEN
                                                                            ''
                                                                          ELSE
                                                                            concat('.', COALESCE(tcd.tk3_val, ''))
                                                                        END, CASE
                                                                               WHEN (COALESCE(tcd.tk4_val, '') = '') THEN
                                                                                 ''
                                                                               ELSE
                                                                                 concat('.', COALESCE(tcd.tk4_val, ''))
                                                                             END, CASE
                                                                                    WHEN (COALESCE(tcd.tk5_val, '') = '') THEN
                                                                                      ''
                                                                                    ELSE
                                                                                      concat('.', COALESCE(tcd.tk5_val, ''))
                                                                                  END) AS Cost_Code
                       FROM       CapsPay.Tc_Timecard_Header tch
                       INNER JOIN CapsPay.Tc_Timecard_Day tcd ON tch.timecard_header_id = tcd.timecard_header_id
                                                        AND tcd.is_deleted = 0
                       RIGHT JOIN (SELECT tch.timecard_header_id,
                                          DATEADD(Day, grid_row - 1, Start_Of_Week) AS Day_Date
                                   FROM   CapsPay.Tc_Timecard_Header tch,
                                          CapsPay.Tc_Timecard_Day_Row grid
                                   WHERE  tch.timecard_header_id = @Detail_Header_Key
                                          AND tch.is_deleted = 0) days ON days.timecard_header_id = tcd.timecard_header_id
                                                                       AND day_date = g_date
                       WHERE      days.timecard_header_id = @Detail_Header_Key) tc_timecard_detail
      LEFT OUTER JOIN (SELECT DISTINCT timecard_header_id AS timecard_header_id,
                              CASE
                                WHEN COALESCE(g_time_set_dismissal, 0) > 0 THEN
                                  1
                                ELSE
                                  0
                              END AS card_has_set_dismissal
                       FROM   CapsPay.Tc_Timecard_Day
                       WHERE  timecard_header_id = @Detail_Header_Key) tc_x ON tc_x.timecard_header_id = tc_timecard_detail.timecard_header_id
      LEFT JOIN       (SELECT tcg.timecard_day_id,
                              SUM(isnull(tcg.g_gross, 0)) AS g_gross
                       FROM   CapsPay.Tc_Timecard_Gross tcg
                       WHERE  tcg.timecard_header_id = @Detail_Header_Key
                              AND tcg.is_deleted = 0
                       GROUP  BY
                        tcg.timecard_day_id) gross ON tc_timecard_detail.timecard_day_id = gross.timecard_day_id
      ORDER           BY
        g_date,
        g_grid_index;
  END

Go 
