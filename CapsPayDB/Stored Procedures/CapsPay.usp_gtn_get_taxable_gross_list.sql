SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_gtn_get_taxable_gross_list] @P_Invoice_Group_Id BIGINT,
                                                            @P_Rs_Type          CHAR(10)
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @V_num_Of_Inv INT = 0

      SET @V_num_Of_Inv = (SELECT COUNT(*)
                           FROM   CapsPay.Pr_Invoice
                           WHERE  invoice_group_id = @P_Invoice_Group_Id
                                  AND is_deleted = 0)

      BEGIN TRY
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
                 is_supplemental_pay,
                 is_worked_hours,
				 isCfwtExempt,
				 isFicaAndMedExempt,
				 isSDIExempt,
				 Work_State,
				 Timecard_Gross_Id,
				 Is_Override_Pay_Amount
          INTO   #tmp_gross_lines
          FROM   (SELECT     tch.timecard_header_id,
                             tcg.work_start_date,
                             tcg.work_end_date,
                             tcg.location_id,
                             tcg.geocode,
                             tcg.actual_work_hours,
                             tcg.g_hours AS pay_units,
                             tcg.g_gross AS pay_amount,
                             tcg.is_taxable,
                             tcg.schedule_occupation_id,
                             tcg.project_location_id,
                             tcg.project_employee_id,
                             tcg.is_supplemental_pay,
                             tcg.is_worked_hours,
							 COALESCE(tcg.is_cfwt_exempt,tch.is_cfwt_exempt,0) AS isCfwtExempt,
							 COALESCE( pt.Is_Fica_And_Med_Exempt ,0) as isFicaAndMedExempt,
							 COALESCE(pt.Is_SDI_Exempt,0) as isSDIExempt,
							 tcg.Work_State,
		                     tcg.Timecard_Gross_Id,
							 tcg.Is_Override_Pay_Amount
                  FROM       Capspay.Tc_Timecard_Header tch
				  LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id 
																		  AND tcha.Is_Deleted = 0
                  INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                              AND tcg.is_deleted = 0
                  INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                    AND pb.is_deleted = 0
                  INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                       AND inv.is_deleted = 0
                  INNER JOIN Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                            AND ig.is_deleted = 0
				  INNER JOIN  CapsPay.Pr_Pay_Type pt ON pt.pay_type=tcg.pay_type and pt.is_deleted=0
                  WHERE      tch.is_deleted = 0
                             AND ig.invoice_group_id = @P_Invoice_Group_Id
                             AND tcg.is_taxable = 1
							 AND CASE
								WHEN ((@P_Rs_Type = 'EOR' 
									AND ISNULL(tcha.Is_Do_Not_ReCalculate_Employee_Taxes, 0) = 0)
									OR (@P_Rs_Type = 'BILL' AND ISNULL(tcha.Is_Do_Not_ReCalculate_Employer_Taxes, 0) = 0))
									THEN 1
								ELSE
									0
							END = 1
                  --Expenses
                  UNION ALL
                  SELECT     tch.timecard_header_id,
                             tce.expense_date AS Work_start_Date,
                             tce.expense_date AS Work_End_Date,
                             tce.location_id,
                             cpl.geocode,
                             0 AS actual_work_hours,
                             tce.expense_quantity AS pay_units,
                             tce.expense_amount AS pay_amount,
                             tce.is_taxable,
                             tce.schedule_occupation_id,
                             tce.project_location_id,
                             tch.project_employee_id,
                             tce.is_supplemental_pay,
                             tce.is_worked_hours,
							 COALESCE(tch.is_cfwt_exempt,0) AS isCfwtExempt,
							 COALESCE( pt.Is_Fica_And_Med_Exempt, 0) as isFicaAndMedExempt,
							 COALESCE(pt.Is_SDI_Exempt,0) as isSDIExempt,
							 loc.loc_state AS Work_state,
		                     NULL AS Timecard_Gross_Id,
							 NULL AS Is_Override_Pay_Amount
                  FROM       Capspay.Tc_Timecard_Header tch
				  LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id 
																		  AND tcha.Is_Deleted = 0
                  INNER JOIN CapsPay.vw_tc_expense tce ON tce.timecard_header_id = tch.timecard_header_id
                                                       AND tce.is_deleted = 0
                  INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                    AND pb.is_deleted = 0
                  INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                       AND inv.is_deleted = 0
                  INNER JOIN Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                            AND ig.is_deleted = 0
                  INNER JOIN CapsPay.Cl_Project_Location cpl ON cpl.project_location_id = tce.project_location_id
                                                                AND cpl.is_deleted = 0
                  INNER JOIN      Capspay.Su_Location loc ON loc.location_id = COALESCE(tce.location_id, cpl.location_id, tch.location_id)
                                                            AND loc.is_deleted = 0 
				  INNER JOIN CapsPay.Pr_Pay_Type pt ON pt.pay_type_id=tce.pay_type_id and pt.is_deleted=0

                  WHERE      tch.is_deleted = 0
                             AND ig.invoice_group_id = @P_Invoice_Group_Id
                             AND tch.timecard_type_id != 5
                             AND tce.is_taxable = 1
							 AND CASE
								WHEN ((@P_Rs_Type = 'EOR' 
									AND ISNULL(tcha.Is_Do_Not_ReCalculate_Employee_Taxes, 0) = 0)
									OR (@P_Rs_Type = 'BILL' AND ISNULL(tcha.Is_Do_Not_ReCalculate_Employer_Taxes, 0) = 0))
									THEN 1
								ELSE
									0
							END = 1
                  --Other Pay
                  UNION ALL
                  SELECT     tch.timecard_header_id,
                             tco.other_pay_date AS work_start_date,
                             tco.other_pay_date AS Work_End_Date,
                             tch.location_id,
                             cpl.geocode,
                             0 AS Actual_Work_Hours,
                             tco.other_pay_quantity AS pay_units,
                             tco.other_pay_total_gross AS pay_amount,
                             tco.is_taxable,
                             tco.schedule_occupation_id,
                             tch.project_location_id,
                             tch.project_employee_id,
                             tco.is_supplemental_pay,
                             tco.is_worked_hours,
							 COALESCE(tch.is_cfwt_exempt,0) AS isCfwtExempt,
							 COALESCE(pt.Is_Fica_And_Med_Exempt,0) as isFicaAndMedExempt,
							 COALESCE(pt.Is_SDI_Exempt,0) as isSDIExempt,
							loc.loc_state AS Work_state,
							NULL AS Timecard_Gross_Id,
							NULL AS Is_Override_Pay_Amount
                  FROM       Capspay.Tc_Timecard_Header tch
				  LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
																		  AND tcha.Is_Deleted = 0
                  INNER JOIN CapsPay.vw_Tc_Other_Pay tco ON tco.timecard_header_id = tch.timecard_header_id
                                                         AND tco.is_deleted = 0
                  INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                    AND pb.is_deleted = 0
				 
                  INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                       AND inv.is_deleted = 0
                  INNER JOIN Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                            AND ig.is_deleted = 0
                  INNER JOIN CapsPay.Cl_Project_Location cpl ON cpl.project_location_id = tch.project_location_id
                                                                AND cpl.is_deleted = 0
                  INNER JOIN      Capspay.Su_Location loc ON loc.location_id = COALESCE(cpl.location_id, tch.location_id)
                                                            AND loc.is_deleted = 0
				  INNER JOIN CapsPay.Pr_Pay_Type pt ON pt.pay_type_id=tco.pay_type_id and pt.is_deleted=0
                  WHERE      tch.is_deleted = 0
                             AND ig.invoice_group_id = @P_Invoice_Group_Id
                             AND tch.timecard_type_id != 5
                             AND tco.is_taxable = 1
							 AND CASE
								WHEN ((@P_Rs_Type = 'EOR' 
									AND ISNULL(tcha.Is_Do_Not_ReCalculate_Employee_Taxes, 0) = 0)
									OR (@P_Rs_Type = 'BILL' AND ISNULL(tcha.Is_Do_Not_ReCalculate_Employer_Taxes, 0) = 0))
									THEN 1
								ELSE
									0
							END = 1) a

							DROP TABLE IF EXISTS #temp_handling_fee;
