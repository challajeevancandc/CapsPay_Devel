SET QUOTED_IDENTIFIER ON

GO

SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[rp_caps_tc_detail_alloc] @P_Timecard_Header_Id BIGINT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;
  ;with tcalloc
  AS(
      SELECT timecard_header_id AS idtimecard_header,
             CONVERT(DATE, g_date) AS g_date,
             g_mult AS g_mult,
             g_work_zone AS g_work_zone,
             occ_desc AS occ_desc,
             g_grid_index AS g_grid_index,
             g_fixed_hdr AS g_fixed_hdr,
             mp1units AS mp1units,
             mp2units AS mp2units,
             g_mp_units_str AS g_mp_units_str,
             CASE
               WHEN colnumber = 100 THEN
                 ISNULL(g_fixed_hdr, 'ST')
             END AS col_hdr100,
             CASE
               WHEN colnumber = 150 THEN
                 ISNULL(g_fixed_hdr, '1.5G')
             END AS col_hdr150,
             CASE
               WHEN colnumber = 151 THEN
                 ISNULL(g_fixed_hdr, '1.5X')
             END AS col_hdr151,
             CASE
               WHEN colnumber = 200 THEN
                 ISNULL(g_fixed_hdr, '2X')
             END AS col_hdr200,
             CASE
               WHEN colnumber = 1 THEN
                 (g_mult_hdr)
             END AS col_hdr1,
             CASE
               WHEN colnumber = 2 THEN
                 (g_mult_hdr)
             END AS col_hdr2,
             CASE
               WHEN colnumber = 3 THEN
                 (g_mult_hdr)
             END AS col_hdr3,
             CASE
               WHEN colnumber = 900 THEN
                 ISNULL(g_fixed_hdr, 'MPs')
             END AS col_hdrMP,
             CASE
               WHEN colnumber = 901 THEN
                 ISNULL(g_fixed_hdr, 'TURN-AROUND')
             END AS col_hdrRV,
             CASE
               WHEN colnumber = 902 THEN
                 ISNULL(g_fixed_hdr, 'Stunt Adjust.')
             END AS col_hdrTR,
             CASE
               WHEN colnumber = 903 THEN
                 ISNULL(g_fixed_hdr, 'OTHER')
             END AS col_hdrNP,
             ISNULL(CASE
                      WHEN colnumber = 100 THEN
                        (g_mult_units)
                    END, 0) AS col100_units,
             ISNULL(CASE
                      WHEN colnumber = 150 THEN
                        (g_mult_units)
                    END, 0) AS col150_units,
             ISNULL(CASE
                      WHEN colnumber = 151 THEN
                        (g_mult_units)
                    END, 0) AS col151_units,
             ISNULL(CASE
                      WHEN colnumber = 200 THEN
                        (g_mult_units)
                    END, 0) AS col200_units,
             ISNULL(CASE
                      WHEN colnumber = 1 THEN
                        (g_mult_units)
                    END, 0) AS col1_units,
             ISNULL(CASE
                      WHEN colnumber = 2 THEN
                        (g_mult_units)
                    END, 0) AS col2_units,
             ISNULL(CASE
                      WHEN colnumber = 3 THEN
                        (g_mult_units)
                    END, 0) AS col3_units,
             CASE
               WHEN colnumber = 900 THEN
                 (g_mp_units_str)
             END AS colMP_units,
             ISNULL(CASE
                      WHEN colnumber = 901 THEN
                        (g_mult_units)
                    END, 0) AS colRV_units,
             ISNULL(CASE
                      WHEN colnumber = 902 THEN
                        (g_mult_units)
                    END, 0) AS colTR_units,
             ISNULL(CASE
                      WHEN colnumber = 903 THEN
                        (g_mult_units)
                    END, 0) AS colNP_units,
             ISNULL(CASE
                      WHEN colnumber = 100 THEN
                        (g_gross)
                    END, 0) AS col100_gross,
             ISNULL(CASE
                      WHEN colnumber = 150 THEN
                        (g_gross)
                    END, 0) AS col150_gross,
             ISNULL(CASE
                      WHEN colnumber = 151 THEN
                        (g_gross)
                    END, 0) AS col151_gross,
             ISNULL(CASE
                      WHEN colnumber = 200 THEN
                        (g_gross)
                    END, 0) AS col200_gross,
             ISNULL(CASE
                      WHEN colnumber = 1 THEN
                        (g_gross)
                    END, 0) AS col1_gross,
             ISNULL(CASE
                      WHEN colnumber = 2 THEN
                        (g_gross)
                    END, 0) AS col2_gross,
             ISNULL(CASE
                      WHEN colnumber = 3 THEN
                        (g_gross)
                    END, 0) AS col3_gross,
             ISNULL(CASE
                      WHEN colnumber = 900 THEN
                        (g_gross)
                    END, 0) AS colMP_gross,
             ISNULL(CASE
                      WHEN colnumber = 901 THEN
                        (g_gross)
                    END, 0) AS colRV_gross,
             ISNULL(CASE
                      WHEN colnumber = 902 THEN
                        (g_gross)
                    END, 0) AS colTR_gross,
             ISNULL(CASE
                      WHEN colnumber = 903 THEN
                        (g_gross)
                    END, 0) AS colNP_gross,
             ISNULL((CASE
                       WHEN colnumber = 902 THEN
                         (g_fixed_hdr)
                     END), 'Stunt Adjust.') AS col_hdrSA,
             ISNULL(sag_stunt_adj, 0) AS colSag_stunt_adj,
             ISNULL(g_gross, 0) AS g_gross,
             CASE
               WHEN ISNULL(actual_unpaid_travel_hours, 0) > 0 THEN
                 'unpaid'
               ELSE
                 ''
             END AS colTR_unpaid_label,
             tcdtk1_val AS tcdtk1_val,
             tcdtk2_val AS tcdtk2_val,
             tcdtk3_val AS tcdtk3_val,
             tcdtk4_val AS tcdtk4_val,
             tcdtk5_val AS tcdtk5_val,
             tcdtk6_val AS tcdtk6_val,
             tcdtk7_val AS tcdtk7_val,
             tcdtk8_val AS tcdtk8_val,
             tcdtk9_val AS tcdtk9_val,
             tcdtk10_val AS tcdtk10_val,
             split_type AS split_type,
             calc_by AS calc_by,
             tk1_val AS tk1_val,
             tk2_val AS tk2_val,
             tk3_val AS tk3_val,
             tk4_val AS tk4_val,
             tk5_val AS tk5_val,
             tk6_val AS tk6_val,
             tk7_val AS tk7_val,
             tk8_val AS tk8_val,
             tk9_val AS tk9_val,
             tk10_val AS tk10_val,
             tk1_name AS tk1_name,
             tk2_name AS tk2_name,
             tk3_name AS tk3_name,
             tk4_name AS tk4_name,
             tk5_name AS tk5_name,
             tk6_name AS tk6_name,
             tk7_name AS tk7_name,
             tk8_name AS tk8_name,
             tk9_name AS tk9_name,
             tk10_name AS tk10_name,
             pay_rate AS pay_rate,
             g_is_waive_mp1 AS tc_timecard_detail_g_waiveMP1,
             g_is_waive_mp2 AS tc_timecard_detail_g_waiveMP2,
             g_is_work AS tc_timecard_detail_g_Work,
             w_status AS w_status,
             g_is_idle AS tc_timecard_detail_g_Idle,
             g_is_holiday AS tc_timecard_detail_g_Holiday,
             g_is_travel AS tc_timecard_detail_g_Travel,
             g_is_ndb AS tc_timecard_detail_g_ndb,
             travel_to_leave AS tc_timecard_detail_travel_to_leave,
             travel_to_arrive AS tc_timecard_detail_travel_to_arrive,
             sag_makeup_ward_to_in AS tc_timecard_detail_sag_makeup_ward_to_in,
             sag_makeup_ward_to_out AS tc_timecard_detail_sag_makeup_ward_to_out,
             g_time_in AS tc_timecard_detail_g_In,
             g_time_out AS tc_timecard_detail_g_Out,
             g_time_m1_out AS tc_timecard_detail_g_m1_Out,
             g_time_m1_in AS tc_timecard_detail_g_m1_In,
             g_time_out AS tc_timecard_detail_g_m2_Out,
             g_time_m2_in AS tc_timecard_detail_g_m2_In,
             g_time_set_dismissal AS g_time_set_dismissal,
             sag_makeup_ward_from_in AS tc_timecard_detail_sag_makeup_ward_from_in,
             sag_makeup_ward_from_out AS tc_timecard_detail_sag_makeup_ward_from_out,
             travel_from_leave AS tc_timecard_detail_travel_from_leave,
             travel_from_arrive AS tc_timecard_detail_travel_from_arrive,
             CASE
               WHEN ISNULL(g_gross, 0) = 0 THEN
                 NULL
               ELSE
                 cost_code
             END AS Cost_Code,
             card_has_set_dismissal AS card_has_set_dismissal,
             sort_order AS sort_order
      FROM   (SELECT tcg.timecard_header_id,
                     tcg.g_date,
                     g_work_zone,
                     occ_desc,
                     tcg.g_grid_index,
                     tcg.g_fixed_hdr,
                     tcg.g_mult,
                     actual_unpaid_travel_hours,
                     CASE
                       WHEN colnumber = 900 THEN
                         CONCAT(CONVERT(VARCHAR(10), tcg.mp1units), ' / ', CONVERT(VARCHAR(10), tcg.mp2units))
                       ELSE
                         ''
                     END AS g_mp_units_str,
                     tcg.mp1units,
                     tcg.mp2units,
                     tcg.g_hours AS g_mult_units,
                     tcg.g_gross AS g_gross,
                     tcg.g_mult_hdr,
                     colnumber AS ocol,
                     sag_stunt_adj,
                     CASE
                       WHEN colnumber > 4
                            AND colnumber < 100 THEN
                         903
                       ELSE
                         colnumber
                     END AS colNumber,
                     tcdtk1_val,
                     tcdtk2_val,
                     tcdtk3_val,
                     tcdtk4_val,
                     tcdtk5_val,
                     tcdtk6_val,
                     tcdtk7_val,
                     tcdtk8_val,
                     tcdtk9_val,
                     tcdtk10_val,
                     split_type,
                     calc_by,
                     tk1_val,
                     tk2_val,
                     tk3_val,
                     tk4_val,
                     tk5_val,
                     tk6_val,
                     tk7_val,
                     tk8_val,
                     tk9_val,
                     tk10_val,
                     tk1_name,
                     tk2_name,
                     tk3_name,
                     tk4_name,
                     tk5_name,
                     tk6_name,
                     tk7_name,
                     tk8_name,
                     tk9_name,
                     tk10_name,
                     pay_rate,
                     g_is_waive_mp1,
                     g_is_waive_mp2,
                     g_is_work,
                     w_status,
                     g_is_idle,
                     g_is_holiday,
                     g_is_travel,
                     g_is_ndb,
                     travel_to_leave,
                     travel_to_arrive,
                     sag_makeup_ward_to_in,
                     sag_makeup_ward_to_out,
                     g_time_in,
                     g_time_m1_out,
                     g_time_m1_in,
                     g_time_m2_in,
                     g_time_out,
                     g_time_set_dismissal,
                     sag_makeup_ward_from_in,
                     sag_makeup_ward_from_out,
                     travel_from_leave,
                     travel_from_arrive,
                     cost_code,
                     card_has_set_dismissal,
                     CASE
                       WHEN g_fixed_hdr = 'ST' THEN
                         1
                       WHEN g_fixed_hdr = '1.5G' THEN
                         2
                       WHEN g_fixed_hdr = '1.5X' THEN
                         3
                       WHEN g_fixed_hdr = '2X' THEN
                         4
                       WHEN g_mult_hdr = '2.5X' THEN
                         5
                       WHEN g_mult_hdr = '3X' THEN
                         6
                       WHEN g_mult_hdr = '4X' THEN
                         7
                       WHEN g_mult_hdr = '5X' THEN
                         8
                       WHEN g_mult_hdr = '6X' THEN
                         9
                       WHEN g_fixed_hdr = 'MPs' THEN
                         10
                       WHEN g_fixed_hdr = 'TURN-AROUND' THEN
                         11
                       WHEN g_fixed_hdr = 'TRAVEL' THEN
                         12
                       ELSE
                         13
                     END AS sort_order
              FROM   (SELECT     tcd.g_grid_index,
                                 FORMAT(grid.grid_date, 'ddd') AS WeekDayName,
                                 grid.grid_date AS g_date,
                                 g_work_zone,
                                 CASE
                                   WHEN tcd.occupation_id = tch.occupation_id THEN
                                     ''
                                   ELSE
                                     ISNULL(sched_occ.description, '')
                                 END AS occ_desc,
                                 ISNULL(actual_unpaid_travel_hours, 0) actual_unpaid_travel_hours,
                                 tcd.tk1_val tcdtk1_val,
                                 tcd.tk2_val tcdtk2_val,
                                 tcd.tk3_val tcdtk3_val,
                                 tcd.tk4_val tcdtk4_val,
                                 tcd.tk5_val tcdtk5_val,
                                 tcd.tk6_val tcdtk6_val,
                                 tcd.tk7_val tcdtk7_val,
                                 tcd.tk8_val tcdtk8_val,
                                 tcd.tk9_val tcdtk9_val,
                                 tcd.tk10_val tcdtk10_val,
                                 tcg.g_calc_pay_rate,
                                 tcd.g_time_ndb_in,
                                 tcd.g_time_ndb_out,
                                 --tcd.g_time_m1_out,
                                 --tcd.g_time_m1_in,
                                 --tcd.g_time_m2_out,
                                 --tcd.g_time_m2_in,
                                 tcg.g_mult,
                                 COALESCE(tca.split_hours, tcg.g_hours, 0) AS g_hours,
                                 CONVERT(FLOAT, IIF((pay_type_code IN('MP', 'MA', 'MBUY')
                                                     AND tcg.g_mp1units = 1), tca.split_hours, 0)) AS MP1Units,
                                 CONVERT(FLOAT, IIF((pay_type_code IN('MP', 'MA', 'MBUY')
                                                     AND tcg.g_mp2units = 1), tca.split_hours, 0)) AS MP2Units,
                                 --(ISNULL(g_mp1units, 0) + ISNULL(g_mp2units, 0)) AS MPUnits,
                                 ISNULL(tca.tk1_val, tcg.tk1_val) AS tk1_val,
                                 ISNULL(tca.tk2_val, tcg.tk2_val) AS tk2_val,
                                 ISNULL(tca.tk3_val, tcg.tk3_val) AS tk3_val,
                                 ISNULL(tca.tk4_val, tcg.tk4_val) AS tk4_val,
                                 ISNULL(tca.tk5_val, tcg.tk5_val) AS tk5_val,
                                 ISNULL(tca.tk6_val, tcg.tk6_val) AS tk6_val,
                                 ISNULL(tca.tk7_val, tcg.tk7_val) AS tk7_val,
                                 ISNULL(tca.tk8_val, tcg.tk8_val) AS tk8_val,
                                 ISNULL(tca.tk9_val, tcg.tk9_val) AS tk9_val,
                                 ISNULL(tca.tk10_val, tcg.tk10_val) AS tk10_val,
                                 IIF(tk_set.is_tk1_allow = 1, tk_set.tk1_name, NULL) AS tk1_name,
                                 IIF(tk_set.is_tk2_allow = 1, tk_set.tk2_name, NULL) AS tk2_name,
                                 IIF(tk_set.is_tk3_allow = 1, tk_set.tk3_name, NULL) AS tk3_name,
                                 IIF(tk_set.is_tk4_allow = 1, tk_set.tk4_name, NULL) AS tk4_name,
                                 IIF(tk_set.is_tk5_allow = 1, tk_set.tk5_name, NULL) AS tk5_name,
                                 IIF(tk_set.is_tk6_allow = 1, tk_set.tk6_name, NULL) AS tk6_name,
                                 IIF(tk_set.is_tk7_allow = 1, tk_set.tk7_name, NULL) AS tk7_name,
                                 IIF(tk_set.is_tk8_allow = 1, tk_set.tk8_name, NULL) AS tk8_name,
                                 IIF(tk_set.is_tk9_allow = 1, tk_set.tk9_name, NULL) AS tk9_name,
                                 IIF(tk_set.is_tk10_allow = 1, tk_set.tk10_name, NULL) AS tk10_name,
                                 tca.split_type,
                                 tca.calc_by,
                                 CASE
                                   WHEN pay_type_code IN('MP', 'MA', 'MBUY') THEN
                                     'MPs'
                                   WHEN pay_type_code = 'RESTV' THEN
                                     'TURN-AROUND'
                                   WHEN pay_type_code IN ('TRVD', 'TRVT') THEN
                                     'TRAVEL'
                                   WHEN pay_type_code IN ('LD', 'NP') THEN
                                     'OTHER'
                                   WHEN (tcg.g_mult = 100
                                         AND pay_type_code = 'OREG'
                                         AND contract_name IN ('817 AICP COMMERCIAL', '817 PSA COMMERCIAL TEAMSTERS', '817 LOW COMMERCIAL TEAMSTERS')) THEN
                                     'Other'
                                   WHEN tcg.g_mult = 100 THEN
                                     'ST'
                                   WHEN (tcg.g_mult = 150
                                         AND pay_type_code IN ('REG', 'REG+', 'HOL')) THEN
                                     '1.5G'
                                   WHEN (tcg.g_mult = 150
                                         AND pay_type_code = 'OREG') THEN
                                     '1.5X'
                                   WHEN tcg.g_mult = 200 THEN
                                     '2X'
                                   ELSE
                                     ''
                                 END AS g_fixed_hdr,
                                 CAST((CASE
                                         WHEN pay_type_code IN('MP', 'MA', 'MBUY', 'RESTV',
                                                               'TRVT', 'NP', 'LD') THEN
                                           ''
                                         WHEN (tcg.g_mult <= 200) THEN
                                           ''
                                         WHEN tcg.g_mult = 250 THEN
                                           '2.5X'
                                         WHEN tcg.g_mult = 300 THEN
                                           '3X'
                                         WHEN tcg.g_mult = 400 THEN
                                           '4X'
                                         WHEN tcg.g_mult = 500 THEN
                                           '5X'
                                         WHEN tcg.g_mult = 600 THEN
                                           '6X'
                                         ELSE
                                           CONCAT(RTRIM(CAST(CAST(tcg.g_mult / 100.0 AS DECIMAL(5, 2)) AS CHAR(6))), 'X')
                                       END) AS CHAR(6)) AS g_mult_hdr,
                                 CASE
                                   WHEN pay_type_code IN('MP', 'MA', 'MBUY') THEN
                                     900
                                   WHEN pay_type_code = 'RESTV' THEN
                                     901
                                   WHEN pay_type_code IN ('TRVD', 'TRVT') THEN
                                     902
                                   WHEN pay_type_code IN ('LD', 'NP') THEN
                                     903
                                   WHEN (tcg.g_mult = 100
                                         AND pay_type_code = 'OREG'
                                         AND contract_name IN ('817 AICP COMMERCIAL', '817 PSA COMMERCIAL TEAMSTERS', '817 LOW COMMERCIAL TEAMSTERS')) THEN
                                     903
                                   WHEN tcg.g_mult = 100 THEN
                                     100
                                   WHEN (tcg.g_mult = 150
                                         AND pay_type_code != 'OREG') THEN
                                     150
                                   WHEN (tcg.g_mult = 150
                                         AND pay_type_code = 'OREG') THEN
                                     151
                                   WHEN tcg.g_mult = 200 THEN
                                     200
                                   WHEN tcg.g_mult > 200 THEN
                                     (SELECT COUNT(DISTINCT tcg2.g_mult)
                                      FROM   Tc_Timecard_Gross tcg2
                                      WHERE  tcg2.timecard_header_id = tch.timecard_header_id
                                             AND tcg2.is_deleted = 0
                                             AND tcg2.g_mult <= tcg.g_mult
                                             AND tcg2.g_mult > 200)
                                   ELSE
                                     903
                                 END AS colNumber,
                                 COALESCE(tca.split_gross, tcg.g_gross, 0) AS g_gross,
                                 tcd.g_stunt_adjustment AS sag_stunt_adj,
                                 grid.timecard_header_id,
                                 tcd.pay_rate,
                                 tcd.g_is_waive_mp1,
                                 tcd.g_is_waive_mp2,
                                 tcd.g_is_work,
                                 tcd.work_status AS w_status,
                                 tcd.g_is_idle,
                                 tcd.g_is_holiday,
                                 tcd.g_is_travel,
                                 ISNULL(tcd.g_is_ndb, 0) AS g_is_ndb,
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
                                 CONCAT(COALESCE(tcd.tk1_val, ''), CASE
                                                                     WHEN (COALESCE(tcd.tk2_val, '') = '') THEN
                                                                       ''
                                                                     ELSE
                                                                       CONCAT('.', COALESCE(tcd.tk2_val, ''))
                                                                   END, CASE
                                                                          WHEN (COALESCE(tcd.tk3_val, '') = '') THEN
                                                                            ''
                                                                          ELSE
                                                                            CONCAT('.', COALESCE(tcd.tk3_val, ''))
                                                                        END, CASE
                                                                               WHEN (COALESCE(tcd.tk4_val, '') = '') THEN
                                                                                 ''
                                                                               ELSE
                                                                                 CONCAT('.', COALESCE(tcd.tk4_val, ''))
                                                                             END, CASE
                                                                                    WHEN (COALESCE(tcd.tk5_val, '') = '') THEN
                                                                                      ''
                                                                                    ELSE
                                                                                      CONCAT('.', COALESCE(tcd.tk5_val, ''))
                                                                                  END) AS Cost_Code,
                                 CASE
                                   WHEN COALESCE(g_time_set_dismissal, 0) > 0 THEN
                                     1
                                   ELSE
                                     0
                                 END AS card_has_set_dismissal
                      FROM       CapsPay.vw_tc_timecard_gross AS tcg
                      LEFT JOIN  CapsPay.vw_tc_timecard_gross_Alloc AS tca ON tcg.timecard_gross_id = tca.timecard_gross_id
                                                                           AND (tcg.is_split IS NULL
                                                                                 OR tcg.is_split = 1)
                                                                           AND tca.is_deleted = 0
                      INNER JOIN Capspay.Tc_Timecard_Header AS tch ON tch.timecard_header_id = tcg.timecard_header_id
                                                                      AND tch.is_deleted = 0
                                                                      AND tch.timecard_header_id = @P_Timecard_Header_Id
                      INNER JOIN Capspay.Tc_Timecard_Day AS tcd ON tcd.timecard_day_id = tcg.timecard_day_id
                                                                   AND tcd.is_deleted = 0
                      INNER JOIN Capspay.Hg_Contract cont ON cont.contract_id = tch.contract_id
                                                             AND cont.is_deleted = 0
                      LEFT JOIN  Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = tcd.schedule_occupation_id
                                                                             AND sched_occ.is_deleted = 0
                      RIGHT JOIN(SELECT tch.timecard_header_id,
                                        DATEADD(Dd, grid_row - 1, tch.start_of_week) AS grid_date
                                 FROM   Capspay.Tc_Timecard_Header AS tch,
                                        Capspay.Tc_Timecard_Day_Row
                                 WHERE  tch.timecard_header_id = @P_Timecard_Header_Id
                                        AND tch.is_deleted = 0) AS grid ON grid.timecard_header_id = tcg.timecard_header_id
                                                                           AND grid.grid_date = tcd.g_date
                      INNER JOIN Capspay.Pa_Batch AS pb ON tch.batch_id = pb.batch_id
                                                           AND pb.is_deleted = 0
                      INNER JOIN Capspay.Cl_Project AS proj ON pb.project_id = proj.project_id
                                                               AND proj.is_deleted = 0
                      LEFT JOIN  Capspay.Su_Tracking_Key_Set AS tk_set ON tk_set.tracking_key_set_id = proj.tracking_key_set_id
                                                                          AND tk_set.is_deleted = 0
                      WHERE      tcg.is_deleted = 0
                                 AND tcg.timecard_header_id = @P_Timecard_Header_Id) tcg) tcgSum)

	  Select idtimecard_header,
				g_date,
				g_mult,
				g_work_zone,
				occ_desc,
				g_grid_index,
				g_fixed_hdr,
				mp1units,
				mp2units,
				g_mp_units_str,
				col_hdr100,
				col_hdr150,
				col_hdr151,
				col_hdr200,
				col_hdr1,
				col_hdr2,
				col_hdr3,
				col_hdrMP,
				col_hdrRV,
				col_hdrTR,
				col_hdrNP,

				SUM(col100_units) as col100_units,
				SUM(col150_units) as col150_units,
				SUM(col151_units) as col151_units,
				SUM(col200_units) as col200_units,
				SUM(col1_units) as col1_units,
				SUM(col2_units) as col2_units,
				SUM(col3_units) as col3_units,
				colMP_units,
				SUM(colRV_units) as colRV_units,
				SUM(colTR_units) as colTR_units,
				SUM(colNP_units) as colNP_units,
				SUM(col100_gross) as col100_gross,
				SUM(col150_gross) as col150_gross,
				SUM(col151_gross) as col151_gross,
				SUM(col200_gross) as col200_gross,
				SUM(col1_gross) as col1_gross,
				SUM(col2_gross) as col2_gross,
				SUM(col3_gross) as col3_gross,
				SUM(colMP_gross) as colMP_gross,
				SUM(colRV_gross) as colRV_gross,
				SUM(colTR_gross) as colTR_gross,
				SUM(colNP_gross) as colNP_gross,
				col_hdrSA,
				SUM(colSag_stunt_adj) as colSag_stunt_adj,
				SUM(g_gross) as g_gross,
				colTR_unpaid_label,
				tcdtk1_val,
				tcdtk2_val,
				tcdtk3_val,
				tcdtk4_val,
				tcdtk5_val,
				tcdtk6_val,
				tcdtk7_val,
				tcdtk8_val,
				tcdtk9_val,
				tcdtk10_val,
				split_type,
				calc_by,
				tk1_val,
				tk2_val,
				tk3_val,
				tk4_val,
				tk5_val,
				tk6_val,
				tk7_val,
				tk8_val,
				tk9_val,
				tk10_val,
				tk1_name,
				tk2_name,
				tk3_name,
				tk4_name,
				tk5_name,
				tk6_name,
				tk7_name,
				tk8_name,
				tk9_name,
				tk10_name,
				pay_rate,
				tc_timecard_detail_g_waiveMP1,
				tc_timecard_detail_g_waiveMP2,
				tc_timecard_detail_g_Work,
				w_status,
				tc_timecard_detail_g_Idle,
				tc_timecard_detail_g_Holiday,
				tc_timecard_detail_g_Travel,
				tc_timecard_detail_g_ndb,
				tc_timecard_detail_travel_to_leave,
				tc_timecard_detail_travel_to_arrive,
				tc_timecard_detail_sag_makeup_ward_to_in,
				tc_timecard_detail_sag_makeup_ward_to_out,
				tc_timecard_detail_g_In,
				tc_timecard_detail_g_Out,
				tc_timecard_detail_g_m1_Out,
				tc_timecard_detail_g_m1_In,
				tc_timecard_detail_g_m2_Out,
				tc_timecard_detail_g_m2_In,
				g_time_set_dismissal,
				tc_timecard_detail_sag_makeup_ward_from_in,
				tc_timecard_detail_sag_makeup_ward_from_out,
				tc_timecard_detail_travel_from_leave,
				tc_timecard_detail_travel_from_arrive,
				Cost_Code,
				card_has_set_dismissal,
				sort_order 
	   From tcalloc
	  group by idtimecard_header,
