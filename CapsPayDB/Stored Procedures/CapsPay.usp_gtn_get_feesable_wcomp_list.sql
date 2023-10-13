SET QUOTED_IDENTIFIER ON

GO

SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[usp_gtn_get_feesable_wcomp_list] @P_Invoice_Group_Id BIGINT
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
          SELECT          Wcbill.wc_code_id AS wcCodeId,
                          Wc_fee.fee_type_id AS feeTypeId,
                          Emp.eor_employee_id AS eorEmployeeId,
                          Emp_m.ssn AS ssn,
                          Emp_m.last_name AS lastName,
                          Emp_m.first_name AS firstName,
                          Emp_type.employee_type AS employeeType,
                          COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) AS payFrequency,
                          Pb.batch_id AS batchId,
                          Pb.work_start_date AS startOfWeek,
                          Wcbill.timecard_header_id AS timecardHeaderId,
                          Ivs.invoice_sheet_id AS invoiceSheetId,
                          YEAR(Pb.work_start_date) AS workYear,
                          CASE
                            WHEN  COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN
                              work_period_d
                            WHEN  COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN
                              work_period_w
                            WHEN  COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN
                              work_period_bw
                            WHEN  COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN
                              work_period_sm
                            WHEN  COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN
                              work_period_m
                            WHEN  COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN
                              work_period_q
                            WHEN  COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN
                              work_period_sa
                            WHEN  COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN
                              work_period_a
                            ELSE
                              work_period_w
                          END AS Workperiod,
                          CASE
                            WHEN COALESCE(Loc.geocode, '') > ' ' THEN
                              Loc.geocode
                            ELSE
                              '99-999-999999'
                          END AS workGeoCode,
                          COALESCE(Loc.loc_state, 'XX') AS State,
                          Wcbill.work_date AS workStartDate,
                          '' AS payCode,
                          0 AS payRate,
                          0 AS multiplier,
                          Sched_occ.schedule_occupation_id AS contractUnionScheduleOccupationId,
                          Wcbill.tk1_val AS tk1Value,
                          Wcbill.tk2_val AS tk2Value,
                          Wcbill.tk3_val AS tk3Value,
                          Wcbill.tk4_val AS tk4Value,
                          Wcbill.tk5_val AS tk5Value,
                          Wcbill.tk6_val AS tk6Value,
                          Wcbill.tk7_val AS tk7Value,
                          Wcbill.tk8_val AS tk8Value,
                          Wcbill.tk9_val AS tk9Value,
                          Wcbill.tk10_val AS tk10Value,
                          CASE
                            WHEN Pb_fee.rate IS NOT NULL THEN
                              IIF(pb_fee.is_default = 1
                                  AND pb_fee.rate = 0, Fee_type.rate, pb_fee.rate)
                            WHEN Cl_fee.is_default = 1
                                 AND Cl_fee.rate = 0 THEN
                              Fee_type.rate
                            ELSE
                              Cl_fee.rate
                          END AS feeRate,
                          Cl_fee.cap_ytd_limit_amt AS capYtdLimitAmount,
                          Cl_fee.min_invoice_amt AS feeMinimumAmount,
                          Fee_type.[description] AS description,
                          Fee_type.rate_type AS rateType,
                          Fee_type.is_based_on_location AS isBasedOnLocation,
                          Fee_type.fee_employee_type AS feeEmployeeType,
                          Fee_type.overhead_type_id AS overheadTypeId,
                          Fee_type.is_calc_on_wcomp AS isCalculatedOnGrossTaxable,
                          Fee_type.is_calc_on_fringes AS isCalculatedOnFringes,
                          Fee_type.is_calc_on_wcomp AS isCalculatedOnWComp,
                          Fee_type.is_calc_on_taxes AS isCalculatedOnTaxes,
                          Fee_type.is_calc_on_invoice_total AS isCalculatedOnInvoiceTotal,
                          Fee_type.status AS feeTypeStatus,
                          SUM(IIF(Cl_fee.is_default = 1, Fee_type.not_before_client_total_gross, Cl_fee.not_before_client_total_gross)) AS notBeforeClientTotalGross,
                          SUM(IIF(Cl_fee.is_default = 1, Fee_type.not_before_client_payroll_weeks, Cl_fee.not_before_client_payroll_weeks)) AS notBeforeClientPayrollWeeks,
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
                          SUM(Wcbill.amount_billed_on) AS sumFeesableHours,
                          SUM(Wcbill.amount) AS sumFeesableAmount,
                          Ig.project_id AS projectId
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
                                                     AND Ig.invoice_group_id = @P_Invoice_Group_Id
                                                     AND Ps.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice inv ON Ig.invoice_group_id = Inv.invoice_group_id
                                                    AND Inv.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice_Sheet ivs ON Inv.invoice_id = Ivs.invoice_id
                                                          AND Ivs.eor_employee_id = Ps.eor_employee_id
                                                          AND Ivs.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                            AND Tch.is_deleted = 0
                                                            AND tch.project_employee_id = ivs.project_employee_id
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                        AND ISNULL(tcha.is_negative_adjustment, 0) = 0
          INNER JOIN      Capspay.Pa_Batch pb ON Tch.batch_id = Pb.batch_id
                                                 AND Pb.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON Pb.project_id = Proj.project_id
                                                     AND Proj.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client cl ON Proj.client_id = Cl.client_id
                                                  AND Cl.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Billing_Workers_Comp wcBill ON Tch.timecard_header_id = Wcbill.timecard_header_id
                                                                             AND Tch.timecard_header_id = Wcbill.timecard_header_id
                                                                             AND Wcbill.wc_code_id IS NOT NULL
                                                                             AND Wcbill.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Day tcd ON Wcbill.timecard_header_id = Tcd.timecard_header_id
                                                         AND Wcbill.work_date = Tcd.g_date
                                                         AND Tcd.is_deleted = 0
          INNER JOIN      Capspay.Su_Location loc ON COALESCE(Tcd.location_id, Tch.location_id) = Loc.location_id
                                                     AND Loc.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = Emp.eor_employee_id
                                                         AND Cl.eor_id = Emp.eor_id
                                                         AND Emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON Emp_m.eor_employee_master_id = Emp.eor_employee_master_id
                                                                  AND Emp_m.is_deleted = 0
          INNER JOIN      Capspay.Aa_Employee_Type emp_type ON Emp.employee_type_id = Emp_type.employee_type_id
                                                               AND Emp_type.is_deleted = 0
          INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON Sched_occ.schedule_occupation_id = COALESCE(Wcbill.schedule_occupation_id, Tcd.schedule_occupation_id)
                                                                      AND Sched_occ.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client_Fee cl_fee ON Cl_fee.client_id = Cl.client_id
                                                          AND Cl_fee.is_deleted = 0
														  AND cl_fee.Effective_Date=(SELECT MAX(fee.Effective_Date)
																				FROM CapsPay.Cl_Client_Fee fee
																				WHERE fee.Client_Fee_Id=cl_fee.Client_Fee_Id
																				AND fee.Effective_Date<=ig.Pay_Date
																				AND (CASE WHEN fee.Expiry_Date IS NOT NULL
																				THEN
                                                                                 fee.Expiry_Date
																				 ELSE
																				 DATEADD(DAY,1,ig.Pay_Date)
																				 END )>ig.Pay_Date
																				AND fee.Is_Deleted=0)
          INNER JOIN      Capspay.Cf_Fee_Type fee_type ON Cl_fee.fee_type_id = Fee_type.fee_type_id
                                                          AND Fee_type.is_calc_on_wcomp = 1
                                                          AND Fee_type.is_based_on_wcomp = 1
                                                          AND (((Fee_type.fee_employee_type = 'All')
                                                                 OR (COALESCE(Fee_type.fee_employee_type, '') <= ' '))
                                                                OR (Fee_type.fee_employee_type = 'Corporate'
                                                                    AND Emp_type.employee_type = 'Corp')
                                                                OR (Fee_type.fee_employee_type = 'Non-Corporate'
                                                                    AND Emp_type.employee_type != 'Corp'))
                                                          AND Fee_type.is_deleted = 0
          INNER JOIN      Capspay.Hg_Schedule sched ON Sched_occ.schedule_id = Sched.schedule_id
                                                       AND Sched.is_deleted = 0
          INNER JOIN      Capspay.Hg_Union_Contract un_cont ON Sched.union_contract_id = Un_cont.union_contract_id
                                                               AND Un_cont.is_deleted = 0
          LEFT JOIN       Capspay.Cf_Fee_Wcomp wc_fee ON Wc_fee.work_comp_type = Sched_occ.wcomp_type_code
                                                         AND Wc_fee.fee_type_id = Cl_fee.fee_type_id
                                                         AND Wc_fee.fee_type_id = Fee_type.fee_type_id
                                                         AND Wc_fee.is_deleted = 0
          LEFT OUTER JOIN Capspay.Pa_Batch_Fee pb_fee ON Pb.batch_id = Pb_fee.batch_id
                                                         AND Cl_fee.fee_type_id = Pb_fee.fee_type_id
                                                         AND Pb_fee.fee_type_id = Fee_type.fee_type_id
                                                         AND Pb_fee.is_flat_fee_for_batch = 0
                                                         AND Pb_fee.is_deleted = 0
          LEFT OUTER JOIN Capspay.Ax_Union_Local un ON Un_cont.union_local_id = Un.union_local_id
                                                       AND Un.is_deleted = 0
                                                       AND Fee_type.union_local_id IS NOT NULL
                                                       AND Un.union_local_id = Fee_type.union_local_id
          WHERE           Ig.is_sent_to_accounting = 0
                          AND Ig.is_deleted = 0
                          AND ISNULL(tcha.is_negative_adjustment, 0) = 0
						  AND ISNULL(tcha.Is_Do_Not_ReCalculate_Handling_Fees, 0) = 0
                          AND Ig.invoice_group_id = @P_Invoice_Group_Id
                          AND (Fee_type.union_local_id IS NULL
                                OR Un.union_local_id = Fee_type.union_local_id)
                          AND (Fee_type.is_based_on_location = 0)
                          AND ((Wc_fee.work_comp_type IS NOT NULL
                                AND Fee_type.is_exclude_wcomp = 0) ---- Ticket --2347 - Add Exclude WC Type
                                OR (Wc_fee.work_comp_type IS NULL
                                    AND Fee_type.is_exclude_wcomp = 1))
          GROUP           BY
            Wcbill.wc_code_id,
            Wc_fee.fee_type_id,
            Emp.eor_employee_id,
            Emp_m.ssn,
            Emp_m.last_name,
            Emp_m.first_name,
            Emp_type.employee_type,
			COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency),
            Pb.batch_id,
            Pb.work_start_date,
            Wcbill.timecard_header_id,
            Ivs.invoice_sheet_id,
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
            Wcbill.work_date,
            Sched_occ.schedule_occupation_id,
            Wcbill.tk1_val,
            Wcbill.tk2_val,
            Wcbill.tk3_val,
            Wcbill.tk4_val,
            Wcbill.tk5_val,
            Wcbill.tk6_val,
            Wcbill.tk7_val,
            Wcbill.tk8_val,
            Wcbill.tk9_val,
            Wcbill.tk10_val,
            CASE
              WHEN pb_fee.rate IS NOT NULL THEN
                IIF(pb_fee.is_default = 1
                    AND pb_fee.rate = 0, Fee_type.rate, pb_fee.rate)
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
            Fee_type.is_calc_on_wcomp,
            Fee_type.is_calc_on_fringes,
            Fee_type.is_calc_on_wcomp,
            Fee_type.is_calc_on_taxes,
            Fee_type.is_calc_on_invoice_total,
            Fee_type.[status],
            Ig.project_id
          UNION
          ----
          ---- Not Based on WC Type
          ---- 
          SELECT          Wcbill.wc_code_id AS Idwccode,
                          Fee_type.fee_type_id AS Idfeetype,
                          Emp.eor_employee_id AS Ideoremployee,
                          Emp_m.ssn AS Ssn,
                          Emp_m.last_name AS Lastname,
                          Emp_m.first_name AS Firstname,
                          Emp_type.employee_type AS Employeetype,
                          COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) AS Payfrequency,
                          Pb.batch_id AS Idbatch,
                          Pb.work_start_date AS Startofweek,
                          Wcbill.timecard_header_id AS Idtimecardheader,
                          Ivs.invoice_sheet_id AS Idinvoicesheet,
                          YEAR(Pb.work_start_date) AS Workyear,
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
                          END AS Workperiod,
                          CASE
                            WHEN COALESCE(Loc.geocode, '') > ' ' THEN
                              Loc.geocode
                            ELSE
                              '99-999-999999'
                          END AS Workgeocode,
                          COALESCE(Loc.loc_state, 'XX') AS State,
                          Wcbill.work_date AS Workstartdate,
                          '' AS Paycode,
                          0 AS Payrate,
                          0 AS Multiplier,
                          Sched_occ.schedule_occupation_id AS Idscheduleoccupation,
                          Wcbill.tk1_val AS Tk1,
                          Wcbill.tk2_val AS Tk2,
                          Wcbill.tk3_val AS Tk3,
                          Wcbill.tk4_val AS Tk4,
                          Wcbill.tk5_val AS Tk5,
                          Wcbill.tk6_val AS Tk6,
                          Wcbill.tk7_val AS Tk7,
                          Wcbill.tk8_val AS Tk8,
                          Wcbill.tk9_val AS Tk9,
                          Wcbill.tk10_val AS Tk10,
                          CASE
                            WHEN Pb_fee.rate IS NOT NULL THEN
                              IIF(pb_fee.is_default = 1
                                  AND pb_fee.rate = 0, Fee_type.rate, pb_fee.rate)
                            WHEN Cl_fee.is_default = 1
                                 AND Cl_fee.rate = 0 THEN
                              Fee_type.rate
                            ELSE
                              Cl_fee.rate
                          END AS Feerate,
                          Cl_fee.cap_ytd_limit_amt AS Capytdlimitamt,
                          Cl_fee.min_invoice_amt AS Feeminamt,
                          Fee_type.[description] AS Description,
                          Fee_type.rate_type AS Ratetype,
                          Fee_type.is_based_on_location AS Isbasedonlocation,
                          Fee_type.fee_employee_type AS Employee_type,
                          Fee_type.overhead_type_id AS Idoverhead_type,
                          Fee_type.is_calc_on_wcomp AS Iscalcongross,
                          Fee_type.is_calc_on_fringes AS Iscalconfringes,
                          Fee_type.is_calc_on_wcomp AS Iscalconwcomp,
                          Fee_type.is_calc_on_taxes AS Iscalcontaxes,
                          Fee_type.is_calc_on_invoice_total AS Iscalconinvoicetotal,
                          Fee_type.[status] AS Feetypestatus,
                          SUM(CASE
                                WHEN Cl_fee.is_default = 1 THEN
                                  Fee_type.not_before_client_total_gross
                                ELSE
                                  Cl_fee.not_before_client_total_gross
                              END) AS Notbeforeclienttotalgross,
                          SUM(CASE
                                WHEN Cl_fee.is_default = 1 THEN
                                  Fee_type.not_before_client_payroll_weeks
                                ELSE
                                  Cl_fee.not_before_client_payroll_weeks
                              END) AS Notbeforeclientpayrollweeks,
                          SUM(CASE
                                WHEN COALESCE(Pb_fee.is_default, -1) = 0
                                     AND COALESCE(Pb_fee.min_invoice_amt, -1) >= 0 THEN
                                  Pb_fee.min_invoice_amt
                                WHEN Cl_fee.is_default = 1 THEN
                                  Fee_type.min_invoice_amt
                                ELSE
                                  Cl_fee.min_invoice_amt
                              END) AS Mininvoiceamt,
                          SUM(CASE
                                WHEN COALESCE(Pb_fee.is_default, -1) = 0
                                     AND COALESCE(Pb_fee.cap_total_invoice_amt, -1) >= 0 THEN
                                  Pb_fee.cap_total_invoice_amt
                                WHEN Cl_fee.is_default = 1 THEN
                                  Fee_type.cap_total_invoice_amt
                                ELSE
                                  Cl_fee.cap_total_invoice_amt
                              END) AS Captotalinvoiceamt,
                          SUM(CASE
                                WHEN COALESCE(Pb_fee.is_default, -1) = 0
                                     AND COALESCE(Pb_fee.min_person_invoice_amt, -1) >= 0 THEN
                                  Pb_fee.min_person_invoice_amt
                                WHEN Cl_fee.is_default = 1 THEN
                                  Fee_type.min_person_invoice_amt
                                ELSE
                                  Cl_fee.min_person_invoice_amt
                              END) AS Minpersoninvoiceamt,
                          SUM(CASE
                                WHEN COALESCE(Pb_fee.is_default, -1) = 0
                                     AND COALESCE(Pb_fee.cap_person_invoice_amt, -1) >= 0 THEN
                                  Pb_fee.cap_person_invoice_amt
                                WHEN Cl_fee.is_default = 1 THEN
                                  Fee_type.cap_person_invoice_amt
                                ELSE
                                  Cl_fee.cap_person_invoice_amt
                              END) AS Cappersoninvoiceamt,
                          SUM(CASE
                                WHEN COALESCE(Pb_fee.is_default, -1) = 0
                                     AND COALESCE(Pb_fee.min_person_period_invoice_amt, -1) >= 0 THEN
                                  Pb_fee.min_person_period_invoice_amt
                                WHEN Cl_fee.is_default = 1 THEN
                                  Fee_type.min_person_period_invoice_amt
                                ELSE
                                  Cl_fee.min_person_period_invoice_amt
                              END) AS Minpersonperiodinvoiceamt,
                          SUM(CASE
                                WHEN COALESCE(Pb_fee.is_default, -1) = 0
                                     AND COALESCE(Pb_fee.cap_person_period_invoice_amt, -1) >= 0 THEN
                                  Pb_fee.cap_person_period_invoice_amt
                                WHEN Cl_fee.is_default = 1 THEN
                                  Fee_type.cap_person_period_invoice_amt
                                ELSE
                                  Cl_fee.cap_person_period_invoice_amt
                              END) AS Cappersonperiodinvoiceamt,
                          SUM(CASE
                                WHEN COALESCE(Pb_fee.is_default, -1) = 0
                                     AND COALESCE(Pb_fee.min_person_day_invoice_amt, -1) >= 0 THEN
                                  Pb_fee.min_person_day_invoice_amt
                                WHEN Cl_fee.is_default = 1 THEN
                                  Fee_type.min_person_day_invoice_amt
                                ELSE
                                  Cl_fee.min_person_day_invoice_amt
                              END) AS Minpersondayinvoiceamt,
                          SUM(CASE
                                WHEN COALESCE(Pb_fee.is_default, -1) = 0
                                     AND COALESCE(Pb_fee.cap_person_day_invoice_amt, -1) >= 0 THEN
                                  Pb_fee.cap_person_day_invoice_amt
                                WHEN Cl_fee.is_default = 1 THEN
                                  Fee_type.cap_person_day_invoice_amt
                                ELSE
                                  Cl_fee.cap_person_day_invoice_amt
                              END) AS Cappersondayinvoiceamt,
                          SUM(Wcbill.amount_billed_on) AS Sumfeesablehours,
                          SUM(Wcbill.amount) AS Sumfeesableamount,
                          Ig.project_id AS Projectid
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
                                                     AND Ig.invoice_group_id = @P_Invoice_Group_Id
                                                     AND Ps.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice inv ON Ig.invoice_group_id = Inv.invoice_group_id
                                                    AND Inv.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice_Sheet ivs ON Inv.invoice_id = Ivs.invoice_id
                                                          AND Ivs.eor_employee_id = Ps.eor_employee_id
                                                          AND Ivs.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                            AND Tch.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                        AND ISNULL(ISNULL(tcha.is_negative_adjustment, 0), 0) = 0
                                                                        AND (COALESCE(Tch.timecard_header_adjusted_from_id, 0) = 0
                                                                              OR Tcha.is_adjust_billing = 1)
                                                                        AND Tcha.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON Tch.batch_id = Pb.batch_id
                                                 AND Pb.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON Pb.project_id = Proj.project_id
                                                     AND Proj.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client cl ON Proj.client_id = Cl.client_id
                                                  AND Cl.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Billing_Workers_Comp wcBill ON Tch.timecard_header_id = Wcbill.timecard_header_id
                                                                             AND Tch.timecard_header_id = Wcbill.timecard_header_id
                                                                             AND Wcbill.wc_code_id IS NOT NULL
                                                                             AND Wcbill.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Day tcd ON Wcbill.timecard_header_id = Tcd.timecard_header_id
                                                         AND Wcbill.work_date = Tcd.g_date
                                                         AND Tcd.is_deleted = 0
          INNER JOIN      Capspay.Su_Location loc ON COALESCE(Tcd.location_id, Tch.location_id) = Loc.location_id
                                                     AND Loc.is_deleted = 0
          INNER JOIN      Capspay.Em_Project_Employee proj_emp ON Tch.project_employee_id = Proj_emp.project_employee_id
                                                                  AND Proj_emp.is_deleted = 0
          INNER JOIN      Capspay.Em_Employee cl_emp ON Proj_emp.employee_id = Cl_emp.employee_id
                                                        AND Cl_emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON Ps.eor_employee_id = Emp.eor_employee_id
                                                         AND Cl.eor_id = Emp.eor_id
                                                         AND Emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON Emp_m.eor_employee_master_id = Emp.eor_employee_master_id
                                                                  AND Emp_m.is_deleted = 0
          INNER JOIN      Capspay.Aa_Employee_Type emp_type ON Emp.employee_type_id = Emp_type.employee_type_id
                                                               AND Emp_type.is_deleted = 0
          INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON COALESCE(Wcbill.schedule_occupation_id, Tcd.schedule_occupation_id) = Sched_occ.schedule_occupation_id
                                                                      AND Sched_occ.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client_Fee cl_fee ON Cl_fee.client_id = Cl.client_id
                                                          AND Cl_fee.is_deleted = 0
														  AND cl_fee.Effective_Date=(SELECT MAX(fee.Effective_Date)
																				FROM CapsPay.Cl_Client_Fee fee
																				WHERE fee.Client_Fee_Id=cl_fee.Client_Fee_Id
																				AND fee.Effective_Date<=ig.Pay_Date
																				AND (CASE WHEN fee.Expiry_Date IS NOT NULL
																				THEN
                                                                                 fee.Expiry_Date
																				 ELSE
																				 DATEADD(DAY,1,ig.Pay_Date)
																				 END )>ig.Pay_Date
																				AND fee.Is_Deleted=0)
          INNER JOIN      Capspay.Cf_Fee_Type fee_type ON Cl_fee.fee_type_id = Fee_type.fee_type_id
                                                          AND Fee_type.is_calc_on_wcomp = 1
                                                          AND Fee_type.is_based_on_wcomp = 0
                                                          AND (((Fee_type.fee_employee_type = 'All')
                                                                 OR (COALESCE(Fee_type.fee_employee_type, '') <= ' '))
                                                                OR (Fee_type.fee_employee_type = 'Corporate'
                                                                    AND Emp_type.employee_type = 'Corp')
                                                                OR (Fee_type.fee_employee_type = 'Non-Corporate'
                                                                    AND Emp_type.employee_type != 'Corp'))
                                                          AND Fee_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Pa_Batch_Fee pb_fee ON Cl_fee.fee_type_id = Pb_fee.fee_type_id
                                                         AND Pb.batch_id = Pb_fee.batch_id
                                                         AND Pb_fee.is_flat_fee_for_batch = 0
                                                         AND Pb_fee.is_deleted = 0
          INNER JOIN      Capspay.Hg_Schedule sched ON Sched_occ.schedule_id = Sched.schedule_id
                                                       AND Sched.is_deleted = 0
          INNER JOIN      Capspay.Hg_Union_Contract un_cont ON Sched.union_contract_id = Un_cont.union_contract_id
                                                               AND Un_cont.is_deleted = 0
          LEFT OUTER JOIN Capspay.Ax_Union_Local un ON Un_cont.union_local_id = Un.union_local_id
                                                       AND Un.is_deleted = 0
                                                       AND Fee_type.union_local_id IS NOT NULL
                                                       AND Un.union_local_id = Fee_type.union_local_id
          WHERE           Ig.invoice_group_id = @P_Invoice_Group_Id
                          AND Ig.is_deleted = 0
                          AND ISNULL(tcha.is_negative_adjustment, 0) = 0
						  AND ISNULL(tcha.Is_Do_Not_ReCalculate_Handling_Fees, 0) = 0
                          AND (Fee_type.union_local_id IS NULL
                                OR Un.union_local_id = Fee_type.union_local_id)
                          AND (Fee_type.is_based_on_location = 0)
          GROUP           BY
            Wcbill.wc_code_id,
            Fee_type.fee_type_id,
            Emp.eor_employee_id,
            Emp_m.ssn,
            Emp_m.last_name,
            Emp_m.first_name,
            Emp_type.employee_type,
            COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency),
            Pb.batch_id,
            Pb.work_start_date,
            Wcbill.timecard_header_id,
            Ivs.invoice_sheet_id,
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
            Wcbill.work_date,
            Sched_occ.schedule_occupation_id,
            Wcbill.tk1_val,
            Wcbill.tk2_val,
            Wcbill.tk3_val,
            Wcbill.tk4_val,
            Wcbill.tk5_val,
            Wcbill.tk6_val,
            Wcbill.tk7_val,
            Wcbill.tk8_val,
            Wcbill.tk9_val,
            Wcbill.tk10_val,
            CASE
              WHEN Pb_fee.rate IS NOT NULL THEN
                IIF(pb_fee.is_default = 1
                    AND pb_fee.rate = 0, Fee_type.rate, pb_fee.rate)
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
            Fee_type.is_calc_on_wcomp,
            Fee_type.is_calc_on_fringes,
            Fee_type.is_calc_on_wcomp,
            Fee_type.is_calc_on_taxes,
            Fee_type.is_calc_on_invoice_total,
            Fee_type.[status],
            Ig.project_id
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END

GO 
