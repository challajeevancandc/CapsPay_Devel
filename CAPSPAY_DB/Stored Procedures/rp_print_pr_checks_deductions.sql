SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[rp_print_pr_checks_deductions] @P_Pay_Sheet_Id              BIGINT,
                                                           @P_Is_Separate_Expense_Check BIT,
                                                           @P_Void_Status               BIT,
                                                           @P_Return_Rows               INT,
                                                           @P_Check_Page                BIGINT,
                                                           @P_Column                    INT,
                                                           @P_Deductions_Display        VARCHAR(10)
AS

    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

  BEGIN
      DECLARE @V_Pay_Sheet_Id_Reprint BIGINT
      DECLARE @V_Check_Page BIGINT
      DECLARE @V_Return_Rows INT
      DECLARE @V_Column INT
      DECLARE @V_Offset BIGINT

      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      ----------------------------------------------------------------------------------------------------
      SET @V_Pay_Sheet_Id_Reprint =(SELECT TOP(1) pay_sheet_id
                                    FROM   Capspay.Ps_Pay_Sheet ps
                                    WHERE  Ps.pay_sheet_reprint_id = @P_Pay_Sheet_Id
                                           AND Ps.is_deleted = 0)

      CREATE TABLE #tworking
        (
           sort_order               DECIMAL(5, 2),
           pay_sheet_id             BIGINT,
           deduction_description    VARCHAR(100),
           current_deduction_amount DECIMAL(18, 2),
           ytd_deduction_amount     DECIMAL(18, 2),
           is_ytd                   SMALLINT
        )

      CREATE TABLE #tresult
        (
           sort_order               DECIMAL(5, 2),
           pay_sheet_id             BIGINT,
           deduction_description    VARCHAR(100),
           current_deduction_amount DECIMAL(18, 2),
           ytd_deduction_amount     DECIMAL(18, 2),
           is_ytd                   SMALLINT
        )

      -- We need this here because when running report, crystal does a database verify
      -- with all NULL parameters and it takes a long time if this code isn't here
      IF @P_Pay_Sheet_Id IS NULL
        BEGIN
            SELECT sort_order,
                   pay_sheet_id,
                   deduction_description,
                   current_deduction_amount,
                   ytd_deduction_amount
            FROM   #tresult

            RETURN
        END

      -- TAXES
      INSERT INTO #tworking
                  (sort_order,
                   pay_sheet_id,
                   deduction_description,
                   current_deduction_amount,
                   ytd_deduction_amount,
                   is_ytd)
      SELECT     (CASE
                    WHEN tax_type.is_fed = 1 THEN
                      1.1
                    WHEN res_addr.state = tax_type.state THEN
                      1.2
                    ELSE
                      1.9
                  END) AS Sort_order,
                 sheet.pay_sheet_id,
                 tax_type.description,
                 Tax.tax_amount AS Current_deduction_amount,
                 Tax_ytd.tax_amount AS Ytd_deduction_amount,
                 CASE
                   WHEN isnull(Tax.tax_amount, 0) = 0 THEN
                     1
                   ELSE
                     0
                 END AS Is_ytd
      FROM       Capspay.Ps_Pay_Sheet sheet
      INNER JOIN Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = sheet.invoice_group_id
                                                AND ig.is_deleted = 0
      LEFT JOIN  Capspay.Eo_Eor_Employee_Address res_addr ON res_addr.eor_employee_address_id = sheet.eor_employee_address_res_id
      LEFT JOIN  (SELECT     Ps.pay_sheet_id,
                             tax.tax_type_id,
                             Ig.finalized_date,
                             SUM(tax.amount) AS Tax_amount
                  FROM       Capspay.Ps_Eor_Tax tax
                  INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tax.timecard_header_id
                                                               AND tch.is_deleted = 0
                  INNER JOIN Capspay.Ps_Pay_Sheet sheet ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                           AND sheet.is_deleted = 0
                  INNER JOIN Capspay.Pr_Invoice_Group sheet_ig ON sheet.invoice_group_id = sheet_ig.invoice_group_id
                                                                  AND sheet_ig.is_deleted = 0
                  INNER JOIN Capspay.Ps_Pay_Sheet ps ON Ps.eor_employee_id = sheet.eor_employee_id
                                                        -- 			AND ps.pay_date >= sheet.pay_date  -- Need to deal with the year end checks that are cut at year end for the following calender year
                                                        AND Ps.is_deleted = 0
                  INNER JOIN Capspay.Pr_Invoice_Group ig ON Ig.invoice_group_id = Ps.invoice_group_id
                                                            AND Ig.is_deleted = 0
                  WHERE      (@P_Pay_Sheet_Id = Ps.pay_sheet_id)
                             AND tax.is_deleted = 0
                             AND tax.is_employee_tax = 1
                             AND ((Ps.pay_sheet_id <> sheet.pay_sheet_id
                                   AND sheet_ig.is_finalized = 1
                                   AND Ig.finalized_date >= sheet_ig.finalized_date
                                   AND YEAR(Ig.finalized_date) = YEAR(sheet_ig.finalized_date)
                                   AND Ps.pay_date >= sheet.pay_date-- Need to deal with the year end checks that are cut at year end for the following calender year
                                  )
                                   OR (Ps.pay_sheet_id = sheet.pay_sheet_id))
                  GROUP      BY
                   Ps.pay_sheet_id,
                   tax.tax_type_id,
                   Ig.finalized_date) tax_ytd ON Tax_ytd.pay_sheet_id = sheet.pay_sheet_id
      INNER JOIN Capspay.Pr_Tax_Type tax_type ON tax_type.tax_type_id = Tax_ytd.tax_type_id
                                                 AND tax_type.is_deleted = 0
      LEFT JOIN  (SELECT          tch.pay_sheet_id,
                                  isnull(tcha.is_void_check, 0) AS Is_void_check,
                                  tax.tax_type_id,
                                  SUM(tax.amount) AS Tax_amount
                  FROM            Capspay.Tc_Timecard_Header tch
                  INNER JOIN      Capspay.Ps_Eor_Tax tax ON tch.timecard_header_id = tax.timecard_header_void_id
                                                            AND tch.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_adjustment_id = tch.timecard_header_id
                                                                                AND tcha.is_deleted = 0
                  WHERE           tax.is_deleted = 0
                                  AND (isnull(@P_Pay_Sheet_Id, '') = ''
                                        OR @P_Pay_Sheet_Id = tch.pay_sheet_id)
                                  AND tax.is_employee_tax = 1
                  GROUP           BY
                   tch.pay_sheet_id,
                   tax.tax_type_id,
                   isnull(tcha.is_void_check, 0)) tax ON Tax.pay_sheet_id = sheet.pay_sheet_id
                                                         AND Tax.tax_type_id = Tax_ytd.tax_type_id
      WHERE      (@P_Pay_Sheet_Id = sheet.pay_sheet_id)
                 AND (@P_Void_Status IS NULL
                       OR @P_Void_Status = isnull(Tax.is_void_check, 0))

      -- DEDUCTIONS
      INSERT INTO #tworking
                  (sort_order,
                   pay_sheet_id,
                   deduction_description,
                   current_deduction_amount,
                   ytd_deduction_amount,
                   is_ytd)
      SELECT     2 AS Sort_order,
                 sheet.pay_sheet_id,
                 Pr_Deduction_Type.description,
                 Ded.deduction_amount AS Current_deduction_amount,
                 Ded_ytd.deduction_amount AS Ytd_deduction_amount,
                 CASE
                   WHEN isnull(Ded.deduction_amount, 0) = 0 THEN
                     1
                   ELSE
                     0
                 END AS Is_ytd
      FROM       Capspay.Ps_Pay_Sheet sheet
      INNER JOIN Capspay.Pr_Invoice_Group sheet_ig ON sheet_ig.invoice_group_id = sheet.invoice_group_id
                                                      AND sheet_ig.is_deleted = 0
      LEFT JOIN  (SELECT     Ps.pay_sheet_id,
                             tc_ded.deduction_type_id,
                             Ig.finalized_date,
                             SUM(tc_ded.amount) AS Deduction_amount
                  FROM       Capspay.Tc_Timecard_Deduction tc_ded
                  INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tc_ded.timecard_header_id
                                                               AND tch.is_deleted = 0
                                                               AND tc_ded.is_deleted = 0
                                                               AND tc_ded.is_not_taken = 0
                  INNER JOIN Capspay.Ps_Pay_Sheet sheet ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                           AND sheet.is_deleted = 0
                  INNER JOIN Capspay.Pr_Invoice_Group sheet_ig ON sheet_ig.invoice_group_id = sheet.invoice_group_id
                                                                  AND sheet_ig.is_deleted = 0
                  INNER JOIN Capspay.Ps_Pay_Sheet ps ON Ps.eor_employee_id = sheet.eor_employee_id
                                                        -- 			AND ps.pay_date >= sheet.pay_date  -- Need to deal with the year end checks that are cut at year end for the following calender year
                                                        AND Ps.is_deleted = 0
                  INNER JOIN Capspay.Pr_Invoice_Group ig ON Ig.invoice_group_id = Ps.invoice_group_id
                                                            AND Ig.is_deleted = 0
                  WHERE      (@P_Pay_Sheet_Id = Ps.pay_sheet_id
                               OR COALESCE(@V_Pay_Sheet_Id_Reprint, 0) = Ps.pay_sheet_id)
                             AND ((Ps.pay_sheet_id <> sheet.pay_sheet_id
                                   AND sheet_ig.is_finalized = 1
                                   AND Ig.finalized_date >= sheet_ig.finalized_date
                                   AND YEAR(Ig.finalized_date) = YEAR(sheet_ig.finalized_date)
                                   AND Ps.pay_date >= sheet.pay_date-- Need to deal with the year end checks that are cut at year end for the following calender year
                                  )
                                   OR (Ps.pay_sheet_id = sheet.pay_sheet_id))
                  GROUP      BY
                   Ps.pay_sheet_id,
                   tc_ded.deduction_type_id,
                   Ig.finalized_date) ded_ytd ON Ded_ytd.pay_sheet_id = sheet.pay_sheet_id
      INNER JOIN CapsPay.Pr_Deduction_Type ON Pr_Deduction_Type.deduction_type_id = Ded_ytd.deduction_type_id
                                      AND Pr_Deduction_Type.is_deleted = 0
      LEFT JOIN  (SELECT          tch.pay_sheet_id,
                                  isnull(tcha.is_void_check, 0) AS Is_void_check,
                                  tc_ded1.deduction_type_id,
                                  SUM(tc_ded1.amount) AS Deduction_amount
                  FROM            Capspay.Tc_Timecard_Deduction tc_ded1
                  INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tc_ded1.timecard_header_id
                                                                    AND tch.is_deleted = 0
                                                                    AND tc_ded1.is_deleted = 0
                                                                    AND tc_ded1.is_not_taken = 0
                  LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_adjustment_id = tch.timecard_header_id
                                                                                AND tcha.is_deleted = 0
                  WHERE           (isnull(@P_Pay_Sheet_Id, '') = ''
                                    OR @P_Pay_Sheet_Id = tch.pay_sheet_id
                                    OR COALESCE(@V_Pay_Sheet_Id_Reprint, 0) = tch.pay_sheet_id)
                  GROUP           BY
                   tch.pay_sheet_id,
                   isnull(tcha.is_void_check, 0),
                   tc_ded1.deduction_type_id) ded ON Ded.pay_sheet_id = sheet.pay_sheet_id
                                                     AND Ded.deduction_type_id = Ded_ytd.deduction_type_id
      WHERE      (@P_Pay_Sheet_Id = sheet.pay_sheet_id
                   OR COALESCE(@V_Pay_Sheet_Id_Reprint, 0) = sheet.pay_sheet_id)
                 AND (@P_Void_Status IS NULL
                       OR @P_Void_Status = isnull(Ded.is_void_check, 0))

      -- GARNISHMENT
      INSERT INTO #tworking
                  (sort_order,
                   pay_sheet_id,
                   deduction_description,
                   current_deduction_amount,
                   ytd_deduction_amount,
                   is_ytd)
      SELECT          3 AS Sort_order,
                      sheet.pay_sheet_id,
                      garn_type.garnishment_type + isnull(concat(' - ', COALESCE( CASE WHEN eor_garn.case_identifier = '' THEN NULL ELSE eor_garn.case_identifier END, CASE WHEN
                      eor_garn.order_identifier
                      =
                      '' THEN NULL ELSE
                      eor_garn.order_identifier END, CASE WHEN eor_garn.identifier = '' THEN NULL ELSE eor_garn.identifier END )), '') AS Deduction_description,
                      Ded.garnishment_amount AS Current_deduction_amount,
                      Ded_ytd.garnishment_amount AS Ytd_deduction_amount,
                      CASE
                        WHEN isnull(Ded.garnishment_amount, 0) = 0 THEN
                          1
                        ELSE
                          0
                      END AS Is_ytd
      FROM            Capspay.Ps_Pay_Sheet sheet
      INNER JOIN      Capspay.Pr_Invoice_Group sheet_ig ON sheet_ig.invoice_group_id = sheet.invoice_group_id
                                                           AND sheet_ig.is_deleted = 0
      LEFT JOIN       (SELECT     Ps.pay_sheet_id,
                                  ded.eor_employee_garnishment_id,
                                  -- 			ps.pay_year,
                                  -- 			ps.pay_period_d,			
                                  Ig.finalized_date,
                                  SUM(ded.amount) AS Garnishment_amount
                       FROM       Capspay.Ps_Deduction ded
                       INNER JOIN Capspay.Ps_Pay_Sheet sheet ON sheet.pay_sheet_id = ded.pay_sheet_id
                                                                AND sheet.is_deleted = 0
                                                                AND ded.is_deleted = 0
                       INNER JOIN Capspay.Pr_Invoice_Group sheet_ig ON sheet_ig.invoice_group_id = sheet.invoice_group_id
                                                                       AND sheet_ig.is_deleted = 0
                       INNER JOIN Capspay.Ps_Pay_Sheet ps ON Ps.eor_employee_id = sheet.eor_employee_id
                                                             -- 			AND ps.pay_date >= sheet.pay_date  -- Need to deal with the year end checks that are cut at year end for the following calender year
                                                             AND Ps.is_deleted = 0
                       INNER JOIN Capspay.Pr_Invoice_Group ig ON Ig.invoice_group_id = Ps.invoice_group_id
                                                                 AND Ig.is_deleted = 0
                       WHERE      ded.eor_employee_garnishment_id IS NOT NULL
                                  AND (isnull(@P_Pay_Sheet_Id, '') = ''
                                        OR @P_Pay_Sheet_Id = Ps.pay_sheet_id)
                                  AND ((Ps.pay_sheet_id <> sheet.pay_sheet_id
                                        AND sheet_ig.is_finalized = 1
                                        AND Ig.finalized_date >= sheet_ig.finalized_date
                                        AND YEAR(Ig.finalized_date) = YEAR(sheet_ig.finalized_date)
                                        AND Ps.pay_date >= sheet.pay_date-- Need to deal with the year end checks that are cut at year end for the following calender year
                                       )
                                        OR (Ps.pay_sheet_id = sheet.pay_sheet_id))
                       GROUP      BY
                        Ps.pay_sheet_id,
                        ded.eor_employee_garnishment_id,
                        Ig.finalized_date) ded_ytd ON Ded_ytd.pay_sheet_id = sheet.pay_sheet_id
      INNER JOIN      Capspay.Eo_Eor_Employee_Garnishment eor_garn ON eor_garn.eor_employee_garnishment_id = Ded_ytd.eor_employee_garnishment_id
      LEFT OUTER JOIN Capspay.Pr_Garnishment_Type garn_type ON garn_type.garnishment_type_id = eor_garn.garnishment_type_id
                                                               AND garn_type.is_deleted = 0
      LEFT JOIN       (SELECT          ded.pay_sheet_id,
                                       isnull(tcha.is_void_check, 0) AS Is_void_check,
                                       ded.eor_employee_garnishment_id,
                                       SUM(ded.amount) AS Garnishment_amount
                       FROM            Capspay.Ps_Deduction ded
                       --INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = ded.pay_sheet_void_id
                       INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ded.pay_sheet_id
                                                                         AND tch.is_deleted = 0
                       LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_adjustment_id = tch.timecard_header_id
                                                                                     AND tcha.is_deleted = 0
                       WHERE           ded.is_deleted = 0
                                       AND (isnull(@P_Pay_Sheet_Id, '') = ''
                                             OR @P_Pay_Sheet_Id = ded.pay_sheet_id)
                                       AND CAST(ded.eor_employee_garnishment_id AS BIT) <> 0
                       GROUP           BY
                        ded.pay_sheet_id,
                        isnull(tcha.is_void_check, 0),
                        ded.eor_employee_garnishment_id) ded ON Ded.pay_sheet_id = sheet.pay_sheet_id
                                                                AND Ded.eor_employee_garnishment_id = Ded_ytd.eor_employee_garnishment_id
      WHERE           (@P_Pay_Sheet_Id = sheet.pay_sheet_id)
                      AND (@P_Void_Status IS NULL
                            OR @P_Void_Status = isnull(Ded.is_void_check, 0))

      -- TRUST FUND
      INSERT INTO #tworking
                  (sort_order,
                   pay_sheet_id,
                   deduction_description,
                   current_deduction_amount,
                   ytd_deduction_amount,
                   is_ytd)
      SELECT     4 AS Sort_order,
                 sheet.pay_sheet_id,
                 concat('Trust Fund', isnull (concat(' - ', CASE
                                                              WHEN COALESCE(Vendor2.vendor_name, Vendor.vendor_name) = '' THEN
                                                                NULL
                                                              ELSE
                                                                COALESCE(Vendor2.vendor_name, Vendor.vendor_name)
                                                            END), '')) AS Deduction_description,
                 Ded.trust_fund_amount AS Current_deduction_amount,
                 Ded_ytd.trust_fund_amount AS Ytd_deduction_amount,
                 CASE
                   WHEN isnull(Ded.trust_fund_amount, 0) = 0 THEN
                     1
                   ELSE
                     0
                 END AS Is_ytd
      FROM       Capspay.Ps_Pay_Sheet sheet
      INNER JOIN Capspay.Pr_Invoice_Group sheet_ig ON sheet_ig.invoice_group_id = sheet.invoice_group_id
                                                      AND sheet_ig.is_deleted = 0
      LEFT JOIN  (SELECT     Ps.pay_sheet_id,
                             ded.eor_employee_minor_trust_fund_id,
                             -- 			ps.pay_year,
                             -- 			ps.pay_period_d,			
                             Ig.finalized_date,
                             SUM(ded.amount) AS Trust_fund_amount
                  FROM       Capspay.Ps_Deduction ded
                  INNER JOIN Capspay.Ps_Pay_Sheet sheet ON sheet.pay_sheet_id = ded.pay_sheet_id
                                                           AND sheet.is_deleted = 0
                                                           AND ded.is_deleted = 0
                  INNER JOIN Capspay.Pr_Invoice_Group sheet_ig ON sheet_ig.invoice_group_id = sheet.invoice_group_id
                                                                  AND sheet_ig.is_deleted = 0
                  INNER JOIN Capspay.Ps_Pay_Sheet ps ON Ps.eor_employee_id = sheet.eor_employee_id
                                                        -- 			AND ps.pay_date >= sheet.pay_date  -- Need to deal with the year end checks that are cut at year end for the following calender year
                                                        AND Ps.is_deleted = 0
                  INNER JOIN Capspay.Pr_Invoice_Group ig ON Ig.invoice_group_id = Ps.invoice_group_id
                                                            AND Ig.is_deleted = 0
                  WHERE      ded.eor_employee_minor_trust_fund_id IS NOT NULL
                             AND (isnull(@P_Pay_Sheet_Id, '') = ''
                                   OR @P_Pay_Sheet_Id = Ps.pay_sheet_id)
                             AND ((Ps.pay_sheet_id <> sheet.pay_sheet_id
                                   AND sheet_ig.is_finalized = 1
                                   AND Ig.finalized_date >= sheet_ig.finalized_date
                                   AND YEAR(Ig.finalized_date) = YEAR(sheet_ig.finalized_date)
                                   AND Ps.pay_date >= sheet.pay_date-- Need to deal with the year end checks that are cut at year end for the following calender year
                                  )
                                   OR (Ps.pay_sheet_id = sheet.pay_sheet_id))
                  GROUP      BY
                   Ps.pay_sheet_id,
                   ded.eor_employee_minor_trust_fund_id,
                   -- 			ps.pay_year,
                   -- 			ps.pay_period_d
                   Ig.finalized_date) ded_ytd ON Ded_ytd.pay_sheet_id = sheet.pay_sheet_id
      INNER JOIN Capspay.Eo_Eor_Employee_Minor_Trust_Fund eor_mtf ON eor_mtf.eor_employee_minor_trust_fund_id = Ded_ytd.eor_employee_minor_trust_fund_id
      LEFT JOIN  Capspay.Pr_Vendor vendor ON eor_mtf.pr_vendor_id = Vendor.pr_vendor_id
      LEFT JOIN  Capspay.Pr_Vendor vendor2 ON eor_mtf.pr_vendor2_id = Vendor2.pr_vendor_id
      LEFT JOIN  (SELECT    ded.Pay_sheet_id,
                            isnull(tcha.is_void_check, 0) AS Is_void_check,
                            ded.Eor_employee_minor_trust_fund_id,
                            SUM(ded.Amount) AS Trust_fund_amount
                  FROM      Capspay.Ps_Deduction ded
			   --LEFT OUTER JOIN CapsPay.Ps_Pay_Sheet sheet ON sheet.Pay_Sheet_Id = ded.pay_sheet_void_id AND sheet.Is_Deleted=0
			   LEFT OUTER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ded.Pay_Sheet_Id AND tch.Is_Deleted=0
			   LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Adjustment_Id=tch.Timecard_Header_Id AND tcha.Is_Deleted=0
                  WHERE     ded.Is_deleted = 0
                            AND (isnull(@P_Pay_Sheet_Id, '') = ''
                                  OR @P_Pay_Sheet_Id = ded.Pay_sheet_id)
                            AND ded.Eor_employee_minor_trust_fund_id <> 0
                  GROUP     BY
                   ded.Pay_sheet_id,
                   isnull(tcha.is_void_check, 0),
                   ded.Eor_employee_minor_trust_fund_id) ded ON Ded.pay_sheet_id = sheet.pay_sheet_id
                                                                AND Ded.eor_employee_minor_trust_fund_id = Ded_ytd.eor_employee_minor_trust_fund_id
      WHERE      (@P_Pay_Sheet_Id = sheet.pay_sheet_id)
                 AND (@P_Void_Status IS NULL
                       OR @P_Void_Status = isnull(Ded.is_void_check, 0))

      INSERT INTO #tresult
                  (sort_order,
                   pay_sheet_id,
                   deduction_description,
                   current_deduction_amount,
                   ytd_deduction_amount,
                   is_ytd)
      SELECT sort_order,
             pay_sheet_id,
             deduction_description,
             SUM(COALESCE(current_deduction_amount, 0)) Current_deduction_amount,
             ytd_deduction_amount,
             is_ytd
      FROM   #tworking
      WHERE  ((isnull(@P_Deductions_Display, 'true') = 'true')
               OR (isnull(@P_Deductions_Display, 'true') = 'false'
                   AND isnull(#tworking.current_deduction_amount, 0) <> 0))
             AND (COALESCE(ytd_deduction_amount, 0) != 0
                   OR COALESCE(current_deduction_amount, 0) < 0)
             AND (@P_Is_Separate_Expense_Check IS NULL
                   OR @P_Is_Separate_Expense_Check = 0)-- Don't print any deductions if it is a seperate expense check
      GROUP  BY
        pay_sheet_id,
        deduction_description,
        ytd_deduction_amount,
        is_ytd,
        sort_order

      UPDATE #tresult
      SET    is_ytd = 1
      WHERE  (current_deduction_amount < 0
               OR ytd_deduction_amount <= 0)

      SET @V_Check_Page = (CASE
                             WHEN @P_Check_Page IS NULL
                                   OR @P_Check_Page < 1 THEN
                               1
                             ELSE
                               @P_Check_Page
                           END)
      SET @V_Return_Rows =(CASE
                             WHEN @P_Return_Rows IS NULL THEN
                               1000
                             ELSE
                               @P_Return_Rows
                           END)
      SET @V_Column = (CASE
                         WHEN @P_Column IS NULL THEN
                           1
                         ELSE
                           @P_Column
                       END)
      SET @V_Offset = CASE
                        WHEN @V_Column = 2 THEN
                          (@V_Check_Page * @V_Return_Rows + (@V_Check_Page - 1) * @V_Return_Rows)
                        ELSE
                          CASE
                            WHEN @V_Check_Page = 1 THEN
                              0
                            WHEN @V_Check_Page = 2 THEN
                              (@V_Check_Page) * @V_Return_Rows
                            WHEN @V_Check_Page >= 3 THEN
                              (@V_Check_Page + 1) * @V_Return_Rows
                          END
                      END
PRINT @V_Offset
PRINT @V_Return_Rows

      SELECT sort_order,
             pay_sheet_id AS idpay_sheet,
             deduction_description,
             current_deduction_amount,
             ytd_deduction_amount
      FROM   #tresult
      ORDER  BY
        CASE
          WHEN current_deduction_amount != 0 THEN
            1
          ELSE
            0
        END DESC,
        sort_order,
        deduction_description,
        is_ytd
      Offset  @V_Offset Rows
      FETCH Next @V_Return_Rows Rows Only
      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult
  ----------------------------------------------------------------------------------------------------
  END

GO