SELECT ps.Eor_Employee_Id AS eorEmployeeId,
       ISNULL(SUM(fee.Amount), 0) AS hfAmount
INTO #temp_handling_fee
FROM CapsPay.Ps_Pay_Sheet ps
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
           AND tch.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Billing_Fee fee
        ON fee.Timecard_Header_Id = tch.Timecard_Header_Id
           AND fee.Is_Deleted = 0
    LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
        ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcha.Is_Deleted = 0
WHERE ps.Invoice_Group_Id = @P_Invoice_Group_Id
      AND ps.Is_Deleted = 0
      AND ISNULL(tcha.Is_Negative_Adjustment, 0) = 0
      AND fee.Description LIKE '%Handling%'
GROUP BY ps.Eor_Employee_Id;


DROP TABLE IF EXISTS #tmp
			   SELECT     tch.timecard_header_id,
                 tcg.timecard_gross_id,
                 tcg.g_hours,
                 tcg.pay_type_id,
                 tcg.sick_time_hours,
                 CASE
                   WHEN ((sched_occ.description LIKE '%exempt%'
                          AND sched_occ.description NOT LIKE '%non-exempt%')
                          OR cl.eor_id = 3) THEN
                     1
                   ELSE
                     0
                 END IsExempt,
                 tcg.work_start_date,
                 tcg.work_end_date,
                 tch.eor_employee_id,
                 cl.eor_id,
                 0 AS IsCalculated,
                 CONVERT(DECIMAL(9,2),0) AS SickTimeHours,
                 pt.is_sicktime_accrual
      INTO       #tmp
      FROM       CapsPay.Pa_Batch pb
	  INNER JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Id = pb.Invoice_Id
	     AND inv.Is_Deleted=0
      INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                   AND tch.is_deleted = 0
      INNER JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                AND tcd.is_deleted = 0
      INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                  AND tcg.is_deleted = 0
                                                  AND tcg.timecard_day_id = tcd.timecard_day_id
      INNER JOIN CapsPay.Cl_Project proj ON proj.project_id = pb.project_id
                                            AND proj.is_deleted = 0
      INNER JOIN CapsPay.Cl_Client cl ON cl.client_id = proj.client_id
                                         AND cl.is_deleted = 0
      INNER JOIN CapsPay.Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
                                           AND pt.is_deleted = 0
      INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = isnull(tcg.schedule_occupation_id, tcd.schedule_occupation_id)
      LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                               AND tcha.is_deleted = 0
      WHERE      (pt.is_sicktime_accrual = 1
                   OR tcg.IS_sick_pay=1)
                 AND isnull(tcha.is_negative_adjustment, 0) = 0
                 AND pb.is_deleted = 0
                AND inv.Invoice_Group_Id=@P_Invoice_Group_Id 

