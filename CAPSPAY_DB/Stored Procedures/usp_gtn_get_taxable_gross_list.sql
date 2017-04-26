CREATE PROCEDURE [CapsPay].[usp_gtn_get_taxable_gross_list] @P_Invoice_Group_Id BIGINT,
                                                            @P_Rs_Type          CHAR(10)
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @V_Num_Of_Inv INT = 0

      SET @V_Num_Of_Inv = (SELECT COUNT(*)
                           FROM   Capspay.Pr_Invoice
                           WHERE  invoice_group_id = @P_Invoice_Group_Id
                                  AND is_deleted = 0)

      BEGIN Try
          IF @P_Invoice_Group_Id IS NULL
              OR @P_Rs_Type IS NULL
            RETURN;

          IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
            DROP TABLE #tmp_gross_lines

          SELECT work_start_date,
                 work_end_date,
                 location_id,
                 geocode,
                 actual_work_hours,
                 pay_units,
                 pay_amount,
                 timecard_header_id,
                 is_taxable,
                 schedule_occupation_id,
                 project_location_id,
                 project_employee_id,
                 is_supplemental_pay
          INTO   #tmp_gross_lines
          FROM   Capspay.Vw_Gross_Lines
          WHERE  invoice_group_id = @P_Invoice_Group_Id
                 AND is_deleted = 0
                 AND is_taxable = 1

          CREATE INDEX Ix_#tmp_gross_lines_timecard_header_id
            ON #tmp_gross_lines(timecard_header_id)

          CREATE INDEX Ix_#tmp_gross_lines_schedule_occupation_id
            ON #tmp_gross_lines(schedule_occupation_id)

          CREATE INDEX Ix_#tmp_gross_lines_location_id
            ON #tmp_gross_lines(location_id)

          CREATE INDEX Ix_#tmp_gross_lines_project_location_id
            ON #tmp_gross_lines(project_location_id)

          CREATE INDEX Ix_#tmp_gross_lines_project_employee_id
            ON #tmp_gross_lines(project_employee_id)

          SELECT *,
                 row_number()
                   OVER(
                     ORDER BY clientid, eoremployeeid, ssn, payfrequency, employeetype, paysheetid, batchid, startofweek, workperiod, timecardheaderid, workstartdate, workenddate, workgeocode,
                   issupplementalpay
                   ) AS
                 rownum
          INTO   #tmp_results
          FROM   (SELECT          Ig.client_id AS Clientid,
                                  Cl.is_no_bill_futa_cr AS Isnobillfutacr,
                                  CASE
                                    WHEN Eor.is_force_sui_on_res = 1 THEN
                                      Eor.is_force_sui_on_res
                                    ELSE
                                      Cl.is_force_sui_on_res
                                  END AS Isforcesuionres,
                                  Emp.eor_employee_id AS Eoremployeeid,
                                  Emp_m.ssn AS Ssn,
                                  Emp.eor_loan_out_corp_id AS Eorloanoutcorpid,
                                  COALESCE(Corp_fed.fed_id, '') AS Fedid,
                                  COALESCE(Emp_m.citizen_status, '') AS Citizenstatus,
                                  CASE
                                    WHEN COALESCE(Corp_st.status, '') = 'ACT'
                                         AND COALESCE(Corp_st.state, '') != 'GA'
                                         AND COALESCE(Corp_st.state, '') != 'MA' THEN
                                      1
                                    ELSE
                                      0
                                  END AS Registeredcorp,
                                  Emp.is_pay_to_agent AS Ispaytoagent,
                                  Emp.agent_id AS Agentid,
                                  Emp_m.last_name AS Lastname,
                                  Emp_m.first_name AS Firstname,
                                  Emp_m.middle_initial AS Middleinitial,
                                  COALESCE(Emp.pay_frequency, 'W') AS Payfrequency,
                                  Emp_type.employee_type_id AS Employeetypeid,
                                  Emp_type.employee_type AS Employeetype,
                                  Tch.is_cfwt_exempt AS Iscfwexempt,
                                  Emp_type.is_exempt_fwt AS Isexemptfwt,
                                  Emp_type.is_exempt_swt AS Isexemptswt,
                                  Emp_type.is_exempt_lwt AS Isexemptlwt,
                                  Emp_type.is_exempt_fica AS Isexemptfica,
                                  Emp_type.is_exempt_medi AS Isexemptmedi,
                                  Emp_type.is_exempt_futa AS Isexemptfuta,
                                  Emp_type.is_exempt_suta AS Isexemptsuta,
                                  Emp_type.is_exempt_sdi AS Isexemptsdi,
                                  Emp_type.is_symmetry_nra AS Symmetrynra,
                                  Ps.pay_sheet_id AS Paysheetid,
                                  Ps.pay_year_month AS Payyearmonth,
                                  0 AS Invoicesheetid,
                                  Pb.batch_id AS Batchid,
                                  Tch.start_of_week AS Startofweek,
                                  Tch.timecard_header_id AS Timecardheaderid,
                                  Tcha.is_adjust_orig_geocode AS Isadjustoriggeocode,
                                  Tcha.is_adjust_orig_fed_state_w4 AS Isadjustorigfedstatew4,
                                  Tcg.work_start_date AS Workstartdate,
                                  Tcg.work_end_date AS Workenddate,
                                  CASE
                                    WHEN Emp.pay_frequency = 'D' THEN
                                      YEAR(Tcg.work_start_date) * 1000 + DATEPART(Dy, Tcg.work_start_date)
                                    WHEN Emp.pay_frequency = 'W' THEN
                                      YEAR(Tcg.work_start_date) * 100 + (DATEPART(Wk, Tcg.work_start_date) - 1)
                                    WHEN Emp.pay_frequency = 'BW' THEN
                                      YEAR(Tcg.work_start_date) * 100 + FLOOR((DATEPART(Wk, Tcg.work_start_date) - 1) / 2) + (DATEPART(Wk, Tcg.work_start_date) - 1)%2
                                    WHEN Emp.pay_frequency = 'SM' THEN
                                      YEAR(Tcg.work_start_date) * 100 + CASE
                                                                          WHEN DAY(Tcg.work_start_date) <= 15 THEN
                                                                            ((MONTH(Tcg.work_start_date) * 2) - 1)
                                                                          ELSE
                                                                            (MONTH(Tcg.work_start_date) * 2)
                                                                        END
                                    WHEN Emp.pay_frequency = 'M' THEN
                                      YEAR(Tcg.work_start_date) * 100 + MONTH(Tcg.work_start_date)
                                    WHEN Emp.pay_frequency = 'Q' THEN
                                      YEAR(Tcg.work_start_date) * 100 + DATEPART(Qq, Tcg.work_start_date)
                                    WHEN Emp.pay_frequency = 'SA' THEN
                                      YEAR(Tcg.work_start_date) * 100 + CASE
                                                                          WHEN MONTH(Tcg.work_start_date) < 7 THEN
                                                                            1
                                                                          ELSE
                                                                            2
                                                                        END
                                    WHEN Emp.pay_frequency = 'A' THEN
                                      YEAR(Tcg.work_start_date)
                                    ELSE
                                      YEAR(Tcg.work_start_date) * 100 + (DATEPART(Wk, Tcg.work_start_date) - 1)
                                  END AS Workperiod,
                                  MONTH(Tcg.work_start_date) AS Workmonth,
                                  DATEPART(Quarter, Tch.start_of_week) AS Workquarter,
                                  MONTH(Ps.pay_date) AS Paymonth,
                                  DATEPART(Quarter, Ps.pay_date) AS Payquarter,
                                  Tcg.location_id AS Locationid,
                                  CASE
                                    WHEN COALESCE(Tcg.geocode, '') > ' ' THEN
                                      Tcg.geocode
                                    WHEN COALESCE(Proj_loc.geocode, '') > ' ' THEN
                                      Proj_loc.geocode
                                    WHEN COALESCE(Loc.geocode, '') > ' ' THEN
                                      Loc.geocode
                                    ELSE
                                      '99-999-999999'
                                  END AS Workgeocode,
                                  COALESCE(Proj_loc.municipality_code, Loc.municipality_code) AS Workmunicipalitycode,
                                  COALESCE(Proj_loc.school_district_code, Loc.school_district_code) AS Workschooldistrictcode,
                                  COALESCE(Proj_loc.transit_district_code, Loc.transit_district_code) AS Worktransitdistrictcode,
                                  COALESCE(Proj_loc.addr_line_1, Loc.addr_line_1, '') AS Workaddress1,
                                  COALESCE(Proj_loc.city, Loc.city, '') AS Workcity,
                                  COALESCE(Proj_loc.zip, Loc.zip, '') AS Workzip,
                                  COALESCE(St.state_code, 'XX') AS Workstate,
                                  COALESCE(Proj_loc.country, Loc.country, '') AS Workcountry,
                                  CASE
                                    WHEN COALESCE(St.state_code, 'XX') = 'PR' THEN
                                      0
                                    ELSE
                                      COALESCE(Tcg.is_supplemental_pay, 0)
                                  END AS Issupplementalpay,
                                  Sched_occ.wcomp_type_code AS Wccode,
                                  SUM(CASE
                                        WHEN Tcg.actual_work_hours > 0 THEN
                                          Tcg.actual_work_hours
                                        ELSE
                                          Tcg.pay_units
                                      END) AS Sumactualworkhours,
                                  SUM(Tcg.pay_amount) AS Sumtaxableamount,
                                  @V_Num_Of_Inv AS Numberofinvoicesininvoicegroup,
						    0 AS IsQualifiedForDenverTax
                  FROM            Capspay.Pr_Invoice_Group ig
                  INNER JOIN      Capspay.Cl_Client cl ON Ig.client_id = Cl.client_id
                                                          AND Ig.invoice_group_id = @P_Invoice_Group_Id
                                                          AND Cl.is_deleted = 0
                  INNER JOIN      Capspay.Aa_Eor eor ON Cl.eor_id = Eor.eor_id
                                                        AND Eor.is_deleted = 0
                  INNER JOIN      Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
                                                             AND Ps.is_deleted = 0
                  INNER JOIN      Capspay.Pr_Invoice inv ON Ig.invoice_group_id = Inv.invoice_group_id
                                                            AND Inv.is_deleted = 0
                  INNER JOIN      Capspay.Tc_Timecard_Header tch ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                                    AND Tch.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tch.timecard_header_id = Tcha.timecard_header_id
                                                                                AND (isnull(Tch.timecard_header_adjusted_from_id, 0) = 0
                                                                                      OR (Tcha.is_adjust_billing = 1
                                                                                          AND @P_Rs_Type = 'BILL')
                                                                                      OR (Tcha.is_adjust_eor = 1
                                                                                          AND @P_Rs_Type = 'EOR'))
                                                                                AND Tcha.is_deleted = 0
                  INNER JOIN      Capspay.Pa_Batch pb ON Tch.batch_id = Pb.batch_id
                                                         AND Inv.invoice_id = Pb.invoice_id
                                                         AND Pb.is_deleted = 0
                  INNER JOIN      #tmp_gross_lines tcg ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                          AND Tch.batch_id = Pb.batch_id
                  INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON Tcg.schedule_occupation_id = Sched_occ.schedule_occupation_id
                  INNER JOIN      Capspay.Su_Location loc ON Tcg.location_id = Loc.location_id
                                                             AND Loc.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Cl_Project_Location proj_loc ON Tcg.project_location_id = Proj_loc.project_location_id
                                                                          AND Proj_loc.is_deleted = 0
                  INNER JOIN      Capspay.Em_Project_Employee proj_emp ON Tcg.project_employee_id = Proj_emp.project_employee_id
                                                                          AND Proj_emp.is_deleted = 0
                  INNER JOIN      Capspay.Em_Employee cl_emp ON Proj_emp.employee_id = Cl_emp.employee_id
                                                                AND Cl_emp.is_deleted = 0
                  INNER JOIN      Capspay.Eo_Eor_Employee emp ON Emp.eor_employee_id = Cl_emp.eor_employee_id
                                                                 AND Ig.eor_id = Emp.eor_id
                                                                 AND Emp.is_deleted = 0
                  INNER JOIN      Capspay.Aa_Employee_Type emp_type ON Emp.employee_type_id = Emp_type.employee_type_id
                                                                       AND Emp_type.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Pr_Tax_States st ON (COALESCE(Tcg.geocode, '') > ''
                                                               AND SUBSTRING(Tcg.geocode, 1, 2) = St.state_num)
                  LEFT OUTER JOIN Capspay.Eo_Eor_Loan_Out_Corp corp_fed ON Emp.eor_loan_out_corp_id = Corp_fed.eor_loan_out_corp_id
                                                                           AND Corp_fed.is_deleted = 0
                                                                           AND Emp_type.employee_type = 'CORP'
                  LEFT OUTER JOIN Capspay.Eo_Eor_Loan_Out_Corp_State corp_st ON Corp_fed.eor_loan_out_corp_id = Corp_st.eor_loan_out_corp_id
                                                                                AND St.[state_code] = Corp_st.[state]
                                                                                AND Corp_st.is_deleted = 0
                  INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON Emp_m.eor_employee_master_id = Emp.eor_employee_master_id
                                                                          AND Emp_m.is_deleted = 0
                  WHERE           Ig.is_sent_to_accounting = 0
                                  AND Ig.is_deleted = 0
                                  AND isnull(Tcha.is_negative_adjustment, 0) = 0
                                  AND (COALESCE(Emp_m.citizen_status, '') != 'N'
                                        OR COALESCE(Proj_loc.country, Loc.country) = 'US') -- Exclude any wages outside USA for Foreigners 
                  GROUP           BY
                   Ig.client_id,
                   Cl.is_no_bill_futa_cr,
                   CASE
                     WHEN Eor.is_force_sui_on_res = 1 THEN
                       Eor.is_force_sui_on_res
                     ELSE
                       Cl.is_force_sui_on_res
                   END,
                   Emp.eor_employee_id,
                   Emp_m.ssn,
                   Emp.eor_loan_out_corp_id,
                   COALESCE(Corp_fed.fed_id, ''),
                   COALESCE(Emp_m.citizen_status, ''),
                   CASE
                     WHEN COALESCE(Corp_st.status, '') = 'ACT'
                          AND COALESCE(Corp_st.state, '') != 'GA'
                          AND COALESCE(Corp_st.state, '') != 'MA' THEN
                       1
                     ELSE
                       0
                   END,
                   Emp.is_pay_to_agent,
                   Emp.agent_id,
                   Emp_m.last_name,
                   Emp_m.first_name,
                   Emp_m.middle_initial,
                   COALESCE(Emp.pay_frequency, 'W'),
                   Emp_type.employee_type_id,
                   Emp_type.employee_type,
                   Tch.is_cfwt_exempt,
                   Emp_type.is_exempt_fwt,
                   Emp_type.is_exempt_swt,
                   Emp_type.is_exempt_lwt,
                   Emp_type.is_exempt_fica,
                   Emp_type.is_exempt_medi,
                   Emp_type.is_exempt_futa,
                   Emp_type.is_exempt_suta,
                   Emp_type.is_exempt_sdi,
                   Emp_type.is_symmetry_nra,
                   Ps.pay_sheet_id,
                   Ps.pay_year_month,
                   -- ivs.invoice_sheet_id,
                   Pb.batch_id,
                   Tch.start_of_week,
                   Tch.timecard_header_id,
                   Tcha.is_adjust_orig_geocode,
                   Tcha.is_adjust_orig_fed_state_w4,
                   Tcg.work_start_date,
                   Tcg.work_end_date,
                   CASE
                     WHEN Emp.pay_frequency = 'D' THEN
                       YEAR(Tcg.work_start_date) * 1000 + DATEPART(Dy, Tcg.work_start_date)
                     WHEN Emp.pay_frequency = 'W' THEN
                       YEAR(Tcg.work_start_date) * 100 + (DATEPART(Wk, Tcg.work_start_date) - 1)
                     WHEN Emp.pay_frequency = 'BW' THEN
                       YEAR(Tcg.work_start_date) * 100 + FLOOR((DATEPART(Wk, Tcg.work_start_date) - 1) / 2) + (DATEPART(Wk, Tcg.work_start_date) - 1)%2
                     WHEN Emp.pay_frequency = 'SM' THEN
                       YEAR(Tcg.work_start_date) * 100 + CASE
                                                           WHEN DAY(Tcg.work_start_date) <= 15 THEN
                                                             ((MONTH(Tcg.work_start_date) * 2) - 1)
                                                           ELSE
                                                             (MONTH(Tcg.work_start_date) * 2)
                                                         END
                     WHEN Emp.pay_frequency = 'M' THEN
                       YEAR(Tcg.work_start_date) * 100 + MONTH(Tcg.work_start_date)
                     WHEN Emp.pay_frequency = 'Q' THEN
                       YEAR(Tcg.work_start_date) * 100 + DATEPART(Qq, Tcg.work_start_date)
                     WHEN Emp.pay_frequency = 'SA' THEN
                       YEAR(Tcg.work_start_date) * 100 + CASE
                                                           WHEN MONTH(Tcg.work_start_date) < 7 THEN
                                                             1
                                                           ELSE
                                                             2
                                                         END
                     WHEN Emp.pay_frequency = 'A' THEN
                       YEAR(Tcg.work_start_date)
                     ELSE
                       YEAR(Tcg.work_start_date) * 100 + (DATEPART(Wk, Tcg.work_start_date) - 1)
                   END,
                   MONTH(Tcg.work_start_date),
                   DATEPART(Quarter, Tch.start_of_week),
                   MONTH(Ps.pay_date),
                   DATEPART(Quarter, Ps.pay_date),
                   Tcg.location_id,
                   CASE
                     WHEN COALESCE(Tcg.geocode, '') > ' ' THEN
                       Tcg.geocode
                     WHEN COALESCE(Proj_loc.geocode, '') > ' ' THEN
                       Proj_loc.geocode
                     WHEN COALESCE(Loc.geocode, '') > ' ' THEN
                       Loc.geocode
                     ELSE
                       '99-999-999999'
                   END,
                   COALESCE(Proj_loc.municipality_code, Loc.municipality_code),
                   COALESCE(Proj_loc.school_district_code, Loc.school_district_code),
                   COALESCE(Proj_loc.transit_district_code, Loc.transit_district_code),
                   COALESCE(Proj_loc.addr_line_1, Loc.addr_line_1, ''),
                   COALESCE(Proj_loc.city, Loc.city, ''),
                   COALESCE(Proj_loc.zip, Loc.zip, ''),
                   COALESCE(St.state_code, 'XX'),
                   COALESCE(Proj_loc.country, Loc.country, ''),
                   CASE
                     WHEN COALESCE(St.state_code, 'XX') = 'PR' THEN
                       0
                     ELSE
                       COALESCE(is_supplemental_pay, 0)
                   END,
                   Sched_occ.wcomp_type_code) AS a

          SELECT *,
                 iif((dup = 1
                      AND sumtaxableamount >= 500), 1, iif((dup > 1
                                                            AND sumtaxableamount + prevsumtaxableamount >= 500
                                                            AND sumtaxableamount < 500), 1, 0)) AS IsQualifiedForDenverTax
          INTO   #tmp_emp_denver_limit_check
          FROM   (SELECT *,
                         isnull(lag(sumtaxableamount)
                                  OVER(
                                    Partition BY eoremployeeid, workmonth
                                    ORDER BY batchid), sumtaxableamount) AS prevsumtaxableamount,
                         dense_rank()
                           OVER(
                             Partition BY eoremployeeid, workmonth
                             ORDER BY batchid) AS dup
                  FROM   (SELECT eoremployeeid,
                                 batchid,
                                 workmonth,
                                 SUM(sumtaxableamount) AS Sumtaxableamount
                          FROM   #tmp_results
                          GROUP  BY
                           eoremployeeid,
                           batchid,
                           workmonth) AS a) AS a

          UPDATE #tmp_results
          SET    IsQualifiedForDenverTax = j.IsQualifiedForDenverTax
          FROM   #tmp_results t
                 JOIN #tmp_emp_denver_limit_check j ON j.batchid = t.batchid
                                                       AND j.eoremployeeid = t.eoremployeeid
                                                       AND j.workmonth = t.workmonth

          SELECT *
          FROM   #tmp_results
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

Go 
