CREATE PROCEDURE [CapsPay].[usp_get_non_symmetry_flat_taxes] @P_Invoice_Group_Id BIGINT,
                                                             @P_Eor_Employee_Id  INT,
                                                             @P_Is_Eor           BIT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      BEGIN TRY
          IF @P_Invoice_Group_Id IS NULL
            RETURN;

          IF OBJECT_ID('tempdb..#tmp_billing_cap') IS NOT NULL
            DROP TABLE #tmp_billing_cap

          IF OBJECT_ID('tempdb..#tmp_billing_old_data') IS NOT NULL
            DROP TABLE #tmp_billing_old_data

          IF OBJECT_ID('tempdb..#tmp_billing_tax_min_data') IS NOT NULL
            DROP TABLE #tmp_billing_tax_min_data

          IF OBJECT_ID('tempdb..#tmp_billing_final_data') IS NOT NULL
            DROP TABLE #tmp_billing_final_data

          IF OBJECT_ID('tempdb..#tmp_eor_cap') IS NOT NULL
            DROP TABLE #tmp_eor_cap

          IF OBJECT_ID('tempdb..#tmp_eor_old_data') IS NOT NULL
            DROP TABLE #tmp_eor_old_data

          IF OBJECT_ID('tempdb..#tmp_eor_tax_min_data') IS NOT NULL
            DROP TABLE #tmp_eor_tax_min_data

          IF OBJECT_ID('tempdb..#tmp_eor_final_data') IS NOT NULL
            DROP TABLE #tmp_eor_final_data

          IF ISNULL(@P_Is_Eor, 0) = 0
            BEGIN
                -- Billing Taxes
                SELECT DISTINCT
                       ps.eor_employee_id,
                       tx.tax_type_id,
                       sym.tax_non_symmetry_id AS nonSymmetryId,
                       tch.start_of_week,
                       SUM(tx.amount) AS amount
                INTO   #tmp_billing_old_data
                FROM   CapsPay.Tc_Timecard_Billing_Tax tx
                JOIN   CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tx.timecard_header_id
                                                         AND tch.is_deleted = 0
                JOIN   CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                  AND ps.is_deleted = 0
                JOIN   CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                      AND ig.is_deleted = 0
                JOIN   CapsPay.Ps_Pay_Sheet sheet ON sheet.eor_employee_id = ps.eor_employee_id
                                                     AND sheet.is_deleted = 0
                JOIN   CapsPay.Pr_Tax_Non_Symmetry sym ON sym.tax_type_id = tx.tax_type_id
                                                          AND sym.is_deleted = 0
                JOIN   CapsPay.Tc_Timecard_Header cur_tch ON cur_tch.start_of_week = tch.start_of_week
                                                             AND cur_tch.eor_employee_id = tch.eor_employee_id
                                                             AND cur_tch.is_deleted = 0
                                                             AND cur_tch.pay_sheet_id = ps.pay_sheet_id
                WHERE  tx.is_deleted = 0
                       AND ig.is_checks_printed = 1
                       AND ps.invoice_group_id != @P_Invoice_Group_Id
                       AND sheet.invoice_group_id = @P_Invoice_Group_Id
                       AND ps.eor_employee_id = @P_Eor_Employee_Id
                       AND sym.state IS NOT NULL
                       AND sym.calc_by = 'F'
                GROUP  BY
                  ps.eor_employee_id,
                  tx.tax_type_id,
                  sym.tax_non_symmetry_id,
                  tch.start_of_week;

                SELECT old.*,
                       flat_cap_d,
                       flat_cap_w,
                       flat_cap_bw,
                       flat_cap_sm,
                       flat_cap_m,
                       flat_cap_q,
                       flat_cap_sa,
                       flat_cap_a
                INTO   #tmp_billing_cap
                FROM   #tmp_billing_old_data old
                JOIN   CapsPay.Pr_Tax_Non_Symmetry sym ON sym.tax_non_symmetry_id = old.nonsymmetryid
                                                          AND sym.is_deleted = 0;

                WITH cte (tax_type_id, eor_employee_id, start_of_week, flat_cap_d, flat_cap_w, flat_cap_bw, flat_cap_sm, flat_cap_m, flat_cap_q, flat_cap_sa, flat_cap_a)
                     AS (SELECT tax_type_id,
                                eor_employee_id,
                                start_of_week,
                                flat_cap_d,
                                flat_cap_w,
                                flat_cap_bw,
                                flat_cap_sm,
                                flat_cap_m,
                                flat_cap_q,
                                flat_cap_sa,
                                flat_cap_a
                         FROM   #tmp_billing_cap)
                SELECT DISTINCT
                       cte.tax_type_id,
                       cte.eor_employee_id,
                       cte.start_of_week,
                       mincapamount
                INTO   #tmp_billing_tax_min_data
                FROM   cte
                JOIN   (SELECT tax_type_id,
                               MIN(amount) AS minCapAmount
                        FROM   cte
                               UNPIVOT (Amount
                                       FOR AmountCol IN (flat_cap_d,
                                                         flat_cap_w,
                                                         flat_cap_bw,
                                                         flat_cap_sm,
                                                         flat_cap_m,
                                                         flat_cap_q,
                                                         flat_cap_sa,
                                                         flat_cap_a)) AS unpvt
                        WHERE  amount > 0
                        GROUP  BY
                         tax_type_id) AS minValues ON cte.tax_type_id = minValues.tax_type_id

                SELECT cur.start_of_week AS startOfWeek,
                       cur.eor_employee_id AS eorEmployeeId,
                       cur.tax_type_id AS taxTypeId,
                       IIF(tmp.mincapamount > 0
                           AND old.amount >= tmp.mincapamount, 0, (tmp.mincapamount - old.amount)) AS amount
                INTO   #tmp_billing_final_data
                FROM   #tmp_billing_old_data old
                JOIN   #tmp_billing_cap cur ON cur.tax_type_id = old.tax_type_id
                                               AND cur.start_of_week = old.start_of_week
                                               AND cur.eor_employee_id = old.eor_employee_id
                JOIN   #tmp_billing_tax_min_data tmp ON tmp.tax_type_id = cur.tax_type_id
                                                        AND tmp.eor_employee_id = cur.eor_employee_id
                                                        AND tmp.start_of_week = cur.start_of_week

                SELECT *
                FROM   #tmp_billing_final_data
            END
          ELSE
            BEGIN
                -- Eor Taxes
                SELECT DISTINCT
                       ps.eor_employee_id,
                       tx.tax_type_id,
                       sym.tax_non_symmetry_id AS nonSymmetryId,
                       tch.start_of_week,
                       SUM(tx.amount) AS amount
                INTO   #tmp_eor_old_data
                FROM   CapsPay.Ps_Eor_Tax tx
                JOIN   CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tx.timecard_header_id
                                                         AND tch.is_deleted = 0
                JOIN   CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                  AND ps.is_deleted = 0
                JOIN   CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                      AND ig.is_deleted = 0
                JOIN   CapsPay.Ps_Pay_Sheet sheet ON sheet.eor_employee_id = ps.eor_employee_id
                                                     AND sheet.is_deleted = 0
                JOIN   CapsPay.Pr_Tax_Non_Symmetry sym ON sym.tax_type_id = tx.tax_type_id
                                                          AND sym.is_deleted = 0
                JOIN   CapsPay.Tc_Timecard_Header cur_tch ON cur_tch.start_of_week = tch.start_of_week
                                                             AND cur_tch.eor_employee_id = tch.eor_employee_id
                                                             AND cur_tch.is_deleted = 0
                                                             AND cur_tch.pay_sheet_id = ps.pay_sheet_id
                WHERE  tx.is_deleted = 0
                       AND ig.is_checks_printed = 1
                       AND ps.invoice_group_id != 487367
                       AND sheet.invoice_group_id = 487367
                       AND ps.eor_employee_id = 1699951
                       AND sym.state IS NOT NULL
                       AND sym.calc_by = 'F'
                GROUP  BY
                  ps.eor_employee_id,
                  tx.tax_type_id,
                  sym.tax_non_symmetry_id,
                  tch.start_of_week;

                SELECT old.*,
                       flat_cap_d,
                       flat_cap_w,
                       flat_cap_bw,
                       flat_cap_sm,
                       flat_cap_m,
                       flat_cap_q,
                       flat_cap_sa,
                       flat_cap_a
                INTO   #tmp_eor_cap
                FROM   #tmp_eor_old_data old
                JOIN   CapsPay.Pr_Tax_Non_Symmetry sym ON sym.tax_non_symmetry_id = old.nonsymmetryid
                                                          AND sym.is_deleted = 0;

                WITH cte (tax_type_id, eor_employee_id, start_of_week, flat_cap_d, flat_cap_w, flat_cap_bw, flat_cap_sm, flat_cap_m, flat_cap_q, flat_cap_sa, flat_cap_a)
                     AS (SELECT tax_type_id,
                                eor_employee_id,
                                start_of_week,
                                flat_cap_d,
                                flat_cap_w,
                                flat_cap_bw,
                                flat_cap_sm,
                                flat_cap_m,
                                flat_cap_q,
                                flat_cap_sa,
                                flat_cap_a
                         FROM   #tmp_eor_cap)
                SELECT DISTINCT
                       cte.tax_type_id,
                       cte.eor_employee_id,
                       cte.start_of_week,
                       mincapamount
                INTO   #tmp_eor_tax_min_data
                FROM   cte
                JOIN   (SELECT tax_type_id,
                               MIN(amount) AS minCapAmount
                        FROM   cte
                               UNPIVOT (Amount
                                       FOR AmountCol IN (flat_cap_d,
                                                         flat_cap_w,
                                                         flat_cap_bw,
                                                         flat_cap_sm,
                                                         flat_cap_m,
                                                         flat_cap_q,
                                                         flat_cap_sa,
                                                         flat_cap_a)) AS unpvt
                        WHERE  amount > 0
                        GROUP  BY
                         tax_type_id) AS minValues ON cte.tax_type_id = minValues.tax_type_id

                SELECT cur.start_of_week AS startOfWeek,
                       cur.eor_employee_id AS eorEmployeeId,
                       cur.tax_type_id AS taxTypeId,
                       IIF(tmp.mincapamount > 0
                           AND old.amount >= tmp.mincapamount, 0, (tmp.mincapamount - old.amount)) AS amount
                INTO   #tmp_eor_final_data
                FROM   #tmp_eor_old_data old
                JOIN   #tmp_eor_cap cur ON cur.tax_type_id = old.tax_type_id
                                           AND cur.start_of_week = old.start_of_week
                                           AND cur.eor_employee_id = old.eor_employee_id
                JOIN   #tmp_eor_tax_min_data tmp ON tmp.tax_type_id = cur.tax_type_id
                                                    AND tmp.eor_employee_id = cur.eor_employee_id
                                                    AND tmp.start_of_week = cur.start_of_week

                SELECT *
                FROM   #tmp_eor_final_data
            END

          IF OBJECT_ID('tempdb..#tmp_billing_cap') IS NOT NULL
            DROP TABLE #tmp_billing_cap

          IF OBJECT_ID('tempdb..#tmp_billing_old_data') IS NOT NULL
            DROP TABLE #tmp_billing_old_data

          IF OBJECT_ID('tempdb..#tmp_billing_tax_min_data') IS NOT NULL
            DROP TABLE #tmp_billing_tax_min_data

          IF OBJECT_ID('tempdb..#tmp_billing_final_data') IS NOT NULL
            DROP TABLE #tmp_billing_final_data

          IF OBJECT_ID('tempdb..#tmp_eor_cap') IS NOT NULL
            DROP TABLE #tmp_eor_cap

          IF OBJECT_ID('tempdb..#tmp_eor_old_data') IS NOT NULL
            DROP TABLE #tmp_eor_old_data

          IF OBJECT_ID('tempdb..#tmp_eor_tax_min_data') IS NOT NULL
            DROP TABLE #tmp_eor_tax_min_data

          IF OBJECT_ID('tempdb..#tmp_eor_final_data') IS NOT NULL
            DROP TABLE #tmp_eor_final_data
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END 