g_date,
g_mult,
g_work_zone,
occ_desc,
g_grid_index,
g_fixed_hdr,
mp1units,
mp2units,
g_mp_units_str,
col_hdr100,
col_hdr150,
col_hdr151,
col_hdr200,
col_hdr1,
col_hdr2,
col_hdr3,
col_hdrMP,
col_hdrRV,
col_hdrTR,
col_hdrNP,
--col100_units,
--col150_units,
--col151_units,
--col200_units,
--col1_units,
--col2_units,
--col3_units,
colMP_units,
--colRV_units,
--colTR_units,
--colNP_units,
--col100_gross,
--col150_gross,
--col151_gross,
--col200_gross,
--col1_gross,
--col2_gross,
--col3_gross,
--colMP_gross,
--colRV_gross,
--colTR_gross,
--colNP_gross,
col_hdrSA,
--colSag_stunt_adj,
--g_gross,
colTR_unpaid_label,
tcdtk1_val,
tcdtk2_val,
tcdtk3_val,
tcdtk4_val,
tcdtk5_val,
tcdtk6_val,
tcdtk7_val,
tcdtk8_val,
tcdtk9_val,
tcdtk10_val,
split_type,
calc_by,
tk1_val,
tk2_val,
tk3_val,
tk4_val,
tk5_val,
tk6_val,
tk7_val,
tk8_val,
tk9_val,
tk10_val,
tk1_name,
tk2_name,
tk3_name,
tk4_name,
tk5_name,
tk6_name,
tk7_name,
tk8_name,
tk9_name,
tk10_name,
pay_rate,
tc_timecard_detail_g_waiveMP1,
tc_timecard_detail_g_waiveMP2,
tc_timecard_detail_g_Work,
w_status,
tc_timecard_detail_g_Idle,
tc_timecard_detail_g_Holiday,
tc_timecard_detail_g_Travel,
tc_timecard_detail_g_ndb,
tc_timecard_detail_travel_to_leave,
tc_timecard_detail_travel_to_arrive,
tc_timecard_detail_sag_makeup_ward_to_in,
tc_timecard_detail_sag_makeup_ward_to_out,
tc_timecard_detail_g_In,
tc_timecard_detail_g_Out,
tc_timecard_detail_g_m1_Out,
tc_timecard_detail_g_m1_In,
tc_timecard_detail_g_m2_Out,
tc_timecard_detail_g_m2_In,
g_time_set_dismissal,
tc_timecard_detail_sag_makeup_ward_from_in,
tc_timecard_detail_sag_makeup_ward_from_out,
tc_timecard_detail_travel_from_leave,
tc_timecard_detail_travel_from_arrive,
Cost_Code,
card_has_set_dismissal,
sort_order
      ORDER  BY
        g_date,
        sort_order
  END

GO 
