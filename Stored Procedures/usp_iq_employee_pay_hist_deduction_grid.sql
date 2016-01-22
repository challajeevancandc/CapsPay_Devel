CREATE PROCEDURE [CapsPay].[usp_iq_employee_pay_hist_deduction_grid] @p_Eor_Employee_Id INT,
                                                                     @p_Pay_Sheet_Id    BIGINT,
                                                                     @p_chk_num         INT,
                                                                     @p_All_chk_Dates   INT,
                                                                     @p_chk_Date_From   DATE,
                                                                     @p_chk_Date_To     DATE,
                                                                     @p_Tax_Year        INT,
                                                                     @p_Quarter         INT
AS
  BEGIN
      BEGIN TRY
          IF (COALESCE(@p_chk_num, '') = '')
            SET @p_Pay_Sheet_Id = NULL

          SET @p_Eor_Employee_Id = @p_Eor_Employee_Id
          SET @p_chk_num = @p_chk_num
          SET @p_All_chk_Dates = @p_All_chk_Dates
          SET @p_chk_Date_From = @p_chk_Date_From
          SET @p_chk_Date_To = @p_chk_Date_To
          SET @p_Tax_Year = @p_Tax_Year
          SET @p_Quarter = @p_Quarter

          SELECT          ps.eor_employee_id,
                          eor_gar.garnishment_type AS deductionCode,
                          eor_gar.garnishment_type AS shortDesc,
                          '' AS dedType,
                          SUM(ded.amount) AS dedAmount,
                          SUM(COALESCE(eor_gar.amt_due, 0)) AS dedTotal,
                          0 AS minYtdGross,
                          0 AS maxYtdGross,
                          0 AS dedLimit,
                          0 AS maxCheckDeduct,
                          COALESCE(MAX(vendor.am_vendor_no), '') AS vendorNo
          FROM            CapsPay.ps_deduction ded
          INNER JOIN      CapsPay.ps_pay_sheet ps ON ps.pay_sheet_id = ded.pay_sheet_id
                                                     AND ps.eor_employee_id = @p_Eor_Employee_Id
                                                     AND ps.is_deleted = 0
                                                     AND ded.is_deleted = 0
                                                     AND (@p_Pay_Sheet_Id IS NULL
                                                           OR ps.pay_sheet_id = ps.pay_sheet_id)
          INNER JOIN      CapsPay.pr_invoice_group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                         AND ig.is_checks_printed = 1
                                                         AND ig.is_deleted = 0
          INNER JOIN      CapsPay.eo_eor_employee_garnishment eor_gar ON ded.eor_employee_garnishment_id = eor_gar.eor_employee_garnishment_id
                                                                         AND eor_gar.is_deleted = 0
          LEFT OUTER JOIN CapsPay.pr_vendor vendor ON vendor.pr_vendor_id = eor_gar.pr_vendor_id
                                                      AND vendor.is_deleted = 0
          WHERE           (@p_All_chk_Dates = 1
                            OR (@p_chk_Date_From IS NULL
                                 OR ps.pay_date BETWEEN @p_chk_Date_From AND @p_chk_Date_To))
                          AND (1900 > @p_Tax_Year
                                OR (COALESCE(ps.pay_year, 2011) = @p_Tax_Year
                                    AND (@p_Quarter = 'YTD'
                                          OR CONVERT(VARCHAR, ps.pay_period_q) = concat(@p_Tax_Year, @p_Quarter))))
          GROUP           BY
            eor_gar.garnishment_type,
            eor_gar.garnishment_type,
            COALESCE(vendor.am_vendor_no, ''),
            ps.ideor_employee,
            eor_gar.garnishment_type,
            eor_gar.garnishment_type
          UNION
          SELECT          ps.ideor_employee,
                          concat('MTF ', mtf.state) AS deductionCode,
                          concat('Minor Trust ', mtf.state) AS shortDesc,
                          mtf.state AS dedType,
                          SUM(ded.amount) AS dedAmount,
                          0 AS dedTotal,
                          COALESCE(SUM(minimum_contract_amount), 0) AS minYtdGross,
                          0 AS maxYtdGross,
                          0 AS dedLimit,
                          0 AS maxCheckDeduct,
                          COALESCE(vendor.am_vendor_no, '') AS vendorNo
          FROM            CapsPay.ps_deduction ded
          INNER JOIN      CapsPay.ps_pay_sheet ps ON ps.pay_sheet_id = ded.pay_sheet_id
                                                     AND ps.eor_employee_id = @p_Eor_Employee_Id
                                                     AND ps.is_deleted = 0
                                                     AND ded.is_deleted = 0
                                                     AND (@p_Pay_Sheet_Id IS NULL
                                                           OR ps.pay_sheet_id = @p_Pay_Sheet_Id)
          INNER JOIN      CapsPay.pr_invoice_group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                         AND ig.is_checks_printed = 1
                                                         AND ig.is_deleted = 0
          INNER JOIN      CapsPay.eo_eor_employee_minor_trust_fund mtf ON ded.eor_employee_minor_trust_fund_id = mtf.eor_employee_minor_trust_fund_id
                                                                          AND mtf.is_deleted = 0
          LEFT OUTER JOIN CapsPay.pr_vendor vendor ON vendor.pr_vendor_id = mtf.pr_vendor_id
                                                      AND vendor.is_deleted = 0
          LEFT OUTER JOIN CapsPay.su_minor_trust smtf ON mtf.[state] = smtf.[state]
          WHERE           (@p_All_chk_Dates = 1
                            OR (@p_chk_Date_From IS NULL
                                 OR ps.pay_date BETWEEN @p_chk_Date_From AND @p_chk_Date_To))
                          AND (1900 > @p_Tax_Year
                                OR (COALESCE(ps.pay_year, 2011) = @p_Tax_Year
                                    AND (@p_Quarter = 'YTD'
                                          OR CONVERT(VARCHAR, ps.pay_period_q) = concat(@p_Tax_Year, @p_Quarter))))
          GROUP           BY
            concat('MTF ', mtf.[state]),
            concat('Minor Trust ', mtf.[state]),
            mtf.state,
            COALESCE(vendor.am_vendor_no, ''),
            ps.ideor_employee,
            mtf.state
          UNION
          SELECT          ps.ideor_employee,
                          ded_type.deduction_type AS deductionCode,
                          ded_type.short_description AS shortDesc,
                          ded_type.calc_by AS dedType,
                          SUM(tc_ded.amount) AS dedAmount,
                          SUM(COALESCE(eor_ded.cap_lifetime_amt, uc_ded.cap_lifetime_amt, 0)) AS dedTotal,
                          0 AS minYtdGross,
                          SUM(COALESCE(eor_ded.cap_ytd_amt, uc_ded.cap_ytd_amt, 0)) AS maxYtdGross,
                          0 AS dedLimit,
                          SUM(COALESCE(eor_ded.cap_check_amt, uc_ded.cap_check_amt, 0)) AS maxCheckDeduct,
                          COALESCE(evendor.am_vendor_no, uvendor.am_vendor_no, '') AS vendorNo
          FROM            CapsPay.tc_timecard_deduction tc_ded
          INNER JOIN      CapsPay.tc_timecard_header tch ON tch.timecard_header_id = tc_ded.timecard_header_id
                                                            AND tch.is_deleted = 0
                                                            AND tc_ded.is_deleted = 0
          INNER JOIN      CapsPay.ps_pay_sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                     AND ps.eor_employee_id = @p_Eor_Employee_Id
                                                     AND ps.is_deleted = 0
                                                     AND (@p_Pay_Sheet_Id IS NULL
                                                           OR ps.pay_sheet_id = @p_Pay_Sheet_Id)
          INNER JOIN      CapsPay.pr_invoice_group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                         AND ig.is_checks_printed = 1
          INNER JOIN      CapsPay.pr_deduction_type ded_type ON ded_type.deduction_type_id = tc_ded.deduction_type_id
          LEFT OUTER JOIN CapsPay.eo_eor_employee_deduction eor_ded ON tc_ded.eor_employee_deduction_id = eor_ded.eor_employee_deduction_id
                                                                       AND eor_ded.is_deleted = 0
          LEFT OUTER JOIN CapsPay.hg_union_contract_deduction uc_ded ON tc_ded.union_contract_deduction_id = uc_ded.union_contract_deduction_id
                                                                        AND uc_ded.is_deleted = 0
          LEFT OUTER JOIN CapsPay.pr_vendor epv ON epv.idpr_vendor = eor_ded.idpr_vendor
                                                   AND epv.deleted = 0
          LEFT OUTER JOIN CapsPay.pr_vendor upv ON upv.idpr_vendor = uc_ded.idpr_vendor
                                                   AND upv.deleted = 0
          WHERE           (@p_All_chk_Dates = 1
                            OR (@p_chk_Date_From IS NULL
                                 OR ps.pay_date BETWEEN @p_chk_Date_From AND @p_chk_Date_TO))
                          AND (1900 > @p_Tax_Year
                                OR (COALESCE(ps.pay_year, 2011) = @p_Tax_Year
                                    AND (@p_Quarter = 'YTD'
                                          OR CONVERT(VARCHAR, ps.pay_period_q) = concat(@p_Tax_Year, @p_Quarter))))
          GROUP           BY
            ded_type.deduction_type,
            ded_type.short_description,
            ded_type.calc_by,
            COALESCE(evendor.am_vendor_no, uvendor.am_vendor_no, ''),
            ps.ideor_employee,
            ded_type.deduction_type,
            ded_type.short_description,
            ded_type.calc_by
          ORDER           BY
            ideor_employee,
            deductioncode
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END

GO 
