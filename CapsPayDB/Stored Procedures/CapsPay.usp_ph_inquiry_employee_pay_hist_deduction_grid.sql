SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[usp_ph_inquiry_employee_pay_hist_deduction_grid] @P_Eor_Employee_Id INT,
                                                                             @P_Pay_Sheet_Id    BIGINT,
                                                                             @P_Chk_Num         INT,
                                                                             @P_All_Chk_Dates   INT,
                                                                             @P_Chk_Date_From   DATE,
                                                                             @P_Chk_Date_To     DATE,
                                                                             @P_Tax_Year        INT,
                                                                             @P_Quarter         INT -- 1 Q1, -- 2 Q2, -- 3 Q3, --4 Q4, --5 YTD
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

  BEGIN
      BEGIN TRY
          DECLARE @V_Pay_Period_Q INT

          SET @V_Pay_Period_Q=concat(@P_Tax_Year, format(@P_Quarter, '00'))

          IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
            DROP TABLE #tmp_results;

          IF OBJECT_ID('tempdb..#tmp_results1') IS NOT NULL
            DROP TABLE #tmp_results1;

          CREATE TABLE #tmp_results
            (
               totals         VARCHAR(10),
               eoremployeeid  INT,
               deductioncode  VARCHAR(30),
               shortdesc      VARCHAR(255),
               dedtype        VARCHAR(10),
               dedamount      DECIMAL(18, 2),
               dedtotal       DECIMAL(18, 2),
               minytdgross    DECIMAL(18, 2),
               maxytdgross    DECIMAL(18, 2),
               dedlimit       DECIMAL(18, 2),
               maxcheckdeduct DECIMAL(18, 2),
               vendorno       VARCHAR(20),
               is_credit      BIT
            )

          INSERT INTO #tmp_results
          SELECT          'Totals' AS Totals,
                          ps.eor_employee_id AS eoremployeeid,
                          garn_type.garnishment_type AS deductionCode,
                          garn_type.garnishment_type_description AS shortDescription,
                          '' AS type,
                          SUM(ded.amount) AS amount,
                          SUM(COALESCE(eor_gar.amt_due, 0)) AS total,
                          0 AS minimumYtdGross,
                          0 AS maximumYtdGross,
                          0 AS deductionLimit,
                          0 AS maximumCheckDeduction,
                          COALESCE(vendor.am_vendor_no, '') AS vendorNumber,
                          0 AS is_credit
          FROM            Capspay.Ps_Deduction ded
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = ded.pay_sheet_id
                                                     AND (@P_Eor_Employee_Id IS NULL
                                                           OR ps.eor_employee_id = @P_Eor_Employee_Id)
                                                     AND ps.is_deleted = 0
                                                     AND ded.is_deleted = 0
                                                     AND (@P_Pay_Sheet_Id IS NULL
                                                           OR ps.pay_sheet_id = @P_Pay_Sheet_Id)
          INNER JOIN      Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                         AND ig.is_checks_printed = 1
                                                         AND ig.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee_Garnishment eor_gar ON ded.eor_employee_garnishment_id = eor_gar.eor_employee_garnishment_id
                                                                         AND eor_gar.is_deleted = 0
          LEFT OUTER JOIN Capspay.Pr_Garnishment_Type garn_type ON garn_type.garnishment_type_id = eor_gar.garnishment_type_id
                                                                   AND garn_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Pr_Vendor vendor ON vendor.pr_vendor_id = eor_gar.pr_vendor_id
                                                      AND vendor.is_deleted = 0
          WHERE           (@P_All_Chk_Dates = 1
                            OR (@P_Chk_Date_From IS NULL
                                 OR ps.pay_date BETWEEN @P_Chk_Date_From AND @P_Chk_Date_To))
                          AND (1900 > @P_Tax_Year
                                OR @P_Tax_Year IS NULL
                                OR (COALESCE(ps.pay_year, 2011) = @P_Tax_Year
                                    AND (@P_Quarter = 5
                                          OR ps.pay_period_q = @V_Pay_Period_Q)))
                          AND (@P_Chk_Num IS NULL
                                OR ps.check_number = @P_Chk_Num)
          GROUP           BY
            garn_type.garnishment_type,
            garn_type.garnishment_type_description,
            COALESCE(vendor.am_vendor_no, ''),
            ps.eor_employee_id

          INSERT INTO #tmp_results
          SELECT          'Totals' AS Totals,
                          ps.eor_employee_id AS eoremployeeid,
                          garn_type.garnishment_type AS deductionCode,
                          garn_type.garnishment_type_description AS shortDescription,
                          '' AS type,
                          -SUM(ded.amount) AS amount,
                          SUM(COALESCE(eor_gar.amt_due, 0)) AS total,
                          0 AS minimumYtdGross,
                          0 AS maximumYtdGross,
                          0 AS deductionLimit,
                          0 AS maximumCheckDeduction,
                          COALESCE(vendor.am_vendor_no, '') AS vendorNumber,
                          1 AS is_credit
          FROM            Capspay.Eo_Eor_Employee_Garnishment_Credit ded
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ps.eor_employee_id = ded.eor_employee_id
                                                     AND ps.invoice_group_id = ded.invoice_group_id
                                                     AND (@P_Eor_Employee_Id IS NULL
                                                           OR ps.eor_employee_id = @P_Eor_Employee_Id)
                                                     AND ps.is_deleted = 0
                                                     AND ded.is_deleted = 0
                                                     AND (@P_Pay_Sheet_Id IS NULL
                                                           OR ps.pay_sheet_id = @P_Pay_Sheet_Id)
          INNER JOIN      Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                         AND ig.is_checks_printed = 1
                                                         AND ig.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee_Garnishment eor_gar ON ded.eor_employee_garnishment_id = eor_gar.eor_employee_garnishment_id
                                                                         AND eor_gar.is_deleted = 0
          LEFT OUTER JOIN Capspay.Pr_Garnishment_Type garn_type ON garn_type.garnishment_type_id = eor_gar.garnishment_type_id
                                                                   AND garn_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Pr_Vendor vendor ON vendor.pr_vendor_id = eor_gar.pr_vendor_id
                                                      AND vendor.is_deleted = 0
          WHERE           (@P_All_Chk_Dates = 1
                            OR (@P_Chk_Date_From IS NULL
                                 OR ps.pay_date BETWEEN @P_Chk_Date_From AND @P_Chk_Date_To))
                          AND (1900 > @P_Tax_Year
                                OR @P_Tax_Year IS NULL
                                OR (COALESCE(ps.pay_year, 2011) = @P_Tax_Year
                                    AND (@P_Quarter = 5
                                          OR ps.pay_period_q = @V_Pay_Period_Q)))
                          AND (@P_Chk_Num IS NULL
                                OR ps.check_number = @P_Chk_Num)
          GROUP           BY
            garn_type.garnishment_type,
            garn_type.garnishment_type_description,
            COALESCE(vendor.am_vendor_no, ''),
            ps.eor_employee_id

          INSERT INTO #tmp_results
          SELECT          'Totals' AS Totals,
                          ps.eor_employee_id,
                          concat('MTF ', mtf.state) AS deductionCode,
                          concat('Minor Trust ', mtf.state) AS shortDesc,
                          mtf.state AS dedType,
                          SUM(ded.amount) AS dedAmount,
                          0 AS dedTotal,
                          COALESCE(SUM(minimum_contract_amount), 0) AS minYtdGross,
                          0 AS maxYtdGross,
                          0 AS dedLimit,
                          0 AS maxCheckDeduct,
                          COALESCE(vendor.am_vendor_no, '') AS vendorNo,
                          0 AS is_credit
          FROM            Capspay.Ps_Deduction ded
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = ded.pay_sheet_id
                                                     AND (@P_Eor_Employee_Id IS NULL
                                                           OR ps.eor_employee_id = @P_Eor_Employee_Id)
                                                     AND ps.is_deleted = 0
                                                     AND ded.is_deleted = 0
                                                     AND (@P_Pay_Sheet_Id IS NULL
                                                           OR ps.pay_sheet_id = @P_Pay_Sheet_Id)
          INNER JOIN      Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                         AND ig.is_checks_printed = 1
                                                         AND ig.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee_Minor_Trust_Fund mtf ON ded.eor_employee_minor_trust_fund_id = mtf.eor_employee_minor_trust_fund_id
                                                                          AND mtf.is_deleted = 0
          LEFT OUTER JOIN Capspay.Pr_Vendor vendor ON vendor.pr_vendor_id = mtf.pr_vendor_id
                                                      AND vendor.is_deleted = 0
          LEFT OUTER JOIN Capspay.Su_Minor_Trust smtf ON mtf.[state] = smtf.[state]
          WHERE           (@P_All_Chk_Dates = 1
                            OR (@P_Chk_Date_From IS NULL
                                 OR ps.pay_date BETWEEN @P_Chk_Date_From AND @P_Chk_Date_To))
                          AND (1900 > @P_Tax_Year
                                OR @P_Tax_Year IS NULL
                                OR (COALESCE(ps.pay_year, 2011) = @P_Tax_Year
                                    AND (@P_Quarter = 5
                                          OR ps.pay_period_q = @V_Pay_Period_Q)))
                          AND (@P_Chk_Num IS NULL
                                OR ps.check_number = @P_Chk_Num)
          GROUP           BY
            concat('MTF ', mtf.[state]),
            concat('Minor Trust ', mtf.[state]),
            mtf.state,
            COALESCE(vendor.am_vendor_no, ''),
            ps.eor_employee_id,
            mtf.state

          INSERT INTO #tmp_results
          SELECT          'Totals' AS Totals,
                          ps.eor_employee_id,
                          ded_type.deduction_type AS deductionCode,
                          ded_type.short_description AS shortDesc,
                          ded_type.calc_by AS dedType,
                          SUM(tc_ded.amount) AS dedAmount,
                          SUM(COALESCE(eor_ded.cap_lifetime_amt, uc_ded.cap_lifetime_amt, 0)) AS dedTotal,
                          0 AS minYtdGross,
                          SUM(COALESCE(CASE
								WHEN ded_type.cap_ytd_amt > 0 THEN 
								ded_type.cap_ytd_amt 
								ELSE
								eor_ded.cap_ytd_amt END, uc_ded.cap_ytd_amt, 0)) AS maxYtdGross,
                          0 AS dedLimit,
                          SUM(COALESCE(eor_ded.cap_check_amt, uc_ded.cap_check_amt, 0)) AS maxCheckDeduct,
                          COALESCE(epv.am_vendor_no, upv.am_vendor_no, '') AS vendorNo,
                          0 AS is_credit
          FROM            Capspay.Tc_Timecard_Deduction tc_ded
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tc_ded.timecard_header_id
                                                            AND tch.is_deleted = 0
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                     AND (@P_Eor_Employee_Id IS NULL
                                                           OR ps.eor_employee_id = @P_Eor_Employee_Id)
                                                     AND ps.is_deleted = 0
                                                     AND (@P_Pay_Sheet_Id IS NULL
                                                           OR ps.pay_sheet_id = @P_Pay_Sheet_Id)
          INNER JOIN      Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                         AND ig.is_checks_printed = 1
          INNER JOIN      Capspay.Pr_Deduction_Type ded_type ON ded_type.deduction_type_id = tc_ded.deduction_type_id
																AND ded_type.Is_Deleted = 0
          LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Deduction eor_ded ON tc_ded.eor_employee_deduction_id = eor_ded.eor_employee_deduction_id
                                                                       AND eor_ded.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Union_Contract_Deduction uc_ded ON tc_ded.union_contract_deduction_id = uc_ded.union_contract_deduction_id
                                                                        AND uc_ded.is_deleted = 0
          LEFT OUTER JOIN Capspay.Pr_Vendor epv ON epv.pr_vendor_id = eor_ded.pr_vendor_id
                                                   AND epv.is_deleted = 0
          LEFT OUTER JOIN Capspay.Pr_Vendor upv ON upv.pr_vendor_id = uc_ded.pr_vendor_id
                                                   AND upv.is_deleted = 0
          WHERE           tc_ded.is_deleted = 0
                          AND (@P_All_Chk_Dates = 1
                                OR (@P_Chk_Date_From IS NULL
                                     OR ps.pay_date BETWEEN @P_Chk_Date_From AND @P_Chk_Date_To))
                          AND (1900 > @P_Tax_Year
                                OR @P_Tax_Year IS NULL
                                OR (COALESCE(ps.pay_year, 2011) = @P_Tax_Year
                                    AND (@P_Quarter = 5
                                          OR ps.pay_period_q = @V_Pay_Period_Q)))
                          AND (@P_Chk_Num IS NULL
                                OR ps.check_number = @P_Chk_Num)
                          AND ISNULL(Is_Not_Taken,0)=0      
          GROUP           BY
            ded_type.deduction_type,
            ded_type.short_description,
            ded_type.calc_by,
            COALESCE(epv.am_vendor_no, upv.am_vendor_no, ''),
            ps.eor_employee_id,
            ded_type.deduction_type,
            ded_type.short_description,
            ded_type.calc_by

		/*
		/*As part of #7118, PFL has been made part of State Grid*/
          INSERT INTO #tmp_results
          SELECT     'Totals' AS Totals,
                     ps.eor_employee_id,
                     tc_ded.tax_type AS deductionCode,
                     NULL AS dedType,
                     NULL AS calcby,
                     SUM(tc_ded.amount) AS dedAmount,
                     0 AS dedTotal,
                     0 AS minYtdGross,
                     0 AS maxYtdGross,
                     0 AS dedLimit,
                     0 AS maxCheckDeduct,
                     0 AS vendorNo,
                     0 AS is_credit
          FROM       Capspay.Ps_Eor_Tax tc_ded
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tc_ded.timecard_header_id
                                                       AND tch.is_deleted = 0
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                AND (@P_Eor_Employee_Id IS NULL
                                                      OR ps.eor_employee_id = @P_Eor_Employee_Id)
                                                AND ps.is_deleted = 0
                                                AND (@P_Pay_Sheet_Id IS NULL
                                                      OR ps.pay_sheet_id = @P_Pay_Sheet_Id)
          INNER JOIN Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                    AND ig.is_checks_printed = 1
          WHERE      tc_ded.is_deleted = 0
                     AND tc_ded.tax_type = '36-000-0000-FLI-000'
                     AND (@P_All_Chk_Dates = 1
                           OR (@P_Chk_Date_From IS NULL
                                OR ps.pay_date BETWEEN @P_Chk_Date_From AND @P_Chk_Date_To))
                     AND (1900 > @P_Tax_Year
                           OR @P_Tax_Year IS NULL
                           OR (COALESCE(ps.pay_year, 2011) = @P_Tax_Year
                               AND (@P_Quarter = 5
                                     OR ps.pay_period_q = @V_Pay_Period_Q)))
                     AND (@P_Chk_Num IS NULL
                           OR ps.check_number = @P_Chk_Num)
          GROUP      BY
            ps.eor_employee_id,
            tc_ded.tax_type*/

          SELECT eoremployeeid AS eorEmployeeId,
                 deductioncode AS deductionCode,
                 shortdesc AS shortDescription,
                 dedtype AS type,
                 SUM(dedamount) AS amount,
                 SUM(dedtotal) AS total,
                 SUM(minytdgross) AS minimumYtdGross,
                 SUM(maxytdgross) AS maximumYtdGross,
                 SUM(dedlimit) AS deductionLimit,
                 SUM(maxcheckdeduct) AS maximumCheckDeduction,
                 vendorno AS vendorNumber,
                 is_credit
          INTO   #tmp_results1
          FROM   #tmp_results
          GROUP  BY
            GROUPING SETS((eoremployeeid, deductioncode, shortdesc, dedtype,
              vendorno, is_credit), (totals))
          ORDER  BY
            eoremployeeid,
            deductioncode

          UPDATE #tmp_results1
          SET    amount = amount - isnull((SELECT dedamount
                                           FROM   #tmp_results
                                           WHERE  deductioncode = 'OSET'), 0.00)
          WHERE  #tmp_Results1.eoremployeeid IS NULL

		  SELECT *
		  FROM   #tmp_results1
		  WHERE  ISNULL(deductioncode, '') != '36-000-0000-FLI-000' 

      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END

GO 