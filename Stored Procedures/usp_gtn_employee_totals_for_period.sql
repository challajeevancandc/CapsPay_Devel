DROP PROCEDURE [CapsPay].[usp_gtn_employee_totals_for_period]
GO
CREATE PROCEDURE [CapsPay].[usp_gtn_employee_totals_for_period] @P_Invoice_Group_Id   BIGINT,
                                                            @P_Timecard_Header_Id BIGINT,
                                                            @P_Eor_Employee_Id    INT,
                                                            @P_Union_Contract_Id  SMALLINT,
                                                            @P_Employee_Type_Id   SMALLINT,
                                                            @P_Union_Local_Id     INT,
                                                            @P_Work_Period        INT
AS
    SPROC:

  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      BEGIN Try
          -- OR @Union_Contract_Id = 0 
          IF @P_Invoice_Group_Id IS NULL
              OR @P_Timecard_Header_Id IS NULL
              OR @P_Eor_Employee_Id IS NULL
            RETURN;

          SELECT          Tcg.timecard_header_id AS Idtimecardheader,
                          CASE
                            WHEN Emp.pay_frequency = 'D' THEN
                              work_period_d
                            WHEN Emp.pay_frequency = 'W' THEN
                              work_period_w
                            WHEN Emp.pay_frequency = 'BW' THEN
                              work_period_bw
                            WHEN Emp.pay_frequency = 'SM' THEN
                              work_period_sm
                            WHEN Emp.pay_frequency = 'M' THEN
                              work_period_m
                            WHEN Emp.pay_frequency = 'Q' THEN
                              work_period_q
                            WHEN Emp.pay_frequency = 'SA' THEN
                              work_period_sa
                            WHEN Emp.pay_frequency = 'A' THEN
                              work_period_a
                            ELSE
                              work_period_w
                          END AS Workperiod,
                          'Taxable Gross' AS Wagetype,
                          SUM(Tcg.g_gross) AS Periodamount
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
                                                     AND Ps.eor_employee_id = @P_Eor_Employee_Id
                                                     AND Ps.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                            AND Tch.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_adjustment_id = Tch.timecard_header_id
                                                                        AND isnull(Tcha.is_negative_adjustment, 0) = 0
                                                                        AND Tcha.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON Tch.batch_id = Pb.batch_id
                                                 AND Pb.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Day tcd ON Tcd.timecard_header_id = Tch.timecard_header_id
                                                         AND Tcd.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                           AND tcd.timecard_day_id = tcg.timecard_day_id
                                                           AND (@P_Union_Local_Id IS NULL
                                                                 OR (COALESCE(Tcd.union_local_id, tch.union_local_id) = @P_Union_Local_Id))
                                                           AND Tcg.is_taxable = 1
                                                           AND Tcg.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Union_Contract un_cont ON isnull(Tcd.contract_id, Tch.contract_id) = Un_cont.contract_id
                                                               AND isnull(Tcd.union_local_id, Tch.union_local_id) = Un_cont.union_local_id
                                                               AND @P_Union_Contract_Id != 0
                                                               AND @P_Union_Contract_Id = Un_cont.union_contract_id
                                                               AND Un_cont.is_deleted = 0
          INNER JOIN      Capspay.Em_Project_Employee proj_emp ON Tch.project_employee_id = Proj_emp.project_employee_id
                                                                  AND Proj_emp.is_deleted = 0
          INNER JOIN      Capspay.Em_Employee cl_emp ON Proj_emp.employee_id = Cl_emp.employee_id
                                                        AND Cl_emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON Ps.eor_employee_id = Emp.eor_employee_id
                                                         AND Ig.eor_id = Emp.eor_id
                                                         AND Emp.eor_employee_id = @P_Eor_Employee_Id
                                                         AND Emp.is_deleted = 0
          INNER JOIN      Capspay.Aa_Employee_Type emp_type ON Emp.employee_type_id = Emp_type.employee_type_id
                                                               AND Emp_type.is_deleted = 0
          WHERE           Ig.is_deleted = 0
                          AND Ig.invoice_group_id = @P_Invoice_Group_Id
                          AND Tcg.timecard_header_id = @P_Timecard_Header_Id
                          AND (@P_Union_Contract_Id = 0
                                OR @P_Union_Contract_Id = Un_cont.union_contract_id)
                          AND ((Emp.pay_frequency = 'D'
                                AND work_period_d = @P_Work_Period)
                                OR (Emp.pay_frequency = 'W'
                                    AND work_period_w = @P_Work_Period)
                                OR (Emp.pay_frequency = 'BW'
                                    AND work_period_bw = @P_Work_Period)
                                OR (Emp.pay_frequency = 'SM'
                                    AND work_period_sm = @P_Work_Period)
                                OR (Emp.pay_frequency = 'M'
                                    AND work_period_m = @P_Work_Period)
                                OR (Emp.pay_frequency = 'Q'
                                    AND work_period_q = @P_Work_Period)
                                OR (Emp.pay_frequency = 'SA'
                                    AND work_period_sa = @P_Work_Period)
                                OR (Emp.pay_frequency = 'A'
                                    AND work_period_a = @P_Work_Period)
                                OR (work_period_w = @P_Work_Period))
          GROUP           BY
            CASE
              WHEN Emp.pay_frequency = 'D' THEN
                work_period_d
              WHEN Emp.pay_frequency = 'W' THEN
                work_period_w
              WHEN Emp.pay_frequency = 'BW' THEN
                work_period_bw
              WHEN Emp.pay_frequency = 'SM' THEN
                work_period_sm
              WHEN Emp.pay_frequency = 'M' THEN
                work_period_m
              WHEN Emp.pay_frequency = 'Q' THEN
                work_period_q
              WHEN Emp.pay_frequency = 'SA' THEN
                work_period_sa
              WHEN Emp.pay_frequency = 'A' THEN
                work_period_a
              ELSE
                work_period_w
            END,
            Tcg.timecard_header_id
          UNION ALL
          SELECT          Tcg.timecard_header_id AS Idtimecardheader,
                          CASE
                            WHEN Emp.pay_frequency = 'D' THEN
                              work_period_d
                            WHEN Emp.pay_frequency = 'W' THEN
                              work_period_w
                            WHEN Emp.pay_frequency = 'BW' THEN
                              work_period_bw
                            WHEN Emp.pay_frequency = 'SM' THEN
                              work_period_sm
                            WHEN Emp.pay_frequency = 'M' THEN
                              work_period_m
                            WHEN Emp.pay_frequency = 'Q' THEN
                              work_period_q
                            WHEN Emp.pay_frequency = 'SA' THEN
                              work_period_sa
                            WHEN Emp.pay_frequency = 'A' THEN
                              work_period_a
                            ELSE
                              work_period_w
                          END AS Workperiod,
                          'Gross' AS Wagetype,
                          SUM(tcg.g_gross) AS Periodamount
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
                                                     AND Ps.eor_employee_id = @P_Eor_Employee_Id
                                                     AND Ps.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                            AND Tch.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_adjustment_id = Tch.timecard_header_id
                                                                        AND isnull(Tcha.is_negative_adjustment, 0) = 0
                                                                        AND Tcha.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Day tcd ON Tcd.timecard_header_id = Tch.timecard_header_id
                                                         AND Tcd.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON Tch.batch_id = Pb.batch_id
                                                 AND Pb.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                           AND (@P_Union_Local_Id IS NULL
                                                                 OR (COALESCE(Tcd.union_local_id, Tch.union_local_id) = @P_Union_Local_Id))
                                                           AND Tcg.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Union_Contract un_cont ON isnull(Tcd.contract_id, Tch.contract_id) = Un_cont.contract_id
                                                               AND isnull(Tcd.union_local_id, Tch.union_local_id) = Un_cont.union_local_id
                                                               AND @P_Union_Contract_Id IS NOT NULL
                                                               AND @P_Union_Contract_Id = Un_cont.union_contract_id
                                                               AND Un_cont.is_deleted = 0
          INNER JOIN      Capspay.Em_Project_Employee proj_emp ON Tch.project_employee_id = Proj_emp.project_employee_id
                                                                  AND Proj_emp.is_deleted = 0
          INNER JOIN      Capspay.Em_Employee cl_emp ON Proj_emp.employee_id = Cl_emp.employee_id
                                                        AND Cl_emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON Ps.eor_employee_id = Emp.eor_employee_id
                                                         AND Ig.eor_id = Emp.eor_id
                                                         AND Emp.eor_employee_id = @P_Eor_Employee_Id
                                                         AND Emp.is_deleted = 0
          INNER JOIN      Capspay.Aa_Employee_Type emp_type ON Emp.employee_type_id = Emp_type.employee_type_id
                                                               AND Emp_type.is_deleted = 0
          WHERE           Ig.is_deleted = 0
                          AND Ig.invoice_group_id = @P_Invoice_Group_Id
                          AND Tcg.timecard_header_id = @P_Timecard_Header_Id
                          AND (@P_Union_Contract_Id IS NULL
                                OR @P_Union_Contract_Id = Un_cont.union_contract_id)
                          AND ((Emp.pay_frequency = 'D'
                                AND work_period_d = @P_Work_Period)
                                OR (Emp.pay_frequency = 'W'
                                    AND work_period_w = @P_Work_Period)
                                OR (Emp.pay_frequency = 'BW'
                                    AND work_period_bw = @P_Work_Period)
                                OR (Emp.pay_frequency = 'SM'
                                    AND work_period_sm = @P_Work_Period)
                                OR (Emp.pay_frequency = 'M'
                                    AND work_period_m = @P_Work_Period)
                                OR (Emp.pay_frequency = 'Q'
                                    AND work_period_q = @P_Work_Period)
                                OR (Emp.pay_frequency = 'SA'
                                    AND work_period_sa = @P_Work_Period)
                                OR (Emp.pay_frequency = 'A'
                                    AND work_period_a = @P_Work_Period)
                                OR (work_period_w = @P_Work_Period))
          GROUP           BY
            CASE
              WHEN Emp.pay_frequency = 'D' THEN
                work_period_d
              WHEN Emp.pay_frequency = 'W' THEN
                work_period_w
              WHEN Emp.pay_frequency = 'BW' THEN
                work_period_bw
              WHEN Emp.pay_frequency = 'SM' THEN
                work_period_sm
              WHEN Emp.pay_frequency = 'M' THEN
                work_period_m
              WHEN Emp.pay_frequency = 'Q' THEN
                work_period_q
              WHEN Emp.pay_frequency = 'SA' THEN
                work_period_sa
              WHEN Emp.pay_frequency = 'A' THEN
                work_period_a
              ELSE
                work_period_w
            END,
            Tcg.timecard_header_id
          UNION ALL
          SELECT          Tcg.timecard_header_id AS Idtimecardheader,
                          CASE
                            WHEN Emp.pay_frequency = 'D' THEN
                              work_period_d
                            WHEN Emp.pay_frequency = 'W' THEN
                              work_period_w
                            WHEN Emp.pay_frequency = 'BW' THEN
                              work_period_bw
                            WHEN Emp.pay_frequency = 'SM' THEN
                              work_period_sm
                            WHEN Emp.pay_frequency = 'M' THEN
                              work_period_m
                            WHEN Emp.pay_frequency = 'Q' THEN
                              work_period_q
                            WHEN Emp.pay_frequency = 'SA' THEN
                              work_period_sa
                            WHEN Emp.pay_frequency = 'A' THEN
                              work_period_a
                            ELSE
                              work_period_w
                          END AS Workperiod,
                          'Gross 1X' AS Wagetype,
                          SUM(tcg.g_gross) AS Periodamount
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
                                                     AND Ps.eor_employee_id = @P_Eor_Employee_Id
                                                     AND Ps.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                            AND Tch.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_adjustment_id = Tch.timecard_header_id
                                                                        AND isnull(Tcha.is_negative_adjustment, 0) = 0
                                                                        AND Tcha.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON Tch.batch_id = Pb.batch_id
                                                 AND Pb.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Day tcd ON Tcd.timecard_header_id = Tch.timecard_header_id
                                                         AND Tcd.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                           AND Tcd.timecard_day_id = Tcg.timecard_day_id
          INNER JOIN      Capspay.Ax_Union_Local un ON isnull(Tcd.union_local_id, Tch.union_local_id) = Un.union_local_id
                                                       AND (@P_Union_Local_Id IS NULL
                                                             OR (COALESCE(Tcd.union_local_id, Tch.union_local_id) = @P_Union_Local_Id))
                                                       AND Tcg.g_mult = 100
                                                       AND Tcg.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Union_Contract un_cont ON isnull(Tcd.contract_id, Tch.contract_id) = Un_cont.contract_id
                                                               AND isnull(Tcd.union_local_id, Tch.union_local_id) = Un_cont.union_local_id
                                                               AND @P_Union_Contract_Id IS NOT NULL
                                                               AND @P_Union_Contract_Id = Un_cont.union_contract_id
                                                               AND Un_cont.is_deleted = 0
          INNER JOIN      Capspay.Em_Project_Employee proj_emp ON Tch.project_employee_id = Proj_emp.project_employee_id
                                                                  AND Proj_emp.is_deleted = 0
          INNER JOIN      Capspay.Em_Employee cl_emp ON Proj_emp.employee_id = Cl_emp.employee_id
                                                        AND Cl_emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON Ps.eor_employee_id = Emp.eor_employee_id
                                                         AND Ig.eor_id = Emp.eor_id
                                                         AND Emp.eor_employee_id = @P_Eor_Employee_Id
                                                         AND Emp.is_deleted = 0
          INNER JOIN      Capspay.Aa_Employee_Type emp_type ON Emp.employee_type_id = Emp_type.employee_type_id
                                                               AND Emp_type.is_deleted = 0
          WHERE           Ig.is_deleted = 0
                          AND Ig.invoice_group_id = @P_Invoice_Group_Id
                          AND Tcg.timecard_header_id = @P_Timecard_Header_Id
                          AND (@P_Union_Contract_Id IS NULL
                                OR @P_Union_Contract_Id = Un_cont.union_contract_id)
                          AND ((Emp.pay_frequency = 'D'
                                AND work_period_d = @P_Work_Period)
                                OR (Emp.pay_frequency = 'W'
                                    AND work_period_w = @P_Work_Period)
                                OR (Emp.pay_frequency = 'BW'
                                    AND work_period_bw = @P_Work_Period)
                                OR (Emp.pay_frequency = 'SM'
                                    AND work_period_sm = @P_Work_Period)
                                OR (Emp.pay_frequency = 'M'
                                    AND work_period_m = @P_Work_Period)
                                OR (Emp.pay_frequency = 'Q'
                                    AND work_period_q = @P_Work_Period)
                                OR (Emp.pay_frequency = 'SA'
                                    AND work_period_sa = @P_Work_Period)
                                OR (Emp.pay_frequency = 'A'
                                    AND work_period_a = @P_Work_Period)
                                OR (work_period_w = @P_Work_Period))
          GROUP           BY
            CASE
              WHEN Emp.pay_frequency = 'D' THEN
                work_period_d
              WHEN Emp.pay_frequency = 'W' THEN
                work_period_w
              WHEN Emp.pay_frequency = 'BW' THEN
                work_period_bw
              WHEN Emp.pay_frequency = 'SM' THEN
                work_period_sm
              WHEN Emp.pay_frequency = 'M' THEN
                work_period_m
              WHEN Emp.pay_frequency = 'Q' THEN
                work_period_q
              WHEN Emp.pay_frequency = 'SA' THEN
                work_period_sa
              WHEN Emp.pay_frequency = 'A' THEN
                work_period_a
              ELSE
                work_period_w
            END,
            Tcg.timecard_header_id
          UNION ALL
          SELECT          Tcg.timecard_header_id AS Idtimecardheader,
                          CASE
                            WHEN Emp.pay_frequency = 'D' THEN
                              work_period_d
                            WHEN Emp.pay_frequency = 'W' THEN
                              work_period_w
                            WHEN Emp.pay_frequency = 'BW' THEN
                              work_period_bw
                            WHEN Emp.pay_frequency = 'SM' THEN
                              work_period_sm
                            WHEN Emp.pay_frequency = 'M' THEN
                              work_period_m
                            WHEN Emp.pay_frequency = 'Q' THEN
                              work_period_q
                            WHEN Emp.pay_frequency = 'SA' THEN
                              work_period_sa
                            WHEN Emp.pay_frequency = 'A' THEN
                              work_period_a
                            ELSE
                              work_period_w
                          END AS Workperiod,
                          'Hours' AS Wagetype,
                          SUM(actual_work_hours) AS Periodamount
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
                                                     AND Ps.eor_employee_id = @P_Eor_Employee_Id
                                                     AND Ps.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                            AND Tch.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_adjustment_id = Tch.timecard_header_id
                                                                        AND isnull(Tcha.is_negative_adjustment, 0) = 0
                                                                        AND Tcha.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = Pb.batch_id
                                                 AND Pb.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Day tcd ON Tcd.timecard_header_id = Tch.timecard_header_id
                                                         AND Tcd.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                           AND (@P_Union_Local_Id IS NULL
                                                                 OR (COALESCE(Tcd.union_local_id, Tch.union_local_id) = @P_Union_Local_Id))
                                                           AND Tcg.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Union_Contract un_cont ON isnull(Tcd.contract_id, Tch.contract_id) = Un_cont.contract_id
                                                               AND isnull(Tcd.union_local_id, Tch.union_local_id) = Un_cont.union_local_id
                                                               AND @P_Union_Contract_Id IS NOT NULL
                                                               AND @P_Union_Contract_Id = Un_cont.union_contract_id
                                                               AND Un_cont.is_deleted = 0
          INNER JOIN      Capspay.Em_Project_Employee proj_emp ON Tch.project_employee_id = Proj_emp.project_employee_id
                                                                  AND Proj_emp.is_deleted = 0
          INNER JOIN      Capspay.Em_Employee cl_emp ON Proj_emp.employee_id = Cl_emp.employee_id
                                                        AND Cl_emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON Ps.eor_employee_id = Emp.eor_employee_id
                                                         AND Ig.eor_id = Emp.eor_id
                                                         AND Emp.eor_employee_id = @P_Eor_Employee_Id
                                                         AND Emp.is_deleted = 0
          INNER JOIN      Capspay.Aa_Employee_Type emp_type ON Emp.employee_type_id = Emp_type.employee_type_id
                                                               AND Emp_type.is_deleted = 0
          WHERE           Ig.is_deleted = 0
                          AND Ig.invoice_group_id = @P_Invoice_Group_Id
                          AND Tcg.timecard_header_id = @P_Timecard_Header_Id
                          AND (@P_Union_Contract_Id = 0
                                OR @P_Union_Contract_Id = Un_cont.union_contract_id)
                          AND ((Emp.pay_frequency = 'D'
                                AND work_period_d = @P_Work_Period)
                                OR (Emp.pay_frequency = 'W'
                                    AND work_period_w = @P_Work_Period)
                                OR (Emp.pay_frequency = 'BW'
                                    AND work_period_bw = @P_Work_Period)
                                OR (Emp.pay_frequency = 'SM'
                                    AND work_period_sm = @P_Work_Period)
                                OR (Emp.pay_frequency = 'M'
                                    AND work_period_m = @P_Work_Period)
                                OR (Emp.pay_frequency = 'Q'
                                    AND work_period_q = @P_Work_Period)
                                OR (Emp.pay_frequency = 'SA'
                                    AND work_period_sa = @P_Work_Period)
                                OR (Emp.pay_frequency = 'A'
                                    AND work_period_a = @P_Work_Period)
                                OR (work_period_w = @P_Work_Period))
          GROUP           BY
            CASE
              WHEN Emp.pay_frequency = 'D' THEN
                work_period_d
              WHEN Emp.pay_frequency = 'W' THEN
                work_period_w
              WHEN Emp.pay_frequency = 'BW' THEN
                work_period_bw
              WHEN Emp.pay_frequency = 'SM' THEN
                work_period_sm
              WHEN Emp.pay_frequency = 'M' THEN
                work_period_m
              WHEN Emp.pay_frequency = 'Q' THEN
                work_period_q
              WHEN Emp.pay_frequency = 'SA' THEN
                work_period_sa
              WHEN Emp.pay_frequency = 'A' THEN
                work_period_a
              ELSE
                work_period_w
            END,
            Tcg.timecard_header_id
          UNION ALL
          SELECT          Tcg.timecard_header_id AS Idtimecardheader,
                          CASE
                            WHEN Emp.pay_frequency = 'D' THEN
                              work_period_d
                            WHEN Emp.pay_frequency = 'W' THEN
                              work_period_w
                            WHEN Emp.pay_frequency = 'BW' THEN
                              work_period_bw
                            WHEN Emp.pay_frequency = 'SM' THEN
                              work_period_sm
                            WHEN Emp.pay_frequency = 'M' THEN
                              work_period_m
                            WHEN Emp.pay_frequency = 'Q' THEN
                              work_period_q
                            WHEN Emp.pay_frequency = 'SA' THEN
                              work_period_sa
                            WHEN Emp.pay_frequency = 'A' THEN
                              work_period_a
                            ELSE
                              work_period_w
                          END AS Workperiod,
                          'Hours 1X' AS Wagetype,
                          SUM(actual_work_hours) AS Periodamount
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
                                                     AND Ps.eor_employee_id = @P_Eor_Employee_Id
                                                     AND Ps.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                            AND Tch.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_adjustment_id = Tch.timecard_header_id
                                                                        AND isnull(Tcha.is_negative_adjustment, 0) = 0
                                                                        AND Tcha.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON Tch.batch_id = Pb.batch_id
                                                 AND Pb.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Day tcd ON Tcd.timecard_header_id = Tch.timecard_header_id
                                                         AND Tcd.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                           AND Tcd.timecard_day_id = Tcg.timecard_day_id
                                                           AND (@P_Union_Local_Id IS NULL
                                                                 OR (COALESCE(Tcd.union_local_id, Tch.union_local_id) = @P_Union_Local_Id))
                                                           AND Tcg.scale = 1.00
                                                           AND Tcg.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Union_Contract un_cont ON isnull(tcd.contract_id, Tch.contract_id) = Un_cont.contract_id
                                                               AND isnull(tcd.union_local_id, Tch.union_local_id) = Un_cont.union_local_id
                                                               AND @P_Union_Contract_Id IS NOT NULL
                                                               AND @P_Union_Contract_Id = Un_cont.union_contract_id
                                                               AND Un_cont.is_deleted = 0
          INNER JOIN      Capspay.Em_Project_Employee proj_emp ON Tch.project_employee_id = Proj_emp.project_employee_id
                                                                  AND Proj_emp.is_deleted = 0
          INNER JOIN      Capspay.Em_Employee cl_emp ON Proj_emp.employee_id = Cl_emp.employee_id
                                                        AND Cl_emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON Ps.eor_employee_id = Emp.eor_employee_id
                                                         AND Ig.eor_id = Emp.eor_id
                                                         AND Emp.eor_employee_id = @P_Eor_Employee_Id
                                                         AND Emp.is_deleted = 0
          INNER JOIN      Capspay.Aa_Employee_Type emp_type ON Emp.employee_type_id = Emp_type.employee_type_id
                                                               --  AND emp_type.employee_type = @Employee_Type  
                                                               AND Emp_type.is_deleted = 0
          WHERE           Ig.is_deleted = 0
                          AND Ig.invoice_group_id = @P_Invoice_Group_Id
                          AND Tcg.timecard_header_id = @P_Timecard_Header_Id
                          AND (@P_Union_Contract_Id IS NULL
                                OR @P_Union_Contract_Id = Un_cont.union_contract_id)
                          AND ((Emp.pay_frequency = 'D'
                                AND work_period_d = @P_Work_Period)
                                OR (Emp.pay_frequency = 'W'
                                    AND work_period_w = @P_Work_Period)
                                OR (Emp.pay_frequency = 'BW'
                                    AND work_period_bw = @P_Work_Period)
                                OR (Emp.pay_frequency = 'SM'
                                    AND work_period_sm = @P_Work_Period)
                                OR (Emp.pay_frequency = 'M'
                                    AND work_period_m = @P_Work_Period)
                                OR (Emp.pay_frequency = 'Q'
                                    AND work_period_q = @P_Work_Period)
                                OR (Emp.pay_frequency = 'SA'
                                    AND work_period_sa = @P_Work_Period)
                                OR (Emp.pay_frequency = 'A'
                                    AND work_period_a = @P_Work_Period)
                                OR (work_period_w = @P_Work_Period))
          GROUP           BY
            CASE
              WHEN Emp.pay_frequency = 'D' THEN
                work_period_d
              WHEN Emp.pay_frequency = 'W' THEN
                work_period_w
              WHEN Emp.pay_frequency = 'BW' THEN
                work_period_bw
              WHEN Emp.pay_frequency = 'SM' THEN
                work_period_sm
              WHEN Emp.pay_frequency = 'M' THEN
                work_period_m
              WHEN Emp.pay_frequency = 'Q' THEN
                work_period_q
              WHEN Emp.pay_frequency = 'SA' THEN
                work_period_sa
              WHEN Emp.pay_frequency = 'A' THEN
                work_period_a
              ELSE
                work_period_w
            END,
            Tcg.timecard_header_id
          UNION ALL
          SELECT          Tcg.timecard_header_id AS Idtimecardheader,
                          CASE
                            WHEN Emp.pay_frequency = 'D' THEN
                              work_period_d
                            WHEN Emp.pay_frequency = 'W' THEN
                              work_period_w
                            WHEN Emp.pay_frequency = 'BW' THEN
                              work_period_bw
                            WHEN Emp.pay_frequency = 'SM' THEN
                              work_period_sm
                            WHEN Emp.pay_frequency = 'M' THEN
                              work_period_m
                            WHEN Emp.pay_frequency = 'Q' THEN
                              work_period_q
                            WHEN Emp.pay_frequency = 'SA' THEN
                              work_period_sa
                            WHEN Emp.pay_frequency = 'A' THEN
                              work_period_a
                            ELSE
                              work_period_w
                          END AS Workperiod,
                          'Pensionable Gross' AS Wagetype,
                          SUM(CASE
                                WHEN Tcg.is_pensionable = 1 THEN
                                  Tcg.g_gross
                                ELSE
                                  0
                              END) AS Periodamount
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
                                                     AND Ps.eor_employee_id = @P_Eor_Employee_Id
                                                     AND Ps.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                            AND Tch.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_adjustment_id = Tch.timecard_header_id
                                                                        AND isnull(Tcha.is_negative_adjustment, 0) = 0
                                                                        AND Tcha.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON Tch.batch_id = Pb.batch_id
                                                 AND Tch.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Day tcd ON Tcd.timecard_header_id = Tch.timecard_header_id
                                                         AND Tcd.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                           AND (@P_Union_Local_Id IS NULL
                                                                 OR (COALESCE(Tcd.union_local_id, Tch.union_local_id) = @P_Union_Local_Id))
                                                           AND Tcg.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Union_Contract Un_cont ON isnull(Tcd.contract_id, Tch.contract_id) = Un_cont.contract_id
                                                               AND isnull(Tcd.union_local_id, Tch.union_local_id) = Un_cont.union_local_id
                                                               AND @P_Union_Contract_Id IS NOT NULL
                                                               AND @P_Union_Contract_Id = Un_cont.union_contract_id
                                                               AND Un_cont.is_deleted = 0
          INNER JOIN      Capspay.Em_Project_Employee Proj_emp ON Tch.project_employee_id = Proj_emp.project_employee_id
                                                                  AND Proj_emp.is_deleted = 0
          INNER JOIN      Capspay.Em_Employee Cl_emp ON Proj_emp.employee_id = Cl_emp.employee_id
                                                        AND Cl_emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee Emp ON Ps.eor_employee_id = Emp.eor_employee_id
                                                         AND Ig.eor_id = Emp.eor_id
                                                         AND Emp.eor_employee_id = @P_Eor_Employee_Id
                                                         AND Emp.is_deleted = 0
          INNER JOIN      Capspay.Aa_Employee_Type Emp_type ON Emp.employee_type_id = Emp_type.employee_type_id
                                                               --  AND emp_type.employee_type = @Employee_Type  
                                                               AND Emp_type.is_deleted = 0
          WHERE           Ig.is_deleted = 0
                          AND Ig.invoice_group_id = @P_Invoice_Group_Id
                          AND Tcg.timecard_header_id = @P_Timecard_Header_Id
                          AND (@P_Union_Contract_Id IS NULL
                                OR @P_Union_Contract_Id = Un_cont.union_contract_id)
                          AND ((Emp.pay_frequency = 'D'
                                AND work_period_d = @P_Work_Period)
                                OR (Emp.pay_frequency = 'W'
                                    AND work_period_w = @P_Work_Period)
                                OR (Emp.pay_frequency = 'BW'
                                    AND work_period_bw = @P_Work_Period)
                                OR (Emp.pay_frequency = 'SM'
                                    AND work_period_sm = @P_Work_Period)
                                OR (Emp.pay_frequency = 'M'
                                    AND work_period_m = @P_Work_Period)
                                OR (Emp.pay_frequency = 'Q'
                                    AND work_period_q = @P_Work_Period)
                                OR (Emp.pay_frequency = 'SA'
                                    AND work_period_sa = @P_Work_Period)
                                OR (Emp.pay_frequency = 'A'
                                    AND work_period_a = @P_Work_Period)
                                OR (work_period_w = @P_Work_Period))
          GROUP           BY
            CASE
              WHEN Emp.pay_frequency = 'D' THEN
                work_period_d
              WHEN Emp.pay_frequency = 'W' THEN
                work_period_w
              WHEN Emp.pay_frequency = 'BW' THEN
                work_period_bw
              WHEN Emp.pay_frequency = 'SM' THEN
                work_period_sm
              WHEN Emp.pay_frequency = 'M' THEN
                work_period_m
              WHEN Emp.pay_frequency = 'Q' THEN
                work_period_q
              WHEN Emp.pay_frequency = 'SA' THEN
                work_period_sa
              WHEN Emp.pay_frequency = 'A' THEN
                work_period_a
              ELSE
                work_period_w
            END,
            Tcg.timecard_header_id
          UNION ALL
          SELECT          Tcg.timecard_header_id AS Idtimecardheader,
                          CASE
                            WHEN Emp.pay_frequency = 'D' THEN
                              work_period_d
                            WHEN Emp.pay_frequency = 'W' THEN
                              work_period_w
                            WHEN Emp.pay_frequency = 'BW' THEN
                              work_period_bw
                            WHEN Emp.pay_frequency = 'SM' THEN
                              work_period_sm
                            WHEN Emp.pay_frequency = 'M' THEN
                              work_period_m
                            WHEN Emp.pay_frequency = 'Q' THEN
                              work_period_q
                            WHEN Emp.pay_frequency = 'SA' THEN
                              work_period_sa
                            WHEN Emp.pay_frequency = 'A' THEN
                              work_period_a
                            ELSE
                              work_period_w
                          END AS Workperiod,
                          'Scale Gross' AS Wagetype,
                          --  SUM(tcg.hourly_scale_rate * tcg.pay_units * tcg.scale) AS periodAmount
                          CASE
                            WHEN COALESCE(SUM(Tcg.hourly_scale_rate), 0.00) > 0 THEN
                              SUM(CONVERT(DECIMAL(18, 2), ROUND(COALESCE(Tcg.hourly_scale_rate, 0.00) * Tcg.g_hours * Tcg.scale, 2)))
                            ELSE
                              SUM(CONVERT(DECIMAL(18, 2), ROUND(COALESCE(Tcg.benefit_hourly_scale_rate, 0.00) * Tcg.g_hours * Tcg.scale, 2)))
                          END AS Periodamount
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
                                                     AND Ps.eor_employee_id = @P_Eor_Employee_Id
                                                     AND Ps.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                            AND Tch.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Day tcd ON Tcd.timecard_header_id = Tch.timecard_header_id
                                                         AND Tcd.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_adjustment_id = Tch.timecard_header_id
                                                                        AND isnull(Tcha.is_negative_adjustment, 0) = 0
                                                                        AND Tcha.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON Tch.batch_id = Pb.batch_id
                                                 AND Pb.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON Tch.timecard_header_id = Tch.timecard_header_id
                                                           AND Tcd.timecard_day_id = Tcg.timecard_day_id
                                                           AND Tcg.is_feesable = 1
                                                           AND (@P_Union_Local_Id IS NULL
                                                                 OR (COALESCE(Tcd.union_local_id, Tch.union_local_id) = @P_Union_Local_Id))
                                                           AND Tcg.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Union_Contract un_cont ON isnull(Tcd.contract_id, Tch.contract_id) = Un_cont.contract_id
                                                               AND isnull(Tcd.union_local_id, Tch.union_local_id) = Un_cont.union_local_id
                                                               AND @P_Union_Contract_Id IS NOT NULL
                                                               AND @P_Union_Contract_Id = Un_cont.union_contract_id
                                                               AND Un_cont.is_deleted = 0
          INNER JOIN      Capspay.Em_Project_Employee proj_emp ON Tch.project_employee_id = Proj_emp.project_employee_id
                                                                  AND Proj_emp.is_deleted = 0
          INNER JOIN      Capspay.Em_Employee cl_emp ON Proj_emp.employee_id = Cl_emp.employee_id
                                                        AND Cl_emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON Ps.eor_employee_id = Emp.eor_employee_id
                                                         AND Ig.eor_id = Emp.eor_id
                                                         AND Emp.eor_employee_id = @P_Eor_Employee_Id
                                                         AND Emp.is_deleted = 0
          INNER JOIN      Capspay.Aa_Employee_Type emp_type ON Emp.employee_type_id = Emp_type.employee_type_id
                                                               AND Emp_type.is_deleted = 0
          WHERE           Ig.is_deleted = 0
                          AND Ig.invoice_group_id = @P_Invoice_Group_Id
                          AND Tcg.timecard_header_id = @P_Timecard_Header_Id
                          AND (@P_Union_Contract_Id IS NULL
                                OR @P_Union_Contract_Id = Un_cont.union_contract_id)
                          AND (Tcg.is_vacationable != 1
                               AND Tcg.is_holidayable != 1)
                          AND ((Emp.pay_frequency = 'D'
                                AND work_period_d = @P_Work_Period)
                                OR (Emp.pay_frequency = 'W'
                                    AND work_period_w = @P_Work_Period)
                                OR (Emp.pay_frequency = 'BW'
                                    AND work_period_bw = @P_Work_Period)
                                OR (Emp.pay_frequency = 'SM'
                                    AND work_period_sm = @P_Work_Period)
                                OR (Emp.pay_frequency = 'M'
                                    AND work_period_m = @P_Work_Period)
                                OR (Emp.pay_frequency = 'Q'
                                    AND work_period_q = @P_Work_Period)
                                OR (Emp.pay_frequency = 'SA'
                                    AND work_period_sa = @P_Work_Period)
                                OR (Emp.pay_frequency = 'A'
                                    AND work_period_a = @P_Work_Period)
                                OR (work_period_w = @P_Work_Period))
          GROUP           BY
            CASE
              WHEN Emp.pay_frequency = 'D' THEN
                work_period_d
              WHEN Emp.pay_frequency = 'W' THEN
                work_period_w
              WHEN Emp.pay_frequency = 'BW' THEN
                work_period_bw
              WHEN Emp.pay_frequency = 'SM' THEN
                work_period_sm
              WHEN Emp.pay_frequency = 'M' THEN
                work_period_m
              WHEN Emp.pay_frequency = 'Q' THEN
                work_period_q
              WHEN Emp.pay_frequency = 'SA' THEN
                work_period_sa
              WHEN Emp.pay_frequency = 'A' THEN
                work_period_a
              ELSE
                work_period_w
            END,
            Tcg.timecard_header_id
          UNION ALL
          SELECT          Tcg.timecard_header_id AS Idtimecardheader,
                          CASE
                            WHEN Emp.pay_frequency = 'D' THEN
                              work_period_d
                            WHEN Emp.pay_frequency = 'W' THEN
                              work_period_w
                            WHEN Emp.pay_frequency = 'BW' THEN
                              work_period_bw
                            WHEN Emp.pay_frequency = 'SM' THEN
                              work_period_sm
                            WHEN Emp.pay_frequency = 'M' THEN
                              work_period_m
                            WHEN Emp.pay_frequency = 'Q' THEN
                              work_period_q
                            WHEN Emp.pay_frequency = 'SA' THEN
                              work_period_sa
                            WHEN Emp.pay_frequency = 'A' THEN
                              work_period_a
                            ELSE
                              work_period_w
                          END AS Workperiod,
                          'Vac' AS Wagetype,
                          SUM(tcg.g_gross) AS Periodamount
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
                                                     AND Ps.eor_employee_id = @P_Eor_Employee_Id
                                                     AND Ps.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                            AND Tch.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_adjustment_id = Tch.timecard_header_id
                                                                        AND isnull(Tcha.is_negative_adjustment, 0) = 0
                                                                        AND Tcha.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON Tch.batch_id = Pb.batch_id
                                                 AND Pb.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Day tcd ON Tcd.timecard_header_id = Tch.timecard_header_id
                                                         AND Tcd.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                           AND Tcd.timecard_day_id = Tcg.timecard_day_id
                                                           AND (@P_Union_Local_Id IS NULL
                                                                 OR (COALESCE(Tcd.union_local_id, Tch.union_local_id) = @P_Union_Local_Id))
                                                           AND (Tcg.is_vacationable = 1)
                                                           AND Tcg.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Union_Contract un_cont ON isnull(Tcd.contract_id, Tch.contract_id) = Un_cont.contract_id
                                                               AND isnull(Tcd.union_local_id, Tch.union_local_id) = Un_cont.union_local_id
                                                               AND @P_Union_Contract_Id IS NOT NULL
                                                               AND @P_Union_Contract_Id = Un_cont.union_contract_id
                                                               AND Un_cont.is_deleted = 0
          INNER JOIN      Capspay.Em_Project_Employee proj_emp ON Tch.project_employee_id = Proj_emp.project_employee_id
                                                                  AND Proj_emp.is_deleted = 0
          INNER JOIN      Capspay.Em_Employee cl_emp ON Proj_emp.employee_id = Cl_emp.employee_id
                                                        AND Cl_emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON Ps.eor_employee_id = Emp.eor_employee_id
                                                         AND Ig.eor_id = Emp.eor_id
                                                         AND Emp.eor_employee_id = @P_Eor_Employee_Id
                                                         AND Emp.is_deleted = 0
          INNER JOIN      Capspay.Aa_Employee_Type emp_type ON Emp.employee_type_id = Emp_type.employee_type_id
                                                               AND Emp_type.is_deleted = 0
          WHERE           Ig.is_deleted = 0
                          AND Ig.invoice_group_id = @P_Invoice_Group_Id
                          AND Tcg.timecard_header_id = @P_Timecard_Header_Id
                          AND (@P_Union_Contract_Id = 0
                                OR @P_Union_Contract_Id = Un_cont.union_contract_id)
                          AND ((Emp.pay_frequency = 'D'
                                AND work_period_d = @P_Work_Period)
                                OR (Emp.pay_frequency = 'W'
                                    AND work_period_w = @P_Work_Period)
                                OR (Emp.pay_frequency = 'BW'
                                    AND work_period_bw = @P_Work_Period)
                                OR (Emp.pay_frequency = 'SM'
                                    AND work_period_sm = @P_Work_Period)
                                OR (Emp.pay_frequency = 'M'
                                    AND work_period_m = @P_Work_Period)
                                OR (Emp.pay_frequency = 'Q'
                                    AND work_period_q = @P_Work_Period)
                                OR (Emp.pay_frequency = 'SA'
                                    AND work_period_sa = @P_Work_Period)
                                OR (Emp.pay_frequency = 'A'
                                    AND work_period_a = @P_Work_Period)
                                OR (work_period_w = @P_Work_Period))
          GROUP           BY
            CASE
              WHEN Emp.pay_frequency = 'D' THEN
                work_period_d
              WHEN Emp.pay_frequency = 'W' THEN
                work_period_w
              WHEN Emp.pay_frequency = 'BW' THEN
                work_period_bw
              WHEN Emp.pay_frequency = 'SM' THEN
                work_period_sm
              WHEN Emp.pay_frequency = 'M' THEN
                work_period_m
              WHEN Emp.pay_frequency = 'Q' THEN
                work_period_q
              WHEN Emp.pay_frequency = 'SA' THEN
                work_period_sa
              WHEN Emp.pay_frequency = 'A' THEN
                work_period_a
              ELSE
                work_period_w
            END,
            Tcg.timecard_header_id
          UNION ALL
          SELECT          Tcg.timecard_header_id AS Idtimecardheader,
                          CASE
                            WHEN Emp.pay_frequency = 'D' THEN
                              work_period_d
                            WHEN Emp.pay_frequency = 'W' THEN
                              work_period_w
                            WHEN Emp.pay_frequency = 'BW' THEN
                              work_period_bw
                            WHEN Emp.pay_frequency = 'SM' THEN
                              work_period_sm
                            WHEN Emp.pay_frequency = 'M' THEN
                              work_period_m
                            WHEN Emp.pay_frequency = 'Q' THEN
                              work_period_q
                            WHEN Emp.pay_frequency = 'SA' THEN
                              work_period_sa
                            WHEN Emp.pay_frequency = 'A' THEN
                              work_period_a
                            ELSE
                              work_period_w
                          END AS Workperiod,
                          'Hol' AS Wagetype,
                          SUM(tcg.g_gross) AS Periodamount
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
                                                     AND Ps.eor_employee_id = @P_Eor_Employee_Id
                                                     AND Ps.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                            AND Tch.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_adjustment_id = Tch.timecard_header_id
                                                                        AND isnull(Tcha.is_negative_adjustment, 0) = 0
                                                                        AND Tcha.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON Tch.batch_id = Pb.batch_id
                                                 AND Tch.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Day tcd ON Tcd.timecard_header_id = Tch.timecard_header_id
                                                         AND Tcd.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                           AND Tcd.timecard_day_id = Tcg.timecard_day_id
                                                           AND (@P_Union_Local_Id IS NULL
                                                                 OR (COALESCE(Tcd.union_local_id, Tch.union_local_id) = @P_Union_Local_Id))
                                                           AND (Tcg.is_holidayable = 1)
                                                           AND Tcg.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Union_Contract un_cont ON isnull(Tcd.contract_id, Tch.contract_id) = Un_cont.contract_id
                                                               AND isnull(Tcd.union_local_id, Tch.union_local_id) = Un_cont.union_local_id
                                                               AND @P_Union_Contract_Id IS NOT NULL
                                                               AND @P_Union_Contract_Id = Un_cont.union_contract_id
                                                               AND Un_cont.is_deleted = 0
          INNER JOIN      Capspay.Em_Project_Employee proj_emp ON Tch.project_employee_id = Proj_emp.project_employee_id
                                                                  AND Proj_emp.is_deleted = 0
          INNER JOIN      Capspay.Em_Employee cl_emp ON Proj_emp.employee_id = Cl_emp.employee_id
                                                        AND Cl_emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON Ps.eor_employee_id = Emp.eor_employee_id
                                                         AND Ig.eor_id = Emp.eor_id
                                                         AND Emp.eor_employee_id = @P_Eor_Employee_Id
                                                         AND Emp.is_deleted = 0
          INNER JOIN      Capspay.Aa_Employee_Type emp_type ON Emp.employee_type_id = Emp_type.employee_type_id
                                                               AND Emp_type.is_deleted = 0
          WHERE           Ig.is_deleted = 0
                          AND Ig.invoice_group_id = @P_Invoice_Group_Id
                          AND Tcg.timecard_header_id = @P_Timecard_Header_Id
                          AND (@P_Union_Contract_Id = 0
                                OR @P_Union_Contract_Id = Un_cont.union_contract_id)
                          AND ((Emp.pay_frequency = 'D'
                                AND work_period_d = @P_Work_Period)
                                OR (Emp.pay_frequency = 'W'
                                    AND work_period_w = @P_Work_Period)
                                OR (Emp.pay_frequency = 'BW'
                                    AND work_period_bw = @P_Work_Period)
                                OR (Emp.pay_frequency = 'SM'
                                    AND work_period_sm = @P_Work_Period)
                                OR (Emp.pay_frequency = 'M'
                                    AND work_period_m = @P_Work_Period)
                                OR (Emp.pay_frequency = 'Q'
                                    AND work_period_q = @P_Work_Period)
                                OR (Emp.pay_frequency = 'SA'
                                    AND work_period_sa = @P_Work_Period)
                                OR (Emp.pay_frequency = 'A'
                                    AND work_period_a = @P_Work_Period)
                                OR (work_period_w = @P_Work_Period))
          GROUP           BY
            CASE
              WHEN Emp.pay_frequency = 'D' THEN
                work_period_d
              WHEN Emp.pay_frequency = 'W' THEN
                work_period_w
              WHEN Emp.pay_frequency = 'BW' THEN
                work_period_bw
              WHEN Emp.pay_frequency = 'SM' THEN
                work_period_sm
              WHEN Emp.pay_frequency = 'M' THEN
                work_period_m
              WHEN Emp.pay_frequency = 'Q' THEN
                work_period_q
              WHEN Emp.pay_frequency = 'SA' THEN
                work_period_sa
              WHEN Emp.pay_frequency = 'A' THEN
                work_period_a
              ELSE
                work_period_w
            END,
            Tcg.timecard_header_id
          UNION ALL
          SELECT          Tcg.timecard_header_id AS Idtimecardheader,
                          CASE
                            WHEN Emp.pay_frequency = 'D' THEN
                              work_period_d
                            WHEN Emp.pay_frequency = 'W' THEN
                              work_period_w
                            WHEN Emp.pay_frequency = 'BW' THEN
                              work_period_bw
                            WHEN Emp.pay_frequency = 'SM' THEN
                              work_period_sm
                            WHEN Emp.pay_frequency = 'M' THEN
                              work_period_m
                            WHEN Emp.pay_frequency = 'Q' THEN
                              work_period_q
                            WHEN Emp.pay_frequency = 'SA' THEN
                              work_period_sa
                            WHEN Emp.pay_frequency = 'A' THEN
                              work_period_a
                            ELSE
                              work_period_w
                          END AS Workperiod,
                          'Days' AS Wagetype,
                          COUNT(DISTINCT Tcg.timecard_day_id) AS Periodamount
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
                                                     AND Ps.eor_employee_id = @P_Eor_Employee_Id
                                                     AND Ps.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                            AND Tch.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_adjustment_id = Tch.timecard_header_id
                                                                        AND isnull(Tcha.is_negative_adjustment, 0) = 0
                                                                        AND Tcha.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON Tch.batch_id = Pb.batch_id
                                                 AND Pb.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Day tcd ON Tcd.timecard_header_id = Tch.timecard_header_id
                                                         AND Tcd.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                           AND Tcd.timecard_day_id = Tcg.timecard_day_id
                                                           AND (@P_Union_Local_Id IS NULL
                                                                 OR (COALESCE(Tcd.union_local_id, Tch.union_local_id) = @P_Union_Local_Id))
                                                           AND Tcg.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Union_Contract un_cont ON isnull(Tcd.contract_id, Tch.contract_id) = Un_cont.contract_id
                                                               AND isnull(Tcd.union_local_id, Tch.union_local_id) = Un_cont.union_local_id
                                                               AND @P_Union_Contract_Id IS NOT NULL
                                                               AND @P_Union_Contract_Id = Un_cont.union_contract_id
                                                               AND Un_cont.is_deleted = 0
          INNER JOIN      Capspay.Em_Project_Employee proj_emp ON Tch.project_employee_id = Proj_emp.project_employee_id
                                                                  AND Proj_emp.is_deleted = 0
          INNER JOIN      Capspay.Em_Employee cl_emp ON Proj_emp.employee_id = Cl_emp.employee_id
                                                        AND Cl_emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON Ps.eor_employee_id = Emp.eor_employee_id
                                                         AND Ig.eor_id = Emp.eor_id
                                                         AND Emp.eor_employee_id = @P_Eor_Employee_Id
                                                         AND Emp.is_deleted = 0
          INNER JOIN      Capspay.Aa_Employee_Type emp_type ON Emp.employee_type_id = Emp_type.employee_type_id
                                                               --  AND emp_type.employee_type = @Employee_Type  
                                                               AND Emp_type.is_deleted = 0
          WHERE           Ig.is_deleted = 0
                          AND Ig.invoice_group_id = @P_Invoice_Group_Id
                          AND Tcg.timecard_header_id = @P_Timecard_Header_Id
                          AND (@P_Union_Contract_Id IS NULL
                                OR @P_Union_Contract_Id = Un_cont.union_contract_id)
                          AND ((Emp.pay_frequency = 'D'
                                AND work_period_d = @P_Work_Period)
                                OR (Emp.pay_frequency = 'W'
                                    AND work_period_w = @P_Work_Period)
                                OR (Emp.pay_frequency = 'BW'
                                    AND work_period_bw = @P_Work_Period)
                                OR (Emp.pay_frequency = 'SM'
                                    AND work_period_sm = @P_Work_Period)
                                OR (Emp.pay_frequency = 'M'
                                    AND work_period_m = @P_Work_Period)
                                OR (Emp.pay_frequency = 'Q'
                                    AND work_period_q = @P_Work_Period)
                                OR (Emp.pay_frequency = 'SA'
                                    AND work_period_sa = @P_Work_Period)
                                OR (Emp.pay_frequency = 'A'
                                    AND work_period_a = @P_Work_Period)
                                OR (work_period_w = @P_Work_Period))
          GROUP           BY
            CASE
              WHEN Emp.pay_frequency = 'D' THEN
                work_period_d
              WHEN Emp.pay_frequency = 'W' THEN
                work_period_w
              WHEN Emp.pay_frequency = 'BW' THEN
                work_period_bw
              WHEN Emp.pay_frequency = 'SM' THEN
                work_period_sm
              WHEN Emp.pay_frequency = 'M' THEN
                work_period_m
              WHEN Emp.pay_frequency = 'Q' THEN
                work_period_q
              WHEN Emp.pay_frequency = 'SA' THEN
                work_period_sa
              WHEN Emp.pay_frequency = 'A' THEN
                work_period_a
              ELSE
                work_period_w
            END,
            Tcg.timecard_header_id
          ORDER           BY
            workperiod,
            wagetype
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

Go 
