DROP PROCEDURE [CapsPay].[usp_gtn_get_feesable_fringe_list]

Go

CREATE PROCEDURE [CapsPay].[usp_gtn_get_feesable_fringe_list] @P_Invoice_Group_Id BIGINT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      BEGIN Try
          IF @P_Invoice_Group_Id IS NULL
            RETURN;

          ----
          ---- Based on WC Type
          ---- 
          SELECT          Tcf.fr_fringe_line_id AS Idfrfringeline,
                          Wc_fee.fee_type_id AS Idfeetype,
                          Emp.eor_employee_id AS Ideoremployee,
                          Emp_m.ssn AS Ssn,
                          Emp_m.last_name AS Lastname,
                          Emp_m.first_name AS Firstname,
                          Emp_type.employee_type AS Employeetype,
                          Emp.pay_frequency AS Payfrequency,
                          Pb.batch_id AS Idbatch,
                          Pb.work_start_date AS Startofweek,
                          Tcf.timecard_header_id AS Idtimecardheader,
                          invoice_sheet_id AS Idinvoicesheet,
                          YEAR(Pb.work_start_date) AS Workyear,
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
                          CASE
                            WHEN COALESCE(Loc.geocode, '') > ' ' THEN
                              Loc.geocode
                            ELSE
                              '99-999-999999'
                          END AS Workgeocode,
                          COALESCE(Loc.loc_state, 'XX') AS State,
                          Tcd.g_date AS Workstartdate,
                          '' AS Paycode,
                          0 AS Payrate,
                          0 AS Multiplier,
                          Sched_occ.schedule_occupation_id AS Idscheduleoccupation,
                          Tcf.tk1_val AS Tk1,
                          Tcf.tk2_val AS Tk2,
                          Tcf.tk3_val AS Tk3,
                          Tcf.tk4_val AS Tk4,
                          Tcf.tk5_val AS Tk5,
                          Tcf.tk6_val AS Tk6,
                          Tcf.tk7_val AS Tk7,
                          Tcf.tk8_val AS Tk8,
                          Tcf.tk9_val AS Tk9,
                          Tcf.tk10_val AS Tk10,
                          isnull(Gl.gl_acct, Glf.gl_acct) AS Acctid,
                          0 AS Idtaxtype,
                          COALESCE(Gl_fee.distribution, 100.00) AS Distribution,
                          iif(COALESCE(Gl_fee.distribution, 0) > 0, iif(COALESCE(Fee_loc.rate, Fee_loc_default.rate) IS NOT NULL, COALESCE(Fee_loc.rate, Fee_loc_default.rate) * Gl_fee.distribution /
                                                                                                                                  100.00,
                                                                    iif(Cl_fee.is_default = 1
                                                                        AND
                                                                    Cl_fee.rate = 0,
                                                                                                              Fee_type.rate * Gl_fee.distribution / 100.00, Cl_fee.rate * Gl_fee.distribution / 100.00))
                          ,
                          iif(COALESCE(Fee_loc.rate, Fee_loc_default.rate) IS NOT NULL, COALESCE(Fee_loc.rate, Fee_loc_default.rate), iif(Cl_fee.is_default = 1
                                                                                                                                          AND Cl_fee.rate = 0, Fee_type.rate, Cl_fee.rate))) AS Feerate,
                          Cl_fee.cap_ytd_limit_amt AS Capytdlimitamt,
                          Cl_fee.min_invoice_amt AS Feeminamt,
                          Fee_type.[description] AS Description,
                          Fee_type.rate_type AS Ratetype,
                          Fee_type.is_based_on_location AS Isbasedonlocation,
                          Fee_type.fee_employee_type AS Employee_type,
                          Fee_type.overhead_type_id AS Idoverhead_type,
                          Fee_type.is_calc_on_gross_taxable AS Iscalcongrosstaxable,
                          Fee_type.is_calc_on_gross_nontaxable AS Iscalcongrossnontaxable,
                          Fee_type.is_calc_on_expense_taxable AS Iscalconexpensetaxable,
                          Fee_type.is_calc_on_expense_taxable AS Iscalconexpensenontaxable,
                          Fee_type.is_calc_on_fringes AS Iscalconfringes,
                          Fee_type.is_calc_on_wcomp AS Iscalconwcomp,
                          Fee_type.is_calc_on_taxes AS Iscalcontaxes,
                          Fee_type.is_calc_on_invoice_total AS Iscalconinvoicetotal,
                          Fee_type.[status] AS Feetypestatus,
                          SUM(iif(Cl_fee.is_default = 1, Fee_type.not_before_client_total_gross, Cl_fee.not_before_client_total_gross)) AS Notbeforeclienttotalgross,
                          iif(Cl_fee.is_default = 1, Fee_type.not_before_client_payroll_weeks, Cl_fee.not_before_client_payroll_weeks) AS Notbeforeclientpayrollweeks,
                          SUM(iif(COALESCE(Pb_fee.is_default, -1) = 0
                                  AND COALESCE(Pb_fee.min_invoice_amt, -1) >= 0, Pb_fee.min_invoice_amt, iif(Cl_fee.is_default = 1, Fee_type.min_invoice_amt, Cl_fee.min_invoice_amt))) AS Mininvoiceamt
                          ,
                          SUM(iif(COALESCE(Pb_fee.is_default, -1) = 0
                                  AND COALESCE(Pb_fee.cap_total_invoice_amt, -1) >= 0, Pb_fee.cap_total_invoice_amt, iif(Cl_fee.is_default = 1, Fee_type.cap_total_invoice_amt,
                          Cl_fee.cap_total_invoice_amt))) AS
                          Captotalinvoiceamt,
                          SUM(iif(COALESCE(Pb_fee.is_default, -1) = 0
                                  AND COALESCE(Pb_fee.min_person_invoice_amt, -1) >= 0, Pb_fee.min_person_invoice_amt, iif(Cl_fee.is_default = 1, Fee_type.min_person_invoice_amt,
                          Cl_fee.min_person_invoice_amt))) AS
                          Minpersoninvoiceamt,
                          SUM(iif(COALESCE(Pb_fee.is_default, -1) = 0
                                  AND COALESCE(Pb_fee.cap_person_invoice_amt, -1) >= 0, Pb_fee.cap_person_invoice_amt, iif(Cl_fee.is_default = 1, Fee_type.cap_person_invoice_amt,
                          Cl_fee.cap_person_invoice_amt)))AS
                          Cappersoninvoiceamt,
                          SUM(iif(COALESCE(Pb_fee.is_default, -1) = 0
                                  AND COALESCE(Pb_fee.min_person_period_invoice_amt, -1) >= 0, Pb_fee.min_person_period_invoice_amt,
                                  iif(Cl_fee.is_default = 1, Fee_type.min_person_period_invoice_amt, Cl_fee.min_person_period_invoice_amt))) AS Minpersonperiodinvoiceamt,
                          SUM(iif(COALESCE(Pb_fee.is_default, -1) = 0
                                  AND COALESCE(Pb_fee.cap_person_period_invoice_amt, -1) >= 0, Pb_fee.cap_person_period_invoice_amt,
                                  iif(Cl_fee.is_default = 1, Fee_type.cap_person_period_invoice_amt, Cl_fee.cap_person_period_invoice_amt))) AS Cappersonperiodinvoiceamt,
                          SUM(iif(COALESCE(Pb_fee.is_default, -1) = 0
                                  AND COALESCE(Pb_fee.min_person_day_invoice_amt, -1) >= 0, Pb_fee.min_person_day_invoice_amt, iif(Cl_fee.is_default = 1, Fee_type.min_person_day_invoice_amt,
                          Cl_fee.min_person_day_invoice_amt)))AS Minpersondayinvoiceamt,
                          SUM(iif(COALESCE(Pb_fee.is_default, -1) = 0
                                  AND COALESCE(Pb_fee.cap_person_day_invoice_amt, -1) >= 0, Pb_fee.cap_person_day_invoice_amt, iif(Cl_fee.is_default = 1, Fee_type.cap_person_day_invoice_amt,
                          Cl_fee.cap_person_day_invoice_amt))) AS Cappersondayinvoiceamt,
                          SUM(Tcf.fringe_quantity) AS Sumfeesablehours,
                          SUM(Tcf.fringe_amount) AS Sumfeesableamount,
                          Ig.project_id AS Projectid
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
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_adjustment_id = Tch.timecard_header_id
                                                                        AND isnull(Tcha.is_negative_adjustment, 0) = 0
                                                                        AND (COALESCE(Tch.timecard_header_adjusted_from_id, 0) = 0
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
            Emp.pay_frequency,
            Pb.batch_id,
            Pb.work_start_date,
            Tcf.timecard_header_id,
            invoice_sheet_id,
            YEAR(Pb.work_start_date),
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
            isnull(Gl.gl_acct, Glf.gl_acct),
            COALESCE(Gl_fee.distribution, 100.00),
            iif(COALESCE(Gl_fee.distribution, 0) > 0, iif(COALESCE(Fee_loc.rate, Fee_loc_default.rate) IS NOT NULL, COALESCE(Fee_loc.rate, Fee_loc_default.rate) * Gl_fee.distribution / 100.00,
                                                      iif(Cl_fee.is_default = 1
                                                          AND
                                                      Cl_fee.rate = 0,
                                                                                                Fee_type.rate * Gl_fee.distribution / 100.00, Cl_fee.rate * Gl_fee.distribution / 100.00)),
            iif(COALESCE(Fee_loc.rate, Fee_loc_default.rate) IS NOT NULL, COALESCE(Fee_loc.rate, Fee_loc_default.rate), iif(Cl_fee.is_default = 1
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
		  iif(Cl_fee.is_default = 1, Fee_type.not_before_client_payroll_weeks, Cl_fee.not_before_client_payroll_weeks),
            Ig.project_id
          UNION
          ----
          ---- Not Based on WC Type
          ---- 
          SELECT          Tcf.fr_fringe_line_id AS Idfrfringeline,
                          Fee_type.fee_type_id AS Idfeetype,
                          Emp.eor_employee_id AS Ideoremployee,
                          Emp_m.ssn AS Ssn,
                          Emp_m.last_name AS Lastname,
                          Emp_m.first_name AS Firstname,
                          Emp_type.employee_type AS Employeetype,
                          Emp.pay_frequency AS Payfrequency,
                          Pb.batch_id AS Idbatch,
                          Pb.work_start_date AS Startofweek,
                          Tcf.timecard_header_id AS Idtimecardheader,
                          invoice_sheet_id AS Idinvoicesheet,
                          YEAR(Pb.work_start_date) AS Workyear,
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
                          CASE
                            WHEN COALESCE(Loc.geocode, '') > ' ' THEN
                              Loc.geocode
                            ELSE
                              '99-999-999999'
                          END AS Workgeocode,
                          COALESCE(Loc.loc_state, 'XX') AS State,
                          Tcd.g_date AS Workstartdate,
                          '' AS Paycode,
                          0 AS Payrate,
                          0 AS Multiplier,
                          Sched_occ.schedule_occupation_id AS Idscheduleoccupation,
                          Tcf.tk1_val AS Tk1,
                          Tcf.tk2_val AS Tk2,
                          Tcf.tk3_val AS Tk3,
                          Tcf.tk4_val AS Tk4,
                          Tcf.tk5_val AS Tk5,
                          Tcf.tk6_val AS Tk6,
                          Tcf.tk7_val AS Tk7,
                          Tcf.tk8_val AS Tk8,
                          Tcf.tk9_val AS Tk9,
                          Tcf.tk10_val AS Tk10,
                          isnull(Gl.gl_acct, Glf.gl_acct) AS Acctid,
                          0 AS Idtaxtype,
                          COALESCE(Gl_fee.distribution, 100.00) AS Distribution,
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
                          END AS Feerate,
                          Cl_fee.cap_ytd_limit_amt AS Capytdlimitamt,
                          Cl_fee.min_invoice_amt AS Feeminamt,
                          Fee_type.[description] AS [description],
                          Fee_type.rate_type AS Ratetype,
                          Fee_type.is_based_on_location AS Isbasedonlocation,
                          Fee_type.fee_employee_type AS Employee_type,
                          Fee_type.overhead_type_id AS Idoverhead_type,
                          Fee_type.is_calc_on_gross_taxable AS Iscalcongrosstaxable,
                          Fee_type.is_calc_on_gross_nontaxable AS Iscalcongrossnontaxable,
                          Fee_type.is_calc_on_expense_taxable AS Iscalconexpensetaxable,
                          Fee_type.is_calc_on_expense_taxable AS Iscalconexpensenontaxable,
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
                          CASE
                            WHEN Cl_fee.is_default = 1 THEN
                              Fee_type.not_before_client_payroll_weeks
                            ELSE
                              Cl_fee.not_before_client_payroll_weeks
                          END AS Notbeforeclientpayrollweeks,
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
                          SUM(Tcf.fringe_quantity) AS Sumfeesablehours,
                          SUM(Tcf.fringe_amount) AS Sumfeesableamount,
                          Ig.project_id AS Projectid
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
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tch.timecard_header_id = Tcha.timecard_header_adjustment_id
                                                                        AND isnull(Tcha.is_negative_adjustment, 0) = 0
                                                                        AND (isnull(Tch.timecard_header_adjusted_from_id, 0) = 0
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
          INNER JOIN      Capspay.Su_Location loc ON isnull(Tcd.location_id, Tch.location_id) = Loc.location_id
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
            Emp.pay_frequency,
            Pb.batch_id,
            Pb.work_start_date,
            Tcf.timecard_header_id,
            invoice_sheet_id,
            YEAR(Pb.work_start_date),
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
            isnull(Gl.gl_acct, Glf.gl_acct),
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
            Ig.project_id
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

Go 
