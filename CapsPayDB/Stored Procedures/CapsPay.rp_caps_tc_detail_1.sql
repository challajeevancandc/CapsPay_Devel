SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[rp_caps_tc_detail_1] (@P_Timecard_Header_Id INT)
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      SELECT          tch.g_date AS tc_timecard_detail_g_Date,
                      tch.g_grid_index AS tc_timecard_detail_g_gridIndex,
                      tch.g_work_zone AS tc_timecard_detail_g_WorkLocation,
                      tch.g_waivemp1 AS tc_timecard_detail_g_waiveMP1,
                      tch.g_waivemp2 AS tc_timecard_detail_g_waiveMP2,
                      tch.g_work AS tc_timecard_detail_g_Work,
                      tch.g_idle AS tc_timecard_detail_g_Idle,
                      tch.g_holiday AS tc_timecard_detail_g_Holiday,
                      tch.g_travel AS tc_timecard_detail_g_Travel,
                      tch.g_ndb AS tc_timecard_detail_g_ndb,
                      IIF(tch.Is_Standard_Time = 1,
						REPLACE(CONVERT(VARCHAR(10),CONVERT(INT, tch.travel_to_leave) + CONVERT(DECIMAL(4,2),(CONVERT(DECIMAL(4,2), tch.travel_to_leave-CONVERT(INT, tch.travel_to_leave))*0.6))),'.',':'),
							CONVERT(VARCHAR(10),tch.travel_to_leave)) AS tc_timecard_detail_travel_to_leave,
					  IIF(tch.Is_Standard_Time = 1,
						REPLACE(CONVERT(VARCHAR(10),CONVERT(INT, tch.travel_to_arrive) + CONVERT(DECIMAL(4,2),(CONVERT(DECIMAL(4,2), tch.travel_to_arrive-CONVERT(INT, tch.travel_to_arrive))*0.6))),'.',':'),
							CONVERT(VARCHAR(10),tch.travel_to_arrive)) AS tc_timecard_detail_travel_to_arrive,
					   IIF(tch.Is_Standard_Time = 1,
						REPLACE(CONVERT(VARCHAR(10),CONVERT(INT, tch.travel_to_arrive) + CONVERT(DECIMAL(4,2),(CONVERT(DECIMAL(4,2), tch.travel_to_arrive-CONVERT(INT, tch.travel_to_arrive))*0.6))),'.',':'),
							CONVERT(VARCHAR(10),tch.travel_to_arrive)) AS tc_timecard_detail_sag_makeup_ward_to_in,
						 IIF(tch.Is_Standard_Time = 1,
						REPLACE(CONVERT(VARCHAR(10),CONVERT(INT, tch.sag_makeup_ward_to_out) + CONVERT(DECIMAL(4,2),(CONVERT(DECIMAL(4,2), tch.sag_makeup_ward_to_out-CONVERT(INT, tch.sag_makeup_ward_to_out))*0.6))),'.',':'),
							CONVERT(VARCHAR(10),tch.sag_makeup_ward_to_out)) AS tc_timecard_detail_sag_makeup_ward_to_out,
                     IIF(tch.Is_Standard_Time = 1,
						REPLACE(CONVERT(VARCHAR(10),CONVERT(INT, tch.g_time_in) + CONVERT(DECIMAL(4,2),(CONVERT(DECIMAL(4,2), tch.g_time_in-CONVERT(INT, tch.g_time_in))*0.6))),'.',':'),
							CONVERT(VARCHAR(10),tch.g_time_in)) AS tc_timecard_detail_g_In,
					  IIF(tch.Is_Standard_Time = 1,
						REPLACE(CONVERT(VARCHAR(10),CONVERT(INT, tch.g_time_m1_out) + CONVERT(DECIMAL(4,2),(CONVERT(DECIMAL(4,2), tch.g_time_m1_out-CONVERT(INT, tch.g_time_m1_out))*0.6))),'.',':'),
							CONVERT(VARCHAR(10),tch.g_time_m1_out)) AS tc_timecard_detail_g_m1_Out,
					  IIF(tch.Is_Standard_Time = 1,
						REPLACE(CONVERT(VARCHAR(10),CONVERT(INT, tch.g_time_m1_in) + CONVERT(DECIMAL(4,2),(CONVERT(DECIMAL(4,2), tch.g_time_m1_in-CONVERT(INT, tch.g_time_m1_in))*0.6))),'.',':'),
							CONVERT(VARCHAR(10),tch.g_time_m1_in)) AS tc_timecard_detail_g_m1_In,
					  IIF(tch.Is_Standard_Time = 1,
						REPLACE(CONVERT(VARCHAR(10),CONVERT(INT, tch.g_time_m2_out) + CONVERT(DECIMAL(4,2),(CONVERT(DECIMAL(4,2), tch.g_time_m2_out-CONVERT(INT, tch.g_time_m2_out))*0.6))),'.',':'),
							CONVERT(VARCHAR(10),tch.g_time_m2_out)) AS tc_timecard_detail_g_m2_Out,
                      IIF(tch.Is_Standard_Time = 1,
						REPLACE(CONVERT(VARCHAR(10),CONVERT(INT, tch.g_time_m2_in) + CONVERT(DECIMAL(4,2),(CONVERT(DECIMAL(4,2), tch.g_time_m2_in-CONVERT(INT, tch.g_time_m2_in))*0.6))),'.',':'),
							CONVERT(VARCHAR(10),tch.g_time_m2_in)) AS tc_timecard_detail_g_m2_In,
                      IIF(tch.Is_Standard_Time = 1,
						REPLACE(CONVERT(VARCHAR(10),CONVERT(INT, tch.g_time_out) + CONVERT(DECIMAL(4,2),(CONVERT(DECIMAL(4,2), tch.g_time_out-CONVERT(INT, tch.g_time_out))*0.6))),'.',':'),
							CONVERT(VARCHAR(10),tch.g_time_out)) AS tc_timecard_detail_g_Out,
                      tch.g_time_set_dismissal AS tc_timecard_detail_g_time_set_dismissal,
                      IIF(tch.Is_Standard_Time = 1,
						REPLACE(CONVERT(VARCHAR(10),CONVERT(INT, tch.sag_makeup_ward_from_in) + CONVERT(DECIMAL(4,2),(CONVERT(DECIMAL(4,2), tch.sag_makeup_ward_from_in-CONVERT(INT, tch.sag_makeup_ward_from_in))*0.6))),'.',':'),
							CONVERT(VARCHAR(10),tch.sag_makeup_ward_from_in)) AS tc_timecard_detail_sag_makeup_ward_from_in,                     
					   IIF(tch.Is_Standard_Time = 1,
						REPLACE(CONVERT(VARCHAR(10),CONVERT(INT, tch.sag_makeup_ward_from_out) + CONVERT(DECIMAL(4,2),(CONVERT(DECIMAL(4,2), tch.sag_makeup_ward_from_out-CONVERT(INT, tch.sag_makeup_ward_from_out))*0.6))),'.',':'),
							CONVERT(VARCHAR(10),tch.sag_makeup_ward_from_out)) AS tc_timecard_detail_sag_makeup_ward_from_out,
					    IIF(tch.Is_Standard_Time = 1,
						REPLACE(CONVERT(VARCHAR(10),CONVERT(INT, tch.travel_from_leave) + CONVERT(DECIMAL(4,2),(CONVERT(DECIMAL(4,2), tch.travel_from_leave-CONVERT(INT, tch.travel_from_leave))*0.6))),'.',':'),
							CONVERT(VARCHAR(10),tch.travel_from_leave)) AS tc_timecard_detail_travel_from_leave,
						IIF(tch.Is_Standard_Time = 1,
						REPLACE(CONVERT(VARCHAR(10),CONVERT(INT, tch.travel_from_arrive) + CONVERT(DECIMAL(4,2),(CONVERT(DECIMAL(4,2), tch.travel_from_arrive-CONVERT(INT, tch.travel_from_arrive))*0.6))),'.',':'),
							CONVERT(VARCHAR(10),tch.travel_from_arrive)) AS tc_timecard_detail_travel_from_arrive,
                      COALESCE(card_has_set_dismissal, '') AS card_has_set_dismissal,
                      w_status,
                      CASE
                        WHEN isnull(gross.g_gross, 0) = 0 THEN
                          iif(tc_days_in_gross.Timecard_Day_Id IS NOT NULL, 0, NULL)
                        ELSE
                          pay_rate
                      END AS pay_rate,
				  AICP_Code,
                      cost_code AS Cost_Code
      FROM            (SELECT     days.timecard_header_id,
	 tcd.timecard_day_id,
                                  g_grid_index,
                                  day_date AS g_date,
                                  IIF((tcd.pay_rate IS NULL OR tcd.pay_rate=0),tch.pay_rate,tcd.pay_rate) AS pay_rate,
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
						    COALESCE(tcd.TK1_Val, '') AS AICP_Code,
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
                                                                                   END) AS Cost_Code,
								  tch.Is_Standard_Time
                       FROM       Capspay.Tc_Timecard_Header tch
                       INNER JOIN Capspay.Tc_Timecard_Day tcd ON tch.timecard_header_id = tcd.timecard_header_id
                                                                 AND tcd.is_deleted = 0
                       RIGHT JOIN (SELECT tch.timecard_header_id,
                                          DATEADD(Day, grid_row - 1, start_of_week) AS Day_Date
                                   FROM   Capspay.Tc_Timecard_Header tch,
                                          Capspay.Tc_Timecard_Day_Row grid
                                   WHERE  tch.timecard_header_id = @P_Timecard_Header_Id
                                          AND tch.is_deleted = 0) days ON days.timecard_header_id = tcd.timecard_header_id
                                                                          AND day_date = g_date
                       WHERE      days.timecard_header_id = @P_Timecard_Header_Id
				   AND ISNULL(tch.timecard_type_id,'')<>5) tch
				   LEFT JOIN (SELECT DISTINCT Timecard_Day_Id FROM CapsPay.tc_timecard_gross tcg WHERE tcg.Timecard_Header_Id=@P_Timecard_Header_Id AND tcg.Is_Deleted=0) AS tc_days_in_gross
				   ON tch.Timecard_Day_Id=tc_days_in_gross.Timecard_Day_Id
      LEFT OUTER JOIN (SELECT DISTINCT
                              timecard_header_id AS timecard_header_id,
                              CASE
                                WHEN COALESCE(g_time_set_dismissal, 0) > 0 THEN
                                  1
                                ELSE
                                  0
                              END AS card_has_set_dismissal
                       FROM   Capspay.Tc_Timecard_Day
                       WHERE  timecard_header_id = @P_Timecard_Header_Id) tc_x ON tc_x.timecard_header_id = tch.timecard_header_id
      LEFT JOIN       (SELECT tcg.timecard_day_id,
                              SUM(isnull(tcg.g_gross, 0)) AS g_gross
                       FROM   CapsPay.vw_tc_timecard_gross tcg
                       WHERE  tcg.timecard_header_id = @P_Timecard_Header_Id
                              AND tcg.is_deleted = 0
                       GROUP  BY
                        tcg.timecard_day_id) gross ON tch.timecard_day_id = gross.timecard_day_id
      ORDER           BY
        g_date,
        g_grid_index;
  END

GO
