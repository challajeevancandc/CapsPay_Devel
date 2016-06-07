SET Ansi_nulls ON

Go

SET Quoted_identifier ON

Go

DROP PROCEDURE [CapsPay].[usp_batch_audit]

Go

CREATE PROCEDURE [CapsPay].[usp_batch_audit] @P_Batch_Id     BIGINT,
                                             @P_Only_Flagged INT
AS
  BEGIN
      BEGIN Try
          IF @P_Batch_Id IS NULL
            RETURN;

          -- exec capspay.usp_batch_audit 78469, 0
          SELECT *
          INTO   #tmp_gross_lines
          FROM   Capspay.Vw_Gross_Lines
          WHERE  batch_id = @P_Batch_Id

          CREATE INDEX Ix_#tmp_gross_lines_timecard_header_id
            ON #tmp_gross_lines(timecard_header_id)

          SELECT     Tch.timecard_header_id AS idTimecard_header,
                     COALESCE(Tch.is_flagged, 0)
                     --|| COALESCE(tch.calc_error, 0)
                     AS flagged,
                     C.client_name,
                     C.am_customer_num,
                     P.proj_name,
                     P.description,
                     P.am_job_num,
                     B.batch_id AS idBatch,
                     B.batch_type,
                     B.batch_description,
                     B.batch_status,
                     B.pay_date,
                     B.work_start_date,
                     B.am_transaction_num,
                     concat((isnull(concat(Ee.last_name, ', '), '')), isnull(Ee.first_name, '')) AS Employeename,
                     Ee.ssn,
                     Ee.is_corp_ind,
                     Pe.wcomp_type_code,
                     Dept.department_name AS Am_dept,
                     Ul.union_id,
                     COALESCE(Uj.hire_location_code, '') AS Uj_code,
                     COALESCE(Uj.hire_location_name, '') AS Uj_name,
                     Loc.location_id AS idLocation,
                     Loc.loc_code,
                     Loc.loc_name,
                     Loc.loc_state,
                     Eo.pay_rate,
                     Eo.rate_units AS Tc_rate_units,
                     Eo.hourly_pay_rate,
                     Eo.hourly_ot_rate,
                     Eo.guarantee_hours,
                     Eo.guarantee_days,
                     Tch.start_of_week AS Startofweek,
                     Cont.contract_name,
                     --Tch.fringe_name,
                     --Tch.occ_code,
                     Pay.td_occ_description AS Occ_description,
                     Tch.pay_rate,
                     Tch.rate_units,
                     Tch.hourly_pay_rate,
                     Tch.hourly_ot_rate,
                     Tch.total_gross,
                     --Tch.Is_Calc_Error AS calc_error,
                     --Pay.g_grid_index,
                     Pay.g_date,
                     Pay.pay_rate,
                     Pay.rate_units,
                     Pay.g_work_day_num,
                     Pay.loc_state,
                     --Pay.td_occ_description,
                     Pay.aicp_code,
                     Pay.payment_type,
                     Pay.g_calc_pay_rate,
                     Pay.pay_units,
                     Pay.cum_units,
                     Pay.g_gross,
                     Pay.sortorder,
                     COALESCE(Txt.comment, '') AS Notestext
          FROM       Capspay.Pa_Batch b
          INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.batch_id = B.batch_id
                                                       AND Tch.is_deleted = 0
          INNER JOIN Capspay.Cl_Project p ON B.project_id = P.project_id
                                             AND 0 = P.is_deleted
          INNER JOIN Capspay.Cl_Client c ON P.client_id = C.client_id
                                            AND 0 = C.is_deleted
          INNER JOIN Capspay.Em_Project_Employee pe ON Tch.project_employee_id = Pe.project_employee_id
                                                       AND 0 = Pe.is_deleted
          INNER JOIN Capspay.Cl_Department dept ON Dept.department_id = Pe.department_id
                                                   AND Dept.is_deleted = 0
          INNER JOIN Capspay.Em_Employee ee ON Pe.employee_id = Ee.employee_id
                                               AND 0 = Ee.is_deleted
          INNER JOIN Capspay.Em_Occupation eo ON Tch.occupation_id = Eo.occupation_id
                                                 AND 0 = Eo.is_deleted
          LEFT JOIN  Capspay.Su_Hire_Location uj ON Pe.hire_location_id = Uj.hire_location_id
                                                    AND 0 = Uj.is_deleted
          INNER JOIN Capspay.Hg_Schedule hgs ON Pe.schedule_id = Hgs.schedule_id
                                                AND 0 = Hgs.is_deleted
          INNER JOIN Capspay.Hg_Union_Contract uc ON Hgs.union_contract_id = Uc.union_contract_id
                                                     AND 0 = Uc.is_deleted
          INNER JOIN Capspay.Hg_Contract cont ON Cont.contract_id = Uc.contract_id
                                                 AND 0 = Cont.is_deleted
          INNER JOIN Capspay.Ax_Union_Local ul ON Uc.union_local_id = Ul.union_local_id
                                                  AND 0 = Ul.is_deleted
          INNER JOIN (SELECT          Td.timecard_header_id,
                                      Td.g_grid_index,
                                      Td.g_date,
                                      Td.pay_rate,
                                      Eo.rate_units,
                                      Td.g_work_day_num,
                                      Loc.location_id,
                                      Loc.loc_state,
                                      concat((isnull(concat(COALESCE(So2.occ_code, So.occ_code), '-'), '')), isnull(COALESCE(So2.description, So.description), '')) AS Td_occ_description,
                                      --			CONCAT((ISNULL(CONCAT(COALESCE(td.occ_code,''),'-'),'')), ISNULL(COALESCE(td.occ_description,''),'')) AS td_occ_description,
                                      concat(COALESCE(Tcg.tk1_val, Td.tk1_val, Tchtk.tk1_val, ''), CASE
                                                                                                     WHEN COALESCE(Tcg.tk2_val, Td.tk2_val, Tchtk.tk2_val) > '' THEN
                                                                                                       concat('.', COALESCE(Tcg.tk2_val, Td.tk2_val, Tchtk.tk2_val))
                                                                                                     ELSE
                                                                                                       ''
                                                                                                   END, CASE
                                                                                                          WHEN COALESCE(Tcg.tk3_val, Td.tk3_val, Tchtk.tk3_val) > '' THEN
                                                                                                            concat('.', COALESCE(Tcg.tk3_val, Td.tk3_val, Tchtk.tk3_val))
                                                                                                          ELSE
                                                                                                            ''
                                                                                                        END, CASE
                                                                                                               WHEN COALESCE(Tcg.tk4_val, Td.tk4_val, Tchtk.tk4_val) > '' THEN
                                                                                                                 concat('.', COALESCE(Tcg.tk4_val, Td.tk4_val, Tchtk.tk4_val))
                                                                                                               ELSE
                                                                                                                 ''
                                                                                                             END, CASE
                                                                                                                    WHEN COALESCE(Tcg.tk5_val, Td.tk5_val, Tchtk.tk5_val) > '' THEN
                                                                                                                      concat('.', COALESCE(Tcg.tk5_val, Td.tk5_val, Tchtk.tk5_val))
                                                                                                                    ELSE
                                                                                                                      ''
                                                                                                                  END) AS Aicp_code,
                                      CASE
                                        WHEN Tcg.g_mult > 4000 THEN
                                          concat('(', Td.g_work_day_num, ') ', isnull(Tcg.pay_type_code, ''), ' - ', isnull(concat(Sugm.pay_type_code, ''), ''))
                                        ELSE
                                          concat((isnull(concat('(', Td.g_work_day_num, ') ', Tcg.pay_type_code, ' - '), '')), (isnull(concat(Sugm.pay_type_code, ' - '), '')), CONVERT(VARCHAR, ROUND(
                                                                                                                                                                                CAST(CAST(Tcg.g_mult
                                                                                                                                                                                          AS
                                                                                                                                                                                          FLOAT) / 100
                                                                                                                                                                                     AS
                                                                                                                                                                                DECIMAL(5, 2)), 2)),
                                          'X')
                                      END AS Payment_type,
                                      Tcg.g_calc_pay_rate,
                                      Tcg.g_mult,
                                      CASE
                                        WHEN isnull(Tcg.pay_type_code, '') = 'MP' THEN
                                          SUM(isnull(g_mp1units, 0) + isnull(g_mp2units, 0))
                                        ELSE
                                          isnull(SUM(g_hours), 0)
                                      END AS Pay_units,
                                      CASE
                                        WHEN isnull(Tcg.pay_type_code, '') = 'MP' THEN
                                          0
                                        WHEN isnull(Tcg.pay_type_code, '') LIKE 'FR-%' THEN
                                          0
                                        ELSE
                                          isnull(SUM(g_hours), 0)
                                      END AS Cum_units,
                                      COALESCE(Sugm.sort_order, 10) AS Sortorder,
                                      SUM(Tcg.g_gross) AS G_gross
                      FROM            Capspay.Pa_Batch b
                      INNER JOIN      Capspay.Cl_Project p ON B.project_id = P.project_id
                                                              AND 0 = P.is_deleted
                      INNER JOIN      Capspay.Cl_Client ON P.client_id = Cl_Client.client_id
                                                           AND 0 = Cl_Client.is_deleted
                      INNER JOIN      Capspay.Tc_Timecard_Header tch ON Tch.batch_id = B.batch_id
                                                                        AND 0 = Tch.is_deleted
                      LEFT JOIN       Capspay.Tc_Timecard_Header_Tk tchtk ON Tchtk.timecard_header_id = Tch.timecard_header_id
                                                                             AND Tchtk.is_deleted = 0
                      INNER JOIN      Capspay.Tc_Timecard_Day td ON Tch.timecard_header_id = Td.timecard_header_id
                                                                    AND 0 = Td.is_deleted
                      INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON Td.timecard_day_id = Tcg.timecard_day_id
                                                                       AND (COALESCE(Tcg.pay_type_code, '') NOT LIKE 'FR-%'
                                                                             OR Cl_Client.client_type_id != 1)
                                                                       AND Tcg.is_deleted = 0
                      INNER JOIN      Capspay.Em_Project_Employee pe ON Tch.project_employee_id = Pe.project_employee_id
                                                                        AND 0 = Pe.is_deleted
                      INNER JOIN      Capspay.Hg_Schedule hgs ON Pe.schedule_id = Hgs.schedule_id
                                                                 AND 0 = Hgs.is_deleted
                      LEFT JOIN       Capspay.Su_Location loc ON Td.location_id = Loc.location_id
                                                                 AND 0 = Loc.is_deleted
                      LEFT JOIN       Capspay.Em_Occupation eo ON Td.occupation_id = Eo.occupation_id
                                                                  AND 0 = Eo.is_deleted
                      LEFT JOIN       Capspay.Hg_Schedule_Occupation so ON Eo.schedule_occupation_id = So.schedule_occupation_id
                                                                           AND 0 = So.is_deleted
                      LEFT JOIN       Capspay.Hg_Schedule_Occupation so2 ON Tcg.schedule_occupation_id = So2.schedule_occupation_id
                                                                            AND 0 = So2.is_deleted
                      INNER JOIN      Capspay.Hg_Union_Contract uc ON Hgs.union_contract_id = Uc.union_contract_id
                                                                      AND 0 = Uc.is_deleted
                      INNER JOIN      Capspay.Hg_Contract cont ON Cont.contract_id = Uc.contract_id
                                                                  AND 0 = Cont.is_deleted
                      LEFT OUTER JOIN Capspay.Su_Paytype_Mapping sugm ON Sugm.gross_mapping_id = (SELECT Gm.gross_mapping_id
                                                                                                  FROM   Capspay.Su_Paytype_Mapping gm
                                                                                                  WHERE  Gm.g_mult = Tcg.g_mult
                                                                                                         AND Gm.is_deleted = 0
                                                                                                         AND (Gm.htg_pay_code = '*'
                                                                                                               OR Gm.htg_pay_code = Tcg.pay_type_code)
                                                                                                         AND (Gm.day_number IS NULL
                                                                                                               OR (Gm.day_number = '5'
                                                                                                                   AND Td.g_work_day_num < 6)
                                                                                                               OR (Gm.day_number = '6'
                                                                                                                   AND Td.g_work_day_num = 6)
                                                                                                               OR (Gm.day_number = '7'
                                                                                                                   AND Td.g_work_day_num = 7))
                                                                                                         AND (Gm.work_status_desc IS NULL
                                                                                                               OR Gm.work_status_desc = Td.work_status)
                                                                                                         AND (Gm.contract_id IS NULL
                                                                                                               OR Gm.contract_id = Cont.contract_id)
                                                                                                         AND (Gm.union_contract_id IS NULL
                                                                                                               OR Gm.union_contract_id = Uc.union_contract_id)
                                                                                                         AND (Gm.schedule_id IS NULL
                                                                                                               OR Gm.schedule_id = Hgs.schedule_id)
                                                                                                         AND (Gm.schedule_occupation_id IS NULL
                                                                                                               OR Gm.schedule_occupation_id = So.schedule_occupation_id)
                                                                                                         AND (Gm.incl_gold_hrs_in_weekly_gty IS NULL
                                                                                                               OR Gm.incl_gold_hrs_in_weekly_gty <= ' '
                                                                                                               OR (Gm.incl_gold_hrs_in_weekly_gty = 'Y'
                                                                                                                   AND Cl_Client.incl_gold_hrs_in_weekly_gty = 1)
                                                                                                               OR (Gm.incl_gold_hrs_in_weekly_gty = 'N'
                                                                                                                   AND Cl_Client.incl_gold_hrs_in_weekly_gty = 0))
                                                                                                  ORDER  BY
                                                                                                   CASE
                                                                                                     WHEN Gm.htg_pay_code != '*' THEN
                                                                                                       Gm.not_null_count + 2000000
                                                                                                     ELSE
                                                                                                       Gm.not_null_count
                                                                                                   END DESC,
                                                                                                   Gm.sort_order DESC
                                                                                                  Offset 0 Rows
                                                                                                 FETCH Next 1 Rows Only
                                                                                                 )
                      WHERE           Tch.batch_id = @P_Batch_Id
                                      AND Tch.timecard_type_id != '5'
                                      AND Tch.is_deleted = 0
                      GROUP           BY
                        Td.timecard_header_id,
                        Td.g_grid_index,
                        Td.g_date,
                        Eo.rate_units,
                        Td.g_work_day_num,
                        Loc.loc_state,
                        Td.pay_rate,
                        Loc.location_id,
                        Loc.loc_state,
                        So2.occ_code,
                        So.occ_code,
                        So2.description,
                        So.description,
                        Tcg.tk1_val,
                        Td.tk1_val,
                        Tchtk.tk1_val,
                        Tcg.tk2_val,
                        Td.tk2_val,
                        Tchtk.tk2_val,
                        Tcg.tk3_val,
                        Td.tk3_val,
                        Tchtk.tk3_val,
                        Tcg.tk4_val,
                        Td.tk4_val,
                        Tchtk.tk4_val,
                        Tcg.tk5_val,
                        Td.tk5_val,
                        Tchtk.tk5_val,
                        Tcg.g_mult,
                        Tcg.pay_type_code,
                        Sugm.pay_type_code,
                        Tcg.g_calc_pay_rate,
                        Tcg.g_mult,
                        Sugm.sort_order
                      UNION
                      SELECT          Pcg.timecard_header_id,
                                      tcd.g_grid_index,
                                      Pcg.work_start_date,
                                      Pcg.pay_rate,
                                      Eo.rate_units,
                                      tcd.g_work_day_num,
                                      loc.location_id,
                                      Loc.loc_state,
                                      concat((isnull(concat(COALESCE(So2.occ_code, Pcg.occ_code), '-'), '')), isnull(COALESCE(So2.description, Pcg.occ_desc), '')) AS Td_occ_description,
                                      --			CONCAT((ISNULL(CONCAT(COALESCE(pcg.occ_code,''),'-'),'')), ISNULL(COALESCE(pcg.occ_description,''),'')) AS td_occ_description,
                                      concat(COALESCE(Pcg.tk1_val, tchtk.tk1_val, ''), CASE
                                                                                         WHEN COALESCE(Pcg.tk2_val, tchtk.tk2_val) > '' THEN
                                                                                           concat('.', COALESCE(Pcg.tk2_val, tchtk.tk2_val))
                                                                                         ELSE
                                                                                           ''
                                                                                       END, CASE
                                                                                              WHEN COALESCE(Pcg.tk3_val, tchtk.tk3_val) > '' THEN
                                                                                                concat('.', COALESCE(Pcg.tk3_val, tchtk.tk3_val))
                                                                                              ELSE
                                                                                                ''
                                                                                            END, CASE
                                                                                                   WHEN COALESCE(Pcg.tk4_val, tchtk.tk4_val) > '' THEN
                                                                                                     concat('.', COALESCE(Pcg.tk4_val, tchtk.tk4_val))
                                                                                                   ELSE
                                                                                                     ''
                                                                                                 END, CASE
                                                                                                        WHEN COALESCE(Pcg.tk5_val, tchtk.tk5_val) > '' THEN
                                                                                                          concat('.', COALESCE(Pcg.tk5_val, tchtk.tk5_val))
                                                                                                        ELSE
                                                                                                          ''
                                                                                                      END) AS Aicp_code,
                                      CASE
                                        WHEN Pcg.multiplier > 4000 THEN
                                          concat('(', tcd.g_work_day_num, ') ', isnull(Pcg.pay_type_code, ''), ' - ', isnull(concat(Sugm.pay_type_code, ''), ''))
                                        ELSE
                                          concat((isnull(concat('(', tcd.g_work_day_num, ') ', Pcg.pay_type_code, ' - '), '')), (isnull(concat(Sugm.pay_type_code, ' - '), '')), CAST(
                                          ROUND((Pcg.multiplier / 100), 2) AS CHAR(10)), 'X')
                                      END AS Payment_type,
                                      Pcg.calc_rate,
                                      Pcg.multiplier,
                                      SUM(isnull(Pcg.pay_units, 0)) AS Pay_units,
                                      CASE
                                        WHEN isnull(Pcg.pay_type_code, '') = 'MP' THEN
                                          0
                                        WHEN isnull(Pcg.pay_type_code, '') LIKE 'FR-%' THEN
                                          0
                                        ELSE
                                          isnull(SUM(Pcg.pay_units), 0)
                                      END AS Cum_units,
                                      COALESCE(Sugm.sort_order, 10) AS Sortorder,
                                      SUM(Pcg.pay_amount) AS G_gross
                      FROM            Capspay.Pa_Batch b
                      INNER JOIN      Capspay.Cl_Project p ON B.project_id = P.project_id
                                                              AND 0 = P.is_deleted
                      INNER JOIN      Capspay.Cl_Client ON P.client_id = Cl_Client.client_id
                                                           AND 0 = Cl_Client.is_deleted
                      INNER JOIN      Capspay.Tc_Timecard_Header tch ON Tch.batch_id = B.batch_id
                                                                        AND 0 = Tch.is_deleted
                      LEFT JOIN       Capspay.Tc_Timecard_Header_Tk tchtk ON tchtk.timecard_header_id = tch.timecard_header_id
                                                                             AND tchtk.is_deleted = 0
                      INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                                     AND tcd.is_deleted = 0
                      INNER JOIN      #tmp_gross_lines pcg ON Tch.timecard_header_id = Pcg.timecard_header_id
                                                              AND (COALESCE(Pcg.pay_type_code, '') NOT LIKE 'FR-%'
                                                                    OR Cl_Client.client_type_id != 1)
                                                              AND Pcg.is_deleted = 0
                      LEFT JOIN       Capspay.Tc_Timecard_Gross tcg ON Tcg.timecard_gross_id = Pcg.timecard_gross_id
                                                                       AND Tcg.is_deleted = 0
                      INNER JOIN      Capspay.Em_Project_Employee pe ON Tch.project_employee_id = Pe.project_employee_id
                                                                        AND 0 = Pe.is_deleted
                      LEFT JOIN       Capspay.Hg_Schedule hgs ON Pe.schedule_id = Hgs.schedule_id
                                                                 AND 0 = Hgs.is_deleted
                      LEFT JOIN       Capspay.Su_Location loc ON Pcg.location_id = Loc.location_id
                                                                 AND 0 = Loc.is_deleted
                      LEFT JOIN       Capspay.Em_Occupation eo ON Pcg.occupation_id = Eo.occupation_id
                                                                  AND 0 = Eo.is_deleted
                      LEFT JOIN       Capspay.Hg_Schedule_Occupation so ON Eo.schedule_occupation_id = So.schedule_occupation_id
                                                                           AND 0 = So.is_deleted
                      LEFT JOIN       Capspay.Hg_Schedule_Occupation so2 ON Pcg.schedule_occupation_id = So2.schedule_occupation_id
                                                                            AND 0 = So2.is_deleted
                      LEFT JOIN       Capspay.Hg_Union_Contract uc ON Hgs.union_contract_id = Uc.union_contract_id
                                                                      AND 0 = Uc.is_deleted
                      LEFT JOIN       Capspay.Hg_Contract cont ON Cont.contract_id = Uc.contract_id
                                                                  AND 0 = Cont.is_deleted
                      LEFT OUTER JOIN Capspay.Su_Paytype_Mapping sugm ON Sugm.gross_mapping_id = (SELECT Gm.gross_mapping_id
                                                                                                  FROM   Capspay.Su_Paytype_Mapping gm
                                                                                                  WHERE  Gm.g_mult = Pcg.multiplier
                                                                                                         AND Gm.is_deleted = 0
                                                                                                         AND (Gm.htg_pay_code = '*'
                                                                                                               OR Gm.htg_pay_code = Pcg.pay_type_code)
                                                                                                         AND (Gm.day_number IS NULL
                                                                                                               OR (Gm.day_number = '5'
                                                                                                                   AND tcd.g_work_day_num < 6)
                                                                                                               OR (Gm.day_number = '6'
                                                                                                                   AND tcd.g_work_day_num = 6)
                                                                                                               OR (Gm.day_number = '7'
                                                                                                                   AND tcd.g_work_day_num = 7))
                                                                                                         AND (Gm.work_status_desc IS NULL
                                                                                                               OR Gm.work_status_desc = tcd.work_status)
                                                                                                         AND (Gm.contract_id IS NULL
                                                                                                               OR Gm.contract_id = Cont.contract_id)
                                                                                                         AND (Gm.union_contract_id IS NULL
                                                                                                               OR Gm.union_contract_id = Uc.union_contract_id)
                                                                                                         AND (Gm.schedule_id IS NULL
                                                                                                               OR Gm.schedule_id = Hgs.schedule_id)
                                                                                                         AND (Gm.schedule_occupation_id IS NULL
                                                                                                               OR Gm.schedule_occupation_id = So.schedule_occupation_id)
                                                                                                         AND (Gm.incl_gold_hrs_in_weekly_gty IS NULL
                                                                                                               OR Gm.incl_gold_hrs_in_weekly_gty <= ' '
                                                                                                               OR (Gm.incl_gold_hrs_in_weekly_gty = 'Y'
                                                                                                                   AND Cl_Client.incl_gold_hrs_in_weekly_gty = 1)
                                                                                                               OR (Gm.incl_gold_hrs_in_weekly_gty = 'N'
                                                                                                                   AND Cl_Client.incl_gold_hrs_in_weekly_gty = 0))
                                                                                                  ORDER  BY
                                                                                                   CASE
                                                                                                     WHEN Gm.htg_pay_code != '*' THEN
                                                                                                       Gm.not_null_count + 2000000
                                                                                                     ELSE
                                                                                                       Gm.not_null_count
                                                                                                   END DESC,
                                                                                                   Gm.sort_order DESC
                                                                                                 Offset 0 Rows
                                                                                                 FETCH Next 1 Rows Only
                                                                                                 )
                      WHERE           Tch.batch_id = @P_Batch_Id
                                      AND Tch.timecard_type_id = '5'
                                      AND Tch.is_deleted = 0
                      GROUP           BY
                        Pcg.timecard_header_id,
                        tcd.g_grid_index,
                        Pcg.work_start_date,
                        Pcg.pay_rate,
                        Eo.rate_units,
                        tcd.g_work_day_num,
                        Loc.loc_state,
                        loc.location_id,
                        So2.occ_code,
                        Pcg.occ_code,
                        So2.description,
                        Pcg.occ_desc,
                        Pcg.tk1_val,
                        tchtk.tk1_val,
                        Pcg.tk2_val,
                        tchtk.tk2_val,
                        Pcg.tk3_val,
                        tchtk.tk3_val,
                        Pcg.tk4_val,
                        tchtk.tk4_val,
                        Pcg.tk5_val,
                        tchtk.tk5_val,
                        Pcg.pay_type_code,
                        Pcg.calc_rate,
                        Sugm.pay_type_code,
                        Sugm.sort_order,
                        Pcg.multiplier
                      UNION
                      SELECT     e.timecard_header_id,
                                 99 AS G_grid_index,
                                 expense_date AS G_date,
                                 NULL AS Pay_rate,
                                 Eo.rate_units,
                                 99 AS G_work_day_num,
                                 Loc.location_id,
                                 Loc.loc_state,
                                 concat((isnull(concat(So.occ_code, '-'), '')), isnull(So.description, '')) AS Occ_description,
                                 concat(COALESCE(E.tk1_val, tchtk.tk1_val, ''), CASE
                                                                                  WHEN COALESCE(E.tk2_val, tchtk.tk2_val) > '' THEN
                                                                                    concat('.', COALESCE(E.tk2_val, tchtk.tk2_val))
                                                                                  ELSE
                                                                                    ''
                                                                                END, CASE
                                                                                       WHEN COALESCE(E.tk3_val, tchtk.tk3_val) > '' THEN
                                                                                         concat('.', COALESCE(E.tk3_val, tchtk.tk3_val))
                                                                                       ELSE
                                                                                         ''
                                                                                     END, CASE
                                                                                            WHEN COALESCE(E.tk4_val, tchtk.tk4_val) > '' THEN
                                                                                              concat('.', COALESCE(E.tk4_val, tchtk.tk4_val))
                                                                                            ELSE
                                                                                              ''
                                                                                          END, CASE
                                                                                                 WHEN COALESCE(E.tk5_val, tchtk.tk5_val) > '' THEN
                                                                                                   concat('.', COALESCE(E.tk5_val, tchtk.tk5_val))
                                                                                                 ELSE
                                                                                                   ''
                                                                                               END) AS Aicp_code,
                                 concat(Ed.expense_code, (isnull(concat(' - ', Ed.am_pay_code), ''))) AS Payment_type,
                                 E.expense_rate AS G_calc_pay_rate,
                                 NULL AS G_mult,
                                 e.expense_quantity AS Pay_units,
                                 0 AS Cum_units,
                                 100000 AS Sortorder,
                                 SUM(isnull(E.expense_amount, 0)) AS G_gross
                      FROM       Capspay.Tc_Timecard_Header tch
                      LEFT JOIN  Capspay.Tc_Timecard_Header_Tk tchtk ON tchtk.timecard_header_id = tch.timecard_header_id
                                                                        AND tchtk.is_deleted = 0
                      INNER JOIN Capspay.Tc_Expense e ON Tch.timecard_header_id = E.timecard_header_id
                                                         AND 0 = E.is_deleted
                      INNER JOIN Capspay.As_Expense_Definition ed ON E.expense_definition_id = Ed.expense_definition_id
                      LEFT JOIN  Capspay.Su_Location loc ON E.location_id = Loc.location_id
                                                            AND 0 = Loc.is_deleted
                      LEFT JOIN  Capspay.Em_Occupation eo ON Tch.occupation_id = Eo.occupation_id
                                                             AND 0 = Eo.is_deleted
                      LEFT JOIN  Capspay.Hg_Schedule_Occupation so ON Eo.schedule_occupation_id = So.schedule_occupation_id
                                                                      AND 0 = So.is_deleted
                      WHERE      Tch.batch_id = @P_Batch_Id
                                 AND E.is_deleted = 0
                      GROUP      BY
                        E.timecard_header_id,
                        Ed.expense_code,
                        Eo.rate_units,
                        Loc.loc_state,
                        e.expense_date,
                        Loc.location_id,
                        So.occ_code,
                        So.description,
                        E.tk1_val,
                        tchtk.tk1_val,
                        E.tk2_val,
                        tchtk.tk2_val,
                        E.tk3_val,
                        tchtk.tk3_val,
                        E.tk4_val,
                        tchtk.tk4_val,
                        E.tk5_val,
                        tchtk.tk5_val,
                        Ed.expense_code,
                        Ed.am_pay_code,
                        E.expense_rate,
                        e.expense_quantity
                      UNION
                      SELECT          O.timecard_header_id,
                                      COALESCE(Td.g_grid_index, 99) AS G_grid_index,
                                      COALESCE(Td.g_date, other_pay_date) AS G_date,
                                      O.other_pay_rate AS Pay_rate,
                                      Eo.rate_units,
                                      COALESCE(Td.g_work_day_num, 99) AS G_work_day_num,
                                      Loc.location_id,
                                      Loc.loc_state,
                                      concat((isnull(concat(So.occ_code, '-'), '')), isnull(So.description, '')) AS Occ_description,
                                      CASE
                                        WHEN COALESCE(Td.timecard_day_id, 0) != 0 THEN
                                          concat(COALESCE(Td.tk1_val, tchtk.tk1_val, ''), CASE
                                                                                            WHEN COALESCE(Td.tk2_val, tchtk.tk2_val) > '' THEN
                                                                                              concat('.', COALESCE(Td.tk2_val, tchtk.tk2_val))
                                                                                            ELSE
                                                                                              ''
                                                                                          END, CASE
                                                                                                 WHEN COALESCE(Td.tk3_val, tchtk.tk3_val) > '' THEN
                                                                                                   concat('.', COALESCE(Td.tk3_val, tchtk.tk3_val))
                                                                                                 ELSE
                                                                                                   ''
                                                                                               END, CASE
                                                                                                      WHEN COALESCE(Td.tk4_val, tchtk.tk4_val) > '' THEN
                                                                                                        concat('.', COALESCE(Td.tk4_val, tchtk.tk4_val))
                                                                                                      ELSE
                                                                                                        ''
                                                                                                    END, CASE
                                                                                                           WHEN COALESCE(Td.tk5_val, tchtk.tk5_val) > '' THEN
                                                                                                             concat('.', COALESCE(Td.tk5_val, tchtk.tk5_val))
                                                                                                           ELSE
                                                                                                             ''
                                                                                                         END)
                                        ELSE
                                          concat(COALESCE(O.tk1_val, tchtk.tk1_val, ''), CASE
                                                                                           WHEN COALESCE(O.tk2_val, tchtk.tk2_val) > '' THEN
                                                                                             concat('.', COALESCE(O.tk2_val, tchtk.tk2_val))
                                                                                           ELSE
                                                                                             ''
                                                                                         END, CASE
                                                                                                WHEN COALESCE(O.tk3_val, tchtk.tk3_val) > '' THEN
                                                                                                  concat('.', COALESCE(O.tk3_val, tchtk.tk3_val))
                                                                                                ELSE
                                                                                                  ''
                                                                                              END, CASE
                                                                                                     WHEN COALESCE(O.tk4_val, tchtk.tk4_val) > '' THEN
                                                                                                       concat('.', COALESCE(O.tk4_val, tchtk.tk4_val))
                                                                                                     ELSE
                                                                                                       ''
                                                                                                   END, CASE
                                                                                                          WHEN COALESCE(O.tk5_val, tchtk.tk5_val) > '' THEN
                                                                                                            concat('.', COALESCE(O.tk5_val, tchtk.tk5_val))
                                                                                                          ELSE
                                                                                                            ''
                                                                                                        END)
                                      END AS Aicp_code,
                                      concat(Ed.other_pay_code, (isnull(concat(' - ', Ed.am_pay_code), ''))) AS Payment_type,
                                      O.other_pay_rate AS G_calc_pay_rate,
                                      NULL AS G_mult,
                                      other_pay_quantity AS Pay_units,
                                      0 AS Cum_units,
                                      4000 + Ed.am_pay_code AS Sortorder,
                                      SUM(isnull(O.other_pay_total_gross, 0)) AS G_gross
                      FROM            Capspay.Tc_Timecard_Header tch
                      LEFT JOIN       Capspay.Tc_Timecard_Header_Tk tchtk ON tchtk.timecard_header_id = tch.timecard_header_id
                                                                             AND tchtk.is_deleted = 0
                      INNER JOIN      Capspay.Tc_Other_Pay o ON Tch.timecard_header_id = O.timecard_header_id
                                                                AND 0 = O.is_deleted
                      INNER JOIN      Capspay.As_Other_Pay_Definition ed ON O.other_pay_definition_id = Ed.other_pay_definition_id
                      LEFT OUTER JOIN Capspay.Tc_Timecard_Day td ON O.timecard_day_id = Td.timecard_day_id
                                                                    AND 0 = Td.is_deleted
                      LEFT JOIN       Capspay.Su_Location loc ON Tch.location_id = Loc.location_id
                                                                 AND 0 = Loc.is_deleted
                      LEFT JOIN       Capspay.Em_Occupation eo ON Tch.occupation_id = Eo.occupation_id
                                                                  AND 0 = Eo.is_deleted
                      LEFT JOIN       Capspay.Hg_Schedule_Occupation so ON Eo.schedule_occupation_id = So.schedule_occupation_id
                                                                           AND 0 = So.is_deleted
                      WHERE           Tch.batch_id = @P_Batch_Id
                                      AND O.is_deleted = 0
                      GROUP           BY
                        Td.g_grid_index,
                        O.timecard_header_id,
                        Td.g_date,
                        o.other_pay_date,
                        O.other_pay_rate,
                        Ed.other_pay_code,
                        Eo.rate_units,
                        Loc.loc_state,
                        Td.g_work_day_num,
                        Loc.location_id,
                        So.occ_code,
                        So.description,
                        Td.timecard_day_id,
                        Td.tk1_val,
                        Tchtk.tk1_val,
                        Td.tk2_val,
                        Tchtk.tk2_val,
                        Td.tk3_val,
                        tchtk.tk3_val,
                        Td.tk4_val,
                        tchtk.tk4_val,
                        Td.tk5_val,
                        tchtk.tk5_val,
                        O.tk1_val,
                        O.tk2_val,
                        O.tk3_val,
                        O.tk4_val,
                        O.tk5_val,
                        Ed.other_pay_code,
                        Ed.am_pay_code,
                        o.other_pay_quantity)Pay ON Tch.timecard_header_id = Pay.timecard_header_id
          LEFT JOIN  Capspay.Su_Location Loc ON Pay.location_id = Loc.location_id
                                                AND 0 = Loc.is_deleted
          LEFT JOIN  Capspay.Su_Text Txt ON Txt.parent_key = Tch.timecard_header_id
                                            AND Txt.parent_table = 'TCH'
                                            AND Txt.is_deleted = 0
          WHERE      B.batch_id = @P_Batch_Id
                     AND (Tch.is_flagged = @P_Only_Flagged
                           OR isnull(@P_Only_Flagged, 0) = 0)
                     AND Tch.is_deleted = 0
          ORDER      BY
            employeename,
            Pay.timecard_header_id,
            Pay.g_date,
            Pay.sortorder,
            Pay.g_grid_index,
            Pay.g_mult;
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

Go 
