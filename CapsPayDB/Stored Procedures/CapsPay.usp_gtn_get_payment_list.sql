
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [CapsPay].[usp_gtn_get_payment_list] @P_Invoice_Group_Id BIGINT
AS
  BEGIN
      SET Nocount ON;
	  SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      BEGIN Try
          IF @P_Invoice_Group_Id IS NULL
            RETURN;

          IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
            DROP TABLE #tmp_gross_lines

		  SELECT *
          INTO   #tmp_gross_lines
          FROM   (SELECT tch.Timecard_Header_Id,
                         tcg.Work_Start_Date,
                         tcg.Work_End_Date,
                         tcg.Location_Id,
                         tcg.Geocode,
                         tcg.Actual_Work_Hours,
                         tcg.G_Hours AS pay_units,
                         tcg.G_Gross AS pay_amount,
                         tcg.Is_Taxable,
                         tcg.Schedule_Occupation_Id,
                         tcg.Project_Location_Id,
                         tcg.Project_Employee_Id,
                         tcg.is_supplemental_pay,
                         tcg.Contract_Id,
                         tcg.Union_Local_Id,
						 0 AS isTaxOverride
                  FROM   Capspay.Tc_Timecard_Header tch
                         INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                     AND tcg.is_deleted = 0
                         INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                           AND pb.is_deleted = 0
                         INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                              AND inv.is_deleted = 0
                         INNER JOIN Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                                   AND ig.is_deleted = 0
                  WHERE  tch.is_deleted = 0
                         AND ig.invoice_group_id = @P_Invoice_Group_Id
                  --Expenses
                  UNION ALL
                  SELECT tch.Timecard_Header_Id,
                         tce.expense_date AS Work_start_Date,
                         tce.expense_date AS Work_End_Date,
                         tce.Location_Id,
                         cpl.Geocode,
                         0 AS actual_work_hours,
                         tce.Expense_Quantity AS pay_units,
                         tce.Expense_Amount AS pay_amount,
                         tce.Is_Taxable,
                         tce.Schedule_Occupation_Id,
                         tce.Project_Location_Id,
                         tch.Project_Employee_Id,
                         tce.is_supplemental_pay,
                         tch.Contract_Id,
                         tch.Union_Local_Id,
						 0 AS isTaxOverride
                  FROM   Capspay.Tc_Timecard_Header tch
                         INNER JOIN CapsPay.vw_tc_expense tce ON tce.timecard_header_id = tch.timecard_header_id
                                                              AND tce.is_deleted = 0
                         INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                           AND pb.is_deleted = 0
                         INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                              AND inv.is_deleted = 0
                         INNER JOIN Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                                   AND ig.is_deleted = 0
                         INNER JOIN CapsPay.Cl_Project_Location cpl ON cpl.Project_Location_Id = tce.Project_Location_Id
                                                                       AND cpl.Is_Deleted = 0
                  WHERE  tch.is_deleted = 0
                         AND ig.invoice_group_id = @P_Invoice_Group_Id
                         AND tch.timecard_type_id != 5
                  --Other Pay
                  UNION ALL
                  SELECT tch.Timecard_Header_Id,
                         tco.Other_Pay_Date AS work_start_date,
                         tco.Other_Pay_Date AS Work_End_Date,
                         tch.Location_Id,
                         cpl.Geocode,
                         0 AS Actual_Work_Hours,
                         tco.other_pay_quantity AS pay_units,
                         tco.other_pay_total_gross AS pay_amount,
                         tco.Is_Taxable,
                         tco.Schedule_Occupation_Id,
                         tch.Project_Location_Id,
                         tch.Project_Employee_Id,
                         tco.is_supplemental_pay,
                         tch.Contract_Id,
                         tch.Union_Local_Id,
						 0 AS isTaxOverride
                  FROM   Capspay.Tc_Timecard_Header tch
                         INNER JOIN CapsPay.vw_Tc_Other_Pay tco ON tco.timecard_header_id = tch.timecard_header_id
                                                                AND tco.is_deleted = 0
                         INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                           AND pb.is_deleted = 0
                         INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                              AND inv.is_deleted = 0
                         INNER JOIN Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                                   AND ig.is_deleted = 0
                         INNER JOIN CapsPay.Cl_Project_Location cpl ON cpl.Project_Location_Id = tch.Project_Location_Id
                                                                       AND cpl.Is_Deleted = 0
                  WHERE  tch.is_deleted = 0
                         AND ig.invoice_group_id = @P_Invoice_Group_Id
                         AND tch.timecard_type_id != 5) a

						 UPDATE tcg SET tcg.isTaxOverride=1
						 FROM #tmp_gross_lines tcg 
						 JOIN CapsPay.Tc_Tax_Override taxoverride
						 ON taxoverride.Timecard_Header_Id = tcg.Timecard_Header_Id
						 AND taxoverride.Is_Deleted=0 AND taxoverride.Tax_Override_Amount>0

          --AND is_taxable = 1
          CREATE INDEX Ix_#tmp_gross_lines_timecard_header_id
            ON #tmp_gross_lines(timecard_header_id)

          CREATE INDEX Ix_#tmp_gross_lines_project_employee_id
            ON #tmp_gross_lines(project_employee_id)

          SELECT          emp.eor_employee_id AS eorEmployeeId,
                          emp_m.ssn AS ssn,
                          emp_m.last_name + ', ' + emp_m.first_name AS employeeName,
                          ps.pay_sheet_id AS paySheetId,
                          MIN(tch.timecard_header_id) AS timecardHeaderId,
                          ig.pay_date AS payDate,
                          MIN(CONVERT(INT,ISNULL(tcha.is_void_check, 0))) AS isVoidCheck,
                          MAX(ISNULL(CONVERT(INT,tcha.is_negative_adjustment), 0)) AS isAdjustment,
                          MAX(ISNULL(tcha.adjustment_type, '')) AS adjustmentType,
                          MAX(ISNULL(tcha.void_type, '')) AS voidType,
                          MAX(ISNULL(CONVERT(INT,tcha.is_net_returned), 0)) AS isNetReturned,
                          MAX(CONVERT(INT,tcg.is_taxable)) AS isTaxable,
                          iif(isnull(proj_emp.is_pay_expense_sep_check, 0) = 1, 1, emp.is_expense_on_sep_check) AS isPayExpenseSepCheck,
                          0 isAllowSeparatePayCheck,
                          '1' AS rowType,
                          SUM(tcg.pay_amount) AS employeeGross,
                          0 AS psEorTaxId,
                          '' AS swtState,
                          0.00 AS employeeTaxes,
                          0.00 AS employeeDeductions,
                          0 AS isZeroNet,
                          0 AS deductionTypeId,
                          0 AS isBillableDeduction,
                          '' AS tk1,
                          '' AS tk2,
                          '' AS tk3,
                          '' AS tk4,
                          '' AS tk5,
                          '' AS tk6,
                          '' AS tk7,
                          '' AS tk8,
                          '' AS tk9,
                          '' AS tk10,
                          0.00 AS employeeGarnishmentMtf,
                          0.00 AS employeeVoidedNet,
                          iif(tcha.adjustment_type = 'Wrong_Employee', 0, tch.is_reduce_fwt_to_avoid_recoup) AS isReduceFwtToAvoidRecoup,
                          iif(tcha.adjustment_type = 'Wrong_Employee', 0, tch.is_reduce_swt_to_avoid_recoup) AS isReduceSwtToAvoidRecoup,
                          emp.employee_type_id AS employeeTypeId,
						  tcg.isTaxOverride
          FROM            Capspay.Pr_Invoice_Group ig WITH (Nolock)
          INNER JOIN      Capspay.Ps_Pay_Sheet ps WITH (Nolock) ON ig.invoice_group_id = ps.invoice_group_id
                                                                   AND ps.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch WITH (Nolock) ON ps.pay_sheet_id = tch.pay_sheet_id
                                                                          AND tch.is_deleted = 0
          INNER JOIN      #tmp_gross_lines tcg WITH (Nolock) ON tcg.timecard_header_id = tch.timecard_header_id                                                               
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                        AND tcha.is_deleted = 0
          INNER JOIN      Capspay.Em_Project_Employee proj_emp ON proj_emp.project_employee_id = tcg.project_employee_id
                                                                  AND proj_emp.is_deleted = 0
          INNER JOIN      Capspay.Em_Employee cl_emp ON cl_emp.employee_id = proj_emp.employee_id
                                                        AND cl_emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp WITH (Nolock) ON cl_emp.eor_employee_id = emp.eor_employee_id
                                                                       AND ig.eor_id = emp.eor_id
                                                                       AND emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                  AND emp_m.is_deleted = 0
          WHERE           ig.invoice_group_id = @P_Invoice_Group_Id
                          AND ig.is_deleted = 0
          GROUP           BY
            emp.eor_employee_id,
            emp_m.ssn,
            emp_m.last_name + ', ' + emp_m.first_name,
            ps.pay_sheet_id,
            --tch.timecard_header_id,
            ig.pay_date,
			tcg.isTaxOverride,
            --ISNULL(tcha.is_void_check, 0),
            --ISNULL(tcha.is_negative_adjustment, 0),
            --ISNULL(tcha.adjustment_type, ''),
            --ISNULL(tcha.void_type, ''),
            --ISNULL(tcha.is_net_returned, 0),
            --tcg.is_taxable,
            iif(isnull(proj_emp.is_pay_expense_sep_check, 0) = 1, 1, emp.is_expense_on_sep_check),
            iif(tcha.adjustment_type = 'Wrong_Employee', 0, tch.is_reduce_fwt_to_avoid_recoup),
            iif(tcha.adjustment_type = 'Wrong_Employee', 0, tch.is_reduce_swt_to_avoid_recoup),
            emp.employee_type_id
          UNION ALL
          SELECT     0 AS eorEmployeeId,
                     0 AS ssn,
                     '' AS employeeName,
                     ps.pay_sheet_id AS paySheetId,
                     0 AS timecardHeaderId,
                     ig.pay_date AS payDate,
                     0 AS isVoidCheck,
                     0 AS isAdjustment,
                     '' AS adjustmentType,
                     '' AS voidType,
                     0 AS isNetReturned,
                     0 AS isTaxable,
                     0 AS isPayExpenseSepCheck,
                     0 isAllowSeparatePayCheck,
                     '2' AS rowType,
                     0.00 AS employeeGross,
                     0 AS psEorTaxId,
                     '' AS swtState,
                     SUM(eor_tax.amount) AS employeeTaxes,
                     0.00 AS employeeDeductions,
                     0 AS isZeroNet,
                     0 AS deductionTypeId,
                     0 AS isBillableDeduction,
                     '' AS tk1,
                     '' AS tk2,
                     '' AS tk3,
                     '' AS tk4,
                     '' AS tk5,
                     '' AS tk6,
                     '' AS tk7,
                     '' AS tk8,
                     '' AS tk9,
                     '' AS tk10,
                     0.00 AS employeeGarnishmentMtf,
                     0.00 AS employeeVoidedNet,
                     0 AS isReduceFwtToAvoidRecoup,
                     0 AS isReduceSwtToAvoidRecoup,
                     emp.employee_type_id AS employeeTypeId,
					  0 AS isTaxOverride
          FROM       Capspay.Pr_Invoice_Group ig WITH (Nolock)
          INNER JOIN Capspay.Ps_Pay_Sheet ps WITH (Nolock) ON ig.invoice_group_id = ps.invoice_group_id
                                                              AND ps.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                       AND tch.is_deleted = 0
          INNER JOIN Capspay.Ps_Eor_Tax eor_tax WITH (Nolock) ON tch.timecard_header_id = eor_tax.timecard_header_id
                                                                 AND eor_tax.is_employee_tax = 1
                                                                 AND eor_tax.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee emp WITH (Nolock) ON emp.eor_employee_id = tch.eor_employee_id
                                                                  AND emp.is_deleted = 0
          WHERE      ig.invoice_group_id = @P_Invoice_Group_Id
                     AND ig.is_deleted = 0
          GROUP      BY
            ps.pay_sheet_id,
            ig.pay_date,
            emp.employee_type_id
          UNION ALL
          SELECT     0 AS eorEmployeeId,
                     0 AS ssn,
                     '' AS employeeName,
                     ps.pay_sheet_id AS paySheetId,
                     0 AS timecardHeaderId,
                     ig.pay_date AS payDate,
                     0 AS isVoidCheck,
                     0 AS isAdjustment,
                     '' AS adjustmentType,
                     '' AS voidType,
                     0 AS isNetReturned,
                     0 AS isTaxable,
                     0 AS isPayExpenseSepCheck,
                     0 isAllowSeparatePayCheck,
                     '3' AS rowType,
                     0.00 AS employeeGross,
                     0 AS psEorTaxId,
                     '' AS swtState,
                     0.00 AS employeeTaxes,
                     0.00 AS employeeDeductions,
                     0 AS isZeroNet,
                     0 AS deductionTypeId,
                     0 AS isBillableDeduction,
                     '' AS tk1,
                     '' AS tk2,
                     '' AS tk3,
                     '' AS tk4,
                     '' AS tk5,
                     '' AS tk6,
                     '' AS tk7,
                     '' AS tk8,
                     '' AS tk9,
                     '' AS tk10,
                     SUM(garn_mtf.amount) AS employeeGarnishmentMtf,
                     0.00 AS employeeVoidedNet,
                     0 AS isReduceFwtToAvoidRecoup,
                     0 AS isReduceSwtToAvoidRecoup,
                     emp.employee_type_id AS employeeTypeId,
					 0 AS isTaxOverride
          FROM       Capspay.Pr_Invoice_Group ig WITH (Nolock)
          INNER JOIN Capspay.Ps_Pay_Sheet ps WITH (Nolock) ON ig.invoice_group_id = ps.invoice_group_id
                                                              AND ps.is_deleted = 0
          INNER JOIN Capspay.Ps_Deduction garn_mtf WITH (Nolock) ON ps.pay_sheet_id = garn_mtf.pay_sheet_id
                                                                    AND garn_mtf.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee emp WITH (Nolock) ON emp.eor_employee_id = ps.eor_employee_id
                                                                  AND emp.is_deleted = 0
          WHERE      ig.invoice_group_id = @P_Invoice_Group_Id
                     AND ig.is_deleted = 0
          GROUP      BY
            ps.pay_sheet_id,
            ig.pay_date,
            emp.employee_type_id
          UNION ALL
          SELECT     0 AS eorEmployeeId,
                     0 AS ssn,
                     '' AS employeeName,
                     ps.pay_sheet_id AS paySheetId,
                     tc_ded.timecard_header_id AS timecardHeaderId,
                     ig.pay_date AS payDate,
                     0 AS isVoidCheck,
                     0 AS isAdjustment,
                     '' AS adjustmentType,
                     '' AS voidType,
                     0 AS isNetReturned,
                     0 AS isTaxable,
                     0 AS isPayExpenseSepCheck,
                     0 isAllowSeparatePayCheck,
                     '4' AS rowType,
                     0.00 AS employeeGross,
                     0 AS psEorTaxId,
                     '' AS swtState,
                     0.00 AS employeeTaxes,
                     SUM(CASE
                           WHEN tcha.Timecard_Header_Adjustment_Id IS NOT NULL OR isnull(tc_ded.is_zero_net,0) = 0 THEN
                             tc_ded.amount
                           ELSE
                             0
                         END) AS employeeDeductions,
                     MAX(CASE 
						WHEN tc_ded.Amount < 0 THEN 0
						ELSE tc_ded.is_zero_net 
						END) AS isZeroNet,
                     ded_type.deduction_type_id AS deductionTypeId,
                     ded_type.is_billable_deduction AS isBillableDeduction,
                     COALESCE(tc_ded.tk1_val, '') AS tk1,
                     COALESCE(tc_ded.tk2_val, '') AS tk2,
                     COALESCE(tc_ded.tk3_val, '') AS tk3,
                     COALESCE(tc_ded.tk4_val, '') AS tk4,
                     COALESCE(tc_ded.tk5_val, '') AS tk5,
                     COALESCE(tc_ded.tk6_val, '') AS tk6,
                     COALESCE(tc_ded.tk7_val, '') AS tk7,
                     COALESCE(tc_ded.tk8_val, '') AS tk8,
                     COALESCE(tc_ded.tk9_val, '') AS tk9,
                     COALESCE(tc_ded.tk10_val, '') AS tk10,
                     0.00 AS employeeGarnishmentMtf,
                     0.00 AS employeeVoidedNet,
                     0 AS isReduceFwtToAvoidRecoup,
                     0 AS isReduceSwtToAvoidRecoup,
                     emp.employee_type_id AS employeeTypeId,
					 0 AS isTaxOverride
          FROM       Capspay.Pr_Invoice_Group ig WITH (Nolock)
          INNER JOIN Capspay.Ps_Pay_Sheet ps WITH (Nolock) ON ig.invoice_group_id = ps.invoice_group_id
                                                              AND ps.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch WITH (Nolock) ON ps.pay_sheet_id = tch.pay_sheet_id
                                                                     AND tch.is_deleted = 0
	      LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id AND tcha.Is_Deleted = 0           
          INNER JOIN Capspay.Tc_Timecard_Deduction tc_ded WITH (Nolock) ON tc_ded.timecard_header_id = tch.timecard_header_id
                                                                           AND isnull(tc_ded.is_not_taken,0) = 0
                                                                           AND tc_ded.is_deleted = 0
          INNER JOIN Capspay.Pr_Deduction_Type ded_type WITH (Nolock) ON tc_ded.deduction_type_id = ded_type.deduction_type_id
                                                                         AND ded_type.Is_Active = 1
																		 AND ded_type.is_deleted = 0
														   AND ded_type.Deduction_Type_Id != 1153 -- Exclude offsetting garnsihment credit
          INNER JOIN Capspay.Eo_Eor_Employee emp WITH (Nolock) ON emp.eor_employee_id = tch.eor_employee_id
                                                                  AND emp.is_deleted = 0
          WHERE      ig.invoice_group_id = @P_Invoice_Group_Id
                     AND ig.is_deleted = 0
          GROUP      BY
            ps.pay_sheet_id,
            tc_ded.timecard_header_id,
            ig.pay_date,
            CASE WHEN tcha.Timecard_Header_Adjustment_Id IS NOT NULL THEN 0
				 ELSE tc_ded.is_zero_net END,
            ded_type.deduction_type_id,
            ded_type.is_billable_deduction,
            COALESCE(tc_ded.tk1_val, ''),
            COALESCE(tc_ded.tk2_val, ''),
            COALESCE(tc_ded.tk3_val, ''),
            COALESCE(tc_ded.tk4_val, ''),
            COALESCE(tc_ded.tk5_val, ''),
            COALESCE(tc_ded.tk6_val, ''),
            COALESCE(tc_ded.tk7_val, ''),
            COALESCE(tc_ded.tk8_val, ''),
            COALESCE(tc_ded.tk9_val, ''),
            COALESCE(tc_ded.tk10_val, ''),
            emp.employee_type_id
          UNION ALL
          SELECT          0 AS eorEmployeeId,
                          0 AS ssn,
                          '' AS employeeName,
                          ps.pay_sheet_id AS paySheetId,
                          0 AS timecardHeaderId,
                          ig.pay_date AS payDate,
                          0 AS isVoidCheck,
                          0 AS isAdjustment,
                          '' AS adjustmentType,
                          '' AS voidType,
                          0 AS isNetReturned,
                          0 AS isTaxable,
                          0 AS isPayExpenseSepCheck,
                          0 isAllowSeparatePayCheck,
                          '5' AS rowType,
                          0.00 AS employeeGross,
                          eor_tax.ps_eor_tax_id AS psEorTaxId,
                          '' AS swtState,
                          SUM(eor_tax.amount) AS employeeTaxes,
                          0.00 AS employeeDeductions,
                          0 AS isZeroNet,
                          0 AS deductionTypeId,
                          0 AS isBillableDeduction,
                          '' AS tk1,
                          '' AS tk2,
                          '' AS tk3,
                          '' AS tk4,
                          '' AS tk5,
                          '' AS tk6,
                          '' AS tk7,
                          '' AS tk8,
                          '' AS tk9,
                          '' AS tk10,
                          0.00 AS employeeGarnishmentMtf,
                          0.00 AS employeeVoidedNet,
                          0 AS isReduceFwtToAvoidRecoup,
                          0 AS isReduceSwtToAvoidRecoup,
                          emp.employee_type_id AS employeeTypeId,
					       0 AS isTaxOverride
          FROM            Capspay.Pr_Invoice_Group ig WITH (Nolock)
          INNER JOIN      Capspay.Ps_Pay_Sheet ps WITH (Nolock) ON ig.invoice_group_id = ps.invoice_group_id
                                                                   AND ps.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                            AND tch.is_deleted = 0
          INNER JOIN      Capspay.Ps_Eor_Tax eor_tax WITH (Nolock) ON tch.timecard_header_id = eor_tax.timecard_header_id
                                                                      AND eor_tax.is_employee_tax = 1
                                                                      AND eor_tax.is_deleted = 0
          INNER JOIN      Capspay.Pr_Tax_Type tax_type WITH (Nolock) ON eor_tax.tax_type_id = tax_type.tax_type_id
                                                                        AND tax_type.tax_type = '00-000-0000-FIT-000'
                                                                        AND tax_type.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp WITH (Nolock) ON emp.eor_employee_id = tch.eor_employee_id
                                                                       AND emp.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                        AND tcha.is_deleted = 0
          WHERE           ig.invoice_group_id = @P_Invoice_Group_Id
                          AND isnull(tcha.is_negative_adjustment, 0) = 0
                          AND ig.is_deleted = 0
          GROUP           BY
            ps.pay_sheet_id,
            ig.pay_date,
            eor_tax.ps_eor_tax_id,
            emp.employee_type_id
          UNION ALL
          SELECT          0 AS eorEmployeeId,
                          0 AS ssn,
                          '' AS employeeName,
                          ps.pay_sheet_id AS paySheetId,
                          eor_tax.timecard_header_id AS timecardHeaderId,
                          ig.pay_date AS payDate,
                          0 AS isVoidCheck,
                          0 AS isAdjustment,
                          '' AS adjustmentType,
                          '' AS voidType,
                          0 AS isNetReturned,
                          0 AS isTaxable,
                          0 AS isPayExpenseSepCheck,
                          0 isAllowSeparatePayCheck,
                          '6' AS rowType,
                          0.00 AS employeeGross,
                          eor_tax.ps_eor_tax_id AS psEorTaxId,
                          eor_tax.state AS swtState,
                          SUM(eor_tax.amount) AS employeeTaxes,
                          0.00 AS employeeDeductions,
                          0 AS isZeroNet,
                          0 AS deductionTypeId,
                          0 AS isBillableDeduction,
                          '' AS tk1,
                          '' AS tk2,
                          '' AS tk3,
                          '' AS tk4,
                          '' AS tk5,
                          '' AS tk6,
                          '' AS tk7,
                          '' AS tk8,
                          '' AS tk9,
                          '' AS tk10,
                          0.00 AS employeeGarnishmentMtf,
                          0.00 AS employeeVoidedNet,
                          0 AS isReduceFwtToAvoidRecoup,
                          0 AS isReduceSwtToAvoidRecoup,
                          emp.employee_type_id AS employeeTypeId,
					      0 AS isTaxOverride
          FROM            Capspay.Pr_Invoice_Group ig WITH (Nolock)
          INNER JOIN      Capspay.Ps_Pay_Sheet ps WITH (Nolock) ON ig.invoice_group_id = ps.invoice_group_id
                                                                   AND ps.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                            AND tch.is_deleted = 0
          INNER JOIN      Capspay.Ps_Eor_Tax eor_tax WITH (Nolock) ON tch.timecard_header_id = eor_tax.timecard_header_id
                                                                      AND eor_tax.is_employee_tax = 1
                                                                      AND eor_tax.is_deleted = 0
          INNER JOIN      Capspay.Pr_Tax_Type tax_type WITH (Nolock) ON eor_tax.tax_type_id = tax_type.tax_type_id
                                                                        AND tax_type.is_state = 1
                                                                        AND isnull(tax_type.[state], '') > ''
                                                                        AND tax_type.tax_type LIKE '%-SIT-%'
                                                                        AND tax_type.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp WITH (Nolock) ON emp.eor_employee_id = tch.eor_employee_id
                                                                       AND emp.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha WITH (Nolock) ON tch.timecard_header_id = tcha.timecard_header_id
                                                                                      AND tcha.is_deleted = 0
          WHERE           ig.invoice_group_id = @P_Invoice_Group_Id
                          AND isnull(tcha.is_negative_adjustment, 0) = 0
                          AND ig.is_deleted = 0
          GROUP           BY
            ps.pay_sheet_id,
            eor_tax.timecard_header_id,
            ig.pay_date,
            eor_tax.[state],
            eor_tax.ps_eor_tax_id,
            eor_tax.timecard_header_id,
            eor_tax.[state],
            emp.employee_type_id
          UNION ALL
          SELECT     ps.eor_employee_id AS eorEmployeeId,
                     0 ssn,
                     '' AS employeeName,
                     ps.pay_sheet_id AS paySheetId,
                     0 AS timecardHeaderId,
                     ig.pay_date AS payDate,
                     1 AS isVoidCheck,
                     1 AS isAdjustment,
                     '' AS adjustmentType,
                     '' AS voidType,
                     0 AS isNetReturned,
                     0 AS isTaxable,
                     0 AS isPayExpenseSepCheck,
                     0 isAllowSeparatePayCheck,
                     '99' AS rowType,
                     0.00 AS employeeGross,
                     0 AS psEorTaxId,
                     '' AS swtState,
                     0.00 AS employeeTaxes,
                     0.00 AS employeeDeductions,
                     0 AS isZeroNet,
                     0 AS deductionTypeId,
                     0 AS isBillableDeduction,
                     '' AS tk1,
                     '' AS tk2,
                     '' AS tk3,
                     '' AS tk4,
                     '' AS tk5,
                     '' AS tk6,
                     '' AS tk7,
                     '' AS tk8,
                     '' AS tk9,
                     '' AS tk10,
                     0.00 AS employeeGarnishmentMtf,
                     SUM(pp.amount) AS employeeVoidedNet,
                     0 AS isReduceFwtToAvoidRecoup,
                     0 AS isReduceSwtToAvoidRecoup,
                     emp.employee_type_id AS employeeTypeId,
					 0 AS isTaxOverride
          FROM       Capspay.Pr_Invoice_Group ig WITH (Nolock)
          INNER JOIN Capspay.Ps_Pay_Sheet ps WITH (Nolock) ON ig.invoice_group_id = ps.invoice_group_id
                                                              AND ps.is_deleted = 0
          INNER JOIN Capspay.Ps_Payment pp WITH (Nolock) ON ps.pay_sheet_id = pp.pay_sheet_id
                                                            AND pp.payment_status = 'V'
                                                            AND pp.amount < 0.00
                                                            AND pp.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee emp WITH (Nolock) ON emp.eor_employee_id = ps.eor_employee_id
                                                                  AND emp.is_deleted = 0
          WHERE      ig.invoice_group_id = @P_Invoice_Group_Id
                     AND ig.is_deleted = 0
          GROUP      BY
            ps.pay_sheet_id,
            ig.pay_date,
            ps.eor_employee_id,
            emp.employee_type_id
          ORDER      BY
            employeetypeid,
            paysheetid,
            paydate,
            rowtype,
            iszeronet,
            istaxable,
            ispayexpensesepcheck,
            swtstate
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END
