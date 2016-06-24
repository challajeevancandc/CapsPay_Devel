CREATE PROCEDURE [CapsPay].[usp_get_timecard_details_list] @P_Timecard_Header_Id BIGINT,
                                                          @P_Is_Client_User     BIT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      SELECT *
      INTO   #tmp_details
      FROM   (SELECT          Tcd.Timecard_header_id,
                              Tcd.G_grid_index,
                              Tcd.G_date,
                              Tcd.Pay_rate AS Pay_rate,
                              Occ.Rate_units,
                              Tcd.G_work_day_num,
                              Tcd.Location_id AS Location_id,
                              Loc.Loc_state,
                              concat((isnull(concat(Sched_occ2.Occ_code, '-'), '')), isnull(COALESCE(Sched_occ2.Description, Sched_occ.[description]), '')) AS Td_occ_description,
                              concat(COALESCE(Tcg.Tk1_val, Tcd.Tk1_val, Tch_tk.Tk1_val, ''), CASE
                                                                                               WHEN COALESCE(Tcg.Tk2_val, Tcd.Tk2_val, Tch_tk.Tk2_val) > '' THEN
                                                                                                 concat('.', COALESCE(Tcg.Tk2_val, Tcd.Tk2_val, Tch_tk.Tk2_val))
                                                                                               ELSE
                                                                                                 ''
                                                                                             END, CASE
                                                                                                    WHEN COALESCE(Tcg.Tk3_val, Tcd.Tk3_val, Tch_tk.Tk3_val) > '' THEN
                                                                                                      concat('.', COALESCE(Tcg.Tk3_val, Tcd.Tk3_val, Tch_tk.Tk3_val))
                                                                                                    ELSE
                                                                                                      ''
                                                                                                  END, CASE
                                                                                                         WHEN COALESCE(Tcg.Tk4_val, Tcd.Tk4_val, Tch_tk.Tk4_val) > '' THEN
                                                                                                           concat('.', COALESCE(Tcg.Tk4_val, Tcd.Tk4_val, Tch_tk.Tk4_val))
                                                                                                         ELSE
                                                                                                           ''
                                                                                                       END, CASE
                                                                                                              WHEN COALESCE(Tcg.Tk5_val, Tcd.Tk5_val, Tch_tk.Tk5_val) > '' THEN
                                                                                                                concat('.', COALESCE(Tcg.Tk5_val, Tcd.Tk5_val, Tch_tk.Tk5_val))
                                                                                                              ELSE
                                                                                                                ''
                                                                                                            END, CASE
                                                                                                                   WHEN COALESCE(Tcg.Tk6_val, Tcd.Tk6_val, Tch_tk.Tk6_val) > '' THEN
                                                                                                                     concat('.', COALESCE(Tcg.Tk6_val, Tcd.Tk6_val, Tch_tk.Tk6_val))
                                                                                                                   ELSE
                                                                                                                     ''
                                                                                                                 END, CASE
                                                                                                                        WHEN COALESCE(Tcg.Tk7_val, Tcd.Tk7_val, Tch_tk.Tk7_val) > '' THEN
                                                                                                                          concat('.', COALESCE(Tcg.Tk7_val, Tcd.Tk7_val, Tch_tk.Tk7_val))
                                                                                                                        ELSE
                                                                                                                          ''
                                                                                                                      END, CASE
                                                                                                                             WHEN COALESCE(Tcg.Tk8_val, Tcd.Tk8_val, Tch_tk.Tk8_val) > '' THEN
                                                                                                                               concat('.', COALESCE(Tcg.Tk8_val, Tcd.Tk8_val, Tch_tk.Tk8_val))
                                                                                                                             ELSE
                                                                                                                               ''
                                                                                                                           END, CASE
                                                                                                                                  WHEN COALESCE(Tcg.Tk9_val, Tcd.Tk9_val, Tch_tk.Tk9_val) > '' THEN
                                                                                                                                    concat('.', COALESCE(Tcg.Tk9_val, Tcd.Tk9_val, Tch_tk.Tk9_val))
                                                                                                                                  ELSE
                                                                                                                                    ''
                                                                                                                                END,
                              CASE
                                WHEN COALESCE(Tcg.Tk10_val, Tcd.Tk10_val, Tch_tk.Tk10_val) > '' THEN
                                  concat('.', COALESCE(Tcg.Tk10_val, Tcd.Tk10_val, Tch_tk.Tk10_val))
                                ELSE
                                  ''
                              END) AS Aicp_code,
                              concat(isnull(concat(Tcg.Pay_type_code, ' - '), ''), Tcg.Pay_type) AS Payment_type,
                              Tcg.G_calc_pay_rate,
                              CASE
                                WHEN Tcg.G_mult > 4000 THEN
                                  '1.00X'
                                ELSE
                                  concat(CONVERT(VARCHAR, ROUND(CAST(CAST(Tcg.G_mult AS FLOAT) / 100 AS DECIMAL(5, 2)), 2)), 'X')
                              END AS G_mult,
                              CASE
                                WHEN isnull(Tcg.Pay_type_code, '') = 'MP' THEN
                                  isnull(G_mp1units, 0) + isnull(G_mp2units, 0)
                                ELSE
                                  isnull(G_hours, 0)
                              END AS Pay_units,
                              isnull(Tcg.G_mp1units, 0) AS Mp1_units,
                              isnull(Tcg.G_mp2units, 0) AS Mp2_units,
                              CASE
                                WHEN isnull(Tcg.Pay_type_code, '') LIKE 'FR-%' THEN
                                  '1.00'
                                ELSE
                                  isnull(G_hours, 0)
                              END AS Cum_units,
                              Tcg.Pay_type AS Sortorder,
                              Tcg.G_gross AS G_gross
              FROM            Capspay.Tc_timecard_header tch
              INNER JOIN      Capspay.Pa_batch pb ON Tch.Batch_id = Pb.Batch_id
                                                     AND 0 = Pb.Is_deleted
              INNER JOIN      Capspay.Cl_project proj ON Pb.Project_id = Proj.Project_id
                                                         AND 0 = Proj.Is_deleted
              INNER JOIN      Capspay.Cl_client cl ON Proj.Client_id = Cl.Client_id
                                                      AND 0 = Cl.Is_deleted
              INNER JOIN      Capspay.Tc_timecard_day tcd ON Tch.Timecard_header_id = Tcd.Timecard_header_id
                                                             AND 0 = Tcd.Is_deleted
              INNER JOIN      Capspay.Tc_timecard_gross tcg ON Tcd.Timecard_day_id = Tcg.Timecard_day_id
                                                               AND Tcg.Is_deleted = 0
              INNER JOIN      Capspay.Em_project_employee proj_emp ON Tch.Project_employee_id = Proj_emp.Project_employee_id
                                                                      AND 0 = Proj_emp.Is_deleted
              INNER JOIN      Capspay.Hg_schedule sched ON Proj_emp.Schedule_id = Sched.Schedule_id
                                                           AND 0 = Sched.Is_deleted
              LEFT JOIN       Capspay.Su_location loc ON Tcd.Location_id = Loc.Location_id
                                                         AND 0 = Loc.Is_deleted
              LEFT JOIN       Capspay.Em_occupation occ ON Tcd.Occupation_id = Occ.Occupation_id
                                                           AND 0 = Occ.Is_deleted
              LEFT JOIN       Capspay.Hg_schedule_occupation sched_occ ON Occ.Schedule_occupation_id = Sched_occ.Schedule_occupation_id
                                                                          AND 0 = Sched_occ.Is_deleted
              LEFT JOIN       Capspay.Hg_schedule_occupation sched_occ2 ON Tcg.Schedule_occupation_id = Sched_occ2.Schedule_occupation_id
                                                                           AND 0 = Sched_occ2.Is_deleted
              INNER JOIN      Capspay.Hg_union_contract un_cont ON Sched.Union_contract_id = Un_cont.Union_contract_id
                                                                   AND 0 = Un_cont.Is_deleted
              INNER JOIN      Capspay.Hg_contract cont ON Cont.Contract_id = Un_cont.Contract_id
                                                          AND 0 = Cont.Is_deleted
              LEFT OUTER JOIN Capspay.Tc_timecard_header_tk tch_tk ON Tch_tk.Timecard_header_id = Tch.Timecard_header_id
                                                                      AND Tch_tk.Is_deleted = 0
              WHERE           Tch.Timecard_header_id = @P_Timecard_Header_Id
                              AND Tch.Is_deleted = 0
                              AND ((0 = @P_Is_Client_User)
                                    OR (Tch.Timecard_type_id = 6)
                                    OR (isnull(Tcg.Pay_type_code, '') NOT LIKE 'FR-%'))
              UNION ALL
              SELECT          O.Timecard_header_id,
                              COALESCE(Tcd.G_grid_index, 99) AS G_grid_index,
                              COALESCE(Tcd.G_date, Other_pay_date) AS G_date,
                              O.Other_pay_rate AS Pay_rate,
                              Occ.Rate_units,
                              COALESCE(Tcd.G_work_day_num, 99) AS G_work_day_num,
                              Loc.Location_id AS Location_id,
                              Loc.Loc_state,
                              concat((isnull(concat(Sched_occ.Occ_code, '-'), '')), isnull(Sched_occ.[description], '')) AS Occ_description,
                              concat(COALESCE(O.Tk1_val, Tch_tk.Tk1_val, ''), CASE
                                                                                WHEN COALESCE(O.Tk2_val, Tch_tk.Tk2_val) > '' THEN
                                                                                  concat('.', COALESCE(O.Tk2_val, Tch_tk.Tk2_val))
                                                                                ELSE
                                                                                  ''
                                                                              END, CASE
                                                                                     WHEN COALESCE(O.Tk3_val, Tch_tk.Tk3_val) > '' THEN
                                                                                       concat('.', COALESCE(O.Tk3_val, Tch_tk.Tk3_val))
                                                                                     ELSE
                                                                                       ''
                                                                                   END, CASE
                                                                                          WHEN COALESCE(O.Tk4_val, Tch_tk.Tk4_val) > '' THEN
                                                                                            concat('.', COALESCE(O.Tk4_val, Tch_tk.Tk4_val))
                                                                                          ELSE
                                                                                            ''
                                                                                        END, CASE
                                                                                               WHEN COALESCE(O.Tk5_val, Tch_tk.Tk5_val) > '' THEN
                                                                                                 concat('.', COALESCE(O.Tk5_val, Tch_tk.Tk5_val))
                                                                                               ELSE
                                                                                                 ''
                                                                                             END, CASE
                                                                                                    WHEN COALESCE(O.Tk6_val, Tch_tk.Tk6_val) > '' THEN
                                                                                                      concat('.', COALESCE(O.Tk6_val, Tch_tk.Tk6_val))
                                                                                                    ELSE
                                                                                                      ''
                                                                                                  END, CASE
                                                                                                         WHEN COALESCE(O.Tk7_val, Tch_tk.Tk7_val) > '' THEN
                                                                                                           concat('.', COALESCE(O.Tk7_val, Tch_tk.Tk7_val))
                                                                                                         ELSE
                                                                                                           ''
                                                                                                       END, CASE
                                                                                                              WHEN COALESCE(O.Tk8_val, Tch_tk.Tk8_val) > '' THEN
                                                                                                                concat('.', COALESCE(O.Tk8_val, Tch_tk.Tk8_val))
                                                                                                              ELSE
                                                                                                                ''
                                                                                                            END, CASE
                                                                                                                   WHEN COALESCE(O.Tk9_val, Tch_tk.Tk9_val) > '' THEN
                                                                                                                     concat('.', COALESCE(O.Tk9_val, Tch_tk.Tk9_val))
                                                                                                                   ELSE
                                                                                                                     ''
                                                                                                                 END, CASE
                                                                                                                        WHEN COALESCE(O.Tk10_val, Tch_tk.Tk10_val) > '' THEN
                                                                                                                          concat('.', COALESCE(O.Tk10_val, Tch_tk.Tk10_val))
                                                                                                                        ELSE
                                                                                                                          ''
                                                                                                                      END) AS Aicp_code,
                              concat(Other_pay_def.Other_pay_code, (isnull(concat(' - ', Other_pay_def.Am_pay_code), ''))) AS Payment_type,
                              CASE
                                WHEN Other_pay_def.Is_pay_using_occ_scale_rate = 0 THEN
                                  CONVERT(DECIMAL(20, 6), O.Other_pay_rate)
                                ELSE
                                  Tch.Pay_rate
                              END AS G_calc_pay_rate,
                              CASE
                                WHEN Other_pay_def.Is_pay_using_occ_scale_rate = 0 THEN
                                  '1.00X'
                                ELSE
                                  concat(CAST(ROUND(Other_pay_def.Scale_rate, 2) AS CHAR(10)), 'X')
                              END AS G_mult,
                              Other_pay_quantity AS Pay_units,
                              0 AS Mp1_units,
                              0 AS Mp2_units,
                              CAST(CASE
                                     WHEN Tch.Timecard_type_id = 6 THEN
                                       ROUND(isnull(Other_pay_quantity, 0), 2)
                                     ELSE
                                       0
                                   END AS NVARCHAR) AS Cum_units,
                              concat(4000, Other_pay_def.Am_pay_code) AS Sortorder,
                              CONVERT(DECIMAL(20, 6), isnull(O.Other_pay_total_gross, 0)) AS G_gross
              FROM            Capspay.Tc_timecard_header tch
              INNER JOIN      Capspay.Tc_other_pay o ON Tch.Timecard_header_id = O.Timecard_header_id
                                                        AND 0 = O.Is_deleted
              INNER JOIN      Capspay.As_other_pay_definition other_pay_def ON O.Other_pay_definition_id = Other_pay_def.Other_pay_definition_id
              LEFT OUTER JOIN Capspay.Tc_timecard_day tcd ON O.Timecard_day_id = Tcd.Timecard_day_id
                                                             AND 0 = Tcd.Is_deleted
              LEFT JOIN       Capspay.Su_location loc ON Tch.Location_id = Loc.Location_id
                                                         AND 0 = Loc.Is_deleted
              LEFT JOIN       Capspay.Em_occupation occ ON Tch.Occupation_id = Occ.Occupation_id
                                                           AND 0 = Occ.Is_deleted
              LEFT JOIN       Capspay.Hg_schedule_occupation sched_occ ON Occ.Schedule_occupation_id = Sched_occ.Schedule_occupation_id
                                                                          AND 0 = Sched_occ.Is_deleted
              LEFT OUTER JOIN Capspay.Tc_timecard_header_tk tch_tk ON Tch_tk.Timecard_header_id = Tch.Timecard_header_id
                                                                      AND Tch_tk.Is_deleted = 0
              WHERE           Tch.Timecard_header_id = @P_Timecard_Header_Id
                              AND O.Is_deleted = 0) AS A;

      WITH Alternative_day_flag(G_date, Iscolor)
           AS (SELECT G_date,
                      A.Rownum%2 AS Iscolor
               FROM   (SELECT G_date,
                              row_number()
                                OVER(
                                  ORDER BY G_date) AS Rownum
                       FROM   (SELECT DISTINCT
                                      G_date
                               FROM   Capspay.Tc_timecard_day
                               WHERE  Timecard_header_id = @P_Timecard_Header_Id
                                      AND Is_deleted = 0) AS A) AS A)
      -- Results
      Select [date],
             Iif(Paytypecode LIKE 'MP%', Concat(Convert(Varchar, Result.Mp1_units), '/', CONVERT(Varchar, Result.Mp2_units)), CONVERT(Varchar, [hours])) AS [Hours],
             Multiplier,
             Hourlypayrate,
             Paytypecode,
             Costcode,
             Gross,
             Workstate,
             Jobtitle,
             Sortorder,
             Iscolor
      FROM   (SELECT     concat(format(Pay.G_date, 'MM/dd'), ' - (', Pay.G_work_day_num, ')') AS Date,
                         SUM(Mp1_units) AS Mp1_units,
                         SUM(Mp2_units) AS Mp2_units,
                         SUM(Pay.Cum_units) AS Hours,
                         Pay.G_mult AS Multiplier,
                         Pay.G_calc_pay_rate AS Hourlypayrate,
                         Pay.Payment_type AS Paytypecode,
                         Pay.Aicp_code AS Costcode,
                         SUM(Pay.G_gross) AS Gross,
                         Pay.Loc_state AS Workstate,
                         Pay.Td_occ_description AS Jobtitle,
                         Pay.Sortorder,
                         Alternative_day_flag.Iscolor,
                         Pay.G_grid_index,
                         Pay.G_date,
                         Pay.G_mult,
                         Pay.Aicp_code
              FROM       Capspay.Tc_timecard_header tch
              INNER JOIN #tmp_details pay ON Tch.Timecard_header_id = Pay.Timecard_header_id
              LEFT JOIN  Capspay.Su_location loc ON Pay.Location_id = Loc.Location_id
              INNER JOIN Alternative_day_flag AS Alternative_day_flag ON Alternative_day_flag.G_date = Pay.G_date
              WHERE      Tch.Timecard_header_id = @P_Timecard_Header_Id
                         AND Tch.Is_deleted = 0
              GROUP      BY
               concat(format(Pay.G_date, 'MM/dd'), ' - (', Pay.G_work_day_num, ')'),
               Pay.G_mult,
               Pay.G_calc_pay_rate,
               Pay.Payment_type,
               Pay.Aicp_code,
               Pay.Loc_state,
               Pay.Td_occ_description,
               Pay.Sortorder,
               Alternative_day_flag.Iscolor,
               Pay.G_grid_index,
               Pay.G_date,
               Pay.G_mult,
               Pay.Aicp_code
			HAVING SUM(Pay.G_gross)!=0) As Result
      WHERE  Result.Gross > 0
      ORDER  BY
        G_grid_index,
        G_date,
        Sortorder,
        G_mult,
        Paytypecode DESC,
        Aicp_code;
  END
