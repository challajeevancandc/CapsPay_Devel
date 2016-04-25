SET Ansi_nulls ON
Go

SET Quoted_identifier ON
Go

CREATE PROCEDURE [dbo].[rp_caps_tc_detail_2_crew] (@Detail_Header_Key INT)
AS
  BEGIN
      /*
      
      declare @detail_header_key INT;
      
      SET @detail_header_key= 2241683;
      
      EXEC rp_caps_tc_detail_2_crew @detail_header_key;
      
      
      */
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      SELECT idtimecard_header,
             g_date,
             g_work_zone,
             MAX(occ_desc) AS occ_desc,
             g_grid_index,
             --  iter,
             SUM(isnull(g_gross, 0)) AS g_gross,
             MAX(isnull(col100_hdr, 'ST')) AS col_hdr100,
             SUM(isnull(col100_units, 0)) AS col100_units,
             SUM(isnull(col100_gross, 0)) AS col100_gross,
             MAX(isnull(col150g_hdr, '1.5G')) AS col_hdr150,
             SUM(isnull(col150_units, 0)) AS col150_units,
             SUM(isnull(col150_gross, 0)) AS col150_gross,
             MAX(isnull(col150x_hdr, '1.5X')) AS col_hdr151,
             SUM(isnull(col151_units, 0)) AS col151_units,
             SUM(isnull(col151_gross, 0)) AS col151_gross,
             MAX(isnull(col200_hdr, '2X')) AS col_hdr200,
             SUM(isnull(col200_units, 0)) AS col200_units,
             SUM(isnull(col200_gross, 0)) AS col200_gross,
             MAX(col1_hdr) AS col_hdr1,
             SUM(isnull(col1_units, 0)) AS col1_units,
             SUM(isnull(col1_gross, 0)) AS col1_gross,
             MAX(col2_hdr) AS col_hdr2,
             SUM(isnull(col2_units, 0)) AS col2_units,
             SUM(isnull(col2_gross, 0)) AS col2_gross,
             MAX(col3_hdr) AS col_hdr3,
             SUM(isnull(col3_units, 0)) AS col3_units,
             SUM(isnull(col3_gross, 0)) AS col3_gross,
             MAX(g_fixed_hdr) AS g_fixed_hdr,
             MAX(isnull(colmp_hdr, 'MPs')) AS col_hdrMP,
             MAX(isnull(colmp_units, '')) AS colMP_units,
             SUM(isnull(colmp_gross, 0.00)) AS colMP_gross,
             CAST(SUM(isnull(mp1units, 0.00)) AS DECIMAL) AS MP1Units,
             CAST(SUM(isnull(mp2units, 0.00)) AS DECIMAL) AS MP2Units,
             MAX(isnull(colrv_hdr, 'TURN-AROUND')) AS col_hdrRV,
             SUM(isnull(colrv_units, 0)) AS colRV_units,
             SUM(isnull(colrv_gross, 0)) AS colRV_gross,
             MAX(isnull(coltr_hdr, 'Stunt Adjust.')) AS col_hdrSA,
             CASE
               WHEN MAX(isnull(actual_unpaid_travel_hours, 0)) > 0 THEN
                 MAX(isnull(actual_unpaid_travel_hours, 0))
               ELSE
                 SUM(isnull(coltr_units, 0))
             END AS colTR_units,
             CASE
               WHEN MAX(isnull(actual_unpaid_travel_hours, 0)) > 0 THEN
                 'unpaid'
               ELSE
                 ''
             END AS colTR_unpaid_label,
             SUM(isnull(coltr_gross, 0)) AS colTR_gross,
             MAX(isnull(colnp_hdr, 'OTHER')) AS col_hdrNP,
             SUM(isnull(colnp_units, 0)) AS colNP_units,
             SUM(isnull(colnp_gross, 0)) AS colNP_gross,
             MAX(isnull(sag_stunt_adj, 0)) AS colSag_stunt_adj
      FROM   (SELECT idtimecard_header,
                     g_date,
                     g_mult,
                     g_work_zone,
                     occ_desc,
                     g_grid_index,
                     --  iter,
                     g_fixed_hdr,
                     mp1units,
                     mp2units,
                     g_mp_units_str,
                     CASE
                       WHEN colnumber = 100 THEN
                         (g_fixed_hdr)
                     END AS col100_hdr,
                     CASE
                       WHEN colnumber = 150 THEN
                         (g_fixed_hdr)
                     END AS col150G_hdr,
                     CASE
                       WHEN colnumber = 151 THEN
                         (g_fixed_hdr)
                     END AS col150X_hdr,
                     CASE
                       WHEN colnumber = 200 THEN
                         (g_fixed_hdr)
                     END AS col200_hdr,
                     CASE
                       WHEN colnumber = 1 THEN
                         (g_mult_hdr)
                     END AS col1_hdr,
                     CASE
                       WHEN colnumber = 2 THEN
                         (g_mult_hdr)
                     END AS col2_hdr,
                     CASE
                       WHEN colnumber = 3 THEN
                         (g_mult_hdr)
                     END AS col3_hdr,
                     CASE
                       WHEN colnumber = 900 THEN
                         (g_fixed_hdr)
                     END AS colMP_hdr,
                     CASE
                       WHEN colnumber = 901 THEN
                         (g_fixed_hdr)
                     END AS colRV_hdr,
                     CASE
                       WHEN colnumber = 902 THEN
                         (g_fixed_hdr)
                     END AS colTR_hdr,
                     CASE
                       WHEN colnumber = 903 THEN
                         (g_fixed_hdr)
                     END AS colNP_hdr,
                     CASE
                       WHEN colnumber = 100 THEN
                         (g_mult_units)
                     END AS col100_units,
                     CASE
                       WHEN colnumber = 150 THEN
                         (g_mult_units)
                     END AS col150_units,
                     CASE
                       WHEN colnumber = 151 THEN
                         (g_mult_units)
                     END AS col151_units,
                     CASE
                       WHEN colnumber = 200 THEN
                         (g_mult_units)
                     END AS col200_units,
                     CASE
                       WHEN colnumber = 1 THEN
                         (g_mult_units)
                     END AS col1_units,
                     CASE
                       WHEN colnumber = 2 THEN
                         (g_mult_units)
                     END AS col2_units,
                     CASE
                       WHEN colnumber = 3 THEN
                         (g_mult_units)
                     END AS col3_units,
                     CASE
                       WHEN colnumber = 900 THEN
                         (g_mp_units_str)
                     END AS colMP_units,
                     CASE
                       WHEN colnumber = 901 THEN
                         (g_mult_units)
                     END AS colRV_units,
                     CASE
                       WHEN colnumber = 902 THEN
                         (g_mult_units)
                     END AS colTR_units,
                     CASE
                       WHEN colnumber = 903 THEN
                         (g_mult_units)
                     END AS colNP_units,
                     CASE
                       WHEN colnumber = 100 THEN
                         (g_gross)
                     END AS col100_gross,
                     CASE
                       WHEN colnumber = 150 THEN
                         (g_gross)
                     END AS col150_gross,
                     CASE
                       WHEN colnumber = 151 THEN
                         (g_gross)
                     END AS col151_gross,
                     CASE
                       WHEN colnumber = 200 THEN
                         (g_gross)
                     END AS col200_gross,
                     CASE
                       WHEN colnumber = 1 THEN
                         (g_gross)
                     END AS col1_gross,
                     CASE
                       WHEN colnumber = 2 THEN
                         (g_gross)
                     END AS col2_gross,
                     CASE
                       WHEN colnumber = 3 THEN
                         (g_gross)
                     END AS col3_gross,
                     CASE
                       WHEN colnumber = 900 THEN
                         (g_gross)
                     END AS colMP_gross,
                     CASE
                       WHEN colnumber = 901 THEN
                         (g_gross)
                     END AS colRV_gross,
                     CASE
                       WHEN colnumber = 902 THEN
                         (g_gross)
                     END AS colTR_gross,
                     CASE
                       WHEN colnumber = 903 THEN
                         (g_gross)
                     END AS colNP_gross,
                     actual_unpaid_travel_hours,
                     sag_stunt_adj,
                     g_gross
              FROM   (SELECT tcg.idtimecard_header,
                             tcg.g_date,
                             tcg.g_work_zone,
                             tcg.occ_desc,
                             tcg.g_grid_index,
                             tcg.g_fixed_hdr,
                             tcg.g_mult,
                             CASE
                               WHEN colnumber = 900 THEN
                                 concat(CAST(tcg.mp1units AS CHAR(2)), ' / ', CAST(tcg.mp2units AS CHAR(2)))
                               ELSE
                                 ''
                             END AS g_mp_units_str,
                             tcg.mp1units,
                             tcg.mp2units,
                             CASE
                               WHEN colnumber = 900 THEN
                                 tcg.mpunits
                               ELSE
                                 tcg.g_hours
                             END AS g_mult_units,
                             tcg.g_gross AS g_gross,
                             tcg.actual_unpaid_travel_hours,
                             tcg.g_mult_hdr,
                             --    tcg.iter,
                             colnumber AS ocol,
                             tcg.sag_stunt_adj,
                             CASE
                               WHEN colnumber > 3
                                    AND colnumber < 100 THEN
                                 903
                               ELSE
                                 colnumber
                             END AS colNumber
                      FROM   (SELECT     MAX(days.idtimecard_header) AS idTimecard_header,
                                         day_date AS g_date,
                                         concat(g_work_zone, iif(cpl.zip <> ''
                                                                 AND g_work_zone <> '', '-', NULL), cpl.zip) AS g_work_zone,
                                         g_mult,
                                         --     days.iter,
                                         MAX(isnull(actual_unpaid_travel_hours, 0)) actual_unpaid_travel_hours,
                                         CASE
                                           WHEN tcd.idoccupation = tch.idoccupation THEN
                                             ''
                                           ELSE
                                             isnull(sch.description, '')
                                         END AS occ_desc,
                                         isnull(g_grid_index, 0) AS g_grid_index,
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
                                                   concat(RTRIM(CAST(CAST(tcg.g_mult / 100.0 AS DECIMAL(5, 2)) AS CHAR(6))), 'X')
                                               END) AS CHAR(6)) AS g_mult_hdr,
                                         SUM(g_hours) AS g_hours,
                                         SUM(g_gross) AS g_gross,
                                         SUM(isnull(g_mp1units, 0)) AS MP1Units,
                                         SUM(isnull(g_mp2units, 0)) AS MP2Units,
                                         SUM((isnull(g_mp1units, 0) + isnull(g_mp2units, 0))) AS MPUnits,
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
                                             /* 2015-03-24 not sure how to handle this, sending constant of 2*/
                                             (SELECT COUNT(DISTINCT tcg2.g_mult)
                                              FROM   tc_TimeCard_Gross tcg2
                                              WHERE  tcg2.idtimecard_header = tch.idtimecard_header
                                                     AND tcg2.deleted = 0
                                                     AND tcg2.g_mult <= tcg.g_mult
                                                     AND tcg2.g_mult > 200)
                                           --        WHEN tcg.g_Mult between 201 and 300 THEN 1
                                           --        WHEN tcg.g_Mult between 301 and 400 THEN 2
                                           --        WHEN tcg.g_Mult between 401 and 500 THEN 3
                                           ELSE
                                             903
                                         --  	  (SELECT COUNT(DISTINCT tcg2.g_mult) FROM tc_timecard_gross tcg2
                                         --  	  WHERE tcg2.g_Mult <= tcg.g_Mult AND tcg2.idTimecard_header = tcg.idTimecard_header)
                                         END AS colNumber,
                                         MAX(tcd.g_stunt_adjustment) AS sag_stunt_adj
                              FROM       tc_TimeCard_Header tch
                              LEFT JOIN  tc_TimeCard_Day tcd ON tch.idtimecard_header = tcd.idtimecard_header
                                                                AND tcd.deleted = 0
                              INNER JOIN Dbo.cl_Project_Location cpl ON cpl.idproject_location = COALESCE(tcd.idproject_location, tch.idproject_location)
                                                                        AND cpl.deleted = 0
                              --            AND tch.update_datetime = tcd.update_datetime
                              --	    AND tcd.startOfWeek AND tcd.g_day_of_week != 0 AND tcd.g_work_day_num != 0
                              LEFT JOIN  tc_TimeCard_Gross tcg ON tcd.idtimecard_day = tcg.idtimecard_day
                                                                  AND tcg.deleted = 0
                              LEFT JOIN  hg_Schedule_Occupation sch ON sch.idscheduleoccupation = tcd.idscheduleoccupation
                                                                       AND sch.deleted = 0
                              RIGHT JOIN (SELECT tch.idtimecard_header,
                                                 DATEADD(Dd, (grid_row - 1), startofweek) AS Day_Date
                                          FROM   tc_TimeCard_Header tch,
                                                 tc_TimeCard_Day_Row grid
                                          WHERE  tch.idtimecard_header = @Detail_Header_Key
                                                 AND tch.deleted = 0) days ON days.idtimecard_header = tch.idtimecard_header
                                                                              AND day_date = g_date
                              --LEFT JOIN  Dbo.su_Location loc ON loc.idlocation = tcd.idlocation
                              --                                  AND loc.deleted = 0
                              WHERE      days.idtimecard_header = @Detail_Header_Key
                                         AND COALESCE(tcg.pay_type_code, '') NOT LIKE 'FR-%'
                                         AND COALESCE(tcg.pay_type_code, '') != 'PF'
                              GROUP      BY
                               tch.idtimecard_header,
                               day_date,
                               concat(g_work_zone, iif(cpl.zip <> ''
                                                       AND g_work_zone <> '', '-', NULL), cpl.zip),
                               isnull(g_grid_index, 0),
                               CAST((CASE
                                       WHEN pay_type_code IN('MP', 'MA', 'MBUY') THEN
                                         'MPs '
                                       WHEN pay_type_code = 'RESTV' THEN
                                         'TURN-AROUND '
                                       WHEN pay_type_code IN ('TRVD', 'TRVT') THEN
                                         'TRAVEL '
                                       WHEN pay_type_code IN ('LD', 'NP') THEN
                                         'OTHER '
                                       WHEN (tcg.g_mult = 100
                                             AND pay_type_code IN ('REG', 'REG+', 'HOL')) THEN
                                         'ST'
                                       WHEN (tcg.g_mult = 150
                                             AND pay_type_code IN ('REG', 'REG+', 'HOL')) THEN
                                         '1.5G'
                                       WHEN (tcg.g_mult = 150
                                             AND pay_type_code = 'OREG') THEN
                                         '1.5X'
                                       WHEN tcg.g_mult = 200 THEN
                                         '2X'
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
                                         concat(RTRIM(CAST(CAST(tcg.g_mult / 100.0 AS DECIMAL(5, 2)) AS CHAR(6))), 'X')
                                     END) AS CHAR(6)),
                               tcd.idoccupation,
                               tch.idoccupation,
                               sch.description,
                               pay_type_code,
                               tcg.g_mult,
                               contract_name) tcg) tcgSum) tcgRollup
      GROUP  BY
        idtimecard_header,
        g_date,
        g_work_zone,
        tcgRollup.g_grid_index;
  END 
