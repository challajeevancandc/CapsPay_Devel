SET QUOTED_IDENTIFIER ON

GO

SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[rp_caps_tc_detail_2_venue] (@P_Timecard_Header_Id   BIGINT,
                                                        @P_Is_Detail_Hide_Gross SMALLINT = 0)
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      SELECT idtimecard_header,
             g_date,
             g_work_zone,
             MAX(occ_desc) AS occ_desc,
             g_grid_index,
             SUM(ISNULL(g_gross, 0)) AS g_gross,
             MAX(ISNULL(col100_hdr, 'ST')) AS col_hdr100,
             SUM(IIF(idtimecard_day IS NULL, NULL, ISNULL(col100_units, 0))) AS col100_units,
             SUM(IIF(idtimecard_day IS NULL, NULL, ISNULL(col100_gross, 0))) AS col100_gross,
             MAX(ISNULL(col150g_hdr, '1.5G')) AS col_hdr150,
             SUM(IIF(idtimecard_day IS NULL, NULL, ISNULL(col150_units, 0))) AS col150_units,
             SUM(IIF(idtimecard_day IS NULL, NULL, ISNULL(col150_gross, 0))) AS col150_gross,
             IIF(g_fixed_hdr='1.5x',col151x_hdr,col150x_hdr) AS col_hdr151,
             SUM(IIF(g_fixed_hdr='1.5x',col151x_units,IIF(idtimecard_day IS NULL, NULL, ISNULL(col151_units, 0)))) AS col151_units,
             SUM(IIF(g_fixed_hdr='1.5x',col151x_gross,IIF(idtimecard_day IS NULL, NULL, ISNULL(col151_gross, 0)))) AS col151_gross,
			 IIF(g_fixed_hdr='1.65x',col165X_hdr,IIF(tcgRollup.Is_Pay_Premium_Ot=0,  col50x_hdr,col65x_hdr)) AS col_hdr50,
             SUM(IIF(g_fixed_hdr='1.65x',col165X_units,IIF(tcgRollup.Is_Pay_Premium_Ot=0,IIF(idTimecard_day IS NULL,NULL,ISNULL(col50_units, 0)),IIF(idTimecard_day IS NULL,NULL,ISNULL(col65_units, 0))))) AS col50_units,
             SUM(IIF(g_fixed_hdr='1.65x',col165X_gross,IIF(tcgRollup.Is_Pay_Premium_Ot=0,IIF(idTimecard_day IS NULL,NULL,ISNULL(col50_gross, 0)),IIF(idTimecard_day IS NULL,NULL,ISNULL(col65_gross, 0))))) AS col50_gross,
			       --MAX(isnull(col65x_hdr, '0.65X')) AS col_hdr65,
          --   SUM(IIF(idTimecard_day IS NULL,NULL,ISNULL(col65_units, 0))) AS col65_units,
          --   SUM(IIF(idTimecard_day IS NULL,NULL,ISNULL(col65_gross, 0))) AS col65_gross,
             MAX(ISNULL(col200_hdr, '2X')) AS col_hdr200,
             SUM(IIF(idtimecard_day IS NULL, NULL, ISNULL(col200_units, 0))) AS col200_units,
             SUM(IIF(idtimecard_day IS NULL, NULL, ISNULL(col200_gross, 0))) AS col200_gross,
             MAX(col1_hdr) AS col_hdr1,
             SUM(IIF(idtimecard_day IS NULL, NULL, ISNULL(col1_units, 0))) AS col1_units,
             SUM(IIF(idtimecard_day IS NULL, NULL, ISNULL(col1_gross, 0))) AS col1_gross,
             MAX(col2_hdr) AS col_hdr2,
             SUM(IIF(idtimecard_day IS NULL, NULL, ISNULL(col2_units, 0))) AS col2_units,
             SUM(IIF(idtimecard_day IS NULL, NULL, ISNULL(col2_gross, 0))) AS col2_gross,
             MAX(col3_hdr) AS col_hdr3,
             SUM(IIF(idtimecard_day IS NULL, NULL, ISNULL(col3_units, 0))) AS col3_units,
             SUM(IIF(idtimecard_day IS NULL, NULL, ISNULL(col3_gross, 0))) AS col3_gross,
             MAX(g_fixed_hdr) AS g_fixed_hdr,
             MAX(ISNULL(colmp_hdr, 'MPs')) AS col_hdrMP,
             MAX(ISNULL(colmp_units, '')) AS colMP_units,
             SUM(IIF(idtimecard_day IS NULL, NULL, ISNULL(colmp_gross, 0.00))) AS colMP_gross,
             CAST(SUM(ISNULL(mp1units, 0.00)) AS DECIMAL) AS MP1Units,
             CAST(SUM(ISNULL(mp2units, 0.00)) AS DECIMAL) AS MP2Units,
             MAX(ISNULL(colrv_hdr, 'TURN-AROUND')) AS col_hdrRV,
             SUM(ISNULL(colrv_units, 0)) AS colRV_units,
             SUM(ISNULL(colrv_gross, 0)) AS colRV_gross,
             MAX(ISNULL(coltr_hdr, 'Stunt Adjust.')) AS col_hdrSA,
             CASE
               WHEN MAX(ISNULL(actual_unpaid_travel_hours, 0)) > 0 THEN
                 MAX(CASE
                       WHEN ISNULL(actual_unpaid_travel_hours, 0) > 0 THEN
                         ISNULL(actual_unpaid_travel_hours, 0)
                       ELSE
                         ISNULL(coltr_units, 0)
                     END)
               ELSE
                 SUM(CASE
                       WHEN ISNULL(actual_unpaid_travel_hours, 0) > 0 THEN
                         ISNULL(actual_unpaid_travel_hours, 0)
                       ELSE
                         ISNULL(coltr_units, 0)
                     END)
             END AS colTR_units,
             MAX(CASE
                   WHEN ISNULL(actual_unpaid_travel_hours, 0) > 0 THEN
                     'unpaid'
                   ELSE
                     ''
                 END) AS colTR_unpaid_label,
             SUM(ISNULL(coltr_gross, 0)) AS colTR_gross,
             MAX(ISNULL(colnp_hdr, 'OTHER')) AS col_hdrNP,
             SUM(ISNULL(colnp_units, 0)) AS colNP_units,
             SUM(ISNULL(colnp_gross, 0)) AS colNP_gross,
             MAX(ISNULL(sag_stunt_adj, 0)) AS colSag_stunt_adj,
			 tcgRollup.Is_Pay_Premium_Ot
      FROM   (SELECT idtimecard_header,
                     idtimecard_day,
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
                       WHEN colnumber = 152 THEN
                         (g_fixed_hdr)
                     END AS col150X_hdr,
					 CASE
                       WHEN colnumber = 151 THEN
                         (g_fixed_hdr)
                     END AS col151X_hdr,
					 CASE
                       WHEN colnumber = 165 THEN
                         (g_fixed_hdr)
                     END AS col165X_hdr,
					           CASE
                       WHEN colnumber = 50 THEN
                         (g_fixed_hdr)
                     END AS col50X_hdr,
					            CASE
                       WHEN colnumber = 65 THEN
                         (g_fixed_hdr)
                     END AS col65X_hdr,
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
                       WHEN colnumber = 152 THEN
                         (g_mult_units)
                     END AS col151_units,
					 CASE
                       WHEN colnumber = 151 THEN
                         (g_mult_units)
                     END AS col151X_units,
					 CASE
                       WHEN colnumber = 165 THEN
                         (g_mult_units)
                     END AS col165X_units,
					           CASE
                       WHEN colnumber = 50 THEN
                         (g_mult_units)
                     END AS col50_units,
					           CASE
                       WHEN colnumber = 65 THEN
                         (g_mult_units)
                     END AS col65_units,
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
                       WHEN colnumber = 152 THEN
                         (g_gross)
                     END AS col151_gross,
					 CASE
                       WHEN colnumber = 151 THEN
                         (g_gross)
                     END AS col151X_gross,
					  CASE
                       WHEN colnumber = 165 THEN
                         (g_gross)
                     END AS col165X_gross,
				           	 CASE
                       WHEN colnumber = 50 THEN
                         (g_gross)
                     END AS col50_gross,
					         CASE	
					           WHEN colnumber = 65 THEN
                         (g_gross)
                     END AS col65_gross,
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
                     g_gross,
					 tcgSum.Is_Pay_Premium_Ot
              FROM   (SELECT tcg.idtimecard_header,
                             idtimecard_day,
                             tcg.g_date,
                             tcg.g_work_zone,
                             tcg.occ_desc,
                             tcg.g_grid_index,
                             tcg.g_fixed_hdr,
                             tcg.g_mult,
                             CASE
                               WHEN colnumber = 900 THEN
                                 CONCAT(CAST(tcg.mp1units AS CHAR(2)), ' / ', CAST(tcg.mp2units AS CHAR(2)))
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
                                    AND colnumber < 50 THEN
                                 903
                               ELSE
                                 colnumber
                             END AS colNumber,
							 tcg.Is_Pay_Premium_Ot
                      FROM   (SELECT     MAX(days.timecard_header_id) AS idtimecard_header,
                                         tcg.timecard_day_id AS idTimecard_day,
                                         day_date AS g_date,
                                         CONCAT(g_work_zone, IIF(cpl.zip <> ''
                                                                 AND g_work_zone <> '', '-', NULL), cpl.zip) AS g_work_zone,
                                         g_mult,
                                         --     days.iter,
                                         MAX(ISNULL(actual_unpaid_travel_hours, 0)) actual_unpaid_travel_hours,
                                         CASE
                                           WHEN tcd.occupation_id = tch.occupation_id THEN
                                             ''
                                           ELSE
                                             ISNULL(sch.description, '')
                                         END AS occ_desc,
                                         ISNULL(g_grid_index, 0) AS g_grid_index,
                                         CASE
                                           WHEN pay_type_code IN('MP', 'MA', 'MBUY') THEN
                                             'MPs'
                                           WHEN pay_type_code = 'RESTV' THEN
                                             'TURN-AROUND'
                                           WHEN pay_type_code IN ('TRVD', 'TRVT') THEN
                                             'TRAVEL'
                                           WHEN pay_type_code IN ('LD', 'NP','SOH') THEN
                                             'OTHER'
                                           WHEN (tcg.g_mult = 100
                                                 AND pay_type_code = 'OREG'
                                                 AND cont.contract_name IN ('817 AICP COMMERCIAL', '817 PSA COMMERCIAL TEAMSTERS', '817 LOW COMMERCIAL TEAMSTERS')) THEN
                                             'Other'
                                           WHEN tcg.g_mult = 100 AND pay_type_code != 'OREG' THEN
                                             'ST'
                                           WHEN (tcg.g_mult = 150
                                                 AND pay_type_code IN ('REG', 'REG+', 'HOL')) THEN
                                             '1.5G'
											                     WHEN (tcg.g_mult = 50
                                             AND pay_type_code = 'OREG') THEN
                                         '0.5X'
										 WHEN (tcg.g_mult = 150
                                             AND pay_type_code = 'OREG') THEN
                                         '1.5X'
										 WHEN (tcg.g_mult = 165
                                             AND pay_type_code = 'OREG') THEN
                                         '1.65X'
										                        WHEN (tcg.g_mult = 65
                                             AND pay_type_code = 'OREG' ) THEN
                                         '0.65X'
										                       WHEN (tcg.g_mult = 100
                                             AND pay_type_code = 'OREG') THEN
                                         '1X'
                                           WHEN tcg.g_mult = 200 THEN
                                             '2X'
                                           ELSE
                                             ''
                                         END AS g_fixed_hdr,
                                         CAST((CASE
                                                 WHEN pay_type_code IN('MP', 'MA', 'MBUY', 'RESTV',
                                                                       'TRVT', 'NP', 'LD') THEN
                                                   ''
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
                                                   CONCAT(RTRIM(CAST(CAST(tcg.g_mult / 100.0 AS DECIMAL(5, 2)) AS CHAR(6))), 'X')
                                               END) AS CHAR(6)) AS g_mult_hdr,
                                         SUM(g_hours) AS g_hours,
                                         SUM(g_gross) AS g_gross,
                                         SUM(ISNULL(g_mp1units, 0)) AS MP1Units,
                                         SUM(ISNULL(g_mp2units, 0)) AS MP2Units,
                                         SUM((ISNULL(g_mp1units, 0) + ISNULL(g_mp2units, 0))) AS MPUnits,
                                         CASE
                                           WHEN pay_type_code IN('MP', 'MA', 'MBUY') THEN
                                             900
                                           WHEN pay_type_code = 'RESTV' THEN
                                             901
                                           WHEN pay_type_code IN ('TRVD', 'TRVT') THEN
                                             902
                                           WHEN pay_type_code IN ('LD', 'NP','SOH') THEN
                                             903
                                           WHEN (tcg.g_mult = 100
                                                 AND pay_type_code = 'OREG'
                                                 AND cont.contract_name IN ('817 AICP COMMERCIAL', '817 PSA COMMERCIAL TEAMSTERS', '817 LOW COMMERCIAL TEAMSTERS')) THEN
                                             903
                                           WHEN tcg.g_mult = 100 AND pay_type_code != 'OREG' THEN
                                             100
                                           WHEN (tcg.g_mult = 150
                                                 AND pay_type_code != 'OREG') THEN
                                             150
											                     WHEN (tcg.g_mult = 100
                                                 AND pay_type_code = 'OREG') THEN
                                             152
											  WHEN (tcg.g_mult = 150
                                                 AND pay_type_code = 'OREG') THEN
                                             151
											  WHEN (tcg.g_mult = 165
                                                 AND pay_type_code = 'OREG') THEN
                                             165
										                      WHEN (tcg.g_mult = 50
                                                 AND pay_type_code IN ('OREG', 'REG+', 'HOL')) THEN
                                             50
											                      WHEN (tcg.g_mult = 65
                                                 AND pay_type_code IN ('OREG', 'REG+', 'HOL')) THEN
                                             65
                                           WHEN tcg.g_mult = 200 THEN
                                             200
                                           WHEN tcg.g_mult > 200 THEN
                                             /* 2015-03-24 not sure how to handle this, sending constant of 2*/
                                             (SELECT COUNT(DISTINCT tcg2.g_mult)
                                              FROM   CapsPay.tc_timecard_gross tcg2
                                              WHERE  tcg2.timecard_header_id = tch.timecard_header_id
                                                     AND tcg2.is_deleted = 0
                                                     AND tcg2.g_mult <= tcg.g_mult
                                                     AND tcg2.g_mult > 200)
                                           ELSE
                                             903
                                         END AS colNumber,
                                         MAX(tcd.g_stunt_adjustment) AS sag_stunt_adj,
										 tch.Is_Pay_Premium_Ot
                              FROM       Capspay.Tc_Timecard_Header tch
                              LEFT JOIN  Capspay.Tc_Timecard_Day tcd ON tch.timecard_header_id = tcd.timecard_header_id
                                                                        AND tcd.is_deleted = 0
                              INNER JOIN Capspay.Cl_Project_Location cpl ON cpl.project_location_id = COALESCE(tcd.project_location_id, tch.project_location_id)
                                                                            AND cpl.is_deleted = 0
                              LEFT JOIN  CapsPay.vw_tc_timecard_gross tcg ON tcd.timecard_day_id = tcg.timecard_day_id
                                                                          AND tcg.is_deleted = 0
                                                                          AND tcg.g_mult != 0
                              LEFT JOIN  Capspay.Hg_Schedule_Occupation sch ON sch.schedule_occupation_id = tcd.schedule_occupation_id
                                                                               AND sch.is_deleted = 0
                              INNER JOIN Capspay.Hg_Contract cont ON cont.contract_id = ISNULL(tcg.contract_id, tch.contract_id)
                                                                     AND cont.is_deleted = 0
                              RIGHT JOIN (SELECT tch.timecard_header_id,
                                                 DATEADD(Dd, (grid_row - 1), start_of_week) AS Day_Date
                                          FROM   Capspay.Tc_Timecard_Header tch,
                                                 Capspay.Tc_Timecard_Day_Row grid
                                          WHERE  tch.timecard_header_id =@P_Timecard_Header_Id
                                                 AND tch.is_deleted = 0) days ON days.timecard_header_id = tch.timecard_header_id
                                                                                 AND day_date = g_date
                              WHERE      days.timecard_header_id =@P_Timecard_Header_Id
                                         AND COALESCE(tcg.pay_type_code, '') NOT LIKE 'FR-%'
                                         AND COALESCE(tcg.pay_type_code, '') != 'PF'
                                         AND ISNULL(tch.timecard_type_id, '') <> 5
                              GROUP      BY
                               tch.timecard_header_id,
                               tcg.timecard_day_id,
                               day_date,
                               CONCAT(g_work_zone, IIF(cpl.zip <> ''
                                                       AND g_work_zone <> '', '-', NULL), cpl.zip),
                               ISNULL(g_grid_index, 0),
                               CAST((CASE
                                       WHEN pay_type_code IN('MP', 'MA', 'MBUY') THEN
                                         'MPs '
                                       WHEN pay_type_code = 'RESTV' THEN
                                         'TURN-AROUND '
                                       WHEN pay_type_code IN ('TRVD', 'TRVT') THEN
                                         'TRAVEL '
                                       WHEN pay_type_code IN ('LD', 'NP','SOH') THEN
                                         'OTHER '
                                       WHEN (tcg.g_mult = 100 AND pay_type_code != 'OREG'
                                             AND pay_type_code IN ('REG', 'REG+', 'HOL')) THEN
                                         'ST'
                                       WHEN (tcg.g_mult = 150
                                             AND pay_type_code IN ('REG', 'REG+', 'HOL')) THEN
                                         '1.5G'
										                   WHEN (tcg.g_mult = 50
                                             AND pay_type_code = 'OREG') THEN
                                         '0.5X'
									                      WHEN (tcg.g_mult = 65
                                             AND pay_type_code = 'OREG' ) THEN
                                         '0.65X'
										                   WHEN (tcg.g_mult = 100
                                             AND pay_type_code = 'OREG') THEN
                                         '1X'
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
                                         CONCAT(RTRIM(CAST(CAST(tcg.g_mult / 100.0 AS DECIMAL(5, 2)) AS CHAR(6))), 'X')
                                     END) AS CHAR(6)),
                               tcd.occupation_id,
                               tch.occupation_id,
                               sch.description,
                               pay_type_code,
                               tcg.g_mult,
                               cont.contract_name,
							   tch.Is_Pay_Premium_Ot) tcg) tcgSum) tcgRollup
      GROUP  BY
        idtimecard_header,
        g_date,
        g_work_zone,
        g_grid_index,
		tcgRollup.Is_Pay_Premium_Ot,
		IIF(g_fixed_hdr='1.5x',col151x_hdr,col150x_hdr),
		IIF(g_fixed_hdr='1.65x',col165X_hdr,IIF(tcgRollup.Is_Pay_Premium_Ot=0,  col50x_hdr,col65x_hdr))
  END;

GO 
