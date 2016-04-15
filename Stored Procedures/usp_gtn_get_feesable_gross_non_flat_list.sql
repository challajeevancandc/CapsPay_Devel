DROP PROCEDURE [CapsPay].[usp_gtn_get_feesable_gross_non_flat_list]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO
/*
 EXEC CapsPay.usp_gtn_get_feesable_gross_non_flat_list 217090
*/

CREATE PROCEDURE [CapsPay].[usp_gtn_get_feesable_gross_non_flat_list] @P_Invoice_Group_Id BIGINT
AS
  BEGIN
  SET NOCOUNT ON;
      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#tPaperlessEmp') IS NOT NULL
        DROP TABLE #tpaperlessemp

      SELECT timecard_header_id,
             timecard_day_id,
             work_start_date,
             pay_type,
             multiplier AS g_mult,
             schedule_occupation_id,
             tk1_val,
             tk2_val,
             tk3_val,
             tk4_val,
             tk5_val,
             actual_work_hours,
             pay_units AS g_hours,
		   pay_amount,
             is_deleted,
             invoice_group_id,
             location_id,
             timecard_expense_id,
             is_taxable,
             pay_rate,
             union_local_id,
             is_feesable
      INTO   #tmp_tcg
      FROM   Capspay.Vw_Gross_Lines
      WHERE  invoice_group_id = @P_Invoice_Group_Id

      CREATE INDEX Ix_#tmp_tcg
        ON #tmp_tcg(timecard_header_id, schedule_occupation_id, is_deleted, invoice_group_id, location_id, timecard_expense_id, is_taxable, union_local_id, is_feesable)

      CREATE TABLE #tpaperlessemp
        (
           eoremployeeid BIGINT,
           is_paperless  SMALLINT
        )

      BEGIN TRY
          IF @P_Invoice_Group_Id IS NULL
            RETURN;

          ----
          ---- Client Level
          ---- Based on WC Type
          ---- 
          SELECT *
          INTO   #tresult
          FROM   (SELECT          cl_fee.fee_type_id AS feeTypeId,
                                  emp.eor_employee_id AS eorEmployeeId,
                                  emp_m.ssn AS ssn,
                                  emp_m.last_name AS lastName,
                                  emp_m.first_name AS firstName,
                                  emp_type.employee_type AS employeeType,
                                  emp.pay_frequency AS payFrequency,
                                  pb.batch_id AS batchId,
                                  pb.work_start_date AS startOfWeek,
                                  tcg.timecard_header_id AS timecardHeaderId,
                                  invoice_sheet_id AS invoiceSheetId,
                                  YEAR(pb.work_start_date) AS workYear,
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
                                  CASE
                                    WHEN COALESCE(loc.geocode, '') > ' ' THEN
                                      loc.geocode
                                    ELSE
                                      '99-999-999999'
                                  END AS workGeoCode,
                                  COALESCE(loc.loc_state, 'XX') AS state,
                                  tcg.work_start_date AS workStartDate,
                                  tcg.pay_type AS payCode,
                                  isnull(tcd.pay_rate, tch.pay_rate) AS payRate,
                                  tcg.g_mult AS multiplier,
                                  tcg.schedule_occupation_id AS contractUnionScheduleOccupationId,
                                  tcg.tk1_val AS tk1Value,
                                  tcg.tk2_val AS tk2Value,
                                  tcg.tk3_val AS tk3Value,
                                  tcg.tk4_val AS tk4Value,
                                  tcg.tk5_val AS tk5Value,
                                  '' AS accountId,
                                  0 AS taxTypeId,
                                  100.00 AS distribution,
                                  CASE
                                    WHEN COALESCE(fee_loc.rate, fee_loc_Default.rate) IS NOT NULL THEN
                                      COALESCE(fee_loc.rate, fee_loc_Default.rate)
                                    WHEN cl_fee.is_default = 1
                                         AND cl_fee.rate = 0 THEN
                                      fee_type.rate
                                    ELSE
                                      cl_fee.rate
                                  END AS feeRate,
                                  cl_fee.cap_ytd_limit_amt AS capYtdLimitAmount,
                                  cl_fee.min_amt AS feeMinimumAmount,
                                  COALESCE(fee_type.[description], '') AS [description],
                                  fee_type.rate_type AS rateType,
                                  fee_type.is_based_on_location AS isBasedOnLocation,
                                  fee_type.fee_employee_type AS feeEmployeeType,
                                  fee_type.overhead_type_id AS overheadTypeId,
                                  fee_type.is_calc_on_gross_taxable AS isCalculatedOnGrossTaxable,
                                  fee_type.is_calc_on_gross_nontaxable AS isCalculatedOnGrossNontaxable,
                                  fee_type.is_calc_on_expense_taxable AS isCalculatedOnExpenseTaxable,
                                  fee_type.is_calc_on_expense_taxable AS isCalculatedOnExpenseNontaxable,
                                  fee_type.is_calc_on_fringes AS isCalculatedOnFringes,
                                  fee_type.is_calc_on_wcomp AS isCalculatedOnWComp,
                                  fee_type.is_calc_on_taxes AS isCalculatedOnTaxes,
                                  fee_type.is_calc_on_invoice_total AS isCalculatedOnInvoiceTotal,
                                  fee_type.[status] AS feeTypeStatus,
                                  SUM(CASE
                                        WHEN cl_fee.is_default = 1 THEN
                                          fee_type.not_before_client_total_gross
                                        ELSE
                                          cl_fee.not_before_client_total_gross
                                      END) AS notBeforeClientTotalGross,
                                  SUM(CASE
                                        WHEN cl_fee.is_default = 1 THEN
                                          fee_type.not_before_client_payroll_weeks
                                        ELSE
                                          cl_fee.not_before_client_payroll_weeks
                                      END) AS notBeforeClientPayrollWeeks,
                                  CASE
                                    WHEN cl_fee.is_default = 1 THEN
                                      fee_type.min_invoice_amt
                                    ELSE
                                      cl_fee.min_invoice_amt
                                  END AS minimumInvoiceAmount,
                                  CASE
                                    WHEN cl_fee.is_default = 1 THEN
                                      fee_type.cap_total_invoice_amt
                                    ELSE
                                      cl_fee.cap_total_invoice_amt
                                  END AS capTotalInvoiceAmount,
                                  CASE
                                    WHEN cl_fee.is_default = 1 THEN
                                      fee_type.min_person_invoice_amt
                                    ELSE
                                      cl_fee.min_person_invoice_amt
                                  END AS minimumPersonInvoiceAmount,
                                  CASE
                                    WHEN cl_fee.is_default = 1 THEN
                                      fee_type.cap_person_invoice_amt
                                    ELSE
                                      cl_fee.cap_person_invoice_amt
                                  END AS capPersonInvoiceAmount,
                                  SUM(CASE
                                        WHEN cl_fee.is_default = 1 THEN
                                          fee_type.min_person_period_invoice_amt
                                        ELSE
                                          cl_fee.min_person_period_invoice_amt
                                      END) AS minimumPersonPeriodInvoiceAmount,
                                  SUM(CASE
                                        WHEN cl_fee.is_default = 1 THEN
                                          fee_type.cap_person_period_invoice_amt
                                        ELSE
                                          cl_fee.cap_person_period_invoice_amt
                                      END) AS capPersonPeriodInvoiceAmount,
                                  SUM(CASE
                                        WHEN cl_fee.is_default = 1 THEN
                                          fee_type.min_person_day_invoice_amt
                                        ELSE
                                          cl_fee.min_person_day_invoice_amt
                                      END) AS minimumPersonDayInvoiceAmount,
                                  SUM(CASE
                                        WHEN cl_fee.is_default = 1 THEN
                                          fee_type.cap_person_day_invoice_amt
                                        ELSE
                                          cl_fee.cap_person_day_invoice_amt
                                      END) AS capPersonDayInvoiceAmount,
                                  SUM(tcg.actual_work_hours) AS sumFeesableHours,
                                  SUM(tcg.pay_amount) AS sumFeesableAmount,
                                  ig.project_id AS projectId
                  FROM            Capspay.Pr_Invoice_Group ig WITH (Nolock)
                  INNER JOIN      Capspay.Ps_Pay_Sheet ps WITH (Nolock) ON ig.invoice_group_id = ps.invoice_group_id
                                                                           AND ps.is_deleted = 0
                                                                           AND ig.invoice_group_id = @P_Invoice_Group_Id
                  INNER JOIN      Capspay.Pr_Invoice inv WITH (Nolock) ON ig.invoice_group_id = inv.invoice_group_id
                                                                          AND inv.is_deleted = 0
                  INNER JOIN      Capspay.Pa_Batch pb WITH (Nolock) ON pb.invoice_id = inv.invoice_id
                                                                       AND pb.is_deleted = 0
                  INNER JOIN      Capspay.Pr_Invoice_Sheet ivs WITH (Nolock) ON inv.invoice_id = ivs.invoice_id
                                                                                AND ps.eor_employee_id = ivs.eor_employee_id
                                                                                AND ivs.is_deleted = 0
                  INNER JOIN      Capspay.Tc_Timecard_Header tch WITH (Nolock) ON ps.pay_sheet_id = tch.pay_sheet_id
                                                                                  AND tch.batch_id = pb.batch_id
                                                                                  AND tch.project_employee_id = ivs.project_employee_id
                                                                                  AND tch.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_adjustment_id = tch.timecard_header_id
                                                                                AND tcha.is_deleted = 0
                                                                                AND isnull(tcha.is_negative_adjustment, 0) = 0
                                                                                AND (COALESCE(tch.timecard_header_adjusted_from_id, 0) = 0
                                                                                      OR tcha.is_adjust_billing = 1)
                  INNER JOIN      Capspay.Cl_Project proj WITH (Nolock) ON pb.project_id = proj.project_id
                                                                           AND proj.is_deleted = 0
                  INNER JOIN      Capspay.Cl_Client cl WITH (Nolock) ON proj.client_id = cl.client_id
                                                                        AND cl.is_deleted = 0
                  INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                                 AND tcd.is_deleted = 0
                  INNER JOIN      #tmp_tcg tcg WITH (Nolock) ON tch.timecard_header_id = tcg.timecard_header_id
                                                                AND tcd.timecard_day_id = tcg.timecard_day_id
                                                                AND tcg.is_feesable = 1
                                                                AND tcg.is_deleted = 0
                                                                AND tcg.invoice_group_id = @P_Invoice_Group_Id
                  INNER JOIN      Capspay.Su_Location loc WITH (Nolock) ON tcg.location_id = loc.location_id
                                                                           AND loc.is_deleted = 0
                  INNER JOIN      Capspay.Eo_Eor_Employee emp WITH (Nolock) ON tch.eor_employee_id = emp.eor_employee_id
                                                                               AND cl.eor_id = emp.eor_id
                                                                               AND emp.is_deleted = 0
                  INNER JOIN      Capspay.Aa_Employee_Type emp_type WITH (Nolock) ON emp.employee_type_id = emp_type.employee_type_id
                                                                                     AND emp_type.is_deleted = 0
                  INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ WITH (Nolock) ON tcg.schedule_occupation_id = sched_occ.schedule_occupation_id
                                                                                            AND sched_occ.is_deleted = 0
                  INNER JOIN      Capspay.Cl_Client_Fee cl_fee WITH (Nolock) ON cl_fee.client_id = cl.client_id
                                                                                AND cl_fee.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Pa_Batch_Fee pb_fee WITH (Nolock) ON pb.batch_id = pb_fee.batch_id
                                                                               AND cl_fee.fee_type_id = pb_fee.fee_type_id
                                                                               AND pb_fee.is_flat_fee_for_batch = 0
                                                                               AND pb_fee.is_deleted = 0
                  ----  
                  ----
                  INNER JOIN      Capspay.Cf_Fee_Type fee_type WITH (Nolock) ON cl_fee.fee_type_id = fee_type.fee_type_id
                                                                                AND ((fee_type.is_calc_on_gross_taxable = 1
                                                                                      AND tcg.timecard_expense_id IS NULL
                                                                                      AND tcg.is_taxable = 1)
                                                                                      OR (fee_type.is_calc_on_gross_nontaxable = 1
                                                                                          AND tcg.timecard_expense_id IS NULL
                                                                                          AND tcg.is_taxable = 0)
                                                                                      OR (fee_type.is_calc_on_expense_taxable = 1
                                                                                          AND tcg.timecard_expense_id IS NOT NULL
                                                                                          AND tcg.is_taxable = 1)
                                                                                      OR (fee_type.is_calc_on_expense_nontaxable = 1
                                                                                          AND tcg.timecard_expense_id IS NOT NULL
                                                                                          AND tcg.is_taxable = 0)
                                                                                      OR (fee_type.rate_type = 'Per Paycheck'))
                                                                                AND fee_type.is_based_on_wcomp = 1
                                                                                AND (((fee_type.fee_employee_type = 'All')
                                                                                       OR (COALESCE(fee_type.fee_employee_type, '') <= ' '))
                                                                                      OR (fee_type.fee_employee_type = 'Corporate'
                                                                                          AND emp_type.employee_type = 'Corp')
                                                                                      OR (fee_type.fee_employee_type = 'Non-Corporate'
                                                                                          AND emp_type.employee_type != 'Corp'))
                                                                                AND fee_type.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Cf_Fee_Wcomp wc_fee WITH (Nolock) ON wc_fee.work_comp_type = sched_occ.wcomp_type_code
                                                                               AND wc_fee.fee_type_id = cl_fee.fee_type_id
                                                                               AND wc_fee.fee_type_id = fee_type.fee_type_id
                                                                               AND wc_fee.is_deleted = 0
                  ----
                  ----
                  LEFT OUTER JOIN Capspay.Cl_Client_Fee_Loc fee_loc WITH (Nolock) ON cl_fee.fee_type_id = fee_loc.fee_type_id
                                                                                     AND fee_loc.client_id = cl.client_id
                                                                                     AND fee_loc.location_id = isnull(tcd.location_id, tch.location_id)
                                                                                     AND fee_loc.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Cl_Client_Fee_Loc fee_loc_default WITH (Nolock) ON cl_fee.fee_type_id = fee_loc_Default.fee_type_id
                                                                                             AND fee_loc_Default.client_id IS NULL
                                                                                             AND fee_loc_Default.location_id = isnull(tcd.location_id, tch.location_id)
                                                                                             AND fee_loc_Default.is_deleted = 0
                                                                                             AND fee_loc.fee_type_id IS NULL
                  INNER JOIN      Capspay.Hg_Schedule sch WITH (Nolock) ON sched_occ.schedule_id = sch.schedule_id
                                                                           AND sch.is_deleted = 0
                  INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                          AND emp_m.is_deleted = 0
                  WHERE           ig.is_sent_to_accounting = 0
                                  --  AND COALESCE(wc_fee.fee_type_id, 0) > 0
                                  AND ((wc_fee.work_comp_type IS NOT NULL
                                        AND fee_type.is_exclude_wcomp = 0) ---- Ticket --2347 - Add Exclude WC Type
                                        OR (wc_fee.work_comp_type IS NULL
                                            AND fee_type.is_exclude_wcomp = 1))
                                  AND ig.is_deleted = 0
                                  AND ig.invoice_group_id = @P_Invoice_Group_Id
                                  AND pb_fee.fee_type_id IS NULL
                                  AND (fee_type.union_local_id IS NULL
                                        OR isnull(tcg.union_local_id, tch.union_local_id) = fee_type.union_local_id)
                                  AND ((fee_type.is_based_on_location = 0)
                                        OR ((fee_loc.location_id = isnull(tcd.location_id, tch.location_id))
                                            AND ((fee_type.is_based_on_location = 1
                                                  AND COALESCE(fee_loc.rate, fee_loc_Default.rate) IS NOT NULL
                                                  AND fee_loc.rate > 0)
                                                  OR (COALESCE(fee_loc.rate, fee_loc_Default.rate) IS NULL
                                                      AND cl_fee.is_default = 1
                                                      AND fee_type.rate > 0)
                                                  OR (COALESCE(fee_loc.rate, fee_loc_Default.rate) IS NULL
                                                      AND cl_fee.is_default = 0
                                                      AND cl_fee.rate > 0))))
                  GROUP           BY
                    cl_fee.fee_type_id,
                    emp.eor_employee_id,
                    emp_m.ssn,
                    emp_m.last_name,
                    emp_m.first_name,
                    emp_type.Employee_Type,
                    emp.pay_frequency,
                    pb.batch_id,
                    pb.work_start_date,
                    tcg.timecard_header_id,
                    invoice_sheet_id,
                    YEAR(pb.work_start_date),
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
                    CASE
                      WHEN COALESCE(loc.geocode, '') > ' ' THEN
                        loc.geocode
                      ELSE
                        '99-999-999999'
                    END,
                    COALESCE(loc.loc_state, 'XX'),
                    tcg.work_start_date,
                    tcg.pay_type,
                    isnull(tcd.pay_rate, tch.pay_rate),
                    tcg.g_mult,
                    tcg.schedule_occupation_id,
                    tcg.tk1_val,
                    tcg.tk2_val,
                    tcg.tk3_val,
                    tcg.tk4_val,
                    tcg.tk5_val,
                    CASE
                      WHEN COALESCE(fee_loc.rate, fee_loc_Default.rate) IS NOT NULL THEN
                        COALESCE(fee_loc.rate, fee_loc_Default.rate)
                      WHEN cl_fee.is_default = 1
                           AND cl_fee.rate = 0 THEN
                        fee_type.rate
                      ELSE
                        cl_fee.rate
                    END,
                    cl_fee.cap_ytd_limit_amt,
                    cl_fee.min_amt,
                    COALESCE(fee_type.[description], ''),
                    fee_type.rate_type,
                    fee_type.is_based_on_location,
                    fee_type.fee_employee_type,
                    fee_type.overhead_type_id,
                    fee_type.is_calc_on_gross_taxable,
                    fee_type.is_calc_on_gross_nontaxable,
                    fee_type.is_calc_on_expense_taxable,
                    fee_type.is_calc_on_expense_taxable,
                    fee_type.is_calc_on_fringes,
                    fee_type.is_calc_on_wcomp,
                    fee_type.is_calc_on_taxes,
                    fee_type.is_calc_on_invoice_total,
                    fee_type.[status],
                    CASE
                      WHEN cl_fee.is_default = 1 THEN
                        fee_type.min_invoice_amt
                      ELSE
                        cl_fee.min_invoice_amt
                    END,
                    CASE
                      WHEN cl_fee.is_default = 1 THEN
                        fee_type.cap_total_invoice_amt
                      ELSE
                        cl_fee.cap_total_invoice_amt
                    END,
                    CASE
                      WHEN cl_fee.is_default = 1 THEN
                        fee_type.min_person_invoice_amt
                      ELSE
                        cl_fee.min_person_invoice_amt
                    END,
                    CASE
                      WHEN cl_fee.is_default = 1 THEN
                        fee_type.cap_person_invoice_amt
                      ELSE
                        cl_fee.cap_person_invoice_amt
                    END,
                    ig.project_id
                  UNION ALL
                  ----
                  ---- Client Level
                  ---- Not Based on WC Type
                  ---- 
                  SELECT          fee_type.fee_type_id AS feeTypeId,
                                  emp.eor_employee_id AS eorEmployeeId,
                                  emp_m.ssn AS ssn,
                                  emp_m.last_name AS lastName,
                                  emp_m.first_name AS firstName,
                                  emp_type.employee_type AS employeeType,
                                  emp.pay_frequency AS payFrequency,
                                  pb.batch_id AS batchId,
                                  pb.work_start_date AS startOfWeek,
                                  tcg.timecard_header_id AS timecardHeaderId,
                                  invoice_sheet_id AS invoiceSheetId,
                                  YEAR(pb.work_start_date) AS workYear,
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
                                  CASE
                                    WHEN COALESCE(loc.geocode, '') > ' ' THEN
                                      loc.geocode
                                    ELSE
                                      '99-999-999999'
                                  END AS workGeoCode,
                                  COALESCE(loc.loc_state, 'XX') AS state,
                                  tcg.work_start_date AS workStartDate,
                                  tcg.pay_type AS payCode,
                                  isnull(tcd.pay_rate, tch.pay_rate) AS payRate,
                                  tcg.g_mult AS multiplier,
                                  tcg.schedule_occupation_id AS contractUnionScheduleOccupationId,
                                  tcg.tk1_val AS tk1Value,
                                  tcg.tk2_val AS tk2Value,
                                  tcg.tk3_val AS tk3Value,
                                  tcg.tk4_val AS tk4Value,
                                  tcg.tk5_val AS tk5Value,
                                  '' AS accountId,
                                  0 AS taxTypeId,
                                  100.00 AS distribution,
                                  CASE
                                    WHEN COALESCE(fee_loc.rate, fee_loc_Default.rate) IS NOT NULL THEN
                                      COALESCE(fee_loc.rate, fee_loc_Default.rate)
                                    WHEN cl_fee.is_default = 1
                                         AND cl_fee.rate = 0 THEN
                                      fee_type.rate
                                    ELSE
                                      cl_fee.rate
                                  END AS feeRate,
                                  cl_fee.cap_ytd_limit_amt AS capYtdLimitAmount,
                                  cl_fee.min_amt AS feeMinimumAmount,
                                  COALESCE(fee_type.[description], '') AS [description],
                                  fee_type.rate_type AS rateType,
                                  fee_type.is_based_on_location AS isBasedOnLocation,
                                  fee_type.fee_employee_type AS feeEmployeeType,
                                  fee_type.overhead_type_id AS overheadTypeId,
                                  fee_type.is_calc_on_gross_taxable AS isCalculatedOnGrossTaxable,
                                  fee_type.is_calc_on_gross_nontaxable AS isCalculatedOnGrossNontaxable,
                                  fee_type.is_calc_on_expense_taxable AS isCalculatedOnExpenseTaxable,
                                  fee_type.is_calc_on_expense_taxable AS isCalculatedOnExpenseNontaxable,
                                  fee_type.is_calc_on_fringes AS isCalculatedOnFringes,
                                  fee_type.is_calc_on_wcomp AS isCalculatedOnWComp,
                                  fee_type.is_calc_on_taxes AS isCalculatedOnTaxes,
                                  fee_type.is_calc_on_invoice_total AS isCalculatedOnInvoiceTotal,
                                  fee_type.[status] AS feeTypeStatus,
                                  SUM(CASE
                                        WHEN cl_fee.is_default = 1 THEN
                                          fee_type.not_before_client_total_gross
                                        ELSE
                                          cl_fee.not_before_client_total_gross
                                      END) AS notBeforeClientTotalGross,
                                  CASE
                                    WHEN cl_fee.is_default = 1 THEN
                                      fee_type.not_before_client_payroll_weeks
                                    ELSE
                                      cl_fee.not_before_client_payroll_weeks
                                  END AS notBeforeClientPayrollWeeks,
                                  SUM(CASE
                                        WHEN cl_fee.is_default = 1 THEN
                                          fee_type.min_invoice_amt
                                        ELSE
                                          cl_fee.min_invoice_amt
                                      END) AS minimumInvoiceAmount,
                                  SUM(CASE
                                        WHEN cl_fee.is_default = 1 THEN
                                          fee_type.cap_total_invoice_amt
                                        ELSE
                                          cl_fee.cap_total_invoice_amt
                                      END) AS capTotalInvoiceAmount,
                                  SUM(CASE
                                        WHEN cl_fee.is_default = 1 THEN
                                          fee_type.min_person_invoice_amt
                                        ELSE
                                          cl_fee.min_person_invoice_amt
                                      END) AS minimumPersonInvoiceAmount,
                                  SUM(CASE
                                        WHEN cl_fee.is_default = 1 THEN
                                          fee_type.cap_person_invoice_amt
                                        ELSE
                                          cl_fee.cap_person_invoice_amt
                                      END) AS capPersonInvoiceAmount,
                                  SUM(CASE
                                        WHEN cl_fee.is_default = 1 THEN
                                          fee_type.min_person_period_invoice_amt
                                        ELSE
                                          cl_fee.min_person_period_invoice_amt
                                      END) AS minimumPersonPeriodInvoiceAmount,
                                  SUM(CASE
                                        WHEN cl_fee.is_default = 1 THEN
                                          fee_type.cap_person_period_invoice_amt
                                        ELSE
                                          cl_fee.cap_person_period_invoice_amt
                                      END) AS capPersonPeriodInvoiceAmount,
                                  SUM(CASE
                                        WHEN cl_fee.is_default = 1 THEN
                                          fee_type.min_person_day_invoice_amt
                                        ELSE
                                          cl_fee.min_person_day_invoice_amt
                                      END) AS minimumPersonDayInvoiceAmount,
                                  SUM(CASE
                                        WHEN cl_fee.is_default = 1 THEN
                                          fee_type.cap_person_day_invoice_amt
                                        ELSE
                                          cl_fee.cap_person_day_invoice_amt
                                      END) AS capPersonDayInvoiceAmount,
                                  SUM(actual_work_hours) AS sumFeesableHours,
                                  SUM(tcg.pay_amount) AS sumFeesableAmount,
                                  ig.project_id AS projectId
                  FROM            Capspay.Pr_Invoice_Group ig WITH (Nolock)
                  INNER JOIN      Capspay.Ps_Pay_Sheet ps WITH (Nolock) ON ig.invoice_group_id = ps.invoice_group_id
                                                                           AND ig.invoice_group_id = @P_Invoice_Group_Id
                                                                           AND ps.is_deleted = 0
                  INNER JOIN      Capspay.Pr_Invoice inv WITH (Nolock) ON ig.invoice_group_id = inv.invoice_group_id
                                                                          AND inv.is_deleted = 0
                  INNER JOIN      Capspay.Pr_Invoice_Sheet ivs WITH (Nolock) ON inv.invoice_id = ivs.invoice_id
                                                                                AND ps.eor_employee_id = ivs.eor_employee_id
                                                                                AND ivs.is_deleted = 0
                  INNER JOIN      Capspay.Pa_Batch pb WITH (Nolock) ON pb.invoice_id = inv.invoice_id
                                                                       AND pb.is_deleted = 0
                  INNER JOIN      Capspay.Tc_Timecard_Header tch WITH (Nolock) ON ps.pay_sheet_id = tch.pay_sheet_id
                                                                                  AND pb.batch_id = tch.batch_id
                                                                                  AND tch.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_adjustment_id = tch.timecard_header_id
                                                                                AND isnull(tcha.is_negative_adjustment, 0) = 0
                                                                                AND (COALESCE(tch.timecard_header_adjusted_from_id, 0) = 0
                                                                                      OR tcha.is_adjust_billing = 1)
                                                                                AND tcha.is_deleted = 0
                  INNER JOIN      Capspay.Cl_Project proj WITH (Nolock) ON pb.project_id = proj.project_id
                                                                           AND proj.is_deleted = 0
                  INNER JOIN      Capspay.Cl_Client cl WITH (Nolock) ON proj.client_id = cl.client_id
                                                                        AND cl.is_deleted = 0
                  INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                                 AND tcd.is_deleted = 0
                  INNER JOIN      #tmp_tcg tcg WITH (Nolock) ON tch.timecard_header_id = tcg.timecard_header_id
                                                                AND tcd.timecard_day_id = tcg.timecard_day_id
                                                                AND tcg.is_feesable = 1
                                                                AND tcg.is_deleted = 0
                  INNER JOIN      Capspay.Su_Location loc WITH (Nolock) ON isnull(tcd.location_id, tch.location_id) = loc.location_id
                                                                           AND loc.is_deleted = 0
                  INNER JOIN      Capspay.Eo_Eor_Employee emp WITH (Nolock) ON tch.eor_employee_id = emp.eor_employee_id
                                                                               AND cl.eor_id = emp.eor_id
                                                                               AND emp.is_deleted = 0
                  INNER JOIN      Capspay.Aa_Employee_Type emp_type WITH (Nolock) ON emp.employee_type_id = emp_type.employee_type_id
                                                                                     AND emp_type.is_deleted = 0
                  INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ WITH (Nolock) ON tcg.schedule_occupation_id = sched_occ.schedule_occupation_id
                                                                                            AND sched_occ.is_deleted = 0
                  INNER JOIN      Capspay.Cl_Client_Fee cl_fee WITH (Nolock) ON cl_fee.client_id = cl.client_id
                                                                                AND cl_fee.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Pa_Batch_Fee pb_fee WITH (Nolock) ON pb.batch_id = pb_fee.batch_id
                                                                               AND cl_fee.fee_type_id = pb_fee.fee_type_id
                                                                               AND pb_fee.is_flat_fee_for_batch = 0
                                                                               AND pb_fee.is_deleted = 0
                  INNER JOIN      Capspay.Cf_Fee_Type fee_type WITH (Nolock) ON cl_fee.fee_type_id = fee_type.fee_type_id
                                                                                AND ((fee_type.is_calc_on_gross_taxable = 1
                                                                                      AND tcg.timecard_expense_id IS NULL
                                                                                      AND tcg.is_taxable = 1)
                                                                                      OR (fee_type.is_calc_on_gross_nontaxable = 1
                                                                                          AND tcg.timecard_expense_id IS NULL
                                                                                          AND tcg.is_taxable = 0)
                                                                                      OR (fee_type.is_calc_on_expense_taxable = 1
                                                                                          AND tcg.timecard_expense_id IS NOT NULL
                                                                                          AND tcg.is_taxable = 1)
                                                                                      OR (fee_type.is_calc_on_expense_nontaxable = 1
                                                                                          AND tcg.timecard_expense_id IS NOT NULL
                                                                                          AND tcg.is_taxable = 0)
                                                                                      OR (fee_type.rate_type = 'Per Paycheck'))
                                                                                AND fee_type.is_based_on_wcomp = 0
                                                                                AND (((fee_type.fee_employee_type = 'All')
                                                                                       OR (COALESCE(fee_type.fee_employee_type, '') <= ' '))
                                                                                      OR (fee_type.fee_employee_type = 'Corporate'
                                                                                          AND emp_type.employee_type = 'Corp')
                                                                                      OR (fee_type.fee_employee_type = 'Non-Corporate'
                                                                                          AND emp_type.employee_type != 'Corp'))
                                                                                AND fee_type.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Cl_Client_Fee_Loc fee_loc WITH (Nolock) ON cl_fee.fee_type_id = fee_loc.fee_type_id
                                                                                     AND fee_loc.client_id = cl.client_id
                                                                                     AND fee_loc.location_id = isnull(tcd.location_id, tch.location_id)
                                                                                     AND fee_loc.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Cl_Client_Fee_Loc fee_loc_Default WITH (Nolock) ON cl_fee.fee_type_id = fee_loc_Default.fee_type_id
                                                                                             AND fee_loc_Default.client_id IS NULL
                                                                                             AND fee_loc_Default.location_id = isnull(tcd.location_id, tch.location_id)
                                                                                             AND fee_loc_Default.is_deleted = 0
                                                                                             AND fee_loc.fee_type_id IS NULL
                  INNER JOIN      Capspay.Hg_Schedule sch WITH (Nolock) ON sched_occ.schedule_id = sch.schedule_id
                                                                           AND sch.is_deleted = 0
                  INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                          AND emp_m.is_deleted = 0
                  WHERE           ig.is_sent_to_accounting = 0
                                  AND ig.is_deleted = 0
                                  AND ig.invoice_group_id = @P_Invoice_Group_Id
                                  AND pb_fee.fee_type_id IS NULL
                                  AND (fee_type.union_local_id IS NULL
                                        OR tcg.union_local_id = fee_type.union_local_id)
                                  AND ((fee_type.is_based_on_location = 0)
                                        OR ((fee_loc.location_id = isnull(tcd.location_id, tch.location_id))
                                            AND ((fee_type.is_based_on_location = 1
                                                  AND COALESCE(fee_loc.rate, fee_loc_Default.rate) IS NOT NULL
                                                  AND fee_loc.rate > 0)
                                                  OR (COALESCE(fee_loc.rate, fee_loc_Default.rate) IS NULL
                                                      AND cl_fee.is_default = 1
                                                      AND fee_type.rate > 0)
                                                  OR (COALESCE(fee_loc.rate, fee_loc_Default.rate) IS NULL
                                                      AND cl_fee.is_default = 0
                                                      AND cl_fee.rate > 0))))
                  GROUP           BY
                    fee_type.fee_type_id,
                    emp.eor_employee_id,
                    emp_m.ssn,
                    emp_m.last_name,
                    emp_m.first_name,
                    emp_type.Employee_Type,
                    emp.pay_frequency,
                    pb.batch_id,
                    pb.work_start_date,
                    tcg.timecard_header_id,
                    invoice_sheet_id,
                    YEAR(pb.work_start_date),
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
                    CASE
                      WHEN COALESCE(loc.geocode, '') > ' ' THEN
                        loc.geocode
                      ELSE
                        '99-999-999999'
                    END,
                    COALESCE(loc.loc_state, 'XX'),
                    tcg.work_start_date,
                    tcg.pay_type,
                    isnull(tcd.pay_rate, tch.pay_rate),
                    tcg.g_mult,
                    tcg.schedule_occupation_id,
                    tcg.tk1_val,
                    tcg.tk2_val,
                    tcg.tk3_val,
                    tcg.tk4_val,
                    tcg.tk5_val,
                    CASE
                      WHEN COALESCE(fee_loc.rate, fee_loc_Default.rate) IS NOT NULL THEN
                        COALESCE(fee_loc.rate, fee_loc_Default.rate)
                      WHEN cl_fee.is_default = 1
                           AND cl_fee.rate = 0 THEN
                        fee_type.rate
                      ELSE
                        cl_fee.rate
                    END,
                    cl_fee.cap_ytd_limit_amt,
                    cl_fee.min_amt,
                    COALESCE(fee_type.[description], ''),
                    fee_type.rate_type,
                    fee_type.is_based_on_location,
                    fee_type.fee_employee_type,
                    fee_type.overhead_type_id,
                    fee_type.is_calc_on_gross_taxable,
                    fee_type.is_calc_on_gross_nontaxable,
                    fee_type.is_calc_on_expense_taxable,
                    fee_type.is_calc_on_expense_taxable,
                    fee_type.is_calc_on_fringes,
                    fee_type.is_calc_on_wcomp,
                    fee_type.is_calc_on_taxes,
                    fee_type.is_calc_on_invoice_total,
                    fee_type.[status],
                    CASE
                      WHEN cl_fee.is_default = 1 THEN
                        fee_type.not_before_client_payroll_weeks
                      ELSE
                        cl_fee.not_before_client_payroll_weeks
                    END,
                    ig.project_id
                  UNION ALL
                  ----
                  ---- Batch Level
                  ---- Based on WC Type
                  ---- 
                  SELECT          pb_fee.fee_type_id AS feeTypeId,
                                  emp.eor_employee_id AS eorEmployeeId,
                                  emp_m.ssn AS ssn,
                                  emp_m.last_name AS lastName,
                                  emp_m.first_name AS firstName,
                                  emp_type.employee_type AS employeeType,
                                  emp.pay_frequency AS payFrequency,
                                  pb.batch_id AS batchId,
                                  pb.work_start_date AS startOfWeek,
                                  tcg.timecard_header_id AS timecardHeaderId,
                                  invoice_sheet_id AS invoiceSheetId,
                                  YEAR(pb.work_start_date) AS workYear,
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
                                  CASE
                                    WHEN COALESCE(loc.geocode, '') > ' ' THEN
                                      loc.geocode
                                    ELSE
                                      '99-999-999999'
                                  END AS workGeoCode,
                                  COALESCE(loc.loc_state, 'XX') AS state,
                                  tcg.work_start_date AS workStartDate,
                                  tcg.pay_type AS payCode,
                                  isnull(tcd.pay_rate, tch.pay_rate) AS payRate,
                                  tcg.g_mult AS multiplier,
                                  tcg.schedule_occupation_id AS contractUnionScheduleOccupationId,
                                  tcg.tk1_val AS tk1Value,
                                  tcg.tk2_val AS tk2Value,
                                  tcg.tk3_val AS tk3Value,
                                  tcg.tk4_val AS tk4Value,
                                  tcg.tk5_val AS tk5Value,
                                  '' AS accountId,
                                  0 AS taxTypeId,
                                  100.00 AS distribution,
                                  CASE
                                    WHEN COALESCE(fee_loc.rate, fee_loc_Default.rate) IS NOT NULL THEN
                                      COALESCE(fee_loc.rate, fee_loc_Default.rate)
                                    WHEN pb_fee.rate IS NOT NULL THEN
                                      pb_fee.rate
                                    ELSE
                                      fee_type.rate
                                  END AS feeRate,
                                  0 AS capYtdLimitAmount,
                                  0 AS feeMinimumAmount,
                                  COALESCE(fee_type.[description], '') AS [description],
                                  fee_type.rate_type AS rateType,
                                  fee_type.is_based_on_location AS isBasedOnLocation,
                                  fee_type.fee_employee_type AS feeEmployeeType,
                                  fee_type.overhead_type_id AS overheadTypeId,
                                  fee_type.is_calc_on_gross_taxable AS isCalculatedOnGrossTaxable,
                                  fee_type.is_calc_on_gross_nontaxable AS isCalculatedOnGrossNontaxable,
                                  fee_type.is_calc_on_expense_taxable AS isCalculatedOnExpenseTaxable,
                                  fee_type.is_calc_on_expense_taxable AS isCalculatedOnExpenseNontaxable,
                                  fee_type.is_calc_on_fringes AS isCalculatedOnFringes,
                                  fee_type.is_calc_on_wcomp AS isCalculatedOnWComp,
                                  fee_type.is_calc_on_taxes AS isCalculatedOnTaxes,
                                  fee_type.is_calc_on_invoice_total AS isCalculatedOnInvoiceTotal,
                                  fee_type.[status] AS feeTypeStatus,
                                  fee_type.not_before_client_total_gross AS notBeforeClientTotalGross,
                                  fee_type.not_before_client_payroll_weeks AS notBeforeClientPayrollWeeks,
                                  SUM(CASE
                                        WHEN pb_fee.is_default = 1 THEN
                                          fee_type.min_invoice_amt
                                        ELSE
                                          pb_fee.min_invoice_amt
                                      END) AS minimumInvoiceAmount,
                                  SUM(CASE
                                        WHEN pb_fee.is_default = 1 THEN
                                          fee_type.cap_total_invoice_amt
                                        ELSE
                                          pb_fee.cap_total_invoice_amt
                                      END) AS capTotalInvoiceAmount,
                                  SUM(CASE
                                        WHEN pb_fee.is_default = 1 THEN
                                          fee_type.min_person_invoice_amt
                                        ELSE
                                          pb_fee.min_person_invoice_amt
                                      END) AS minimumPersonInvoiceAmount,
                                  SUM(CASE
                                        WHEN pb_fee.is_default = 1 THEN
                                          fee_type.cap_person_invoice_amt
                                        ELSE
                                          pb_fee.cap_person_invoice_amt
                                      END) AS capPersonInvoiceAmount,
                                  SUM(CASE
                                        WHEN pb_fee.is_default = 1 THEN
                                          fee_type.min_person_period_invoice_amt
                                        ELSE
                                          pb_fee.min_person_period_invoice_amt
                                      END) AS minimumPersonPeriodInvoiceAmount,
                                  SUM(CASE
                                        WHEN pb_fee.is_default = 1 THEN
                                          fee_type.cap_person_period_invoice_amt
                                        ELSE
                                          pb_fee.cap_person_period_invoice_amt
                                      END) AS capPersonPeriodInvoiceAmount,
                                  SUM(CASE
                                        WHEN pb_fee.is_default = 1 THEN
                                          fee_type.min_person_day_invoice_amt
                                        ELSE
                                          pb_fee.min_person_day_invoice_amt
                                      END) AS minimumPersonDayInvoiceAmount,
                                  SUM(CASE
                                        WHEN pb_fee.is_default = 1 THEN
                                          fee_type.cap_person_day_invoice_amt
                                        ELSE
                                          pb_fee.cap_person_day_invoice_amt
                                      END) AS capPersonDayInvoiceAmount,
                                  SUM(actual_work_hours) AS sumFeesableHours,
                                  SUM(tcg.pay_amount) AS sumFeesableAmount,
                                  ig.project_id AS projectId
                  FROM            Capspay.Pr_Invoice_Group ig WITH (Nolock)
                  INNER JOIN      Capspay.Pr_Invoice inv WITH (Nolock) ON ig.invoice_group_id = inv.invoice_group_id
                                                                          AND ig.invoice_group_id = @P_Invoice_Group_Id
                                                                          AND inv.is_deleted = 0
                  INNER JOIN      Capspay.Pa_Batch pb WITH (Nolock) ON pb.invoice_id = inv.invoice_id
                                                                       AND pb.is_deleted = 0
                  INNER JOIN      Capspay.Pa_Batch_Fee pb_fee WITH (Nolock) ON pb.batch_id = pb_fee.batch_id
                                                                               AND pb_fee.is_flat_fee_for_batch = 0
                                                                               AND pb_fee.is_deleted = 0
                  INNER JOIN      Capspay.Ps_Pay_Sheet ps WITH (Nolock) ON ig.invoice_group_id = ps.invoice_group_id
                                                                           AND ig.invoice_group_id = @P_Invoice_Group_Id
                                                                           AND ps.is_deleted = 0
                  INNER JOIN      Capspay.Pr_Invoice_Sheet ivs WITH (Nolock) ON inv.invoice_id = ivs.invoice_id
                                                                                AND ps.eor_employee_id = ivs.eor_employee_id
                                                                                AND ivs.is_deleted = 0
                  INNER JOIN      Capspay.Tc_Timecard_Header tch WITH (Nolock) ON ps.pay_sheet_id = tch.pay_sheet_id
                                                                                  AND tch.timecard_header_id = tch.timecard_header_id
                                                                                  AND tch.is_deleted = 0
                                                                                  AND tch.batch_id = pb.batch_id
                  LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_adjustment_id = tch.timecard_header_id
                                                                                AND isnull(tcha.is_negative_adjustment, 0) = 0
                                                                                AND (COALESCE(tch.timecard_header_adjusted_from_id, 0) = 0
                                                                                      OR tcha.is_adjust_billing = 1)
                                                                                AND tcha.is_deleted = 0
                  INNER JOIN      Capspay.Cl_Project proj WITH (Nolock) ON pb.project_id = proj.project_id
                                                                           AND proj.is_deleted = 0
                  INNER JOIN      Capspay.Cl_Client cl WITH (Nolock) ON proj.client_id = cl.client_id
                                                                        AND cl.is_deleted = 0
                  INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                                 AND tcd.is_deleted = 0
                  INNER JOIN      #tmp_tcg tcg WITH (Nolock) ON tch.timecard_header_id = tcg.timecard_header_id
                                                                AND tcd.timecard_day_id = tcg.timecard_day_id
                                                                AND tcg.is_feesable = 1
                                                                AND tcg.is_deleted = 0
                  INNER JOIN      Capspay.Su_Location loc WITH (Nolock) ON isnull(tcd.location_id, tch.location_id) = loc.location_id
                                                                           AND loc.is_deleted = 0
                  INNER JOIN      Capspay.Eo_Eor_Employee emp WITH (Nolock) ON tch.eor_employee_id = emp.eor_employee_id
                                                                               AND cl.eor_id = emp.eor_id
                                                                               AND emp.is_deleted = 0
                  INNER JOIN      Capspay.Aa_Employee_Type emp_type WITH (Nolock) ON emp.employee_type_id = emp_type.employee_type_id
                                                                                     AND emp_type.is_deleted = 0
                  INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ WITH (Nolock) ON tcg.schedule_occupation_id = sched_occ.schedule_occupation_id
                                                                                            AND sched_occ.is_deleted = 0
                  ----  
                  ----
                  INNER JOIN      Capspay.Cf_Fee_Type fee_type WITH (Nolock) ON pb_fee.fee_type_id = fee_type.fee_type_id
                                                                                AND ((fee_type.is_calc_on_gross_taxable = 1
                                                                                      AND tcg.timecard_expense_id IS NULL
                                                                                      AND tcg.is_taxable = 1)
                                                                                      OR (fee_type.is_calc_on_gross_nontaxable = 1
                                                                                          AND tcg.timecard_expense_id IS NULL
                                                                                          AND tcg.is_taxable = 0)
                                                                                      OR (fee_type.is_calc_on_expense_taxable = 1
                                                                                          AND tcg.timecard_expense_id IS NOT NULL
                                                                                          AND tcg.is_taxable = 1)
                                                                                      OR (fee_type.is_calc_on_expense_nontaxable = 1
                                                                                          AND tcg.timecard_expense_id IS NOT NULL
                                                                                          AND tcg.is_taxable = 0)
                                                                                      OR (fee_type.rate_type = 'Per Paycheck'))
                                                                                AND fee_type.is_based_on_wcomp = 1
                                                                                AND (((fee_type.fee_employee_type = 'All')
                                                                                       OR (COALESCE(fee_type.fee_employee_type, '') <= ' '))
                                                                                      OR (fee_type.fee_employee_type = 'Corporate'
                                                                                          AND emp_type.employee_type = 'Corp')
                                                                                      OR (fee_type.fee_employee_type = 'Non-Corporate'
                                                                                          AND emp_type.employee_type != 'Corp'))
                                                                                AND fee_type.is_deleted = 0
                  LEFT JOIN       Capspay.Cf_Fee_Wcomp wc_fee WITH (Nolock) ON wc_fee.work_comp_type = sched_occ.wcomp_type_code
                                                                               AND wc_fee.fee_type_id = pb_fee.fee_type_id
                                                                               AND wc_fee.fee_type_id = fee_type.fee_type_id
                                                                               AND wc_fee.is_deleted = 0
                  ----
                  ----
                  LEFT OUTER JOIN Capspay.Cl_Client_Fee_Loc fee_loc WITH (Nolock) ON pb_fee.fee_type_id = fee_loc.fee_type_id
                                                                                     AND fee_loc.client_id = cl.client_id
                                                                                     AND fee_loc.location_id = tcg.location_id
                                                                                     AND fee_loc.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Cl_Client_Fee_Loc fee_loc_Default WITH (Nolock) ON pb_fee.fee_type_id = fee_loc_Default.fee_type_id
                                                                                             AND fee_loc_Default.client_id IS NULL
                                                                                             AND fee_loc_Default.location_id = tcg.location_id
                                                                                             AND fee_loc_Default.is_deleted = 0
                                                                                             AND fee_loc.fee_type_id IS NULL
                  INNER JOIN      Capspay.Hg_Schedule sched WITH (Nolock) ON sched_occ.schedule_id = sched.schedule_id
                                                                             AND sched.is_deleted = 0
                  INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                          AND emp_m.is_deleted = 0
                  WHERE           ig.is_sent_to_accounting = 0
                                  --  AND COALESCE(wc_fee.fee_type_id, 0) > 0
                                  AND ((wc_fee.work_comp_type IS NOT NULL
                                        AND fee_type.is_exclude_wcomp = 0) ---- Ticket --2347 - Add Exclude WC Type
                                        OR (wc_fee.work_comp_type IS NULL
                                            AND fee_type.is_exclude_wcomp = 1))
                                  AND ig.is_deleted = 0
                                  AND ig.invoice_group_id = @P_Invoice_Group_Id
                                  AND (fee_type.union_local_id IS NULL
                                        OR tcg.union_local_id = fee_type.union_local_id)
                                  AND ((fee_type.is_based_on_location = 0)
                                        OR ((fee_loc.location_id = tcg.location_id)
                                            AND ((fee_type.is_based_on_location = 1
                                                  AND COALESCE(fee_loc.rate, fee_loc_Default.rate) IS NOT NULL
                                                  AND fee_loc.rate > 0)
                                                  OR (COALESCE(fee_loc.rate, fee_loc_Default.rate) IS NULL
                                                      AND pb_fee.rate IS NOT NULL
                                                      AND pb_fee.rate > 0)
                                                  OR (COALESCE(fee_loc.rate, fee_loc_Default.rate) IS NULL
                                                      AND pb_fee.rate IS NULL
                                                      AND fee_type.rate > 0))))
                  GROUP           BY
                    pb_fee.fee_type_id,
                    emp.eor_employee_id,
                    emp_m.ssn,
                    emp_m.last_name,
                    emp_m.first_name,
                    emp_type.Employee_Type,
                    emp.pay_frequency,
                    pb.batch_id,
                    pb.work_start_date,
                    tcg.timecard_header_id,
                    invoice_sheet_id,
                    YEAR(pb.work_start_date),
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
                    CASE
                      WHEN COALESCE(loc.geocode, '') > ' ' THEN
                        loc.geocode
                      ELSE
                        '99-999-999999'
                    END,
                    COALESCE(loc.loc_state, 'XX'),
                    tcg.work_start_date,
                    tcg.pay_type,
                    isnull(tcd.pay_rate, tch.pay_rate),
                    tcg.g_mult,
                    tcg.schedule_occupation_id,
                    tcg.tk1_val,
                    tcg.tk2_val,
                    tcg.tk3_val,
                    tcg.tk4_val,
                    tcg.tk5_val,
                    CASE
                      WHEN COALESCE(fee_loc.rate, fee_loc_Default.rate) IS NOT NULL THEN
                        COALESCE(fee_loc.rate, fee_loc_Default.rate)
                      WHEN pb_fee.rate IS NOT NULL THEN
                        pb_fee.rate
                      ELSE
                        fee_type.rate
                    END,
                    COALESCE(fee_type.[description], ''),
                    fee_type.rate_type,
                    fee_type.is_based_on_location,
                    fee_type.fee_employee_type,
                    fee_type.overhead_type_id,
                    fee_type.is_calc_on_gross_taxable,
                    fee_type.is_calc_on_gross_nontaxable,
                    fee_type.is_calc_on_expense_taxable,
                    fee_type.is_calc_on_expense_taxable,
                    fee_type.is_calc_on_fringes,
                    fee_type.is_calc_on_wcomp,
                    fee_type.is_calc_on_taxes,
                    fee_type.is_calc_on_invoice_total,
                    fee_type.[status],
                    fee_type.not_before_client_total_gross,
                    fee_type.not_before_client_payroll_weeks,
                    ig.project_id
                  UNION ALL
                  ----
                  ---- Batch Level
                  ---- Mot Based on WC Type
                  ---- 
                  SELECT          fee_type.fee_type_id AS feeTypeId,
                                  emp.eor_employee_id AS eorEmployeeId,
                                  emp_m.ssn AS ssn,
                                  emp_m.last_name AS lastName,
                                  emp_m.first_name AS firstName,
                                  emp_type.employee_type AS employeeType,
                                  emp.pay_frequency AS payFrequency,
                                  pb.batch_id AS batchId,
                                  pb.work_start_date AS startOfWeek,
                                  tcg.timecard_header_id AS timecardHeaderId,
                                  invoice_sheet_id AS invoiceSheetId,
                                  YEAR(pb.work_start_date) AS workYear,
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
                                  CASE
                                    WHEN COALESCE(loc.geocode, '') > ' ' THEN
                                      loc.geocode
                                    ELSE
                                      '99-999-999999'
                                  END AS workGeoCode,
                                  COALESCE(loc.loc_state, 'XX') AS state,
                                  tcg.work_start_date AS workStartDate,
                                  tcg.pay_type AS payCode,
                                  isnull(tcd.pay_rate, tch.pay_rate) AS payRate,
                                  tcg.g_mult AS multiplier,
                                  tcg.schedule_occupation_id AS contractUnionScheduleOccupationId,
                                  tcg.tk1_val AS tk1Value,
                                  tcg.tk2_val AS tk2Value,
                                  tcg.tk3_val AS tk3Value,
                                  tcg.tk4_val AS tk4Value,
                                  tcg.tk5_val AS tk5Value,
                                  '' AS accountId,
                                  0 AS taxTypeId,
                                  100.00 AS distribution,
                                  CASE
                                    WHEN COALESCE(MAX(fee_loc.rate), MAX(fee_loc_Default.rate)) IS NOT NULL THEN
                                      COALESCE(MAX(fee_loc.rate), MAX(fee_loc_Default.rate))
                                    WHEN MAX(pb_fee.rate) IS NOT NULL THEN
                                      MAX(pb_fee.rate)
                                    ELSE
                                      MAX(fee_type.rate)
                                  END AS feeRate,
                                  0 AS capYtdLimitAmount,
                                  0 AS feeMinimumAmount,
                                  COALESCE(MAX(fee_type.description), '') AS description,
                                  fee_type.rate_type AS rateType,
                                  fee_type.is_based_on_location AS isBasedOnLocation,
                                  fee_type.fee_employee_type AS feeEmployeeType,
                                  fee_type.overhead_type_id AS overheadTypeId,
                                  fee_type.is_calc_on_gross_taxable AS isCalculatedOnGrossTaxable,
                                  fee_type.is_calc_on_gross_nontaxable AS isCalculatedOnGrossNontaxable,
                                  fee_type.is_calc_on_expense_taxable AS isCalculatedOnExpenseTaxable,
                                  fee_type.is_calc_on_expense_taxable AS isCalculatedOnExpenseNontaxable,
                                  fee_type.is_calc_on_fringes AS isCalculatedOnFringes,
                                  fee_type.is_calc_on_wcomp AS isCalculatedOnWComp,
                                  fee_type.is_calc_on_taxes AS isCalculatedOnTaxes,
                                  fee_type.is_calc_on_invoice_total AS isCalculatedOnInvoiceTotal,
                                  fee_type.status AS feeTypeStatus,
                                  fee_type.not_before_client_total_gross AS notBeforeClientTotalGross,
                                  fee_type.not_before_client_payroll_weeks AS notBeforeClientPayrollWeeks,
                                  SUM(CASE
                                        WHEN pb_fee.is_default = 1 THEN
                                          fee_type.min_invoice_amt
                                        ELSE
                                          pb_fee.min_invoice_amt
                                      END) AS minimumInvoiceAmount,
                                  SUM(CASE
                                        WHEN pb_fee.is_default = 1 THEN
                                          fee_type.cap_total_invoice_amt
                                        ELSE
                                          pb_fee.cap_total_invoice_amt
                                      END) AS capTotalInvoiceAmount,
                                  SUM(CASE
                                        WHEN pb_fee.is_default = 1 THEN
                                          fee_type.min_person_invoice_amt
                                        ELSE
                                          pb_fee.min_person_invoice_amt
                                      END) AS minimumPersonInvoiceAmount,
                                  SUM(CASE
                                        WHEN pb_fee.is_default = 1 THEN
                                          fee_type.cap_person_invoice_amt
                                        ELSE
                                          pb_fee.cap_person_invoice_amt
                                      END) AS capPersonInvoiceAmount,
                                  SUM(CASE
                                        WHEN pb_fee.is_default = 1 THEN
                                          fee_type.min_person_period_invoice_amt
                                        ELSE
                                          pb_fee.min_person_period_invoice_amt
                                      END) AS minimumPersonPeriodInvoiceAmount,
                                  SUM(CASE
                                        WHEN pb_fee.is_default = 1 THEN
                                          fee_type.cap_person_period_invoice_amt
                                        ELSE
                                          pb_fee.cap_person_period_invoice_amt
                                      END) AS capPersonPeriodInvoiceAmount,
                                  SUM(CASE
                                        WHEN pb_fee.is_default = 1 THEN
                                          fee_type.min_person_day_invoice_amt
                                        ELSE
                                          pb_fee.min_person_day_invoice_amt
                                      END) AS minimumPersonDayInvoiceAmount,
                                  SUM(CASE
                                        WHEN pb_fee.is_default = 1 THEN
                                          fee_type.cap_person_day_invoice_amt
                                        ELSE
                                          pb_fee.cap_person_day_invoice_amt
                                      END) AS capPersonDayInvoiceAmount,
                                  SUM(actual_work_hours) AS sumFeesableHours,
                                  SUM(tcg.pay_amount) AS sumFeesableAmount,
                                  ig.project_id AS projectId
                  FROM            Capspay.Pr_Invoice_Group ig WITH (Nolock)
                  INNER JOIN      Capspay.Pr_Invoice inv WITH (Nolock) ON ig.invoice_group_id = inv.invoice_group_id
                                                                          AND ig.invoice_group_id = @P_Invoice_Group_Id
                                                                          AND inv.is_deleted = 0
                  INNER JOIN      Capspay.Pa_Batch pb WITH (Nolock) ON inv.invoice_id = pb.invoice_id
                                                                       AND pb.is_deleted = 0
                  INNER JOIN      Capspay.Pa_Batch_Fee pb_fee WITH (Nolock) ON pb.batch_id = pb_fee.batch_id
                                                                               AND pb_fee.is_flat_fee_for_batch = 0
                                                                               AND pb_fee.is_deleted = 0
                  INNER JOIN      Capspay.Ps_Pay_Sheet ps WITH (Nolock) ON ig.invoice_group_id = ps.invoice_group_id
                                                                           AND ps.is_deleted = 0
                  INNER JOIN      Capspay.Pr_Invoice_Sheet ivs WITH (Nolock) ON inv.invoice_id = ivs.invoice_id
                                                                                AND ps.eor_employee_id = ivs.eor_employee_id
                                                                                AND ivs.is_deleted = 0
                  INNER JOIN      Capspay.Tc_Timecard_Header tch WITH (Nolock) ON tch.batch_id = pb.batch_id
                                                                                  AND ps.pay_sheet_id = tch.pay_sheet_id
                                                                                  AND tch.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha WITH (Nolock) ON tcha.timecard_header_adjustment_id = tch.timecard_header_id
                                                                                              AND isnull(tcha.is_negative_adjustment, 0) = 0
                                                                                              AND (COALESCE(tch.timecard_header_adjusted_from_id, 0) = 0
                                                                                                    OR tcha.is_adjust_billing = 1)
                                                                                              AND tcha.is_deleted = 0
                  INNER JOIN      Capspay.Cl_Project proj WITH (Nolock) ON pb.project_id = proj.project_id
                                                                           AND proj.is_deleted = 0
                  INNER JOIN      Capspay.Cl_Client cl WITH (Nolock) ON proj.client_id = cl.client_id
                                                                        AND cl.is_deleted = 0
                  INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                                 AND tcd.is_deleted = 0
                  INNER JOIN      #tmp_tcg tcg WITH (Nolock) ON tch.timecard_header_id = tcg.timecard_header_id
                                                                AND tcd.timecard_day_id = tcg.timecard_day_id
                                                                AND tcg.is_feesable = 1
                                                                AND tcg.is_deleted = 0
                  INNER JOIN      Capspay.Su_Location loc WITH (Nolock) ON isnull(tcd.location_id, tcg.location_id) = loc.location_id
                                                                           AND loc.is_deleted = 0
                  INNER JOIN      Capspay.Eo_Eor_Employee emp WITH (Nolock) ON tch.eor_employee_id = emp.eor_employee_id
                                                                               AND cl.eor_id = emp.eor_id
                                                                               AND emp.is_deleted = 0
                  INNER JOIN      Capspay.Aa_Employee_Type emp_type WITH (Nolock) ON emp.employee_type_id = emp_type.employee_type_id
                                                                                     AND emp_type.is_deleted = 0
                  INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ WITH (Nolock) ON tcg.schedule_occupation_id = sched_occ.schedule_occupation_id
                                                                                            AND sched_occ.is_deleted = 0
                  INNER JOIN      Capspay.Cf_Fee_Type fee_type WITH (Nolock) ON pb_fee.fee_type_id = fee_type.fee_type_id
                                                                                AND ((fee_type.is_calc_on_gross_taxable = 1
                                                                                      AND tcg.timecard_expense_id IS NULL
                                                                                      AND tcg.is_taxable = 1)
                                                                                      OR (fee_type.is_calc_on_gross_nontaxable = 1
                                                                                          AND tcg.timecard_expense_id IS NULL
                                                                                          AND tcg.is_taxable = 0)
                                                                                      OR (fee_type.is_calc_on_expense_taxable = 1
                                                                                          AND tcg.timecard_expense_id IS NOT NULL
                                                                                          AND tcg.is_taxable = 1)
                                                                                      OR (fee_type.is_calc_on_expense_nontaxable = 1
                                                                                          AND tcg.timecard_expense_id IS NOT NULL
                                                                                          AND tcg.is_taxable = 0)
                                                                                      OR (fee_type.rate_type = 'Per Paycheck')
                                                                                      OR (fee_type.rate_type = 'Flat Amount'))
                                                                                AND fee_type.is_based_on_wcomp = 0
                                                                                AND (((fee_type.fee_employee_type = 'All')
                                                                                       OR (COALESCE(fee_type.fee_employee_type, '') <= ' '))
                                                                                      OR (fee_type.fee_employee_type = 'Corporate'
                                                                                          AND emp_type.employee_type = 'Corp')
                                                                                      OR (fee_type.fee_employee_type = 'Non-Corporate'
                                                                                          AND emp_type.employee_type != 'Corp'))
                                                                                AND fee_type.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Cl_Client_Fee_Loc fee_loc ON pb_fee.fee_type_id = fee_loc.fee_type_id
                                                                       AND fee_loc.client_id = cl.client_id
                                                                       AND fee_loc.location_id = tcg.location_id
                                                                       AND fee_loc.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Cl_Client_Fee_Loc fee_loc_Default ON pb_fee.fee_type_id = fee_loc_Default.fee_type_id
                                                                               AND fee_loc_Default.client_id IS NULL
                                                                               AND fee_loc_Default.location_id = tcg.location_id
                                                                               AND fee_loc_Default.is_deleted = 0
                                                                               AND fee_loc.fee_type_id IS NULL
                  INNER JOIN      Capspay.Hg_Schedule sched ON sched_occ.schedule_id = sched.schedule_id
                                                               AND sched.is_deleted = 0
                  INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                          AND emp_m.is_deleted = 0
                  WHERE           ig.is_sent_to_accounting = 0
                                  AND ig.is_deleted = 0
                                  AND ig.invoice_group_id = @P_Invoice_Group_Id
                                  AND (fee_type.union_local_id IS NULL
                                        OR tcg.union_local_id = fee_type.union_local_id)
                                  AND ((fee_type.is_based_on_location = 0)
                                        OR ((fee_loc.location_id = tcg.location_id)
                                            AND ((fee_type.is_based_on_location = 1
                                                  AND COALESCE(fee_loc.rate, fee_loc_Default.rate) IS NOT NULL
                                                  AND fee_loc.rate > 0)
                                                  OR (COALESCE(fee_loc.rate, fee_loc_Default.rate) IS NULL
                                                      AND pb_fee.rate IS NOT NULL
                                                      AND pb_fee.rate > 0)
                                                  OR (COALESCE(fee_loc.rate, fee_loc_Default.rate) IS NULL
                                                      AND pb_fee.rate IS NULL
                                                      AND fee_type.rate > 0))))
                  GROUP           BY
                    fee_type.fee_type_id,
                    emp.eor_employee_id,
                    emp_m.ssn,
                    emp_m.last_name,
                    emp_m.first_name,
                    emp_type.Employee_Type,
                    emp.pay_frequency,
                    pb.batch_id,
                    pb.work_start_date,
                    tcg.timecard_header_id,
                    invoice_sheet_id,
                    YEAR(pb.work_start_date),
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
                    CASE
                      WHEN COALESCE(loc.geocode, '') > ' ' THEN
                        loc.geocode
                      ELSE
                        '99-999-999999'
                    END,
                    COALESCE(loc.loc_state, 'XX'),
                    tcg.work_start_date,
                    tcg.pay_type,
                    isnull(tcd.pay_rate, tch.pay_rate),
                    tcg.g_mult,
                    tcg.schedule_occupation_id,
                    tcg.tk1_val,
                    tcg.tk2_val,
                    tcg.tk3_val,
                    tcg.tk4_val,
                    tcg.tk5_val,
                    CASE
                      WHEN COALESCE(fee_loc.rate, fee_loc_Default.rate) IS NOT NULL THEN
                        COALESCE(fee_loc.rate, fee_loc_Default.rate)
                      WHEN pb_fee.rate IS NOT NULL THEN
                        pb_fee.rate
                      ELSE
                        fee_type.rate
                    END,
                    COALESCE(fee_type.[description], ''),
                    fee_type.rate_type,
                    fee_type.is_based_on_location,
                    fee_type.fee_employee_type,
                    fee_type.overhead_type_id,
                    fee_type.is_calc_on_gross_taxable,
                    fee_type.is_calc_on_gross_nontaxable,
                    fee_type.is_calc_on_expense_taxable,
                    fee_type.is_calc_on_expense_taxable,
                    fee_type.is_calc_on_fringes,
                    fee_type.is_calc_on_wcomp,
                    fee_type.is_calc_on_taxes,
                    fee_type.is_calc_on_invoice_total,
                    fee_type.[status],
                    fee_type.not_before_client_total_gross,
                    fee_type.not_before_client_payroll_weeks,
                    ig.project_id) result

          INSERT INTO #tpaperlessemp
          SELECT DISTINCT
                 eoremployeeid,
                 0
          FROM   #tresult;

          UPDATE #tpaperlessemp
          SET    is_paperless = result.is_paperless
          FROM   #tpaperlessemp emp
                 INNER JOIN (SELECT     papemp.Eoremployeeid,
                                        MIN(IIF(payment.is_paperless_check_stub = 1, 1, 0)) AS is_paperless
                             FROM       #tpaperlessemp papemp
                             INNER JOIN Capspay.Eo_Eor_Employee emp ON papemp.eoremployeeid = emp.eor_employee_id
                             INNER JOIN Capspay.Eo_Eor_Employee_Payment payment ON papemp.eoremployeeid = payment.eor_employee_id
                                                                                   AND payment.is_deleted = 0
                             WHERE      emp.is_direct_deposit = 1
                             GROUP      BY
                              eoremployeeid) result ON emp.eoremployeeid = result.eoremployeeid;

          DELETE FROM #tresult
          FROM   #tresult
                 INNER JOIN #tpaperlessemp ON #tresult.eoremployeeid = #tpaperlessemp.eoremployeeid
          WHERE  #tresult.description LIKE '%POSTAGE%'
                 AND #tpaperlessemp.is_paperless = 1;

          SELECT *
          FROM   #tresult
          ORDER  BY
            feeTypeId,
            eorEmployeeId,
            ssn,
            payFrequency,
            employeeType,
            lastName,
            firstName,
            batchId,
            startOfWeek,
            timecardHeaderId,
            workStartDate,
            payRate,
            multiplier,
            contractUnionScheduleOccupationId,
            tk1Value,
            tk2Value,
            tk3Value,
            tk4Value,
            tk5Value,
            accountId;
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END 


GO


