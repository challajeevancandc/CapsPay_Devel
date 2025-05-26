SET QUOTED_IDENTIFIER ON

GO

SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[usp_gtn_insert_minor_trust_fund] @P_Invoice_Group_Id BIGINT,
                                                             @P_Pay_Date         DATE,
                                                             @P_User_Id          INT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      BEGIN TRY
          IF @P_Invoice_Group_Id IS NULL
              OR @P_Pay_Date IS NULL
            RETURN;

          DECLARE @I INT=1
          DECLARE @J INT=1
          DECLARE @V_Prev_Pmt_Amt DECIMAL(18, 2)
          DECLARE @V_Mtf_Amt DECIMAL(18, 2)
          DECLARE @V_Count_Of_Paysheets INT

          IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
            DROP TABLE #tmp_gross_lines

          IF OBJECT_ID('tempdb..#tmp_mtf_deductions') IS NOT NULL
            DROP TABLE #tmp_mtf_deductions

          IF OBJECT_ID('tempdb..#tmp_payments') IS NOT NULL
            DROP TABLE #tmp_payments

          SELECT tc_gross.*
          INTO   #tmp_gross_lines
          FROM   (SELECT     tch.eor_employee_id AS eor_employee_id,
                             tcg.work_state AS work_state,
                             tcg.work_start_date AS work_start_date,
                             sched_occ.schedule_occupation_id AS schedule_occupation_id,
                             tcg.g_gross AS pay_amount,
					    tcg.Timecard_Header_Id AS Timecard_Header_Id
                  FROM       CapsPay.vw_tc_timecard_gross tcg
                  JOIN       CapsPay.Tc_Timecard_Header tch (NOLOCK) ON tch.timecard_header_id = tcg.timecard_header_id
                                                                        AND tch.is_deleted = 0
                  INNER JOIN CapsPay.Tc_Timecard_Day tcd (NOLOCK) ON tcd.timecard_day_id = tcg.timecard_day_id
                                                                     AND tcd.is_deleted = 0
                  INNER JOIN Capspay.Em_Occupation occ (NOLOCK) ON occ.occupation_id = COALESCE(tcg.occupation_id, tcd.occupation_id, tch.occupation_id)
                                                                   AND occ.is_deleted = 0
                  INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ(NOLOCK) ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                 AND sched_occ.is_deleted = 0
                  LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha (NOLOCK) ON tcha.timecard_header_id = tch.timecard_header_id
                                                                                    AND tcha.is_deleted = 0
                                                                                    AND tcha.is_negative_adjustment = 0
                  JOIN       CapsPay.Ps_Pay_Sheet ps (NOLOCK) ON ps.pay_sheet_id = tch.pay_sheet_id
                                                                 AND ps.is_deleted = 0
                  WHERE      ps.invoice_group_id = @P_Invoice_Group_Id
                             AND tcg.is_deleted = 0
                             AND tcg.is_taxable = 1
                  UNION ALL
                  SELECT     tch.eor_employee_id,
                             tcg.work_state,
                             tcg.work_start_date,
                             sched_occ.schedule_occupation_id,
                             tcg.g_gross AS pay_amount,
					    tcg.Timecard_Header_Id AS Timecard_Header_Id
                  FROM       CapsPay.vw_tc_timecard_gross tcg
                  JOIN       CapsPay.Tc_Timecard_Header tch (NOLOCK) ON tch.timecard_header_id = tcg.timecard_header_id
                                                                        AND tch.is_deleted = 0
                  INNER JOIN CapsPay.Tc_Timecard_Day tcd (NOLOCK) ON tcd.timecard_day_id = tcg.timecard_day_id
                                                                     AND tcd.is_deleted = 0
                  INNER JOIN Capspay.Em_Occupation occ (NOLOCK) ON occ.occupation_id = COALESCE(tcg.occupation_id, tcd.occupation_id, tch.occupation_id)
                                                                   AND occ.is_deleted = 0
                  INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ (NOLOCK) ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                  AND sched_occ.is_deleted = 0
                  LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha (NOLOCK) ON tcha.timecard_header_id = tch.timecard_header_id
                                                                                    AND tcha.is_deleted = 0
                                                                                    AND tcha.is_negative_adjustment = 0
                  JOIN       CapsPay.Ps_Pay_Sheet ps (NOLOCK) ON ps.pay_sheet_id = tch.pay_sheet_id
                                                                 AND ps.is_deleted = 0
                  WHERE      ps.invoice_group_id = @P_Invoice_Group_Id
                             AND tcg.is_deleted = 0
                             AND tcg.is_taxable = 1
                             AND tcg.timecard_day_id IS NULL
                  UNION ALL
                  SELECT     tch.eor_employee_id,
                             loc.loc_state AS work_state,
                             tce.expense_date AS work_start_date,
                             sched_occ.schedule_occupation_id,
                             tce.expense_amount AS pay_amount,
					    tce.Timecard_Header_Id AS Timecard_Header_Id
                  FROM       CapsPay.vw_tc_expense tce
                  JOIN       CapsPay.Tc_Timecard_Header tch (NOLOCK) ON tch.timecard_header_id = tce.timecard_header_id
                                                                        AND tch.is_deleted = 0
                  INNER JOIN Capspay.Em_Occupation occ (NOLOCK) ON occ.occupation_id = tch.occupation_id
                                                                   AND occ.is_deleted = 0
                  INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ (NOLOCK) ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                  AND sched_occ.is_deleted = 0
                  LEFT JOIN  Capspay.Cl_Project_Location proj_loc (NOLOCK) ON proj_loc.project_location_id = ISNULL(tce.project_location_id, tch.project_location_id)
                                                                              AND proj_loc.is_deleted = 0
                  INNER JOIN Capspay.Su_Location loc (NOLOCK) ON loc.location_id = COALESCE(tce.location_id, proj_loc.location_id, tch.location_id)
                                                                 AND loc.is_deleted = 0
                  LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha (NOLOCK) ON tcha.timecard_header_id = tch.timecard_header_id
                                                                                    AND tcha.is_deleted = 0
                                                                                    AND tcha.is_negative_adjustment = 0
                  JOIN       CapsPay.Ps_Pay_Sheet ps (NOLOCK) ON ps.pay_sheet_id = tch.pay_sheet_id
                                                                 AND ps.is_deleted = 0
                  WHERE      ps.invoice_group_id = @P_Invoice_Group_Id
                             AND tce.is_deleted = 0
                             AND tce.is_taxable = 1
                  UNION ALL
                  SELECT     tch.eor_employee_id,
                             loc.loc_state AS work_state,
                             tco.other_pay_date AS work_start_date,
                             sched_occ.schedule_occupation_id,
                             tco.other_pay_total_gross AS pay_amount,
					    tco.Timecard_Header_Id AS Timecard_Header_Id
                  FROM       CapsPay.vw_Tc_Other_Pay tco
                  JOIN       CapsPay.Tc_Timecard_Header tch (NOLOCK) ON tch.timecard_header_id = tco.timecard_header_id
                                                                        AND tch.is_deleted = 0
                  INNER JOIN Capspay.Em_Occupation occ (NOLOCK) ON occ.occupation_id = tch.occupation_id
                                                                   AND occ.is_deleted = 0
                  INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ (NOLOCK) ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                  AND sched_occ.is_deleted = 0
                  LEFT JOIN  Capspay.Cl_Project_Location proj_loc (NOLOCK) ON proj_loc.project_location_id = tch.project_location_id
                                                                              AND proj_loc.is_deleted = 0
                  INNER JOIN Capspay.Su_Location loc (NOLOCK) ON loc.location_id = proj_loc.location_id
                                                                 AND loc.is_deleted = 0
                  LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha (NOLOCK) ON tcha.timecard_header_id = tch.timecard_header_id
                                                                                    AND tcha.is_deleted = 0
                                                                                    AND tcha.is_negative_adjustment = 0
                  JOIN       CapsPay.Ps_Pay_Sheet ps (NOLOCK) ON ps.pay_sheet_id = tch.pay_sheet_id
                                                                 AND ps.is_deleted = 0
                  WHERE      ps.invoice_group_id = @P_Invoice_Group_Id
                             AND tco.is_taxable = 1
                             AND tco.is_deleted = 0) AS tc_gross

          CREATE INDEX Ix_#tmp_gross_lines_timecard_header_id
            ON #tmp_gross_lines(timecard_header_id)

          CREATE INDEX Ix_#tmp_gross_lines_schedule_occupation_id
            ON #tmp_gross_lines(schedule_occupation_id)

          CREATE INDEX Ix_#tmp_gross_lines_work_state
            ON #tmp_gross_lines(work_state)

          CREATE INDEX Ix_#tmp_gross_lines_work_start_date
            ON #tmp_gross_lines(work_start_date)

          IF OBJECT_ID('tempdb..#tmp_minor_trust') IS NOT NULL
            DROP TABLE #tmp_minor_trust

          SELECT     DISTINCT
                     tcg.eor_employee_id,
                     res_addr.state AS resident_state,
                     work_state,
                     IIF(mt_res_state.state IS NOT NULL, 1, 0) AS is_match_res_state,
                     IIF(mt_work_state.state IS NOT NULL, 1, 0) AS is_match_work_state,
                     mt_res_state.percentage AS mt_res_state_Percentage,
                     mt_work_state.percentage AS mt_work_state_Percentage,
                     mt_res_state.minimum_contract_amount AS mt_res_state_Min_Contract_Amount,
                     mt_work_state.minimum_contract_amount AS mt_work_state_Min_Contract_Amount,
                     DATEADD(YEAR, 18, emp_m.birth_date) AS [Expiry_Date],
                     emp_m.birth_date
          INTO       #tmp_minor_trust
          FROM       #tmp_gross_lines tcg
          JOIN       Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tcg.eor_employee_id
                                                    AND emp.is_deleted = 0
          JOIN       Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                             AND emp_m.is_deleted = 0
          JOIN       Capspay.Eo_Eor_Employee_Address res_addr ON res_addr.eor_employee_id = tcg.eor_employee_id
                                                                 AND res_addr.is_deleted = 0
                                                                 AND res_addr.addr_type = 'P'
                                                                 AND res_addr.is_latest = 1
          LEFT JOIN  Capspay.Su_Minor_Trust mt_res_state ON mt_res_state.state = res_addr.state
          LEFT JOIN  Capspay.Su_Minor_Trust mt_work_state ON mt_work_state.state = tcg.work_state
          INNER JOIN Capspay.Hg_Schedule_Occupation occ ON tcg.schedule_occupation_id = occ.schedule_occupation_id
                                                           AND ((COALESCE(occ.is_talent, 0) = 1
                                                                 AND (mt_work_state.[state] = 'CA'
                                                                       OR mt_res_state.[state] = 'CA')) --Only apply MTF when CA Talent
                                                                 OR (COALESCE(occ.is_nymtf, 0) = 1
                                                                     AND (mt_work_state.[state] = 'NY'
                                                                           OR mt_res_state.[state] = 'NY')) --Only apply MTF when CA Talent                                     
                                                                 OR COALESCE(mt_work_state.is_talent_only, mt_res_state.is_talent_only, 1) != 1)
          WHERE      CASE WHEN dateadd(year, datediff (year, emp_m.birth_date, getdate()), emp_m.birth_date) > getdate()
            THEN DATEDIFF(year, emp_m.birth_date, getdate()) - 1
            ELSE DATEDIFF(year, emp_m.birth_date, getdate()) END < 18
                     AND IIF(((mt_work_state.[state] = 'PA'
                               AND mt_res_state.[state] = 'PA')
                               OR (ISNULL(mt_work_state.[state], '') != 'PA'
                                   AND ISNULL(mt_res_state.[state], '') != 'PA')), 1, 0) = 1

          INSERT INTO Capspay.Pr_Invoice_Messages
                      (invoice_id,
                       invoice_sheet_id,
                       message_type,
                       message,
                       is_deleted,
                       created_on,
                       created_by,
                       invoice_group_id,
                       severity)
          SELECT     DISTINCT
                     pb.invoice_id,
                     NULL AS Invoice_Sheet_Id,
                     'GTN-Eor' AS Message_Type,
                     'Created MTF for State - '
                     + IIF(((is_match_res_state = 1 AND is_match_work_state = 1) OR (is_match_res_state = 1 AND is_match_work_state =0)), resident_state, work_state)
                     + ' for Employee - ' + cl_emp.ssn + ' - '
                     + cl_emp.last_name + ', ' + cl_emp.first_name
                     + ' in Batch ' + CONVERT(VARCHAR, pb.batch_id) AS [Message],
                     0 AS Is_Deleted,
                     GETDATE() AS created_on,
                     @P_User_Id AS Created_By,
                     @P_Invoice_Group_Id AS Invoice_Group_Id,
                     'W' AS Severity
          FROM       Capspay.Pr_Invoice inv
          INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                            AND pb.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                       AND tch.is_deleted = 0
          INNER JOIN Capspay.Em_Project_Employee proj_emp ON proj_emp.project_employee_id = tch.project_employee_id
                                                             AND proj_emp.is_deleted = 0
          INNER JOIN Capspay.Em_Employee cl_emp ON cl_emp.employee_id = proj_emp.employee_id
                                                   AND cl_emp.is_deleted = 0
          INNER JOIN #tmp_minor_trust mt ON mt.eor_employee_id = ISNULL(tch.eor_employee_id, cl_emp.eor_employee_id)
          LEFT JOIN  Capspay.Eo_Eor_Employee_Minor_Trust_Fund emp_res_mtf ON emp_res_mtf.eor_employee_id = mt.eor_employee_id
                                                                             AND emp_res_mtf.state = mt.resident_state
                                                                             AND emp_res_mtf.is_deleted = 0
          LEFT JOIN  Capspay.Eo_Eor_Employee_Minor_Trust_Fund emp_work_mtf ON emp_work_mtf.eor_employee_id = mt.eor_employee_id
                                                                              AND emp_work_mtf.state = mt.work_state
                                                                              AND emp_work_mtf.is_deleted = 0
          WHERE      ((is_match_res_state = 1
                       AND emp_res_mtf.eor_employee_id IS NULL)
                       OR (is_match_res_state = 0
                           AND is_match_work_state = 1
                           AND emp_work_mtf.eor_employee_id IS NULL))
                     AND inv.is_deleted = 0
                     AND inv.invoice_group_id = @P_Invoice_Group_Id

          INSERT INTO Capspay.Su_Text
                      (parent_table,
                       parent_key,
                       updated_on,
                       comment,
                       is_show_on_invoice,
                       is_deleted,
                       update_count,
                       updated_by)
          SELECT    DISTINCT
                    'EORTF' AS parent_table,
                    mt.eor_employee_id,
                    GETDATE() AS updated_on,
                    'System automatically added MTF' AS comment,
                    0 AS is_show_on_Invoice,
                    0 AS is_deleted,
                    0 AS update_count,
                    @P_User_Id AS updated_by
          FROM      #tmp_minor_trust mt
          LEFT JOIN Capspay.Eo_Eor_Employee_Minor_Trust_Fund emp_res_mtf ON emp_res_mtf.eor_employee_id = mt.eor_employee_id
                                                                            AND emp_res_mtf.state = mt.resident_state
                                                                            AND emp_res_mtf.is_deleted = 0
          LEFT JOIN Capspay.Eo_Eor_Employee_Minor_Trust_Fund emp_work_mtf ON emp_work_mtf.eor_employee_id = mt.eor_employee_id
                                                                             AND emp_work_mtf.state = mt.work_state
                                                                             AND emp_work_mtf.is_deleted = 0
          WHERE     ((is_match_res_state = 1
                      AND emp_res_mtf.eor_employee_id IS NULL)
                      OR (is_match_res_state = 0
                          AND is_match_work_state = 1
                          AND emp_work_mtf.eor_employee_id IS NULL))

          INSERT INTO Capspay.Eo_Eor_Employee_Minor_Trust_Fund
                      (eor_employee_id,
                       pr_vendor_id,
                       pr_vendor2_id,
                       state,
                       effective_date,
                       expiry_date,
                       account_number,
                       withhold_percent,
                       minimum_contract,
                       is_active,
                       is_deleted,
                       update_count,
                       created_on,
                       updated_on,
                       updated_by)
          SELECT    DISTINCT
                    mt.eor_employee_id AS Eor_Employee_Id,
                    NULL AS Pr_Vendor_Id,
                    NULL AS Pr_Vendor2_Id,
                    IIF(((is_match_res_state = 1
                          AND is_match_work_state = 1)
                          OR (is_match_res_state = 1
                              AND is_match_work_state = 0)), resident_state, work_state) AS State,
                    birth_date AS Effective_Date,
                    mt.[expiry_date] AS [Expiry_Date],
                    NULL AS Account_Number,
                    IIF(((is_match_res_state = 1
                          AND is_match_work_state = 1)
                          OR (is_match_res_state = 1
                              AND is_match_work_state = 0)), mt_res_state_percentage, mt_work_state_percentage) AS Withhold_Percent,
                    IIF(((is_match_res_state = 1
                          AND is_match_work_state = 1)
                          OR (is_match_res_state = 1
                              AND is_match_work_state = 0)), mt_res_state_min_contract_amount, mt_work_state_min_contract_amount) AS Minimum_Contract,
                    1 AS Is_Active,
                    0 AS Is_Deleted,
                    0 AS Update_Count,
                    GETDATE() AS Created_On,
                    GETDATE() AS Updated_On,
                    @P_User_Id AS Updated_By
          FROM      #tmp_minor_trust mt
          LEFT JOIN Capspay.Eo_Eor_Employee_Minor_Trust_Fund emp_res_mtf ON emp_res_mtf.eor_employee_id = mt.eor_employee_id
                                                                            AND emp_res_mtf.state = mt.resident_state
                                                                            AND emp_res_mtf.is_deleted = 0
          LEFT JOIN Capspay.Eo_Eor_Employee_Minor_Trust_Fund emp_work_mtf ON emp_work_mtf.eor_employee_id = mt.eor_employee_id
                                                                             AND emp_work_mtf.state = mt.work_state
                                                                             AND emp_work_mtf.is_deleted = 0
          WHERE     ((is_match_res_state = 1
                      AND emp_res_mtf.eor_employee_id IS NULL)
                      OR (is_match_res_state = 0
                          AND is_match_work_state = 1
                          AND emp_work_mtf.eor_employee_id IS NULL))

          IF OBJECT_ID('tempdb..#tmp_mtf') IS NOT NULL
            DROP TABLE #tmp_mtf

          SELECT mtf.pay_sheet_id,
                 NULL AS Eor_Employee_Garnishment_Id,
                 mtf.eor_employee_minor_trust_fund_id,
                 @P_Pay_Date AS Deduction_Date,
                 IIF((sumgross - minimum_contract) > 0, COALESCE(ROUND(((sumgross - minimum_contract) * mtf.withholdpercent) / 100, 2), 0), 0) AS Amount,
                 '%' AS Calc_By,
                 COALESCE(IIF((sumgross - minimum_contract) > 0, sumgross - minimum_contract, 0), 0) AS Amount_Calculated_On,
                 0 AS Is_Not_Taken,
                 0 AS Is_Deleted,
                 0 AS Update_Count,
                 GETDATE() AS Created_On,
                 GETDATE() AS Updated_On,
                 @P_User_Id AS Updated_By
          INTO   #tmp_mtf_deductions
          FROM   (SELECT          ps.pay_sheet_id AS Pay_Sheet_id,
                                  emp_mtf.eor_employee_minor_trust_fund_id AS eor_employee_minor_trust_fund_id,
                                  IIF(COALESCE(emp_mtf.withhold_percent, -1.00) >= COALESCE(minor_work.percentage, minor_resident.percentage, 15.00), emp_mtf.withhold_percent,
                                  COALESCE(minor_work.percentage, minor_resident.percentage, 15.00)) AS withholdPercent,
                                  emp_mtf.minimum_contract,
                                  SUM(tcg.pay_amount) AS sumGross
                  FROM            Capspay.Pr_Invoice_Group ig
                  INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                             AND ps.is_deleted = 0
                                                             AND ig.invoice_group_id = @P_Invoice_Group_Id
                  INNER JOIN      Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                                    AND tch.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                                AND ISNULL(tcha.is_negative_adjustment, 0) = 0
                                                                                AND (tch.timecard_header_adjusted_from_id IS NULL
                                                                                      OR tcha.is_adjust_eor = 1)
                                                                                AND tcha.is_deleted = 0
                  INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                         AND pb.is_deleted = 0
                  INNER JOIN      Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = emp.eor_employee_id
                                                                 AND ig.eor_id = emp.eor_id
                                                                 AND emp.is_deleted = 0
                  INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                          AND emp_m.is_deleted = 0
                  INNER JOIN      Capspay.Eo_Eor_Employee_Address perm_addr ON emp.eor_employee_id = perm_addr.eor_employee_id
                                                                               AND perm_addr.addr_type = 'P'
                                                                               AND perm_addr.is_deleted = 0
                  INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                                       AND emp_type.is_deleted = 0
                  INNER JOIN      #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
                  LEFT OUTER JOIN Capspay.Su_Minor_Trust minor_resident ON minor_resident.[state] = perm_addr.[state]
                  LEFT OUTER JOIN Capspay.Su_Minor_Trust minor_work ON minor_work.[state] = tcg.work_state
                                                                       AND (minor_resident.[state] = 'PA'
                                                                             OR (ISNULL(minor_resident.[state], '') != 'PA'
                                                                                 AND minor_resident.[state] IS NULL))
                  INNER JOIN      Capspay.Hg_Schedule_Occupation occ ON tcg.schedule_occupation_id = occ.schedule_occupation_id
                                                                        AND ((COALESCE(occ.is_talent, 0) = 1
                                                                              AND (minor_work.[state] = 'CA'
                                                                                    OR minor_resident.[state] = 'CA')) --Only apply MTF when CA Talent
                                                                              OR (COALESCE(occ.is_nymtf, 0) = 1
                                                                                  AND (minor_work.[state] = 'NY'
                                                                                        OR minor_resident.[state] = 'NY')) --Only apply MTF when CA Talent                                     
                                                                              OR COALESCE(minor_work.is_talent_only, minor_resident.is_talent_only, 1) != 1)
                                                                        -- and work is in CA, other States continue to process all minors - Ticket --2130 
                                                                        AND occ.is_deleted = 0 --Now use is_talent_only ind                                      - Ticket --2212 
                  LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Minor_Trust_Fund emp_mtf ON emp.eor_employee_id = emp_mtf.eor_employee_id
                                                                                      AND emp_mtf.is_active = 1
                                                                                      AND CAST(emp_mtf.effective_date AS DATE) <= @P_Pay_Date
                                                                                      AND COALESCE(emp_mtf.[expiry_date], '2099-12-31') > @P_Pay_Date
                                                                                      AND DATEADD(YEAR, COALESCE(minor_work.cutoff_age, COALESCE(minor_resident.cutoff_age, 18)), emp_m.birth_date) >
                                                                                          @P_Pay_Date
                                                                                      -- Ensure Employee is under 18
                                                                                      AND emp_m.birth_date <= @P_Pay_Date -- Exclude Employees with DOB in future	
                                                                                      AND (COALESCE(emp_mtf.[state], 'XX') = COALESCE(minor_resident.[state], 'YY')
                                                                                            OR COALESCE(emp_mtf.[state], 'XX') = COALESCE(minor_work.[state], 'YY'))
                                                                                      AND emp_mtf.is_deleted = 0
                  WHERE           ig.invoice_group_id = @P_Invoice_Group_Id
                                  AND ig.is_deleted = 0
                                  AND (minor_resident.[state] IS NOT NULL
                                        OR minor_work.[state] IS NOT NULL)
                                  AND DATEADD(YEAR, COALESCE(minor_work.cutoff_age, COALESCE(minor_resident.cutoff_age, 18)), emp_m.birth_date) >= @P_Pay_Date
                                  AND perm_addr.eor_employee_address_id = (SELECT TOP(1) paddr2.eor_employee_address_id
                                                                           FROM   Capspay.Eo_Eor_Employee_Address paddr2
                                                                           WHERE  emp.eor_employee_id = paddr2.eor_employee_id
                                                                                  AND paddr2.addr_type = 'P'
                                                                                  AND paddr2.is_deleted = 0
                                                                                  AND COALESCE(tcg.work_start_date, pb.work_start_date) >= CAST(paddr2.effective_date AS DATE)
                                                                           ORDER  BY
                                                                            paddr2.effective_date DESC)
                                  -- If work is in PA, must also reside in PA - Ticket --2265
                                  AND IIF(((minor_work.[state] = 'PA'
                                            AND minor_resident.[state] = 'PA')
                                            OR (ISNULL(minor_work.[state], '') != 'PA'
                                                AND ISNULL(minor_resident.[state], '') != 'PA')), 1, 0) = 1
                  GROUP           BY
                   ps.pay_sheet_id,
                   emp_mtf.minimum_contract,
                   emp_mtf.eor_employee_minor_trust_fund_id,
                   IIF(COALESCE(emp_mtf.withhold_percent, -1.00) >= COALESCE(minor_work.percentage, minor_resident.percentage, 15.00), emp_mtf.withhold_percent,
                   COALESCE(minor_work.percentage, minor_resident.percentage, 15.00))) AS mtf

          INSERT INTO Capspay.Ps_Deduction
                      (pay_sheet_id,
                       eor_employee_garnishment_id,
                       eor_employee_minor_trust_fund_id,
                       deduction_date,
                       amount,
                       calc_by,
                       amount_calculated_on,
                       is_not_taken,
                       is_deleted,
                       update_count,
                       created_on,
                       updated_on,
                       updated_by)
          SELECT *
          FROM   #tmp_mtf_deductions

          UPDATE ps
          SET    Net_Amount = ps.net_amount - mtf.amount
          FROM   Capspay.Ps_Pay_Sheet ps
                 INNER JOIN (SELECT pay_sheet_id,
                                    SUM(amount) AS amount
                             FROM   #tmp_mtf_deductions
                             GROUP  BY
                              pay_sheet_id) mtf ON mtf.pay_sheet_id = ps.pay_sheet_id
          WHERE  ps.is_deleted = 0

          SELECT *,
                 DENSE_RANK()
                   OVER(
                     ORDER BY a.paysheetid) AS ps_rownum
          INTO   #tmp_payments
          FROM   (SELECT pp.ps_payment_id AS psPaymentId,
                         pp.pay_sheet_id AS paySheetId,
                         pp.amount AS amount,
                         mtf.amount AS mtf,
                         ps.net_amount,
                         IIF(pp.amount > mtf.amount, 0, SUM(pp.amount - mtf.amount)
                                                          OVER(
                                                            PARTITION BY ps.pay_sheet_id
                                                            ORDER BY pp.payment_number DESC)) AS rm,
                         ROW_NUMBER()
                           OVER(
                             PARTITION BY ps.pay_sheet_id
                             ORDER BY pp.payment_number DESC) AS pp_rownum
                  FROM   Capspay.Ps_Payment pp
                  JOIN   (SELECT pay_sheet_id,
                                 SUM(amount) AS amount
                          FROM   #tmp_mtf_deductions
                          GROUP  BY
                           pay_sheet_id) mtf ON mtf.pay_sheet_id = pp.pay_sheet_id
                  JOIN   Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = pp.pay_sheet_id
                                                    AND ps.is_deleted = 0
                  WHERE  pp.is_deleted = 0 --AND ps.Pay_Sheet_Id=2740824
                         AND (COALESCE(pp.payment_status, '') = ''
                               OR pp.payment_status != 'V')) AS a

          SET @V_Count_Of_Paysheets=(SELECT COUNT(DISTINCT paysheetid)
                                     FROM   #tmp_payments)

          WHILE @I <= @V_Count_Of_Paysheets
            BEGIN
                WHILE @J <= (SELECT COUNT(pp_rownum)
                             FROM   #tmp_payments
                             WHERE  ps_rownum = @I)
                  BEGIN
                      SELECT @V_Mtf_Amt = mtf
                      FROM   #tmp_payments
                      WHERE  pp_rownum = 1
                             AND ps_rownum = @I
                             AND @J = 1

                      UPDATE pp
                      SET    @V_Prev_Pmt_Amt = pp.amount
                      FROM   Capspay.Ps_Payment pp
                             JOIN #tmp_payments mtf ON mtf.pspaymentid = pp.ps_payment_id
                      WHERE  mtf.pp_rownum = @J
                             AND @V_Mtf_Amt > 0
                             AND mtf.ps_rownum = @I
                             AND @V_Mtf_Amt > 0

                      UPDATE pp
                      SET    Amount = IIF(pp.amount > @V_Mtf_Amt, pp.amount - @V_Mtf_Amt, IIF(@J = 1, 0, @V_Mtf_Amt))
                      FROM   Capspay.Ps_Payment pp
                             JOIN #tmp_payments mtf ON mtf.pspaymentid = pp.ps_payment_id
                      WHERE  mtf.pp_rownum = @J
                             AND @V_Mtf_Amt > 0
                             AND mtf.ps_rownum = @I
                             AND @V_Mtf_Amt > 0

                      UPDATE pp
                      SET    @V_Mtf_Amt = @V_Mtf_Amt - @V_Prev_Pmt_Amt
                      FROM   Capspay.Ps_Payment pp
                             JOIN #tmp_payments mtf ON mtf.pspaymentid = pp.ps_payment_id
                      WHERE  mtf.pp_rownum = @J
                             AND @V_Mtf_Amt > 0
                             AND mtf.ps_rownum = @I
                             AND @V_Mtf_Amt > 0

                      IF @V_Mtf_Amt <= 0
                        BEGIN
                            SET @J=(SELECT COUNT(pp_rownum)
                                    FROM   #tmp_payments
                                    WHERE  ps_rownum = @I)
                        END

                      SET @J=@J + 1
                  END

                SET @V_Mtf_Amt=0
                SET @J=1
                SET @I=@I + 1
            END
      END TRY

      BEGIN CATCH
            DECLARE @ErrorMessage NVARCHAR(4000);
            DECLARE @ErrorSeverity INT;
            DECLARE @ErrorState INT;

            SET @ErrorMessage
                = CONCAT(
                            'Error occured in procedure ', ISNULL(ERROR_PROCEDURE(), 'no sproc'), ' at line number ',
                            ISNULL(ERROR_NUMBER(), '0'), ' and error message is ', ERROR_MESSAGE()
                        );
            SET @ErrorSeverity = ERROR_SEVERITY();
            SET @ErrorState = ERROR_STATE();

            RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
      END CATCH
  END

GO 