DROP TABLE IF EXISTS #tmp_emp_greater_1_pay
      SELECT eor_employee_id,
             work_start_date
      INTO   #tmp_emp_greater_1_pay
      FROM   #tmp
      WHERE  (isexempt = 1
               OR eor_id = 3)
      GROUP  BY
        eor_employee_id,
        work_start_date
      HAVING
        SUM(g_hours) > 1;

      UPDATE #tmp
      SET    sick_time_hours = g_hours,
             iscalculated = 1
      WHERE  isexempt = 0
             AND eor_id != 3;

      UPDATE #tmp
      SET    sick_time_hours = g_hours,
             iscalculated = 1
      FROM   #tmp
             JOIN #tmp_emp_greater_1_pay ON #tmp_Emp_Greater_1_Pay.eor_employee_id = #tmp.eor_employee_id
                                            AND #tmp_Emp_Greater_1_Pay.work_start_date = #tmp.work_start_date
      WHERE  (isexempt = 1
               OR eor_id = 3)
             AND iscalculated = 0;

      UPDATE #tmp
      SET    sick_time_hours = g_hours * 8 * iif(work_start_date != work_end_date, DATEDIFF(DAY, work_start_date, work_end_date)
                                                                                   + 1, 1),
             iscalculated = 1
      FROM   #tmp
      WHERE  (isexempt = 1
               OR eor_id = 3)
             AND iscalculated = 0
             AND g_hours <= 1;

		 UPDATE tcg
      SET    tcg.pay_units = #tmp.sick_time_hours,
	         tcg.actual_work_hours= #tmp.sick_time_hours
      FROM   #tmp_gross_lines tcg
             JOIN #tmp ON #tmp.Timecard_Gross_Id = tcg.Timecard_Gross_Id
      WHERE  tcg.Work_State ='OR'

       DECLARE @overTimewage DECIMAL(18, 6) = 0.00;
     
     SELECT @overTimewage = ISNULL(CONVERT(DECIMAL(18, 6), SUM(tcg.G_Gross)),0.00)
     FROM CapsPay.Ps_Pay_Sheet ps
         JOIN CapsPay.Tc_Timecard_Header tch
             ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                AND tch.Is_Deleted = 0
         JOIN CapsPay.Tc_Timecard_Gross tcg
             ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                AND tcg.Is_Deleted = 0
     WHERE ps.Invoice_Group_Id = @P_Invoice_Group_Id
           AND ps.Is_Deleted = 0
           AND tcg.Pay_Type_Code NOT IN ( 'MP', 'MA', 'MBUY', 'RESTV', 'TRVD', 'TRVT', 'LD', 'NP', 'SOH', 'REG', 'REG+',
                                          'HOL','OREG'
                                        )
           AND tcg.G_Mult > 200;
      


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
                          emp.eor_employee_id AS eorEmployeeId,
                          emp_m.ssn AS ssn,
                          emp.eor_loan_out_corp_id AS eorLoanOutCorpId,
                          COALESCE(Corp_fed.fed_id, '') AS fedId,
                          COALESCE(emp_m.citizen_status, '') AS citizenStatus,
                          CASE
                            WHEN COALESCE(Corp_st.status, '') = 'ACT'
                                 AND COALESCE(Corp_st.state, '') != 'GA'
                                 AND COALESCE(Corp_st.state, '') != 'MA'
								 AND COALESCE(Corp_st.state, '') != 'MT'
								 AND COALESCE(Corp_st.state, '') != 'NJ' 
								 AND COALESCE(Corp_st.state, '') != 'LA' 
								 AND COALESCE(Corp_st.state, '') != 'KY' THEN
                              1
                            ELSE
                              0
                          END AS registeredCorp,
						  ISNULL(projemp.Is_Pay_To_Agent, emp.Is_Pay_To_Agent) AS isPayToAgent,
                          IIF(projemp.Is_Pay_To_Agent = 1, projemp.Agent_Id, emp.Agent_Id) AS agentId,
                          emp_m.last_name AS lastName,
                          emp_m.first_name AS firstName,
                          emp_m.middle_initial AS middleInitial,
                          IIF(ps.pay_frequency IS NULL
                               OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency), ps.pay_frequency) AS payFrequency,
                          emp_type.employee_type_id AS employeeTypeId,
                          emp_type.employee_type AS employeeType,
						  tcg.isCfwtExempt AS isCfwtExempt,
                          emp_type.is_exempt_fwt AS isExemptFwt,
                          emp_type.is_exempt_swt AS isExemptSwt,
                          emp_type.is_exempt_lwt AS isExemptLwt,
                          emp_type.is_exempt_fica AS isExemptFica,
                          emp_type.is_exempt_medi AS isExemptMedi,
                          emp_type.is_exempt_futa AS isExemptFuta,
                          emp_type.is_exempt_suta AS isExemptSuta,
                          emp_type.is_exempt_sdi AS isExemptSdi,
                          emp_type.is_symmetry_nra AS symmetryNra,
                          ps.pay_sheet_id AS paySheetId,
                          ps.pay_year_month AS payYearMonth,
                          0 AS invoiceSheetId,
                          pb.batch_id AS batchId,
                          tch.start_of_week AS startOfWeek,
                          tch.timecard_header_id AS timecardHeaderId,
                          tcha.is_adjust_orig_geocode AS isAdjustOrigGeocode,
                          tcha.is_adjust_orig_fed_state_w4 AS isAdjustOrigFedStateW4,
                          tcg.work_start_date AS workStartDate,
                          tcg.work_end_date AS workEndDate,
                          CASE
                            WHEN IIF(ps.pay_frequency IS NULL
                                      OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency), ps.pay_frequency) = 'D' THEN
                              work_period_d
                            WHEN IIF(ps.pay_frequency IS NULL
                                      OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency), ps.pay_frequency) = 'W' THEN
                              work_period_w
                            WHEN IIF(ps.pay_frequency IS NULL
                                      OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency), ps.pay_frequency) = 'BW' THEN
                              work_period_bw
                            WHEN IIF(ps.pay_frequency IS NULL
                                      OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency), ps.pay_frequency) = 'SM' THEN
                              work_period_sm
                            WHEN IIF(ps.pay_frequency IS NULL
                                      OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency), ps.pay_frequency) = 'M' THEN
                              work_period_m
                            WHEN IIF(ps.pay_frequency IS NULL
                                      OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency), ps.pay_frequency) = 'Q' THEN
                              work_period_q
                            WHEN IIF(ps.pay_frequency IS NULL
                                      OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency), ps.pay_frequency) = 'SA' THEN
                              work_period_sa
                            WHEN IIF(ps.pay_frequency IS NULL
                                      OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency), ps.pay_frequency) = 'A' THEN
                              work_period_a
                            ELSE
                              work_period_w
                          END AS Workperiod,
                          MONTH(tch.start_of_week) AS workMonth,
                          DATEPART(QUARTER, tch.start_of_week) AS workQuarter,
                          MONTH(ps.pay_date) AS payMonth,
                          DATEPART(QUARTER, ps.pay_date) AS payQuarter,
                          tcg.location_id AS locationId,
                          CASE
                            WHEN COALESCE(tcg.geocode, '') > ' ' THEN
                              tcg.geocode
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
                          CASE
                            WHEN COALESCE(St.state_code, 'XX') = 'PR' THEN
                              0
                            ELSE
                              COALESCE(tcg.is_supplemental_pay, 0)
                          END AS isSupplementalPay,
                          Sched_occ.wcomp_type_code AS wcCode,
                          SUM(CASE
                                WHEN tcg.actual_work_hours > 0 THEN
                                  tcg.actual_work_hours
                                ELSE
                                  ISNULL(tcg.pay_units, 0)
                              END) AS sumActualWorkHours,
                         SUM(case when proj_loc.Country='CA' and tcg.isCfwtExempt=1 then 0 else  tcg.pay_amount end) AS sumTaxableAmount,
						  SUM(CASE
						       WHEN tcg.isFicaAndMedExempt = 1 THEN
							    tcg.pay_amount
							   ELSE 
							    0
								END) as nonTaxableFicaAndMediGrossValue,
                          @V_num_Of_Inv AS numberOfInvoicesInInvoiceGroup,
						  SUM(CASE
						       WHEN tcg.isSDIExempt = 1 THEN
							    tcg.pay_amount
							   ELSE 
							    0
								END) as nonTaxableSDIGrossValue,
                          tcg.is_worked_hours AS isWorkedHours,
						  SUM(case when proj_loc.Country='CA' and tcg.isCfwtExempt=1 then tcg.pay_amount else 0 end) AS sumCanadaTaxableAmount,
						 fee.hfAmount,
						 SUM(CASE WHEN tcg.Is_Override_Pay_Amount=1 AND tcg.Work_State='AL'  THEN @overTimewage ELSE 0 END) AS overTimeWage
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Cl_Client cl ON Ig.client_id = Cl.client_id
                                                  AND ig.invoice_group_id = @P_Invoice_Group_Id
                                                  AND Cl.is_deleted = 0
          INNER JOIN      Capspay.Aa_Eor eor ON Cl.eor_id = Eor.eor_id
                                                AND Eor.is_deleted = 0
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = ps.invoice_group_id
                                                     AND ps.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice inv ON Ig.invoice_group_id = Inv.invoice_group_id
                                                    AND Inv.is_deleted = 0
          --INNER JOIN      Capspay.Pr_Invoice_Sheet ivs ON Inv.invoice_id = ivs.invoice_id
          --                                                AND ps.eor_employee_id = ivs.eor_employee_id
          --                                                AND ivs.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                            AND tch.is_deleted = 0 -- AND tch.Project_Employee_Id = ivs.Project_Employee_Id
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tch.timecard_header_id = tcha.timecard_header_id
                                                                        AND (ISNULL(tch.timecard_header_adjusted_from_id, 0) = 0
                                                                              OR (tcha.is_adjust_billing = 1
                                                                                  AND @P_Rs_Type = 'BILL')
                                                                              OR (tcha.is_adjust_eor = 1
                                                                                  AND @P_Rs_Type = 'EOR'))
                                                                        AND tcha.is_deleted = 0
		  INNER JOIN CapsPay.Em_Project_Employee projemp ON projemp.Project_Employee_Id = tch.Project_Employee_Id
														AND projemp.Is_Deleted=0
          INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                 AND Inv.invoice_id = pb.invoice_id
                                                 AND pb.is_deleted = 0
		  INNER JOIN  Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                           AND proj.is_deleted = 0
          INNER JOIN      #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                  AND tch.batch_id = pb.batch_id
          INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON tcg.schedule_occupation_id = Sched_occ.schedule_occupation_id
          INNER JOIN      Capspay.Su_Location loc ON tcg.location_id = Loc.location_id
                                                     AND Loc.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Project_Location proj_loc ON tcg.project_location_id = Proj_loc.project_location_id
                                                                  AND Proj_loc.is_deleted = 0
          INNER JOIN      Capspay.Em_Project_Employee proj_emp ON tcg.project_employee_id = Proj_emp.project_employee_id
                                                                  AND Proj_emp.is_deleted = 0
          INNER JOIN      Capspay.Em_Employee cl_emp ON Proj_emp.employee_id = Cl_emp.employee_id
                                                        AND Cl_emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = Cl_emp.eor_employee_id
                                                         AND Ig.eor_id = emp.eor_id
                                                         AND emp.is_deleted = 0
          INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                               AND emp_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Pr_Tax_States st ON (COALESCE(tcg.geocode, '') > ''
                                                       AND SUBSTRING(tcg.geocode, 1, 2) = St.state_num)
          LEFT OUTER JOIN Capspay.Eo_Eor_Loan_Out_Corp corp_fed ON emp.eor_loan_out_corp_id = Corp_fed.eor_loan_out_corp_id
                                                                   AND Corp_fed.is_deleted = 0
                                                                   AND emp_type.employee_type = 'CORP'
          LEFT OUTER JOIN Capspay.Eo_Eor_Loan_Out_Corp_State corp_st ON Corp_fed.eor_loan_out_corp_id = Corp_st.eor_loan_out_corp_id
                                                                        AND St.[state_code] = Corp_st.[state]
                                                                        AND Corp_st.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                  AND emp_m.is_deleted = 0
		 left JOIN #temp_handling_fee fee ON fee.eorEmployeeId = emp.Eor_Employee_Id
          WHERE           Ig.is_sent_to_accounting = 0
                          AND Ig.is_deleted = 0
                          AND ISNULL(tcha.is_negative_adjustment, 0) = 0
                          AND (COALESCE(emp_m.citizen_status, '') != 'N'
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
            emp.eor_employee_id,
            emp_m.ssn,
            emp.eor_loan_out_corp_id,
            COALESCE(Corp_fed.fed_id, ''),
            COALESCE(emp_m.citizen_status, ''),
            CASE
              WHEN COALESCE(Corp_st.status, '') = 'ACT'
                   AND COALESCE(Corp_st.state, '') != 'GA'
                   AND COALESCE(Corp_st.state, '') != 'MA'
				   AND COALESCE(Corp_st.state, '') != 'MT'
				   AND COALESCE(Corp_st.state, '') != 'NJ' 
				   AND COALESCE(Corp_st.state, '') != 'LA' 
				   AND COALESCE(Corp_st.state, '') != 'KY' THEN
                1
              ELSE
                0
            END,
           ISNULL(projemp.Is_Pay_To_Agent, emp.Is_Pay_To_Agent) ,
            IIF(projemp.Is_Pay_To_Agent = 1, projemp.Agent_Id, emp.Agent_Id),
            emp_m.last_name,
            emp_m.first_name,
            emp_m.middle_initial,
            IIF(ps.pay_frequency IS NULL
                 OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency), ps.pay_frequency),
            emp_type.employee_type_id,
            emp_type.employee_type,
            tcg.isCfwtExempt,
            emp_type.is_exempt_fwt,
            emp_type.is_exempt_swt,
            emp_type.is_exempt_lwt,
            emp_type.is_exempt_fica,
            emp_type.is_exempt_medi,
            emp_type.is_exempt_futa,
            emp_type.is_exempt_suta,
            emp_type.is_exempt_sdi,
            emp_type.is_symmetry_nra,
            ps.pay_sheet_id,
            ps.pay_year_month,
            -- ivs.invoice_sheet_id,
            pb.batch_id,
            tch.start_of_week,
            tch.timecard_header_id,
            tcha.is_adjust_orig_geocode,
            tcha.is_adjust_orig_fed_state_w4,
            tcg.work_start_date,
            tcg.work_end_date,
            CASE
              WHEN IIF(ps.pay_frequency IS NULL
                        OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency), ps.pay_frequency) = 'D' THEN
                work_period_d
              WHEN IIF(ps.pay_frequency IS NULL
                        OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency), ps.pay_frequency) = 'W' THEN
                work_period_w
              WHEN IIF(ps.pay_frequency IS NULL
                        OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency), ps.pay_frequency) = 'BW' THEN
                work_period_bw
              WHEN IIF(ps.pay_frequency IS NULL
                        OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency), ps.pay_frequency) = 'SM' THEN
                work_period_sm
              WHEN IIF(ps.pay_frequency IS NULL
                        OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency), ps.pay_frequency) = 'M' THEN
                work_period_m
              WHEN IIF(ps.pay_frequency IS NULL
                        OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency), ps.pay_frequency) = 'Q' THEN
                work_period_q
              WHEN IIF(ps.pay_frequency IS NULL
                        OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency), ps.pay_frequency) = 'SA' THEN
                work_period_sa
              WHEN IIF(ps.pay_frequency IS NULL
                        OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency), ps.pay_frequency) = 'A' THEN
                work_period_a
              ELSE
                work_period_w
            END,
            MONTH(tch.start_of_week),
            DATEPART(QUARTER, tch.start_of_week),
            MONTH(ps.pay_date),
            DATEPART(QUARTER, ps.pay_date),
            tcg.location_id,
            CASE
              WHEN COALESCE(tcg.geocode, '') > ' ' THEN
                tcg.geocode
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
            Sched_occ.wcomp_type_code,
            tcg.is_worked_hours,fee.hfAmount 
          ORDER           BY
            Ig.client_id,
            emp.eor_employee_id,
            emp_m.ssn,
            payfrequency,
            emp_type.employee_type,
            ps.pay_sheet_id,
            -- ivs.invoice_sheet_id,
            pb.batch_id,
            tch.start_of_week,
            workperiod,
            tch.timecard_header_id,
            tcg.work_start_date,
            tcg.work_end_date,
            workgeocode,
            issupplementalpay
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END

GO