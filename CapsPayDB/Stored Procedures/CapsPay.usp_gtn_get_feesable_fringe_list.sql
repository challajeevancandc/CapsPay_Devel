SET QUOTED_IDENTIFIER ON

GO

SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[usp_gtn_get_feesable_fringe_list] @P_Invoice_Group_Id BIGINT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      BEGIN TRY
          IF @P_Invoice_Group_Id IS NULL
            RETURN;

          ----
          ---- Based on WC Type
          ---- 
          SELECT          Tcf.fr_fringe_line_id AS fringeLineId,
                          Wc_fee.fee_type_id AS feeTypeId,
                          Emp.eor_employee_id AS eorEmployeeId,
                          Emp_m.ssn AS Ssn,
                          Emp_m.last_name AS lastName,
                          Emp_m.first_name AS firstName,
                          Emp_type.employee_type AS employeeType,
                          COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) AS payFrequency,
                          Pb.batch_id AS batchId,
                          Pb.work_start_date AS startOfWeek,
                          Tcf.timecard_header_id AS timecardHeaderId,
                          invoice_sheet_id AS invoiceSheetId,
                          YEAR(Pb.work_start_date) AS workYear,
                          CASE
                            WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN
                              work_period_d
                            WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN
                              work_period_w
                            WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN
                              work_period_bw
                            WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN
                              work_period_sm
                            WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN
                              work_period_m
                            WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN
                              work_period_q
                            WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN
                              work_period_sa
                            WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN
                              work_period_a
                            ELSE
                              work_period_w
                          END AS workPeriod,
                          CASE
                            WHEN COALESCE(Loc.geocode, '') > ' ' THEN
                              Loc.geocode
                            ELSE
                              '99-999-999999'
                          END AS workGeoCode,
                          COALESCE(Loc.loc_state, 'XX') AS State,
                          Tcd.g_date AS workStartDate,
                          '' AS payCode,
                          0 AS payRate,
                          0 AS multiplier,
                          Sched_occ.schedule_occupation_id AS contractUnionScheduleOccupationId,
                          Tcf.tk1_val AS tk1Value,
                          Tcf.tk2_val AS tk21Value,
                          Tcf.tk3_val AS tk3Value,
                          Tcf.tk4_val AS tk4Value,
                          Tcf.tk5_val AS tk5Value,
                          Tcf.tk6_val AS tk6Value,
                          Tcf.tk7_val AS tk7Value,
                          Tcf.tk8_val AS tk8Value,
                          Tcf.tk9_val AS tk9Value,
                          Tcf.tk10_val AS tk10Value,
                          ISNULL(Gl.gl_acct, Glf.gl_acct) AS accountId,
                          0 AS taxTypeId,
                          COALESCE(Gl_fee.distribution, 100.00) AS distribution,
                          IIF(COALESCE(Gl_fee.distribution, 0) > 0, IIF(COALESCE(Fee_loc.rate, Fee_loc_default.rate) IS NOT NULL, COALESCE(Fee_loc.rate, Fee_loc_default.rate) * Gl_fee.distribution /
                                                                                                                                  100.00,
                                                                    IIF(Cl_fee.is_default = 1
                                                                        AND
                                                                    Cl_fee.rate = 0,
                                                                                                              Fee_type.rate * Gl_fee.distribution / 100.00, Cl_fee.rate * Gl_fee.distribution / 100.00))
                          ,
                          IIF(COALESCE(Fee_loc.rate, Fee_loc_default.rate) IS NOT NULL, COALESCE(Fee_loc.rate, Fee_loc_default.rate), IIF(Cl_fee.is_default = 1
                                                                                                                                          AND Cl_fee.rate = 0, Fee_type.rate, Cl_fee.rate))) AS feeRate,
                          Cl_fee.cap_ytd_limit_amt AS capYtdLimitAmount,
                          Cl_fee.min_invoice_amt AS feeMinimumAmount,
                          Fee_type.[description] AS [description],
                          Fee_type.rate_type AS rateType,
                          Fee_type.is_based_on_location AS isBasedOnLocation,
                          Fee_type.fee_employee_type AS feeEmployeeType,
                          Fee_type.overhead_type_id AS overheadTypeId,
                          Fee_type.is_calc_on_gross_taxable AS isCalculatedOnGrossTaxable,
                          Fee_type.is_calc_on_gross_nontaxable AS isCalculatedOnGrossNontaxable,
                          Fee_type.is_calc_on_expense_taxable AS isCalculatedOnExpenseTaxable,
                          Fee_type.is_calc_on_expense_taxable AS isCalculatedOnExpenseNontaxable,
                          Fee_type.is_calc_on_fringes AS isCalculatedOnFringes,
                          Fee_type.is_calc_on_wcomp AS isCalculatedOnWComp,
                          Fee_type.is_calc_on_taxes AS isCalculatedOnTaxes,
                          Fee_type.is_calc_on_invoice_total AS isCalculatedOnInvoiceTotal,
                          Fee_type.[status] AS feeTypeStatus,
                          SUM(IIF(Cl_fee.is_default = 1, Fee_type.not_before_client_total_gross, Cl_fee.not_before_client_total_gross)) AS notBeforeClientTotalGross,
                          IIF(Cl_fee.is_default = 1, Fee_type.not_before_client_payroll_weeks, Cl_fee.not_before_client_payroll_weeks) AS notBeforeClientPayrollWeeks,
                          SUM(IIF(COALESCE(Pb_fee.is_default, -1) = 0
                                  AND COALESCE(Pb_fee.min_invoice_amt, -1) >= 0, Pb_fee.min_invoice_amt, IIF(Cl_fee.is_default = 1, Fee_type.min_invoice_amt, Cl_fee.min_invoice_amt))) AS
                          minimumInvoiceAmount,
                          SUM(IIF(COALESCE(Pb_fee.is_default, -1) = 0
                                  AND COALESCE(Pb_fee.cap_total_invoice_amt, -1) >= 0, Pb_fee.cap_total_invoice_amt, IIF(Cl_fee.is_default = 1, Fee_type.cap_total_invoice_amt,
                          Cl_fee.cap_total_invoice_amt))) AS
                          capTotalInvoiceAmount,
                          SUM(IIF(COALESCE(Pb_fee.is_default, -1) = 0
                                  AND COALESCE(Pb_fee.min_person_invoice_amt, -1) >= 0, Pb_fee.min_person_invoice_amt, IIF(Cl_fee.is_default = 1, Fee_type.min_person_invoice_amt,
                          Cl_fee.min_person_invoice_amt))) AS
                          minimumPersonInvoiceAmount,
                          SUM(IIF(COALESCE(Pb_fee.is_default, -1) = 0
                                  AND COALESCE(Pb_fee.cap_person_invoice_amt, -1) >= 0, Pb_fee.cap_person_invoice_amt, IIF(Cl_fee.is_default = 1, Fee_type.cap_person_invoice_amt,
                          Cl_fee.cap_person_invoice_amt))) AS
                          capPersonInvoiceAmount,
                          SUM(IIF(COALESCE(Pb_fee.is_default, -1) = 0
                                  AND COALESCE(Pb_fee.min_person_period_invoice_amt, -1) >= 0, Pb_fee.min_person_period_invoice_amt,
                                  IIF(Cl_fee.is_default = 1, Fee_type.min_person_period_invoice_amt, Cl_fee.min_person_period_invoice_amt))) AS minimumPersonPeriodInvoiceAmount,
                          SUM(IIF(COALESCE(Pb_fee.is_default, -1) = 0
                                  AND COALESCE(Pb_fee.cap_person_period_invoice_amt, -1) >= 0, Pb_fee.cap_person_period_invoice_amt,
                                  IIF(Cl_fee.is_default = 1, Fee_type.cap_person_period_invoice_amt, Cl_fee.cap_person_period_invoice_amt))) AS capPersonPeriodInvoiceAmount,
                          SUM(IIF(COALESCE(Pb_fee.is_default, -1) = 0
                                  AND COALESCE(Pb_fee.min_person_day_invoice_amt, -1) >= 0, Pb_fee.min_person_day_invoice_amt, IIF(Cl_fee.is_default = 1, Fee_type.min_person_day_invoice_amt,
                          Cl_fee.min_person_day_invoice_amt))) AS minimumPersonDayInvoiceAmount,
                          SUM(IIF(COALESCE(Pb_fee.is_default, -1) = 0
                                  AND COALESCE(Pb_fee.cap_person_day_invoice_amt, -1) >= 0, Pb_fee.cap_person_day_invoice_amt, IIF(Cl_fee.is_default = 1, Fee_type.cap_person_day_invoice_amt,
                          Cl_fee.cap_person_day_invoice_amt))) AS capPersonDayInvoiceAmount,
                          SUM(Tcf.fringe_quantity) AS sumFeesableHours,
                          SUM(Tcf.fringe_amount) AS sumFeesableAmount,
                          Ig.project_id AS projectId
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
                                                     AND Ig.invoice_group_id = @P_Invoice_Group_Id
                                                     AND Ps.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice inv ON Ig.invoice_group_id = Inv.invoice_group_id
                                                    AND Inv.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON Pb.invoice_id = Inv.invoice_id
                                                 AND Pb.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice_Sheet ivs ON Inv.invoice_id = Ivs.invoice_id
                                                          AND Ps.eor_employee_id = Ivs.eor_employee_id
                                                          AND Ivs.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                            AND Tch.batch_id = Pb.batch_id
                                                            AND Tch.is_deleted = 0
                                                            AND tch.project_employee_id = ivs.project_employee_id
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                        AND Tcha.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON Pb.project_id = Proj.project_id
                                                     AND Proj.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client cl ON Proj.client_id = Cl.client_id
                                                  AND Cl.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Day tcd ON Tch.timecard_header_id = Tcd.timecard_header_id
                                                         AND Tcd.is_deleted = 0
          INNER JOIN      Capspay.Tc_Fringe tcf ON Tch.timecard_header_id = Tcf.timecard_header_id
                                                   AND Tcf.timecard_day_id = Tcd.timecard_day_id
                                                   AND Tcf.is_deleted = 0
          INNER JOIN      Capspay.Fr_Fringe_Line frl ON Tcf.fr_fringe_line_id = Frl.fr_fringe_line_id
                                                        AND Frl.is_pay_to_employee = 0
                                                        AND Frl.is_bill_to_client = 1
                                                        AND Frl.is_deleted = 0
          INNER JOIN      Capspay.Su_Location loc ON COALESCE(Tcd.location_id, Tch.location_id) = Loc.location_id
                                                     AND Loc.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = Emp.eor_employee_id
                                                         AND Cl.eor_id = Emp.eor_id
                                                         AND Emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON Emp_m.eor_employee_master_id = Emp.eor_employee_master_id
                                                                  AND Emp_m.is_deleted = 0
          INNER JOIN      Capspay.Aa_Employee_Type emp_type ON Emp.employee_type_id = Emp_type.employee_type_id
                                                               AND Emp_type.is_deleted = 0
          INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON COALESCE(Tcf.schedule_occupation_id, Tcd.schedule_occupation_id) = Sched_occ.schedule_occupation_id
                                                                      AND Sched_occ.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client_Fee cl_fee ON Cl_fee.client_id = Cl.client_id
                                                          AND Cl_fee.is_deleted = 0
														  	AND cl_fee.Effective_Date=(SELECT MAX(fee.Effective_Date)
																				FROM CapsPay.Cl_Client_Fee fee
																				WHERE fee.Client_Fee_Id=cl_fee.Client_Fee_Id
																				AND fee.Effective_Date<=ig.Pay_Date
																				AND fee.Effective_Date<= GETDATE()
																				AND (CASE WHEN fee.Expiry_Date IS NOT NULL
																				THEN
                                                                                 fee.Expiry_Date
																				 ELSE
																				 DATEADD(DAY,1,ig.Pay_Date)
																				 END )>ig.Pay_Date
																				AND fee.Is_Deleted=0)
          INNER JOIN      Capspay.Cf_Fee_Type fee_type ON Cl_fee.fee_type_id = Fee_type.fee_type_id
                                                          AND Fee_type.is_calc_on_fringes = 1
                                                          AND Fee_type.is_based_on_wcomp = 1
                                                          AND (((Fee_type.fee_employee_type = 'All')
                                                                 OR (COALESCE(Fee_type.fee_employee_type, '') <= ' '))
                                                                OR (Fee_type.fee_employee_type = 'Corporate'
                                                                    AND Emp_type.employee_type = 'Corp')
                                                                OR (Fee_type.fee_employee_type = 'Non-Corporate'
                                                                    AND Emp_type.employee_type != 'Corp'))
                                                          AND Fee_type.is_deleted = 0
          LEFT JOIN       Capspay.Cf_Fee_Wcomp wc_fee ON ((Wc_fee.work_comp_type = Sched_occ.wcomp_type_code
                                                           AND Fee_type.is_exclude_wcomp = 0) ---- Ticket --2347 - Add Exclude WC Type
                                                           OR (Wc_fee.work_comp_type != Sched_occ.wcomp_type_code
                                                               AND Fee_type.is_exclude_wcomp = 1))
                                                         AND Wc_fee.fee_type_id = Cl_fee.fee_type_id
                                                         AND Wc_fee.fee_type_id = Fee_type.fee_type_id
                                                         AND Wc_fee.is_deleted = 0
          LEFT OUTER JOIN Capspay.Pa_Batch_Fee pb_fee ON Cl_fee.fee_type_id = Pb_fee.fee_type_id
                                                         AND Pb.batch_id = Pb_fee.batch_id
                                                         AND Pb_fee.is_flat_fee_for_batch = 0
                                                         AND Pb_fee.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Client_Fee_Loc fee_loc ON Cl_fee.fee_type_id = Fee_loc.fee_type_id
                                                               AND Fee_loc.client_id = Cl.client_id
                                                               AND Fee_loc.location_id = Loc.location_id
                                                               AND Fee_loc.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Client_Fee_Loc fee_loc_default ON Cl_fee.fee_type_id = Fee_loc_default.fee_type_id
                                                                       AND Fee_loc_default.client_id IS NULL
                                                                       AND Fee_loc_default.location_id = Loc.location_id
                                                                       AND Fee_loc_default.is_deleted = 0
                                                                       AND Fee_loc.fee_type_id IS NULL
          INNER JOIN      Capspay.Hg_Schedule sched ON Sched_occ.schedule_id = Sched.schedule_id
                                                       AND Sched.is_deleted = 0
          INNER JOIN      Capspay.Hg_Union_Contract un_cont ON Sched.union_contract_id = Un_cont.union_contract_id
                                                               AND Un_cont.is_deleted = 0
          LEFT OUTER JOIN Capspay.Ax_Union_Local un ON Un_cont.union_local_id = Un.union_local_id
                                                       AND Un.is_deleted = 0
                                                       AND Fee_type.union_local_id IS NOT NULL
                                                       AND Un.union_local_id = Fee_type.union_local_id
          LEFT OUTER JOIN Capspay.Cf_Fee_Gl gl_fee ON Cl_fee.fee_type_id = Gl_fee.fee_type_id
                                                      AND Fee_type.is_replace_billing_taxes = 1
                                                      AND Gl_fee.is_deleted = 0
          LEFT OUTER JOIN Capspay.Pr_Gl_Acct gl ON Gl.glacct_id = Gl_fee.glacct_id
                                                   AND Gl.is_deleted = 0
          LEFT OUTER JOIN Capspay.Pr_Gl_Acct glf ON Glf.glacct_id = Fee_type.glacct_id
                                                    AND Glf.is_deleted = 0
          WHERE           Ig.is_sent_to_accounting = 0
                          AND Ig.is_deleted = 0
                          AND ISNULL(tcha.is_negative_adjustment, 0) = 0
						  AND ISNULL(tcha.Is_Do_Not_ReCalculate_Handling_Fees, 0) = 0
                          AND Ig.invoice_group_id = @P_Invoice_Group_Id
                          AND (Fee_type.union_local_id IS NULL
                                OR Un.union_local_id = Fee_type.union_local_id)
                          AND ((Fee_type.is_based_on_location = 0)
                                OR ((Fee_loc.location_id = Loc.location_id)
                                    AND ((Fee_type.is_based_on_location = 1
                                          AND COALESCE(Fee_loc.rate, Fee_loc_default.rate) IS NOT NULL
                                          AND Fee_loc.rate > 0)
                                          OR (COALESCE(Fee_loc.rate, Fee_loc_default.rate) IS NULL
                                              AND Pb_fee.rate IS NOT NULL
                                              AND Pb_fee.rate > 0)
                                          OR (COALESCE(Fee_loc.rate, Fee_loc_default.rate) IS NULL
                                              AND Pb_fee.rate IS NULL
                                              AND Cl_fee.is_default = 1
                                              AND Fee_type.rate > 0)
                                          OR (COALESCE(Fee_loc.rate, Fee_loc_default.rate) IS NULL
                                              AND Pb_fee.rate IS NULL
                                              AND Cl_fee.is_default = 0
                                              AND Cl_fee.rate > 0))))
          GROUP           BY
            Tcf.fr_fringe_line_id,
            Wc_fee.fee_type_id,
            Emp.eor_employee_id,
            Emp_m.ssn,
            Emp_m.last_name,
            Emp_m.first_name,
            Emp_type.employee_type,
            COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency),
            Pb.batch_id,
            Pb.work_start_date,
            Tcf.timecard_header_id,
            invoice_sheet_id,
            YEAR(Pb.work_start_date),
            CASE
              WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN
                work_period_d
              WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN
                work_period_w
              WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN
                work_period_bw
              WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN
                work_period_sm
              WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN
                work_period_m
              WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN
                work_period_q
              WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN
                work_period_sa
              WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN
                work_period_a
              ELSE
                work_period_w
            END,
            CASE
              WHEN COALESCE(Loc.geocode, '') > ' ' THEN
                Loc.geocode
              ELSE
                '99-999-999999'
            END,
            COALESCE(Loc.loc_state, 'XX'),
            Tcd.g_date,
            Sched_occ.schedule_occupation_id,
            Tcf.tk1_val,
            Tcf.tk2_val,
            Tcf.tk3_val,
            Tcf.tk4_val,
            Tcf.tk5_val,
            Tcf.tk6_val,
            Tcf.tk7_val,
            Tcf.tk8_val,
            Tcf.tk9_val,
            Tcf.tk10_val,
            ISNULL(Gl.gl_acct, Glf.gl_acct),
            COALESCE(Gl_fee.distribution, 100.00),
            IIF(COALESCE(Gl_fee.distribution, 0) > 0, IIF(COALESCE(Fee_loc.rate, Fee_loc_default.rate) IS NOT NULL, COALESCE(Fee_loc.rate, Fee_loc_default.rate) * Gl_fee.distribution / 100.00,
                                                      IIF(Cl_fee.is_default = 1
                                                          AND
                                                      Cl_fee.rate = 0,
                                                                                                Fee_type.rate * Gl_fee.distribution / 100.00, Cl_fee.rate * Gl_fee.distribution / 100.00)),
            IIF(COALESCE(Fee_loc.rate, Fee_loc_default.rate) IS NOT NULL, COALESCE(Fee_loc.rate, Fee_loc_default.rate), IIF(Cl_fee.is_default = 1
                                                                                                                            AND Cl_fee.rate = 0, Fee_type.rate, Cl_fee.rate))),
            Cl_fee.cap_ytd_limit_amt,
            Cl_fee.min_invoice_amt,
            Fee_type.[description],
            Fee_type.rate_type,
            Fee_type.is_based_on_location,
            Fee_type.fee_employee_type,
            Fee_type.overhead_type_id,
            Fee_type.is_calc_on_gross_taxable,
            Fee_type.is_calc_on_gross_nontaxable,
            Fee_type.is_calc_on_expense_taxable,
            Fee_type.is_calc_on_expense_taxable,
            Fee_type.is_calc_on_fringes,
            Fee_type.is_calc_on_wcomp,
            Fee_type.is_calc_on_taxes,
            Fee_type.is_calc_on_invoice_total,
            Fee_type.[status],
            IIF(Cl_fee.is_default = 1, Fee_type.not_before_client_payroll_weeks, Cl_fee.not_before_client_payroll_weeks),
            Ig.project_id
          UNION
          ----
          ---- Not Based on WC Type
          ---- 
          SELECT          Tcf.fr_fringe_line_id AS fringeLineId,
                          Fee_type.fee_type_id AS feeTypeId,
                          Emp.eor_employee_id AS eorEmployeeId,
                          Emp_m.ssn AS ssn,
                          Emp_m.last_name AS lastName,
                          Emp_m.first_name AS firstName,
                          Emp_type.employee_type AS employeeType,
                          COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) AS payFrequency,
                          Pb.batch_id AS batchId,
                          Pb.work_start_date AS startOfWeek,
                          Tcf.timecard_header_id AS timecardHeaderId,
                          invoice_sheet_id AS invoiceSheetId,
                          YEAR(Pb.work_start_date) AS workYear,
                          CASE
                            WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN
                              work_period_d
                            WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN
                              work_period_w
                            WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN
                              work_period_bw
                            WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN
                              work_period_sm
                            WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN
                              work_period_m
                            WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN
                              work_period_q
                            WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN
                              work_period_sa
                            WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN
                              work_period_a
                            ELSE
                              work_period_w
                          END AS workPeriod,
                          CASE
                            WHEN COALESCE(Loc.geocode, '') > ' ' THEN
                              Loc.geocode
                            ELSE
                              '99-999-999999'
                          END AS workGeoCode,
                          COALESCE(Loc.loc_state, 'XX') AS [state],
                          Tcd.g_date AS workStartDate,
                          '' AS payCode,
                          0 AS payRate,
                          0 AS multiplier,
                          Sched_occ.schedule_occupation_id AS contractUnionScheduleOccupationId,
                          Tcf.tk1_val AS tk1Value,
                          Tcf.tk2_val AS tk2Value,
                          Tcf.tk3_val AS tk3Value,
                          Tcf.tk4_val AS tk4Value,
                          Tcf.tk5_val AS tk5Value,
                          Tcf.tk6_val AS tk6Value,
                          Tcf.tk7_val AS tk7Value,
                          Tcf.tk8_val AS tk8Value,
                          Tcf.tk9_val AS tk9Value,
                          Tcf.tk10_val AS tk10Value,
                          ISNULL(Gl.gl_acct, Glf.gl_acct) AS accountId,
                          0 AS taxTypeId,
                          COALESCE(Gl_fee.distribution, 100.00) AS distribution,
                          CASE
                            WHEN COALESCE(Gl_fee.distribution, 0) > 0 THEN
                              CASE
                                WHEN COALESCE(Fee_loc.rate, Fee_loc_default.rate) IS NOT NULL THEN
                                  COALESCE(Fee_loc.rate, Fee_loc_default.rate) * Gl_fee.distribution / 100.00
                                WHEN Cl_fee.is_default = 1
                                     AND Cl_fee.rate = 0 THEN
                                  Fee_type.rate * Gl_fee.distribution / 100.00
                                ELSE
                                  Cl_fee.rate * Gl_fee.distribution / 100.00
                              END
                            WHEN COALESCE(Fee_loc.rate, Fee_loc_default.rate) IS NOT NULL THEN
                              COALESCE(Fee_loc.rate, Fee_loc_default.rate)
                            WHEN Cl_fee.is_default = 1
                                 AND Cl_fee.rate = 0 THEN
                              Fee_type.rate
                            ELSE
                              Cl_fee.rate
                          END AS feeRate,
                          Cl_fee.cap_ytd_limit_amt AS capYtdLimitAmount,
                          Cl_fee.min_invoice_amt AS feeMinimumAmount,
                          Fee_type.[description] AS [description],
                          Fee_type.rate_type AS rateType,
                          Fee_type.is_based_on_location AS isBasedOnLocation,
                          Fee_type.fee_employee_type AS feeEmployeeType,
                          Fee_type.overhead_type_id AS overheadTypeId,
                          Fee_type.is_calc_on_gross_taxable AS isCalculatedOnGrossTaxable,
                          Fee_type.is_calc_on_gross_nontaxable AS isCalculatedOnGrossNontaxable,
                          Fee_type.is_calc_on_expense_taxable AS isCalculatedOnExpenseTaxable,
                          Fee_type.is_calc_on_expense_taxable AS isCalculatedOnExpenseNontaxable,
                          Fee_type.is_calc_on_fringes AS isCalculatedOnFringes,
                          Fee_type.is_calc_on_wcomp AS isCalculatedOnWComp,
                          Fee_type.is_calc_on_taxes AS isCalculatedOnTaxes,
                          Fee_type.is_calc_on_invoice_total AS isCalculatedOnInvoiceTotal,
                          Fee_type.[status] AS feeTypeStatus,
                          SUM(CASE
                                WHEN Cl_fee.is_default = 1 THEN
                                  Fee_type.not_before_client_total_gross
                                ELSE
                                  Cl_fee.not_before_client_total_gross
                              END) AS notBeforeClientTotalGross,
                          CASE
                            WHEN Cl_fee.is_default = 1 THEN
                              Fee_type.not_before_client_payroll_weeks
                            ELSE
                              Cl_fee.not_before_client_payroll_weeks
                          END AS notBeforeClientPayrollWeeks,
                          SUM(CASE
                                WHEN COALESCE(Pb_fee.is_default, -1) = 0
                                     AND COALESCE(Pb_fee.min_invoice_amt, -1) >= 0 THEN
                                  Pb_fee.min_invoice_amt
                                WHEN Cl_fee.is_default = 1 THEN
                                  Fee_type.min_invoice_amt
                                ELSE
                                  Cl_fee.min_invoice_amt
                              END) AS minimumInvoiceAmount,
                          SUM(CASE
                                WHEN COALESCE(Pb_fee.is_default, -1) = 0
                                     AND COALESCE(Pb_fee.cap_total_invoice_amt, -1) >= 0 THEN
                                  Pb_fee.cap_total_invoice_amt
                                WHEN Cl_fee.is_default = 1 THEN
                                  Fee_type.cap_total_invoice_amt
                                ELSE
                                  Cl_fee.cap_total_invoice_amt
                              END) AS capTotalInvoiceAmount,
                          SUM(CASE
                                WHEN COALESCE(Pb_fee.is_default, -1) = 0
                                     AND COALESCE(Pb_fee.min_person_invoice_amt, -1) >= 0 THEN
                                  Pb_fee.min_person_invoice_amt
                                WHEN Cl_fee.is_default = 1 THEN
                                  Fee_type.min_person_invoice_amt
                                ELSE
                                  Cl_fee.min_person_invoice_amt
                              END) AS minimumPersonInvoiceAmount,
                          SUM(CASE
                                WHEN COALESCE(Pb_fee.is_default, -1) = 0
                                     AND COALESCE(Pb_fee.cap_person_invoice_amt, -1) >= 0 THEN
                                  Pb_fee.cap_person_invoice_amt
                                WHEN Cl_fee.is_default = 1 THEN
                                  Fee_type.cap_person_invoice_amt
                                ELSE
                                  Cl_fee.cap_person_invoice_amt
                              END) AS capPersonInvoiceAmount,
                          SUM(CASE
                                WHEN COALESCE(Pb_fee.is_default, -1) = 0
                                     AND COALESCE(Pb_fee.min_person_period_invoice_amt, -1) >= 0 THEN
                                  Pb_fee.min_person_period_invoice_amt
                                WHEN Cl_fee.is_default = 1 THEN
                                  Fee_type.min_person_period_invoice_amt
                                ELSE
                                  Cl_fee.min_person_period_invoice_amt
                              END) AS minimumPersonPeriodInvoiceAmount,
                          SUM(CASE
                                WHEN COALESCE(Pb_fee.is_default, -1) = 0
                                     AND COALESCE(Pb_fee.cap_person_period_invoice_amt, -1) >= 0 THEN
                                  Pb_fee.cap_person_period_invoice_amt
                                WHEN Cl_fee.is_default = 1 THEN
                                  Fee_type.cap_person_period_invoice_amt
                                ELSE
                                  Cl_fee.cap_person_period_invoice_amt
                              END) AS capPersonPeriodInvoiceAmount,
                          SUM(CASE
                                WHEN COALESCE(Pb_fee.is_default, -1) = 0
                                     AND COALESCE(Pb_fee.min_person_day_invoice_amt, -1) >= 0 THEN
                                  Pb_fee.min_person_day_invoice_amt
                                WHEN Cl_fee.is_default = 1 THEN
                                  Fee_type.min_person_day_invoice_amt
                                ELSE
                                  Cl_fee.min_person_day_invoice_amt
                              END) AS minimumPersonDayInvoiceAmount,
                          SUM(CASE
                                WHEN COALESCE(Pb_fee.is_default, -1) = 0
                                     AND COALESCE(Pb_fee.cap_person_day_invoice_amt, -1) >= 0 THEN
                                  Pb_fee.cap_person_day_invoice_amt
                                WHEN Cl_fee.is_default = 1 THEN
                                  Fee_type.cap_person_day_invoice_amt
                                ELSE
                                  Cl_fee.cap_person_day_invoice_amt
                              END) AS capPersonDayInvoiceAmount,
                          SUM(Tcf.fringe_quantity) AS sumFeesableHours,
                          SUM(Tcf.fringe_amount) AS sumFeesableAmount,
                          Ig.project_id AS projectId
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
                                                     AND Ig.invoice_group_id = @P_Invoice_Group_Id
                                                     AND Ps.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice inv ON Ig.invoice_group_id = Inv.invoice_group_id
                                                    AND Inv.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON Pb.invoice_id = Inv.invoice_id
                                                 AND Pb.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice_Sheet ivs ON Inv.invoice_id = Ivs.invoice_id
                                                          AND Ps.eor_employee_id = Ivs.eor_employee_id
                                                          AND Ivs.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                            AND Tch.batch_id = Pb.batch_id
                                                            AND Tch.is_deleted = 0
                                                            AND tch.project_employee_id = ivs.project_employee_id
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tch.timecard_header_id = Tcha.timecard_header_id
                                                                        AND ISNULL(Tcha.is_negative_adjustment, 0) = 0
                                                                        AND (ISNULL(Tch.timecard_header_adjusted_from_id, 0) = 0
                                                                              OR Tcha.is_adjust_billing = 1)
                                                                        AND Tcha.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON Pb.project_id = Proj.project_id
                                                     AND Proj.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client cl ON Proj.client_id = Cl.client_id
                                                  AND Cl.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Day tcd ON Tch.timecard_header_id = Tcd.timecard_header_id
                                                         AND Tcd.is_deleted = 0
          INNER JOIN      Capspay.Tc_Fringe tcf ON Tch.timecard_header_id = Tcf.timecard_header_id
                                                   AND Tcf.timecard_day_id = Tcd.timecard_day_id
                                                   AND Tcf.is_deleted = 0
          INNER JOIN      Capspay.Fr_Fringe_Line frl ON Tcf.fr_fringe_line_id = Frl.fr_fringe_line_id
                                                        AND Frl.is_pay_to_employee = 0
                                                        AND Frl.is_bill_to_client = 1
                                                        AND Frl.is_deleted = 0
          INNER JOIN      Capspay.Su_Location loc ON ISNULL(Tcd.location_id, Tch.location_id) = Loc.location_id
                                                     AND Loc.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = Emp.eor_employee_id
                                                         AND Cl.eor_id = Emp.eor_id
                                                         AND Emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON Emp_m.eor_employee_master_id = Emp.eor_employee_master_id
                                                                  AND Emp_m.is_deleted = 0
          INNER JOIN      Capspay.Aa_Employee_Type emp_type ON Emp.employee_type_id = Emp_type.employee_type_id
                                                               AND Emp_type.is_deleted = 0
          INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON COALESCE(Tcf.schedule_occupation_id, Tcd.schedule_occupation_id) = Sched_occ.schedule_occupation_id
                                                                      AND Sched_occ.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client_Fee cl_fee ON Cl_fee.client_id = Cl.client_id
                                                          AND Cl_fee.is_deleted = 0
															AND cl_fee.Effective_Date=(SELECT MAX(fee.Effective_Date)
																				FROM CapsPay.Cl_Client_Fee fee
																				WHERE fee.Client_Fee_Id=cl_fee.Client_Fee_Id
																				AND fee.Effective_Date<=ig.Pay_Date
																				AND fee.Effective_Date<= GETDATE()
																				AND (CASE WHEN fee.Expiry_Date IS NOT NULL
																				THEN
                                                                                 fee.Expiry_Date
																				 ELSE
																				 DATEADD(DAY,1,ig.Pay_Date)
																				 END )>ig.Pay_Date)
          INNER JOIN      Capspay.Cf_Fee_Type fee_type ON Cl_fee.fee_type_id = Fee_type.fee_type_id
                                                          AND Fee_type.is_calc_on_fringes = 1
                                                          AND Fee_type.is_based_on_wcomp = 0
                                                          AND (((Fee_type.fee_employee_type = 'All')
                                                                 OR (COALESCE(Fee_type.fee_employee_type, '') <= ' '))
                                                                OR (Fee_type.fee_employee_type = 'Corporate'
                                                                    AND Emp_type.employee_type = 'Corp')
                                                                OR (Fee_type.fee_employee_type = 'Non-Corporate'
                                                                    AND Emp_type.employee_type != 'Corp'))
                                                          AND Fee_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Pa_Batch_Fee pb_Fee ON Cl_fee.fee_type_id = Pb_fee.fee_type_id
                                                         AND Pb.batch_id = Pb_fee.batch_id
                                                         AND Pb_fee.is_flat_fee_for_batch = 0
                                                         AND Pb_fee.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Client_Fee_Loc fee_loc ON Cl_fee.fee_type_id = Fee_loc.fee_type_id
                                                               AND Fee_loc.client_id = Cl.client_id
                                                               AND Fee_loc.location_id = Loc.location_id
                                                               AND Fee_loc.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Client_Fee_Loc fee_loc_Default ON Cl_fee.fee_type_id = Fee_loc_default.fee_type_id
                                                                       AND Fee_loc_default.client_id IS NULL
                                                                       AND Fee_loc_default.location_id = Loc.location_id
                                                                       AND Fee_loc_default.is_deleted = 0
                                                                       AND Fee_loc.fee_type_id IS NULL
          INNER JOIN      Capspay.Hg_Schedule sched ON Sched_occ.schedule_id = Sched.schedule_id
                                                       AND Sched.is_deleted = 0
          INNER JOIN      Capspay.Hg_Union_Contract un_cont ON Sched.union_contract_id = Un_cont.union_contract_id
                                                               AND Un_cont.is_deleted = 0
          LEFT OUTER JOIN Capspay.Ax_Union_Local un ON Un_cont.union_local_id = Un.union_local_id
                                                       AND Un.is_deleted = 0
                                                       AND Fee_type.union_local_id IS NOT NULL
                                                       AND Un.union_local_id = Fee_type.union_local_id
          LEFT OUTER JOIN Capspay.Cf_Fee_Gl gl_Fee ON Cl_fee.fee_type_id = Gl_fee.fee_type_id
                                                      AND Fee_type.is_replace_billing_taxes = 1
                                                      AND Gl_fee.is_deleted = 0
          LEFT OUTER JOIN Capspay.Pr_Gl_Acct gl ON Gl.glacct_id = Gl_fee.glacct_id
                                                   AND Gl.is_deleted = 0
          LEFT OUTER JOIN Capspay.Pr_Gl_Acct glf ON Glf.glacct_id = Fee_type.glacct_id
                                                    AND Glf.is_deleted = 0
          WHERE           Ig.is_sent_to_accounting = 0
                          AND Ig.is_deleted = 0
                          AND ISNULL(tcha.is_negative_adjustment, 0) = 0
						  AND ISNULL(tcha.Is_Do_Not_ReCalculate_Handling_Fees, 0) = 0
                          AND Ig.invoice_group_id = @P_Invoice_Group_Id
                          AND (Fee_type.union_local_id IS NULL
                                OR Un.union_local_id = Fee_type.union_local_id)
                          AND ((Fee_type.is_based_on_location = 0)
                                OR ((Fee_loc.location_id = Loc.location_id)
                                    AND ((Fee_type.is_based_on_location = 1
                                          AND COALESCE(Fee_loc.rate, Fee_loc_default.rate) IS NOT NULL
                                          AND Fee_loc.rate > 0)
                                          OR (COALESCE(Fee_loc.rate, Fee_loc_default.rate) IS NULL
                                              AND Pb_fee.rate IS NOT NULL
                                              AND Pb_fee.rate > 0)
                                          OR (COALESCE(Fee_loc.rate, Fee_loc_default.rate) IS NULL
                                              AND Pb_fee.rate IS NULL
                                              AND Cl_fee.is_default = 1
                                              AND Fee_type.rate > 0)
                                          OR (COALESCE(Fee_loc.rate, Fee_loc_default.rate) IS NULL
                                              AND Pb_fee.rate IS NULL
                                              AND Cl_fee.is_default = 0
                                              AND Cl_fee.rate > 0))))
          GROUP           BY
            Tcf.fr_fringe_line_id,
            Fee_type.fee_type_id,
            Emp.eor_employee_id,
            Emp_m.ssn,
            Emp_m.last_name,
            Emp_m.first_name,
            Emp_type.employee_type,
            COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency),
            Pb.batch_id,
            Pb.work_start_date,
            Tcf.timecard_header_id,
            invoice_sheet_id,
            YEAR(Pb.work_start_date),
            CASE
              WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN
                work_period_d
              WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN
                work_period_w
              WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN
                work_period_bw
              WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN
                work_period_sm
              WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN
                work_period_m
              WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN
                work_period_q
              WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN
                work_period_sa
              WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN
                work_period_a
              ELSE
                work_period_w
            END,
            CASE
              WHEN COALESCE(Loc.geocode, '') > ' ' THEN
                Loc.geocode
              ELSE
                '99-999-999999'
            END,
            COALESCE(Loc.loc_state, 'XX'),
            Tcd.g_date,
            Sched_occ.schedule_occupation_id,
            Tcf.tk1_val,
            Tcf.tk2_val,
            Tcf.tk3_val,
            Tcf.tk4_val,
            Tcf.tk5_val,
            Tcf.tk6_val,
            Tcf.tk7_val,
            Tcf.tk8_val,
            Tcf.tk9_val,
            Tcf.tk10_val,
            ISNULL(Gl.gl_acct, Glf.gl_acct),
            COALESCE(Gl_fee.distribution, 100.00),
            CASE
              WHEN COALESCE(Gl_fee.distribution, 0) > 0 THEN
                CASE
                  WHEN COALESCE(Fee_loc.rate, Fee_loc_default.rate) IS NOT NULL THEN
                    COALESCE(Fee_loc.rate, Fee_loc_default.rate) * Gl_fee.distribution / 100.00
                  WHEN Cl_fee.is_default = 1
                       AND Cl_fee.rate = 0 THEN
                    Fee_type.rate * Gl_fee.distribution / 100.00
                  ELSE
                    Cl_fee.rate * Gl_fee.distribution / 100.00
                END
              WHEN COALESCE(Fee_loc.rate, Fee_loc_default.rate) IS NOT NULL THEN
                COALESCE(Fee_loc.rate, Fee_loc_default.rate)
              WHEN Cl_fee.is_default = 1
                   AND Cl_fee.rate = 0 THEN
                Fee_type.rate
              ELSE
                Cl_fee.rate
            END,
            Cl_fee.cap_ytd_limit_amt,
            Cl_fee.min_invoice_amt,
            Fee_type.[description],
            Fee_type.rate_type,
            Fee_type.is_based_on_location,
            Fee_type.fee_employee_type,
            Fee_type.overhead_type_id,
            Fee_type.is_calc_on_gross_taxable,
            Fee_type.is_calc_on_gross_nontaxable,
            Fee_type.is_calc_on_expense_taxable,
            Fee_type.is_calc_on_expense_taxable,
            Fee_type.is_calc_on_fringes,
            Fee_type.is_calc_on_wcomp,
            Fee_type.is_calc_on_taxes,
            Fee_type.is_calc_on_invoice_total,
            Fee_type.[status],
            CASE
              WHEN Cl_fee.is_default = 1 THEN
                Fee_type.not_before_client_payroll_weeks
              ELSE
                Cl_fee.not_before_client_payroll_weeks
            END,
            Ig.project_id;
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH;
  END;

GO 
