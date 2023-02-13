SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_get_timecard_details_list] @P_Timecard_Header_Id BIGINT,
                                                           @P_Is_Client_User     BIT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      SELECT *
      INTO   #tmp_details
      FROM   (SELECT          Tcd.timecard_header_id,
							  tcd.Timecard_Day_Id,
                              Tcd.g_grid_index,
                              Tcd.g_date,
                              Tcd.pay_rate AS Pay_rate,
                              Occ.rate_units,
                              Tcd.g_work_day_num,
                              Tcd.location_id AS Location_id,
                              Loc.loc_state,
                              concat((isnull(concat(Sched_occ2.occ_code, '-'), '')), isnull(COALESCE(Sched_occ2.description, Sched_occ.[description]), '')) AS Td_occ_description,
                              concat(COALESCE(Tcg.tk1_val, Tcd.tk1_val, Tch_tk.tk1_val, ''), CASE
                                                                                               WHEN COALESCE(Tcg.tk2_val, Tcd.tk2_val, Tch_tk.tk2_val) > '' THEN
                                                                                                 concat('.', COALESCE(Tcg.tk2_val, Tcd.tk2_val, Tch_tk.tk2_val))
                                                                                               ELSE
                                                                                                 ''
                                                                                             END, CASE
                                                                                                    WHEN COALESCE(Tcg.tk3_val, Tcd.tk3_val, Tch_tk.tk3_val) > '' THEN
                                                                                                      concat('.', COALESCE(Tcg.tk3_val, Tcd.tk3_val, Tch_tk.tk3_val))
                                                                                                    ELSE
                                                                                                      ''
                                                                                                  END, CASE
                                                                                                         WHEN COALESCE(Tcg.tk4_val, Tcd.tk4_val, Tch_tk.tk4_val) > '' THEN
                                                                                                           concat('.', COALESCE(Tcg.tk4_val, Tcd.tk4_val, Tch_tk.tk4_val))
                                                                                                         ELSE
                                                                                                           ''
                                                                                                       END, CASE
                                                                                                              WHEN COALESCE(Tcg.tk5_val, Tcd.tk5_val, Tch_tk.tk5_val) > '' THEN
                                                                                                                concat('.', COALESCE(Tcg.tk5_val, Tcd.tk5_val, Tch_tk.tk5_val))
                                                                                                              ELSE
                                                                                                                ''
                                                                                                            END, CASE
                                                                                                                   WHEN COALESCE(Tcg.tk6_val, Tcd.tk6_val, Tch_tk.tk6_val) > '' THEN
                                                                                                                     concat('.', COALESCE(Tcg.tk6_val, Tcd.tk6_val, Tch_tk.tk6_val))
                                                                                                                   ELSE
                                                                                                                     ''
                                                                                                                 END, CASE
                                                                                                                        WHEN COALESCE(Tcg.tk7_val, Tcd.tk7_val, Tch_tk.tk7_val) > '' THEN
                                                                                                                          concat('.', COALESCE(Tcg.tk7_val, Tcd.tk7_val, Tch_tk.tk7_val))
                                                                                                                        ELSE
                                                                                                                          ''
                                                                                                                      END, CASE
                                                                                                                             WHEN COALESCE(Tcg.tk8_val, Tcd.tk8_val, Tch_tk.tk8_val) > '' THEN
                                                                                                                               concat('.', COALESCE(Tcg.tk8_val, Tcd.tk8_val, Tch_tk.tk8_val))
                                                                                                                             ELSE
                                                                                                                               ''
                                                                                                                           END, CASE
                                                                                                                                  WHEN COALESCE(Tcg.tk9_val, Tcd.tk9_val, Tch_tk.tk9_val) > '' THEN
                                                                                                                                    concat('.', COALESCE(Tcg.tk9_val, Tcd.tk9_val, Tch_tk.tk9_val))
                                                                                                                                  ELSE
                                                                                                                                    ''
                                                                                                                                END,
                              CASE
                                WHEN COALESCE(Tcg.tk10_val, Tcd.tk10_val, Tch_tk.tk10_val) > '' THEN
                                  concat('.', COALESCE(Tcg.tk10_val, Tcd.tk10_val, Tch_tk.tk10_val))
                                ELSE
                                  ''
                              END) AS Aicp_code,
                              concat(isnull(concat(Tcg.pay_type_code, ' - '), ''), Tcg.pay_type) AS Payment_type,
                              Tcg.g_calc_pay_rate,
                              CASE
                                WHEN Tcg.g_mult > 4000 THEN
                                  '1.00X'
                                ELSE
                                  concat(CONVERT(VARCHAR, ROUND(CAST(CAST(Tcg.g_mult AS FLOAT) / 100 AS DECIMAL(5, 2)), 2)), 'X')
                              END AS G_mult,
                              CASE
                                WHEN isnull(Tcg.pay_type_code, '') = 'MP' THEN
                                  isnull(g_mp1units, 0) + isnull(g_mp2units, 0)
                                ELSE
                                  isnull(g_hours, 0)
                              END AS Pay_units,
                              isnull(Tcg.g_mp1units, 0) AS Mp1_units,
                              isnull(Tcg.g_mp2units, 0) AS Mp2_units,
                              CASE
                                WHEN isnull(Tcg.pay_type_code, '') LIKE 'FR-%' THEN
                                  '1.00'
                                ELSE
                                  isnull(g_hours, 0)
                              END AS Cum_units,
                              Tcg.pay_type AS Sortorder,
                              Tcg.g_gross AS G_gross
              FROM            Capspay.Tc_Timecard_Header tch
              INNER JOIN      Capspay.Pa_Batch pb ON Tch.batch_id = Pb.batch_id
                                                     AND 0 = Pb.is_deleted
              INNER JOIN      Capspay.Cl_Project proj ON Pb.project_id = Proj.project_id
                                                         AND 0 = Proj.is_deleted
              INNER JOIN      Capspay.Cl_Client cl ON Proj.client_id = Cl.client_id
                                                      AND 0 = Cl.is_deleted
              INNER JOIN      Capspay.Tc_Timecard_Day tcd ON Tch.timecard_header_id = Tcd.timecard_header_id
                                                             AND 0 = Tcd.is_deleted
              INNER JOIN      CapsPay.vw_tc_timecard_gross tcg ON Tcd.timecard_day_id = Tcg.timecard_day_id
                                                               AND Tcg.is_deleted = 0
              INNER JOIN      Capspay.Em_Project_Employee proj_emp ON Tch.project_employee_id = Proj_emp.project_employee_id
                                                                      AND 0 = Proj_emp.is_deleted
              INNER JOIN      Capspay.Hg_Schedule sched ON Proj_emp.schedule_id = Sched.schedule_id
                                                           AND 0 = Sched.is_deleted
              LEFT JOIN       Capspay.Su_Location loc ON Tcd.location_id = Loc.location_id
                                                         AND 0 = Loc.is_deleted
              LEFT JOIN       Capspay.Em_Occupation occ ON Tcd.occupation_id = Occ.occupation_id
                                                           AND 0 = Occ.is_deleted
              LEFT JOIN       Capspay.Hg_Schedule_Occupation sched_occ ON Occ.schedule_occupation_id = Sched_occ.schedule_occupation_id
                                                                          AND 0 = Sched_occ.is_deleted
              LEFT JOIN       Capspay.Hg_Schedule_Occupation sched_occ2 ON Tcg.schedule_occupation_id = Sched_occ2.schedule_occupation_id
                                                                           AND 0 = Sched_occ2.is_deleted
              INNER JOIN      Capspay.Hg_Union_Contract un_cont ON Sched.union_contract_id = Un_cont.union_contract_id
                                                                   AND 0 = Un_cont.is_deleted
              INNER JOIN      Capspay.Hg_Contract cont ON Cont.contract_id = Un_cont.contract_id
                                                          AND 0 = Cont.is_deleted
              LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON Tch_tk.timecard_header_id = Tch.timecard_header_id
                                                                      AND Tch_tk.is_deleted = 0
              WHERE           Tch.timecard_header_id = @P_Timecard_Header_Id
                              AND Tch.is_deleted = 0
                              AND ((0 = @P_Is_Client_User)
                                    OR (Tch.timecard_type_id = 6)
                                    OR (isnull(Tcg.pay_type_code, '') NOT LIKE 'FR-%'))
              UNION ALL
              SELECT          O.timecard_header_id,
			  o.Timecard_Day_Id,
                              COALESCE(Tcd.g_grid_index, 99) AS G_grid_index,
                              COALESCE(Tcd.g_date, other_pay_date) AS G_date,
                              O.other_pay_rate AS Pay_rate,
                              Occ.rate_units,
                              COALESCE(Tcd.g_work_day_num, 99) AS G_work_day_num,
                              Loc.location_id AS Location_id,
                              Loc.loc_state,
                              concat((isnull(concat(Sched_occ.occ_code, '-'), '')), isnull(Sched_occ.[description], '')) AS Occ_description,
                              concat(COALESCE(O.tk1_val, Tch_tk.tk1_val, ''), CASE
                                                                                WHEN COALESCE(O.tk2_val, Tch_tk.tk2_val) > '' THEN
                                                                                  concat('.', COALESCE(O.tk2_val, Tch_tk.tk2_val))
                                                                                ELSE
                                                                                  ''
                                                                              END, CASE
                                                                                     WHEN COALESCE(O.tk3_val, Tch_tk.tk3_val) > '' THEN
                                                                                       concat('.', COALESCE(O.tk3_val, Tch_tk.tk3_val))
                                                                                     ELSE
                                                                                       ''
                                                                                   END, CASE
                                                                                          WHEN COALESCE(O.tk4_val, Tch_tk.tk4_val) > '' THEN
                                                                                            concat('.', COALESCE(O.tk4_val, Tch_tk.tk4_val))
                                                                                          ELSE
                                                                                            ''
                                                                                        END, CASE
                                                                                               WHEN COALESCE(O.tk5_val, Tch_tk.tk5_val) > '' THEN
                                                                                                 concat('.', COALESCE(O.tk5_val, Tch_tk.tk5_val))
                                                                                               ELSE
                                                                                                 ''
                                                                                             END, CASE
                                                                                                    WHEN COALESCE(O.tk6_val, Tch_tk.tk6_val) > '' THEN
                                                                                                      concat('.', COALESCE(O.tk6_val, Tch_tk.tk6_val))
                                                                                                    ELSE
                                                                                                      ''
                                                                                                  END, CASE
                                                                                                         WHEN COALESCE(O.tk7_val, Tch_tk.tk7_val) > '' THEN
                                                                                                           concat('.', COALESCE(O.tk7_val, Tch_tk.tk7_val))
                                                                                                         ELSE
                                                                                                           ''
                                                                                                       END, CASE
                                                                                                              WHEN COALESCE(O.tk8_val, Tch_tk.tk8_val) > '' THEN
                                                                                                                concat('.', COALESCE(O.tk8_val, Tch_tk.tk8_val))
                                                                                                              ELSE
                                                                                                                ''
                                                                                                            END, CASE
                                                                                                                   WHEN COALESCE(O.tk9_val, Tch_tk.tk9_val) > '' THEN
                                                                                                                     concat('.', COALESCE(O.tk9_val, Tch_tk.tk9_val))
                                                                                                                   ELSE
                                                                                                                     ''
                                                                                                                 END, CASE
                                                                                                                        WHEN COALESCE(O.tk10_val, Tch_tk.tk10_val) > '' THEN
                                                                                                                          concat('.', COALESCE(O.tk10_val, Tch_tk.tk10_val))
                                                                                                                        ELSE
                                                                                                                          ''
                                                                                                                      END) AS Aicp_code,
                              concat(Other_pay_def.other_pay_code, (isnull(concat(' - ', Other_pay_def.am_pay_code), ''))) AS Payment_type,
                              CASE
                                WHEN Other_pay_def.is_pay_using_occ_scale_rate = 0 THEN
                                  CONVERT(DECIMAL(20, 6), O.other_pay_rate)
                                ELSE
                                  Tch.pay_rate
                              END AS G_calc_pay_rate,
                              CASE
                                WHEN Other_pay_def.is_pay_using_occ_scale_rate = 0 THEN
                                  '1.00X'
                                ELSE
                                  concat(CAST(ROUND(Other_pay_def.scale_rate, 2) AS CHAR(10)), 'X')
                              END AS G_mult,
                              other_pay_quantity AS Pay_units,
                              0 AS Mp1_units,
                              0 AS Mp2_units,
                              CAST(CASE
                                     WHEN Tch.timecard_type_id = 6 THEN
                                       ROUND(isnull(other_pay_quantity, 0), 2)
                                     ELSE
                                       0
                                   END AS NVARCHAR) AS Cum_units,
                              concat(4000, Other_pay_def.am_pay_code) AS Sortorder,
                              CONVERT(DECIMAL(20, 6), isnull(O.other_pay_total_gross, 0)) AS G_gross
              FROM            Capspay.Tc_Timecard_Header tch
              INNER JOIN      CapsPay.vw_Tc_Other_Pay o ON Tch.timecard_header_id = O.timecard_header_id
                                                        AND 0 = O.is_deleted
              INNER JOIN      Capspay.As_Other_Pay_Definition other_pay_def ON O.other_pay_definition_id = Other_pay_def.other_pay_definition_id
              LEFT OUTER JOIN Capspay.Tc_Timecard_Day tcd ON O.timecard_day_id = Tcd.timecard_day_id
                                                             AND 0 = Tcd.is_deleted
              LEFT JOIN       Capspay.Su_Location loc ON Tch.location_id = Loc.location_id
                                                         AND 0 = Loc.is_deleted
              LEFT JOIN       Capspay.Em_Occupation occ ON Tch.occupation_id = Occ.occupation_id
                                                           AND 0 = Occ.is_deleted
              LEFT JOIN       Capspay.Hg_Schedule_Occupation sched_occ ON Occ.schedule_occupation_id = Sched_occ.schedule_occupation_id
                                                                          AND 0 = Sched_occ.is_deleted
              LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON Tch_tk.timecard_header_id = Tch.timecard_header_id
                                                                      AND Tch_tk.is_deleted = 0
              WHERE           Tch.timecard_header_id = @P_Timecard_Header_Id
                              AND O.is_deleted = 0) AS A;

      WITH Alternative_day_flag(g_date,Timecard_Day_Id, iscolor)
           AS (SELECT g_date,A.Timecard_Day_Id,
                      A.rownum%2 AS Iscolor
               FROM   (SELECT g_date,
                              row_number()
                                OVER(
                                  ORDER BY g_date) AS Rownum,
								  Timecard_Day_Id
                       FROM   (SELECT DISTINCT
                                      g_date,Timecard_Day_Id
                               FROM   Capspay.Tc_Timecard_Day
                               WHERE  timecard_header_id = @P_Timecard_Header_Id
                                      AND is_deleted = 0) AS A) AS A)
      -- Results
      SELECT [date],
             iif(paytypecode LIKE 'MP%', concat(CONVERT(VARCHAR, Result.mp1_units), '/', CONVERT(VARCHAR, Result.mp2_units)), CONVERT(VARCHAR, [hours])) AS [hours],
             multiplier,
             hourlyPayRate,
             payTypeCode,
             costCode,
             gross,
             workState,
             jobTitle,
             sortOrder,
             isColor,
			 Result.timecardHeaderId,
			 Result.timecardDayId
      FROM   (SELECT     concat(format(Pay.g_date, 'MM/dd'), ' - (', Pay.g_work_day_num, ')') AS Date,
                         SUM(mp1_units) AS Mp1_units,
                         SUM(mp2_units) AS Mp2_units,
                         SUM(Pay.cum_units) AS Hours,
                         Pay.g_mult AS Multiplier,
                         Pay.g_calc_pay_rate AS Hourlypayrate,
                         Pay.payment_type AS Paytypecode,
                         Pay.aicp_code AS Costcode,
                         SUM(Pay.g_gross) AS Gross,
                         Pay.loc_state AS Workstate,
                         Pay.td_occ_description AS Jobtitle,
                         Pay.sortorder,
                         Alternative_Day_Flag.iscolor,
                         Pay.g_grid_index,
                         Pay.g_date,
                         Pay.g_mult,
                         Pay.aicp_code,
						 pay.Timecard_Header_Id AS timecardHeaderId,
						 pay.Timecard_Day_Id AS timecardDayId
              FROM       #tmp_details pay
              LEFT JOIN  Capspay.Su_Location loc ON Pay.location_id = Loc.location_id
              INNER JOIN Alternative_day_flag AS Alternative_day_flag ON Alternative_Day_Flag.g_date = Pay.g_date
			  AND Alternative_day_flag.Timecard_Day_Id=pay.Timecard_Day_Id
              WHERE      pay.timecard_header_id = @P_Timecard_Header_Id
              GROUP      BY
               concat(format(Pay.g_date, 'MM/dd'), ' - (', Pay.g_work_day_num, ')'),
               Pay.g_mult,
               Pay.g_calc_pay_rate,
               Pay.payment_type,
               Pay.aicp_code,
               Pay.loc_state,
               Pay.td_occ_description,
               Pay.sortorder,
               Alternative_Day_Flag.iscolor,
               Pay.g_grid_index,
               Pay.g_date,
               Pay.g_mult,
               Pay.aicp_code,
			   pay.Timecard_Header_Id,
			   pay.Timecard_Day_Id
              HAVING
               SUM(Pay.g_gross) != 0) AS Result
      WHERE  Result.gross > 0
      ORDER  BY
        g_grid_index,
        g_date,
        sortorder,
        g_mult,
        paytypecode DESC,
        aicp_code;
  END 


GO
