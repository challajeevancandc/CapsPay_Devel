SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_batch_audit] @P_Batch_Id     BIGINT,
                                             @P_Only_Flagged INT
AS
  BEGIN
      BEGIN Try
          IF @P_Batch_Id IS NULL
            RETURN;

          -- exec capspay.usp_batch_audit 78469, 0
		-- exec capspay.usp_batch_audit 78469, 0
          SELECT *
          INTO   #tmp_gross_lines
          FROM   (SELECT        DISTINCT
								tch.timecard_header_id AS Timecard_header_id,
								tcg.timecard_gross_id AS Timecard_gross_id,
								loc.location_id AS Location_id,
								occ.occupation_id AS Occupation_id,
								sched_occ.schedule_occupation_id AS Schedule_occupation_id,
								isnull(tcg.work_start_date, tcd.g_date) AS Work_start_date,
								COALESCE(tcg.pay_rate, tcd.pay_rate, tch.pay_rate) AS pay_rate,
								sched_occ.[description] AS Occ_desc,
								sched_occ.occ_code AS Occ_code,
								COALESCE(tcg.tk1_val, tcd.tk1_val, tch_tk.tk1_val) AS tk1_val,
								COALESCE(tcg.tk2_val, tcd.tk2_val, tch_tk.tk2_val) AS tk2_val,
								COALESCE(tcg.tk3_val, tcd.tk3_val, tch_tk.tk3_val) AS tk3_val,
								COALESCE(tcg.tk4_val, tcd.tk4_val, tch_tk.tk4_val) AS tk4_val,
								COALESCE(tcg.tk5_val, tcd.tk5_val, tch_tk.tk5_val) AS tk5_val,
								tcg.g_mult AS Multiplier,
								tcg.pay_type_code AS Pay_type_code,
								tcg.g_calc_pay_rate AS Calc_rate,
								tcg.g_hours AS pay_units,
								tcg.g_gross AS pay_amount,
								tcg.is_deleted
				FROM            CapsPay.Tc_Timecard_Header tch ( NOLOCK )
				LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ( NOLOCK ) ON tch_tk.timecard_header_id = tch.timecard_header_id
																				   AND tch_tk.is_deleted = 0
				INNER JOIN      CapsPay.Tc_Timecard_Day tcd ( NOLOCK ) ON tch.timecard_header_id = tcd.timecard_header_id
																		  AND tcd.is_deleted = 0
				INNER JOIN      CapsPay.Tc_Timecard_Gross tcg ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
																			AND tcg.is_deleted = 0
				INNER JOIN      Capspay.Em_Occupation occ ( NOLOCK ) ON occ.occupation_id = COALESCE(tcg.occupation_id, tch.occupation_id)
																		AND occ.is_deleted = 0
				INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ( NOLOCK ) ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
																					   AND sched_occ.is_deleted = 0
				LEFT JOIN       Capspay.Cl_Project_Location proj_loc ( NOLOCK ) ON proj_loc.project_location_id = COALESCE(tcg.project_location_id, tcd.project_location_id, tch.project_location_id)
																				   AND proj_loc.is_deleted = 0
				INNER JOIN      Capspay.Su_Location loc ( NOLOCK ) ON loc.location_id = COALESCE(proj_loc.location_id, tcd.location_id)
																	  AND loc.is_deleted = 0
				INNER JOIN      CapsPay.Pa_Batch pb ( NOLOCK ) ON pb.batch_id = tch.batch_id
																  AND pb.is_deleted = 0
				WHERE           pb.batch_id = @P_Batch_Id
								AND tch.is_deleted = 0
				UNION ALL
				SELECT          DISTINCT
								tch.timecard_header_id AS Timecard_header_id,
								tcg.timecard_gross_id AS Timecard_gross_id,
								loc.location_id AS Location_id,
								occ.occupation_id AS Occupation_id,
								sched_occ.schedule_occupation_id AS Schedule_occupation_id,
								tcg.work_start_date AS Work_start_date,
								tcg.pay_rate AS Pay_rate,
								sched_occ.[description] AS Occ_desc,
								sched_occ.occ_code AS Occ_code,
								COALESCE(tcg.tk1_val, tch_tk.tk1_val) AS tk1_val,
								COALESCE(tcg.tk2_val, tch_tk.tk2_val) AS tk2_val,
								COALESCE(tcg.tk3_val, tch_tk.tk3_val) AS tk3_val,
								COALESCE(tcg.tk4_val, tch_tk.tk4_val) AS tk4_val,
								COALESCE(tcg.tk5_val, tch_tk.tk5_val) AS tk5_val,
								tcg.g_mult AS Multiplier,
								tcg.pay_type_code AS Pay_type_code,
								tcg.g_calc_pay_rate AS Calc_rate,
								tcg.g_hours AS pay_units,
								tcg.g_gross AS pay_amount,
								tcg.is_deleted
				FROM            CapsPay.Tc_Timecard_Header tch
				LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ( NOLOCK ) ON tch_tk.timecard_header_id = tch.timecard_header_id
																				   AND tch_tk.is_deleted = 0
				INNER JOIN      CapsPay.Tc_Timecard_Day tcd ON tch.timecard_header_id = tcd.timecard_header_id
															   AND tcd.is_deleted = 0
				INNER JOIN      CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
																 AND tcg.is_deleted = 0
				INNER JOIN      Capspay.Em_Occupation occ ( NOLOCK ) ON occ.occupation_id = COALESCE(tcg.occupation_id, tch.occupation_id)
																		AND occ.is_deleted = 0
				INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ( NOLOCK ) ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
																					   AND sched_occ.is_deleted = 0
				LEFT JOIN       Capspay.Cl_Project_Location proj_loc ( NOLOCK ) ON proj_loc.project_location_id = COALESCE(tcg.project_location_id, tcd.project_location_id, tch.project_location_id)
																				   AND proj_loc.is_deleted = 0
				INNER JOIN      Capspay.Su_Location loc ( NOLOCK ) ON loc.location_id = COALESCE(proj_loc.location_id, tcd.location_id)
																	  AND loc.is_deleted = 0
				INNER JOIN      CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
													   AND pb.is_deleted = 0
				WHERE           pb.batch_id = @P_Batch_Id
								AND tch.is_deleted = 0
								AND tcg.timecard_day_id IS NULL
				UNION ALL
				SELECT          DISTINCT
								tce.timecard_header_id AS Timecard_header_id,
								NULL AS Timecard_gross_id,
								loc.location_id AS Location_id,
								occ.occupation_id AS Occupation_id,
								sched_occ.schedule_occupation_id AS Schedule_occupation_id,
								tce.expense_date AS Work_start_date,
								tce.expense_rate AS Pay_rate,
								sched_occ.[description] AS Occ_desc,
								sched_occ.occ_code AS Occ_code,
								COALESCE(tce.tk1_val, tch_tk.tk1_val) AS tk1_val,
								COALESCE(tce.tk2_val, tch_tk.tk2_val) AS tk2_val,
								COALESCE(tce.tk3_val, tch_tk.tk3_val) AS tk3_val,
								COALESCE(tce.tk4_val, tch_tk.tk4_val) AS tk4_val,
								COALESCE(tce.tk5_val, tch_tk.tk5_val) AS tk5_val,
								100 AS Multiplier,
								exp_def.expense_code AS Pay_type_code,
								tce.expense_rate AS calc_rate,
								tce.expense_quantity AS pay_units,
								tce.expense_amount AS pay_amount,
								tce.is_deleted
				FROM            CapsPay.Tc_Timecard_Header tch
				LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ( NOLOCK ) ON tch_tk.timecard_header_id = tch.timecard_header_id
																				   AND tch_tk.is_deleted = 0
				INNER JOIN      CapsPay.Tc_Expense tce ON tce.timecard_header_id = tch.timecard_header_id
														  AND tce.is_deleted = 0
				INNER JOIN      Capspay.Em_Occupation occ ( NOLOCK ) ON occ.occupation_id = tch.occupation_id
																		AND occ.is_deleted = 0
				INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ( NOLOCK ) ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
																					   AND sched_occ.is_deleted = 0
				LEFT JOIN       Capspay.Cl_Project_Location proj_loc (Nolock) ON proj_loc.project_location_id = isnull(tce.project_location_id, tch.project_location_id)
																				 AND proj_loc.is_deleted = 0
				INNER JOIN      Capspay.Su_Location loc (Nolock) ON loc.location_id = COALESCE(tce.location_id, proj_loc.location_id, tch.location_id)
																	AND loc.is_deleted = 0
				INNER JOIN      Capspay.As_Expense_Definition exp_def ( NOLOCK ) ON exp_def.expense_definition_id = tce.expense_definition_id
																					AND exp_def.is_deleted = 0
				INNER JOIN      CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
													   AND pb.is_deleted = 0
				WHERE           pb.batch_id = @P_Batch_Id
								AND tch.is_deleted = 0
				UNION ALL
				SELECT          DISTINCT
								tco.timecard_header_id AS Timecard_header_id,
								NULL AS Timecard_gross_id,
								loc.location_id AS Location_id,
								occ.occupation_id AS Occupation_id,
								sched_occ.schedule_occupation_id AS Schedule_occupation_id,
								tco.other_pay_date AS Work_start_date,
								tco.other_pay_rate AS Pay_rate,
								sched_occ.[description] AS Occ_desc,
								sched_occ.occ_code AS Occ_code,
								COALESCE(tco.tk1_val, tch_tk.tk1_val) AS tk1_val,
								COALESCE(tco.tk2_val, tch_tk.tk2_val) AS tk2_val,
								COALESCE(tco.tk3_val, tch_tk.tk3_val) AS tk3_val,
								COALESCE(tco.tk4_val, tch_tk.tk4_val) AS tk4_val,
								COALESCE(tco.tk5_val, tch_tk.tk5_val) AS tk5_val,
								100 AS Multiplier,
								other_pay_def.other_pay_code AS Pay_type_code,
								tco.other_pay_rate AS calc_rate,
								tco.other_pay_quantity AS pay_units,
								tco.other_pay_total_gross AS pay_amount,
								tco.is_deleted
				FROM            CapsPay.Tc_Timecard_Header tch
				LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ( NOLOCK ) ON tch_tk.timecard_header_id = tch.timecard_header_id
																				   AND tch_tk.is_deleted = 0
				INNER JOIN      CapsPay.Tc_Other_Pay tco ON tco.timecard_header_id = tch.timecard_header_id
															AND tco.is_deleted = 0
				INNER JOIN      Capspay.Em_Occupation occ ( NOLOCK ) ON occ.occupation_id = tch.occupation_id
																		AND occ.is_deleted = 0
				INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ( NOLOCK ) ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
																					   AND sched_occ.is_deleted = 0
				LEFT JOIN       Capspay.Cl_Project_Location proj_loc (Nolock) ON proj_loc.project_location_id = tch.project_location_id
																				 AND proj_loc.is_deleted = 0
				INNER JOIN      Capspay.Su_Location loc (Nolock) ON loc.location_id = proj_loc.location_id
																	AND loc.is_deleted = 0
				INNER JOIN      Capspay.As_Other_Pay_Definition other_pay_def ( NOLOCK ) ON other_pay_def.other_pay_definition_id = tco.other_pay_definition_id
																							AND other_pay_def.is_deleted = 0
				INNER JOIN      CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
													   AND pb.is_deleted = 0
				WHERE           pb.batch_id = @P_Batch_Id
								AND tch.is_deleted = 0) AS tmp_tcg


          CREATE INDEX Ix_#tmp_gross_lines_timecard_header_id
            ON #tmp_gross_lines(Timecard_header_id)

          SELECT     Tch.Timecard_header_id AS Idtimecard_header,
                     COALESCE(Tch.Is_flagged, 0)
                     --|| COALESCE(tch.calc_error, 0)
                     AS Flagged,
                     C.Client_name,
                     C.Am_customer_num,
                     P.Proj_name,
                     P.Description,
                     P.Am_job_num,
                     B.Batch_id AS Idbatch,
                     B.Batch_type,
                     B.Batch_description,
                     B.Batch_status,
                     B.Pay_date,
                     B.Work_start_date,
                     B.Am_transaction_num,
                     concat((isnull(concat(Ee.Last_name, ', '), '')), isnull(Ee.First_name, '')) AS Employeename,
                     Ee.Ssn,
                     Ee.Is_corp_ind,
                     Pe.Wcomp_type_code,
                     Dept.Department_name AS Am_dept,
                     Ul.Union_id,
                     COALESCE(Uj.Hire_location_code, '') AS Uj_code,
                     COALESCE(Uj.Hire_location_name, '') AS Uj_name,
                     Loc.Location_id AS Idlocation,
                     Loc.Loc_code,
                     Loc.Loc_name,
                     Loc.Loc_state,
                     Eo.Pay_rate,
                     Eo.Rate_units AS Tc_rate_units,
                     Eo.Hourly_pay_rate,
                     Eo.Hourly_ot_rate,
                     Eo.Guarantee_hours,
                     Eo.Guarantee_days,
                     Tch.Start_of_week AS Startofweek,
                     Cont.Contract_name,
                     --Tch.fringe_name,
                     --Tch.occ_code,
                     Pay.Td_occ_description AS Occ_description,
                     Tch.Pay_rate,
                     Tch.Rate_units,
                     Tch.Hourly_pay_rate,
                     Tch.Hourly_ot_rate,
                     Tch.Total_gross,
                     --Tch.Is_Calc_Error AS calc_error,
                     --Pay.g_grid_index,
                     Pay.G_date,
                     Pay.Pay_rate,
                     Pay.Rate_units,
                     Pay.G_work_day_num,
                     Pay.Loc_state,
                     --Pay.td_occ_description,
                     Pay.Aicp_code,
                     Pay.Payment_type,
                     Pay.G_calc_pay_rate,
                     Pay.Pay_units,
                     Pay.Cum_units,
                     Pay.G_gross,
                     Pay.Sortorder,
                     COALESCE(Txt.Comment, '') AS Notestext
          FROM       Capspay.Pa_batch b
          INNER JOIN Capspay.Tc_timecard_header tch ON Tch.Batch_id = B.Batch_id
                                                       AND Tch.Is_deleted = 0
          INNER JOIN Capspay.Cl_project p ON B.Project_id = P.Project_id
                                             AND 0 = P.Is_deleted
          INNER JOIN Capspay.Cl_client c ON P.Client_id = C.Client_id
                                            AND 0 = C.Is_deleted
          INNER JOIN Capspay.Em_project_employee pe ON Tch.Project_employee_id = Pe.Project_employee_id
                                                       AND 0 = Pe.Is_deleted
          LEFT JOIN Capspay.Cl_department dept ON Dept.Department_id = Pe.Department_id
                                                   AND Dept.Is_deleted = 0
          INNER JOIN Capspay.Em_employee ee ON Pe.Employee_id = Ee.Employee_id
                                               AND 0 = Ee.Is_deleted
          INNER JOIN Capspay.Em_occupation eo ON Tch.Occupation_id = Eo.Occupation_id
                                                 AND 0 = Eo.Is_deleted
          LEFT JOIN  Capspay.Su_hire_location uj ON Pe.Hire_location_id = Uj.Hire_location_id
                                                    AND 0 = Uj.Is_deleted
          INNER JOIN Capspay.Hg_schedule hgs ON Pe.Schedule_id = Hgs.Schedule_id
                                                AND 0 = Hgs.Is_deleted
          INNER JOIN Capspay.Hg_union_contract uc ON Hgs.Union_contract_id = Uc.Union_contract_id
                                                     AND 0 = Uc.Is_deleted
          INNER JOIN Capspay.Hg_contract cont ON Cont.Contract_id = Uc.Contract_id
                                                 AND 0 = Cont.Is_deleted
          INNER JOIN Capspay.Ax_union_local ul ON Uc.Union_local_id = Ul.Union_local_id
                                                  AND 0 = Ul.Is_deleted
          INNER JOIN (SELECT          Td.Timecard_header_id,
                                      Td.G_grid_index,
                                      Td.G_date,
                                      Td.Pay_rate,
                                      Eo.Rate_units,
                                      Td.G_work_day_num,
                                      Loc.Location_id,
                                      Loc.Loc_state,
                                      concat((isnull(concat(COALESCE(So2.Occ_code, So.Occ_code), '-'), '')), isnull(COALESCE(So2.Description, So.Description), '')) AS Td_occ_description,
                                      --			CONCAT((ISNULL(CONCAT(COALESCE(td.occ_code,''),'-'),'')), ISNULL(COALESCE(td.occ_description,''),'')) AS td_occ_description,
                                      concat(COALESCE(Tcg.Tk1_val, Td.Tk1_val, Tchtk.Tk1_val, ''), CASE
                                                                                                     WHEN COALESCE(Tcg.Tk2_val, Td.Tk2_val, Tchtk.Tk2_val) > '' THEN
                                                                                                       concat('.', COALESCE(Tcg.Tk2_val, Td.Tk2_val, Tchtk.Tk2_val))
                                                                                                     ELSE
                                                                                                       ''
                                                                                                   END, CASE
                                                                                                          WHEN COALESCE(Tcg.Tk3_val, Td.Tk3_val, Tchtk.Tk3_val) > '' THEN
                                                                                                            concat('.', COALESCE(Tcg.Tk3_val, Td.Tk3_val, Tchtk.Tk3_val))
                                                                                                          ELSE
                                                                                                            ''
                                                                                                        END, CASE
                                                                                                               WHEN COALESCE(Tcg.Tk4_val, Td.Tk4_val, Tchtk.Tk4_val) > '' THEN
                                                                                                                 concat('.', COALESCE(Tcg.Tk4_val, Td.Tk4_val, Tchtk.Tk4_val))
                                                                                                               ELSE
                                                                                                                 ''
                                                                                                             END, CASE
                                                                                                                    WHEN COALESCE(Tcg.Tk5_val, Td.Tk5_val, Tchtk.Tk5_val) > '' THEN
                                                                                                                      concat('.', COALESCE(Tcg.Tk5_val, Td.Tk5_val, Tchtk.Tk5_val))
                                                                                                                    ELSE
                                                                                                                      ''
                                                                                                                  END) AS Aicp_code,
                                      CASE
                                        WHEN Tcg.G_mult > 4000 THEN
                                          concat('(', Td.G_work_day_num, ') ', isnull(Tcg.Pay_type_code, ''), ' - ', isnull(concat(Sugm.Pay_type_code, ''), ''))
                                        ELSE
                                          concat((isnull(concat('(', Td.G_work_day_num, ') ', Tcg.Pay_type_code, ' - '), '')), (isnull(concat(Sugm.Pay_type_code, ' - '), '')), CONVERT(VARCHAR, ROUND(
                                                                                                                                                                                CAST(CAST(Tcg.G_mult
                                                                                                                                                                                          AS
                                                                                                                                                                                          FLOAT) / 100
                                                                                                                                                                                     AS
                                                                                                                                                                                DECIMAL(5, 2)), 2)),
                                          'X')
                                      END AS Payment_type,
                                      Tcg.G_calc_pay_rate,
                                      Tcg.G_mult,
                                      CASE
                                        WHEN isnull(Tcg.Pay_type_code, '') = 'MP' THEN
                                          SUM(isnull(G_mp1units, 0) + isnull(G_mp2units, 0))
                                        ELSE
                                          isnull(SUM(G_hours), 0)
                                      END AS Pay_units,
                                      CASE
                                        WHEN isnull(Tcg.Pay_type_code, '') = 'MP' THEN
                                          0
                                        WHEN isnull(Tcg.Pay_type_code, '') LIKE 'FR-%' THEN
                                          0
                                        ELSE
                                          isnull(SUM(G_hours), 0)
                                      END AS Cum_units,
                                      COALESCE(Sugm.Sort_order, 10) AS Sortorder,
                                      SUM(Tcg.G_gross) AS G_gross
                      FROM            Capspay.Pa_batch b
                      INNER JOIN      Capspay.Cl_project p ON B.Project_id = P.Project_id
                                                              AND 0 = P.Is_deleted
                      INNER JOIN      Capspay.Cl_client ON P.Client_id = Cl_client.Client_id
                                                           AND 0 = Cl_client.Is_deleted
                      INNER JOIN      Capspay.Tc_timecard_header tch ON Tch.Batch_id = B.Batch_id
                                                                        AND 0 = Tch.Is_deleted
                      LEFT JOIN       Capspay.Tc_timecard_header_tk tchtk ON Tchtk.Timecard_header_id = Tch.Timecard_header_id
                                                                             AND Tchtk.Is_deleted = 0
                      INNER JOIN      Capspay.Tc_timecard_day td ON Tch.Timecard_header_id = Td.Timecard_header_id
                                                                    AND 0 = Td.Is_deleted
                      INNER JOIN      Capspay.Tc_timecard_gross tcg ON Td.Timecard_day_id = Tcg.Timecard_day_id
                                                                       AND (COALESCE(Tcg.Pay_type_code, '') NOT LIKE 'FR-%'
                                                                             OR Cl_client.Client_type_id != 1)
                                                                       AND Tcg.Is_deleted = 0
                      INNER JOIN      Capspay.Em_project_employee pe ON Tch.Project_employee_id = Pe.Project_employee_id
                                                                        AND 0 = Pe.Is_deleted
                      INNER JOIN      Capspay.Hg_schedule hgs ON Pe.Schedule_id = Hgs.Schedule_id
                                                                 AND 0 = Hgs.Is_deleted
                      LEFT JOIN       Capspay.Su_location loc ON Td.Location_id = Loc.Location_id
                                                                 AND 0 = Loc.Is_deleted
                      LEFT JOIN       Capspay.Em_occupation eo ON Td.Occupation_id = Eo.Occupation_id
                                                                  AND 0 = Eo.Is_deleted
                      LEFT JOIN       Capspay.Hg_schedule_occupation so ON Eo.Schedule_occupation_id = So.Schedule_occupation_id
                                                                           AND 0 = So.Is_deleted
                      LEFT JOIN       Capspay.Hg_schedule_occupation so2 ON Tcg.Schedule_occupation_id = So2.Schedule_occupation_id
                                                                            AND 0 = So2.Is_deleted
                      INNER JOIN      Capspay.Hg_union_contract uc ON Hgs.Union_contract_id = Uc.Union_contract_id
                                                                      AND 0 = Uc.Is_deleted
                      INNER JOIN      Capspay.Hg_contract cont ON Cont.Contract_id = Uc.Contract_id
                                                                  AND 0 = Cont.Is_deleted
                      LEFT OUTER JOIN Capspay.Su_paytype_mapping sugm ON Sugm.Gross_mapping_id = (SELECT Gm.Gross_mapping_id
                                                                                                  FROM   Capspay.Su_paytype_mapping gm
                                                                                                  WHERE  Gm.G_mult = Tcg.G_mult
                                                                                                         AND Gm.Is_deleted = 0
                                                                                                         AND (Gm.Htg_pay_code = '*'
                                                                                                               OR Gm.Htg_pay_code = Tcg.Pay_type_code)
                                                                                                         AND (Gm.Day_number IS NULL
                                                                                                               OR (Gm.Day_number = '5'
                                                                                                                   AND Td.G_work_day_num < 6)
                                                                                                               OR (Gm.Day_number = '6'
                                                                                                                   AND Td.G_work_day_num = 6)
                                                                                                               OR (Gm.Day_number = '7'
                                                                                                                   AND Td.G_work_day_num = 7))
                                                                                                         AND (Gm.Work_status_desc IS NULL
                                                                                                               OR Gm.Work_status_desc = Td.Work_status)
                                                                                                         AND (Gm.Contract_id IS NULL
                                                                                                               OR Gm.Contract_id = Cont.Contract_id)
                                                                                                         AND (Gm.Union_contract_id IS NULL
                                                                                                               OR Gm.Union_contract_id = Uc.Union_contract_id)
                                                                                                         AND (Gm.Schedule_id IS NULL
                                                                                                               OR Gm.Schedule_id = Hgs.Schedule_id)
                                                                                                         AND (Gm.Schedule_occupation_id IS NULL
                                                                                                               OR Gm.Schedule_occupation_id = So.Schedule_occupation_id)
                                                                                                         AND (Gm.Incl_gold_hrs_in_weekly_gty IS NULL
                                                                                                               OR Gm.Incl_gold_hrs_in_weekly_gty <= ' '
                                                                                                               OR (Gm.Incl_gold_hrs_in_weekly_gty = 'Y'
                                                                                                                   AND Cl_client.Incl_gold_hrs_in_weekly_gty = 1)
                                                                                                               OR (Gm.Incl_gold_hrs_in_weekly_gty = 'N'
                                                                                                                   AND Cl_client.Incl_gold_hrs_in_weekly_gty = 0))
                                                                                                  ORDER  BY
                                                                                                   CASE
                                                                                                     WHEN Gm.Htg_pay_code != '*' THEN
                                                                                                       Gm.Not_null_count + 2000000
                                                                                                     ELSE
                                                                                                       Gm.Not_null_count
                                                                                                   END DESC,
                                                                                                   Gm.Sort_order DESC
                                                                                                  Offset 0 Rows
                                                                                                 FETCH Next 1 Rows Only
                                                                                                 )
                      WHERE           Tch.Batch_id = @P_Batch_Id
                                      AND Tch.Timecard_type_id != '5'
                                      AND Tch.Is_deleted = 0
                      GROUP           BY
                        Td.Timecard_header_id,
                        Td.G_grid_index,
                        Td.G_date,
                        Eo.Rate_units,
                        Td.G_work_day_num,
                        Loc.Loc_state,
                        Td.Pay_rate,
                        Loc.Location_id,
                        Loc.Loc_state,
                        So2.Occ_code,
                        So.Occ_code,
                        So2.Description,
                        So.Description,
                        Tcg.Tk1_val,
                        Td.Tk1_val,
                        Tchtk.Tk1_val,
                        Tcg.Tk2_val,
                        Td.Tk2_val,
                        Tchtk.Tk2_val,
                        Tcg.Tk3_val,
                        Td.Tk3_val,
                        Tchtk.Tk3_val,
                        Tcg.Tk4_val,
                        Td.Tk4_val,
                        Tchtk.Tk4_val,
                        Tcg.Tk5_val,
                        Td.Tk5_val,
                        Tchtk.Tk5_val,
                        Tcg.G_mult,
                        Tcg.Pay_type_code,
                        Sugm.Pay_type_code,
                        Tcg.G_calc_pay_rate,
                        Tcg.G_mult,
                        Sugm.Sort_order
                      UNION
                      SELECT          Pcg.Timecard_header_id,
                                      Tcd.G_grid_index,
                                      Pcg.Work_start_date,
                                      Pcg.Pay_rate,
                                      Eo.Rate_units,
                                      Tcd.G_work_day_num,
                                      Loc.Location_id,
                                      Loc.Loc_state,
                                      concat((isnull(concat(COALESCE(So2.Occ_code, Pcg.Occ_code), '-'), '')), isnull(COALESCE(So2.Description, Pcg.Occ_desc), '')) AS Td_occ_description,
                                      --			CONCAT((ISNULL(CONCAT(COALESCE(pcg.occ_code,''),'-'),'')), ISNULL(COALESCE(pcg.occ_description,''),'')) AS td_occ_description,
                                      concat(COALESCE(Pcg.Tk1_val, Tchtk.Tk1_val, ''), CASE
                                                                                         WHEN COALESCE(Pcg.Tk2_val, Tchtk.Tk2_val) > '' THEN
                                                                                           concat('.', COALESCE(Pcg.Tk2_val, Tchtk.Tk2_val))
                                                                                         ELSE
                                                                                           ''
                                                                                       END, CASE
                                                                                              WHEN COALESCE(Pcg.Tk3_val, Tchtk.Tk3_val) > '' THEN
                                                                                                concat('.', COALESCE(Pcg.Tk3_val, Tchtk.Tk3_val))
                                                                                              ELSE
                                                                                                ''
                                                                                            END, CASE
                                                                                                   WHEN COALESCE(Pcg.Tk4_val, Tchtk.Tk4_val) > '' THEN
                                                                                                     concat('.', COALESCE(Pcg.Tk4_val, Tchtk.Tk4_val))
                                                                                                   ELSE
                                                                                                     ''
                                                                                                 END, CASE
                                                                                                        WHEN COALESCE(Pcg.Tk5_val, Tchtk.Tk5_val) > '' THEN
                                                                                                          concat('.', COALESCE(Pcg.Tk5_val, Tchtk.Tk5_val))
                                                                                                        ELSE
                                                                                                          ''
                                                                                                      END) AS Aicp_code,
                                      CASE
                                        WHEN Pcg.Multiplier > 4000 THEN
                                          concat('(', Tcd.G_work_day_num, ') ', isnull(Pcg.Pay_type_code, ''), ' - ', isnull(concat(Sugm.Pay_type_code, ''), ''))
                                        ELSE
                                          concat((isnull(concat('(', Tcd.G_work_day_num, ') ', Pcg.Pay_type_code, ' - '), '')), (isnull(concat(Sugm.Pay_type_code, ' - '), '')), CAST(
                                          ROUND((Pcg.Multiplier / 100), 2) AS CHAR(10)), 'X')
                                      END AS Payment_type,
                                      Pcg.Calc_rate,
                                      Pcg.Multiplier,
                                      SUM(isnull(Pcg.Pay_units, 0)) AS Pay_units,
                                      CASE
                                        WHEN isnull(Pcg.Pay_type_code, '') = 'MP' THEN
                                          0
                                        WHEN isnull(Pcg.Pay_type_code, '') LIKE 'FR-%' THEN
                                          0
                                        ELSE
                                          isnull(SUM(Pcg.Pay_units), 0)
                                      END AS Cum_units,
                                      COALESCE(Sugm.Sort_order, 10) AS Sortorder,
                                      SUM(Pcg.Pay_amount) AS G_gross
                      FROM            Capspay.Pa_batch b
                      INNER JOIN      Capspay.Cl_project p ON B.Project_id = P.Project_id
                                                              AND 0 = P.Is_deleted
                      INNER JOIN      Capspay.Cl_client ON P.Client_id = Cl_client.Client_id
                                                           AND 0 = Cl_client.Is_deleted
                      INNER JOIN      Capspay.Tc_timecard_header tch ON Tch.Batch_id = B.Batch_id
                                                                        AND 0 = Tch.Is_deleted
                      LEFT JOIN       Capspay.Tc_timecard_header_tk tchtk ON Tchtk.Timecard_header_id = Tch.Timecard_header_id
                                                                             AND Tchtk.Is_deleted = 0
                      INNER JOIN      Capspay.Tc_timecard_day tcd ON Tcd.Timecard_header_id = Tch.Timecard_header_id
                                                                     AND Tcd.Is_deleted = 0
                      INNER JOIN      #tmp_gross_lines pcg ON Tch.Timecard_header_id = Pcg.Timecard_header_id
                                                              AND (COALESCE(Pcg.Pay_type_code, '') NOT LIKE 'FR-%'
                                                                    OR Cl_client.Client_type_id != 1)
                                                              AND Pcg.Is_deleted = 0
                      LEFT JOIN       Capspay.Tc_timecard_gross tcg ON Tcg.Timecard_gross_id = Pcg.Timecard_gross_id
                                                                       AND Tcg.Is_deleted = 0
                      INNER JOIN      Capspay.Em_project_employee pe ON Tch.Project_employee_id = Pe.Project_employee_id
                                                                        AND 0 = Pe.Is_deleted
                      LEFT JOIN       Capspay.Hg_schedule hgs ON Pe.Schedule_id = Hgs.Schedule_id
                                                                 AND 0 = Hgs.Is_deleted
                      LEFT JOIN       Capspay.Su_location loc ON Pcg.Location_id = Loc.Location_id
                                                                 AND 0 = Loc.Is_deleted
                      LEFT JOIN       Capspay.Em_occupation eo ON Pcg.Occupation_id = Eo.Occupation_id
                                                                  AND 0 = Eo.Is_deleted
                      LEFT JOIN       Capspay.Hg_schedule_occupation so ON Eo.Schedule_occupation_id = So.Schedule_occupation_id
                                                                           AND 0 = So.Is_deleted
                      LEFT JOIN       Capspay.Hg_schedule_occupation so2 ON Pcg.Schedule_occupation_id = So2.Schedule_occupation_id
                                                                            AND 0 = So2.Is_deleted
                      LEFT JOIN       Capspay.Hg_union_contract uc ON Hgs.Union_contract_id = Uc.Union_contract_id
                                                                      AND 0 = Uc.Is_deleted
                      LEFT JOIN       Capspay.Hg_contract cont ON Cont.Contract_id = Uc.Contract_id
                                                                  AND 0 = Cont.Is_deleted
                      LEFT OUTER JOIN Capspay.Su_paytype_mapping sugm ON Sugm.Gross_mapping_id = (SELECT Gm.Gross_mapping_id
                                                                                                  FROM   Capspay.Su_paytype_mapping gm
                                                                                                  WHERE  Gm.G_mult = Pcg.Multiplier
                                                                                                         AND Gm.Is_deleted = 0
                                                                                                         AND (Gm.Htg_pay_code = '*'
                                                                                                               OR Gm.Htg_pay_code = Pcg.Pay_type_code)
                                                                                                         AND (Gm.Day_number IS NULL
                                                                                                               OR (Gm.Day_number = '5'
                                                                                                                   AND Tcd.G_work_day_num < 6)
                                                                                                               OR (Gm.Day_number = '6'
                                                                                                                   AND Tcd.G_work_day_num = 6)
                                                                                                               OR (Gm.Day_number = '7'
                                                                                                                   AND Tcd.G_work_day_num = 7))
                                                                                                         AND (Gm.Work_status_desc IS NULL
                                                                                                               OR Gm.Work_status_desc = Tcd.Work_status)
                                                                                                         AND (Gm.Contract_id IS NULL
                                                                                                               OR Gm.Contract_id = Cont.Contract_id)
                                                                                                         AND (Gm.Union_contract_id IS NULL
                                                                                                               OR Gm.Union_contract_id = Uc.Union_contract_id)
                                                                                                         AND (Gm.Schedule_id IS NULL
                                                                                                               OR Gm.Schedule_id = Hgs.Schedule_id)
                                                                                                         AND (Gm.Schedule_occupation_id IS NULL
                                                                                                               OR Gm.Schedule_occupation_id = So.Schedule_occupation_id)
                                                                                                         AND (Gm.Incl_gold_hrs_in_weekly_gty IS NULL
                                                                                                               OR Gm.Incl_gold_hrs_in_weekly_gty <= ' '
                                                                                                               OR (Gm.Incl_gold_hrs_in_weekly_gty = 'Y'
                                                                                                                   AND Cl_client.Incl_gold_hrs_in_weekly_gty = 1)
                                                                                                               OR (Gm.Incl_gold_hrs_in_weekly_gty = 'N'
                                                                                                                   AND Cl_client.Incl_gold_hrs_in_weekly_gty = 0))
                                                                                                  ORDER  BY
                                                                                                   CASE
                                                                                                     WHEN Gm.Htg_pay_code != '*' THEN
                                                                                                       Gm.Not_null_count + 2000000
                                                                                                     ELSE
                                                                                                       Gm.Not_null_count
                                                                                                   END DESC,
                                                                                                   Gm.Sort_order DESC
                                                                                                 Offset 0 Rows
                                                                                                 FETCH Next 1 Rows Only
                                                                                                 )
                      WHERE           Tch.Batch_id = @P_Batch_Id
                                      AND Tch.Timecard_type_id = '5'
                                      AND Tch.Is_deleted = 0
                      GROUP           BY
                        Pcg.Timecard_header_id,
                        Tcd.G_grid_index,
                        Pcg.Work_start_date,
                        Pcg.Pay_rate,
                        Eo.Rate_units,
                        Tcd.G_work_day_num,
                        Loc.Loc_state,
                        Loc.Location_id,
                        So2.Occ_code,
                        Pcg.Occ_code,
                        So2.Description,
                        Pcg.Occ_desc,
                        Pcg.Tk1_val,
                        Tchtk.Tk1_val,
                        Pcg.Tk2_val,
                        Tchtk.Tk2_val,
                        Pcg.Tk3_val,
                        Tchtk.Tk3_val,
                        Pcg.Tk4_val,
                        Tchtk.Tk4_val,
                        Pcg.Tk5_val,
                        Tchtk.Tk5_val,
                        Pcg.Pay_type_code,
                        Pcg.Calc_rate,
                        Sugm.Pay_type_code,
                        Sugm.Sort_order,
                        Pcg.Multiplier
                      UNION
                      SELECT     E.Timecard_header_id,
                                 99 AS G_grid_index,
                                 Expense_date AS G_date,
                                 NULL AS Pay_rate,
                                 Eo.Rate_units,
                                 99 AS G_work_day_num,
                                 Loc.Location_id,
                                 Loc.Loc_state,
                                 concat((isnull(concat(So.Occ_code, '-'), '')), isnull(So.Description, '')) AS Occ_description,
                                 concat(COALESCE(E.Tk1_val, Tchtk.Tk1_val, ''), CASE
                                                                                  WHEN COALESCE(E.Tk2_val, Tchtk.Tk2_val) > '' THEN
                                                                                    concat('.', COALESCE(E.Tk2_val, Tchtk.Tk2_val))
                                                                                  ELSE
                                                                                    ''
                                                                                END, CASE
                                                                                       WHEN COALESCE(E.Tk3_val, Tchtk.Tk3_val) > '' THEN
                                                                                         concat('.', COALESCE(E.Tk3_val, Tchtk.Tk3_val))
                                                                                       ELSE
                                                                                         ''
                                                                                     END, CASE
                                                                                            WHEN COALESCE(E.Tk4_val, Tchtk.Tk4_val) > '' THEN
                                                                                              concat('.', COALESCE(E.Tk4_val, Tchtk.Tk4_val))
                                                                                            ELSE
                                                                                              ''
                                                                                          END, CASE
                                                                                                 WHEN COALESCE(E.Tk5_val, Tchtk.Tk5_val) > '' THEN
                                                                                                   concat('.', COALESCE(E.Tk5_val, Tchtk.Tk5_val))
                                                                                                 ELSE
                                                                                                   ''
                                                                                               END) AS Aicp_code,
                                 concat(Ed.Expense_code, (isnull(concat(' - ', Ed.Am_pay_code), ''))) AS Payment_type,
                                 E.Expense_rate AS G_calc_pay_rate,
                                 NULL AS G_mult,
                                 E.Expense_quantity AS Pay_units,
                                 0 AS Cum_units,
                                 100000 AS Sortorder,
                                 SUM(isnull(E.Expense_amount, 0)) AS G_gross
                      FROM       Capspay.Tc_timecard_header tch
                      LEFT JOIN  Capspay.Tc_timecard_header_tk tchtk ON Tchtk.Timecard_header_id = Tch.Timecard_header_id
                                                                        AND Tchtk.Is_deleted = 0
                      INNER JOIN Capspay.Tc_expense e ON Tch.Timecard_header_id = E.Timecard_header_id
                                                         AND 0 = E.Is_deleted
                      INNER JOIN Capspay.As_expense_definition ed ON E.Expense_definition_id = Ed.Expense_definition_id
                      LEFT JOIN  Capspay.Su_location loc ON E.Location_id = Loc.Location_id
                                                            AND 0 = Loc.Is_deleted
                      LEFT JOIN  Capspay.Em_occupation eo ON Tch.Occupation_id = Eo.Occupation_id
                                                             AND 0 = Eo.Is_deleted
                      LEFT JOIN  Capspay.Hg_schedule_occupation so ON Eo.Schedule_occupation_id = So.Schedule_occupation_id
                                                                      AND 0 = So.Is_deleted
                      WHERE      Tch.Batch_id = @P_Batch_Id
                                 AND E.Is_deleted = 0
                      GROUP      BY
                        E.Timecard_header_id,
                        Ed.Expense_code,
                        Eo.Rate_units,
                        Loc.Loc_state,
                        E.Expense_date,
                        Loc.Location_id,
                        So.Occ_code,
                        So.Description,
                        E.Tk1_val,
                        Tchtk.Tk1_val,
                        E.Tk2_val,
                        Tchtk.Tk2_val,
                        E.Tk3_val,
                        Tchtk.Tk3_val,
                        E.Tk4_val,
                        Tchtk.Tk4_val,
                        E.Tk5_val,
                        Tchtk.Tk5_val,
                        Ed.Expense_code,
                        Ed.Am_pay_code,
                        E.Expense_rate,
                        E.Expense_quantity
                      UNION
                      SELECT          O.Timecard_header_id,
                                      COALESCE(Td.G_grid_index, 99) AS G_grid_index,
                                      COALESCE(Td.G_date, Other_pay_date) AS G_date,
                                      O.Other_pay_rate AS Pay_rate,
                                      Eo.Rate_units,
                                      COALESCE(Td.G_work_day_num, 99) AS G_work_day_num,
                                      Loc.Location_id,
                                      Loc.Loc_state,
                                      concat((isnull(concat(So.Occ_code, '-'), '')), isnull(So.Description, '')) AS Occ_description,
                                      CASE
                                        WHEN COALESCE(Td.Timecard_day_id, 0) != 0 THEN
                                          concat(COALESCE(Td.Tk1_val, Tchtk.Tk1_val, ''), CASE
                                                                                            WHEN COALESCE(Td.Tk2_val, Tchtk.Tk2_val) > '' THEN
                                                                                              concat('.', COALESCE(Td.Tk2_val, Tchtk.Tk2_val))
                                                                                            ELSE
                                                                                              ''
                                                                                          END, CASE
                                                                                                 WHEN COALESCE(Td.Tk3_val, Tchtk.Tk3_val) > '' THEN
                                                                                                   concat('.', COALESCE(Td.Tk3_val, Tchtk.Tk3_val))
                                                                                                 ELSE
                                                                                                   ''
                                                                                               END, CASE
                                                                                                      WHEN COALESCE(Td.Tk4_val, Tchtk.Tk4_val) > '' THEN
                                                                                                        concat('.', COALESCE(Td.Tk4_val, Tchtk.Tk4_val))
                                                                                                      ELSE
                                                                                                        ''
                                                                                                    END, CASE
                                                                                                           WHEN COALESCE(Td.Tk5_val, Tchtk.Tk5_val) > '' THEN
                                                                                                             concat('.', COALESCE(Td.Tk5_val, Tchtk.Tk5_val))
                                                                                                           ELSE
                                                                                                             ''
                                                                                                         END)
                                        ELSE
                                          concat(COALESCE(O.Tk1_val, Tchtk.Tk1_val, ''), CASE
                                                                                           WHEN COALESCE(O.Tk2_val, Tchtk.Tk2_val) > '' THEN
                                                                                             concat('.', COALESCE(O.Tk2_val, Tchtk.Tk2_val))
                                                                                           ELSE
                                                                                             ''
                                                                                         END, CASE
                                                                                                WHEN COALESCE(O.Tk3_val, Tchtk.Tk3_val) > '' THEN
                                                                                                  concat('.', COALESCE(O.Tk3_val, Tchtk.Tk3_val))
                                                                                                ELSE
                                                                                                  ''
                                                                                              END, CASE
                                                                                                     WHEN COALESCE(O.Tk4_val, Tchtk.Tk4_val) > '' THEN
                                                                                                       concat('.', COALESCE(O.Tk4_val, Tchtk.Tk4_val))
                                                                                                     ELSE
                                                                                                       ''
                                                                                                   END, CASE
                                                                                                          WHEN COALESCE(O.Tk5_val, Tchtk.Tk5_val) > '' THEN
                                                                                                            concat('.', COALESCE(O.Tk5_val, Tchtk.Tk5_val))
                                                                                                          ELSE
                                                                                                            ''
                                                                                                        END)
                                      END AS Aicp_code,
                                      concat(Ed.Other_pay_code, (isnull(concat(' - ', Ed.Am_pay_code), ''))) AS Payment_type,
                                      O.Other_pay_rate AS G_calc_pay_rate,
                                      NULL AS G_mult,
                                      Other_pay_quantity AS Pay_units,
                                      0 AS Cum_units,
                                      4000 + Ed.Am_pay_code AS Sortorder,
                                      SUM(isnull(O.Other_pay_total_gross, 0)) AS G_gross
                      FROM            Capspay.Tc_timecard_header tch
                      LEFT JOIN       Capspay.Tc_timecard_header_tk tchtk ON Tchtk.Timecard_header_id = Tch.Timecard_header_id
                                                                             AND Tchtk.Is_deleted = 0
                      INNER JOIN      Capspay.Tc_other_pay o ON Tch.Timecard_header_id = O.Timecard_header_id
                                                                AND 0 = O.Is_deleted
                      INNER JOIN      Capspay.As_other_pay_definition ed ON O.Other_pay_definition_id = Ed.Other_pay_definition_id
                      LEFT OUTER JOIN Capspay.Tc_timecard_day td ON O.Timecard_day_id = Td.Timecard_day_id
                                                                    AND 0 = Td.Is_deleted
                      LEFT JOIN       Capspay.Su_location loc ON Tch.Location_id = Loc.Location_id
                                                                 AND 0 = Loc.Is_deleted
                      LEFT JOIN       Capspay.Em_occupation eo ON Tch.Occupation_id = Eo.Occupation_id
                                                                  AND 0 = Eo.Is_deleted
                      LEFT JOIN       Capspay.Hg_schedule_occupation so ON Eo.Schedule_occupation_id = So.Schedule_occupation_id
                                                                           AND 0 = So.Is_deleted
                      WHERE           Tch.Batch_id = @P_Batch_Id
                                      AND O.Is_deleted = 0
                      GROUP           BY
                        Td.G_grid_index,
                        O.Timecard_header_id,
                        Td.G_date,
                        O.Other_pay_date,
                        O.Other_pay_rate,
                        Ed.Other_pay_code,
                        Eo.Rate_units,
                        Loc.Loc_state,
                        Td.G_work_day_num,
                        Loc.Location_id,
                        So.Occ_code,
                        So.Description,
                        Td.Timecard_day_id,
                        Td.Tk1_val,
                        Tchtk.Tk1_val,
                        Td.Tk2_val,
                        Tchtk.Tk2_val,
                        Td.Tk3_val,
                        Tchtk.Tk3_val,
                        Td.Tk4_val,
                        Tchtk.Tk4_val,
                        Td.Tk5_val,
                        Tchtk.Tk5_val,
                        O.Tk1_val,
                        O.Tk2_val,
                        O.Tk3_val,
                        O.Tk4_val,
                        O.Tk5_val,
                        Ed.Other_pay_code,
                        Ed.Am_pay_code,
                        O.Other_pay_quantity)Pay ON Tch.Timecard_header_id = Pay.Timecard_header_id
          LEFT JOIN  Capspay.Su_location Loc ON Pay.Location_id = Loc.Location_id
                                                AND 0 = Loc.Is_deleted
          LEFT JOIN  Capspay.Su_text Txt ON Txt.Parent_key = Tch.Timecard_header_id
                                            AND Txt.Parent_table = 'TCH'
                                            AND Txt.Is_deleted = 0
          WHERE      B.Batch_id = @P_Batch_Id
                     AND (Tch.Is_flagged = @P_Only_Flagged
                           OR isnull(@P_Only_Flagged, 0) = 0)
                     AND Tch.Is_deleted = 0
          ORDER      BY
            Employeename,
            Pay.Timecard_header_id,
            Pay.G_date,
            Pay.Sortorder,
            Pay.G_grid_index,
            Pay.G_mult;
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END
GO
