DROP PROCEDURE [CapsPay].[rp_register_detail]

Go

CREATE PROCEDURE [CapsPay].[rp_register_detail] @P_Pay_Sheet_Id INT
AS
    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

  BEGIN
      -- Temp tables
      IF OBJECT_ID('tempdb..#tmpTable') IS NOT NULL
        DROP TABLE #tmptable

      IF OBJECT_ID('tempdb..#tmpTable2') IS NOT NULL
        DROP TABLE #tmptable2

      IF OBJECT_ID('tempdb..#tmpResult') IS NOT NULL
        DROP TABLE #tmpresult

      SELECT row_number()
               OVER(
                 ORDER BY pay_sheet_id) AS rownum,
             a.*
      INTO   #tmp_gross_lines
      FROM   (SELECT tcg.g_hours AS pay_units,
                     tcg.g_gross AS pay_amount,
                     tch.pay_sheet_id,
                     tcg.is_taxable,
                     tcg.g_calc_pay_rate AS calc_rate,
                     tcg.pay_type_id
              FROM   Capspay.Tc_Timecard_Header tch
              JOIN   Capspay.Tc_Timecard_Gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                      AND tcg.is_deleted = 0
              WHERE  tch.is_deleted = 0
                     AND tch.pay_sheet_id = @P_Pay_Sheet_Id
              UNION ALL
              SELECT tce.expense_quantity AS pay_units,
                     tce.expense_amount AS pay_amount,
                     tch.pay_sheet_id,
                     tce.is_taxable,
                     tce.expense_rate AS calc_rate,
                     tce.expense_definition_id
              FROM   Capspay.Tc_Timecard_Header tch
              JOIN   Capspay.Tc_Expense tce ON tch.timecard_header_id = tce.timecard_header_id
                                               AND tce.is_deleted = 0
              WHERE  tch.is_deleted = 0
                     AND tch.pay_sheet_id = @P_Pay_Sheet_Id
              UNION ALL
              SELECT tco.other_pay_quantity AS pay_units,
                     tco.other_pay_total_gross AS pay_amount,
                     tch.pay_sheet_id,
                     tco.is_taxable,
                     tco.other_pay_rate AS calc_rate,
                     tco.other_pay_definition_id
              FROM   Capspay.Tc_Timecard_Header tch
              JOIN   Capspay.Tc_Other_Pay tco ON tch.timecard_header_id = tco.timecard_header_id
                                                 AND tco.is_deleted = 0
              WHERE  tch.is_deleted = 0
                     AND tch.pay_sheet_id = @P_Pay_Sheet_Id) AS a

      CREATE CLUSTERED INDEX Ix_#tmp_gross_lines
        ON #tmp_gross_lines(rownum)

      CREATE INDEX Ix_#tmp_gross_lines_pay_sheet_id
        ON #tmp_gross_lines(pay_sheet_id)
        Include(Pay_units, Pay_amount, Is_taxable, Calc_rate, Pay_type_id)

      CREATE TABLE #tmpresult
        (
           table_id             BIGINT IDENTITY,
           pay_sheet_id         BIGINT NOT NULL,
           rownum               BIGINT,
           pay_type_order       VARCHAR(10),
           pay_type_code        VARCHAR(50),
           pay_units            DECIMAL(10, 4),
           pay_rate             DECIMAL(10, 4),
           pay_gross            DECIMAL(10, 2),
           pay_taxable_gross    DECIMAL(10, 2),
           pay_nontaxable_gross DECIMAL(10, 2),
           pay_taxable_units    DECIMAL(10, 2),
           pay_nontaxable_units DECIMAL(10, 2),
           ded_type_code        VARCHAR(50),
           ded_units            DECIMAL(10, 4),
           ded_rate             DECIMAL(10, 4),
           ded_gross            DECIMAL(10, 2),
           PRIMARY KEY(table_id)
        )

      CREATE TABLE #tmptable
        (
           table_id             BIGINT IDENTITY,
           pay_sheet_id         BIGINT,
           tx_type              VARCHAR(10),
           rownum               BIGINT NULL,
           pay_type_code        VARCHAR(50),
           pay_units            DECIMAL(10, 4),
           pay_rate             DECIMAL(10, 4),
           sort_order           SMALLINT,
           pay_gross            DECIMAL(10, 2),
           pay_taxable_gross    DECIMAL(10, 2),
           pay_nontaxable_gross DECIMAL(10, 2),
           pay_taxable_units    DECIMAL(10, 2),
           pay_nontaxable_units DECIMAL(10, 2),
           PRIMARY KEY(table_id)
        )

      INSERT INTO #tmptable
                  (pay_sheet_id,
                   tx_type,
                   pay_type_code,
                   pay_units,
                   pay_rate,
                   sort_order,
                   pay_gross,
                   pay_taxable_gross,
                   pay_nontaxable_gross,
                   pay_taxable_units,
                   pay_nontaxable_units)
      SELECT     sheet.pay_sheet_id,
                 'PAY' AS tx_type,
                 pt.description AS payment_type,
                 SUM(tcg.pay_units) AS pay_units,
                 tcg.calc_rate AS pay_rate,
                 pt.sort_order,
                 SUM(tcg.pay_amount) AS pay_gross,
                 SUM(CASE
                       WHEN isnull(tcg.is_taxable, 1) = 1 THEN
                         tcg.pay_amount
                       ELSE
                         0
                     END) AS pay_taxable_gross,
                 SUM(CASE
                       WHEN isnull(tcg.is_taxable, 1) = 0 THEN
                         tcg.pay_amount
                       ELSE
                         0
                     END) AS pay_nontaxable_gross,
                 SUM(CASE
                       WHEN isnull(tcg.is_taxable, 1) = 1 THEN
                         tcg.pay_units
                       ELSE
                         0
                     END) AS pay_taxable_units,
                 SUM(CASE
                       WHEN isnull(tcg.is_taxable, 1) = 0 THEN
                         tcg.pay_units
                       ELSE
                         0
                     END) AS pay_nontaxable_units
      FROM       Capspay.Ps_Pay_Sheet sheet
      INNER JOIN #tmp_gross_lines tcg ON sheet.pay_sheet_id = tcg.pay_sheet_id
      LEFT JOIN  Capspay.Pr_Pay_Type pt ON tcg.pay_type_id = pt.pay_type_id
      WHERE      sheet.pay_sheet_id = @P_Pay_Sheet_Id
                 AND sheet.is_deleted = 0
      GROUP      BY
        sheet.pay_sheet_id,
        pt.description,
        tcg.calc_rate,
        pt.description,
        tcg.calc_rate,
        pt.sort_order
      UNION ALL
      --  Deductions - Tax
      SELECT     sheet.pay_sheet_id,
                 'DED' AS tx_type,
                 tax_type.description AS payment_type,
                 0 AS pay_units,
                 0 AS pay_rate,
                 tax_type.sort_order,
                 SUM(isnull(emp_tax.amount, 0)) AS pay_gross,
                 0 AS taxable_gross,
                 0 AS nontaxable_gross,
                 0 AS taxable_units,
                 0 AS nontaxable_units
      FROM       Capspay.Ps_Pay_Sheet sheet
      INNER JOIN Capspay.Tc_Timecard_Header tch ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Ps_Eor_Tax emp_tax ON tch.timecard_header_id = emp_tax.timecard_header_id
                                               AND emp_tax.is_employee_tax = 1
                                               AND emp_tax.is_deleted = 0
      INNER JOIN Capspay.Pr_Tax_Type tax_type ON emp_tax.tax_type_id = tax_type.tax_type_id
                                                 AND tax_type.is_deleted = 0
      WHERE      sheet.pay_sheet_id = @P_Pay_Sheet_Id
                 AND sheet.is_deleted = 0
      GROUP      BY
        sheet.pay_sheet_id,
        tax_type.description,
        tax_type.sort_order
      UNION ALL
      --  Deductions - regular
      SELECT     sheet.pay_sheet_id,
                 'DED' AS tx_type,
                 ded_type.description AS payment_type,
                 0 AS pay_units,
                 0 AS pay_rate,
                 10000 AS sort_order,
                 SUM(isnull(ded.amount, 0)) AS pay_gross,
                 0 AS taxable_gross,
                 0 AS nontaxable_gross,
                 0 AS taxable_units,
                 0 AS nontaxable_units
      FROM       Capspay.Ps_Pay_Sheet sheet
      INNER JOIN Capspay.Tc_Timecard_Header tc ON sheet.pay_sheet_id = tc.pay_sheet_id
                                                  AND tc.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Deduction ded ON tc.timecard_header_id = ded.timecard_header_id
                                                      AND ded.is_deleted = 0
                                                      AND ded.is_not_taken = 0
      INNER JOIN Capspay.Pr_Deduction_Type ded_type ON ded.deduction_type_id = ded_type.deduction_type_id
                                                       AND ded_type.is_deleted = 0
      WHERE      sheet.pay_sheet_id = @P_Pay_Sheet_Id
                 AND sheet.is_deleted = 0
      GROUP      BY
        sheet.pay_sheet_id,
        ded_type.description
      UNION ALL
      --  Deductions - garnishments
      SELECT          sheet.pay_sheet_id,
                      'DED' AS tx_type,
                      garn_type.garnishment_type AS payment_type,
                      0 AS pay_units,
                      0 AS pay_rate,
                      100000 AS sort_order,
                      SUM(isnull(garn.amount, 0)) AS pay_gross,
                      0 AS taxable_gross,
                      0 AS nontaxable_gross,
                      0 AS taxable_units,
                      0 AS nontaxable_units
      FROM            Capspay.Ps_Pay_Sheet sheet
      INNER JOIN      Capspay.Ps_Deduction garn ON sheet.pay_sheet_id = garn.pay_sheet_id
                                                   AND garn.is_deleted = 0
      INNER JOIN      Capspay.Eo_Eor_Employee_Garnishment eo_garn ON garn.eor_employee_garnishment_id = eo_garn.eor_employee_garnishment_id
                                                                     AND eo_garn.is_deleted = 0
      LEFT OUTER JOIN Capspay.Pr_Garnishment_Type garn_type ON garn_type.garnishment_type_id = eo_garn.garnishment_type_id
                                                               AND garn_type.is_deleted = 0
      WHERE           sheet.pay_sheet_id = @P_Pay_Sheet_Id
                      AND sheet.is_deleted = 0
      GROUP           BY
        sheet.pay_sheet_id,
        garn_type.garnishment_type
      UNION ALL
      --  Deductions - trust fund
      SELECT     sheet.pay_sheet_id,
                 'DED' AS tx_type,
                 COALESCE(vendor.vendor_name, 'Trust Fund') AS payment_type,
                 0 AS pay_units,
                 0 AS pay_rate,
                 100000 AS sort_order,
                 --    eor_garn.sort_order,
                 SUM(isnull(trust.amount, 0)) AS pay_gross,
                 0 AS taxable_gross,
                 0 AS nontaxable_gross,
                 0 AS taxable_units,
                 0 AS nontaxable_units
      FROM       Capspay.Ps_Pay_Sheet sheet
      INNER JOIN Capspay.Ps_Deduction trust ON sheet.pay_sheet_id = trust.pay_sheet_id
                                               AND trust.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Minor_Trust_Fund eo_trust ON trust.eor_employee_minor_trust_fund_id = eo_trust.eor_employee_minor_trust_fund_id
                                                                      AND eo_trust.is_deleted = 0
      LEFT JOIN  Capspay.Pr_Vendor vendor ON eo_trust.pr_vendor_id = vendor.pr_vendor_id
                                             AND vendor.is_deleted = 0
      WHERE      sheet.pay_sheet_id = @P_Pay_Sheet_Id
                 AND sheet.is_deleted = 0
      GROUP      BY
        sheet.pay_sheet_id,
        COALESCE(vendor.vendor_name, 'Trust Fund')
      ORDER      BY
        pay_sheet_id,
        tx_type,
        sort_order,
        payment_type

      --  now we can create a sequence number within the pay sheet
      UPDATE #tmptable
      SET    rownum = t2.rownumber
      FROM   #tmptable t1
             INNER JOIN (SELECT row_number()
                                  OVER(
                                    Partition BY pay_sheet_id, tx_type
                                    ORDER BY table_id) rowNumber,
                                pay_sheet_id,
                                tx_type,
                                table_id
                         FROM   #tmptable) t2 ON t1.pay_sheet_id = t2.pay_sheet_id
                                                 AND t1.tx_type = t2.tx_type
                                                 AND t1.table_id = t2.table_id

      --  create cross-tab result set (Pay and Ded items side-by-side)
      INSERT #tmpresult
             (pay_sheet_id,
              rownum,
              pay_type_code,
              pay_units,
              pay_rate,
              pay_gross,
              pay_taxable_gross,
              pay_nontaxable_gross,
              pay_taxable_units,
              pay_nontaxable_units,
              ded_type_code,
              ded_units,
              ded_rate,
              ded_gross)
      SELECT    t1.pay_sheet_id,
                COALESCE(t1.rownum, t2.rownum) AS sequence,
                NULL AS pay_type_code,
                NULL AS pay_units,
                NULL AS pay_rate,
                NULL AS pay_gross,
                NULL AS pay_taxable_gross,
                NULL AS pay_nontaxable_gross,
                NULL AS pay_taxable_units,
                NULL AS pay_nontaxable_units,
                NULL AS ded_type_code,
                NULL AS ded_units,
                NULL AS ded_rate,
                NULL AS ded_gross
      FROM      #tmptable t1
      LEFT JOIN #tmptable t2 ON t1.pay_sheet_id = t2.pay_sheet_id
                                AND t1.rownum = t2.rownum
      GROUP     BY
        t1.pay_sheet_id,
        COALESCE(t1.rownum, t2.rownum)

      UPDATE #tmpresult
      SET    pay_type_code = t1.pay_type_code,
             pay_units = t1.pay_units,
             pay_rate = t1.pay_rate,
             pay_gross = t1.pay_gross,
             pay_taxable_gross = t1.pay_taxable_gross,
             pay_nontaxable_gross = t1.pay_nontaxable_gross,
             pay_taxable_units = t1.pay_taxable_units,
             pay_nontaxable_units = t1.pay_nontaxable_units
      FROM   #tmpresult tr,
             #tmptable t1
      WHERE  tr.pay_sheet_id = t1.pay_sheet_id
             AND tr.rownum = t1.rownum
             AND t1.tx_type = 'PAY'

      UPDATE #tmpresult
      SET    ded_type_code = t1.pay_type_code,
             ded_units = t1.pay_units,
             ded_rate = t1.pay_rate,
             ded_gross = t1.pay_gross
      FROM   #tmpresult tr,
             #tmptable t1
      WHERE  tr.pay_sheet_id = t1.pay_sheet_id
             AND tr.rownum = t1.rownum
             AND t1.tx_type = 'DED';

      --
      --  final resultset
      --
      SELECT pay_sheet_id AS idPay_sheet,
             pay_type_code AS tax_type,
             pay_units AS pay_units,
             pay_rate AS pay_rate,
             pay_gross AS pay_gross,
             pay_taxable_gross AS taxable_gross,
             pay_nontaxable_gross AS nontaxable_gross,
             pay_taxable_units AS taxable_units,
             pay_nontaxable_units AS nontaxable_units
      FROM   #tmpresult
      ORDER  BY
        pay_sheet_id,
        rownum

      ----------------------------------------------------------------------------------------------------
      -- Drop Temp tables
      IF OBJECT_ID('tempdb..#tmpTable') IS NOT NULL
        DROP TABLE #tmptable

      IF OBJECT_ID('tempdb..#tmpTable2') IS NOT NULL
        DROP TABLE #tmptable2

      IF OBJECT_ID('tempdb..#tmpResult') IS NOT NULL
        DROP TABLE #tmpresult
  ----------------------------------------------------------------------------------------------------
  END

Go 
