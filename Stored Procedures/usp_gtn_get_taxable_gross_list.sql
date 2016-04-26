DROP PROCEDURE [CapsPay].[usp_gtn_get_taxable_gross_list]

Go

CREATE PROCEDURE [CapsPay].[usp_gtn_get_taxable_gross_list] @P_Invoice_Group_Id BIGINT,
                                                            @P_Rstype           CHAR(10)
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      BEGIN Try
          IF @P_Invoice_Group_Id IS NULL
              OR @P_Rstype IS NULL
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

          SELECT          Ig.client_id AS clientId,
                          Cl.is_no_bill_futa_cr AS isNoBillFutaCr,
                          CASE
                            WHEN Eor.is_force_sui_on_res = 1 THEN
                              Eor.is_force_sui_on_res
                            ELSE
                              Cl.is_force_sui_on_res
                          END AS isForceSuiOnRes,
                          Emp.eor_employee_id AS eorEmployeeId,
                          Emp_m.ssn AS ssn,
                          Emp.eor_loan_out_corp_id AS eorLoanOutCorpId,
                          COALESCE(Corp_fed.fed_id, '') AS fedId,
                          COALESCE(Emp_m.citizen_status, '') AS citizenStatus,
                          CASE
                            WHEN COALESCE(Corp_st.status, '') = 'ACT'
                                 AND COALESCE(Corp_st.state, '') != 'GA'
                                 AND COALESCE(Corp_st.state, '') != 'MA' THEN
                              1
                            ELSE
                              0
                          END AS registeredCorp,
                          Emp.is_pay_to_agent AS isPayToAgent,
                          Emp.agent_id AS agentId,
                          Emp_m.last_name AS lastName,
                          Emp_m.first_name AS firstName,
                          Emp_m.middle_initial AS middleInitial,
                          COALESCE(Emp.pay_frequency, 'W') AS payFrequency,
                          Emp_type.employee_type_id AS employeeTypeId,
                          Emp_type.employee_type AS employeeType,
                          Tch.is_cfwt_exempt AS isCfwExempt,
                          Emp_type.is_exempt_fwt AS isExemptFwt,
                          Emp_type.is_exempt_swt AS isExemptSwt,
                          Emp_type.is_exempt_lwt AS isExemptLwt,
                          Emp_type.is_exempt_fica AS isExemptFica,
                          Emp_type.is_exempt_medi AS isExemptMedi,
                          Emp_type.is_exempt_futa AS isExemptFuta,
                          Emp_type.is_exempt_suta AS isExemptSuta,
                          Emp_type.is_exempt_sdi AS isExemptSdi,
                          Emp_type.is_symmetry_nra AS symmetryNra,
                          Ps.pay_sheet_id AS paySheetId,
                          Ps.pay_year_month AS payYearMonth,
                          Ivs.invoice_sheet_id AS invoiceSheetId,
                          Pb.batch_id AS batchId,
                          Tch.start_of_week AS startOfWeek,
                          Tch.timecard_header_id AS timecardHeaderId,
                          Tcha.is_adjust_orig_geocode AS isAdjustOrigGeocode,
                          Tcha.is_adjust_orig_fed_state_w4 AS isAdjustOrigFedStateW4,
                          Tcg.work_start_date AS workStartDate,
                          Tcg.work_end_date AS workEndDate,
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
                          MONTH(Tch.start_of_week) AS workMonth,
                          DATEPART(Quarter, Tch.start_of_week) AS workQuarter,
                          --CASE
                          --  WHEN Emp.pay_frequency = 'D' THEN
                          --    MAX(Ig.pay_period_d)
                          --  WHEN Emp.pay_frequency = 'W' THEN
                          --    MAX(Ig.pay_period_w)
                          --  WHEN Emp.pay_frequency = 'BW' THEN
                          --    MAX(Ig.pay_period_bw)
                          --  WHEN Emp.pay_frequency = 'SM' THEN
                          --    MAX(Ig.pay_period_sm)
                          --  WHEN Emp.pay_frequency = 'M' THEN
                          --    MAX(Ig.pay_period_m)
                          --  WHEN Emp.pay_frequency = 'Q' THEN
                          --    MAX(Ig.pay_period_q)
                          --  WHEN Emp.pay_frequency = 'SA' THEN
                          --    MAX(Ig.pay_period_sa)
                          --  WHEN Emp.pay_frequency = 'A' THEN
                          --    1
                          --  ELSE
                          --    MAX(work_period_w)
                          --END AS Payperiod,
                          MONTH(Ps.pay_date) AS payMonth,
                          DATEPART(Quarter, Ps.pay_date) AS payQuarter,
                          Tcg.location_id AS locationId,
                          CASE
                            WHEN COALESCE(Tcg.geocode, '') > ' ' THEN
                              Tcg.geocode
                            WHEN COALESCE(Proj_loc.geocode, '') > ' ' THEN
                              Proj_loc.geocode
                            WHEN COALESCE(Loc.geocode, '') > ' ' THEN
                              Loc.geocode
                            ELSE
                              '99-999-999999'
                          END AS workGeoCode,
                          COALESCE(Proj_loc.municipality_code, Loc.municipality_code) AS workMunicipalityCode,
                          COALESCE(Proj_loc.school_district_code, Loc.school_district_code) AS workSchoolDistrictCode,
                          COALESCE(Proj_loc.transit_district_code, Loc.transit_district_code) AS workTransitDistrictCode,
                          COALESCE(Proj_loc.addr_line_1, Loc.addr_line_1, '') AS workAddress1,
                          COALESCE(Proj_loc.city, Loc.city, '') AS workCity,
                          COALESCE(Proj_loc.zip, Loc.zip, '') AS workZip,
                          COALESCE(St.state_code, 'XX') AS workState,
                          COALESCE(Proj_loc.country, Loc.country, '') AS workCountry,
                          --  CASE WHEN COALESCE(st.state, 'XX') = 'OR' THEN fn_zip_to_transit_code(COALESCE(proj_loc.zip, loc.zip, '')) 
                          --       ELSE 0
                          --       END AS transitCode,
                          --  COALESCE(is_supplemental_pay, 0) AS isSupplementalPay,   
                          CASE
                            WHEN COALESCE(St.state_code, 'XX') = 'PR' THEN
                              0
                            ELSE
                              COALESCE(tcg.is_supplemental_pay, 0)
                          END AS isSupplementalPay,
                          Sched_occ.wcomp_type_code AS wcCode,
                          SUM(CASE
                                WHEN Tcg.actual_work_hours > 0 THEN
                                  Tcg.actual_work_hours
                                ELSE
                                  Tcg.pay_units
                              END) AS sumActualWorkHours,
                          SUM(tcg.pay_amount) AS sumTaxableAmount
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Cl_Client cl ON Ig.client_id = Cl.client_id
                                                  AND ig.invoice_group_id = @P_Invoice_Group_Id
                                                  AND Cl.is_deleted = 0
          INNER JOIN      Capspay.Aa_Eor eor ON Cl.eor_id = Eor.eor_id
                                                AND Eor.is_deleted = 0
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
                                                     AND Ps.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice inv ON Ig.invoice_group_id = Inv.invoice_group_id
                                                    AND Inv.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice_Sheet ivs ON Inv.invoice_id = Ivs.invoice_id
                                                          AND Ps.eor_employee_id = Ivs.eor_employee_id
                                                          AND Ivs.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                            AND Tch.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tch.timecard_header_id = Tcha.timecard_header_adjustment_id
                                                                        AND isnull(Tcha.is_negative_adjustment, 0) = 0
                                                                        AND (isnull(Tch.timecard_header_adjusted_from_id, 0) = 0
                                                                              OR (Tcha.is_adjust_billing = 1
                                                                                  AND @P_Rstype = 'BILL')
                                                                              OR (Tcha.is_adjust_eor = 1
                                                                                  AND @P_Rstype = 'EOR'))
                                                                        AND Tcha.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON Tch.batch_id = Pb.batch_id
                                                 AND Inv.invoice_id = Pb.invoice_id
                                                 AND Pb.is_deleted = 0
          INNER JOIN      #tmp_gross_lines tcg ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                  AND Tch.batch_id = Pb.batch_id
          INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON Tcg.schedule_occupation_id = Sched_occ.schedule_occupation_id
          -- AND sched_occ.is_deleted = 0
          INNER JOIN      Capspay.Su_Location loc ON tcg.location_id = Loc.location_id
                                                     AND Loc.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Project_Location proj_loc ON tcg.project_location_id = Proj_loc.project_location_id
                                                                  AND Proj_loc.is_deleted = 0
          INNER JOIN      Capspay.Em_Project_Employee proj_emp ON tcg.project_employee_id = Proj_emp.project_employee_id
                                                                  AND Proj_emp.is_deleted = 0
          INNER JOIN      Capspay.Em_Employee cl_emp ON Proj_emp.employee_id = Cl_emp.employee_id
                                                        AND Cl_emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON Emp.eor_employee_id = Cl_emp.eor_employee_id
                                                         AND Ig.eor_id = Emp.eor_id
                                                         AND Emp.is_deleted = 0
          INNER JOIN      Capspay.Aa_Employee_Type emp_type ON Emp.employee_type_id = Emp_type.employee_type_id
                                                               AND Emp_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Pr_Tax_States st ON (COALESCE(Tch.resident_geocode, '') > ''
                                                       AND SUBSTRING(Tch.resident_geocode, 1, 2) = St.state_num)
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
            Ivs.invoice_sheet_id,
            Pb.batch_id,
            Tch.start_of_week,
            Tch.timecard_header_id,
            Tcha.is_adjust_orig_geocode,
            Tcha.is_adjust_orig_fed_state_w4,
            Tcg.work_start_date,
            Tcg.work_end_date,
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
            MONTH(Tch.start_of_week),
            DATEPART(Quarter, Tch.start_of_week),
            --CASE
            --  WHEN Emp.pay_frequency = 'D' THEN
            --    Ig.pay_period_d
            --  WHEN Emp.pay_frequency = 'W' THEN
            --    Ig.pay_period_w
            --  WHEN Emp.pay_frequency = 'BW' THEN
            --    Ig.pay_period_bw
            --  WHEN Emp.pay_frequency = 'SM' THEN
            --    Ig.pay_period_sm
            --  WHEN Emp.pay_frequency = 'M' THEN
            --    Ig.pay_period_m
            --  WHEN Emp.pay_frequency = 'Q' THEN
            --    Ig.pay_period_q
            --  WHEN Emp.pay_frequency = 'SA' THEN
            --    Ig.pay_period_sa
            --  WHEN Emp.pay_frequency = 'A' THEN
            --    1
            --  ELSE
            --    work_period_w
            --END,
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
            Sched_occ.wcomp_type_code
          ORDER           BY
            Ig.client_id,
            Emp.eor_employee_id,
            Emp_m.ssn,
            payfrequency,
            Emp_type.employee_type,
            Ps.pay_sheet_id,
            Ivs.invoice_sheet_id,
            Pb.batch_id,
            Tch.start_of_week,
            workperiod,
            Tch.timecard_header_id,
            Tcg.work_start_date,
            Tcg.work_end_date,
            workgeocode,
            -- is_supplemental_pay
            issupplementalpay
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

Go 
