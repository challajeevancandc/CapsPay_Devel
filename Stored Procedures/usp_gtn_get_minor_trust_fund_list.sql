DROP PROCEDURE [CapsPay].[usp_gtn_get_minor_trust_fund_list]

Go

CREATE PROCEDURE [CapsPay].[usp_gtn_get_minor_trust_fund_list] @P_Invoice_Group_Id BIGINT,
                                                               @P_Pay_Date         DATE,
												   @P_User_Id		   Int
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      BEGIN Try
          IF @P_Invoice_Group_Id IS NULL
              OR @P_Pay_Date IS NULL
            RETURN;

          IF OBJECT_ID('tempdb..#tmp_mtf') IS NOT NULL
            DROP TABLE #tmp_mtf

          SELECT          emp.eor_employee_id AS Eor_Employee_id,
                          emp_m.ssn AS ssn,
                          emp_m.first_name AS firstName,
                          emp_m.last_name AS lastName,
                          emp.pay_frequency AS payFrequency,
                          emp_type.employee_type AS employeeType,
                          emp_type.is_symmetry_nra AS symmetryNRA,
                          ps.pay_sheet_id AS Pay_Sheet_id,
                          0 AS Invoice_Sheet_id,
                          pb.batch_id AS Batch_id,
                          tch.start_of_week AS startOfWeek,
                          tch.timecard_header_id AS Timecard_Header_id,
                          CASE
                            WHEN emp.pay_frequency = 'D' THEN
                              tch.work_period_d
                            WHEN emp.pay_frequency = 'W' THEN
                              tch.work_period_w
                            WHEN emp.pay_frequency = 'BW' THEN
                              tch.work_period_bw
                            WHEN emp.pay_frequency = 'SM' THEN
                              tch.work_period_sm
                            WHEN emp.pay_frequency = 'M' THEN
                              tch.work_period_m
                            WHEN emp.pay_frequency = 'Q' THEN
                              tch.work_period_q
                            WHEN emp.pay_frequency = 'SA' THEN
                              tch.work_period_sa
                            WHEN emp.pay_frequency = 'A' THEN
                              tch.work_period_a
                            ELSE
                              tch.work_period_w
                          END AS workPeriod,
                          MONTH(tch.start_of_week) AS workMonth,
                          DATEPART(Quarter, tch.start_of_week) AS workQuarter,
                          CASE
                            WHEN emp.pay_frequency = 'D' THEN
                              ig.pay_period_d
                            WHEN emp.pay_frequency = 'W' THEN
                              ig.pay_period_w
                            WHEN emp.pay_frequency = 'BW' THEN
                              ig.pay_period_bw
                            WHEN emp.pay_frequency = 'SM' THEN
                              ig.pay_period_sm
                            WHEN emp.pay_frequency = 'M' THEN
                              ig.pay_period_m
                            WHEN emp.pay_frequency = 'Q' THEN
                              ig.pay_period_q
                            WHEN emp.pay_frequency = 'SA' THEN
                              ig.pay_period_sa
                            WHEN emp.pay_frequency = 'A' THEN
                              1
                            ELSE
                              ig.pay_period_w
                          END AS payPeriod,
                          MONTH(ps.pay_date) AS payMonth,
                          DATEPART(Quarter, ps.pay_date) AS payQuarter,
                          emp_mtf.eor_employee_minor_trust_fund_id AS eor_employee_minor_trust_fund_id,
                          CASE
                            WHEN emp_mtf.eor_employee_minor_trust_fund_id IS NULL THEN
                              1
                            WHEN emp_mtf.is_active = 1
                                 AND COALESCE(emp_mtf.effective_date, '2010-01-01') <= @P_Pay_Date
                                 AND COALESCE(emp_mtf.[expiry_date], '2099-12-31') > @P_Pay_Date THEN
                              1
                            ELSE
                              0
                          END AS active,
                          CASE
                            WHEN emp_mtf.[state] IS NOT NULL THEN
                              emp_mtf.[state]
                            WHEN minor_work.[state] IS NOT NULL THEN
                              minor_work.[state]
                            WHEN minor_resident.[state] IS NOT NULL THEN
                              minor_resident.[state]
                            ELSE
                              ''
                          END AS state,
                          CASE
                            WHEN COALESCE(emp_mtf.withhold_percent, -1.00) >= COALESCE(minor_work.percentage, minor_resident.percentage, 15.00) THEN
                              emp_mtf.withhold_percent
                            ELSE
                              COALESCE(minor_work.percentage, minor_resident.percentage, 15.00)
                          END AS withholdPercent,
                          CASE
                            WHEN COALESCE(emp_mtf.minimum_contract, -1.00) >= 0
                                 AND emp_mtf.minimum_contract <= COALESCE(minor_work.minimum_contract_amount, minor_resident.minimum_contract_amount, 0.00) THEN
                              emp_mtf.minimum_contract
                            ELSE
                              COALESCE(minor_work.minimum_contract_amount, minor_resident.minimum_contract_amount, 0.00)
                          END AS minimumContract,
                          emp_mtf.pr_vendor_id AS pr_Vendor_id,
                          emp_mtf.account_number AS accountNumber,
                          DATEADD(Year, COALESCE(minor_work.cutoff_age, minor_resident.cutoff_age, 18), emp_m.birth_date) AS expiryDate,
                          SUM(tcg.g_gross) AS sumGross
          INTO            #tmp_mtf
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                     AND ps.is_deleted = 0 AND ig.invoice_group_id = @P_Invoice_Group_Id
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                            AND tch.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_adjustment_id = tch.timecard_header_id
                                                                        AND isnull(tcha.is_negative_adjustment, 0) = 0
                                                                        AND (tch.timecard_header_adjusted_from_id IS NULL
                                                                              OR tcha.is_adjust_eor = 1)
                                                                        AND tcha.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                 AND pb.is_deleted = 0
          INNER JOIN      Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
                                                                  AND proj_emp.is_deleted = 0
          INNER JOIN      Capspay.Em_Employee cl_emp ON cl_emp.employee_id = cl_emp.employee_id
                                                        AND cl_emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
                                                         AND ig.eor_id = emp.eor_id
                                                         AND emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                  AND emp_m.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee_Address perm_addr ON emp.eor_employee_id = perm_addr.eor_employee_id
                                                                               AND perm_addr.Addr_Type = 'P'
                                                                               AND perm_addr.is_deleted = 0
          INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                               AND emp_type.is_deleted = 0
          INNER JOIN      CapsPay.Tc_Timecard_Gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                   AND tcg.is_taxable = 1 --see Ticket --1445									
                                                   AND tcg.is_deleted = 0
          LEFT OUTER JOIN Capspay.Su_Minor_Trust minor_resident ON minor_resident.[state] = perm_addr.[state]
          LEFT OUTER JOIN Capspay.Su_Minor_Trust minor_work ON minor_work.[state] = tcg.work_state
                                                               AND minor_resident.[state] IS NULL
          INNER JOIN      Capspay.Hg_Schedule_Occupation occ ON tcg.schedule_occupation_id = occ.schedule_occupation_id
                                                                AND ((COALESCE(occ.is_talent, 0) = 1
                                                                      AND (minor_work.[state] = 'CA'
                                                                            OR minor_resident.[state] = 'CA')) --Only apply MTF when CA Talent
                                                                      OR (COALESCE(occ.is_nymtf, 0) = 1
                                                                          AND (minor_work.[state] = 'NY'
                                                                                OR minor_resident.[state] = 'NY')) --Only apply MTF when CA Talent                                     
                                                                      OR COALESCE(minor_work.is_talent_only, minor_resident.is_talent_only, 1) != 1)
                                                                -- and work is in CA, other States continue to process all minors - Ticket --2130 
                                                                AND occ.is_deleted = 0 --Now use is_talent_only ind                                      - Ticket --2212 
          LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Minor_Trust_Fund emp_mtf ON emp.eor_employee_id = emp_mtf.eor_employee_id
                                                                              AND emp_mtf.is_active = 1
                                                                              AND CAST(emp_mtf.effective_date AS DATE) <= @P_Pay_Date
                                                                              AND COALESCE(emp_mtf.[expiry_date], '2099-12-31') > @P_Pay_Date
                                                                              AND DATEADD(Year, COALESCE(minor_work.cutoff_age, COALESCE(minor_resident.cutoff_age, 18)), emp_m.birth_date) >
                                                                                  @P_Pay_Date
                                                                              -- Ensure Employee is under 18
                                                                              AND emp_m.birth_date <= @P_Pay_Date -- Exclude Employees with DOB in future	
                                                                              AND (COALESCE(emp_mtf.[state], 'XX') = COALESCE(minor_resident.[state], 'YY')
                                                                                    OR COALESCE(emp_mtf.[state], 'XX') = COALESCE(minor_work.[state], 'YY'))
                                                                              AND emp_mtf.is_deleted = 0
          WHERE           ig.invoice_group_id = @P_Invoice_Group_Id
                          AND ig.is_deleted = 0
                          AND (minor_resident.[state] IS NOT NULL
                                OR minor_work.[state] IS NOT NULL)
                          AND DATEADD(Year, COALESCE(minor_work.cutoff_age, COALESCE(minor_resident.cutoff_age, 18)), emp_m.birth_date) >= @P_Pay_Date
                          AND perm_addr.eor_employee_address_id = (SELECT TOP(1) paddr2.eor_employee_address_id
                                                                   FROM   Capspay.Eo_Eor_Employee_Address paddr2
                                                                   WHERE  emp.eor_employee_id = paddr2.eor_employee_id
                                                                          AND paddr2.Addr_Type = 'P'
                                                                          AND paddr2.is_deleted = 0
                                                                          AND COALESCE(tcg.work_start_date, pb.work_start_date) >= CAST(paddr2.effective_date AS DATE)
                                                                   ORDER  BY
                                                                    paddr2.effective_date DESC)
                          AND (COALESCE(minor_work.[state], minor_resident.[state], 'PA') != 'PA'
                                OR perm_addr.[state] = 'PA') -- If work is in PA, must also reside in PA - Ticket --2265
          GROUP           BY
            emp.eor_employee_id,
            emp_m.ssn,
            emp_m.first_name,
            emp_m.last_name,
            emp.pay_frequency,
            emp_type.employee_type,
            emp_type.Is_Symmetry_Nra,
            ps.pay_sheet_id,
            pb.batch_id,
            tch.start_of_week,
            tch.timecard_header_id,
            CASE
              WHEN emp.pay_frequency = 'D' THEN
                tch.work_period_d
              WHEN emp.pay_frequency = 'W' THEN
                tch.work_period_w
              WHEN emp.pay_frequency = 'BW' THEN
                tch.work_period_bw
              WHEN emp.pay_frequency = 'SM' THEN
                tch.work_period_sm
              WHEN emp.pay_frequency = 'M' THEN
                tch.work_period_m
              WHEN emp.pay_frequency = 'Q' THEN
                tch.work_period_q
              WHEN emp.pay_frequency = 'SA' THEN
                tch.work_period_sa
              WHEN emp.pay_frequency = 'A' THEN
                tch.work_period_a
              ELSE
                tch.work_period_w
            END,
            MONTH(tch.start_of_week),
            DATEPART(Quarter, tch.start_of_week),
            CASE
              WHEN emp.pay_frequency = 'D' THEN
                ig.pay_period_d
              WHEN emp.pay_frequency = 'W' THEN
                ig.pay_period_w
              WHEN emp.pay_frequency = 'BW' THEN
                ig.pay_period_bw
              WHEN emp.pay_frequency = 'SM' THEN
                ig.pay_period_sm
              WHEN emp.pay_frequency = 'M' THEN
                ig.pay_period_m
              WHEN emp.pay_frequency = 'Q' THEN
                ig.pay_period_q
              WHEN emp.pay_frequency = 'SA' THEN
                ig.pay_period_sa
              WHEN emp.pay_frequency = 'A' THEN
                1
              ELSE
                ig.pay_period_w
            END,
            MONTH(ps.pay_date),
            DATEPART(Quarter, ps.pay_date),
            emp_mtf.eor_employee_minor_trust_fund_id,
            CASE
              WHEN emp_mtf.eor_employee_minor_trust_fund_id IS NULL THEN
                1
              WHEN emp_mtf.is_active = 1
                   AND COALESCE(emp_mtf.effective_date, '2010-01-01') <= @P_Pay_Date
                   AND COALESCE(emp_mtf.[expiry_date], '2099-12-31') > @P_Pay_Date THEN
                1
              ELSE
                0
            END,
            CASE
              WHEN emp_mtf.[state] IS NOT NULL THEN
                emp_mtf.[state]
              WHEN minor_work.[state] IS NOT NULL THEN
                minor_work.[state]
              WHEN minor_resident.[state] IS NOT NULL THEN
                minor_resident.[state]
              ELSE
                ''
            END,
            CASE
              WHEN COALESCE(emp_mtf.withhold_percent, -1.00) >= COALESCE(minor_work.percentage, minor_resident.percentage, 15.00) THEN
                emp_mtf.withhold_percent
              ELSE
                COALESCE(minor_work.percentage, minor_resident.percentage, 15.00)
            END,
            CASE
              WHEN COALESCE(emp_mtf.minimum_contract, -1.00) >= 0
                   AND emp_mtf.minimum_contract <= COALESCE(minor_work.minimum_contract_amount, minor_resident.minimum_contract_amount, 0.00) THEN
                emp_mtf.minimum_contract
              ELSE
                COALESCE(minor_work.minimum_contract_amount, minor_resident.minimum_contract_amount, 0.00)
            END,
            emp_mtf.pr_vendor_id,
            emp_mtf.account_number,
            DATEADD(Year, COALESCE(minor_work.cutoff_age, minor_resident.cutoff_age, 18), emp_m.birth_date)
          ORDER           BY
            emp.eor_employee_id,
            emp_m.ssn,
            emp_type.employee_type,
            emp.pay_frequency,
            workperiod,
            emp_mtf.eor_employee_minor_trust_fund_id,
            ps.pay_sheet_id
		  --,emp_mtf.created_on

          IF OBJECT_ID('tempdb..#tmp_neg_mtf') IS NOT NULL
            DROP TABLE #tmp_neg_mtf

          SELECT          DISTINCT
                          ps.invoice_group_id,
                          ps.pay_sheet_id,
                          --MIN(tch.timecard_header_id) AS timecard_header_id,
                          --MIN(tchold.timecard_header_id) AS timecard_header_id_old,
                          tchold.pay_sheet_id AS pay_sheet_id_old,
                          ps_ded.eor_employee_minor_trust_fund_id AS eor_employee_minor_trust_fund_id,
                          SUM(ps_ded.amount) AS amount,
                          SUM(ps_ded.amount_calculated_on) AS calculated_on
          INTO            #tmp_neg_mtf
          FROM            Capspay.Tc_Timecard_Header tch
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                     AND ps.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tchold ON tch.timecard_header_adjusted_from_id = tchold.timecard_header_id
                                                               AND tchold.is_deleted = 0
          INNER JOIN      Capspay.Ps_Deduction ps_ded ON tchold.pay_sheet_id = ps_ded.pay_sheet_id
                                                         AND ps_ded.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_adjustment_id = tch.timecard_header_id
                                                                        AND tcha.is_deleted = 0
          WHERE           ps.invoice_group_id = @P_Invoice_Group_Id
                          AND tch.is_deleted = 0
                          AND tcha.is_negative_adjustment = 1
                          AND tcha.is_check_reissue = 0
          GROUP           BY
            ps.invoice_group_id,
            ps.pay_sheet_id,
		  tchold.pay_sheet_id,
            ps_ded.eor_employee_minor_trust_fund_id

          --SELECT          mtf.*,
          --                negmtf.timecard_header_id AS creditTimecard_Header_id,
          --                COALESCE(negmtf.calculated_on, 0) AS sumCreditCalculatedOn,
          --                COALESCE(negmtf.amount, 0) AS sumCreditAmount
          --FROM            #tmp_mtf mtf
          --LEFT OUTER JOIN #tmp_neg_mtf negmtf ON mtf.pay_sheet_id = negmtf.pay_sheet_id
          --                                       AND mtf.eor_employee_minor_trust_fund_id = negmtf.eor_employee_minor_trust_fund_id
	    INSERT INTO CapsPay.Ps_Deduction
	            ( Pay_Sheet_Id ,
	              Eor_Employee_Garnishment_Id ,
	              Eor_Employee_Minor_Trust_Fund_Id ,
	              Deduction_Date ,
	              Amount ,
	              Calc_By ,
	              Amount_Calculated_On ,
	              Is_Not_Taken ,
	              Is_Deleted ,
	              Update_Count ,
	              Created_On ,
	              Updated_On ,
	              Updated_By 
	            )
	    SELECT  mtf.pay_sheet_id,
	              NULL AS Eor_Employee_Garnishment_Id,
	              mtf.Eor_Employee_Minor_Trust_Fund_Id,
	              @P_Pay_Date AS Deduction_Date,
	              COALESCE(negmtf.amount, 0) AS Amount,
	              '%' AS Calc_By,
	              COALESCE(negmtf.calculated_on, 0) AS Amount_Calculated_On,
	              0 AS Is_Not_Taken,
	              0 AS Is_Deleted,
	              0 AS Update_Count,
	              GETDATE() AS Created_On,
	              GETDATE() AS Updated_On,
	              @P_User_Id AS Updated_By
          FROM            #tmp_mtf mtf
          LEFT OUTER JOIN #tmp_neg_mtf negmtf ON mtf.pay_sheet_id = negmtf.pay_sheet_id
                                                 AND mtf.eor_employee_minor_trust_fund_id = negmtf.eor_employee_minor_trust_fund_id
      END Try

      BEGIN CATCH
      THROW;
      END Catch
  END

Go 
