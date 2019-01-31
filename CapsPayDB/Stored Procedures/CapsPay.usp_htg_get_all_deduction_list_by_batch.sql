SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[usp_htg_get_all_deduction_list_by_batch] @P_Batch_Id            BIGINT,
                                                                     @P_Timecard_Header_Id  BIGINT,
                                                                     @P_Pay_Date            DATE,
                                                                     @Is_Pension_Adjustment BIT = 0
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

  BEGIN
      BEGIN TRY
          IF @P_Batch_Id IS NULL
              OR @P_Pay_Date IS NULL
            RETURN

          DECLARE @V_Invalid_Hrc_Deductions INT = 0;

          INSERT INTO CapsPay.Tc_Timecard_Msgs
                      (batch_id,
                       timecard_header_id,
                       ssn,
                       created_on,
                       process_type,
                       severity,
                       compute_msg,
                       is_deleted,
                       updated_by)
          (SELECT          DISTINCT
                           @P_Batch_Id,-- Batch_Id - bigint
                           @P_Timecard_Header_Id,-- Timecard_Header_Id - bigint
                           NULL,-- SSN - varchar(10)
                           GETDATE(),-- Created_On - datetime
                           'HTG',-- Process_Type - varchar(10)
                           'E',-- Severity - varchar(3)
                           'Deduction calculation is aborted, union deductions have effective dates between the date range specified.',
                           0,-- Is_Deleted - smallint
                           MAX(tch.updated_by) -- Updated_By - int
           FROM            Capspay.Tc_Timecard_Header tch
           INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                  AND tch.batch_id = @P_Batch_Id
                                                  AND pb.is_deleted = 0
           INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                      AND proj.is_deleted = 0
           INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                   AND cl.is_deleted = 0
           INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                          AND tcd.is_deleted = 0
           INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                            AND tcd.timecard_day_id = tcg.timecard_day_id
                                                            AND tcg.is_deleted = 0
           INNER JOIN      Capspay.Em_Project_Employee proj_emp ON proj_emp.project_employee_id = ISNULL(tcg.project_employee_id, tch.project_employee_id)
                                                                   AND proj_emp.is_deleted = 0
           INNER JOIN      Capspay.Em_Employee cl_emp ON cl_emp.employee_id = proj_emp.employee_id
                                                         AND proj_emp.is_deleted = 0
           INNER JOIN      Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = emp.eor_employee_id
                                                          AND cl.eor_id = emp.eor_id
                                                          AND emp.is_deleted = 0
           INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                                AND emp_type.is_deleted = 0
           INNER JOIN      Capspay.Hg_Union_Contract_Deduction un_ded ON proj_emp.union_contract_id = un_ded.union_contract_id
                                                                         AND COALESCE(un_ded.effective_date, '2001-01-01') <= tcg.work_end_date
                                                                         AND COALESCE(un_ded.effective_date, '2001-01-01') > tcg.work_start_date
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
           INNER JOIN      Capspay.Ax_Union_Local un ON un_cont.union_local_id = un.union_local_id
                                                        AND un.is_deleted = 0
           LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                         AND tcha.is_deleted = 0
           WHERE           pb.batch_id = @P_Batch_Id
                           AND tch.timecard_header_id = @P_Timecard_Header_Id
                           AND tch.is_deleted = 0
                           AND ISNULL(tcha.is_negative_adjustment, 0) = 0
                           AND tcg.work_start_date != tcg.work_end_date
                           AND ISNULL(tch.timecard_type_id, 0) = 5
           GROUP           BY
            emp.eor_employee_id,
            tch.timecard_header_id,
            un_cont.union_contract_id,
            un_ded.deduction_type_id,
            un_ded.union_contract_deduction_id,
            COALESCE(un_ded.effective_date, '2001-01-01'))

          SET @V_Invalid_Hrc_Deductions = @@ROWCOUNT

          IF @V_Invalid_Hrc_Deductions > 0
            BEGIN
                SELECT 'Deduction calculation is aborted, Union Deductions have effective dates between the date range specified.' AS errorMessage

                -- Mark TC as Errored
                UPDATE CapsPay.Tc_Timecard_Header
                SET    is_calc_error = 1
                WHERE  timecard_header_id = @P_Timecard_Header_Id
            END
          ELSE
            BEGIN
                UPDATE CapsPay.Tc_Timecard_Header
                SET    is_calc_error = 0
                WHERE  timecard_header_id = @P_Timecard_Header_Id

                IF @Is_Pension_Adjustment = 0
                  BEGIN
                      IF OBJECT_ID('tempdb..#tmp_eoremp_deds') IS NOT NULL
                        DROP TABLE #tmp_eoremp_deds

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
                      INTO            #tmp_eoremp_deds
                      FROM            Capspay.Tc_Timecard_Header tch
                      INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                             AND tch.batch_id = @P_Batch_Id
                                                             AND pb.is_deleted = 0
                      INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                                 AND proj.is_deleted = 0
                      INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                              AND cl.is_deleted = 0
                      INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                                     AND tcd.is_deleted = 0
                      INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                                       AND tcd.timecard_day_id = tcg.timecard_day_id
                                                                       AND tcg.is_deleted = 0
                      --INNER JOIN      Capspay.Em_Project_Employee proj_emp ON isnull(tcg.project_employee_id, tch.project_employee_id) = proj_emp.project_employee_id
                      --                                                        AND proj_emp.is_deleted = 0
                      --INNER JOIN      Capspay.Em_Employee cl_emp ON proj_emp.employee_id = cl_emp.employee_id
                      --                                              AND cl_emp.is_deleted = 0
                      INNER JOIN      Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                                     AND cl.eor_id = emp.eor_id
                                                                     AND emp.is_deleted = 0
                      INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                                           AND emp_type.is_deleted = 0
                      INNER JOIN      Capspay.Eo_Eor_Employee_Deduction emp_ded ON emp.eor_employee_id = emp_ded.eor_employee_id
                                                                                   AND (COALESCE(emp_ded.union_local_id, '') = ''
                                                                                         OR emp_ded.union_local_id = ISNULL(tcg.union_local_id, tch.union_local_id))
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
                      LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                                    AND tcha.is_deleted = 0
                      WHERE           pb.batch_id = @P_Batch_Id
                                      AND tch.timecard_header_id = @P_Timecard_Header_Id
                                      AND tch.is_deleted = 0
                                      AND ISNULL(tcha.is_negative_adjustment, 0) = 0
                                      AND ((COALESCE(emp_ded.pay_cycle, emp.pay_frequency) = 'AP')
                                            OR tch.timecard_header_id IS NOT NULL)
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
                             JOIN CapsPay.Cl_Client cl ON cl.client_id = c.client_id
                                                          AND cl.is_deleted = 0
                             JOIN #tmp_eoremp_deds p ON p.deduction_type_id = c.deduction_type_id
                                                        AND p.eor_employee_id = c.eor_employee_id
                                                        AND p.client_id = cl.client_parent_id
                      WHERE  C.is_restrict_to_client_parent = 0
                             AND p.is_restrict_to_client_parent = 1

                      /*remove duplicate deduction of child client*/
                      DELETE FROM #tmp_eoremp_deds
                      WHERE  dup_child_ded = 1

                      IF OBJECT_ID('tempdb..#zz_union_deds') IS NOT NULL
                        DROP TABLE #zz_union_deds

                      SELECT          emp.eor_employee_id,
                                      tch.timecard_header_id,
                                      un_cont.union_contract_id,
                                      un_ded.deduction_type_id,
                                      NULL AS work_start_date,
                                      MAX(COALESCE(un_ded.effective_date, '2001-01-01')) AS effective_date
                      INTO            #zz_union_deds
                      FROM            Capspay.Tc_Timecard_Header tch
                      INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                             AND tch.batch_id = @P_Batch_Id
                                                             AND pb.is_deleted = 0
                      INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                                 AND proj.is_deleted = 0
                      INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                              AND cl.is_deleted = 0
                      INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                                     AND tcd.is_deleted = 0
                      INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                                       AND tcd.timecard_day_id = tcg.timecard_day_id
                                                                       AND tcg.is_deleted = 0
                      INNER JOIN      Capspay.Em_Project_Employee proj_emp ON proj_emp.project_employee_id = ISNULL(tcg.project_employee_id, tch.project_employee_id)
                                                                              AND proj_emp.is_deleted = 0
                      INNER JOIN      Capspay.Em_Employee cl_emp ON cl_emp.employee_id = proj_emp.employee_id
                                                                    AND proj_emp.is_deleted = 0
                      INNER JOIN      Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = emp.eor_employee_id
                                                                     AND cl.eor_id = emp.eor_id
                                                                     AND emp.is_deleted = 0
                      INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                                           AND emp_type.is_deleted = 0
                      INNER JOIN      Capspay.Hg_Union_Contract_Deduction un_ded ON proj_emp.union_contract_id = un_ded.union_contract_id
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
                      INNER JOIN      Capspay.Ax_Union_Local un ON un_cont.union_local_id = un.union_local_id
                                                                   AND un.is_deleted = 0
                      LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                                    AND tcha.is_deleted = 0
                      WHERE           pb.batch_id = @P_Batch_Id
                                      AND tch.timecard_header_id = @P_Timecard_Header_Id
                                      AND tch.is_deleted = 0
                                      AND ISNULL(tcha.is_negative_adjustment, 0) = 0
                      GROUP           BY
                        emp.eor_employee_id,
                        tch.timecard_header_id,
                        un_cont.union_contract_id,
                        un_ded.deduction_type_id,
                        tcg.work_start_date
                      HAVING
                        MAX(COALESCE(un_ded.effective_date, '2001-01-01')) <= MIN(tcg.work_start_date)
                      ORDER           BY
                        emp.eor_employee_id,
                        tch.timecard_header_id,
                        un_cont.union_contract_id,
                        un_ded.deduction_type_id

                      IF OBJECT_ID('tempdb..#tmp_final_eor_deductions') IS NOT NULL
                        DROP TABLE #tmp_final_eor_deductions

                      SELECT          'EOR' AS deductionType,
                                      cl_emp.eor_employee_id AS eorEmployeeId,
                                      tch.timecard_header_id AS timecardHeaderId,
                                      emp_ded.union_contract_id AS contractUnionId,
                                      emp_ded.eor_employee_deduction_id AS eorEmployeeDeductionId,
                                      NULL AS contractUnionDeductionId,
                                      NULL AS batchDeductionId,
                                      NULL AS timecardDeductionId,
                                      0 AS isOneTimeDeduction,
                                      pb.batch_id AS batchId,
                                      '' AS unionId,
                                      emp_ded.union_local_id AS unionLocalId,
                                      SUM(CASE
                                            WHEN tch.timecard_type_id = 5
                                                 AND tcg.work_start_date != tcg.work_end_date THEN
                                              1
                                            ELSE
                                              0
                                          END) AS isDateRangeUsed
                      INTO            #tmp_final_eor_deductions
                      FROM            Capspay.Tc_Timecard_Header tch
                      INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                             AND pb.batch_id = @P_Batch_Id
                                                             AND pb.is_deleted = 0
                      INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                                 AND proj.is_deleted = 0
                      INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                              AND cl.is_deleted = 0
                      INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                                     AND tcd.is_deleted = 0
                      INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                                       AND tcd.timecard_day_id = tcg.timecard_day_id
                                                                       AND tcg.is_deleted = 0
                      INNER JOIN      Capspay.Em_Project_Employee proj_emp ON ISNULL(tcg.project_employee_id, tch.project_employee_id) = proj_emp.project_employee_id
                                                                              AND proj_emp.is_deleted = 0
                      INNER JOIN      Capspay.Em_Employee cl_emp ON cl_emp.employee_id = proj_emp.employee_id
                                                                    AND proj_emp.is_deleted = 0
                      INNER JOIN      Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                                     AND cl.eor_id = emp.eor_id
                                                                     AND emp.is_deleted = 0
                      INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                                           AND emp_type.is_deleted = 0
                      INNER JOIN      Capspay.Eo_Eor_Employee_Deduction emp_ded ON emp.eor_employee_id = emp_ded.eor_employee_id
                                                                                   AND (COALESCE(emp_ded.union_local_id, '') = ''
                                                                                         OR emp_ded.union_local_id = ISNULL(tcg.union_local_id, tch.union_local_id))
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
                      INNER JOIN      #tmp_eoremp_deds temp_ded ON temp_ded.eor_employee_deduction_id = emp_ded.eor_employee_deduction_id
                      LEFT OUTER JOIN Capspay.Pr_Invoice_Group ig ON emp_ded.invoice_group_id = ig.invoice_group_id
                                                                     AND ig.is_deleted = 0
                      INNER JOIN      Capspay.Pr_Deduction_Type ded_type ON emp_ded.deduction_type_id = ded_type.deduction_type_id
                                                                            AND (ded_type.deduction_type != 'RECB'
                                                                                  OR COALESCE(ig.is_finalized, 0) = 1)
                                                                            AND ded_type.is_deleted = 0
                      INNER JOIN      Capspay.Pr_Deduction_Class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
                                                                              AND ded_class.is_deleted = 0
                      LEFT OUTER JOIN Capspay.Pr_Deduction_Limit ded_limit ON ded_class.symmetry_tax_id = ded_limit.symmetry_tax_id
                                                                              AND ded_limit.[year] = YEAR(@P_Pay_Date)
                                                                              AND ded_limit.is_deleted = 0
                      LEFT OUTER JOIN Capspay.Tc_Timecard_Deduction tc_ded ON emp_ded.eor_employee_deduction_id = tc_ded.eor_employee_deduction_id
                                                                              AND tch.timecard_header_id = tc_ded.timecard_header_id
                                                                              AND tc_ded.update_count != 0
                                                                              AND tc_ded.is_deleted = 0
                      LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                                    AND tcha.is_deleted = 0
                      WHERE           pb.batch_id = @P_Batch_Id
                                      AND tch.timecard_header_id = @P_Timecard_Header_Id
                                      AND emp_ded.is_active = 1
                                      AND tch.is_deleted = 0
                                      AND ISNULL(tcha.is_negative_adjustment, 0) = 0
                                      AND tc_ded.eor_employee_deduction_id IS NULL
                                      AND ((COALESCE(emp_ded.pay_cycle, emp.pay_frequency) = 'AP')
                                            OR tch.timecard_header_id IS NOT NULL)
                      GROUP           BY
                        cl_emp.eor_employee_id,
                        pb.batch_id,
                        tch.timecard_header_id,
                        emp_ded.eor_employee_deduction_id,
                        emp_ded.union_local_id,
                        emp_ded.union_contract_id

                      IF OBJECT_ID('tempdb..#tmp_final_union_deductions') IS NOT NULL
                        DROP TABLE #tmp_final_union_deductions

                      SELECT          'UNION' AS deductionType,
                                      emp.eor_employee_id AS eorEmployeeId,
                                      tch.timecard_header_id AS timecardHeaderId,
                                      #zz_Union_Deds.union_contract_id AS contractUnionId,
                                      NULL AS eorEmployeeDeductionId,
                                      un_ded.union_contract_deduction_id AS contractUnionDeductionId,
                                      NULL AS batchDeductionId,
                                      NULL AS timecardDeductionId,
                                      0 AS isOneTimeDeduction,
                                      pb.batch_id AS batchId,
                                      un.union_id AS unionId,
                                      un.union_local_id AS unionLocalId,
                                      SUM(CASE
                                            WHEN tch.timecard_type_id = 5
                                                 AND tcg.work_start_date != tcg.work_end_date THEN
                                              1
                                            ELSE
                                              0
                                          END) AS isDateRangeUsed,
                                      #zz_Union_Deds.work_start_date,
                                      MAX(#zz_Union_Deds.effective_date) AS effectiveDate
                      INTO            #tmp_final_union_deductions
                      FROM            Capspay.Tc_Timecard_Header tch
                      INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                             AND pb.batch_id = @P_Batch_Id
                                                             AND pb.is_deleted = 0
                      INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                                 AND proj.is_deleted = 0
                      INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                              AND cl.is_deleted = 0
                      INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                                     AND tcd.is_deleted = 0
                      INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                                       AND tcd.timecard_day_id = tcg.timecard_day_id
                                                                       AND tcg.is_deleted = 0
                      INNER JOIN      Capspay.Em_Project_Employee proj_emp ON ISNULL(tcg.project_employee_id, tch.project_employee_id) = proj_emp.project_employee_id
                                                                              AND proj_emp.is_deleted = 0
                      INNER JOIN      Capspay.Em_Employee cl_emp ON proj_emp.employee_id = cl_emp.employee_id
                      --                                              AND cl_emp.is_deleted = 0
                      INNER JOIN      Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = emp.eor_employee_id
                                                                     AND cl.eor_id = emp.eor_id
                                                                     AND emp.is_deleted = 0
                      INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                                           AND emp_type.is_deleted = 0
                      INNER JOIN      Capspay.Hg_Union_Contract_Deduction un_ded ON proj_emp.union_contract_id = un_ded.union_contract_id
                                                                                    -- AND COALESCE(un_ded.effective_date, '2001-01-01') <= @Pay_Date 
                                                                                    AND (COALESCE(un_ded.pay_cycle, '') = ''
                                                                                          OR COALESCE(un_ded.pay_cycle, '') = 'AP'
                                                                                          OR COALESCE(un_ded.pay_cycle, '') = 'C'
                                                                                          OR COALESCE(un_ded.pay_cycle, '') = 'PC'
                                                                                          OR COALESCE(un_ded.pay_cycle, '') = emp.pay_frequency)
                                                                                    AND un_ded.is_deleted = 0
                      INNER JOIN      #zz_union_deds ON cl_emp.eor_employee_id = #zz_Union_Deds.eor_employee_id
                                                        AND tch.timecard_header_id = #zz_Union_Deds.timecard_header_id
                                                        AND un_ded.union_contract_id = #zz_Union_Deds.union_contract_id
                                                        AND un_ded.deduction_type_id = #zz_Union_Deds.deduction_type_id
                                                        AND un_ded.effective_date = #zz_Union_Deds.effective_date
                      INNER JOIN      Capspay.Hg_Union_Contract un_cont ON un_ded.union_contract_id = un_cont.union_contract_id
                                                                           AND ISNULL(tcg.contract_id, tch.contract_id) = un_cont.contract_id
                                                                           AND un_cont.is_deleted = 0
                      INNER JOIN      Capspay.Ax_Union_Local un ON un_cont.union_local_id = un.union_local_id
                                                                   AND un.is_deleted = 0
                      INNER JOIN      Capspay.Pr_Deduction_Type ded_type ON un_ded.deduction_type_id = ded_type.deduction_type_id
                                                                            AND ded_type.is_deleted = 0
                      INNER JOIN      Capspay.Pr_Deduction_Class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
                                                                              AND ded_class.is_deleted = 0
                      LEFT OUTER JOIN Capspay.Pr_Deduction_Limit ded_limit ON ded_class.symmetry_tax_id = ded_limit.symmetry_tax_id
                                                                              AND ded_limit.[year] = YEAR(@P_Pay_Date)
                                                                              AND ded_limit.is_deleted = 0
                      LEFT OUTER JOIN Capspay.Tc_Timecard_Deduction tc_ded ON un_ded.union_contract_deduction_id = tc_ded.union_contract_deduction_id
                                                                              AND tch.timecard_header_id = tc_ded.timecard_header_id
                                                                              AND tc_ded.update_count != 0
                                                                              AND tc_ded.is_deleted = 0
                      --LEFT OUTER JOIN Capspay.Pa_Batch_Deduction pb_ded ON pb_ded.batch_id = pb.batch_id
                      --                                                     AND pb_ded.is_deleted = 0
                      LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                                    AND tcha.is_deleted = 0
                      WHERE           pb.batch_id = @P_Batch_Id
                                      AND tch.timecard_header_id = @P_Timecard_Header_Id
                                      AND un_ded.is_active = 1
                                      AND tch.is_deleted = 0
                                      AND ISNULL(tcha.is_negative_adjustment, 0) = 0
                                      AND tc_ded.batch_deduction_id IS NULL
                      GROUP           BY
                        emp.eor_employee_id,
                        pb.batch_id,
                        tch.timecard_header_id,
                        #zz_Union_Deds.union_contract_id,
                        un_ded.union_contract_deduction_id,
                        un.union_id,
                        un.union_local_id,
                        #zz_Union_Deds.work_start_date

                      IF OBJECT_ID('tempdb..#zz_final_batch_deductions') IS NOT NULL
                        DROP TABLE #zz_final_batch_deductions

                      SELECT          'BATCH' AS deductionType,
                                      emp.eor_employee_id AS eorEmployeeId,
                                      tch.timecard_header_id AS timecardHeaderId,
                                      0 AS contractUnionId,
                                      NULL AS eorEmployeeDeductionId,
                                      NULL AS contractUnionDeductionId,
                                      pb_ded.batch_deduction_id AS batchDeductionId,
                                      NULL AS timecardDeductionId,
                                      0 AS isOneTimeDeduction,
                                      pb.batch_id AS batchId,
                                      '' AS unionId,
                                      SUM(CASE
                                            WHEN tch.timecard_type_id = 5
                                                 AND tcg.work_start_date != tcg.work_end_date THEN
                                              1
                                            ELSE
                                              0
                                          END) AS isDateRangeUsed
                      INTO            #zz_final_batch_deductions
                      FROM            Capspay.Tc_Timecard_Header tch
                      INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                             AND pb.batch_id = @P_Batch_Id
                                                             AND pb.is_deleted = 0
                      LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                                    AND tcha.is_deleted = 0
                      INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                                 AND proj.is_deleted = 0
                      INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                              AND cl.is_deleted = 0
                      INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                                     AND tcd.is_deleted = 0
                      INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                                       AND tcd.timecard_day_id = tcg.timecard_day_id
                                                                       AND tcg.is_deleted = 0
                      --INNER JOIN      Capspay.Em_Project_Employee proj_emp ON isnull(tcg.project_employee_id, tch.project_employee_id) = proj_emp.project_employee_id
                      --                                                        AND proj_emp.is_deleted = 0
                      --INNER JOIN      Capspay.Em_Employee cl_emp ON cl_emp.employee_id = proj_emp.employee_id
                      --                                              AND cl_emp.is_deleted = 0
                      INNER JOIN      Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = emp.eor_employee_id
                                                                     AND cl.eor_id = emp.eor_id
                                                                     AND emp.is_deleted = 0
                      INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                                           AND emp_type.is_deleted = 0
                      INNER JOIN      Capspay.Pa_Batch_Deduction pb_ded ON pb_ded.batch_id = pb.batch_id
                                                                           AND pb_ded.is_deleted = 0
                      INNER JOIN      Capspay.Pr_Deduction_Type ded_type ON pb_ded.deduction_type_id = ded_type.deduction_type_id
                                                                            AND ded_type.is_deleted = 0
                      INNER JOIN      Capspay.Pr_Deduction_Class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
                                                                              AND ded_class.is_deleted = 0
                      LEFT OUTER JOIN Capspay.Pr_Deduction_Limit ded_limit ON ded_class.symmetry_tax_id = ded_limit.symmetry_tax_id
                                                                              AND ded_limit.[year] = YEAR(@P_Pay_Date)
                                                                              AND ded_limit.is_deleted = 0
                      LEFT OUTER JOIN Capspay.Tc_Timecard_Deduction tc_ded ON pb_ded.batch_deduction_id = tc_ded.batch_deduction_id
                                                                              AND tch.timecard_header_id = tc_ded.timecard_header_id
                                                                              AND tc_ded.update_count != 0
                                                                              AND tc_ded.is_deleted = 0
                      WHERE           pb.batch_id = @P_Batch_Id
                                      AND tch.timecard_header_id = @P_Timecard_Header_Id
                                      AND tch.is_deleted = 0
                                      AND ISNULL(tcha.is_negative_adjustment, 0) = 0
                                      AND tc_ded.batch_deduction_id IS NULL
                      GROUP           BY
                        emp.eor_employee_id,
                        tch.timecard_header_id,
                        pb.batch_id,
                        pb_ded.batch_deduction_id

                      IF OBJECT_ID('tempdb..#zz_final_onetime_deductions') IS NOT NULL
                        DROP TABLE #zz_final_onetime_deductions

                      SELECT          '1-TIME' AS deductionType,
                                      emp.eor_employee_id AS eorEmployeeId,
                                      tch.timecard_header_id AS timecardHeaderId,
                                      0 AS contractUnionId,
                                      tc_ded.eor_employee_deduction_id AS eorEmployeeDeductionId,
                                      tc_ded.union_contract_deduction_id AS contractUnionDeductionId,
                                      tc_ded.batch_deduction_id AS batchDeductionId,
                                      tc_ded.timecard_deduction_id AS timecardDeductionId,
                                      1 AS isOneTimeDeduction,
                                      pb.batch_id AS batchId,
                                      '' AS unionId,
                                      SUM(CASE
                                            WHEN tch.timecard_type_id = 5
                                                 AND tcg.work_start_date != tcg.work_end_date THEN
                                              1
                                            ELSE
                                              0
                                          END) AS isDateRangeUsed
                      INTO            #zz_final_onetime_deductions
                      FROM            Capspay.Tc_Timecard_Header tch
                      INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                             AND pb.batch_id = @P_Batch_Id
                                                             AND pb.is_deleted = 0
                      INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                                 AND proj.is_deleted = 0
                      INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                              AND cl.is_deleted = 0
                      INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                                     AND tcd.is_deleted = 0
                      INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                                       AND tcd.timecard_day_id = tcg.timecard_day_id
                                                                       AND tcg.is_deleted = 0
                      --INNER JOIN      Capspay.Em_Project_Employee proj_emp ON isnull(tcg.project_employee_id, tch.project_employee_id) = proj_emp.project_employee_id
                      --                                                        AND proj_emp.is_deleted = 0
                      --INNER JOIN      Capspay.Em_Employee cl_emp ON cl_emp.employee_id = proj_emp.employee_id
                      --                                              AND cl_emp.is_deleted = 0
                      INNER JOIN      Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = emp.eor_employee_id
                                                                     AND cl.eor_id = emp.eor_id
                                                                     AND emp.is_deleted = 0
                      INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                                           AND emp_type.is_deleted = 0
                      INNER JOIN      Capspay.Tc_Timecard_Deduction tc_ded ON tch.timecard_header_id = tc_ded.timecard_header_id
                                                                              AND tc_ded.is_deleted = 0
                      INNER JOIN      Capspay.Pr_Deduction_Type ded_type ON tc_ded.deduction_type_id = ded_type.deduction_type_id
                                                                            AND ded_type.is_deleted = 0
                      INNER JOIN      Capspay.Pr_Deduction_Class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
                                                                              AND ded_class.is_deleted = 0
                      LEFT OUTER JOIN Capspay.Pr_Deduction_Limit ded_limit ON ded_class.symmetry_tax_id = ded_limit.symmetry_tax_id
                                                                              AND ded_limit.[year] = YEAR(@P_Pay_Date)
                                                                              AND ded_limit.is_deleted = 0
                      LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Deduction emp_ded ON tc_ded.eor_employee_deduction_id = emp_ded.eor_employee_deduction_id
                                                                                   AND emp_ded.is_deleted = 0
                      LEFT OUTER JOIN Capspay.Hg_Union_Contract_Deduction un_ded ON tc_ded.union_contract_deduction_id = un_ded.union_contract_deduction_id
                                                                                    AND un_ded.is_deleted = 0
                      LEFT OUTER JOIN Capspay.Pa_Batch_Deduction pb_ded ON pb_ded.batch_deduction_id = tc_ded.batch_deduction_id
                                                                           AND pb_ded.is_deleted = 0
                      LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                      WHERE           pb.batch_id = @P_Batch_Id
                                      AND tch.timecard_header_id = @P_Timecard_Header_Id
                                      AND tch.is_deleted = 0
                                      AND ISNULL(tcha.is_negative_adjustment, 0) = 0
                                      AND ((tc_ded.is_one_time_deduction = 1
                                            AND emp_ded.eor_employee_deduction_id IS NULL
                                            AND un_ded.union_contract_deduction_id IS NULL
                                            AND tc_ded.batch_deduction_id IS NULL)
                                            OR ((tc_ded.update_count > 0)
                                                AND ((emp_ded.eor_employee_deduction_id IS NOT NULL
                                                      AND emp_ded.is_deleted = 0
                                                      AND emp_ded.is_active = 1)
                                                      OR (un_ded.union_contract_deduction_id IS NOT NULL
                                                          AND un_ded.is_deleted = 0
                                                          AND un_ded.is_active = 1)
                                                      OR (tc_ded.batch_deduction_id IS NOT NULL
                                                          AND pb_ded.is_deleted = 0))))
                      GROUP           BY
                        emp.eor_employee_id,
                        pb.batch_id,
                        tch.timecard_header_id,
                        tc_ded.eor_employee_deduction_id,
                        tc_ded.union_contract_deduction_id,
                        tc_ded.batch_deduction_id,
                        tc_ded.timecard_deduction_id

                      SELECT          t1.deductiontype AS deductionType,
                                      t1.eoremployeeid AS eorEmployeeId,
                                      emp_m.ssn AS ssn,
                                      emp_type.employee_type_id AS employeeTypeId,
                                      t1.timecardheaderid AS timecardHeaderId,
                                      t1.contractunionid AS contractUnionId,
                                      t1.eoremployeedeductionid AS eorEmployeeDeductionId,
                                      t1.contractuniondeductionid AS contractUnionDeductionId,
                                      t1.batchdeductionid AS batchDeductionId,
                                      t1.timecarddeductionid AS timecardDeductionId,
                                      t1.isonetimededuction AS isOneTimeDeduction,
                                      CASE
                                        WHEN COALESCE(ded_class.symmetry_tax_id, 0) > 0 THEN
                                          1
                                        ELSE
                                          0
                                      END AS isPreTax,
                                      COALESCE(ded_class.symmetry_tax_id, 0) AS symmetryTaxId,
                                      emp_ded.priority AS priority,
                                      emp_ded.pr_vendor_id AS vendorId,
                                      emp.pay_frequency AS payFrequency,
                                      emp_type.employee_type AS employeeType,
                                      emp_type.is_symmetry_nra AS isSymmetryNRA,
                                      t1.batchid AS batchId,
                                      tch.start_of_week AS startOfWeek,
                                      CASE
                                        WHEN emp.pay_frequency = 'W' THEN
                                          work_period_w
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
                                        WHEN emp.pay_frequency = 'W' THEN
                                          work_period_w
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
                                             AND emp_ded.cap_ytd_amt <= COALESCE(ded_limit.ytd_limit, 999999) THEN
                                          emp_ded.cap_ytd_amt
                                        WHEN ded_type.cap_ytd_amt IS NOT NULL
                                             AND ded_type.cap_ytd_amt > 0
                                             AND ded_type.cap_ytd_amt <= COALESCE(ded_limit.ytd_limit, 999999) THEN
                                          ded_type.cap_ytd_amt
                                        ELSE
                                          COALESCE(ded_limit.ytd_limit, 0)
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
                                      emp_ded.is_active AS isActive,
                                      COALESCE(emp_ded.inactive_reason, '') AS inActiveReason,
                                      CASE
                                        WHEN DATEDIFF(DAY, @P_Pay_Date, CONVERT(DATE, COALESCE(emp_m.birth_date, GETDATE()))) >= COALESCE(ded_limit.min_age_for_top_up, 999)
                                             AND emp_ded.cap_ytd_catchup_amt IS NOT NULL
                                             AND emp_ded.cap_ytd_catchup_amt > 0
                                             AND emp_ded.cap_ytd_catchup_amt <= COALESCE(ded_limit.top_up_limit, 999999) THEN
                                          emp_ded.cap_ytd_catchup_amt
                                        WHEN DATEDIFF(DAY, @P_Pay_Date, CONVERT(DATE, COALESCE(emp_m.birth_date, GETDATE()))) >= COALESCE(ded_limit.min_age_for_top_up, 999) THEN
                                          COALESCE(ded_limit.top_up_limit, 0)
                                        ELSE
                                          0
                                      END AS topUpLimit,
                                      COALESCE(emp_ded.net_check_min, 0) AS netCheckMinimum,
                                      COALESCE(emp_ded.pay_cycle, emp.pay_frequency) AS payCycle,
                                      t1.unionid AS unionId,
                                      t1.unionlocalid AS unionLocalId,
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
                                      0 AS isExcludeVacation,
                                      0 AS isExcludeHoliday,
                                      t1.isdaterangeused AS isDateRangeUsed,
                                      NULL AS note,
                                      NULL AS workStartDate,
                                      NULL AS effectiveDate
                      FROM            #tmp_final_eor_deductions t1
                      INNER JOIN      Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = t1.eoremployeeid
                                                                     AND emp.is_deleted = 0
                      INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                              AND emp_m.is_deleted = 0
                      INNER JOIN      Capspay.Eo_Eor_Employee_Deduction emp_ded ON emp_ded.eor_employee_deduction_id = t1.eoremployeedeductionid
                                                                                   AND emp_ded.is_deleted = 0
                      INNER JOIN      Capspay.Pr_Deduction_Type ded_type ON emp_ded.deduction_type_id = ded_type.deduction_type_id
                                                                            AND ded_type.is_deleted = 0
                      INNER JOIN      Capspay.Pr_Deduction_Class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
                                                                              AND ded_class.is_deleted = 0
                      LEFT OUTER JOIN Capspay.Pr_Deduction_Limit ded_limit ON ded_class.symmetry_tax_id = ded_limit.symmetry_tax_id
                                                                              AND ded_limit.[year] = YEAR(@P_Pay_Date)
                                                                              AND ded_limit.is_deleted = 0
                      INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp_type.employee_type_id = emp.employee_type_id
                                                                           AND emp_type.is_deleted = 0
                      INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = t1.timecardheaderid
                                                                        AND tch.is_deleted = 0
                      INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                             AND pb.is_deleted = 0
                      UNION ALL
                      SELECT          t1.deductiontype,
                                      t1.eoremployeeid,
                                      emp_m.ssn,
                                      emp_type.employee_type_id AS employeeTypeId,
                                      t1.timecardheaderid,
                                      t1.contractunionid,
                                      t1.eoremployeedeductionid,
                                      t1.contractuniondeductionid,
                                      t1.batchdeductionid,
                                      t1.timecarddeductionid,
                                      t1.isonetimededuction,
                                      CASE
                                        WHEN COALESCE(ded_class.symmetry_tax_id, 0) > 0 THEN
                                          1
                                        ELSE
                                          0
                                      END AS isPreTax,
                                      COALESCE(ded_class.symmetry_tax_id, 0) AS symmetryTaxId,
                                      emp_ded.priority,
                                      emp_ded.pr_vendor_id AS vendorId,
                                      emp.pay_frequency AS payFrequency,
                                      emp_type.employee_type AS employeeType,
                                      emp_type.is_symmetry_nra AS isSymmetryNRA,
                                      t1.batchid,
                                      tch.start_of_week AS startOfWeek,
                                      CASE
                                        WHEN emp.pay_frequency = 'W' THEN
                                          work_period_w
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
                                        WHEN emp.pay_frequency = 'W' THEN
                                          work_period_w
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
                                      COALESCE(ded_type.description, '') AS description,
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
                                      END AS capLifetimeAmt,
                                      CASE
                                        WHEN emp_ded.cap_ytd_amt IS NOT NULL
                                             AND emp_ded.cap_ytd_amt > 0
                                             AND emp_ded.cap_ytd_amt <= CASE
                                                                          WHEN ded_type.cap_ytd_amt > 0 THEN
                                                                            ded_type.cap_ytd_amt
                                                                          ELSE
                                                                            999999
                                                                        END
                                             AND emp_ded.cap_ytd_amt <= COALESCE(ded_limit.ytd_limit, 999999) THEN
                                          emp_ded.cap_ytd_amt
                                        WHEN ded_type.cap_ytd_amt IS NOT NULL
                                             AND ded_type.cap_ytd_amt > 0
                                             AND ded_type.cap_ytd_amt <= COALESCE(ded_limit.ytd_limit, 999999) THEN
                                          ded_type.cap_ytd_amt
                                        ELSE
                                          COALESCE(ded_limit.ytd_limit, 0)
                                      END AS capYtdAmt,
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
                                      END AS capWorkPeriodAmt,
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
                                      END AS capMonthAmt,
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
                                      END AS capCheckAmt,
                                      COALESCE(emp_ded.is_zero_net, 0) AS isZeroNet,
                                      0 AS isNotTaken,
                                      COALESCE(emp_ded.emp_match_pct, 0) AS employeeMatchPercent,
                                      COALESCE(emp_ded.emp_match_amt, 0) AS employeeMatchAmount,
                                      emp_ded.is_active AS isActive,
                                      COALESCE(emp_ded.inactive_reason, '') AS inactiveReason,
                                      CASE
                                        WHEN DATEDIFF(DAY, @P_Pay_Date, CONVERT(DATE, COALESCE(emp_m.birth_date, GETDATE()))) >= COALESCE(ded_limit.min_age_for_top_up, 999)
                                             AND emp_ded.cap_ytd_catchup_amt IS NOT NULL
                                             AND emp_ded.cap_ytd_catchup_amt > 0
                                             AND emp_ded.cap_ytd_catchup_amt <= COALESCE(ded_limit.top_up_limit, 999999) THEN
                                          emp_ded.cap_ytd_catchup_amt
                                        WHEN DATEDIFF(DAY, @P_Pay_Date, CONVERT(DATE, COALESCE(emp_m.birth_date, GETDATE()))) >= COALESCE(ded_limit.min_age_for_top_up, 999) THEN
                                          COALESCE(ded_limit.top_up_limit, 0)
                                        ELSE
                                          0
                                      END AS topUpLimit,
                                      COALESCE(emp_ded.net_check_min, 0) AS netCheckMin,
                                      COALESCE(emp_ded.pay_cycle, emp.pay_frequency) AS payCycle,
                                      t1.unionid AS unionId,
                                      t1.unionlocalid AS unionLocalId,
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
                                      COALESCE(emp_ded.is_exclude_vac, 0) AS isExcludeVacation,
                                      COALESCE(emp_ded.is_exclude_hol, 0) AS isExcludeHoliday,
                                      t1.isdaterangeused,
                                      NULL AS note,
                                      t1.work_start_date AS workStartDate,
                                      (t1.effectivedate) AS effectiveDate
                      FROM            #tmp_final_union_deductions t1
                      INNER JOIN      Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = t1.eoremployeeid
                                                                     AND emp.is_deleted = 0
                      INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                              AND emp_m.is_deleted = 0
                      INNER JOIN      Capspay.Hg_Union_Contract_Deduction emp_ded ON emp_ded.union_contract_deduction_id = t1.contractuniondeductionid
                                                                                     AND emp_ded.is_deleted = 0
                      INNER JOIN      Capspay.Pr_Deduction_Type ded_type ON emp_ded.deduction_type_id = ded_type.deduction_type_id
                                                                            AND ded_type.is_deleted = 0
                      INNER JOIN      Capspay.Pr_Deduction_Class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
                                                                              AND ded_class.is_deleted = 0
                      LEFT OUTER JOIN Capspay.Pr_Deduction_Limit ded_limit ON ded_class.symmetry_tax_id = ded_limit.symmetry_tax_id
                                                                              AND ded_limit.[year] = YEAR(@P_Pay_Date)
                                                                              AND ded_limit.is_deleted = 0
                      INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp_type.employee_type_id = emp.employee_type_id
                                                                           AND emp_type.is_deleted = 0
                      INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = t1.timecardheaderid
                                                                        AND tch.is_deleted = 0
                      INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                             AND pb.is_deleted = 0
                      UNION ALL
                      SELECT          t1.deductiontype,
                                      t1.eoremployeeid,
                                      emp_m.ssn,
                                      emp_type.employee_type_id AS employeeTypeId,
                                      t1.timecardheaderid,
                                      t1.contractunionid,
                                      t1.eoremployeedeductionid,
                                      t1.contractuniondeductionid,
                                      t1.batchdeductionid,
                                      t1.timecarddeductionid,
                                      t1.isonetimededuction,
                                      CASE
                                        WHEN COALESCE(ded_class.symmetry_tax_id, 0) > 0 THEN
                                          1
                                        ELSE
                                          0
                                      END AS isPreTax,
                                      COALESCE(ded_class.symmetry_tax_id, 0) AS symmetryTaxId,
                                      100 AS priority,
                                      emp_ded.pr_vendor_id AS vendorId,
                                      emp.pay_frequency AS payFrequency,
                                      emp_type.employee_type AS employeeType,
                                      emp_type.is_symmetry_nra AS isSymmetryNRA,
                                      t1.batchid,
                                      tch.start_of_week AS startOfWeek,
                                      CASE
                                        WHEN emp.pay_frequency = 'W' THEN
                                          work_period_w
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
                                        WHEN emp.pay_frequency = 'W' THEN
                                          work_period_w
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
                                      COALESCE(ded_type.deduction_type_id, -2) AS idDeductionType,
                                      COALESCE(ded_type.description, '') AS description,
                                      COALESCE(emp_ded.calc_by, '') AS calcBy,
                                      ISNULL(ded_type.calc_on, '') AS calcOn,
                                      0.00 AS calculateOn,
                                      COALESCE(emp_ded.calc_rate, 0) AS calcRate,
                                      COALESCE(ded_type.cap_lifetime_amt, 0) AS capLifetimeAmt,
                                      CASE
                                        WHEN ded_type.cap_ytd_amt IS NOT NULL
                                             AND ded_type.cap_ytd_amt > 0
                                             AND ded_type.cap_ytd_amt <= COALESCE(ded_limit.ytd_limit, 999999) THEN
                                          ded_type.cap_ytd_amt
                                        ELSE
                                          COALESCE(ded_limit.ytd_limit, 0)
                                      END AS capYtdAmt,
                                      COALESCE(ded_type.cap_work_period_amt, 0) AS capWorkPeriodAmt,
                                      COALESCE(ded_type.cap_month_amt, 0) AS capMonthAmt,
                                      COALESCE(ded_type.cap_check_amt, 0) AS capCheckAmt,
                                      0 AS isZeroNet,
                                      0 AS isNotTaken,
                                      0 AS employeeMatchPercent,
                                      0 AS employeeMatchAmount,
                                      1 AS isActive,
                                      '' AS inactiveReason,
                                      CASE
                                        WHEN DATEDIFF(DAY, @P_Pay_Date, CONVERT(DATE, COALESCE(emp_m.birth_date, GETDATE()))) >= COALESCE(ded_limit.min_age_for_top_up, 999) THEN
                                          COALESCE(ded_limit.top_up_limit, 0)
                                        ELSE
                                          0
                                      END AS topUpLimit,
                                      0 AS netCheckMin,
                                      '' AS payCycle,
                                      '' AS unionId,
                                      NULL AS unionLocalId,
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
                                      0 AS isExcludeVacation,
                                      0 AS isExcludeHoliday,
                                      t1.isdaterangeused,
                                      NULL AS note,
                                      NULL AS workStartDate,
                                      NULL AS effectiveDate
                      FROM            #zz_final_batch_deductions t1
                      INNER JOIN      Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = t1.eoremployeeid
                                                                     AND emp.is_deleted = 0
                      INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                              AND emp_m.is_deleted = 0
                      INNER JOIN      Capspay.Pa_Batch_Deduction emp_ded ON emp_ded.batch_deduction_id = t1.batchdeductionid
                                                                            AND emp_ded.is_deleted = 0
                      INNER JOIN      Capspay.Pr_Deduction_Type ded_type ON emp_ded.deduction_type_id = ded_type.deduction_type_id
                                                                            AND ded_type.is_deleted = 0
                      INNER JOIN      Capspay.Pr_Deduction_Class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
                                                                              AND ded_class.is_deleted = 0
                      LEFT OUTER JOIN Capspay.Pr_Deduction_Limit ded_limit ON ded_class.symmetry_tax_id = ded_limit.symmetry_tax_id
                                                                              AND ded_limit.[year] = YEAR(@P_Pay_Date)
                                                                              AND ded_limit.is_deleted = 0
                      INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp_type.employee_type_id = emp.employee_type_id
                                                                           AND emp_type.is_deleted = 0
                      INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = t1.timecardheaderid
                                                                        AND tch.is_deleted = 0
                      INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                             AND pb.is_deleted = 0
                      UNION ALL
                      SELECT          t1.deductiontype,
                                      t1.eoremployeeid,
                                      emp_m.ssn,
                                      emp_type.employee_type_id AS employeeTypeId,
                                      t1.timecardheaderid,
                                      t1.contractunionid,
                                      t1.eoremployeedeductionid,
                                      t1.contractuniondeductionid,
                                      t1.batchdeductionid,
                                      t1.timecarddeductionid,
                                      t1.isonetimededuction,
                                      CASE
                                        WHEN COALESCE(ded_class.symmetry_tax_id, 0) > 0 THEN
                                          1
                                        ELSE
                                          0
                                      END AS isPreTax,
                                      COALESCE(ded_class.symmetry_tax_id, 0) AS symmetryTaxId,
                                      CASE
                                        WHEN emp_ded.is_zero_net = 0 THEN
                                          1
                                        ELSE
                                          99
                                      END AS priority,
                                      emp_ded.pr_vendor_id AS vendorId,
                                      emp.pay_frequency AS payFrequency,
                                      emp_type.employee_type AS employeeType,
                                      emp_type.is_symmetry_nra AS isSymmetryNRA,
                                      t1.batchid,
                                      tch.start_of_week AS startOfWeek,
                                      CASE
                                        WHEN emp.pay_frequency = 'W' THEN
                                          work_period_w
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
                                        WHEN emp.pay_frequency = 'W' THEN
                                          work_period_w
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
                                      COALESCE(ded_type.description, '') AS description,
                                      COALESCE(ded_type.calc_by, '') AS calcBy,
                                      COALESCE(ded_type.calc_on, '') AS calcOn,
                                      0.00 AS calculateOn,
                                      COALESCE(emp_ded.calc_rate, 0) AS calcRate,
                                      COALESCE(ded_type.cap_lifetime_amt, 0) AS capLifetimeAmt,
                                      COALESCE(ded_limit.ytd_limit, 0) AS capYtdAmt,
                                      COALESCE(ded_type.cap_work_period_amt, 0) AS capWorkPeriodAmt,
                                      COALESCE(ded_type.cap_month_amt, 0) AS capMonthAmt,
                                      COALESCE(ded_type.cap_check_amt, 0) AS capCheckAmt,
                                      COALESCE(emp_ded.is_zero_net, 0) AS isZeroNet,
                                      emp_ded.is_not_taken AS isNotTaken,
                                      0 AS employeeMatchPercent,
                                      0 AS employeeMatchAmount,
                                      1 AS isActive,
                                      '' AS inactiveReason,
                                      CASE
                                        WHEN DATEDIFF(DAY, @P_Pay_Date, CONVERT(DATE, COALESCE(emp_m.birth_date, GETDATE()))) >= COALESCE(ded_limit.min_age_for_top_up, 999) THEN
                                          COALESCE(ded_limit.top_up_limit, 0)
                                        ELSE
                                          0
                                      END AS topUpLimit,
                                      0 AS netCheckMin,
                                      '' AS payCycle,
                                      t1.unionid AS unionId,
                                      NULL AS unionLocalId,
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
                                      0 AS isExcludeVacation,
                                      0 AS isExcludeHoliday,
                                      t1.isdaterangeused,
                                      emp_ded.note AS note,
                                      NULL AS workStartDate,
                                      NULL AS effectiveDate
                      FROM            #zz_final_onetime_deductions t1
                      INNER JOIN      Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = t1.eoremployeeid
                                                                     AND emp.is_deleted = 0
                      INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                              AND emp_m.is_deleted = 0
                      INNER JOIN      Capspay.Tc_Timecard_Deduction emp_ded ON emp_ded.timecard_deduction_id = t1.timecarddeductionid
                                                                               AND emp_ded.is_deleted = 0
                      INNER JOIN      Capspay.Pr_Deduction_Type ded_type ON emp_ded.deduction_type_id = ded_type.deduction_type_id
                                                                            AND ded_type.is_deleted = 0
                      INNER JOIN      Capspay.Pr_Deduction_Class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
                                                                              AND ded_class.is_deleted = 0
                      LEFT OUTER JOIN Capspay.Pr_Deduction_Limit ded_limit ON ded_class.symmetry_tax_id = ded_limit.symmetry_tax_id
                                                                              AND ded_limit.[year] = YEAR(@P_Pay_Date)
                                                                              AND ded_limit.is_deleted = 0
                      INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp_type.employee_type_id = emp.employee_type_id
                                                                           AND emp_type.is_deleted = 0
                      INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = t1.timecardheaderid
                                                                        AND tch.is_deleted = 0
                      INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                             AND pb.is_deleted = 0
                      ORDER           BY
                        eoremployeeid,
                        -- isPreTax DESC,
                        [priority],
                        pay_frequency,
                        employee_type,
                        batchid,
                        tch.start_of_week,
                        timecardheaderid
                  END
                ELSE
                  BEGIN
                      IF OBJECT_ID('tempdb..#tmp_pa_eoremp_deds') IS NOT NULL
                        DROP TABLE #tmp_pa_eoremp_deds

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
                      INTO            #tmp_pa_eoremp_deds
                      FROM            Capspay.Tc_Timecard_Header tch
                      INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                             AND tch.batch_id = @P_Batch_Id
                                                             AND pb.is_deleted = 0
                      INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                                 AND proj.is_deleted = 0
                      INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                              AND cl.is_deleted = 0
                      INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                                     AND tcd.is_deleted = 0
                      INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                                       AND tcd.timecard_day_id = tcg.timecard_day_id
                                                                       AND tcg.is_deleted = 0
                      INNER JOIN      Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                                     AND cl.eor_id = emp.eor_id
                                                                     AND emp.is_deleted = 0
                      INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                                           AND emp_type.is_deleted = 0
                      INNER JOIN      Capspay.Eo_Eor_Employee_Deduction emp_ded ON emp.eor_employee_id = emp_ded.eor_employee_id
                                                                                   AND (COALESCE(emp_ded.union_local_id, '') = ''
                                                                                         OR emp_ded.union_local_id = ISNULL(tcg.union_local_id, tch.union_local_id))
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
                      LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                                    AND tcha.is_deleted = 0
                      WHERE           pb.batch_id = @P_Batch_Id
                                      AND tch.timecard_header_id = @P_Timecard_Header_Id
                                      AND ded_class.description = 'Union Dues'
                                      AND tch.is_deleted = 0
                                      AND ISNULL(tcha.is_negative_adjustment, 0) = 0
                                      AND ((COALESCE(emp_ded.pay_cycle, emp.pay_frequency) = 'AP')
                                            OR tch.timecard_header_id IS NOT NULL)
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
                             JOIN CapsPay.Cl_Client cl ON cl.client_id = c.client_id
                                                          AND cl.is_deleted = 0
                             JOIN #tmp_pa_eoremp_deds p ON p.deduction_type_id = c.deduction_type_id
                                                           AND p.eor_employee_id = c.eor_employee_id
                                                           AND p.client_id = cl.client_parent_id
                      WHERE  C.is_restrict_to_client_parent = 0
                             AND p.is_restrict_to_client_parent = 1

                      /*remove duplicate deduction of child client*/
                      DELETE FROM #tmp_pa_eoremp_deds
                      WHERE  dup_child_ded = 1

                      IF OBJECT_ID('tempdb..#zz_pa_Union_Deds') IS NOT NULL
                        DROP TABLE #zz_pa_Union_Deds

                      SELECT          emp.eor_employee_id,
                                      tch.timecard_header_id,
                                      un_cont.union_contract_id,
                                      un_ded.deduction_type_id,
                                      NULL AS work_start_date,
                                      MAX(COALESCE(un_ded.effective_date, '2001-01-01')) AS effective_date
                      INTO            #zz_pa_union_deds
                      FROM            Capspay.Tc_Timecard_Header tch
                      INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                             AND tch.batch_id = @P_Batch_Id
                                                             AND pb.is_deleted = 0
                      INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                                 AND proj.is_deleted = 0
                      INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                              AND cl.is_deleted = 0
                      INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                                     AND tcd.is_deleted = 0
                      INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                                       AND tcd.timecard_day_id = tcg.timecard_day_id
                                                                       AND tcg.is_deleted = 0
                      INNER JOIN      Capspay.Em_Project_Employee proj_emp ON proj_emp.project_employee_id = ISNULL(tcg.project_employee_id, tch.project_employee_id)
                                                                              AND proj_emp.is_deleted = 0
                      INNER JOIN      Capspay.Em_Employee cl_emp ON cl_emp.employee_id = proj_emp.employee_id
                                                                    AND proj_emp.is_deleted = 0
                      INNER JOIN      Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = emp.eor_employee_id
                                                                     AND cl.eor_id = emp.eor_id
                                                                     AND emp.is_deleted = 0
                      INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                                           AND emp_type.is_deleted = 0
                      INNER JOIN      Capspay.Hg_Union_Contract_Deduction un_ded ON proj_emp.union_contract_id = un_ded.union_contract_id
                                                                                    AND COALESCE(un_ded.effective_date, '2001-01-01') <= tcg.work_start_date
                                                                                    AND (COALESCE(un_ded.pay_cycle, '') = ''
                                                                                          OR COALESCE(un_ded.pay_cycle, '') = 'AP'
                                                                                          OR COALESCE(un_ded.pay_cycle, '') = 'C'
                                                                                          OR COALESCE(un_ded.pay_cycle, '') = 'PC'
                                                                                          OR COALESCE(un_ded.pay_cycle, '') = emp.pay_frequency)
                                                                                    AND un_ded.is_deleted = 0
                      JOIN            CapsPay.Pr_Deduction_Type ded_type ON ded_type.deduction_type_id = un_ded.deduction_type_id
                                                                            AND ded_type.is_deleted = 0
                      JOIN            CapsPay.Pr_Deduction_Class ded_class ON ded_class.deduction_class_id = ded_type.deduction_class_id
                                                                              AND ded_class.is_deleted = 0
                      INNER JOIN      Capspay.Hg_Union_Contract un_cont ON un_ded.union_contract_id = un_cont.union_contract_id
                                                                           AND ISNULL(tcg.contract_id, tch.contract_id) = un_cont.contract_id
                                                                           AND un_cont.is_deleted = 0
                      INNER JOIN      Capspay.Ax_Union_Local un ON un_cont.union_local_id = un.union_local_id
                                                                   AND un.is_deleted = 0
                      LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                                    AND tcha.is_deleted = 0
                      WHERE           pb.batch_id = @P_Batch_Id
                                      AND tch.timecard_header_id = @P_Timecard_Header_Id
                                      AND tch.is_deleted = 0
                                      AND ISNULL(tcha.is_negative_adjustment, 0) = 0
                                      AND ded_class.description = 'Union Dues'
                      GROUP           BY
                        emp.eor_employee_id,
                        tch.timecard_header_id,
                        un_cont.union_contract_id,
                        un_ded.deduction_type_id,
                        tcg.work_start_date
                      HAVING
                        MAX(COALESCE(un_ded.effective_date, '2001-01-01')) <= MIN(tcg.work_start_date)
                      ORDER           BY
                        emp.eor_employee_id,
                        tch.timecard_header_id,
                        un_cont.union_contract_id,
                        un_ded.deduction_type_id

                      IF OBJECT_ID('tempdb..#tmp_pa_final_eor_deductions') IS NOT NULL
                        DROP TABLE #tmp_pa_final_eor_deductions

                      SELECT          'EOR' AS deductionType,
                                      cl_emp.eor_employee_id AS eorEmployeeId,
                                      tch.timecard_header_id AS timecardHeaderId,
                                      emp_ded.union_contract_id AS contractUnionId,
                                      emp_ded.eor_employee_deduction_id AS eorEmployeeDeductionId,
                                      NULL AS contractUnionDeductionId,
                                      NULL AS batchDeductionId,
                                      NULL AS timecardDeductionId,
                                      0 AS isOneTimeDeduction,
                                      pb.batch_id AS batchId,
                                      '' AS unionId,
                                      emp_ded.union_local_id AS unionLocalId,
                                      SUM(CASE
                                            WHEN tch.timecard_type_id = 5
                                                 AND tcg.work_start_date != tcg.work_end_date THEN
                                              1
                                            ELSE
                                              0
                                          END) AS isDateRangeUsed
                      INTO            #tmp_pa_final_eor_deductions
                      FROM            Capspay.Tc_Timecard_Header tch
                      INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                             AND pb.batch_id = @P_Batch_Id
                                                             AND pb.is_deleted = 0
                      INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                                 AND proj.is_deleted = 0
                      INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                              AND cl.is_deleted = 0
                      INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                                     AND tcd.is_deleted = 0
                      INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                                       AND tcd.timecard_day_id = tcg.timecard_day_id
                                                                       AND tcg.is_deleted = 0
                      INNER JOIN      Capspay.Em_Project_Employee proj_emp ON ISNULL(tcg.project_employee_id, tch.project_employee_id) = proj_emp.project_employee_id
                                                                              AND proj_emp.is_deleted = 0
                      INNER JOIN      Capspay.Em_Employee cl_emp ON cl_emp.employee_id = proj_emp.employee_id
                                                                    AND proj_emp.is_deleted = 0
                      INNER JOIN      Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                                     AND cl.eor_id = emp.eor_id
                                                                     AND emp.is_deleted = 0
                      INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                                           AND emp_type.is_deleted = 0
                      INNER JOIN      Capspay.Eo_Eor_Employee_Deduction emp_ded ON emp.eor_employee_id = emp_ded.eor_employee_id
                                                                                   AND (COALESCE(emp_ded.union_local_id, '') = ''
                                                                                         OR emp_ded.union_local_id = ISNULL(tcg.union_local_id, tch.union_local_id))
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
                      INNER JOIN      #tmp_pa_eoremp_deds temp_ded ON temp_ded.eor_employee_deduction_id = emp_ded.eor_employee_deduction_id
                      LEFT OUTER JOIN Capspay.Pr_Invoice_Group ig ON emp_ded.invoice_group_id = ig.invoice_group_id
                                                                     AND ig.is_deleted = 0
                      INNER JOIN      Capspay.Pr_Deduction_Type ded_type ON emp_ded.deduction_type_id = ded_type.deduction_type_id
                                                                            AND (ded_type.deduction_type != 'RECB'
                                                                                  OR COALESCE(ig.is_finalized, 0) = 1)
                                                                            AND ded_type.is_deleted = 0
                      INNER JOIN      Capspay.Pr_Deduction_Class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
                                                                              AND ded_class.is_deleted = 0
                      LEFT OUTER JOIN Capspay.Pr_Deduction_Limit ded_limit ON ded_class.symmetry_tax_id = ded_limit.symmetry_tax_id
                                                                              AND ded_limit.[year] = YEAR(@P_Pay_Date)
                                                                              AND ded_limit.is_deleted = 0
                      LEFT OUTER JOIN Capspay.Tc_Timecard_Deduction tc_ded ON emp_ded.eor_employee_deduction_id = tc_ded.eor_employee_deduction_id
                                                                              AND tch.timecard_header_id = tc_ded.timecard_header_id
                                                                              AND tc_ded.update_count != 0
                                                                              AND tc_ded.is_deleted = 0
                      LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                                    AND tcha.is_deleted = 0
                      WHERE           pb.batch_id = @P_Batch_Id
                                      AND tch.timecard_header_id = @P_Timecard_Header_Id
                                      AND emp_ded.is_active = 1
                                      AND tch.is_deleted = 0
                                      AND ISNULL(tcha.is_negative_adjustment, 0) = 0
                                      AND tc_ded.eor_employee_deduction_id IS NULL
                                      AND ded_class.description = 'Union Dues'
                                      AND ((COALESCE(emp_ded.pay_cycle, emp.pay_frequency) = 'AP')
                                            OR tch.timecard_header_id IS NOT NULL)
                      GROUP           BY
                        cl_emp.eor_employee_id,
                        pb.batch_id,
                        tch.timecard_header_id,
                        emp_ded.eor_employee_deduction_id,
                        emp_ded.union_local_id,
                        emp_ded.union_contract_id

                      IF OBJECT_ID('tempdb..#tmp_pa_final_union_deductions') IS NOT NULL
                        DROP TABLE #tmp_pa_final_union_deductions

                      SELECT          'UNION' AS deductionType,
                                      emp.eor_employee_id AS eorEmployeeId,
                                      tch.timecard_header_id AS timecardHeaderId,
                                      #zz_Pa_Union_Deds.union_contract_id AS contractUnionId,
                                      NULL AS eorEmployeeDeductionId,
                                      un_ded.union_contract_deduction_id AS contractUnionDeductionId,
                                      NULL AS batchDeductionId,
                                      NULL AS timecardDeductionId,
                                      0 AS isOneTimeDeduction,
                                      pb.batch_id AS batchId,
                                      un.union_id AS unionId,
                                      un.union_local_id AS unionLocalId,
                                      SUM(CASE
                                            WHEN tch.timecard_type_id = 5
                                                 AND tcg.work_start_date != tcg.work_end_date THEN
                                              1
                                            ELSE
                                              0
                                          END) AS isDateRangeUsed,
                                      #zz_Pa_Union_Deds.work_start_date,
                                      MAX(#zz_Pa_Union_Deds.effective_date) AS effectiveDate
                      INTO            #tmp_pa_final_union_deductions
                      FROM            Capspay.Tc_Timecard_Header tch
                      INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                             AND pb.batch_id = @P_Batch_Id
                                                             AND pb.is_deleted = 0
                      INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                                 AND proj.is_deleted = 0
                      INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                              AND cl.is_deleted = 0
                      INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                                     AND tcd.is_deleted = 0
                      INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                                       AND tcd.timecard_day_id = tcg.timecard_day_id
                                                                       AND tcg.is_deleted = 0
                      INNER JOIN      Capspay.Em_Project_Employee proj_emp ON ISNULL(tcg.project_employee_id, tch.project_employee_id) = proj_emp.project_employee_id
                                                                              AND proj_emp.is_deleted = 0
                      INNER JOIN      Capspay.Em_Employee cl_emp ON proj_emp.employee_id = cl_emp.employee_id
                      --                                              AND cl_emp.is_deleted = 0
                      INNER JOIN      Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = emp.eor_employee_id
                                                                     AND cl.eor_id = emp.eor_id
                                                                     AND emp.is_deleted = 0
                      INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                                           AND emp_type.is_deleted = 0
                      INNER JOIN      Capspay.Hg_Union_Contract_Deduction un_ded ON proj_emp.union_contract_id = un_ded.union_contract_id
                                                                                    -- AND COALESCE(un_ded.effective_date, '2001-01-01') <= @Pay_Date 
                                                                                    AND (COALESCE(un_ded.pay_cycle, '') = ''
                                                                                          OR COALESCE(un_ded.pay_cycle, '') = 'AP'
                                                                                          OR COALESCE(un_ded.pay_cycle, '') = 'C'
                                                                                          OR COALESCE(un_ded.pay_cycle, '') = 'PC'
                                                                                          OR COALESCE(un_ded.pay_cycle, '') = emp.pay_frequency)
                                                                                    AND un_ded.is_deleted = 0
                      INNER JOIN      #zz_pa_Union_Deds ON cl_emp.eor_employee_id = #zz_Pa_Union_Deds.eor_employee_id
                                                           AND tch.timecard_header_id = #zz_Pa_Union_Deds.timecard_header_id
                                                           AND un_ded.union_contract_id = #zz_Pa_Union_Deds.union_contract_id
                                                           AND un_ded.deduction_type_id = #zz_Pa_Union_Deds.deduction_type_id
                                                           AND un_ded.effective_date = #zz_Pa_Union_Deds.effective_date
                      INNER JOIN      Capspay.Hg_Union_Contract un_cont ON un_ded.union_contract_id = un_cont.union_contract_id
                                                                           AND ISNULL(tcg.contract_id, tch.contract_id) = un_cont.contract_id
                                                                           AND un_cont.is_deleted = 0
                      INNER JOIN      Capspay.Ax_Union_Local un ON un_cont.union_local_id = un.union_local_id
                                                                   AND un.is_deleted = 0
                      INNER JOIN      Capspay.Pr_Deduction_Type ded_type ON un_ded.deduction_type_id = ded_type.deduction_type_id
                                                                            AND ded_type.is_deleted = 0
                      INNER JOIN      Capspay.Pr_Deduction_Class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
                                                                              AND ded_class.is_deleted = 0
                      LEFT OUTER JOIN Capspay.Pr_Deduction_Limit ded_limit ON ded_class.symmetry_tax_id = ded_limit.symmetry_tax_id
                                                                              AND ded_limit.[year] = YEAR(@P_Pay_Date)
                                                                              AND ded_limit.is_deleted = 0
                      LEFT OUTER JOIN Capspay.Tc_Timecard_Deduction tc_ded ON un_ded.union_contract_deduction_id = tc_ded.union_contract_deduction_id
                                                                              AND tch.timecard_header_id = tc_ded.timecard_header_id
                                                                              AND tc_ded.update_count != 0
                                                                              AND tc_ded.is_deleted = 0
                      LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                                    AND tcha.is_deleted = 0
                      WHERE           pb.batch_id = @P_Batch_Id
                                      AND tch.timecard_header_id = @P_Timecard_Header_Id
                                      AND un_ded.is_active = 1
                                      AND tch.is_deleted = 0
                                      AND ISNULL(tcha.is_negative_adjustment, 0) = 0
                                      AND tc_ded.batch_deduction_id IS NULL
                                      AND ded_class.description = 'Union Dues'
                      GROUP           BY
                        emp.eor_employee_id,
                        pb.batch_id,
                        tch.timecard_header_id,
                        #zz_Pa_Union_Deds.union_contract_id,
                        un_ded.union_contract_deduction_id,
                        un.union_id,
                        un.union_local_id,
                        #zz_Pa_Union_Deds.work_start_date

                      IF OBJECT_ID('tempdb..#zz_pa_final_batch_deductions') IS NOT NULL
                        DROP TABLE #zz_pa_final_batch_deductions

                      SELECT          'BATCH' AS deductionType,
                                      emp.eor_employee_id AS eorEmployeeId,
                                      tch.timecard_header_id AS timecardHeaderId,
                                      0 AS contractUnionId,
                                      NULL AS eorEmployeeDeductionId,
                                      NULL AS contractUnionDeductionId,
                                      pb_ded.batch_deduction_id AS batchDeductionId,
                                      NULL AS timecardDeductionId,
                                      0 AS isOneTimeDeduction,
                                      pb.batch_id AS batchId,
                                      '' AS unionId,
                                      SUM(CASE
                                            WHEN tch.timecard_type_id = 5
                                                 AND tcg.work_start_date != tcg.work_end_date THEN
                                              1
                                            ELSE
                                              0
                                          END) AS isDateRangeUsed
                      INTO            #zz_pa_final_batch_deductions
                      FROM            Capspay.Tc_Timecard_Header tch
                      INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                             AND pb.batch_id = @P_Batch_Id
                                                             AND pb.is_deleted = 0
                      LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                                    AND tcha.is_deleted = 0
                      INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                                 AND proj.is_deleted = 0
                      INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                              AND cl.is_deleted = 0
                      INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                                     AND tcd.is_deleted = 0
                      INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                                       AND tcd.timecard_day_id = tcg.timecard_day_id
                                                                       AND tcg.is_deleted = 0
                      INNER JOIN      Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = emp.eor_employee_id
                                                                     AND cl.eor_id = emp.eor_id
                                                                     AND emp.is_deleted = 0
                      INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                                           AND emp_type.is_deleted = 0
                      INNER JOIN      Capspay.Pa_Batch_Deduction pb_ded ON pb_ded.batch_id = pb.batch_id
                                                                           AND pb_ded.is_deleted = 0
                      INNER JOIN      Capspay.Pr_Deduction_Type ded_type ON pb_ded.deduction_type_id = ded_type.deduction_type_id
                                                                            AND ded_type.is_deleted = 0
                      INNER JOIN      Capspay.Pr_Deduction_Class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
                                                                              AND ded_class.is_deleted = 0
                      LEFT OUTER JOIN Capspay.Pr_Deduction_Limit ded_limit ON ded_class.symmetry_tax_id = ded_limit.symmetry_tax_id
                                                                              AND ded_limit.[year] = YEAR(@P_Pay_Date)
                                                                              AND ded_limit.is_deleted = 0
                      LEFT OUTER JOIN Capspay.Tc_Timecard_Deduction tc_ded ON pb_ded.batch_deduction_id = tc_ded.batch_deduction_id
                                                                              AND tch.timecard_header_id = tc_ded.timecard_header_id
                                                                              AND tc_ded.update_count != 0
                                                                              AND tc_ded.is_deleted = 0
                      WHERE           pb.batch_id = @P_Batch_Id
                                      AND tch.timecard_header_id = @P_Timecard_Header_Id
                                      AND tch.is_deleted = 0
                                      AND ISNULL(tcha.is_negative_adjustment, 0) = 0
                                      AND tc_ded.batch_deduction_id IS NULL
                                      AND ded_class.description = 'Union Dues'
                      GROUP           BY
                        emp.eor_employee_id,
                        tch.timecard_header_id,
                        pb.batch_id,
                        pb_ded.batch_deduction_id

                      IF OBJECT_ID('tempdb..#zz_pa_final_onetime_deductions') IS NOT NULL
                        DROP TABLE #zz_pa_final_onetime_deductions

                      SELECT          '1-TIME' AS deductionType,
                                      emp.eor_employee_id AS eorEmployeeId,
                                      tch.timecard_header_id AS timecardHeaderId,
                                      0 AS contractUnionId,
                                      tc_ded.eor_employee_deduction_id AS eorEmployeeDeductionId,
                                      tc_ded.union_contract_deduction_id AS contractUnionDeductionId,
                                      tc_ded.batch_deduction_id AS batchDeductionId,
                                      tc_ded.timecard_deduction_id AS timecardDeductionId,
                                      1 AS isOneTimeDeduction,
                                      pb.batch_id AS batchId,
                                      '' AS unionId,
                                      SUM(CASE
                                            WHEN tch.timecard_type_id = 5
                                                 AND tcg.work_start_date != tcg.work_end_date THEN
                                              1
                                            ELSE
                                              0
                                          END) AS isDateRangeUsed
                      INTO            #zz_pa_final_onetime_deductions
                      FROM            Capspay.Tc_Timecard_Header tch
                      INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                             AND pb.batch_id = @P_Batch_Id
                                                             AND pb.is_deleted = 0
                      INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                                 AND proj.is_deleted = 0
                      INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                              AND cl.is_deleted = 0
                      INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                                     AND tcd.is_deleted = 0
                      INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                                       AND tcd.timecard_day_id = tcg.timecard_day_id
                                                                       AND tcg.is_deleted = 0
                      INNER JOIN      Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = emp.eor_employee_id
                                                                     AND cl.eor_id = emp.eor_id
                                                                     AND emp.is_deleted = 0
                      INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                                           AND emp_type.is_deleted = 0
                      INNER JOIN      Capspay.Tc_Timecard_Deduction tc_ded ON tch.timecard_header_id = tc_ded.timecard_header_id
                                                                              AND tc_ded.is_deleted = 0
                      INNER JOIN      Capspay.Pr_Deduction_Type ded_type ON tc_ded.deduction_type_id = ded_type.deduction_type_id
                                                                            AND ded_type.is_deleted = 0
                      INNER JOIN      Capspay.Pr_Deduction_Class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
                                                                              AND ded_class.is_deleted = 0
                      LEFT OUTER JOIN Capspay.Pr_Deduction_Limit ded_limit ON ded_class.symmetry_tax_id = ded_limit.symmetry_tax_id
                                                                              AND ded_limit.[year] = YEAR(@P_Pay_Date)
                                                                              AND ded_limit.is_deleted = 0
                      LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Deduction emp_ded ON tc_ded.eor_employee_deduction_id = emp_ded.eor_employee_deduction_id
                                                                                   AND emp_ded.is_deleted = 0
                      LEFT OUTER JOIN Capspay.Hg_Union_Contract_Deduction un_ded ON tc_ded.union_contract_deduction_id = un_ded.union_contract_deduction_id
                                                                                    AND un_ded.is_deleted = 0
                      LEFT OUTER JOIN Capspay.Pa_Batch_Deduction pb_ded ON pb_ded.batch_deduction_id = tc_ded.batch_deduction_id
                                                                           AND pb_ded.is_deleted = 0
                      LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                      WHERE           pb.batch_id = @P_Batch_Id
                                      AND ded_class.description = 'Union Dues'
                                      AND tch.timecard_header_id = @P_Timecard_Header_Id
                                      AND tch.is_deleted = 0
                                      AND ISNULL(tcha.is_negative_adjustment, 0) = 0
                                      AND ((tc_ded.is_one_time_deduction = 1
                                            AND emp_ded.eor_employee_deduction_id IS NULL
                                            AND un_ded.union_contract_deduction_id IS NULL
                                            AND tc_ded.batch_deduction_id IS NULL)
                                            OR ((tc_ded.update_count > 0)
                                                AND ((emp_ded.eor_employee_deduction_id IS NOT NULL
                                                      AND emp_ded.is_deleted = 0
                                                      AND emp_ded.is_active = 1)
                                                      OR (un_ded.union_contract_deduction_id IS NOT NULL
                                                          AND un_ded.is_deleted = 0
                                                          AND un_ded.is_active = 1)
                                                      OR (tc_ded.batch_deduction_id IS NOT NULL
                                                          AND pb_ded.is_deleted = 0))))
                      GROUP           BY
                        emp.eor_employee_id,
                        pb.batch_id,
                        tch.timecard_header_id,
                        tc_ded.eor_employee_deduction_id,
                        tc_ded.union_contract_deduction_id,
                        tc_ded.batch_deduction_id,
                        tc_ded.timecard_deduction_id

                      SELECT          t1.deductiontype AS deductionType,
                                      t1.eoremployeeid AS eorEmployeeId,
                                      emp_m.ssn AS ssn,
                                      emp_type.employee_type_id AS employeeTypeId,
                                      t1.timecardheaderid AS timecardHeaderId,
                                      t1.contractunionid AS contractUnionId,
                                      t1.eoremployeedeductionid AS eorEmployeeDeductionId,
                                      t1.contractuniondeductionid AS contractUnionDeductionId,
                                      t1.batchdeductionid AS batchDeductionId,
                                      t1.timecarddeductionid AS timecardDeductionId,
                                      t1.isonetimededuction AS isOneTimeDeduction,
                                      CASE
                                        WHEN COALESCE(ded_class.symmetry_tax_id, 0) > 0 THEN
                                          1
                                        ELSE
                                          0
                                      END AS isPreTax,
                                      COALESCE(ded_class.symmetry_tax_id, 0) AS symmetryTaxId,
                                      emp_ded.priority AS priority,
                                      emp_ded.pr_vendor_id AS vendorId,
                                      emp.pay_frequency AS payFrequency,
                                      emp_type.employee_type AS employeeType,
                                      emp_type.is_symmetry_nra AS isSymmetryNRA,
                                      t1.batchid AS batchId,
                                      tch.start_of_week AS startOfWeek,
                                      CASE
                                        WHEN emp.pay_frequency = 'W' THEN
                                          work_period_w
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
                                        WHEN emp.pay_frequency = 'W' THEN
                                          work_period_w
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
                                             AND emp_ded.cap_ytd_amt <= COALESCE(ded_limit.ytd_limit, 999999) THEN
                                          emp_ded.cap_ytd_amt
                                        WHEN ded_type.cap_ytd_amt IS NOT NULL
                                             AND ded_type.cap_ytd_amt > 0
                                             AND ded_type.cap_ytd_amt <= COALESCE(ded_limit.ytd_limit, 999999) THEN
                                          ded_type.cap_ytd_amt
                                        ELSE
                                          COALESCE(ded_limit.ytd_limit, 0)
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
                                      emp_ded.is_active AS isActive,
                                      COALESCE(emp_ded.inactive_reason, '') AS inActiveReason,
                                      CASE
                                        WHEN DATEDIFF(DAY, @P_Pay_Date, CONVERT(DATE, COALESCE(emp_m.birth_date, GETDATE()))) >= COALESCE(ded_limit.min_age_for_top_up, 999)
                                             AND emp_ded.cap_ytd_catchup_amt IS NOT NULL
                                             AND emp_ded.cap_ytd_catchup_amt > 0
                                             AND emp_ded.cap_ytd_catchup_amt <= COALESCE(ded_limit.top_up_limit, 999999) THEN
                                          emp_ded.cap_ytd_catchup_amt
                                        WHEN DATEDIFF(DAY, @P_Pay_Date, CONVERT(DATE, COALESCE(emp_m.birth_date, GETDATE()))) >= COALESCE(ded_limit.min_age_for_top_up, 999) THEN
                                          COALESCE(ded_limit.top_up_limit, 0)
                                        ELSE
                                          0
                                      END AS topUpLimit,
                                      COALESCE(emp_ded.net_check_min, 0) AS netCheckMinimum,
                                      COALESCE(emp_ded.pay_cycle, emp.pay_frequency) AS payCycle,
                                      t1.unionid AS unionId,
                                      t1.unionlocalid AS unionLocalId,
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
                                      0 AS isExcludeVacation,
                                      0 AS isExcludeHoliday,
                                      t1.isdaterangeused AS isDateRangeUsed,
                                      NULL AS note,
                                      NULL AS workStartDate,
                                      NULL AS effectiveDate
                      FROM            #tmp_pa_final_eor_deductions t1
                      INNER JOIN      Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = t1.eoremployeeid
                                                                     AND emp.is_deleted = 0
                      INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                              AND emp_m.is_deleted = 0
                      INNER JOIN      Capspay.Eo_Eor_Employee_Deduction emp_ded ON emp_ded.eor_employee_deduction_id = t1.eoremployeedeductionid
                                                                                   AND emp_ded.is_deleted = 0
                      INNER JOIN      Capspay.Pr_Deduction_Type ded_type ON emp_ded.deduction_type_id = ded_type.deduction_type_id
                                                                            AND ded_type.is_deleted = 0
                      INNER JOIN      Capspay.Pr_Deduction_Class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
                                                                              AND ded_class.is_deleted = 0
                                                                              AND ded_class.description = 'Union Dues'
                      LEFT OUTER JOIN Capspay.Pr_Deduction_Limit ded_limit ON ded_class.symmetry_tax_id = ded_limit.symmetry_tax_id
                                                                              AND ded_limit.[year] = YEAR(@P_Pay_Date)
                                                                              AND ded_limit.is_deleted = 0
                      INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp_type.employee_type_id = emp.employee_type_id
                                                                           AND emp_type.is_deleted = 0
                      INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = t1.timecardheaderid
                                                                        AND tch.is_deleted = 0
                      INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                             AND pb.is_deleted = 0
                      UNION ALL
                      SELECT          t1.deductiontype,
                                      t1.eoremployeeid,
                                      emp_m.ssn,
                                      emp_type.employee_type_id AS employeeTypeId,
                                      t1.timecardheaderid,
                                      t1.contractunionid,
                                      t1.eoremployeedeductionid,
                                      t1.contractuniondeductionid,
                                      t1.batchdeductionid,
                                      t1.timecarddeductionid,
                                      t1.isonetimededuction,
                                      CASE
                                        WHEN COALESCE(ded_class.symmetry_tax_id, 0) > 0 THEN
                                          1
                                        ELSE
                                          0
                                      END AS isPreTax,
                                      COALESCE(ded_class.symmetry_tax_id, 0) AS symmetryTaxId,
                                      emp_ded.priority,
                                      emp_ded.pr_vendor_id AS vendorId,
                                      emp.pay_frequency AS payFrequency,
                                      emp_type.employee_type AS employeeType,
                                      emp_type.is_symmetry_nra AS isSymmetryNRA,
                                      t1.batchid,
                                      tch.start_of_week AS startOfWeek,
                                      CASE
                                        WHEN emp.pay_frequency = 'W' THEN
                                          work_period_w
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
                                        WHEN emp.pay_frequency = 'W' THEN
                                          work_period_w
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
                                      COALESCE(ded_type.description, '') AS description,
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
                                      END AS capLifetimeAmt,
                                      CASE
                                        WHEN emp_ded.cap_ytd_amt IS NOT NULL
                                             AND emp_ded.cap_ytd_amt > 0
                                             AND emp_ded.cap_ytd_amt <= CASE
                                                                          WHEN ded_type.cap_ytd_amt > 0 THEN
                                                                            ded_type.cap_ytd_amt
                                                                          ELSE
                                                                            999999
                                                                        END
                                             AND emp_ded.cap_ytd_amt <= COALESCE(ded_limit.ytd_limit, 999999) THEN
                                          emp_ded.cap_ytd_amt
                                        WHEN ded_type.cap_ytd_amt IS NOT NULL
                                             AND ded_type.cap_ytd_amt > 0
                                             AND ded_type.cap_ytd_amt <= COALESCE(ded_limit.ytd_limit, 999999) THEN
                                          ded_type.cap_ytd_amt
                                        ELSE
                                          COALESCE(ded_limit.ytd_limit, 0)
                                      END AS capYtdAmt,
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
                                      END AS capWorkPeriodAmt,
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
                                      END AS capMonthAmt,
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
                                      END AS capCheckAmt,
                                      COALESCE(emp_ded.is_zero_net, 0) AS isZeroNet,
                                      0 AS isNotTaken,
                                      COALESCE(emp_ded.emp_match_pct, 0) AS employeeMatchPercent,
                                      COALESCE(emp_ded.emp_match_amt, 0) AS employeeMatchAmount,
                                      emp_ded.is_active AS isActive,
                                      COALESCE(emp_ded.inactive_reason, '') AS inactiveReason,
                                      CASE
                                        WHEN DATEDIFF(DAY, @P_Pay_Date, CONVERT(DATE, COALESCE(emp_m.birth_date, GETDATE()))) >= COALESCE(ded_limit.min_age_for_top_up, 999)
                                             AND emp_ded.cap_ytd_catchup_amt IS NOT NULL
                                             AND emp_ded.cap_ytd_catchup_amt > 0
                                             AND emp_ded.cap_ytd_catchup_amt <= COALESCE(ded_limit.top_up_limit, 999999) THEN
                                          emp_ded.cap_ytd_catchup_amt
                                        WHEN DATEDIFF(DAY, @P_Pay_Date, CONVERT(DATE, COALESCE(emp_m.birth_date, GETDATE()))) >= COALESCE(ded_limit.min_age_for_top_up, 999) THEN
                                          COALESCE(ded_limit.top_up_limit, 0)
                                        ELSE
                                          0
                                      END AS topUpLimit,
                                      COALESCE(emp_ded.net_check_min, 0) AS netCheckMin,
                                      COALESCE(emp_ded.pay_cycle, emp.pay_frequency) AS payCycle,
                                      t1.unionid AS unionId,
                                      t1.unionlocalid AS unionLocalId,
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
                                      COALESCE(emp_ded.is_exclude_vac, 0) AS isExcludeVacation,
                                      COALESCE(emp_ded.is_exclude_hol, 0) AS isExcludeHoliday,
                                      t1.isdaterangeused,
                                      NULL AS note,
                                      t1.work_start_date AS workStartDate,
                                      (t1.effectivedate) AS effectiveDate
                      FROM            #tmp_pa_final_union_deductions t1
                      INNER JOIN      Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = t1.eoremployeeid
                                                                     AND emp.is_deleted = 0
                      INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                              AND emp_m.is_deleted = 0
                      INNER JOIN      Capspay.Hg_Union_Contract_Deduction emp_ded ON emp_ded.union_contract_deduction_id = t1.contractuniondeductionid
                                                                                     AND emp_ded.is_deleted = 0
                      INNER JOIN      Capspay.Pr_Deduction_Type ded_type ON emp_ded.deduction_type_id = ded_type.deduction_type_id
                                                                            AND ded_type.is_deleted = 0
                      INNER JOIN      Capspay.Pr_Deduction_Class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
                                                                              AND ded_class.is_deleted = 0
                                                                              AND ded_class.description = 'Union Dues'
                      LEFT OUTER JOIN Capspay.Pr_Deduction_Limit ded_limit ON ded_class.symmetry_tax_id = ded_limit.symmetry_tax_id
                                                                              AND ded_limit.[year] = YEAR(@P_Pay_Date)
                                                                              AND ded_limit.is_deleted = 0
                      INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp_type.employee_type_id = emp.employee_type_id
                                                                           AND emp_type.is_deleted = 0
                      INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = t1.timecardheaderid
                                                                        AND tch.is_deleted = 0
                      INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                             AND pb.is_deleted = 0
                      UNION ALL
                      SELECT          t1.deductiontype,
                                      t1.eoremployeeid,
                                      emp_m.ssn,
                                      emp_type.employee_type_id AS employeeTypeId,
                                      t1.timecardheaderid,
                                      t1.contractunionid,
                                      t1.eoremployeedeductionid,
                                      t1.contractuniondeductionid,
                                      t1.batchdeductionid,
                                      t1.timecarddeductionid,
                                      t1.isonetimededuction,
                                      CASE
                                        WHEN COALESCE(ded_class.symmetry_tax_id, 0) > 0 THEN
                                          1
                                        ELSE
                                          0
                                      END AS isPreTax,
                                      COALESCE(ded_class.symmetry_tax_id, 0) AS symmetryTaxId,
                                      100 AS priority,
                                      emp_ded.pr_vendor_id AS vendorId,
                                      emp.pay_frequency AS payFrequency,
                                      emp_type.employee_type AS employeeType,
                                      emp_type.is_symmetry_nra AS isSymmetryNRA,
                                      t1.batchid,
                                      tch.start_of_week AS startOfWeek,
                                      CASE
                                        WHEN emp.pay_frequency = 'W' THEN
                                          work_period_w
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
                                        WHEN emp.pay_frequency = 'W' THEN
                                          work_period_w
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
                                      COALESCE(ded_type.deduction_type_id, -2) AS idDeductionType,
                                      COALESCE(ded_type.description, '') AS description,
                                      COALESCE(emp_ded.calc_by, '') AS calcBy,
                                      ISNULL(ded_type.calc_on, '') AS calcOn,
                                      0.00 AS calculateOn,
                                      COALESCE(emp_ded.calc_rate, 0) AS calcRate,
                                      COALESCE(ded_type.cap_lifetime_amt, 0) AS capLifetimeAmt,
                                      CASE
                                        WHEN ded_type.cap_ytd_amt IS NOT NULL
                                             AND ded_type.cap_ytd_amt > 0
                                             AND ded_type.cap_ytd_amt <= COALESCE(ded_limit.ytd_limit, 999999) THEN
                                          ded_type.cap_ytd_amt
                                        ELSE
                                          COALESCE(ded_limit.ytd_limit, 0)
                                      END AS capYtdAmt,
                                      COALESCE(ded_type.cap_work_period_amt, 0) AS capWorkPeriodAmt,
                                      COALESCE(ded_type.cap_month_amt, 0) AS capMonthAmt,
                                      COALESCE(ded_type.cap_check_amt, 0) AS capCheckAmt,
                                      0 AS isZeroNet,
                                      0 AS isNotTaken,
                                      0 AS employeeMatchPercent,
                                      0 AS employeeMatchAmount,
                                      1 AS isActive,
                                      '' AS inactiveReason,
                                      CASE
                                        WHEN DATEDIFF(DAY, @P_Pay_Date, CONVERT(DATE, COALESCE(emp_m.birth_date, GETDATE()))) >= COALESCE(ded_limit.min_age_for_top_up, 999) THEN
                                          COALESCE(ded_limit.top_up_limit, 0)
                                        ELSE
                                          0
                                      END AS topUpLimit,
                                      0 AS netCheckMin,
                                      '' AS payCycle,
                                      '' AS unionId,
                                      NULL AS unionLocalId,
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
                                      0 AS isExcludeVacation,
                                      0 AS isExcludeHoliday,
                                      t1.isdaterangeused,
                                      NULL AS note,
                                      NULL AS workStartDate,
                                      NULL AS effectiveDate
                      FROM            #zz_pa_final_batch_deductions t1
                      INNER JOIN      Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = t1.eoremployeeid
                                                                     AND emp.is_deleted = 0
                      INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                              AND emp_m.is_deleted = 0
                      INNER JOIN      Capspay.Pa_Batch_Deduction emp_ded ON emp_ded.batch_deduction_id = t1.batchdeductionid
                                                                            AND emp_ded.is_deleted = 0
                      INNER JOIN      Capspay.Pr_Deduction_Type ded_type ON emp_ded.deduction_type_id = ded_type.deduction_type_id
                                                                            AND ded_type.is_deleted = 0
                      INNER JOIN      Capspay.Pr_Deduction_Class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
                                                                              AND ded_class.is_deleted = 0
                                                                              AND ded_class.description = 'Union Dues'
                      LEFT OUTER JOIN Capspay.Pr_Deduction_Limit ded_limit ON ded_class.symmetry_tax_id = ded_limit.symmetry_tax_id
                                                                              AND ded_limit.[year] = YEAR(@P_Pay_Date)
                                                                              AND ded_limit.is_deleted = 0
                      INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp_type.employee_type_id = emp.employee_type_id
                                                                           AND emp_type.is_deleted = 0
                      INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = t1.timecardheaderid
                                                                        AND tch.is_deleted = 0
                      INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                             AND pb.is_deleted = 0
                      UNION ALL
                      SELECT          t1.deductiontype,
                                      t1.eoremployeeid,
                                      emp_m.ssn,
                                      emp_type.employee_type_id AS employeeTypeId,
                                      t1.timecardheaderid,
                                      t1.contractunionid,
                                      t1.eoremployeedeductionid,
                                      t1.contractuniondeductionid,
                                      t1.batchdeductionid,
                                      t1.timecarddeductionid,
                                      t1.isonetimededuction,
                                      CASE
                                        WHEN COALESCE(ded_class.symmetry_tax_id, 0) > 0 THEN
                                          1
                                        ELSE
                                          0
                                      END AS isPreTax,
                                      COALESCE(ded_class.symmetry_tax_id, 0) AS symmetryTaxId,
                                      CASE
                                        WHEN emp_ded.is_zero_net = 0 THEN
                                          1
                                        ELSE
                                          99
                                      END AS priority,
                                      emp_ded.pr_vendor_id AS vendorId,
                                      emp.pay_frequency AS payFrequency,
                                      emp_type.employee_type AS employeeType,
                                      emp_type.is_symmetry_nra AS isSymmetryNRA,
                                      t1.batchid,
                                      tch.start_of_week AS startOfWeek,
                                      CASE
                                        WHEN emp.pay_frequency = 'W' THEN
                                          work_period_w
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
                                        WHEN emp.pay_frequency = 'W' THEN
                                          work_period_w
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
                                      COALESCE(ded_type.description, '') AS description,
                                      COALESCE(ded_type.calc_by, '') AS calcBy,
                                      COALESCE(ded_type.calc_on, '') AS calcOn,
                                      0.00 AS calculateOn,
                                      COALESCE(emp_ded.calc_rate, 0) AS calcRate,
                                      COALESCE(ded_type.cap_lifetime_amt, 0) AS capLifetimeAmt,
                                      COALESCE(ded_limit.ytd_limit, 0) AS capYtdAmt,
                                      COALESCE(ded_type.cap_work_period_amt, 0) AS capWorkPeriodAmt,
                                      COALESCE(ded_type.cap_month_amt, 0) AS capMonthAmt,
                                      COALESCE(ded_type.cap_check_amt, 0) AS capCheckAmt,
                                      COALESCE(emp_ded.is_zero_net, 0) AS isZeroNet,
                                      emp_ded.is_not_taken AS isNotTaken,
                                      0 AS employeeMatchPercent,
                                      0 AS employeeMatchAmount,
                                      1 AS isActive,
                                      '' AS inactiveReason,
                                      CASE
                                        WHEN DATEDIFF(DAY, @P_Pay_Date, CONVERT(DATE, COALESCE(emp_m.birth_date, GETDATE()))) >= COALESCE(ded_limit.min_age_for_top_up, 999) THEN
                                          COALESCE(ded_limit.top_up_limit, 0)
                                        ELSE
                                          0
                                      END AS topUpLimit,
                                      0 AS netCheckMin,
                                      '' AS payCycle,
                                      t1.unionid AS unionId,
                                      NULL AS unionLocalId,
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
                                      0 AS isExcludeVacation,
                                      0 AS isExcludeHoliday,
                                      t1.isdaterangeused,
                                      emp_ded.note AS note,
                                      NULL AS workStartDate,
                                      NULL AS effectiveDate
                      FROM            #zz_pa_final_onetime_deductions t1
                      INNER JOIN      Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = t1.eoremployeeid
                                                                     AND emp.is_deleted = 0
                      INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                              AND emp_m.is_deleted = 0
                      INNER JOIN      Capspay.Tc_Timecard_Deduction emp_ded ON emp_ded.timecard_deduction_id = t1.timecarddeductionid
                                                                               AND emp_ded.is_deleted = 0
                      INNER JOIN      Capspay.Pr_Deduction_Type ded_type ON emp_ded.deduction_type_id = ded_type.deduction_type_id
                                                                            AND ded_type.is_deleted = 0
                      INNER JOIN      Capspay.Pr_Deduction_Class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
                                                                              AND ded_class.is_deleted = 0
                                                                              AND ded_class.description = 'Union Dues'
                      LEFT OUTER JOIN Capspay.Pr_Deduction_Limit ded_limit ON ded_class.symmetry_tax_id = ded_limit.symmetry_tax_id
                                                                              AND ded_limit.[year] = YEAR(@P_Pay_Date)
                                                                              AND ded_limit.is_deleted = 0
                      INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp_type.employee_type_id = emp.employee_type_id
                                                                           AND emp_type.is_deleted = 0
                      INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = t1.timecardheaderid
                                                                        AND tch.is_deleted = 0
                      INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                             AND pb.is_deleted = 0
                      ORDER           BY
                        eoremployeeid,
                        -- isPreTax DESC,
                        [priority],
                        pay_frequency,
                        employee_type,
                        batchid,
                        tch.start_of_week,
                        timecardheaderid
                  END
            END
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END

GO 
