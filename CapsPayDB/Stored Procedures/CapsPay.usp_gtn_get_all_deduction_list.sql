SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[usp_gtn_get_all_deduction_list] @P_Invoice_Group_Id    BIGINT,
                                                            @P_Pay_Date            VARCHAR(30),
                                                            @Is_Pension_Adjustment BIT = 0
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

  BEGIN
      BEGIN TRY
          DECLARE @V_Invalid_Hrc_Deductions INT = 0;

          IF @P_Invoice_Group_Id IS NULL
              OR @P_Pay_Date IS NULL
            RETURN;

          SET @P_Pay_Date = CONCAT(@P_Pay_Date, ' ', FORMAT(GETDATE(), 'hh:mm:ss'))

          IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
            DROP TABLE #tmp_gross_lines

          SELECT *
          INTO   #tmp_gross_lines
          FROM   (SELECT     tch.timecard_header_id,
                             tcg.work_start_date,
                             tcg.work_end_date,
                             tcg.location_id,
                             tcg.geocode,
                             tcg.actual_work_hours,
                             tcg.g_hours AS pay_units,
                             tcg.g_gross AS pay_amount,
                             tcg.is_taxable,
                             tcg.schedule_occupation_id,
                             tcg.project_location_id,
                             tcg.project_employee_id,
                             tcg.is_supplemental_pay,
                             tcg.contract_id,
                             tcg.union_local_id
                  FROM       Capspay.Tc_Timecard_Header tch
                  INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                              AND tcg.is_deleted = 0
                  INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                    AND pb.is_deleted = 0
                  INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                       AND inv.is_deleted = 0
                  INNER JOIN Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                            AND ig.is_deleted = 0
                  WHERE      tch.is_deleted = 0
                             AND ig.invoice_group_id = @P_Invoice_Group_Id
                  --Expenses
                  UNION ALL
                  SELECT     tch.timecard_header_id,
                             tce.expense_date AS Work_start_Date,
                             tce.expense_date AS Work_End_Date,
                             tce.location_id,
                             cpl.geocode,
                             0 AS actual_work_hours,
                             tce.expense_quantity AS pay_units,
                             tce.expense_amount AS pay_amount,
                             tce.is_taxable,
                             tce.schedule_occupation_id,
                             tce.project_location_id,
                             tch.project_employee_id,
                             tce.is_supplemental_pay,
                             tch.contract_id,
                             tch.union_local_id
                  FROM       Capspay.Tc_Timecard_Header tch
                  INNER JOIN Capspay.Tc_Expense tce ON tce.timecard_header_id = tch.timecard_header_id
                                                       AND tce.is_deleted = 0
                  INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                    AND pb.is_deleted = 0
                  INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                       AND inv.is_deleted = 0
                  INNER JOIN Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                            AND ig.is_deleted = 0
                  INNER JOIN CapsPay.Cl_Project_Location cpl ON cpl.project_location_id = tce.project_location_id
                                                                AND cpl.is_deleted = 0
                  WHERE      tch.is_deleted = 0
                             AND ig.invoice_group_id = @P_Invoice_Group_Id
                             AND tch.timecard_type_id != 5
                  --Other Pay
                  UNION ALL
                  SELECT     tch.timecard_header_id,
                             tco.other_pay_date AS work_start_date,
                             tco.other_pay_date AS Work_End_Date,
                             tch.location_id,
                             cpl.geocode,
                             0 AS Actual_Work_Hours,
                             tco.other_pay_quantity AS pay_units,
                             tco.other_pay_total_gross AS pay_amount,
                             tco.is_taxable,
                             tco.schedule_occupation_id,
                             tch.project_location_id,
                             tch.project_employee_id,
                             tco.is_supplemental_pay,
                             tch.contract_id,
                             tch.union_local_id
                  FROM       Capspay.Tc_Timecard_Header tch
                  INNER JOIN Capspay.Tc_Other_Pay tco ON tco.timecard_header_id = tch.timecard_header_id
                                                         AND tco.is_deleted = 0
                  INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                    AND pb.is_deleted = 0
                  INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                       AND inv.is_deleted = 0
                  INNER JOIN Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                            AND ig.is_deleted = 0
                  INNER JOIN CapsPay.Cl_Project_Location cpl ON cpl.project_location_id = tch.project_location_id
                                                                AND cpl.is_deleted = 0
                  WHERE      tch.is_deleted = 0
                             AND ig.invoice_group_id = @P_Invoice_Group_Id
                             AND tch.timecard_type_id != 5) a

          CREATE INDEX Ix_#tmp_gross_lines_timecard_header_id
            ON #tmp_gross_lines(timecard_header_id)

          CREATE INDEX Ix_#tmp_gross_lines_project_employee_id
            ON #tmp_gross_lines(project_employee_id)

          CREATE INDEX Ix_#tmp_gross_lines_contract_id_union_local_id
            ON #tmp_gross_lines(contract_id, union_local_id)

          CREATE INDEX Ix_#tmp_gross_lines_work_start_date
            ON #tmp_gross_lines(work_start_date)

          INSERT INTO CapsPay.Pr_Invoice_Messages
                      (invoice_id,
                       invoice_sheet_id,
                       message_type,
                       message,
                       is_deleted,
                       created_on,
                       created_by,
                       invoice_group_id,
                       severity)
          (SELECT          DISTINCT
                           NULL,
                           NULL,
                           'GTN',
                           (CONCAT('Deduction calculation is aborted, Timecard ', tch.timecard_header_id, ' has union deductions with effective dates between the date range specified.')),
                           0,
                           GETDATE(),
                           MAX(inv.updated_by),
                           @P_Invoice_Group_Id,
                           'E'
           FROM            Capspay.Tc_Timecard_Header tch
           INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                  AND pb.is_deleted = 0
           INNER JOIN      Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                     AND inv.invoice_group_id = @P_Invoice_Group_Id
                                                     AND inv.is_deleted = 0
           INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                      AND proj.is_deleted = 0
           INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                   AND cl.is_deleted = 0
           LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                         AND tcha.is_deleted = 0
           INNER JOIN      #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
           INNER JOIN      Capspay.Em_Project_Employee proj_emp ON proj_emp.project_employee_id = ISNULL(tcg.project_employee_id, tch.project_employee_id)
                                                                   AND proj_emp.is_deleted = 0
           INNER JOIN      Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = emp.eor_employee_id
                                                          AND cl.eor_id = emp.eor_id
                                                          AND emp.is_deleted = 0
           INNER JOIN      CapsPay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = emp.eor_employee_master_id
                                                                        AND emp_master.is_deleted = 0
           INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                                AND emp_type.is_deleted = 0
           INNER JOIN      Capspay.Hg_Union_Contract_Deduction un_ded ON proj_emp.union_contract_id = un_ded.union_contract_id
                                                                         AND COALESCE(un_ded.effective_date, '2001-01-01') > tcg.work_start_date
                                                                         AND COALESCE(un_ded.effective_date, '2001-01-01') <= tcg.work_end_date
                                                                         AND (COALESCE(un_ded.pay_cycle, '') = ''
                                                                               OR COALESCE(un_ded.pay_cycle, '') = 'AP'
                                                                               OR COALESCE(un_ded.pay_cycle, '') = 'C'
                                                                               OR COALESCE(un_ded.pay_cycle, '') = 'PC'
                                                                               OR COALESCE(un_ded.pay_cycle, '') = emp.pay_frequency)
                                                                         AND un_ded.is_deleted = 0
                                                                         AND un_ded.is_active = 1
           INNER JOIN      Capspay.Hg_Union_Contract un_cont ON un_ded.union_contract_id = un_cont.union_contract_id
                                                                AND ISNULL(tcg.contract_id, tch.contract_id) = un_cont.contract_id
                                                                AND un_cont.is_deleted = 0
           INNER JOIN      Capspay.Ax_Union_Local unionLoc ON un_cont.union_local_id = unionLoc.union_local_id
                                                              AND unionLoc.is_deleted = 0
           WHERE           tch.is_deleted = 0
                           AND ISNULL(tcha.is_negative_adjustment, 0) = 0
                           AND tch.timecard_type_id = 5
           GROUP           BY
            tch.eor_employee_id,
            tch.timecard_header_id)

          SET @V_Invalid_Hrc_Deductions = ISNULL(@@ROWCOUNT, 0)

          IF @V_Invalid_Hrc_Deductions > 0
            BEGIN
                SELECT CONCAT('Deduction calculation is aborted, Invg ', @P_Invoice_Group_Id, ' has deductions in invalid date Range') AS errorMessage
            END
          ELSE IF @Is_Pension_Adjustment = 0
            BEGIN
                IF OBJECT_ID('tempdb..#tmp_eoremp_deds') IS NOT NULL
                  DROP TABLE #tmp_eoremp_deds;

                SELECT          emp.eor_employee_id,
                                MIN(tch.timecard_header_id) AS Timecard_header_id,
                                un_cont.union_contract_id,
                                emp_ded.deduction_type_id,
                                emp_ded.[description],
                                MAX(COALESCE(emp_ded.effective_date, '2001-01-01')) AS effective_date,
                                emp_ded.client_id,
                                ISNULL(emp_ded.is_restrict_to_client_parent, 0) AS Is_Restrict_To_Client_Parent,
                                0 AS dup_child_ded,
                                emp_ded.eor_employee_deduction_id
                INTO            #tmp_eoremp_deds
                FROM            Capspay.Tc_Timecard_Header tch
                INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                       AND pb.is_deleted = 0
                INNER JOIN      Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                          AND inv.invoice_group_id = @P_Invoice_Group_Id
                                                          AND inv.is_deleted = 0
                INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                           AND proj.is_deleted = 0
                INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                        AND cl.is_deleted = 0
                LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                              AND tcha.is_deleted = 0
                INNER JOIN      #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
                INNER JOIN      Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = emp.eor_employee_id
                                                               AND cl.eor_id = emp.eor_id
                                                               AND emp.is_deleted = 0
                INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                                     AND emp_type.is_deleted = 0
                INNER JOIN      Capspay.Eo_Eor_Employee_Deduction emp_ded ON emp.eor_employee_id = emp_ded.eor_employee_id
                                                                             AND emp_ded.calc_by = 'F'
                                                                             AND (COALESCE(emp_ded.union_local_id, '') = ''
                                                                                   OR emp_ded.union_local_id = tch.union_local_id)
                                                                             AND COALESCE(emp_ded.effective_date, '2001-01-01') <= CONVERT(DATETIME, @P_Pay_Date)
                                                                             AND (COALESCE(emp_ded.pay_cycle, '') = ''
                                                                                   OR COALESCE(emp_ded.pay_cycle, '') = 'AP'
                                                                                   OR COALESCE(emp_ded.pay_cycle, '') = 'C'
                                                                                   OR COALESCE(emp_ded.pay_cycle, '') = 'PC'
                                                                                   OR COALESCE(emp_ded.pay_cycle, '') = emp.pay_frequency)
                                                                             AND ((COALESCE(emp_ded.client_id, 0) = 0
                                                                                    OR (emp_ded.client_id = cl.client_id
                                                                                        AND emp_ded.is_restrict_to_client_parent = 0))
                                                                                   OR (ISNULL(emp_ded.client_id, 0) = 0
                                                                                        OR (emp_ded.client_id = ISNULL(cl.client_parent_id, cl.client_id)
                                                                                            AND emp_ded.is_restrict_to_client_parent = 1)))
                                                                             AND emp_ded.is_deleted = 0
                LEFT OUTER JOIN Capspay.Pr_Invoice_Group ig ON emp_ded.invoice_group_id = ig.invoice_group_id
                                                               AND ig.is_deleted = 0
                INNER JOIN      Capspay.Pr_Deduction_Type ded_type ON emp_ded.deduction_type_id = ded_type.deduction_type_id
                                                                      AND (ded_type.deduction_type != 'RECB'
                                                                            OR COALESCE(ig.is_finalized, 0) = 1)
                                                                      AND ded_type.is_deleted = 0
                INNER JOIN      Capspay.Hg_Union_Contract un_cont ON ISNULL(tcg.contract_id, tch.contract_id) = un_cont.contract_id
                                                                     AND ISNULL(tcg.union_local_id, tch.union_local_id) = un_cont.union_local_id
                                                                     AND un_cont.is_deleted = 0
                WHERE           tch.is_deleted = 0
                                AND ISNULL(tcha.is_negative_adjustment, 0) = 0
                                AND COALESCE(emp_ded.pay_cycle, emp.pay_frequency) != 'AP'
                                AND ((COALESCE(emp_ded.pay_cycle, emp.pay_frequency) = 'AP')
                                      OR tch.timecard_header_id IS NOT NULL)
                GROUP           BY
                  emp.eor_employee_id,
                  -- tch.timecard_header_id,
                  un_cont.union_contract_id,
                  emp_ded.deduction_type_id,
                  emp_ded.[description],
                  emp_ded.client_id,
                  ISNULL(emp_ded.is_restrict_to_client_parent, 0),
                  emp_ded.eor_employee_deduction_id
                ORDER           BY
                  emp.eor_employee_id,
                  -- tch.timecard_header_id,
                  un_cont.union_contract_id,
                  emp_ded.deduction_type_id,
                  emp_ded.[description]

                INSERT INTO #tmp_eoremp_deds
                            (eor_employee_id,
                             timecard_header_id,
                             union_contract_id,
                             deduction_type_id,
                             description,
                             effective_date,
                             client_id,
                             is_restrict_to_client_parent,
                             dup_child_ded,
                             eor_employee_deduction_id)
                SELECT          emp.eor_employee_id,
                                tch.timecard_header_id,
                                un_cont.union_contract_id,
                                emp_ded.deduction_type_id,
                                emp_ded.[description],
                                MAX(COALESCE(emp_ded.effective_date, '2001-01-01')) AS effective_date,
                                emp_ded.client_id,
                                ISNULL(emp_ded.is_restrict_to_client_parent, 0) AS Is_Restrict_To_Client_Parent,
                                0 AS dup_child_ded,
                                emp_ded.eor_employee_deduction_id
                FROM            Capspay.Tc_Timecard_Header tch
                INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                       AND pb.is_deleted = 0
                INNER JOIN      Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                          AND inv.invoice_group_id = @P_Invoice_Group_Id
                                                          AND inv.is_deleted = 0
                INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                           AND proj.is_deleted = 0
                INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                        AND cl.is_deleted = 0
                LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                              AND tcha.is_deleted = 0
                --INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                --                                               AND tcd.is_deleted = 0
                INNER JOIN      #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
                INNER JOIN      Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = emp.eor_employee_id
                                                               AND cl.eor_id = emp.eor_id
                                                               AND emp.is_deleted = 0
                INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                                     AND emp_type.is_deleted = 0
                INNER JOIN      Capspay.Eo_Eor_Employee_Deduction emp_ded ON emp.eor_employee_id = emp_ded.eor_employee_id
                                                                             --  AND emp_ded.calc_by = 'P'
                                                                             AND (COALESCE(emp_ded.union_local_id, '') = ''
                                                                                   OR emp_ded.union_local_id = tch.union_local_id)
                                                                             AND COALESCE(emp_ded.effective_date, '2001-01-01') <= @P_Pay_Date
                                                                             AND (COALESCE(emp_ded.pay_cycle, '') = ''
                                                                                   OR COALESCE(emp_ded.pay_cycle, '') = 'AP'
                                                                                   OR COALESCE(emp_ded.pay_cycle, '') = 'C'
                                                                                   OR COALESCE(emp_ded.pay_cycle, '') = 'PC'
                                                                                   OR COALESCE(emp_ded.pay_cycle, '') = emp.pay_frequency)
                                                                             AND ((COALESCE(emp_ded.client_id, 0) = 0
                                                                                    OR (emp_ded.client_id = cl.client_id
                                                                                        AND emp_ded.is_restrict_to_client_parent = 0))
                                                                                   OR (ISNULL(emp_ded.client_id, 0) = 0
                                                                                        OR (emp_ded.client_id = ISNULL(cl.client_parent_id, cl.client_id)
                                                                                            AND emp_ded.is_restrict_to_client_parent = 1)))
                                                                             AND emp_ded.is_deleted = 0
                LEFT OUTER JOIN Capspay.Pr_Invoice_Group ig ON emp_ded.invoice_group_id = ig.invoice_group_id
                                                               AND ig.is_deleted = 0
                INNER JOIN      Capspay.Pr_Deduction_Type ded_type ON emp_ded.deduction_type_id = ded_type.deduction_type_id
                                                                      AND (ded_type.deduction_type != 'RECB'
                                                                            OR COALESCE(ig.is_finalized, 0) = 1)
                                                                      AND ded_type.is_deleted = 0
                INNER JOIN      Capspay.Hg_Union_Contract un_cont ON ISNULL(tcg.contract_id, tch.contract_id) = un_cont.contract_id
                                                                     AND ISNULL(tcg.union_local_id, tch.union_local_id) = un_cont.union_local_id
                                                                     AND un_cont.is_deleted = 0
                WHERE           tch.is_deleted = 0
                                AND ISNULL(tcha.is_negative_adjustment, 0) = 0
                                AND (COALESCE(emp_ded.pay_cycle, emp.pay_frequency) = 'AP'
                                      OR emp_ded.calc_by = 'P')
                --AND ( ( COALESCE(emp_ded.pay_cycle, emp.PAY_FREQUENCY) = 'AP' )
                --       OR tch.timecard_header_id IS NOT NULL )
                GROUP           BY
                  emp.eor_employee_id,
                  tch.timecard_header_id,
                  un_cont.union_contract_id,
                  emp_ded.deduction_type_id,
                  emp_ded.[description],
                  emp_ded.client_id,
                  ISNULL(emp_ded.is_restrict_to_client_parent, 0),
                  emp_ded.eor_employee_deduction_id
                ORDER           BY
                  emp.eor_employee_id,
                  tch.timecard_header_id,
                  un_cont.union_contract_id,
                  emp_ded.deduction_type_id,
                  emp_ded.[description]

                UPDATE C
                SET    dup_child_ded = 1
                FROM   #tmp_eoremp_deds c
                       JOIN Capspay.Cl_Client cl ON cl.client_id = c.client_id
                                                    AND cl.is_deleted = 0
                       JOIN #tmp_eoremp_deds p ON p.deduction_type_id = c.deduction_type_id
                                                  AND p.eor_employee_id = c.eor_employee_id
                                                  AND p.client_id = cl.client_parent_id
                WHERE  C.is_restrict_to_client_parent = 0
                       AND p.is_restrict_to_client_parent = 1

                /*remove duplicate deduction of child client*/
                DELETE FROM #tmp_eoremp_deds
                WHERE  dup_child_ded = 1

                IF OBJECT_ID('tempdb..#tmp_union_deds') IS NOT NULL
                  DROP TABLE #tmp_union_deds;

                SELECT          emp.eor_employee_id,
                                tch.timecard_header_id,
                                un_ded.union_contract_id,
                                un_ded.deduction_type_id,
                                MAX(COALESCE(un_ded.effective_date, '2001-01-01')) AS effective_date,
                                NULL AS work_start_date
                INTO            #tmp_union_deds
                FROM            Capspay.Tc_Timecard_Header tch
                INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                       AND pb.is_deleted = 0
                INNER JOIN      Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                          AND inv.invoice_group_id = @P_Invoice_Group_Id
                                                          AND inv.is_deleted = 0
                INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                           AND proj.is_deleted = 0
                INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                        AND cl.is_deleted = 0
                LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                              AND tcha.is_deleted = 0
                --INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                --                                               AND tcd.is_deleted = 0
                INNER JOIN      #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
                INNER JOIN      Capspay.Em_Project_Employee proj_emp ON proj_emp.project_employee_id = ISNULL(tcg.project_employee_id, tch.project_employee_id)
                                                                        AND proj_emp.is_deleted = 0
                INNER JOIN      Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = emp.eor_employee_id
                                                               AND cl.eor_id = emp.eor_id
                                                               AND emp.is_deleted = 0
                INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                                     AND emp_type.is_deleted = 0
                INNER JOIN      Capspay.Hg_Union_Contract_Deduction un_ded ON proj_emp.union_contract_id = un_ded.union_contract_id
                                                                              -- AND COALESCE(un_ded.effective_date, '2001-01-01') <= @Pay_Date 
                                                                              AND COALESCE(un_ded.effective_date, '2001-01-01') <= tcg.work_start_date
                                                                              AND (COALESCE(un_ded.pay_cycle, '') = ''
                                                                                    OR COALESCE(un_ded.pay_cycle, '') = 'AP'
                                                                                    OR COALESCE(un_ded.pay_cycle, '') = 'C'
                                                                                    OR COALESCE(un_ded.pay_cycle, '') = 'PC'
                                                                                    OR COALESCE(un_ded.pay_cycle, '') = emp.pay_frequency)
                                                                              AND un_ded.is_deleted = 0
                INNER JOIN      Capspay.Hg_Union_Contract un_cont ON un_ded.union_contract_id = un_cont.union_contract_id
                                                                     AND ISNULL(tcg.contract_id, tch.contract_id) = un_cont.contract_id
                                                                     AND un_cont.is_deleted = 0
                INNER JOIN      Capspay.Ax_Union_Local unionLoc ON un_cont.union_local_id = unionLoc.union_local_id
                                                                   AND unionLoc.is_deleted = 0
                WHERE           tch.is_deleted = 0
                                AND ISNULL(tcha.is_negative_adjustment, 0) = 0
                GROUP           BY
                  emp.eor_employee_id,
                  tch.timecard_header_id,
                  un_ded.union_contract_id,
                  un_ded.deduction_type_id,
                  tcg.work_start_date
                HAVING
                  MAX(COALESCE(un_ded.effective_date, '2001-01-01')) <= MIN(tcg.work_start_date)
                ORDER           BY
                  emp.eor_employee_id,
                  tch.timecard_header_id,
                  un_ded.union_contract_id,
                  un_ded.deduction_type_id

                -- 
                -- Main query
                -- 
                SELECT          DISTINCT
                                'EOR' AS deductionType,
                                tch.timecard_header_id AS timecardHeaderId,
                                --  zz_eoremp_deds.union_contract_id,
                                0 AS contractUnionId,
                                emp.eor_employee_id AS eorEmployeeId,
                                emp_m.ssn AS ssn,
                                CASE
                                  WHEN COALESCE(ded_class.symmetry_tax_id, 0) > 0 THEN
                                    1
                                  ELSE
                                    0
                                END AS isPreTax,
                                COALESCE(ded_class.symmetry_tax_id, 0) AS symmetryTaxId,
                                emp_ded.priority,
                                emp_ded.eor_employee_deduction_id AS eorEmployeeDeductionId,
                                NULL AS contractUnionDeductionId,
                                NULL AS batchDeductionId,
                                one_Ded.timecard_deduction_id AS timecardDeductionId,
                                0 AS isOneTimeDeduction,
                                emp_ded.pr_vendor_id AS vendorId,
                                emp.pay_frequency AS payFrequency,
                                emp_type.employee_type AS employeeType,
                                emp_type.is_symmetry_nra AS isSymmetryNRA,
                                pb.batch_id AS batchId,
                                tch.start_of_week AS startOfWeek,
                                CASE
                                  WHEN emp.pay_frequency = 'D' THEN
                                    work_period_d
                                  WHEN emp.pay_frequency = 'W' THEN
                                    work_period_w
                                  WHEN emp.pay_frequency = 'BW' THEN
                                    work_period_bw
                                  WHEN emp.pay_frequency = 'SM' THEN
                                    work_period_sm
                                  WHEN emp.pay_frequency = 'M' THEN
                                    work_period_m
                                  WHEN emp.pay_frequency = 'Q' THEN
                                    work_period_q
                                  WHEN emp.pay_frequency = 'SA' THEN
                                    work_period_sa
                                  WHEN emp.pay_frequency = 'A' THEN
                                    work_period_a
                                  ELSE
                                    work_period_w
                                END AS workPeriod,
                                MONTH(tch.start_of_week) AS workMonth,
                                DATEPART(QUARTER, tch.start_of_week) AS workQuarter,
                                CASE
                                  WHEN emp.pay_frequency = 'D' THEN
                                    work_period_d
                                  WHEN emp.pay_frequency = 'W' THEN
                                    work_period_w
                                  WHEN emp.pay_frequency = 'BW' THEN
                                    work_period_bw
                                  WHEN emp.pay_frequency = 'SM' THEN
                                    work_period_sm
                                  WHEN emp.pay_frequency = 'M' THEN
                                    work_period_m
                                  WHEN emp.pay_frequency = 'Q' THEN
                                    work_period_q
                                  WHEN emp.pay_frequency = 'SA' THEN
                                    work_period_sa
                                  WHEN emp.pay_frequency = 'A' THEN
                                    work_period_a
                                  ELSE
                                    work_period_w
                                END AS payPeriod,
                                MONTH(pb.pay_date) AS payMonth,
                                DATEPART(QUARTER, pb.pay_date) AS payQuarter,
                                COALESCE(ded_type.deduction_type_id, -2) AS deductionTypeId,
                                COALESCE(ded_type.[description], '') AS description,
                                COALESCE(emp_ded.calc_by, '') AS calculateBy,
                                COALESCE(emp_ded.calc_on, '') AS calcOn,
                                0.00 AS calculateOn,
                                COALESCE(emp_ded.calc_rate, 0) AS calculateRate,
                                CASE
                                  WHEN emp_ded.cap_lifetime_amt IS NOT NULL
                                       AND emp_ded.cap_lifetime_amt > 0
                                       AND emp_ded.cap_lifetime_amt < CASE
                                                                        WHEN ded_type.cap_lifetime_amt > 0 THEN
                                                                          ded_type.cap_lifetime_amt
                                                                        ELSE
                                                                          999999
                                                                      END THEN
                                    emp_ded.cap_lifetime_amt
                                  ELSE
                                    COALESCE(ded_type.cap_lifetime_amt, 0)
                                END AS capLifetimeAmount,
                                CASE
                                  WHEN emp_ded.cap_ytd_amt IS NOT NULL
                                       AND emp_ded.cap_ytd_amt > 0
                                       AND emp_ded.cap_ytd_amt <= CASE
                                                                    WHEN ded_type.cap_ytd_amt > 0 THEN
                                                                      ded_type.cap_ytd_amt
                                                                    ELSE
                                                                      999999
                                                                  END
                                       AND emp_ded.cap_ytd_amt <= COALESCE(ded_Limit.ytd_limit, 999999) THEN
                                    emp_ded.cap_ytd_amt
                                  WHEN ded_type.cap_ytd_amt IS NOT NULL
                                       AND ded_type.cap_ytd_amt > 0
                                       AND ded_type.cap_ytd_amt <= COALESCE(ded_Limit.ytd_limit, 999999) THEN
                                    ded_type.cap_ytd_amt
                                  ELSE
                                    COALESCE(ded_Limit.ytd_limit, 0)
                                END AS capYtdAmount,
                                CASE
                                  WHEN emp_ded.cap_work_period_amt IS NOT NULL
                                       AND emp_ded.cap_work_period_amt > 0
                                       AND emp_ded.cap_work_period_amt < CASE
                                                                           WHEN ded_type.cap_work_period_amt > 0 THEN
                                                                             ded_type.cap_work_period_amt
                                                                           ELSE
                                                                             999999
                                                                         END THEN
                                    emp_ded.cap_work_period_amt
                                  ELSE
                                    COALESCE(ded_type.cap_work_period_amt, 0)
                                END AS capWorkPeriodAmount,
                                CASE
                                  WHEN emp_ded.cap_month_amt IS NOT NULL
                                       AND emp_ded.cap_month_amt > 0
                                       AND emp_ded.cap_month_amt < CASE
                                                                     WHEN ded_type.cap_month_amt > 0 THEN
                                                                       ded_type.cap_month_amt
                                                                     ELSE
                                                                       999999
                                                                   END THEN
                                    emp_ded.cap_month_amt
                                  ELSE
                                    COALESCE(ded_type.cap_month_amt, 0)
                                END AS capMonthAmount,
                                CASE
                                  WHEN emp_ded.cap_check_amt IS NOT NULL
                                       AND emp_ded.cap_check_amt > 0
                                       AND emp_ded.cap_check_amt < CASE
                                                                     WHEN ded_type.cap_check_amt > 0 THEN
                                                                       ded_type.cap_check_amt
                                                                     ELSE
                                                                       999999
                                                                   END THEN
                                    emp_ded.cap_check_amt
                                  ELSE
                                    COALESCE(ded_type.cap_check_amt, 0)
                                END AS capCheckAmount,
                                COALESCE(emp_ded.is_zero_net, 0) AS isZeroNet,
                                0 AS isNotTaken,
                                COALESCE(emp_ded.emp_match_pct, 0) AS employeeMatchPercent,
                                COALESCE(emp_ded.emp_match_amt, 0) AS employeeMatchAmount,
                                COALESCE(emp_ded.is_active, 0) AS isActive,
                                COALESCE(emp_ded.inactive_reason, '') AS inActiveReason,
                                CASE
                                  WHEN DATEDIFF(YEAR, COALESCE(emp_m.birth_date, GETDATE()), @P_Pay_Date) >= COALESCE(ded_Limit.min_age_for_top_up, 999)
                                       AND emp_ded.cap_ytd_catchup_amt IS NOT NULL
                                       AND emp_ded.cap_ytd_catchup_amt > 0
                                       AND emp_ded.cap_ytd_catchup_amt <= COALESCE(ded_Limit.top_up_limit, 999999) THEN
                                    emp_ded.cap_ytd_catchup_amt
                                  WHEN DATEDIFF(YEAR, COALESCE(emp_m.birth_date, GETDATE()), @P_Pay_Date) >= COALESCE(ded_Limit.min_age_for_top_up, 999) THEN
                                    COALESCE(ded_Limit.top_up_limit, 0)
                                  ELSE
                                    0
                                END AS topUpLimit,
                                COALESCE(emp_ded.net_check_min, 0) AS netCheckMin,
                                COALESCE(emp_ded.pay_cycle, emp.pay_frequency) AS payCycle,
                                ded_type.is_billable_deduction AS isBillableDeduction,
                                COALESCE(un.union_id, '') AS unionId,
                                0 isExcludeVacation,
                                0 isExcludeHoliday,
                                emp_ded.tk1_val AS tk1Value,
                                emp_ded.tk2_val AS tk2Value,
                                emp_ded.tk3_val AS tk3Value,
                                emp_ded.tk4_val AS tk4Value,
                                emp_ded.tk5_val AS tk5Value,
                                emp_ded.tk6_val AS tk6Value,
                                emp_ded.tk7_val AS tk7Value,
                                emp_ded.tk8_val AS tk8Value,
                                emp_ded.tk9_val AS tk9Value,
                                emp_ded.tk10_val AS tk10Value,
                                ded_class.[description] AS deductionClass,
                                ded_type.deduction_type AS strdeductionType,
                                emp_type.employee_type_id AS employeeTypeId,
                                NULL AS note,
                                NULL AS workStartDate,
                                NULL AS effectiveDate
                FROM            Capspay.Tc_Timecard_Header tch
                INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                       AND pb.is_deleted = 0
                INNER JOIN      Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                          AND inv.invoice_group_id = @P_Invoice_Group_Id
                                                          AND inv.is_deleted = 0
                INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                           AND proj.is_deleted = 0
                INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                        AND cl.is_deleted = 0
                LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                              AND tcha.is_deleted = 0
                --INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                --                                               AND tcd.is_deleted = 0
                INNER JOIN      #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
                INNER JOIN      Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = emp.eor_employee_id
                                                               AND cl.eor_id = emp.eor_id
                                                               AND emp.is_deleted = 0
                INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                        AND emp_m.is_deleted = 0
                INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                                     AND emp_type.is_deleted = 0
                INNER JOIN      Capspay.Eo_Eor_Employee_Deduction emp_ded ON emp.eor_employee_id = emp_ded.eor_employee_id
                                                                             AND (COALESCE(emp_ded.union_local_id, '') = ''
                                                                                   OR emp_ded.union_local_id = tch.union_local_id)
                                                                             AND COALESCE(emp_ded.effective_date, '2001-01-01') <= @P_Pay_Date
                                                                             AND (COALESCE(emp_ded.pay_cycle, '') = ''
                                                                                   OR COALESCE(emp_ded.pay_cycle, '') = 'AP'
                                                                                   OR COALESCE(emp_ded.pay_cycle, '') = 'C'
                                                                                   OR COALESCE(emp_ded.pay_cycle, '') = 'PC'
                                                                                   OR COALESCE(emp_ded.pay_cycle, '') = emp.pay_frequency)
                                                                             AND ((COALESCE(emp_ded.client_id, 0) = 0
                                                                                    OR (emp_ded.client_id = cl.client_id
                                                                                        AND emp_ded.is_restrict_to_client_parent = 0))
                                                                                   OR (ISNULL(emp_ded.client_id, 0) = 0
                                                                                        OR (emp_ded.client_id = ISNULL(cl.client_parent_id, cl.client_id)
                                                                                            AND emp_ded.is_restrict_to_client_parent = 1)))
                                                                             AND emp_ded.is_deleted = 0
                LEFT OUTER JOIN Capspay.Ax_Union_Local un ON un.union_local_id = emp_ded.union_local_id
                                                             AND un.is_deleted = 0
                INNER JOIN      #tmp_eoremp_deds ON emp.eor_employee_id = #tmp_Eoremp_Deds.eor_employee_id
                                                    AND tch.timecard_header_id = #tmp_Eoremp_Deds.timecard_header_id
                                                    AND emp_ded.deduction_type_id = #tmp_Eoremp_Deds.deduction_type_id
                                                    AND emp_ded.[description] = #tmp_Eoremp_Deds.[description]
                                                    AND COALESCE(emp_ded.effective_date, '2001-01-01') = #tmp_Eoremp_Deds.effective_date
                                                    AND #tmp_Eoremp_Deds.eor_employee_deduction_id = emp_ded.eor_employee_deduction_id
                LEFT OUTER JOIN Capspay.Pr_Invoice_Group ig ON emp_ded.invoice_group_id = ig.invoice_group_id
                                                               AND ig.is_deleted = 0
                INNER JOIN      Capspay.Pr_Deduction_Type ded_type ON emp_ded.deduction_type_id = ded_type.deduction_type_id
                                                                      AND (ded_type.deduction_type != 'RECB'
                                                                            OR COALESCE(ig.is_sent_to_accounting, 0) = 1)
                                                                      AND ded_type.is_deleted = 0
                INNER JOIN      Capspay.Pr_Deduction_Class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
                                                                        AND ded_class.is_deleted = 0
                LEFT OUTER JOIN Capspay.Pr_Deduction_Limit ded_limit ON ded_class.symmetry_tax_id = ded_Limit.symmetry_tax_id
                                                                        AND ded_Limit.[year] = YEAR(@P_Pay_Date)
                                                                        AND ded_Limit.is_deleted = 0
                LEFT OUTER JOIN Capspay.Tc_Timecard_Deduction one_ded ON emp_ded.eor_employee_deduction_id = one_Ded.eor_employee_deduction_id
                                                                         AND tch.timecard_header_id = one_Ded.timecard_header_id
                                                                         AND one_Ded.update_count != 0
                                                                         AND one_Ded.is_deleted = 0
                WHERE           tch.is_deleted = 0
                                AND emp_ded.is_active = 1
                                AND ISNULL(tcha.is_negative_adjustment, 0) = 0
                                AND one_Ded.eor_employee_deduction_id IS NULL
                                AND ((COALESCE(emp_ded.pay_cycle, emp.pay_frequency) = 'AP')
                                      OR tch.timecard_header_id IS NOT NULL)
                -- GROUP BY emp.eor_employee_id, workPeriod, idTimecardHeader, zz_eoremp_deds.union_contract_id, emp_ded.eor_employee_deduction_id           
                -- 
                -- 
                UNION ALL
                -- 
                -- 
                SELECT          DISTINCT
                                'UNION' AS deductionType,
                                tch.timecard_header_id AS timecardHeaderId,
                                #tmp_Union_Deds.union_contract_id AS contractUnionId,
                                emp.eor_employee_id AS eorEmployeeId,
                                emp_m.ssn AS ssn,
                                CASE
                                  WHEN COALESCE(ded_class.symmetry_tax_id, 0) > 0 THEN
                                    1
                                  ELSE
                                    0
                                END AS isPreTax,
                                COALESCE(ded_class.symmetry_tax_id, 0) AS symmetryTaxId,
                                un_ded.priority,
                                NULL AS eorEmployeeDeductionId,
                                un_ded.union_contract_deduction_id AS contractUnionDeductionId,
                                NULL AS batchDeductionId,
                                one_Ded.timecard_deduction_id AS timecardDeductionId,
                                0 AS isOneTimeDeduction,
                                un_ded.pr_vendor_id AS vendorId,
                                emp.pay_frequency AS payFrequency,
                                emp_type.employee_type AS employeeType,
                                emp_type.is_symmetry_nra AS isSymmetryNRA,
                                pb.batch_id AS batchId,
                                tch.start_of_week AS startOfWeek,
                                CASE
                                  WHEN emp.pay_frequency = 'D' THEN
                                    work_period_d
                                  WHEN emp.pay_frequency = 'W' THEN
                                    work_period_w
                                  WHEN emp.pay_frequency = 'BW' THEN
                                    work_period_bw
                                  WHEN emp.pay_frequency = 'SM' THEN
                                    work_period_sm
                                  WHEN emp.pay_frequency = 'M' THEN
                                    work_period_m
                                  WHEN emp.pay_frequency = 'Q' THEN
                                    work_period_q
                                  WHEN emp.pay_frequency = 'SA' THEN
                                    work_period_sa
                                  WHEN emp.pay_frequency = 'A' THEN
                                    work_period_a
                                  ELSE
                                    work_period_w
                                END AS workPeriod,
                                MONTH(tch.start_of_week) AS workMonth,
                                DATEPART(QUARTER, tch.start_of_week) AS workQuarter,
                                CASE
                                  WHEN emp.pay_frequency = 'D' THEN
                                    work_period_d
                                  WHEN emp.pay_frequency = 'W' THEN
                                    work_period_w
                                  WHEN emp.pay_frequency = 'BW' THEN
                                    work_period_bw
                                  WHEN emp.pay_frequency = 'SM' THEN
                                    work_period_sm
                                  WHEN emp.pay_frequency = 'M' THEN
                                    work_period_m
                                  WHEN emp.pay_frequency = 'Q' THEN
                                    work_period_q
                                  WHEN emp.pay_frequency = 'SA' THEN
                                    work_period_sa
                                  WHEN emp.pay_frequency = 'A' THEN
                                    work_period_a
                                  ELSE
                                    work_period_w
                                END AS payPeriod,
                                MONTH(pb.pay_date) AS payMonth,
                                DATEPART(QUARTER, pb.pay_date) AS payQuarter,
                                COALESCE(ded_type.deduction_type_id, -2) AS deductionTypeId,
                                COALESCE(ded_type.[description], '') AS description,
                                COALESCE(un_ded.calc_by, '') AS calculateBy,
                                COALESCE(un_ded.calc_on, '') AS calcOn,
                                0.00 AS calculateOn,
                                COALESCE(un_ded.calc_rate, 0) AS calculateRate,
                                CASE
                                  WHEN un_ded.cap_lifetime_amt IS NOT NULL
                                       AND un_ded.cap_lifetime_amt > 0
                                       AND (un_ded.cap_lifetime_amt < COALESCE(ded_type.cap_lifetime_amt, 999999)
                                             OR COALESCE(ded_type.cap_lifetime_amt, 0) = 0) THEN
                                    un_ded.cap_lifetime_amt
                                  ELSE
                                    COALESCE(ded_type.cap_lifetime_amt, 0)
                                END AS capLifetimeAmount,
                                CASE
                                  WHEN un_ded.cap_ytd_amt IS NOT NULL
                                       AND un_ded.cap_ytd_amt > 0
                                       AND (un_ded.cap_ytd_amt <= COALESCE(ded_type.cap_ytd_amt, 9999999)
                                             OR COALESCE(ded_type.cap_ytd_amt, 0) = 0)
                                       AND (un_ded.cap_ytd_amt <= COALESCE(ded_limit.ytd_limit, 999999)
                                             OR COALESCE(ded_limit.ytd_limit, 999999) = 0) THEN
                                    un_ded.cap_ytd_amt
                                  WHEN ded_type.cap_ytd_amt IS NOT NULL
                                       AND ded_type.cap_ytd_amt > 0
                                       AND ded_type.cap_ytd_amt <= COALESCE(ded_limit.ytd_limit, 999999) THEN
                                    ded_type.cap_ytd_amt
                                  ELSE
                                    COALESCE(ded_limit.ytd_limit, 0)
                                END AS capYtdAmount,
                                CASE
                                  WHEN un_ded.cap_work_period_amt IS NOT NULL
                                       AND un_ded.cap_work_period_amt > 0
                                       AND un_ded.cap_work_period_amt > COALESCE(ded_type.cap_work_period_amt, 0) THEN
                                    un_ded.cap_work_period_amt
                                  ELSE
                                    COALESCE(ded_type.cap_work_period_amt, 0)
                                END AS capWorkPeriodAmount,
                                CASE
                                  WHEN un_ded.cap_month_amt IS NOT NULL
                                       AND un_ded.cap_month_amt > 0
                                       AND un_ded.cap_month_amt > COALESCE(ded_type.cap_month_amt, 0) THEN
                                    un_ded.cap_month_amt
                                  ELSE
                                    COALESCE(ded_type.cap_month_amt, 0)
                                END AS capMonthAmount,
                                CASE
                                  WHEN un_ded.cap_check_amt IS NOT NULL
                                       AND un_ded.cap_check_amt > 0
                                       AND un_ded.cap_check_amt > COALESCE(ded_type.cap_check_amt, 0) THEN
                                    un_ded.cap_check_amt
                                  ELSE
                                    COALESCE(ded_type.cap_check_amt, 0)
                                END AS capCheckAmount,
                                COALESCE(un_ded.is_zero_net, 0) AS isZeroNet,
                                0 AS isNotTaken,
                                COALESCE(un_ded.emp_match_pct, 0) AS employeeMatchPercent,
                                COALESCE(un_ded.emp_match_amt, 0) AS employeeMatchAmount,
                                COALESCE(un_ded.is_active, 0) AS isActive,
                                COALESCE(un_ded.inactive_reason, '') AS inActiveReason,
                                CASE
                                  WHEN DATEDIFF(YEAR, COALESCE(emp_m.birth_date, GETDATE()), @P_Pay_Date) >= COALESCE(ded_limit.min_age_for_top_up, 999)
                                       AND un_ded.cap_ytd_catchup_amt IS NOT NULL
                                       AND un_ded.cap_ytd_catchup_amt > 0
                                       AND un_ded.cap_ytd_catchup_amt <= COALESCE(ded_limit.top_up_limit, 999999) THEN
                                    un_ded.cap_ytd_catchup_amt
                                  WHEN DATEDIFF(YEAR, COALESCE(emp_m.birth_date, GETDATE()), @P_Pay_Date) >= COALESCE(ded_limit.min_age_for_top_up, 999) THEN
                                    COALESCE(ded_limit.top_up_limit, 0)
                                  ELSE
                                    0
                                END AS topUpLimit,
                                COALESCE(un_ded.net_check_min, 0) AS netCheckMin,
                                COALESCE(un_ded.pay_cycle, 'W') AS payCycle,
                                ded_type.is_billable_deduction AS isBillableDeduction,
                                unionLoc.union_id AS unionId,
                                CASE
                                  WHEN un_ded.union_contract_deduction_id IS NOT NULL THEN
                                    COALESCE(un_ded.is_exclude_vac, 0)
                                  ELSE
                                    0
                                END AS isExcludeVacation,
                                CASE
                                  WHEN un_ded.union_contract_deduction_id IS NOT NULL THEN
                                    COALESCE(un_ded.is_exclude_hol, 0)
                                  ELSE
                                    0
                                END AS isExcludeHoliday,
                                NULL AS tk1Value,
                                NULL AS tk2Value,
                                NULL AS tk3Value,
                                NULL AS tk4Value,
                                NULL AS tk5Value,
                                NULL AS tk6Value,
                                NULL AS tk7Value,
                                NULL AS tk8Value,
                                NULL AS tk9Value,
                                NULL AS tk10Value,
                                ded_class.[description] AS deductionClass,
                                ded_type.deduction_type AS strdeductionType,
                                emp_type.employee_type_id AS employeeTypeId,
                                NULL AS note,
                                #tmp_Union_Deds.work_start_date AS workStartDate,
                                un_ded.effective_date AS effectiveDate
                FROM            Capspay.Tc_Timecard_Header tch
                INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                       AND pb.is_deleted = 0
                INNER JOIN      Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                          AND inv.invoice_group_id = @P_Invoice_Group_Id
                                                          AND inv.is_deleted = 0
                INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                           AND proj.is_deleted = 0
                INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                        AND cl.is_deleted = 0
                LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                              AND tcha.is_deleted = 0
                --INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                --                                               AND tcd.is_deleted = 0
                INNER JOIN      #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
                INNER JOIN      Capspay.Em_Project_Employee proj_emp ON ISNULL(tcg.project_employee_id, tch.project_employee_id) = proj_emp.project_employee_id
                                                                        AND proj_emp.is_deleted = 0
                INNER JOIN      Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = emp.eor_employee_id
                                                               AND cl.eor_id = emp.eor_id
                                                               AND emp.is_deleted = 0
                INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                        AND emp_m.is_deleted = 0
                INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                                     AND emp_type.is_deleted = 0
                INNER JOIN      Capspay.Hg_Union_Contract_Deduction un_ded ON proj_emp.union_contract_id = un_ded.union_contract_id
                                                                              -- AND COALESCE(un_ded.effective_date, '2001-01-01') <= @Pay_Date 
                                                                              AND (COALESCE(un_ded.pay_cycle, '') = ''
                                                                                    OR COALESCE(un_ded.pay_cycle, '') = 'AP'
                                                                                    OR COALESCE(un_ded.pay_cycle, '') = 'C'
                                                                                    OR COALESCE(un_ded.pay_cycle, '') = 'PC'
                                                                                    OR COALESCE(un_ded.pay_cycle, '') = emp.pay_frequency)
                                                                              AND un_ded.is_active = 1
                                                                              AND un_ded.is_deleted = 0
                INNER JOIN      #tmp_union_deds ON emp.eor_employee_id = #tmp_Union_Deds.eor_employee_id
                                                   AND tch.timecard_header_id = #tmp_Union_Deds.timecard_header_id
                                                   AND un_ded.union_contract_id = #tmp_Union_Deds.union_contract_id
                                                   AND un_ded.deduction_type_id = #tmp_Union_Deds.deduction_type_id
                                                   AND un_ded.effective_date = #tmp_Union_Deds.effective_date
                INNER JOIN      Capspay.Hg_Union_Contract un_cont ON un_ded.union_contract_id = un_cont.union_contract_id
                                                                     AND ISNULL(tcg.contract_id, tch.contract_id) = un_cont.contract_id
                                                                     AND un_cont.is_deleted = 0
                INNER JOIN      Capspay.Ax_Union_Local unionLoc ON un_cont.union_local_id = unionLoc.union_local_id
                                                                   AND unionLoc.is_deleted = 0
                INNER JOIN      Capspay.Pr_Deduction_Type ded_type ON un_ded.deduction_type_id = ded_type.deduction_type_id
                                                                      AND ded_type.is_deleted = 0
                INNER JOIN      Capspay.Pr_Deduction_Class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
                                                                        AND ded_class.is_deleted = 0
                LEFT OUTER JOIN Capspay.Pr_Deduction_Limit ded_limit ON ded_class.symmetry_tax_id = ded_limit.symmetry_tax_id
                                                                        AND ded_limit.[year] = YEAR(@P_Pay_Date)
                                                                        AND ded_limit.is_deleted = 0
                LEFT OUTER JOIN Capspay.Tc_Timecard_Deduction one_Ded ON un_ded.union_contract_deduction_id = one_Ded.union_contract_deduction_id
                                                                         AND tch.timecard_header_id = one_Ded.timecard_header_id
                                                                         AND one_Ded.update_count != 0
                                                                         AND one_Ded.is_deleted = 0
                WHERE           tch.is_deleted = 0
                                AND un_ded.is_active = 1
                                AND ISNULL(tcha.is_negative_adjustment, 0) = 0
                                AND one_Ded.union_contract_deduction_id IS NULL
                -- 
                -- 
                UNION ALL
                -- 
                -- 
                SELECT          DISTINCT
                                'BATCH' AS deductionType,
                                tch.timecard_header_id AS timecardHeaderId,
                                --  un_cont.union_contract_id,
                                0 AS contractUnionId,
                                emp.eor_employee_id AS eorEmployeeId,
                                emp_m.ssn AS ssn,
                                CASE
                                  WHEN COALESCE(ded_class.symmetry_tax_id, 0) > 0 THEN
                                    1
                                  ELSE
                                    0
                                END AS isPreTax,
                                COALESCE(ded_class.symmetry_tax_id, 0) AS symmetryTaxId,
                                90 AS priority,
                                NULL AS eorEmployeeDeductionId,
                                NULL AS contractUnionDeductionId,
                                pb_ded.batch_deduction_id AS batchDeductionId,
                                one_Ded.timecard_deduction_id AS timecardDeductionId,
                                0 AS isOneTimeDeduction,
                                pb_ded.pr_vendor_id AS vendorId,
                                emp.pay_frequency AS payFrequency,
                                emp_type.employee_type AS employeeType,
                                emp_type.is_symmetry_nra AS isSymmetryNRA,
                                pb.batch_id AS batchId,
                                tch.start_of_week AS startOfWeek,
                                CASE
                                  WHEN emp.pay_frequency = 'D' THEN
                                    work_period_d
                                  WHEN emp.pay_frequency = 'W' THEN
                                    work_period_w
                                  WHEN emp.pay_frequency = 'BW' THEN
                                    work_period_bw
                                  WHEN emp.pay_frequency = 'SM' THEN
                                    work_period_sm
                                  WHEN emp.pay_frequency = 'M' THEN
                                    work_period_m
                                  WHEN emp.pay_frequency = 'Q' THEN
                                    work_period_q
                                  WHEN emp.pay_frequency = 'SA' THEN
                                    work_period_sa
                                  WHEN emp.pay_frequency = 'A' THEN
                                    work_period_a
                                  ELSE
                                    work_period_w
                                END AS workPeriod,
                                MONTH(tch.start_of_week) AS workMonth,
                                DATEPART(QUARTER, tch.start_of_week) AS workQuarter,
                                CASE
                                  WHEN emp.pay_frequency = 'D' THEN
                                    work_period_d
                                  WHEN emp.pay_frequency = 'W' THEN
                                    work_period_w
                                  WHEN emp.pay_frequency = 'BW' THEN
                                    work_period_bw
                                  WHEN emp.pay_frequency = 'SM' THEN
                                    work_period_sm
                                  WHEN emp.pay_frequency = 'M' THEN
                                    work_period_m
                                  WHEN emp.pay_frequency = 'Q' THEN
                                    work_period_q
                                  WHEN emp.pay_frequency = 'SA' THEN
                                    work_period_sa
                                  WHEN emp.pay_frequency = 'A' THEN
                                    work_period_a
                                  ELSE
                                    work_period_w
                                END AS payPeriod,
                                MONTH(pb.pay_date) AS payMonth,
                                DATEPART(QUARTER, pb.pay_date) AS payQuarter,
                                COALESCE(ded_type.deduction_type_id, -2) AS deductionTypeId,
                                COALESCE(ded_type.[description], '') AS description,
                                COALESCE(pb_ded.calc_by, '') AS calculateBy,
                                COALESCE(ded_type.calc_on, '') AS calcOn,
                                0.00 AS calculateOn,
                                COALESCE(pb_ded.calc_rate, 0) AS calculateRate,
                                COALESCE(ded_type.cap_lifetime_amt, 0) AS capLifetimeAmount,
                                CASE
                                  WHEN ded_type.cap_ytd_amt IS NOT NULL
                                       AND ded_type.cap_ytd_amt > 0
                                       AND ded_type.cap_ytd_amt <= COALESCE(ded_Limit.ytd_limit, 999999) THEN
                                    ded_type.cap_ytd_amt
                                  ELSE
                                    COALESCE(ded_Limit.ytd_limit, 0)
                                END AS capYtdAmount,
                                COALESCE(ded_type.cap_work_period_amt, 0) AS capWorkPeriodAmount,
                                COALESCE(ded_type.cap_month_amt, 0) AS capMonthAmount,
                                COALESCE(ded_type.cap_check_amt, 0) AS capCheckAmount,
                                0 AS isZeroNet,
                                0 AS isNotTaken,
                                0 AS employeeMatchPercent,
                                0 AS employeeMatchAmount,
                                1 AS isActive,
                                '' AS inActiveReason,
                                CASE
                                  WHEN DATEDIFF(YEAR, COALESCE(emp_m.birth_date, GETDATE()), @P_Pay_Date) >= COALESCE(ded_Limit.min_age_for_top_up, 999) THEN
                                    COALESCE(ded_Limit.top_up_limit, 0)
                                  ELSE
                                    0
                                END AS topUpLimit,
                                0 AS netCheckMin,
                                'BD' AS payCycle,
                                ded_type.is_billable_deduction AS isBillableDeduction,
                                '' AS unionId,
                                0 isExcludeVacation,
                                0 isExcludeHoliday,
                                pb_ded.tk1_val AS tk1Value,
                                pb_ded.tk2_val AS tk2Value,
                                pb_ded.tk3_val AS tk3Value,
                                pb_ded.tk4_val AS tk4Value,
                                pb_ded.tk5_val AS tk5Value,
                                pb_ded.tk6_val AS tk6Value,
                                pb_ded.tk7_val AS tk7Value,
                                pb_ded.tk8_val AS tk8Value,
                                pb_ded.tk9_val AS tk9Value,
                                pb_ded.tk10_val AS tk10Value,
                                ded_class.[description] AS deductionClass,
                                ded_type.deduction_type AS strdeductionType,
                                emp_type.employee_type_id AS employeeTypeId,
                                NULL AS note,
                                NULL AS workStartDate,
                                NULL AS effectiveDate
                FROM            Capspay.Tc_Timecard_Header tch
                INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                       AND pb.is_deleted = 0
                INNER JOIN      Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                          AND inv.invoice_group_id = @P_Invoice_Group_Id
                                                          AND inv.is_deleted = 0
                INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                           AND proj.is_deleted = 0
                INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                        AND cl.is_deleted = 0
                LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                              AND tcha.is_deleted = 0
                --INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                --                                               AND tcd.is_deleted = 0
                INNER JOIN      #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
                INNER JOIN      Capspay.Hg_Union_Contract un_cont ON ISNULL(tcg.contract_id, tch.contract_id) = un_cont.contract_id
                                                                     AND ISNULL(tcg.union_local_id, tch.union_local_id) = un_cont.union_local_id
                                                                     AND un_cont.is_deleted = 0
                INNER JOIN      Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = emp.eor_employee_id
                                                               AND cl.eor_id = emp.eor_id
                                                               AND emp.is_deleted = 0
                INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                        AND emp_m.is_deleted = 0
                INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                                     AND emp_type.is_deleted = 0
                INNER JOIN      Capspay.Pa_Batch_Deduction pb_ded ON pb_ded.batch_id = pb.batch_id
                                                                     AND pb_ded.is_deleted = 0
                INNER JOIN      Capspay.Pr_Deduction_Type ded_type ON pb_ded.deduction_type_id = ded_type.deduction_type_id
                                                                      AND ded_type.is_deleted = 0
                INNER JOIN      Capspay.Pr_Deduction_Class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
                                                                        AND ded_class.is_deleted = 0
                LEFT OUTER JOIN Capspay.Pr_Deduction_Limit ded_limit ON ded_class.symmetry_tax_id = ded_Limit.symmetry_tax_id
                                                                        AND ded_Limit.year = YEAR(@P_Pay_Date)
                                                                        AND ded_Limit.is_deleted = 0
                LEFT OUTER JOIN Capspay.Tc_Timecard_Deduction one_ded ON pb_ded.batch_deduction_id = one_ded.batch_deduction_id
                                                                         AND tch.timecard_header_id = one_Ded.timecard_header_id
                                                                         AND one_Ded.update_count != 0
                                                                         AND one_Ded.is_deleted = 0
                WHERE           tch.is_deleted = 0
                                AND ISNULL(tcha.is_negative_adjustment, 0) = 0
                                AND one_Ded.batch_deduction_id IS NULL
                -- 
                -- 
                UNION ALL
                -- 
                -- 
                SELECT          DISTINCT
                                '1-TIME' AS deductionType,
                                tch.timecard_header_id AS timecardHeaderId,
                                --  un_cont.union_contract_id,
                                0 AS contractUnionId,
                                emp.eor_employee_id AS eorEmployeeId,
                                emp_m.ssn AS ssn,
                                CASE
                                  WHEN COALESCE(ded_class.symmetry_tax_id, 0) > 0 THEN
                                    1
                                  ELSE
                                    0
                                END AS isPreTax,
                                COALESCE(ded_class.symmetry_tax_id, 0) AS symmetryTaxId,
                                CASE
                                  WHEN one_Ded.is_zero_net = 0 THEN
                                    0
                                  ELSE
                                    99
                                END AS priority,
                                one_Ded.eor_employee_deduction_id AS eorEmployeeDeductionId,
                                one_Ded.union_contract_deduction_id AS contractUnionDeductionId,
                                one_Ded.batch_deduction_id AS batchDeductionId,
                                one_Ded.timecard_deduction_id AS timecardDeductionId,
                                is_one_time_deduction AS isOneTimeDeduction,
                                one_Ded.pr_vendor_id AS vendorId,
                                emp.pay_frequency AS payFrequency,
                                emp_type.employee_type AS employeeType,
                                emp_type.is_symmetry_nra AS symmetryNRA,
                                pb.batch_id AS batchId,
                                tch.start_of_week AS startOfWeek,
                                CASE
                                  WHEN emp.pay_frequency = 'D' THEN
                                    work_period_d
                                  WHEN emp.pay_frequency = 'W' THEN
                                    work_period_w
                                  WHEN emp.pay_frequency = 'BW' THEN
                                    work_period_bw
                                  WHEN emp.pay_frequency = 'SM' THEN
                                    work_period_sm
                                  WHEN emp.pay_frequency = 'M' THEN
                                    work_period_m
                                  WHEN emp.pay_frequency = 'Q' THEN
                                    work_period_q
                                  WHEN emp.pay_frequency = 'SA' THEN
                                    work_period_sa
                                  WHEN emp.pay_frequency = 'A' THEN
                                    work_period_a
                                  ELSE
                                    work_period_w
                                END AS workPeriod,
                                MONTH(tch.start_of_week) AS workMonth,
                                DATEPART(QUARTER, tch.start_of_week) AS workQuarter,
                                CASE
                                  WHEN emp.pay_frequency = 'D' THEN
                                    work_period_d
                                  WHEN emp.pay_frequency = 'W' THEN
                                    work_period_w
                                  WHEN emp.pay_frequency = 'BW' THEN
                                    work_period_bw
                                  WHEN emp.pay_frequency = 'SM' THEN
                                    work_period_sm
                                  WHEN emp.pay_frequency = 'M' THEN
                                    work_period_m
                                  WHEN emp.pay_frequency = 'Q' THEN
                                    work_period_q
                                  WHEN emp.pay_frequency = 'SA' THEN
                                    work_period_sa
                                  WHEN emp.pay_frequency = 'A' THEN
                                    work_period_a
                                  ELSE
                                    work_period_w
                                END AS payPeriod,
                                MONTH(pb.pay_date) AS payMonth,
                                DATEPART(QUARTER, pb.pay_date) AS payQuarter,
                                COALESCE(ded_type.deduction_type_id, -2) AS deductionTypeId,
                                COALESCE(ded_type.[description], '') AS description,
                                COALESCE(one_Ded.calc_by, '') AS calculateBy,
                                CASE
                                  WHEN eor_ded.eor_employee_deduction_id IS NOT NULL THEN
                                    eor_ded.calc_on
                                  WHEN un_ded.union_contract_deduction_id IS NOT NULL THEN
                                    un_ded.calc_on
                                  WHEN pb_ded.batch_deduction_id IS NOT NULL THEN
                                    ded_type.calc_on
                                  ELSE
                                    ded_type.calc_on
                                END AS calcOn,
                                COALESCE(one_Ded.amount_calculated_on, 0) AS calculateOn,
                                COALESCE(one_Ded.calc_rate, 0) AS calculateRate,
                                CASE
                                  WHEN eor_ded.eor_employee_deduction_id IS NOT NULL THEN
                                    CASE
                                      WHEN eor_ded.cap_lifetime_amt IS NOT NULL
                                           AND eor_ded.cap_lifetime_amt > 0
                                           AND eor_ded.cap_lifetime_amt < CASE
                                                                            WHEN ded_type.cap_lifetime_amt > 0 THEN
                                                                              ded_type.cap_lifetime_amt
                                                                            ELSE
                                                                              999999
                                                                          END THEN
                                        eor_ded.cap_lifetime_amt
                                      ELSE
                                        COALESCE(ded_type.cap_lifetime_amt, 0)
                                    END
                                  WHEN un_ded.union_contract_deduction_id IS NOT NULL THEN
                                    CASE
                                      WHEN un_ded.cap_lifetime_amt IS NOT NULL
                                           AND un_ded.cap_lifetime_amt > 0
                                           AND un_ded.cap_lifetime_amt < CASE
                                                                           WHEN ded_type.cap_lifetime_amt > 0 THEN
                                                                             ded_type.cap_lifetime_amt
                                                                           ELSE
                                                                             999999
                                                                         END THEN
                                        un_ded.cap_lifetime_amt
                                      ELSE
                                        COALESCE(ded_type.cap_lifetime_amt, 0)
                                    END
                                  ELSE
                                    ded_type.cap_lifetime_amt
                                END AS capLifetimeAmount,
                                CASE
                                  WHEN eor_ded.eor_employee_deduction_id IS NOT NULL THEN
                                    CASE
                                      WHEN eor_ded.cap_ytd_amt IS NOT NULL
                                           AND eor_ded.cap_ytd_amt > 0
                                           AND eor_ded.cap_ytd_amt <= CASE
                                                                        WHEN ded_type.cap_ytd_amt > 0 THEN
                                                                          ded_type.cap_ytd_amt
                                                                        ELSE
                                                                          999999
                                                                      END
                                           AND eor_ded.cap_ytd_amt <= COALESCE(ded_Limit.ytd_limit, 999999) THEN
                                        eor_ded.cap_ytd_amt
                                      WHEN ded_type.cap_ytd_amt IS NOT NULL
                                           AND ded_type.cap_ytd_amt > 0
                                           AND ded_type.cap_ytd_amt <= COALESCE(ded_Limit.ytd_limit, 999999) THEN
                                        ded_type.cap_ytd_amt
                                      ELSE
                                        COALESCE(ded_Limit.ytd_limit, 0)
                                    END
                                  WHEN un_ded.union_contract_deduction_id IS NOT NULL THEN
                                    CASE
                                      WHEN un_ded.cap_ytd_amt IS NOT NULL
                                           AND un_ded.cap_ytd_amt > 0
                                           AND un_ded.cap_ytd_amt <= CASE
                                                                       WHEN ded_type.cap_ytd_amt > 0 THEN
                                                                         ded_type.cap_ytd_amt
                                                                       ELSE
                                                                         999999
                                                                     END
                                           AND un_ded.cap_ytd_amt <= COALESCE(ded_Limit.ytd_limit, 999999) THEN
                                        un_ded.cap_ytd_amt
                                      WHEN ded_type.cap_ytd_amt IS NOT NULL
                                           AND ded_type.cap_ytd_amt > 0
                                           AND ded_type.cap_ytd_amt <= COALESCE(ded_Limit.ytd_limit, 999999) THEN
                                        ded_type.cap_ytd_amt
                                      ELSE
                                        COALESCE(ded_Limit.ytd_limit, 0)
                                    END
                                  ELSE
                                    CASE
                                      WHEN ded_type.cap_ytd_amt IS NOT NULL
                                           AND ded_type.cap_ytd_amt > 0
                                           AND ded_type.cap_ytd_amt <= COALESCE(ded_Limit.ytd_limit, 999999) THEN
                                        ded_type.cap_ytd_amt
                                      ELSE
                                        COALESCE(ded_Limit.ytd_limit, 0)
                                    END
                                END AS capYtdAmount,
                                CASE
                                  WHEN eor_ded.eor_employee_deduction_id IS NOT NULL THEN
                                    CASE
                                      WHEN eor_ded.cap_work_period_amt IS NOT NULL
                                           AND eor_ded.cap_work_period_amt > 0
                                           AND eor_ded.cap_work_period_amt < CASE
                                                                               WHEN ded_type.cap_work_period_amt > 0 THEN
                                                                                 ded_type.cap_work_period_amt
                                                                               ELSE
                                                                                 999999
                                                                             END THEN
                                        eor_ded.cap_work_period_amt
                                      ELSE
                                        COALESCE(ded_type.cap_work_period_amt, 0)
                                    END
                                  WHEN un_ded.union_contract_deduction_id IS NOT NULL THEN
                                    CASE
                                      WHEN un_ded.cap_work_period_amt IS NOT NULL
                                           AND un_ded.cap_work_period_amt > 0
                                           AND un_ded.cap_work_period_amt < CASE
                                                                              WHEN ded_type.cap_work_period_amt > 0 THEN
                                                                                ded_type.cap_work_period_amt
                                                                              ELSE
                                                                                999999
                                                                            END THEN
                                        un_ded.cap_work_period_amt
                                      ELSE
                                        ded_type.cap_work_period_amt
                                    END
                                  ELSE
                                    ded_type.cap_work_period_amt
                                END AS capWorkPeriodAmount,
                                CASE
                                  WHEN eor_ded.eor_employee_deduction_id IS NOT NULL THEN
                                    CASE
                                      WHEN eor_ded.cap_month_amt IS NOT NULL
                                           AND eor_ded.cap_month_amt > 0
                                           AND eor_ded.cap_month_amt < CASE
                                                                         WHEN ded_type.cap_month_amt > 0 THEN
                                                                           ded_type.cap_month_amt
                                                                         ELSE
                                                                           999999
                                                                       END THEN
                                        eor_ded.cap_month_amt
                                      ELSE
                                        COALESCE(ded_type.cap_month_amt, 0)
                                    END
                                  WHEN un_ded.union_contract_deduction_id IS NOT NULL THEN
                                    CASE
                                      WHEN un_ded.cap_month_amt IS NOT NULL
                                           AND un_ded.cap_month_amt > 0
                                           AND un_ded.cap_month_amt < CASE
                                                                        WHEN ded_type.cap_month_amt > 0 THEN
                                                                          ded_type.cap_month_amt
                                                                        ELSE
                                                                          999999
                                                                      END THEN
                                        un_ded.cap_month_amt
                                      ELSE
                                        COALESCE(ded_type.cap_month_amt, 0)
                                    END
                                  ELSE
                                    ded_type.cap_month_amt
                                END AS capMonthAmount,
                                CASE
                                  WHEN eor_ded.eor_employee_deduction_id IS NOT NULL THEN
                                    CASE
                                      WHEN eor_ded.cap_check_amt IS NOT NULL
                                           AND eor_ded.cap_check_amt > 0
                                           AND eor_ded.cap_check_amt < CASE
                                                                         WHEN ded_type.cap_check_amt > 0 THEN
                                                                           ded_type.cap_check_amt
                                                                         ELSE
                                                                           999999
                                                                       END THEN
                                        eor_ded.cap_check_amt
                                      ELSE
                                        COALESCE(ded_type.cap_check_amt, 0)
                                    END
                                  WHEN un_ded.union_contract_deduction_id IS NOT NULL THEN
                                    CASE
                                      WHEN un_ded.cap_check_amt IS NOT NULL
                                           AND un_ded.cap_check_amt > 0
                                           AND un_ded.cap_check_amt < CASE
                                                                        WHEN ded_type.cap_check_amt > 0 THEN
                                                                          ded_type.cap_check_amt
                                                                        ELSE
                                                                          999999
                                                                      END THEN
                                        un_ded.cap_check_amt
                                      ELSE
                                        COALESCE(ded_type.cap_check_amt, 0)
                                    END
                                  ELSE
                                    ded_type.cap_check_amt
                                END AS capCheckAmount,
                                one_Ded.is_zero_net AS isZeroNet,
                                one_Ded.is_not_taken AS isNotTaken,
                                CASE
                                  WHEN eor_ded.eor_employee_deduction_id IS NOT NULL THEN
                                    eor_ded.emp_match_pct
                                  WHEN un_ded.union_contract_deduction_id IS NOT NULL THEN
                                    un_ded.emp_match_pct
                                  ELSE
                                    0
                                END AS employeeMatchPercent,
                                CASE
                                  WHEN eor_ded.eor_employee_deduction_id IS NOT NULL THEN
                                    eor_ded.emp_match_amt
                                  WHEN un_ded.union_contract_deduction_id IS NOT NULL THEN
                                    un_ded.emp_match_amt
                                  ELSE
                                    0
                                END AS employeeMatchAmount,
                                CASE
                                  WHEN eor_ded.eor_employee_deduction_id IS NOT NULL THEN
                                    eor_ded.is_active
                                  WHEN un_ded.union_contract_deduction_id IS NOT NULL THEN
                                    un_ded.is_active
                                  ELSE
                                    1
                                END AS isActive,
                                CASE
                                  WHEN eor_ded.eor_employee_deduction_id IS NOT NULL THEN
                                    COALESCE(eor_ded.inactive_reason, '')
                                  WHEN un_ded.union_contract_deduction_id IS NOT NULL THEN
                                    COALESCE(un_ded.inactive_reason, '')
                                  ELSE
                                    ''
                                END AS inActiveReason,
                                CASE
                                  WHEN eor_ded.eor_employee_deduction_id IS NOT NULL THEN
                                    CASE
                                      WHEN DATEDIFF(YEAR, COALESCE(emp_m.birth_date, GETDATE()), @P_Pay_Date) >= COALESCE(ded_Limit.min_age_for_top_up, 999)
                                           AND eor_ded.cap_ytd_catchup_amt IS NOT NULL
                                           AND eor_ded.cap_ytd_catchup_amt > 0
                                           AND eor_ded.cap_ytd_catchup_amt <= COALESCE(ded_Limit.top_up_limit, 999999) THEN
                                        eor_ded.cap_ytd_catchup_amt
                                      WHEN DATEDIFF(YEAR, COALESCE(emp_m.birth_date, GETDATE()), @P_Pay_Date) >= COALESCE(ded_Limit.min_age_for_top_up, 999) THEN
                                        COALESCE(ded_Limit.top_up_limit, 0)
                                      ELSE
                                        0
                                    END
                                  WHEN un_ded.union_contract_deduction_id IS NOT NULL THEN
                                    CASE
                                      WHEN DATEDIFF(YEAR, COALESCE(emp_m.birth_date, GETDATE()), @P_Pay_Date) >= COALESCE(ded_Limit.min_age_for_top_up, 999)
                                           AND un_ded.cap_ytd_catchup_amt IS NOT NULL
                                           AND un_ded.cap_ytd_catchup_amt > 0
                                           AND un_ded.cap_ytd_catchup_amt <= COALESCE(ded_Limit.top_up_limit, 999999) THEN
                                        un_ded.cap_ytd_catchup_amt
                                      WHEN DATEDIFF(YEAR, COALESCE(emp_m.birth_date, GETDATE()), @P_Pay_Date) >= COALESCE(ded_Limit.min_age_for_top_up, 999) THEN
                                        COALESCE(ded_Limit.top_up_limit, 0)
                                      ELSE
                                        0
                                    END
                                  ELSE
                                    CASE
                                      WHEN DATEDIFF(YEAR, COALESCE(emp_m.birth_date, GETDATE()), @P_Pay_Date) >= COALESCE(ded_Limit.min_age_for_top_up, 999) THEN
                                        COALESCE(ded_Limit.top_up_limit, 0)
                                      ELSE
                                        0
                                    END
                                END AS topUpLimit,
                                CASE
                                  WHEN eor_ded.eor_employee_deduction_id IS NOT NULL THEN
                                    eor_ded.net_check_min
                                  WHEN un_ded.union_contract_deduction_id IS NOT NULL THEN
                                    un_ded.net_check_min
                                  ELSE
                                    0
                                END AS netCheckMin,
                                'OT' AS payCycle,
                                ded_type.is_billable_deduction AS isBillableDeduction,
                                '' AS unionId,
                                0 isExcludeVacation,
                                0 isExcludeHoliday,
                                one_Ded.tk1_val AS tk1Value,
                                one_Ded.tk2_val AS tk2Value,
                                one_Ded.tk3_val AS tk3Value,
                                one_Ded.tk4_val AS tk4Value,
                                one_Ded.tk5_val AS tk5Value,
                                one_Ded.tk6_val AS tk6Value,
                                one_Ded.tk7_val AS tk7Value,
                                one_Ded.tk8_val AS tk8Value,
                                one_Ded.tk9_val AS tk9Value,
                                one_Ded.tk10_val AS tk10Value,
                                ded_class.[description] AS deductionClass,
                                ded_type.deduction_type AS strdeductionType,
                                emp_type.employee_type_id AS employeeTypeId,
                                one_Ded.note AS note,
                                NULL AS workStartDate,
                                NULL AS effectiveDate
                FROM            Capspay.Tc_Timecard_Header tch
                INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                       AND pb.is_deleted = 0
                INNER JOIN      Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                          AND inv.invoice_group_id = @P_Invoice_Group_Id
                                                          AND inv.is_deleted = 0
                INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                           AND proj.is_deleted = 0
                INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                        AND cl.is_deleted = 0
                LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                              AND tcha.is_deleted = 0
                --INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                --                                               AND tcd.is_deleted = 0
                INNER JOIN      #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
                INNER JOIN      Capspay.Hg_Union_Contract un_cont ON ISNULL(tcg.contract_id, tch.contract_id) = un_cont.contract_id
                                                                     AND ISNULL(tcg.union_local_id, tch.union_local_id) = un_cont.union_local_id
                                                                     AND un_cont.is_deleted = 0
                INNER JOIN      Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = emp.eor_employee_id
                                                               AND cl.eor_id = emp.eor_id
                                                               AND emp.is_deleted = 0
                INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                        AND emp_m.is_deleted = 0
                INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                                     AND emp_type.is_deleted = 0
                INNER JOIN      Capspay.Tc_Timecard_Deduction one_Ded ON tch.timecard_header_id = one_Ded.timecard_header_id
                                                                         -- AND one_Ded.is_not_taken = 0
                                                                         AND one_Ded.is_deleted = 0
                INNER JOIN      Capspay.Pr_Deduction_Type ded_type ON one_Ded.deduction_type_id = ded_type.deduction_type_id
                                                                      AND ded_type.is_deleted = 0
                INNER JOIN      Capspay.Pr_Deduction_Class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
                                                                        AND ded_class.is_deleted = 0
                LEFT OUTER JOIN Capspay.Pr_Deduction_Limit ded_Limit ON ded_class.symmetry_tax_id = ded_Limit.symmetry_tax_id
                                                                        AND ded_Limit.[year] = YEAR(@P_Pay_Date)
                                                                        AND ded_Limit.is_deleted = 0
                LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Deduction eor_ded ON one_Ded.eor_employee_deduction_id = eor_ded.eor_employee_deduction_id
                                                                             AND eor_ded.is_deleted = 0
                LEFT OUTER JOIN Capspay.Hg_Union_Contract_Deduction un_ded ON one_Ded.union_contract_deduction_id = un_ded.union_contract_deduction_id
                                                                              AND un_ded.is_deleted = 0
                LEFT OUTER JOIN Capspay.Pa_Batch_Deduction pb_ded ON pb_ded.batch_deduction_id = one_Ded.batch_deduction_id
                                                                     AND pb_ded.is_deleted = 0
                WHERE           tch.is_deleted = 0
                                AND ISNULL(tcha.is_negative_adjustment, 0) = 0
                                AND ((one_Ded.is_one_time_deduction = 1
                                      AND eor_ded.eor_employee_deduction_id IS NULL
                                      AND un_ded.union_contract_deduction_id IS NULL
                                      AND pb_ded.batch_deduction_id IS NULL)
                                      OR ((one_Ded.update_count > 0)
                                          AND ((eor_ded.eor_employee_deduction_id IS NOT NULL
                                                AND eor_ded.is_deleted = 0
                                                AND eor_ded.is_active = 1)
                                                OR (un_ded.union_contract_deduction_id IS NOT NULL
                                                    AND un_ded.is_deleted = 0
                                                    AND un_ded.is_active = 1)
                                                OR (pb_ded.batch_deduction_id IS NOT NULL
                                                    AND pb_ded.is_deleted = 0))))
                -- Zero Net Deduction should always be last
                ORDER           BY
                  eoremployeeid,
                  iszeronet,
                  ispretax DESC,
                  priority,
                  payfrequency,
                  employeetype,
                  batchid,
                  startofweek,
                  timecardheaderid
            END
          ELSE
            BEGIN
                IF OBJECT_ID('tempdb..#tmp_pa_eoremp_deds') IS NOT NULL
                  DROP TABLE #tmp_pa_eoremp_deds;

                SELECT          emp.eor_employee_id,
                                MIN(tch.timecard_header_id) AS Timecard_header_id,
                                un_cont.union_contract_id,
                                emp_ded.deduction_type_id,
                                emp_ded.[description],
                                MAX(COALESCE(emp_ded.effective_date, '2001-01-01')) AS effective_date,
                                emp_ded.client_id,
                                ISNULL(emp_ded.is_restrict_to_client_parent, 0) AS Is_Restrict_To_Client_Parent,
                                0 AS dup_child_ded,
                                emp_ded.eor_employee_deduction_id
                INTO            #tmp_pa_eoremp_deds
                FROM            Capspay.Tc_Timecard_Header tch
                INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                       AND pb.is_deleted = 0
                INNER JOIN      Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                          AND inv.invoice_group_id = @P_Invoice_Group_Id
                                                          AND inv.is_deleted = 0
                INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                           AND proj.is_deleted = 0
                INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                        AND cl.is_deleted = 0
                LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                              AND tcha.is_deleted = 0
                INNER JOIN      #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
                INNER JOIN      Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = emp.eor_employee_id
                                                               AND cl.eor_id = emp.eor_id
                                                               AND emp.is_deleted = 0
                INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                                     AND emp_type.is_deleted = 0
                INNER JOIN      Capspay.Eo_Eor_Employee_Deduction emp_ded ON emp.eor_employee_id = emp_ded.eor_employee_id
                                                                             AND emp_ded.calc_by = 'F'
                                                                             AND (COALESCE(emp_ded.union_local_id, '') = ''
                                                                                   OR emp_ded.union_local_id = tch.union_local_id)
                                                                             AND COALESCE(emp_ded.effective_date, '2001-01-01') <= CONVERT(DATETIME, @P_Pay_Date)
                                                                             AND (COALESCE(emp_ded.pay_cycle, '') = ''
                                                                                   OR COALESCE(emp_ded.pay_cycle, '') = 'AP'
                                                                                   OR COALESCE(emp_ded.pay_cycle, '') = 'C'
                                                                                   OR COALESCE(emp_ded.pay_cycle, '') = 'PC'
                                                                                   OR COALESCE(emp_ded.pay_cycle, '') = emp.pay_frequency)
                                                                             AND ((COALESCE(emp_ded.client_id, 0) = 0
                                                                                    OR (emp_ded.client_id = cl.client_id
                                                                                        AND emp_ded.is_restrict_to_client_parent = 0))
                                                                                   OR (ISNULL(emp_ded.client_id, 0) = 0
                                                                                        OR (emp_ded.client_id = ISNULL(cl.client_parent_id, cl.client_id)
                                                                                            AND emp_ded.is_restrict_to_client_parent = 1)))
                                                                             AND emp_ded.is_deleted = 0
                LEFT OUTER JOIN Capspay.Pr_Invoice_Group ig ON emp_ded.invoice_group_id = ig.invoice_group_id
                                                               AND ig.is_deleted = 0
                INNER JOIN      Capspay.Pr_Deduction_Type ded_type ON emp_ded.deduction_type_id = ded_type.deduction_type_id
                                                                      AND (ded_type.deduction_type != 'RECB'
                                                                            OR COALESCE(ig.is_finalized, 0) = 1)
                                                                      AND ded_type.is_deleted = 0
                JOIN            CapsPay.Pr_Deduction_Class ded_class ON ded_class.deduction_class_id = ded_type.deduction_class_id
                                                                        AND ded_class.is_deleted = 0
                INNER JOIN      Capspay.Hg_Union_Contract un_cont ON ISNULL(tcg.contract_id, tch.contract_id) = un_cont.contract_id
                                                                     AND ISNULL(tcg.union_local_id, tch.union_local_id) = un_cont.union_local_id
                                                                     AND un_cont.is_deleted = 0
                WHERE           tch.is_deleted = 0
                                AND ISNULL(tcha.is_negative_adjustment, 0) = 0
                                AND ded_class.description = 'Union Dues'
                                AND COALESCE(emp_ded.pay_cycle, emp.pay_frequency) != 'AP'
                                AND ((COALESCE(emp_ded.pay_cycle, emp.pay_frequency) = 'AP')
                                      OR tch.timecard_header_id IS NOT NULL)
                GROUP           BY
                  emp.eor_employee_id,
                  -- tch.timecard_header_id,
                  un_cont.union_contract_id,
                  emp_ded.deduction_type_id,
                  emp_ded.[description],
                  emp_ded.client_id,
                  ISNULL(emp_ded.is_restrict_to_client_parent, 0),
                  emp_ded.eor_employee_deduction_id
                ORDER           BY
                  emp.eor_employee_id,
                  -- tch.timecard_header_id,
                  un_cont.union_contract_id,
                  emp_ded.deduction_type_id,
                  emp_ded.[description]

                INSERT INTO #tmp_pa_eoremp_deds
                            (eor_employee_id,
                             timecard_header_id,
                             union_contract_id,
                             deduction_type_id,
                             description,
                             effective_date,
                             client_id,
                             is_restrict_to_client_parent,
                             dup_child_ded,
                             eor_employee_deduction_id)
                SELECT          emp.eor_employee_id,
                                tch.timecard_header_id,
                                un_cont.union_contract_id,
                                emp_ded.deduction_type_id,
                                emp_ded.[description],
                                MAX(COALESCE(emp_ded.effective_date, '2001-01-01')) AS effective_date,
                                emp_ded.client_id,
                                ISNULL(emp_ded.is_restrict_to_client_parent, 0) AS Is_Restrict_To_Client_Parent,
                                0 AS dup_child_ded,
                                emp_ded.eor_employee_deduction_id
                FROM            Capspay.Tc_Timecard_Header tch
                INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                       AND pb.is_deleted = 0
                INNER JOIN      Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                          AND inv.invoice_group_id = @P_Invoice_Group_Id
                                                          AND inv.is_deleted = 0
                INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                           AND proj.is_deleted = 0
                INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                        AND cl.is_deleted = 0
                LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                              AND tcha.is_deleted = 0
                --INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                --                                               AND tcd.is_deleted = 0
                INNER JOIN      #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
                INNER JOIN      Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = emp.eor_employee_id
                                                               AND cl.eor_id = emp.eor_id
                                                               AND emp.is_deleted = 0
                INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                                     AND emp_type.is_deleted = 0
                INNER JOIN      Capspay.Eo_Eor_Employee_Deduction emp_ded ON emp.eor_employee_id = emp_ded.eor_employee_id
                                                                             --  AND emp_ded.calc_by = 'P'
                                                                             AND (COALESCE(emp_ded.union_local_id, '') = ''
                                                                                   OR emp_ded.union_local_id = tch.union_local_id)
                                                                             AND COALESCE(emp_ded.effective_date, '2001-01-01') <= @P_Pay_Date
                                                                             AND (COALESCE(emp_ded.pay_cycle, '') = ''
                                                                                   OR COALESCE(emp_ded.pay_cycle, '') = 'AP'
                                                                                   OR COALESCE(emp_ded.pay_cycle, '') = 'C'
                                                                                   OR COALESCE(emp_ded.pay_cycle, '') = 'PC'
                                                                                   OR COALESCE(emp_ded.pay_cycle, '') = emp.pay_frequency)
                                                                             AND ((COALESCE(emp_ded.client_id, 0) = 0
                                                                                    OR (emp_ded.client_id = cl.client_id
                                                                                        AND emp_ded.is_restrict_to_client_parent = 0))
                                                                                   OR (ISNULL(emp_ded.client_id, 0) = 0
                                                                                        OR (emp_ded.client_id = ISNULL(cl.client_parent_id, cl.client_id)
                                                                                            AND emp_ded.is_restrict_to_client_parent = 1)))
                                                                             AND emp_ded.is_deleted = 0
                LEFT OUTER JOIN Capspay.Pr_Invoice_Group ig ON emp_ded.invoice_group_id = ig.invoice_group_id
                                                               AND ig.is_deleted = 0
                INNER JOIN      Capspay.Pr_Deduction_Type ded_type ON emp_ded.deduction_type_id = ded_type.deduction_type_id
                                                                      AND (ded_type.deduction_type != 'RECB'
                                                                            OR COALESCE(ig.is_finalized, 0) = 1)
                                                                      AND ded_type.is_deleted = 0
                JOIN            CapsPay.Pr_Deduction_Class ded_class ON ded_class.deduction_class_id = ded_type.deduction_class_id
                                                                        AND ded_class.is_deleted = 0
                INNER JOIN      Capspay.Hg_Union_Contract un_cont ON ISNULL(tcg.contract_id, tch.contract_id) = un_cont.contract_id
                                                                     AND ISNULL(tcg.union_local_id, tch.union_local_id) = un_cont.union_local_id
                                                                     AND un_cont.is_deleted = 0
                WHERE           tch.is_deleted = 0
                                AND ISNULL(tcha.is_negative_adjustment, 0) = 0
                                AND (COALESCE(emp_ded.pay_cycle, emp.pay_frequency) = 'AP'
                                      OR emp_ded.calc_by = 'P')
                                AND ded_class.description = 'Union Dues'
                GROUP           BY
                  emp.eor_employee_id,
                  tch.timecard_header_id,
                  un_cont.union_contract_id,
                  emp_ded.deduction_type_id,
                  emp_ded.[description],
                  emp_ded.client_id,
                  ISNULL(emp_ded.is_restrict_to_client_parent, 0),
                  emp_ded.eor_employee_deduction_id
                ORDER           BY
                  emp.eor_employee_id,
                  tch.timecard_header_id,
                  un_cont.union_contract_id,
                  emp_ded.deduction_type_id,
                  emp_ded.[description]

                UPDATE C
                SET    dup_child_ded = 1
                FROM   #tmp_pa_eoremp_deds c
                       JOIN Capspay.Cl_Client cl ON cl.client_id = c.client_id
                                                    AND cl.is_deleted = 0
                       JOIN #tmp_pa_eoremp_deds p ON p.deduction_type_id = c.deduction_type_id
                                                     AND p.eor_employee_id = c.eor_employee_id
                                                     AND p.client_id = cl.client_parent_id
                WHERE  C.is_restrict_to_client_parent = 0
                       AND p.is_restrict_to_client_parent = 1

                /*remove duplicate deduction of child client*/
                DELETE FROM #tmp_pa_eoremp_deds
                WHERE  dup_child_ded = 1

                IF OBJECT_ID('tempdb..#tmp_pa_union_deds') IS NOT NULL
                  DROP TABLE #tmp_pa_union_deds;

                SELECT          emp.eor_employee_id,
                                tch.timecard_header_id,
                                un_ded.union_contract_id,
                                un_ded.deduction_type_id,
                                MAX(COALESCE(un_ded.effective_date, '2001-01-01')) AS effective_date,
                                NULL AS work_start_date
                INTO            #tmp_pa_union_deds
                FROM            Capspay.Tc_Timecard_Header tch
                INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                       AND pb.is_deleted = 0
                INNER JOIN      Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                          AND inv.invoice_group_id = @P_Invoice_Group_Id
                                                          AND inv.is_deleted = 0
                INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                           AND proj.is_deleted = 0
                INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                        AND cl.is_deleted = 0
                LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                              AND tcha.is_deleted = 0
                INNER JOIN      #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
                INNER JOIN      Capspay.Em_Project_Employee proj_emp ON proj_emp.project_employee_id = ISNULL(tcg.project_employee_id, tch.project_employee_id)
                                                                        AND proj_emp.is_deleted = 0
                INNER JOIN      Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = emp.eor_employee_id
                                                               AND cl.eor_id = emp.eor_id
                                                               AND emp.is_deleted = 0
                INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                                     AND emp_type.is_deleted = 0
                INNER JOIN      Capspay.Hg_Union_Contract_Deduction un_ded ON proj_emp.union_contract_id = un_ded.union_contract_id
                                                                              -- AND COALESCE(un_ded.effective_date, '2001-01-01') <= @Pay_Date 
                                                                              AND COALESCE(un_ded.effective_date, '2001-01-01') <= tcg.work_start_date
                                                                              AND (COALESCE(un_ded.pay_cycle, '') = ''
                                                                                    OR COALESCE(un_ded.pay_cycle, '') = 'AP'
                                                                                    OR COALESCE(un_ded.pay_cycle, '') = 'C'
                                                                                    OR COALESCE(un_ded.pay_cycle, '') = 'PC'
                                                                                    OR COALESCE(un_ded.pay_cycle, '') = emp.pay_frequency)
                                                                              AND un_ded.is_deleted = 0
                INNER JOIN      Capspay.Hg_Union_Contract un_cont ON un_ded.union_contract_id = un_cont.union_contract_id
                                                                     AND ISNULL(tcg.contract_id, tch.contract_id) = un_cont.contract_id
                                                                     AND un_cont.is_deleted = 0
                INNER JOIN      Capspay.Ax_Union_Local unionLoc ON un_cont.union_local_id = unionLoc.union_local_id
                                                                   AND unionLoc.is_deleted = 0
                WHERE           tch.is_deleted = 0
                                AND ISNULL(tcha.is_negative_adjustment, 0) = 0
                GROUP           BY
                  emp.eor_employee_id,
                  tch.timecard_header_id,
                  un_ded.union_contract_id,
                  un_ded.deduction_type_id,
                  tcg.work_start_date
                HAVING
                  MAX(COALESCE(un_ded.effective_date, '2001-01-01')) <= MIN(tcg.work_start_date)
                ORDER           BY
                  emp.eor_employee_id,
                  tch.timecard_header_id,
                  un_ded.union_contract_id,
                  un_ded.deduction_type_id

                -- 
                -- Main query
                -- 
                SELECT          DISTINCT
                                'EOR' AS deductionType,
                                tch.timecard_header_id AS timecardHeaderId,
                                --  zz_eoremp_deds.union_contract_id,
                                0 AS contractUnionId,
                                emp.eor_employee_id AS eorEmployeeId,
                                emp_m.ssn AS ssn,
                                CASE
                                  WHEN COALESCE(ded_class.symmetry_tax_id, 0) > 0 THEN
                                    1
                                  ELSE
                                    0
                                END AS isPreTax,
                                COALESCE(ded_class.symmetry_tax_id, 0) AS symmetryTaxId,
                                emp_ded.priority,
                                emp_ded.eor_employee_deduction_id AS eorEmployeeDeductionId,
                                NULL AS contractUnionDeductionId,
                                NULL AS batchDeductionId,
                                one_Ded.timecard_deduction_id AS timecardDeductionId,
                                0 AS isOneTimeDeduction,
                                emp_ded.pr_vendor_id AS vendorId,
                                emp.pay_frequency AS payFrequency,
                                emp_type.employee_type AS employeeType,
                                emp_type.is_symmetry_nra AS isSymmetryNRA,
                                pb.batch_id AS batchId,
                                tch.start_of_week AS startOfWeek,
                                CASE
                                  WHEN emp.pay_frequency = 'D' THEN
                                    work_period_d
                                  WHEN emp.pay_frequency = 'W' THEN
                                    work_period_w
                                  WHEN emp.pay_frequency = 'BW' THEN
                                    work_period_bw
                                  WHEN emp.pay_frequency = 'SM' THEN
                                    work_period_sm
                                  WHEN emp.pay_frequency = 'M' THEN
                                    work_period_m
                                  WHEN emp.pay_frequency = 'Q' THEN
                                    work_period_q
                                  WHEN emp.pay_frequency = 'SA' THEN
                                    work_period_sa
                                  WHEN emp.pay_frequency = 'A' THEN
                                    work_period_a
                                  ELSE
                                    work_period_w
                                END AS workPeriod,
                                MONTH(tch.start_of_week) AS workMonth,
                                DATEPART(QUARTER, tch.start_of_week) AS workQuarter,
                                CASE
                                  WHEN emp.pay_frequency = 'D' THEN
                                    work_period_d
                                  WHEN emp.pay_frequency = 'W' THEN
                                    work_period_w
                                  WHEN emp.pay_frequency = 'BW' THEN
                                    work_period_bw
                                  WHEN emp.pay_frequency = 'SM' THEN
                                    work_period_sm
                                  WHEN emp.pay_frequency = 'M' THEN
                                    work_period_m
                                  WHEN emp.pay_frequency = 'Q' THEN
                                    work_period_q
                                  WHEN emp.pay_frequency = 'SA' THEN
                                    work_period_sa
                                  WHEN emp.pay_frequency = 'A' THEN
                                    work_period_a
                                  ELSE
                                    work_period_w
                                END AS payPeriod,
                                MONTH(pb.pay_date) AS payMonth,
                                DATEPART(QUARTER, pb.pay_date) AS payQuarter,
                                COALESCE(ded_type.deduction_type_id, -2) AS deductionTypeId,
                                COALESCE(ded_type.[description], '') AS description,
                                COALESCE(emp_ded.calc_by, '') AS calculateBy,
                                COALESCE(emp_ded.calc_on, '') AS calcOn,
                                0.00 AS calculateOn,
                                COALESCE(emp_ded.calc_rate, 0) AS calculateRate,
                                CASE
                                  WHEN emp_ded.cap_lifetime_amt IS NOT NULL
                                       AND emp_ded.cap_lifetime_amt > 0
                                       AND emp_ded.cap_lifetime_amt < CASE
                                                                        WHEN ded_type.cap_lifetime_amt > 0 THEN
                                                                          ded_type.cap_lifetime_amt
                                                                        ELSE
                                                                          999999
                                                                      END THEN
                                    emp_ded.cap_lifetime_amt
                                  ELSE
                                    COALESCE(ded_type.cap_lifetime_amt, 0)
                                END AS capLifetimeAmount,
                                CASE
                                  WHEN emp_ded.cap_ytd_amt IS NOT NULL
                                       AND emp_ded.cap_ytd_amt > 0
                                       AND emp_ded.cap_ytd_amt <= CASE
                                                                    WHEN ded_type.cap_ytd_amt > 0 THEN
                                                                      ded_type.cap_ytd_amt
                                                                    ELSE
                                                                      999999
                                                                  END
                                       AND emp_ded.cap_ytd_amt <= COALESCE(ded_Limit.ytd_limit, 999999) THEN
                                    emp_ded.cap_ytd_amt
                                  WHEN ded_type.cap_ytd_amt IS NOT NULL
                                       AND ded_type.cap_ytd_amt > 0
                                       AND ded_type.cap_ytd_amt <= COALESCE(ded_Limit.ytd_limit, 999999) THEN
                                    ded_type.cap_ytd_amt
                                  ELSE
                                    COALESCE(ded_Limit.ytd_limit, 0)
                                END AS capYtdAmount,
                                CASE
                                  WHEN emp_ded.cap_work_period_amt IS NOT NULL
                                       AND emp_ded.cap_work_period_amt > 0
                                       AND emp_ded.cap_work_period_amt < CASE
                                                                           WHEN ded_type.cap_work_period_amt > 0 THEN
                                                                             ded_type.cap_work_period_amt
                                                                           ELSE
                                                                             999999
                                                                         END THEN
                                    emp_ded.cap_work_period_amt
                                  ELSE
                                    COALESCE(ded_type.cap_work_period_amt, 0)
                                END AS capWorkPeriodAmount,
                                CASE
                                  WHEN emp_ded.cap_month_amt IS NOT NULL
                                       AND emp_ded.cap_month_amt > 0
                                       AND emp_ded.cap_month_amt < CASE
                                                                     WHEN ded_type.cap_month_amt > 0 THEN
                                                                       ded_type.cap_month_amt
                                                                     ELSE
                                                                       999999
                                                                   END THEN
                                    emp_ded.cap_month_amt
                                  ELSE
                                    COALESCE(ded_type.cap_month_amt, 0)
                                END AS capMonthAmount,
                                CASE
                                  WHEN emp_ded.cap_check_amt IS NOT NULL
                                       AND emp_ded.cap_check_amt > 0
                                       AND emp_ded.cap_check_amt < CASE
                                                                     WHEN ded_type.cap_check_amt > 0 THEN
                                                                       ded_type.cap_check_amt
                                                                     ELSE
                                                                       999999
                                                                   END THEN
                                    emp_ded.cap_check_amt
                                  ELSE
                                    COALESCE(ded_type.cap_check_amt, 0)
                                END AS capCheckAmount,
                                COALESCE(emp_ded.is_zero_net, 0) AS isZeroNet,
                                0 AS isNotTaken,
                                COALESCE(emp_ded.emp_match_pct, 0) AS employeeMatchPercent,
                                COALESCE(emp_ded.emp_match_amt, 0) AS employeeMatchAmount,
                                COALESCE(emp_ded.is_active, 0) AS isActive,
                                COALESCE(emp_ded.inactive_reason, '') AS inActiveReason,
                                CASE
                                  WHEN DATEDIFF(YEAR, COALESCE(emp_m.birth_date, GETDATE()), @P_Pay_Date) >= COALESCE(ded_Limit.min_age_for_top_up, 999)
                                       AND emp_ded.cap_ytd_catchup_amt IS NOT NULL
                                       AND emp_ded.cap_ytd_catchup_amt > 0
                                       AND emp_ded.cap_ytd_catchup_amt <= COALESCE(ded_Limit.top_up_limit, 999999) THEN
                                    emp_ded.cap_ytd_catchup_amt
                                  WHEN DATEDIFF(YEAR, COALESCE(emp_m.birth_date, GETDATE()), @P_Pay_Date) >= COALESCE(ded_Limit.min_age_for_top_up, 999) THEN
                                    COALESCE(ded_Limit.top_up_limit, 0)
                                  ELSE
                                    0
                                END AS topUpLimit,
                                COALESCE(emp_ded.net_check_min, 0) AS netCheckMin,
                                COALESCE(emp_ded.pay_cycle, emp.pay_frequency) AS payCycle,
                                ded_type.is_billable_deduction AS isBillableDeduction,
                                COALESCE(un.union_id, '') AS unionId,
                                0 isExcludeVacation,
                                0 isExcludeHoliday,
                                emp_ded.tk1_val AS tk1Value,
                                emp_ded.tk2_val AS tk2Value,
                                emp_ded.tk3_val AS tk3Value,
                                emp_ded.tk4_val AS tk4Value,
                                emp_ded.tk5_val AS tk5Value,
                                emp_ded.tk6_val AS tk6Value,
                                emp_ded.tk7_val AS tk7Value,
                                emp_ded.tk8_val AS tk8Value,
                                emp_ded.tk9_val AS tk9Value,
                                emp_ded.tk10_val AS tk10Value,
                                ded_class.[description] AS deductionClass,
                                ded_type.deduction_type AS strdeductionType,
                                emp_type.employee_type_id AS employeeTypeId,
                                NULL AS note,
                                NULL AS workStartDate,
                                NULL AS effectiveDate
                FROM            Capspay.Tc_Timecard_Header tch
                INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                       AND pb.is_deleted = 0
                INNER JOIN      Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                          AND inv.invoice_group_id = @P_Invoice_Group_Id
                                                          AND inv.is_deleted = 0
                INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                           AND proj.is_deleted = 0
                INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                        AND cl.is_deleted = 0
                LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                              AND tcha.is_deleted = 0
                --INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                --                                               AND tcd.is_deleted = 0
                INNER JOIN      #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
                INNER JOIN      Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = emp.eor_employee_id
                                                               AND cl.eor_id = emp.eor_id
                                                               AND emp.is_deleted = 0
                INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                        AND emp_m.is_deleted = 0
                INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                                     AND emp_type.is_deleted = 0
                INNER JOIN      Capspay.Eo_Eor_Employee_Deduction emp_ded ON emp.eor_employee_id = emp_ded.eor_employee_id
                                                                             AND (COALESCE(emp_ded.union_local_id, '') = ''
                                                                                   OR emp_ded.union_local_id = tch.union_local_id)
                                                                             AND COALESCE(emp_ded.effective_date, '2001-01-01') <= @P_Pay_Date
                                                                             AND (COALESCE(emp_ded.pay_cycle, '') = ''
                                                                                   OR COALESCE(emp_ded.pay_cycle, '') = 'AP'
                                                                                   OR COALESCE(emp_ded.pay_cycle, '') = 'C'
                                                                                   OR COALESCE(emp_ded.pay_cycle, '') = 'PC'
                                                                                   OR COALESCE(emp_ded.pay_cycle, '') = emp.pay_frequency)
                                                                             AND ((COALESCE(emp_ded.client_id, 0) = 0
                                                                                    OR (emp_ded.client_id = cl.client_id
                                                                                        AND emp_ded.is_restrict_to_client_parent = 0))
                                                                                   OR (ISNULL(emp_ded.client_id, 0) = 0
                                                                                        OR (emp_ded.client_id = ISNULL(cl.client_parent_id, cl.client_id)
                                                                                            AND emp_ded.is_restrict_to_client_parent = 1)))
                                                                             AND emp_ded.is_deleted = 0
                LEFT OUTER JOIN Capspay.Ax_Union_Local un ON un.union_local_id = emp_ded.union_local_id
                                                             AND un.is_deleted = 0
                INNER JOIN      #tmp_pa_eoremp_deds ON emp.eor_employee_id = #tmp_Pa_Eoremp_Deds.eor_employee_id
                                                       AND tch.timecard_header_id = #tmp_Pa_Eoremp_Deds.timecard_header_id
                                                       AND emp_ded.deduction_type_id = #tmp_Pa_Eoremp_Deds.deduction_type_id
                                                       AND emp_ded.[description] = #tmp_Pa_Eoremp_Deds.[description]
                                                       AND COALESCE(emp_ded.effective_date, '2001-01-01') = #tmp_Pa_Eoremp_Deds.effective_date
                                                       AND #tmp_Pa_Eoremp_Deds.eor_employee_deduction_id = emp_ded.eor_employee_deduction_id
                LEFT OUTER JOIN Capspay.Pr_Invoice_Group ig ON emp_ded.invoice_group_id = ig.invoice_group_id
                                                               AND ig.is_deleted = 0
                INNER JOIN      Capspay.Pr_Deduction_Type ded_type ON emp_ded.deduction_type_id = ded_type.deduction_type_id
                                                                      AND (ded_type.deduction_type != 'RECB'
                                                                            OR COALESCE(ig.is_sent_to_accounting, 0) = 1)
                                                                      AND ded_type.is_deleted = 0
                INNER JOIN      Capspay.Pr_Deduction_Class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
                                                                        AND ded_class.is_deleted = 0
                LEFT OUTER JOIN Capspay.Pr_Deduction_Limit ded_limit ON ded_class.symmetry_tax_id = ded_Limit.symmetry_tax_id
                                                                        AND ded_Limit.[year] = YEAR(@P_Pay_Date)
                                                                        AND ded_Limit.is_deleted = 0
                LEFT OUTER JOIN Capspay.Tc_Timecard_Deduction one_ded ON emp_ded.eor_employee_deduction_id = one_Ded.eor_employee_deduction_id
                                                                         AND tch.timecard_header_id = one_Ded.timecard_header_id
                                                                         AND one_Ded.update_count != 0
                                                                         AND one_Ded.is_deleted = 0
                WHERE           tch.is_deleted = 0
                                AND emp_ded.is_active = 1
                                AND ISNULL(tcha.is_negative_adjustment, 0) = 0
                                AND one_Ded.eor_employee_deduction_id IS NULL
                                AND ded_class.description = 'Union Dues'
                                AND ((COALESCE(emp_ded.pay_cycle, emp.pay_frequency) = 'AP')
                                      OR tch.timecard_header_id IS NOT NULL)
                -- GROUP BY emp.eor_employee_id, workPeriod, idTimecardHeader, zz_eoremp_deds.union_contract_id, emp_ded.eor_employee_deduction_id           
                -- 
                -- 
                UNION ALL
                -- 
                -- 
                SELECT          DISTINCT
                                'UNION' AS deductionType,
                                tch.timecard_header_id AS timecardHeaderId,
                                #tmp_Pa_Union_Deds.union_contract_id AS contractUnionId,
                                emp.eor_employee_id AS eorEmployeeId,
                                emp_m.ssn AS ssn,
                                CASE
                                  WHEN COALESCE(ded_class.symmetry_tax_id, 0) > 0 THEN
                                    1
                                  ELSE
                                    0
                                END AS isPreTax,
                                COALESCE(ded_class.symmetry_tax_id, 0) AS symmetryTaxId,
                                un_ded.priority,
                                NULL AS eorEmployeeDeductionId,
                                un_ded.union_contract_deduction_id AS contractUnionDeductionId,
                                NULL AS batchDeductionId,
                                one_Ded.timecard_deduction_id AS timecardDeductionId,
                                0 AS isOneTimeDeduction,
                                un_ded.pr_vendor_id AS vendorId,
                                emp.pay_frequency AS payFrequency,
                                emp_type.employee_type AS employeeType,
                                emp_type.is_symmetry_nra AS isSymmetryNRA,
                                pb.batch_id AS batchId,
                                tch.start_of_week AS startOfWeek,
                                CASE
                                  WHEN emp.pay_frequency = 'D' THEN
                                    work_period_d
                                  WHEN emp.pay_frequency = 'W' THEN
                                    work_period_w
                                  WHEN emp.pay_frequency = 'BW' THEN
                                    work_period_bw
                                  WHEN emp.pay_frequency = 'SM' THEN
                                    work_period_sm
                                  WHEN emp.pay_frequency = 'M' THEN
                                    work_period_m
                                  WHEN emp.pay_frequency = 'Q' THEN
                                    work_period_q
                                  WHEN emp.pay_frequency = 'SA' THEN
                                    work_period_sa
                                  WHEN emp.pay_frequency = 'A' THEN
                                    work_period_a
                                  ELSE
                                    work_period_w
                                END AS workPeriod,
                                MONTH(tch.start_of_week) AS workMonth,
                                DATEPART(QUARTER, tch.start_of_week) AS workQuarter,
                                CASE
                                  WHEN emp.pay_frequency = 'D' THEN
                                    work_period_d
                                  WHEN emp.pay_frequency = 'W' THEN
                                    work_period_w
                                  WHEN emp.pay_frequency = 'BW' THEN
                                    work_period_bw
                                  WHEN emp.pay_frequency = 'SM' THEN
                                    work_period_sm
                                  WHEN emp.pay_frequency = 'M' THEN
                                    work_period_m
                                  WHEN emp.pay_frequency = 'Q' THEN
                                    work_period_q
                                  WHEN emp.pay_frequency = 'SA' THEN
                                    work_period_sa
                                  WHEN emp.pay_frequency = 'A' THEN
                                    work_period_a
                                  ELSE
                                    work_period_w
                                END AS payPeriod,
                                MONTH(pb.pay_date) AS payMonth,
                                DATEPART(QUARTER, pb.pay_date) AS payQuarter,
                                COALESCE(ded_type.deduction_type_id, -2) AS deductionTypeId,
                                COALESCE(ded_type.[description], '') AS description,
                                COALESCE(un_ded.calc_by, '') AS calculateBy,
                                COALESCE(un_ded.calc_on, '') AS calcOn,
                                0.00 AS calculateOn,
                                COALESCE(un_ded.calc_rate, 0) AS calculateRate,
                                CASE
                                  WHEN un_ded.cap_lifetime_amt IS NOT NULL
                                       AND un_ded.cap_lifetime_amt > 0
                                       AND (un_ded.cap_lifetime_amt < COALESCE(ded_type.cap_lifetime_amt, 999999)
                                             OR COALESCE(ded_type.cap_lifetime_amt, 0) = 0) THEN
                                    un_ded.cap_lifetime_amt
                                  ELSE
                                    COALESCE(ded_type.cap_lifetime_amt, 0)
                                END AS capLifetimeAmount,
                                CASE
                                  WHEN un_ded.cap_ytd_amt IS NOT NULL
                                       AND un_ded.cap_ytd_amt > 0
                                       AND (un_ded.cap_ytd_amt <= COALESCE(ded_type.cap_ytd_amt, 9999999)
                                             OR COALESCE(ded_type.cap_ytd_amt, 0) = 0)
                                       AND (un_ded.cap_ytd_amt <= COALESCE(ded_limit.ytd_limit, 999999)
                                             OR COALESCE(ded_limit.ytd_limit, 999999) = 0) THEN
                                    un_ded.cap_ytd_amt
                                  WHEN ded_type.cap_ytd_amt IS NOT NULL
                                       AND ded_type.cap_ytd_amt > 0
                                       AND ded_type.cap_ytd_amt <= COALESCE(ded_limit.ytd_limit, 999999) THEN
                                    ded_type.cap_ytd_amt
                                  ELSE
                                    COALESCE(ded_limit.ytd_limit, 0)
                                END AS capYtdAmount,
                                CASE
                                  WHEN un_ded.cap_work_period_amt IS NOT NULL
                                       AND un_ded.cap_work_period_amt > 0
                                       AND un_ded.cap_work_period_amt > COALESCE(ded_type.cap_work_period_amt, 0) THEN
                                    un_ded.cap_work_period_amt
                                  ELSE
                                    COALESCE(ded_type.cap_work_period_amt, 0)
                                END AS capWorkPeriodAmount,
                                CASE
                                  WHEN un_ded.cap_month_amt IS NOT NULL
                                       AND un_ded.cap_month_amt > 0
                                       AND un_ded.cap_month_amt > COALESCE(ded_type.cap_month_amt, 0) THEN
                                    un_ded.cap_month_amt
                                  ELSE
                                    COALESCE(ded_type.cap_month_amt, 0)
                                END AS capMonthAmount,
                                CASE
                                  WHEN un_ded.cap_check_amt IS NOT NULL
                                       AND un_ded.cap_check_amt > 0
                                       AND un_ded.cap_check_amt > COALESCE(ded_type.cap_check_amt, 0) THEN
                                    un_ded.cap_check_amt
                                  ELSE
                                    COALESCE(ded_type.cap_check_amt, 0)
                                END AS capCheckAmount,
                                COALESCE(un_ded.is_zero_net, 0) AS isZeroNet,
                                0 AS isNotTaken,
                                COALESCE(un_ded.emp_match_pct, 0) AS employeeMatchPercent,
                                COALESCE(un_ded.emp_match_amt, 0) AS employeeMatchAmount,
                                COALESCE(un_ded.is_active, 0) AS isActive,
                                COALESCE(un_ded.inactive_reason, '') AS inActiveReason,
                                CASE
                                  WHEN DATEDIFF(YEAR, COALESCE(emp_m.birth_date, GETDATE()), @P_Pay_Date) >= COALESCE(ded_limit.min_age_for_top_up, 999)
                                       AND un_ded.cap_ytd_catchup_amt IS NOT NULL
                                       AND un_ded.cap_ytd_catchup_amt > 0
                                       AND un_ded.cap_ytd_catchup_amt <= COALESCE(ded_limit.top_up_limit, 999999) THEN
                                    un_ded.cap_ytd_catchup_amt
                                  WHEN DATEDIFF(YEAR, COALESCE(emp_m.birth_date, GETDATE()), @P_Pay_Date) >= COALESCE(ded_limit.min_age_for_top_up, 999) THEN
                                    COALESCE(ded_limit.top_up_limit, 0)
                                  ELSE
                                    0
                                END AS topUpLimit,
                                COALESCE(un_ded.net_check_min, 0) AS netCheckMin,
                                COALESCE(un_ded.pay_cycle, 'W') AS payCycle,
                                ded_type.is_billable_deduction AS isBillableDeduction,
                                unionLoc.union_id AS unionId,
                                CASE
                                  WHEN un_ded.union_contract_deduction_id IS NOT NULL THEN
                                    COALESCE(un_ded.is_exclude_vac, 0)
                                  ELSE
                                    0
                                END AS isExcludeVacation,
                                CASE
                                  WHEN un_ded.union_contract_deduction_id IS NOT NULL THEN
                                    COALESCE(un_ded.is_exclude_hol, 0)
                                  ELSE
                                    0
                                END AS isExcludeHoliday,
                                NULL AS tk1Value,
                                NULL AS tk2Value,
                                NULL AS tk3Value,
                                NULL AS tk4Value,
                                NULL AS tk5Value,
                                NULL AS tk6Value,
                                NULL AS tk7Value,
                                NULL AS tk8Value,
                                NULL AS tk9Value,
                                NULL AS tk10Value,
                                ded_class.[description] AS deductionClass,
                                ded_type.deduction_type AS strdeductionType,
                                emp_type.employee_type_id AS employeeTypeId,
                                NULL AS note,
                                #tmp_Pa_Union_Deds.work_start_date AS workStartDate,
                                un_ded.effective_date AS effectiveDate
                FROM            Capspay.Tc_Timecard_Header tch
                INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                       AND pb.is_deleted = 0
                INNER JOIN      Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                          AND inv.invoice_group_id = @P_Invoice_Group_Id
                                                          AND inv.is_deleted = 0
                INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                           AND proj.is_deleted = 0
                INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                        AND cl.is_deleted = 0
                LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                              AND tcha.is_deleted = 0
                --INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                --                                               AND tcd.is_deleted = 0
                INNER JOIN      #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
                INNER JOIN      Capspay.Em_Project_Employee proj_emp ON ISNULL(tcg.project_employee_id, tch.project_employee_id) = proj_emp.project_employee_id
                                                                        AND proj_emp.is_deleted = 0
                INNER JOIN      Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = emp.eor_employee_id
                                                               AND cl.eor_id = emp.eor_id
                                                               AND emp.is_deleted = 0
                INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                        AND emp_m.is_deleted = 0
                INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                                     AND emp_type.is_deleted = 0
                INNER JOIN      Capspay.Hg_Union_Contract_Deduction un_ded ON proj_emp.union_contract_id = un_ded.union_contract_id
                                                                              -- AND COALESCE(un_ded.effective_date, '2001-01-01') <= @Pay_Date 
                                                                              AND (COALESCE(un_ded.pay_cycle, '') = ''
                                                                                    OR COALESCE(un_ded.pay_cycle, '') = 'AP'
                                                                                    OR COALESCE(un_ded.pay_cycle, '') = 'C'
                                                                                    OR COALESCE(un_ded.pay_cycle, '') = 'PC'
                                                                                    OR COALESCE(un_ded.pay_cycle, '') = emp.pay_frequency)
                                                                              AND un_ded.is_active = 1
                                                                              AND un_ded.is_deleted = 0
                INNER JOIN      #tmp_pa_union_deds ON emp.eor_employee_id = #tmp_Pa_Union_Deds.eor_employee_id
                                                      AND tch.timecard_header_id = #tmp_Pa_Union_Deds.timecard_header_id
                                                      AND un_ded.union_contract_id = #tmp_Pa_Union_Deds.union_contract_id
                                                      AND un_ded.deduction_type_id = #tmp_Pa_Union_Deds.deduction_type_id
                                                      AND un_ded.effective_date = #tmp_Pa_Union_Deds.effective_date
                INNER JOIN      Capspay.Hg_Union_Contract un_cont ON un_ded.union_contract_id = un_cont.union_contract_id
                                                                     AND ISNULL(tcg.contract_id, tch.contract_id) = un_cont.contract_id
                                                                     AND un_cont.is_deleted = 0
                INNER JOIN      Capspay.Ax_Union_Local unionLoc ON un_cont.union_local_id = unionLoc.union_local_id
                                                                   AND unionLoc.is_deleted = 0
                INNER JOIN      Capspay.Pr_Deduction_Type ded_type ON un_ded.deduction_type_id = ded_type.deduction_type_id
                                                                      AND ded_type.is_deleted = 0
                INNER JOIN      Capspay.Pr_Deduction_Class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
                                                                        AND ded_class.is_deleted = 0
                LEFT OUTER JOIN Capspay.Pr_Deduction_Limit ded_limit ON ded_class.symmetry_tax_id = ded_limit.symmetry_tax_id
                                                                        AND ded_limit.[year] = YEAR(@P_Pay_Date)
                                                                        AND ded_limit.is_deleted = 0
                LEFT OUTER JOIN Capspay.Tc_Timecard_Deduction one_Ded ON un_ded.union_contract_deduction_id = one_Ded.union_contract_deduction_id
                                                                         AND tch.timecard_header_id = one_Ded.timecard_header_id
                                                                         AND one_Ded.update_count != 0
                                                                         AND one_Ded.is_deleted = 0
                WHERE           tch.is_deleted = 0
                                AND un_ded.is_active = 1
                                AND ISNULL(tcha.is_negative_adjustment, 0) = 0
                                AND one_Ded.union_contract_deduction_id IS NULL
                                AND ded_class.description = 'Union Dues'
                -- 
                -- 
                UNION ALL
                -- 
                -- 
                SELECT          DISTINCT
                                'BATCH' AS deductionType,
                                tch.timecard_header_id AS timecardHeaderId,
                                --  un_cont.union_contract_id,
                                0 AS contractUnionId,
                                emp.eor_employee_id AS eorEmployeeId,
                                emp_m.ssn AS ssn,
                                CASE
                                  WHEN COALESCE(ded_class.symmetry_tax_id, 0) > 0 THEN
                                    1
                                  ELSE
                                    0
                                END AS isPreTax,
                                COALESCE(ded_class.symmetry_tax_id, 0) AS symmetryTaxId,
                                90 AS priority,
                                NULL AS eorEmployeeDeductionId,
                                NULL AS contractUnionDeductionId,
                                pb_ded.batch_deduction_id AS batchDeductionId,
                                one_Ded.timecard_deduction_id AS timecardDeductionId,
                                0 AS isOneTimeDeduction,
                                pb_ded.pr_vendor_id AS vendorId,
                                emp.pay_frequency AS payFrequency,
                                emp_type.employee_type AS employeeType,
                                emp_type.is_symmetry_nra AS isSymmetryNRA,
                                pb.batch_id AS batchId,
                                tch.start_of_week AS startOfWeek,
                                CASE
                                  WHEN emp.pay_frequency = 'D' THEN
                                    work_period_d
                                  WHEN emp.pay_frequency = 'W' THEN
                                    work_period_w
                                  WHEN emp.pay_frequency = 'BW' THEN
                                    work_period_bw
                                  WHEN emp.pay_frequency = 'SM' THEN
                                    work_period_sm
                                  WHEN emp.pay_frequency = 'M' THEN
                                    work_period_m
                                  WHEN emp.pay_frequency = 'Q' THEN
                                    work_period_q
                                  WHEN emp.pay_frequency = 'SA' THEN
                                    work_period_sa
                                  WHEN emp.pay_frequency = 'A' THEN
                                    work_period_a
                                  ELSE
                                    work_period_w
                                END AS workPeriod,
                                MONTH(tch.start_of_week) AS workMonth,
                                DATEPART(QUARTER, tch.start_of_week) AS workQuarter,
                                CASE
                                  WHEN emp.pay_frequency = 'D' THEN
                                    work_period_d
                                  WHEN emp.pay_frequency = 'W' THEN
                                    work_period_w
                                  WHEN emp.pay_frequency = 'BW' THEN
                                    work_period_bw
                                  WHEN emp.pay_frequency = 'SM' THEN
                                    work_period_sm
                                  WHEN emp.pay_frequency = 'M' THEN
                                    work_period_m
                                  WHEN emp.pay_frequency = 'Q' THEN
                                    work_period_q
                                  WHEN emp.pay_frequency = 'SA' THEN
                                    work_period_sa
                                  WHEN emp.pay_frequency = 'A' THEN
                                    work_period_a
                                  ELSE
                                    work_period_w
                                END AS payPeriod,
                                MONTH(pb.pay_date) AS payMonth,
                                DATEPART(QUARTER, pb.pay_date) AS payQuarter,
                                COALESCE(ded_type.deduction_type_id, -2) AS deductionTypeId,
                                COALESCE(ded_type.[description], '') AS description,
                                COALESCE(pb_ded.calc_by, '') AS calculateBy,
                                COALESCE(ded_type.calc_on, '') AS calcOn,
                                0.00 AS calculateOn,
                                COALESCE(pb_ded.calc_rate, 0) AS calculateRate,
                                COALESCE(ded_type.cap_lifetime_amt, 0) AS capLifetimeAmount,
                                CASE
                                  WHEN ded_type.cap_ytd_amt IS NOT NULL
                                       AND ded_type.cap_ytd_amt > 0
                                       AND ded_type.cap_ytd_amt <= COALESCE(ded_Limit.ytd_limit, 999999) THEN
                                    ded_type.cap_ytd_amt
                                  ELSE
                                    COALESCE(ded_Limit.ytd_limit, 0)
                                END AS capYtdAmount,
                                COALESCE(ded_type.cap_work_period_amt, 0) AS capWorkPeriodAmount,
                                COALESCE(ded_type.cap_month_amt, 0) AS capMonthAmount,
                                COALESCE(ded_type.cap_check_amt, 0) AS capCheckAmount,
                                0 AS isZeroNet,
                                0 AS isNotTaken,
                                0 AS employeeMatchPercent,
                                0 AS employeeMatchAmount,
                                1 AS isActive,
                                '' AS inActiveReason,
                                CASE
                                  WHEN DATEDIFF(YEAR, COALESCE(emp_m.birth_date, GETDATE()), @P_Pay_Date) >= COALESCE(ded_Limit.min_age_for_top_up, 999) THEN
                                    COALESCE(ded_Limit.top_up_limit, 0)
                                  ELSE
                                    0
                                END AS topUpLimit,
                                0 AS netCheckMin,
                                'BD' AS payCycle,
                                ded_type.is_billable_deduction AS isBillableDeduction,
                                '' AS unionId,
                                0 isExcludeVacation,
                                0 isExcludeHoliday,
                                pb_ded.tk1_val AS tk1Value,
                                pb_ded.tk2_val AS tk2Value,
                                pb_ded.tk3_val AS tk3Value,
                                pb_ded.tk4_val AS tk4Value,
                                pb_ded.tk5_val AS tk5Value,
                                pb_ded.tk6_val AS tk6Value,
                                pb_ded.tk7_val AS tk7Value,
                                pb_ded.tk8_val AS tk8Value,
                                pb_ded.tk9_val AS tk9Value,
                                pb_ded.tk10_val AS tk10Value,
                                ded_class.[description] AS deductionClass,
                                ded_type.deduction_type AS strdeductionType,
                                emp_type.employee_type_id AS employeeTypeId,
                                NULL AS note,
                                NULL AS workStartDate,
                                NULL AS effectiveDate
                FROM            Capspay.Tc_Timecard_Header tch
                INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                       AND pb.is_deleted = 0
                INNER JOIN      Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                          AND inv.invoice_group_id = @P_Invoice_Group_Id
                                                          AND inv.is_deleted = 0
                INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                           AND proj.is_deleted = 0
                INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                        AND cl.is_deleted = 0
                LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                              AND tcha.is_deleted = 0
                --INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                --                                               AND tcd.is_deleted = 0
                INNER JOIN      #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
                INNER JOIN      Capspay.Hg_Union_Contract un_cont ON ISNULL(tcg.contract_id, tch.contract_id) = un_cont.contract_id
                                                                     AND ISNULL(tcg.union_local_id, tch.union_local_id) = un_cont.union_local_id
                                                                     AND un_cont.is_deleted = 0
                INNER JOIN      Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = emp.eor_employee_id
                                                               AND cl.eor_id = emp.eor_id
                                                               AND emp.is_deleted = 0
                INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                        AND emp_m.is_deleted = 0
                INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                                     AND emp_type.is_deleted = 0
                INNER JOIN      Capspay.Pa_Batch_Deduction pb_ded ON pb_ded.batch_id = pb.batch_id
                                                                     AND pb_ded.is_deleted = 0
                INNER JOIN      Capspay.Pr_Deduction_Type ded_type ON pb_ded.deduction_type_id = ded_type.deduction_type_id
                                                                      AND ded_type.is_deleted = 0
                INNER JOIN      Capspay.Pr_Deduction_Class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
                                                                        AND ded_class.is_deleted = 0
                LEFT OUTER JOIN Capspay.Pr_Deduction_Limit ded_limit ON ded_class.symmetry_tax_id = ded_Limit.symmetry_tax_id
                                                                        AND ded_Limit.year = YEAR(@P_Pay_Date)
                                                                        AND ded_Limit.is_deleted = 0
                LEFT OUTER JOIN Capspay.Tc_Timecard_Deduction one_ded ON pb_ded.batch_deduction_id = one_ded.batch_deduction_id
                                                                         AND tch.timecard_header_id = one_Ded.timecard_header_id
                                                                         AND one_Ded.update_count != 0
                                                                         AND one_Ded.is_deleted = 0
                WHERE           tch.is_deleted = 0
                                AND ISNULL(tcha.is_negative_adjustment, 0) = 0
                                AND one_Ded.batch_deduction_id IS NULL
                                AND ded_class.description = 'Union Dues'
                -- 
                -- 
                UNION ALL
                -- 
                -- 
                SELECT          DISTINCT
                                '1-TIME' AS deductionType,
                                tch.timecard_header_id AS timecardHeaderId,
                                --  un_cont.union_contract_id,
                                0 AS contractUnionId,
                                emp.eor_employee_id AS eorEmployeeId,
                                emp_m.ssn AS ssn,
                                CASE
                                  WHEN COALESCE(ded_class.symmetry_tax_id, 0) > 0 THEN
                                    1
                                  ELSE
                                    0
                                END AS isPreTax,
                                COALESCE(ded_class.symmetry_tax_id, 0) AS symmetryTaxId,
                                CASE
                                  WHEN one_Ded.is_zero_net = 0 THEN
                                    0
                                  ELSE
                                    99
                                END AS priority,
                                one_Ded.eor_employee_deduction_id AS eorEmployeeDeductionId,
                                one_Ded.union_contract_deduction_id AS contractUnionDeductionId,
                                one_Ded.batch_deduction_id AS batchDeductionId,
                                one_Ded.timecard_deduction_id AS timecardDeductionId,
                                is_one_time_deduction AS isOneTimeDeduction,
                                one_Ded.pr_vendor_id AS vendorId,
                                emp.pay_frequency AS payFrequency,
                                emp_type.employee_type AS employeeType,
                                emp_type.is_symmetry_nra AS symmetryNRA,
                                pb.batch_id AS batchId,
                                tch.start_of_week AS startOfWeek,
                                CASE
                                  WHEN emp.pay_frequency = 'D' THEN
                                    work_period_d
                                  WHEN emp.pay_frequency = 'W' THEN
                                    work_period_w
                                  WHEN emp.pay_frequency = 'BW' THEN
                                    work_period_bw
                                  WHEN emp.pay_frequency = 'SM' THEN
                                    work_period_sm
                                  WHEN emp.pay_frequency = 'M' THEN
                                    work_period_m
                                  WHEN emp.pay_frequency = 'Q' THEN
                                    work_period_q
                                  WHEN emp.pay_frequency = 'SA' THEN
                                    work_period_sa
                                  WHEN emp.pay_frequency = 'A' THEN
                                    work_period_a
                                  ELSE
                                    work_period_w
                                END AS workPeriod,
                                MONTH(tch.start_of_week) AS workMonth,
                                DATEPART(QUARTER, tch.start_of_week) AS workQuarter,
                                CASE
                                  WHEN emp.pay_frequency = 'D' THEN
                                    work_period_d
                                  WHEN emp.pay_frequency = 'W' THEN
                                    work_period_w
                                  WHEN emp.pay_frequency = 'BW' THEN
                                    work_period_bw
                                  WHEN emp.pay_frequency = 'SM' THEN
                                    work_period_sm
                                  WHEN emp.pay_frequency = 'M' THEN
                                    work_period_m
                                  WHEN emp.pay_frequency = 'Q' THEN
                                    work_period_q
                                  WHEN emp.pay_frequency = 'SA' THEN
                                    work_period_sa
                                  WHEN emp.pay_frequency = 'A' THEN
                                    work_period_a
                                  ELSE
                                    work_period_w
                                END AS payPeriod,
                                MONTH(pb.pay_date) AS payMonth,
                                DATEPART(QUARTER, pb.pay_date) AS payQuarter,
                                COALESCE(ded_type.deduction_type_id, -2) AS deductionTypeId,
                                COALESCE(ded_type.[description], '') AS description,
                                COALESCE(one_Ded.calc_by, '') AS calculateBy,
                                CASE
                                  WHEN eor_ded.eor_employee_deduction_id IS NOT NULL THEN
                                    eor_ded.calc_on
                                  WHEN un_ded.union_contract_deduction_id IS NOT NULL THEN
                                    un_ded.calc_on
                                  WHEN pb_ded.batch_deduction_id IS NOT NULL THEN
                                    ded_type.calc_on
                                  ELSE
                                    ded_type.calc_on
                                END AS calcOn,
                                COALESCE(one_Ded.amount_calculated_on, 0) AS calculateOn,
                                COALESCE(one_Ded.calc_rate, 0) AS calculateRate,
                                CASE
                                  WHEN eor_ded.eor_employee_deduction_id IS NOT NULL THEN
                                    CASE
                                      WHEN eor_ded.cap_lifetime_amt IS NOT NULL
                                           AND eor_ded.cap_lifetime_amt > 0
                                           AND eor_ded.cap_lifetime_amt < CASE
                                                                            WHEN ded_type.cap_lifetime_amt > 0 THEN
                                                                              ded_type.cap_lifetime_amt
                                                                            ELSE
                                                                              999999
                                                                          END THEN
                                        eor_ded.cap_lifetime_amt
                                      ELSE
                                        COALESCE(ded_type.cap_lifetime_amt, 0)
                                    END
                                  WHEN un_ded.union_contract_deduction_id IS NOT NULL THEN
                                    CASE
                                      WHEN un_ded.cap_lifetime_amt IS NOT NULL
                                           AND un_ded.cap_lifetime_amt > 0
                                           AND un_ded.cap_lifetime_amt < CASE
                                                                           WHEN ded_type.cap_lifetime_amt > 0 THEN
                                                                             ded_type.cap_lifetime_amt
                                                                           ELSE
                                                                             999999
                                                                         END THEN
                                        un_ded.cap_lifetime_amt
                                      ELSE
                                        COALESCE(ded_type.cap_lifetime_amt, 0)
                                    END
                                  ELSE
                                    ded_type.cap_lifetime_amt
                                END AS capLifetimeAmount,
                                CASE
                                  WHEN eor_ded.eor_employee_deduction_id IS NOT NULL THEN
                                    CASE
                                      WHEN eor_ded.cap_ytd_amt IS NOT NULL
                                           AND eor_ded.cap_ytd_amt > 0
                                           AND eor_ded.cap_ytd_amt <= CASE
                                                                        WHEN ded_type.cap_ytd_amt > 0 THEN
                                                                          ded_type.cap_ytd_amt
                                                                        ELSE
                                                                          999999
                                                                      END
                                           AND eor_ded.cap_ytd_amt <= COALESCE(ded_Limit.ytd_limit, 999999) THEN
                                        eor_ded.cap_ytd_amt
                                      WHEN ded_type.cap_ytd_amt IS NOT NULL
                                           AND ded_type.cap_ytd_amt > 0
                                           AND ded_type.cap_ytd_amt <= COALESCE(ded_Limit.ytd_limit, 999999) THEN
                                        ded_type.cap_ytd_amt
                                      ELSE
                                        COALESCE(ded_Limit.ytd_limit, 0)
                                    END
                                  WHEN un_ded.union_contract_deduction_id IS NOT NULL THEN
                                    CASE
                                      WHEN un_ded.cap_ytd_amt IS NOT NULL
                                           AND un_ded.cap_ytd_amt > 0
                                           AND un_ded.cap_ytd_amt <= CASE
                                                                       WHEN ded_type.cap_ytd_amt > 0 THEN
                                                                         ded_type.cap_ytd_amt
                                                                       ELSE
                                                                         999999
                                                                     END
                                           AND un_ded.cap_ytd_amt <= COALESCE(ded_Limit.ytd_limit, 999999) THEN
                                        un_ded.cap_ytd_amt
                                      WHEN ded_type.cap_ytd_amt IS NOT NULL
                                           AND ded_type.cap_ytd_amt > 0
                                           AND ded_type.cap_ytd_amt <= COALESCE(ded_Limit.ytd_limit, 999999) THEN
                                        ded_type.cap_ytd_amt
                                      ELSE
                                        COALESCE(ded_Limit.ytd_limit, 0)
                                    END
                                  ELSE
                                    CASE
                                      WHEN ded_type.cap_ytd_amt IS NOT NULL
                                           AND ded_type.cap_ytd_amt > 0
                                           AND ded_type.cap_ytd_amt <= COALESCE(ded_Limit.ytd_limit, 999999) THEN
                                        ded_type.cap_ytd_amt
                                      ELSE
                                        COALESCE(ded_Limit.ytd_limit, 0)
                                    END
                                END AS capYtdAmount,
                                CASE
                                  WHEN eor_ded.eor_employee_deduction_id IS NOT NULL THEN
                                    CASE
                                      WHEN eor_ded.cap_work_period_amt IS NOT NULL
                                           AND eor_ded.cap_work_period_amt > 0
                                           AND eor_ded.cap_work_period_amt < CASE
                                                                               WHEN ded_type.cap_work_period_amt > 0 THEN
                                                                                 ded_type.cap_work_period_amt
                                                                               ELSE
                                                                                 999999
                                                                             END THEN
                                        eor_ded.cap_work_period_amt
                                      ELSE
                                        COALESCE(ded_type.cap_work_period_amt, 0)
                                    END
                                  WHEN un_ded.union_contract_deduction_id IS NOT NULL THEN
                                    CASE
                                      WHEN un_ded.cap_work_period_amt IS NOT NULL
                                           AND un_ded.cap_work_period_amt > 0
                                           AND un_ded.cap_work_period_amt < CASE
                                                                              WHEN ded_type.cap_work_period_amt > 0 THEN
                                                                                ded_type.cap_work_period_amt
                                                                              ELSE
                                                                                999999
                                                                            END THEN
                                        un_ded.cap_work_period_amt
                                      ELSE
                                        ded_type.cap_work_period_amt
                                    END
                                  ELSE
                                    ded_type.cap_work_period_amt
                                END AS capWorkPeriodAmount,
                                CASE
                                  WHEN eor_ded.eor_employee_deduction_id IS NOT NULL THEN
                                    CASE
                                      WHEN eor_ded.cap_month_amt IS NOT NULL
                                           AND eor_ded.cap_month_amt > 0
                                           AND eor_ded.cap_month_amt < CASE
                                                                         WHEN ded_type.cap_month_amt > 0 THEN
                                                                           ded_type.cap_month_amt
                                                                         ELSE
                                                                           999999
                                                                       END THEN
                                        eor_ded.cap_month_amt
                                      ELSE
                                        COALESCE(ded_type.cap_month_amt, 0)
                                    END
                                  WHEN un_ded.union_contract_deduction_id IS NOT NULL THEN
                                    CASE
                                      WHEN un_ded.cap_month_amt IS NOT NULL
                                           AND un_ded.cap_month_amt > 0
                                           AND un_ded.cap_month_amt < CASE
                                                                        WHEN ded_type.cap_month_amt > 0 THEN
                                                                          ded_type.cap_month_amt
                                                                        ELSE
                                                                          999999
                                                                      END THEN
                                        un_ded.cap_month_amt
                                      ELSE
                                        COALESCE(ded_type.cap_month_amt, 0)
                                    END
                                  ELSE
                                    ded_type.cap_month_amt
                                END AS capMonthAmount,
                                CASE
                                  WHEN eor_ded.eor_employee_deduction_id IS NOT NULL THEN
                                    CASE
                                      WHEN eor_ded.cap_check_amt IS NOT NULL
                                           AND eor_ded.cap_check_amt > 0
                                           AND eor_ded.cap_check_amt < CASE
                                                                         WHEN ded_type.cap_check_amt > 0 THEN
                                                                           ded_type.cap_check_amt
                                                                         ELSE
                                                                           999999
                                                                       END THEN
                                        eor_ded.cap_check_amt
                                      ELSE
                                        COALESCE(ded_type.cap_check_amt, 0)
                                    END
                                  WHEN un_ded.union_contract_deduction_id IS NOT NULL THEN
                                    CASE
                                      WHEN un_ded.cap_check_amt IS NOT NULL
                                           AND un_ded.cap_check_amt > 0
                                           AND un_ded.cap_check_amt < CASE
                                                                        WHEN ded_type.cap_check_amt > 0 THEN
                                                                          ded_type.cap_check_amt
                                                                        ELSE
                                                                          999999
                                                                      END THEN
                                        un_ded.cap_check_amt
                                      ELSE
                                        COALESCE(ded_type.cap_check_amt, 0)
                                    END
                                  ELSE
                                    ded_type.cap_check_amt
                                END AS capCheckAmount,
                                one_Ded.is_zero_net AS isZeroNet,
                                one_Ded.is_not_taken AS isNotTaken,
                                CASE
                                  WHEN eor_ded.eor_employee_deduction_id IS NOT NULL THEN
                                    eor_ded.emp_match_pct
                                  WHEN un_ded.union_contract_deduction_id IS NOT NULL THEN
                                    un_ded.emp_match_pct
                                  ELSE
                                    0
                                END AS employeeMatchPercent,
                                CASE
                                  WHEN eor_ded.eor_employee_deduction_id IS NOT NULL THEN
                                    eor_ded.emp_match_amt
                                  WHEN un_ded.union_contract_deduction_id IS NOT NULL THEN
                                    un_ded.emp_match_amt
                                  ELSE
                                    0
                                END AS employeeMatchAmount,
                                CASE
                                  WHEN eor_ded.eor_employee_deduction_id IS NOT NULL THEN
                                    eor_ded.is_active
                                  WHEN un_ded.union_contract_deduction_id IS NOT NULL THEN
                                    un_ded.is_active
                                  ELSE
                                    1
                                END AS isActive,
                                CASE
                                  WHEN eor_ded.eor_employee_deduction_id IS NOT NULL THEN
                                    COALESCE(eor_ded.inactive_reason, '')
                                  WHEN un_ded.union_contract_deduction_id IS NOT NULL THEN
                                    COALESCE(un_ded.inactive_reason, '')
                                  ELSE
                                    ''
                                END AS inActiveReason,
                                CASE
                                  WHEN eor_ded.eor_employee_deduction_id IS NOT NULL THEN
                                    CASE
                                      WHEN DATEDIFF(YEAR, COALESCE(emp_m.birth_date, GETDATE()), @P_Pay_Date) >= COALESCE(ded_Limit.min_age_for_top_up, 999)
                                           AND eor_ded.cap_ytd_catchup_amt IS NOT NULL
                                           AND eor_ded.cap_ytd_catchup_amt > 0
                                           AND eor_ded.cap_ytd_catchup_amt <= COALESCE(ded_Limit.top_up_limit, 999999) THEN
                                        eor_ded.cap_ytd_catchup_amt
                                      WHEN DATEDIFF(YEAR, COALESCE(emp_m.birth_date, GETDATE()), @P_Pay_Date) >= COALESCE(ded_Limit.min_age_for_top_up, 999) THEN
                                        COALESCE(ded_Limit.top_up_limit, 0)
                                      ELSE
                                        0
                                    END
                                  WHEN un_ded.union_contract_deduction_id IS NOT NULL THEN
                                    CASE
                                      WHEN DATEDIFF(YEAR, COALESCE(emp_m.birth_date, GETDATE()), @P_Pay_Date) >= COALESCE(ded_Limit.min_age_for_top_up, 999)
                                           AND un_ded.cap_ytd_catchup_amt IS NOT NULL
                                           AND un_ded.cap_ytd_catchup_amt > 0
                                           AND un_ded.cap_ytd_catchup_amt <= COALESCE(ded_Limit.top_up_limit, 999999) THEN
                                        un_ded.cap_ytd_catchup_amt
                                      WHEN DATEDIFF(YEAR, COALESCE(emp_m.birth_date, GETDATE()), @P_Pay_Date) >= COALESCE(ded_Limit.min_age_for_top_up, 999) THEN
                                        COALESCE(ded_Limit.top_up_limit, 0)
                                      ELSE
                                        0
                                    END
                                  ELSE
                                    CASE
                                      WHEN DATEDIFF(YEAR, COALESCE(emp_m.birth_date, GETDATE()), @P_Pay_Date) >= COALESCE(ded_Limit.min_age_for_top_up, 999) THEN
                                        COALESCE(ded_Limit.top_up_limit, 0)
                                      ELSE
                                        0
                                    END
                                END AS topUpLimit,
                                CASE
                                  WHEN eor_ded.eor_employee_deduction_id IS NOT NULL THEN
                                    eor_ded.net_check_min
                                  WHEN un_ded.union_contract_deduction_id IS NOT NULL THEN
                                    un_ded.net_check_min
                                  ELSE
                                    0
                                END AS netCheckMin,
                                'OT' AS payCycle,
                                ded_type.is_billable_deduction AS isBillableDeduction,
                                '' AS unionId,
                                0 isExcludeVacation,
                                0 isExcludeHoliday,
                                one_Ded.tk1_val AS tk1Value,
                                one_Ded.tk2_val AS tk2Value,
                                one_Ded.tk3_val AS tk3Value,
                                one_Ded.tk4_val AS tk4Value,
                                one_Ded.tk5_val AS tk5Value,
                                one_Ded.tk6_val AS tk6Value,
                                one_Ded.tk7_val AS tk7Value,
                                one_Ded.tk8_val AS tk8Value,
                                one_Ded.tk9_val AS tk9Value,
                                one_Ded.tk10_val AS tk10Value,
                                ded_class.[description] AS deductionClass,
                                ded_type.deduction_type AS strdeductionType,
                                emp_type.employee_type_id AS employeeTypeId,
                                one_Ded.note AS note,
                                NULL AS workStartDate,
                                NULL AS effectiveDate
                FROM            Capspay.Tc_Timecard_Header tch
                INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                       AND pb.is_deleted = 0
                INNER JOIN      Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                          AND inv.invoice_group_id = @P_Invoice_Group_Id
                                                          AND inv.is_deleted = 0
                INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                           AND proj.is_deleted = 0
                INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                        AND cl.is_deleted = 0
                LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                              AND tcha.is_deleted = 0
                --INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                --                                               AND tcd.is_deleted = 0
                INNER JOIN      #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
                INNER JOIN      Capspay.Hg_Union_Contract un_cont ON ISNULL(tcg.contract_id, tch.contract_id) = un_cont.contract_id
                                                                     AND ISNULL(tcg.union_local_id, tch.union_local_id) = un_cont.union_local_id
                                                                     AND un_cont.is_deleted = 0
                INNER JOIN      Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = emp.eor_employee_id
                                                               AND cl.eor_id = emp.eor_id
                                                               AND emp.is_deleted = 0
                INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                        AND emp_m.is_deleted = 0
                INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                                     AND emp_type.is_deleted = 0
                INNER JOIN      Capspay.Tc_Timecard_Deduction one_Ded ON tch.timecard_header_id = one_Ded.timecard_header_id
                                                                         -- AND one_Ded.is_not_taken = 0
                                                                         AND one_Ded.is_deleted = 0
                INNER JOIN      Capspay.Pr_Deduction_Type ded_type ON one_Ded.deduction_type_id = ded_type.deduction_type_id
                                                                      AND ded_type.is_deleted = 0
                INNER JOIN      Capspay.Pr_Deduction_Class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
                                                                        AND ded_class.is_deleted = 0
                LEFT OUTER JOIN Capspay.Pr_Deduction_Limit ded_Limit ON ded_class.symmetry_tax_id = ded_Limit.symmetry_tax_id
                                                                        AND ded_Limit.[year] = YEAR(@P_Pay_Date)
                                                                        AND ded_Limit.is_deleted = 0
                LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Deduction eor_ded ON one_Ded.eor_employee_deduction_id = eor_ded.eor_employee_deduction_id
                                                                             AND eor_ded.is_deleted = 0
                LEFT OUTER JOIN Capspay.Hg_Union_Contract_Deduction un_ded ON one_Ded.union_contract_deduction_id = un_ded.union_contract_deduction_id
                                                                              AND un_ded.is_deleted = 0
                LEFT OUTER JOIN Capspay.Pa_Batch_Deduction pb_ded ON pb_ded.batch_deduction_id = one_Ded.batch_deduction_id
                                                                     AND pb_ded.is_deleted = 0
                WHERE           tch.is_deleted = 0
                                AND ISNULL(tcha.is_negative_adjustment, 0) = 0
                                AND ded_class.description = 'Union Dues'
                                AND ((one_Ded.is_one_time_deduction = 1
                                      AND eor_ded.eor_employee_deduction_id IS NULL
                                      AND un_ded.union_contract_deduction_id IS NULL
                                      AND pb_ded.batch_deduction_id IS NULL)
                                      OR ((one_Ded.update_count > 0)
                                          AND ((eor_ded.eor_employee_deduction_id IS NOT NULL
                                                AND eor_ded.is_deleted = 0
                                                AND eor_ded.is_active = 1)
                                                OR (un_ded.union_contract_deduction_id IS NOT NULL
                                                    AND un_ded.is_deleted = 0
                                                    AND un_ded.is_active = 1)
                                                OR (pb_ded.batch_deduction_id IS NOT NULL
                                                    AND pb_ded.is_deleted = 0))))
                ORDER           BY
                  eoremployeeid,
                  iszeronet,
                  ispretax DESC,
                  priority,
                  payfrequency,
                  employeetype,
                  batchid,
                  startofweek,
                  timecardheaderid
            END
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END

GO 
