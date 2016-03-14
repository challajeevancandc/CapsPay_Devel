DROP PROCEDURE [CapsPay].[usp_gtn_employee_totals_for_period_for_batch]

Go

CREATE PROCEDURE [CapsPay].[usp_gtn_employee_totals_for_period_for_batch] @P_Batch_Id           BIGINT,
                                                                          @P_Timecard_Header_Id BIGINT,
                                                                          @P_Eor_Employee_Id    INT,
                                                                          @P_Union_Contract_Id  INT,
                                                                          @P_Employee_Type_Id   SMALLINT,
                                                                          @P_Union_Local_Id     SMALLINT,
                                                                          @P_Work_Period        INT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      BEGIN Try
          IF @P_Batch_Id IS NULL
              OR @P_Timecard_Header_Id IS NULL
              OR @P_Eor_Employee_Id IS NULL
            RETURN;

          SELECT          tcg.timecard_header_id AS idTimecardHeader,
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
                          'Taxable Gross' AS wageType,
                          SUM(tcg.G_Gross) AS periodAmount
          FROM            Capspay.Tc_Timecard_Gross tcg
          INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_day_id = tcg.timecard_day_id
                                                         AND tcd.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcd.timecard_header_id
                                                            AND tch.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Union_Contract un_cont ON isnull(tcd.contract_id, tch.contract_id) = un_cont.contract_id
                                                               AND isnull(tcd.union_local_id, tch.union_local_id) = un_cont.union_local_id
                                                               AND (@P_Union_Local_Id IS NULL
                                                                     OR (COALESCE(tcd.union_local_id, tch.union_local_id) = @P_Union_Local_Id))
                                                               AND @P_Union_Contract_Id IS NOT NULL
                                                               AND @P_Union_Contract_Id = un_cont.union_contract_id
                                                               AND un_cont.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_adjustment_id = tch.timecard_header_id
                                                                        AND isnull(tcha.is_negative_adjustment, 0) = 0
                                                                        AND tcha.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                 AND pb.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                     AND proj.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                  AND cl.is_deleted = 0
          INNER JOIN      Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
                                                                  AND proj_emp.is_deleted = 0
          INNER JOIN      Capspay.Em_Employee cl_emp ON proj_emp.employee_id = cl_emp.employee_id
                                                        AND cl_emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON cl.eor_id = emp.eor_id
                                                         AND emp.eor_employee_id = @P_Eor_Employee_Id
                                                         AND emp.[status] = 'A'
                                                         AND emp.is_deleted = 0
          INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                               AND emp_type.employee_type_id = @P_Employee_Type_Id
                                                               AND emp_type.is_deleted = 0
          WHERE           pb.batch_id = @P_Batch_Id
                          AND tcg.timecard_header_id = @P_Timecard_Header_Id
                          AND (@P_Union_Contract_Id IS NULL
                                OR @P_Union_Contract_Id = un_cont.union_contract_id)
                          AND tcg.is_taxable = 1
                          AND tcg.is_deleted = 0
                          AND ((emp.pay_frequency = 'D'
                                AND work_period_d = @P_Work_Period)
                                OR (emp.pay_frequency = 'W'
                                    AND work_period_w = @P_Work_Period)
                                OR (emp.pay_frequency = 'BW'
                                    AND work_period_bw = @P_Work_Period)
                                OR (emp.pay_frequency = 'SM'
                                    AND work_period_sm = @P_Work_Period)
                                OR (emp.pay_frequency = 'M'
                                    AND work_period_m = @P_Work_Period)
                                OR (emp.pay_frequency = 'Q'
                                    AND work_period_q = @P_Work_Period)
                                OR (emp.pay_frequency = 'SA'
                                    AND work_period_sa = @P_Work_Period)
                                OR (emp.pay_frequency = 'A'
                                    AND work_period_a = @P_Work_Period)
                                OR (work_period_w = @P_Work_Period))
          GROUP           BY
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
            END,
            tcg.timecard_header_id
          UNION ALL
          SELECT          tcg.timecard_header_id AS idTimecardHeader,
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
                          'Gross' AS wageType,
                          SUM(tcg.G_Gross) AS periodAmount
          FROM            Capspay.Tc_Timecard_Gross tcg
          INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_day_id = tcg.timecard_header_id
                                                         AND tcd.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcd.timecard_header_id
                                                            AND tch.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Union_Contract un_cont ON isnull(tcd.contract_id, tch.contract_id) = un_cont.contract_id
                                                               AND isnull(tcd.union_local_id, tch.union_local_id) = un_cont.union_local_id
                                                               AND (@P_Union_Local_Id IS NULL
                                                                     OR (isnull(tcd.union_local_id, tch.union_local_id) = @P_Union_Local_Id))
                                                               AND @P_Union_Contract_Id IS NOT NULL
                                                               AND @P_Union_Contract_Id = un_cont.union_contract_id
                                                               AND un_cont.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_adjustment_id = tch.timecard_header_id
                                                                        AND isnull(tcha.is_negative_adjustment, 0) = 0
                                                                        AND tcha.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                 AND pb.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                     AND proj.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                  AND cl.is_deleted = 0
          INNER JOIN      Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
                                                                  AND proj_emp.is_deleted = 0
          INNER JOIN      Capspay.Em_Employee cl_emp ON proj_emp.employee_id = cl_emp.employee_id
                                                        AND cl_emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON cl.eor_id = emp.eor_id
                                                         AND emp.eor_employee_id = @P_Eor_Employee_Id
                                                         AND emp.[status] = 'A'
                                                         AND emp.is_deleted = 0
          INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                               AND emp_type.employee_type_id = @P_Employee_Type_Id
                                                               AND emp_type.is_deleted = 0
          WHERE           pb.batch_id = @P_Batch_Id
                          AND tcg.timecard_header_id = @P_Timecard_Header_Id
                          AND (@P_Union_Contract_Id IS NULL
                                OR @P_Union_Contract_Id = un_cont.union_contract_id)
                          AND tcg.is_deleted = 0
                          AND ((emp.pay_frequency = 'D'
                                AND work_period_d = @P_Work_Period)
                                OR (emp.pay_frequency = 'W'
                                    AND work_period_w = @P_Work_Period)
                                OR (emp.pay_frequency = 'BW'
                                    AND work_period_bw = @P_Work_Period)
                                OR (emp.pay_frequency = 'SM'
                                    AND work_period_sm = @P_Work_Period)
                                OR (emp.pay_frequency = 'M'
                                    AND work_period_m = @P_Work_Period)
                                OR (emp.pay_frequency = 'Q'
                                    AND work_period_q = @P_Work_Period)
                                OR (emp.pay_frequency = 'SA'
                                    AND work_period_sa = @P_Work_Period)
                                OR (emp.pay_frequency = 'A'
                                    AND work_period_a = @P_Work_Period)
                                OR (work_period_w = @P_Work_Period))
          GROUP           BY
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
            END,
            tcg.timecard_header_id
          UNION ALL
          SELECT          tcg.timecard_header_id AS idTimecardHeader,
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
                          'Gross 1X' AS wageType,
                          SUM(tcg.G_Gross) AS periodAmount
          FROM            Capspay.Tc_Timecard_Gross tcg
          INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_day_id = tcg.timecard_header_id
                                                         AND tcd.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcd.timecard_header_id
                                                            AND tch.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Union_Contract un_cont ON isnull(tcd.contract_id, tch.contract_id) = un_cont.contract_id
                                                               AND isnull(tcd.union_local_id, tch.union_local_id) = un_cont.union_local_id
                                                               AND (@P_Union_Local_Id IS NULL
                                                                     OR (isnull(tcd.union_local_id, tch.union_local_id) = @P_Union_Local_Id))
                                                               AND @P_Union_Contract_Id IS NOT NULL
                                                               AND @P_Union_Contract_Id = un_cont.union_contract_id
                                                               AND un_cont.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_adjustment_id = tch.timecard_header_id
                                                                        AND isnull(tcha.is_negative_adjustment, 0) = 0
                                                                        AND tcha.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                 AND pb.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                     AND proj.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                  AND cl.is_deleted = 0
          INNER JOIN      Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
                                                                  AND proj_emp.is_deleted = 0
          INNER JOIN      Capspay.Em_Employee cl_emp ON proj_emp.employee_id = cl_emp.employee_id
                                                        AND cl_emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON cl.eor_id = emp.eor_id
                                                         AND emp.eor_employee_id = @P_Eor_Employee_Id
                                                         AND emp.[status] = 'A'
                                                         AND emp.is_deleted = 0
          INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                               AND emp_type.employee_type_id = @P_Employee_Type_Id
                                                               AND emp_type.is_deleted = 0
          WHERE           pb.batch_id = @P_Batch_Id
                          AND tcg.timecard_header_id = @P_Timecard_Header_Id
                          AND (@P_Union_Contract_Id IS NULL
                                OR @P_Union_Contract_Id = un_cont.union_contract_id)
                          AND tcg.G_Mult = 100
                          AND tcg.is_deleted = 0
                          AND ((emp.pay_frequency = 'D'
                                AND work_period_d = @P_Work_Period)
                                OR (emp.pay_frequency = 'W'
                                    AND work_period_w = @P_Work_Period)
                                OR (emp.pay_frequency = 'BW'
                                    AND work_period_bw = @P_Work_Period)
                                OR (emp.pay_frequency = 'SM'
                                    AND work_period_sm = @P_Work_Period)
                                OR (emp.pay_frequency = 'M'
                                    AND work_period_m = @P_Work_Period)
                                OR (emp.pay_frequency = 'Q'
                                    AND work_period_q = @P_Work_Period)
                                OR (emp.pay_frequency = 'SA'
                                    AND work_period_sa = @P_Work_Period)
                                OR (emp.pay_frequency = 'A'
                                    AND work_period_a = @P_Work_Period)
                                OR (work_period_w = @P_Work_Period))
          GROUP           BY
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
            END,
            tcg.timecard_header_id
          UNION ALL
          SELECT          tcg.timecard_header_id AS idTimecardHeader,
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
                          'Hours' AS wageType,
                          SUM(tcg.Actual_Work_Hours) AS periodAmount
          FROM            Capspay.Tc_Timecard_Gross tcg
          INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_day_id = tcg.timecard_header_id
                                                         AND tcd.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcd.timecard_header_id
                                                            AND tch.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Union_Contract un_cont ON isnull(tcd.contract_id, tch.contract_id) = un_cont.contract_id
                                                               AND isnull(tcd.union_local_id, tch.union_local_id) = un_cont.union_local_id
                                                               AND (@P_Union_Local_Id IS NULL
                                                                     OR (isnull(tcd.union_local_id, tch.union_local_id) = @P_Union_Local_Id))
                                                               AND @P_Union_Contract_Id IS NOT NULL
                                                               AND @P_Union_Contract_Id = un_cont.union_contract_id
                                                               AND un_cont.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_adjustment_id = tch.timecard_header_id
                                                                        AND isnull(tcha.is_negative_adjustment, 0) = 0
                                                                        AND tcha.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                 AND pb.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                     AND proj.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                  AND cl.is_deleted = 0
          INNER JOIN      Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
                                                                  AND proj_emp.is_deleted = 0
          INNER JOIN      Capspay.Em_Employee cl_emp ON proj_emp.employee_id = cl_emp.employee_id
                                                        AND cl_emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON cl.eor_id = emp.eor_id
                                                         AND emp.eor_employee_id = @P_Eor_Employee_Id
                                                         AND emp.[status] = 'A'
                                                         AND emp.is_deleted = 0
          INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                               AND emp_type.employee_type_id = @P_Employee_Type_Id
                                                               AND emp_type.is_deleted = 0
          WHERE           pb.batch_id = @P_Batch_Id
                          AND tcg.timecard_header_id = @P_Timecard_Header_Id
                          AND (@P_Union_Contract_Id IS NULL
                                OR @P_Union_Contract_Id = un_cont.union_contract_id)
                          AND tcg.is_deleted = 0
                          AND ((emp.pay_frequency = 'D'
                                AND work_period_d = @P_Work_Period)
                                OR (emp.pay_frequency = 'W'
                                    AND work_period_w = @P_Work_Period)
                                OR (emp.pay_frequency = 'BW'
                                    AND work_period_bw = @P_Work_Period)
                                OR (emp.pay_frequency = 'SM'
                                    AND work_period_sm = @P_Work_Period)
                                OR (emp.pay_frequency = 'M'
                                    AND work_period_m = @P_Work_Period)
                                OR (emp.pay_frequency = 'Q'
                                    AND work_period_q = @P_Work_Period)
                                OR (emp.pay_frequency = 'SA'
                                    AND work_period_sa = @P_Work_Period)
                                OR (emp.pay_frequency = 'A'
                                    AND work_period_a = @P_Work_Period)
                                OR (work_period_w = @P_Work_Period))
          GROUP           BY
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
            END,
            tcg.timecard_header_id
          UNION ALL
          SELECT          tcg.timecard_header_id AS idTimecardHeader,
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
                          'Hours 1X' AS wageType,
                          SUM(tcg.Actual_Work_Hours) AS periodAmount
          FROM            Capspay.Tc_Timecard_Gross tcg
          INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_day_id = tcg.timecard_header_id
                                                         AND tcd.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcd.timecard_header_id
                                                            AND tch.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Union_Contract un_cont ON isnull(tcd.contract_id, tch.contract_id) = un_cont.contract_id
                                                               AND isnull(tcd.union_local_id, tch.union_local_id) = un_cont.union_local_id
                                                               AND (@P_Union_Local_Id IS NULL
                                                                     OR (isnull(tcd.union_local_id, tch.union_local_id) = @P_Union_Local_Id))
                                                               AND @P_Union_Contract_Id IS NOT NULL
                                                               AND @P_Union_Contract_Id = un_cont.union_contract_id
                                                               AND un_cont.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_adjustment_id = tch.timecard_header_id
                                                                        AND isnull(tcha.is_negative_adjustment, 0) = 0
                                                                        AND tcha.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                 AND pb.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                     AND proj.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                  AND cl.is_deleted = 0
          INNER JOIN      Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
                                                                  AND proj_emp.is_deleted = 0
          INNER JOIN      Capspay.Em_Employee cl_emp ON proj_emp.employee_id = cl_emp.employee_id
                                                        AND cl_emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON cl.eor_id = emp.eor_id
                                                         AND emp.eor_employee_id = @P_Eor_Employee_Id
                                                         AND emp.[status] = 'A'
                                                         AND emp.is_deleted = 0
          INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                               AND emp_type.employee_type_id = @P_Employee_Type_Id
                                                               AND emp_type.is_deleted = 0
          WHERE           pb.batch_id = @P_Batch_Id
                          AND tcg.timecard_header_id = @P_Timecard_Header_Id
                          AND (@P_Union_Contract_Id IS NULL
                                OR @P_Union_Contract_Id = un_cont.union_contract_id)
                          AND tcg.scale = 1.00
                          AND tcg.is_deleted = 0
                          AND ((emp.pay_frequency = 'D'
                                AND work_period_d = @P_Work_Period)
                                OR (emp.pay_frequency = 'W'
                                    AND work_period_w = @P_Work_Period)
                                OR (emp.pay_frequency = 'BW'
                                    AND work_period_bw = @P_Work_Period)
                                OR (emp.pay_frequency = 'SM'
                                    AND work_period_sm = @P_Work_Period)
                                OR (emp.pay_frequency = 'M'
                                    AND work_period_m = @P_Work_Period)
                                OR (emp.pay_frequency = 'Q'
                                    AND work_period_q = @P_Work_Period)
                                OR (emp.pay_frequency = 'SA'
                                    AND work_period_sa = @P_Work_Period)
                                OR (emp.pay_frequency = 'A'
                                    AND work_period_a = @P_Work_Period)
                                OR (work_period_w = @P_Work_Period))
          GROUP           BY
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
            END,
            tcg.timecard_header_id
          UNION ALL
          SELECT          tcg.timecard_header_id AS idTimecardHeader,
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
                          'Pensionable Gross' AS wageType,
                          --Ticket --2224 - PS 12/13/2013 
                          ----  SUM(round(tcg.pension_hours * tcg.hourly_pay_rate * tcg.scale, 2)) AS periodAmount
                          ----  SUM(CASE WHEN substring(tcg.pay_type_code, 1, 3) != 'FR-' THEN round(tcg.pension_hours * tcg.hourly_pay_rate * tcg.scale, 2) 
                          ----       ELSE tcg.pay_amount * tcg.is_fringeable
                          ----       END) AS periodAmount
                          SUM(CASE
                                WHEN tcg.Is_Pensionable = 1 THEN
                                  tcg.G_Gross
                                ELSE
                                  0
                              END) AS periodAmount
          FROM            Capspay.Tc_Timecard_Gross tcg
          INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_day_id = tcg.timecard_header_id
                                                         AND tcd.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcd.timecard_header_id
                                                            AND tch.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Union_Contract un_cont ON isnull(tcd.contract_id, tch.contract_id) = un_cont.contract_id
                                                               AND isnull(tcd.union_local_id, tch.union_local_id) = un_cont.union_local_id
                                                               AND (@P_Union_Local_Id IS NULL
                                                                     OR (isnull(tcd.union_local_id, tch.union_local_id) = @P_Union_Local_Id))
                                                               AND @P_Union_Contract_Id IS NOT NULL
                                                               AND @P_Union_Contract_Id = un_cont.union_contract_id
                                                               AND un_cont.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_adjustment_id = tch.timecard_header_id
                                                                        AND isnull(tcha.is_negative_adjustment, 0) = 0
                                                                        AND tcha.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                 AND pb.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                     AND proj.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                  AND cl.is_deleted = 0
          INNER JOIN      Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
                                                                  AND proj_emp.is_deleted = 0
          INNER JOIN      Capspay.Em_Employee cl_emp ON proj_emp.employee_id = cl_emp.employee_id
                                                        AND cl_emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON cl.eor_id = emp.eor_id
                                                         AND emp.eor_employee_id = @P_Eor_Employee_Id
                                                         AND emp.[status] = 'A'
                                                         AND emp.is_deleted = 0
          INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                               AND emp_type.employee_type_id = @P_Employee_Type_Id
                                                               AND emp_type.is_deleted = 0
          WHERE           pb.batch_id = @P_Batch_Id
                          AND tcg.timecard_header_id = @P_Timecard_Header_Id
                          AND (@P_Union_Contract_Id = 0
                                OR @P_Union_Contract_Id = un_cont.union_contract_id)
                          AND tcg.is_deleted = 0
                          AND ((emp.pay_frequency = 'D'
                                AND work_period_d = @P_Work_Period)
                                OR (emp.pay_frequency = 'W'
                                    AND work_period_w = @P_Work_Period)
                                OR (emp.pay_frequency = 'BW'
                                    AND work_period_bw = @P_Work_Period)
                                OR (emp.pay_frequency = 'SM'
                                    AND work_period_sm = @P_Work_Period)
                                OR (emp.pay_frequency = 'M'
                                    AND work_period_m = @P_Work_Period)
                                OR (emp.pay_frequency = 'Q'
                                    AND work_period_q = @P_Work_Period)
                                OR (emp.pay_frequency = 'SA'
                                    AND work_period_sa = @P_Work_Period)
                                OR (emp.pay_frequency = 'A'
                                    AND work_period_a = @P_Work_Period)
                                OR (work_period_w = @P_Work_Period))
          GROUP           BY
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
            END,
            tcg.timecard_header_id
          UNION ALL
          SELECT          tcg.timecard_header_id AS idTimecardHeader,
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
                          'Scale Gross' AS wageType,
                          --  SUM(tcg.hourly_scale_rate * tcg.pay_units * tcg.scale) AS periodAmount
                          CASE
                            WHEN COALESCE(MAX(tcg.hourly_scale_rate), 0.00) > 0 THEN
                              SUM(CONVERT(INT, ROUND(COALESCE(tcg.hourly_scale_rate, 0.00) * tcg.G_Hours * tcg.scale, 2)))
                            ELSE
                              SUM(CONVERT(INT, ROUND(COALESCE(tcg.benefit_hourly_scale_rate, 0.00) * tcg.G_Hours * tcg.scale, 2)))
                          END AS periodAmount
          FROM            Capspay.Tc_Timecard_Gross tcg
          INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_day_id = tcg.timecard_header_id
                                                         AND tcd.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcd.timecard_header_id
                                                            AND tch.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Union_Contract un_cont ON isnull(tcd.contract_id, tch.contract_id) = un_cont.contract_id
                                                               AND isnull(tcd.union_local_id, tch.union_local_id) = un_cont.union_local_id
                                                               AND (@P_Union_Local_Id IS NULL
                                                                     OR (isnull(tcd.union_local_id, tch.union_local_id) = @P_Union_Local_Id))
                                                               AND @P_Union_Contract_Id IS NOT NULL
                                                               AND @P_Union_Contract_Id = un_cont.union_contract_id
                                                               AND un_cont.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_adjustment_id = tch.timecard_header_id
                                                                        AND isnull(tcha.is_negative_adjustment, 0) = 0
                                                                        AND tcha.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                 AND pb.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                     AND proj.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                  AND cl.is_deleted = 0
          INNER JOIN      Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
                                                                  AND proj_emp.is_deleted = 0
          INNER JOIN      Capspay.Em_Employee cl_emp ON proj_emp.employee_id = cl_emp.employee_id
                                                        AND cl_emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON cl.eor_id = emp.eor_id
                                                         AND emp.eor_employee_id = @P_Eor_Employee_Id
                                                         AND emp.[status] = 'A'
                                                         AND emp.is_deleted = 0
          INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                               AND emp_type.employee_type_id = @P_Employee_Type_Id
                                                               AND emp_type.is_deleted = 0
          WHERE           pb.batch_id = @P_Batch_Id
                          AND tcg.timecard_header_id = @P_Timecard_Header_Id
                          AND (@P_Union_Contract_Id IS NULL
                                OR @P_Union_Contract_Id = un_cont.union_contract_id)
                          AND tcg.is_deleted = 0
                          AND ((emp.pay_frequency = 'D'
                                AND work_period_d = @P_Work_Period)
                                OR (emp.pay_frequency = 'W'
                                    AND work_period_w = @P_Work_Period)
                                OR (emp.pay_frequency = 'BW'
                                    AND work_period_bw = @P_Work_Period)
                                OR (emp.pay_frequency = 'SM'
                                    AND work_period_sm = @P_Work_Period)
                                OR (emp.pay_frequency = 'M'
                                    AND work_period_m = @P_Work_Period)
                                OR (emp.pay_frequency = 'Q'
                                    AND work_period_q = @P_Work_Period)
                                OR (emp.pay_frequency = 'SA'
                                    AND work_period_sa = @P_Work_Period)
                                OR (emp.pay_frequency = 'A'
                                    AND work_period_a = @P_Work_Period)
                                OR (work_period_w = @P_Work_Period))
          GROUP           BY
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
            END,
            tcg.timecard_header_id
          UNION ALL
          SELECT          tcg.timecard_header_id AS idTimecardHeader,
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
                          'Vac' AS wageType,
                          SUM(tcg.G_Gross) AS periodAmount
          FROM            Capspay.Tc_Timecard_Gross tcg
          INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_day_id = tcg.timecard_header_id
                                                         AND tcd.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcd.timecard_header_id
                                                            AND tch.is_deleted = 0
                                                            AND (tcg.pay_type = 'FR-VAC')
          LEFT OUTER JOIN Capspay.Hg_Union_Contract un_cont ON isnull(tcd.contract_id, tch.contract_id) = un_cont.contract_id
                                                               AND isnull(tcd.union_local_id, tch.union_local_id) = un_cont.union_local_id
                                                               AND (@P_Union_Local_Id IS NULL
                                                                     OR (isnull(tcd.union_local_id, tch.union_local_id) = @P_Union_Local_Id))
                                                               AND @P_Union_Contract_Id IS NOT NULL
                                                               AND @P_Union_Contract_Id = un_cont.union_contract_id
                                                               AND un_cont.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_adjustment_id = tch.timecard_header_id
                                                                        AND isnull(tcha.is_negative_adjustment, 0) = 0
                                                                        AND tcha.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                 AND pb.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                     AND proj.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                  AND cl.is_deleted = 0
          INNER JOIN      Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
                                                                  AND proj_emp.is_deleted = 0
          INNER JOIN      Capspay.Em_Employee cl_emp ON proj_emp.employee_id = cl_emp.employee_id
                                                        AND cl_emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON cl.eor_id = emp.eor_id
                                                         AND emp.eor_employee_id = @P_Eor_Employee_Id
                                                         AND emp.[status] = 'A'
                                                         AND emp.is_deleted = 0
          INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                               AND emp_type.employee_type_id = @P_Employee_Type_Id
                                                               AND emp_type.is_deleted = 0
          WHERE           pb.batch_id = @P_Batch_Id
                          AND tcg.timecard_header_id = @P_Timecard_Header_Id
                          AND (@P_Union_Contract_Id IS NULL
                                OR @P_Union_Contract_Id = un_cont.union_contract_id)
                          AND tcg.is_deleted = 0
                          AND ((emp.pay_frequency = 'D'
                                AND work_period_d = @P_Work_Period)
                                OR (emp.pay_frequency = 'W'
                                    AND work_period_w = @P_Work_Period)
                                OR (emp.pay_frequency = 'BW'
                                    AND work_period_bw = @P_Work_Period)
                                OR (emp.pay_frequency = 'SM'
                                    AND work_period_sm = @P_Work_Period)
                                OR (emp.pay_frequency = 'M'
                                    AND work_period_m = @P_Work_Period)
                                OR (emp.pay_frequency = 'Q'
                                    AND work_period_q = @P_Work_Period)
                                OR (emp.pay_frequency = 'SA'
                                    AND work_period_sa = @P_Work_Period)
                                OR (emp.pay_frequency = 'A'
                                    AND work_period_a = @P_Work_Period)
                                OR (work_period_w = @P_Work_Period))
          GROUP           BY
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
            END,
            tcg.timecard_header_id
          UNION ALL
          SELECT          tcg.timecard_header_id AS idTimecardHeader,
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
                          'Hol' AS wageType,
                          SUM(tcg.G_Gross) AS periodAmount
          FROM            Capspay.Tc_Timecard_Gross tcg
          INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_day_id = tcg.timecard_header_id
                                                         AND tcd.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcd.timecard_header_id
                                                            AND tch.is_deleted = 0
                                                            AND (tcg.pay_type = 'FR-HOL')
          LEFT OUTER JOIN Capspay.Hg_Union_Contract un_cont ON isnull(tcd.contract_id, tch.contract_id) = un_cont.contract_id
                                                               AND isnull(tcd.union_local_id, tch.union_local_id) = un_cont.union_local_id
                                                               AND (@P_Union_Local_Id IS NULL
                                                                     OR (isnull(tcd.union_local_id, tch.union_local_id) = @P_Union_Local_Id))
                                                               AND @P_Union_Contract_Id IS NOT NULL
                                                               AND @P_Union_Contract_Id = un_cont.union_contract_id
                                                               AND un_cont.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_adjustment_id = tch.timecard_header_id
                                                                        AND isnull(tcha.is_negative_adjustment, 0) = 0
                                                                        AND tcha.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                 AND pb.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                     AND proj.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                  AND cl.is_deleted = 0
          INNER JOIN      Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
                                                                  AND proj_emp.is_deleted = 0
          INNER JOIN      Capspay.Em_Employee cl_emp ON proj_emp.employee_id = cl_emp.employee_id
                                                        AND cl_emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON cl.eor_id = emp.eor_id
                                                         AND emp.eor_employee_id = @P_Eor_Employee_Id
                                                         AND emp.[status] = 'A'
                                                         AND emp.is_deleted = 0
          INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                               AND emp_type.employee_type_id = @P_Employee_Type_Id
                                                               AND emp_type.is_deleted = 0
          WHERE           pb.batch_id = @P_Batch_Id
                          AND tcg.timecard_header_id = @P_Timecard_Header_Id
                          AND (@P_Union_Contract_Id IS NULL
                                OR @P_Union_Contract_Id = un_cont.union_contract_id)
                          AND tcg.is_deleted = 0
                          AND ((emp.pay_frequency = 'D'
                                AND work_period_d = @P_Work_Period)
                                OR (emp.pay_frequency = 'W'
                                    AND work_period_w = @P_Work_Period)
                                OR (emp.pay_frequency = 'BW'
                                    AND work_period_bw = @P_Work_Period)
                                OR (emp.pay_frequency = 'SM'
                                    AND work_period_sm = @P_Work_Period)
                                OR (emp.pay_frequency = 'M'
                                    AND work_period_m = @P_Work_Period)
                                OR (emp.pay_frequency = 'Q'
                                    AND work_period_q = @P_Work_Period)
                                OR (emp.pay_frequency = 'SA'
                                    AND work_period_sa = @P_Work_Period)
                                OR (emp.pay_frequency = 'A'
                                    AND work_period_a = @P_Work_Period)
                                OR (work_period_w = @P_Work_Period))
          GROUP           BY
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
            END,
            tcg.timecard_header_id
          UNION ALL
          SELECT          tcg.timecard_header_id AS idTimecardHeader,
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
                          'Days' AS wageType,
                          COUNT(DISTINCT tcg.Timecard_Gross_Id) AS periodAmount
          FROM            Capspay.Tc_Timecard_Gross tcg
          INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_day_id = tcg.timecard_header_id
                                                         AND tcd.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcd.timecard_header_id
                                                            AND tch.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Union_Contract un_cont ON isnull(tcd.contract_id, tch.contract_id) = un_cont.contract_id
                                                               AND isnull(tcd.union_local_id, tch.union_local_id) = un_cont.union_local_id
                                                               AND (@P_Union_Local_Id IS NULL
                                                                     OR (isnull(tcd.union_local_id, tch.union_local_id) = @P_Union_Local_Id))
                                                               AND @P_Union_Contract_Id IS NOT NULL
                                                               AND @P_Union_Contract_Id = un_cont.union_contract_id
                                                               AND un_cont.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_adjustment_id = tch.timecard_header_id
                                                                        AND isnull(tcha.is_negative_adjustment, 0) = 0
                                                                        AND tcha.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                 AND pb.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                     AND proj.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                  AND cl.is_deleted = 0
          INNER JOIN      Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
                                                                  AND proj_emp.is_deleted = 0
          INNER JOIN      Capspay.Em_Employee cl_emp ON proj_emp.employee_id = cl_emp.employee_id
                                                        AND cl_emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON cl.eor_id = emp.eor_id
                                                         AND emp.eor_employee_id = @P_Eor_Employee_Id
                                                         AND emp.[status] = 'A'
                                                         AND emp.is_deleted = 0
          INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                               AND emp_type.employee_type_id = @P_Employee_Type_Id
                                                               AND emp_type.is_deleted = 0
          WHERE           pb.batch_id = @P_Batch_Id
                          AND tcg.timecard_header_id = @P_Timecard_Header_Id
                          AND (@P_Union_Contract_Id IS NULL
                                OR @P_Union_Contract_Id = un_cont.union_contract_id)
                          AND tcg.is_deleted = 0
                          AND ((emp.pay_frequency = 'D'
                                AND work_period_d = @P_Work_Period)
                                OR (emp.pay_frequency = 'W'
                                    AND work_period_w = @P_Work_Period)
                                OR (emp.pay_frequency = 'BW'
                                    AND work_period_bw = @P_Work_Period)
                                OR (emp.pay_frequency = 'SM'
                                    AND work_period_sm = @P_Work_Period)
                                OR (emp.pay_frequency = 'M'
                                    AND work_period_m = @P_Work_Period)
                                OR (emp.pay_frequency = 'Q'
                                    AND work_period_q = @P_Work_Period)
                                OR (emp.pay_frequency = 'SA'
                                    AND work_period_sa = @P_Work_Period)
                                OR (emp.pay_frequency = 'A'
                                    AND work_period_a = @P_Work_Period)
                                OR (work_period_w = @P_Work_Period))
          GROUP           BY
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
            END,
            tcg.timecard_header_id
          ORDER           BY
            workperiod,
            wagetype
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

Go 
