SET Quoted_identifier ON

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[rp_invoice_summary_detail] @P_Invoice_Id BIGINT
AS
    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

  BEGIN
      IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
        DROP TABLE #tmp_gross_lines

      SELECT *
      INTO   #tmp_gross_lines
      FROM   Capspay.Vw_Gross_Lines
      WHERE  invoice_id = @P_Invoice_Id

      --  Payment Types
      SELECT *
      FROM   (SELECT     inv.invoice_id AS idInvoice,
                         1 AS category_order,
                         CAST('Payment Types' AS CHAR(50)) AS category,
                         isnull(CONVERT(VARCHAR, payType.pay_type), '') AS item_code,
                         REPLACE(isnull(CONVERT(VARCHAR, payType.description), ''), '&amp;', '&') AS item_description,
                         CAST(payType.sort_order AS VARCHAR(50))AS sort_order,
                         COUNT(DISTINCT ps.ssn) AS emp_count,
                         SUM(isnull(tcg.pay_units, 0)) AS units,
                         SUM(isnull(tcg.pay_amount, 0)) AS amount
              FROM       Capspay.Pr_Invoice inv
              INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                                AND 0 = pb.is_deleted
              INNER JOIN Capspay.Tc_Timecard_Header tch ON pb.batch_id = tch.batch_id
                                                           AND 0 = tch.is_deleted
              INNER JOIN Capspay.#tmp_Gross_Lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                         AND 0 = tcg.is_deleted
              INNER JOIN Capspay.Ps_Pay_Sheet ps ON tcg.pay_sheet_id = ps.pay_sheet_id
                                                    AND ps.is_deleted = 0
              LEFT JOIN  Capspay.Pr_Pay_Type payType ON tcg.pay_type_id = payType.pay_type_id
              WHERE      inv.invoice_id = @P_Invoice_Id
                         AND inv.is_deleted = 0
              GROUP      BY
                inv.invoice_id,
                isnull(CONVERT(VARCHAR, payType.pay_type), ''),
                REPLACE(isnull(CONVERT(VARCHAR, payType.description), ''), '&amp;', '&'),
                CAST(payType.sort_order AS VARCHAR(50))
              UNION ALL
              -- -------------------------------------
              --  Wages subject to commission
              -- -------------------------------------
              SELECT     inv.invoice_id AS idInvoice,
                         2 AS category_order,
                         CAST('Wages Subject to Commission' AS CHAR(50)) AS category,
                         NULL AS item_code,
                         CAST('Total Gross Wages' AS CHAR(20)) AS item_description,
                         '0' AS sort_order,
                         COUNT(DISTINCT ps.ssn) AS emp_count,
                         SUM(isnull(tcg.pay_units, 0)) AS units,
                         SUM(isnull(tcg.pay_amount, 0)) AS amount
              FROM       Capspay.Pr_Invoice inv
              INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                                AND 0 = pb.is_deleted
              INNER JOIN Capspay.Tc_Timecard_Header tch ON pb.batch_id = tch.batch_id
                                                           AND 0 = tch.is_deleted
              INNER JOIN Capspay.#tmp_Gross_Lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                         AND 0 = tcg.is_deleted
              INNER JOIN Capspay.Ps_Pay_Sheet ps ON tcg.pay_sheet_id = ps.pay_sheet_id
                                                    AND ps.is_deleted = 0
              WHERE      inv.invoice_id = @P_Invoice_Id
                         AND inv.is_deleted = 0
              GROUP      BY
                inv.invoice_id
              UNION ALL
              SELECT     inv.invoice_id AS idInvoice,
                         2 AS category_order,
                         CAST('Wages Subject to Commission' AS CHAR(50)) AS category,
                         NULL AS item_code,
                         CAST((CASE
                                 WHEN isnull(payType.is_commissionable, 1) = 1 THEN
                                   'Commissionable Wages'
                                 ELSE
                                   'Non-Commissionable Wages'
                               END) AS CHAR(20)) AS item_description,
                         CASE
                           WHEN isnull(payType.is_commissionable, 1) = 1 THEN
                             '1'
                           ELSE
                             '2'
                         END AS sort_order,
                         COUNT(DISTINCT ps.ssn) AS emp_count,
                         SUM(isnull(tcg.pay_units, 0)) AS units,
                         SUM(isnull(tcg.pay_amount, 0)) AS amount
              FROM       Capspay.Pr_Invoice inv
              INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                                AND 0 = pb.is_deleted
              INNER JOIN Capspay.Tc_Timecard_Header tch ON pb.batch_id = tch.batch_id
                                                           AND 0 = tch.is_deleted
              INNER JOIN Capspay.#tmp_Gross_Lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                         AND 0 = tcg.is_deleted
              INNER JOIN Capspay.Ps_Pay_Sheet ps ON tcg.pay_sheet_id = ps.pay_sheet_id
                                                    AND ps.is_deleted = 0
              LEFT JOIN  Capspay.Pr_Pay_Type payType ON tcg.pay_type_id = payType.pay_type_id
              WHERE      inv.invoice_id = @P_Invoice_Id
                         AND inv.is_deleted = 0
              GROUP      BY
                inv.invoice_id,
                CAST((CASE
                        WHEN isnull(payType.is_commissionable, 1) = 1 THEN
                          'Commissionable Wages'
                        ELSE
                          'Non-Commissionable Wages'
                      END) AS CHAR(20)),
                CASE
                  WHEN isnull(payType.is_commissionable, 1) = 1 THEN
                    '1'
                  ELSE
                    '2'
                END
              UNION ALL
              -- -------------------------------------
              --  Performance Types
              -- -------------------------------------
              SELECT     inv.invoice_id AS idInvoice,
                         3 AS category_order,
                         CAST('Performance Types' AS CHAR(50)) AS category,
                         tcg.occ_code AS item_code,
                         REPLACE(tcg.occ_desc, '&amp;', '&') AS item_description,
                         --null as sort_order,
                         tcg.occ_code AS sort_order,
                         COUNT(DISTINCT ps.ssn) AS emp_count,
                         SUM(isnull(tcg.pay_units, 0)) AS units,
                         SUM(isnull(tcg.pay_amount, 0)) AS amount
              FROM       Capspay.Pr_Invoice inv
              INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                                AND 0 = pb.is_deleted
              INNER JOIN Capspay.Tc_Timecard_Header tch ON pb.batch_id = tch.batch_id
                                                           AND 0 = tch.is_deleted
              INNER JOIN Capspay.#tmp_Gross_Lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                         AND 0 = tcg.is_deleted
              INNER JOIN Capspay.Ps_Pay_Sheet ps ON tcg.pay_sheet_id = ps.pay_sheet_id
                                                    AND ps.is_deleted = 0
              LEFT JOIN  Capspay.Pr_Pay_Type payType ON tcg.pay_type_id = payType.pay_type_id
              WHERE      inv.invoice_id = @P_Invoice_Id
                         AND inv.is_deleted = 0
              GROUP      BY
                inv.invoice_id,
                tcg.occ_code,
                tcg.occ_desc
              UNION ALL
              -- -------------------------------------
              --  Cost Code
              -- -------------------------------------
              SELECT     inv.invoice_id AS idInvoice,
                         4 AS category_order,
                         CASE WHEN isnull((MAX(tkset.tk1_name)), '') != '' THEN MAX(tkset.tk1_name) ELSE 'Cost Codes' END + CASE WHEN isnull((MAX(tkset.tk2_name)), '') != '' THEN
                         ' | '+MAX(tkset.tk2_name)
                         ELSE ''
                         END + CASE
                         WHEN isnull(CONVERT(VARCHAR, MAX(tkset.tk3_name)), '') != '' THEN ' | '+MAX(tkset.tk3_name) ELSE '' END + CASE WHEN isnull((MAX(tkset.tk4_name)), '') != '' THEN
                         ' | '+MAX(tkset.tk4_name)
                         ELSE '' END +
                         CASE WHEN isnull((MAX(tkset.tk5_name)), '') != '' THEN ' | '+MAX(tkset.tk5_name) ELSE '' END + CASE WHEN isnull((MAX(tkset.tk6_name)), '') != '' THEN ' | '+MAX(tkset.tk6_name)
                         ELSE
                         '' END
                         +
                         CASE WHEN
                         isnull((MAX(tkset.tk7_name)), '') != '' THEN ' | '+MAX(tkset.tk7_name) ELSE '' END + CASE WHEN isnull((MAX(tkset.tk8_name)), '') != '' THEN ' | '+MAX(tkset.tk8_name) ELSE ''
                         END
                         +
                         CASE
                         WHEN
                         isnull((
                         MAX(tkset.tk9_name)), '') != '' THEN ' | '+MAX(tkset.tk9_name) ELSE '' END + CASE WHEN isnull((MAX(tkset.tk10_name)), '') != '' THEN ' | '+MAX(tkset.tk10_name) ELSE '' END AS
                         category,
                         CASE WHEN tcg.tk1_val = '' THEN '' ELSE tcg.tk1_val END + CASE WHEN isnull(CONVERT(VARCHAR, tcg.tk2_val), '') > '' THEN ' | '+tcg.tk2_val ELSE '' END + CASE WHEN isnull(
                         CONVERT
                         (
                         VARCHAR,
                         tcg.tk3_val), '') > '' THEN ' | '+tcg.tk3_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcg.tk4_val), '') > '' THEN ' | '+tcg.tk4_val ELSE '' END + CASE WHEN isnull (
                         CONVERT(
                         VARCHAR
                         ,
                         tcg.tk5_val), '')
                         > '' THEN ' |'+tcg.tk5_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcg.tk6_val), '') > '' THEN ' | '+tcg.tk6_val ELSE '' END + CASE WHEN isnull( CONVERT(VARCHAR,
                         tcg.tk7_val), '' )
                         > '' THEN
                         ' | '+ tcg.tk7_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcg.tk8_val), '') > '' THEN ' | '+tcg.tk8_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcg.tk9_val),
                         ''
                         ) >
                         ''
                         THEN
                         ' | '+
                         tcg.tk9_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcg.tk10_val), '') > '' THEN ' | '+tcg.tk10_val ELSE '' END AS item_code,
                         cc.cost_code_desc AS item_description,
                         tcg.tk1_val AS sort_order,
                         COUNT(DISTINCT ps.ssn) AS emp_count,
                         SUM(isnull(tcg.pay_units, 0)) AS units,
                         SUM(isnull(tcg.pay_amount, 0)) AS amount
              FROM       Capspay.Pr_Invoice inv
              INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                                AND 0 = pb.is_deleted
              INNER JOIN Capspay.Pr_Invoice_Group ig ON inv.invoice_group_id = ig.invoice_group_id
                                                        AND 0 = ig.is_deleted
              INNER JOIN Capspay.Tc_Timecard_Header tch ON pb.batch_id = tch.batch_id
                                                           AND 0 = tch.is_deleted
              INNER JOIN #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                 AND 0 = tcg.is_deleted
              INNER JOIN Capspay.Ps_Pay_Sheet ps ON tcg.pay_sheet_id = ps.pay_sheet_id
                                                    AND ps.is_deleted = 0
              INNER JOIN Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                                 AND 0 = cl.is_deleted
              LEFT JOIN  Capspay.Su_Tracking_Key_Set tkset ON cl.tracking_key_set_id = tkset.tracking_key_set_id
                                                              AND tkset.is_deleted = 0
              LEFT JOIN  (SELECT     cl.client_id,
                                     cgd.description AS cost_code_desc,
                                     CASE WHEN cc.tk1_val = '' THEN '000' ELSE cc.tk1_val END + CASE WHEN isnull(CONVERT(VARCHAR, cc.tk2_val), '') > '' THEN ' | '+cc.tk2_val ELSE '' END + CASE WHEN
                                     isnull(CONVERT(
                                                                                                              VARCHAR,
                                                                                                                         cc.tk3_val),
                                     '' ) > '' THEN ' | '+cc.tk3_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, cc.tk4_val), '') > '' THEN ' | '+cc.tk4_val ELSE '' END + CASE WHEN isnull(CONVERT(
                                     VARCHAR,
                                                                                                              cc.tk5_val), ''
                                                                                                                         ) > '' THEN
                                     ' |'+cc.tk5_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, cc.tk6_val), '') > '' THEN ' | '+cc.tk6_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR,
                                     cc.tk7_val), '') > ''
                                                                                                              THEN ' | '
                                                                                                                         +cc.tk7_val
                                     ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, cc.tk8_val), '') > '' THEN ' | '+cc.tk8_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, cc.tk9_val), '') > ''
                                     THEN
                                                                                                              ' | '+cc.tk9_val ELSE
                                                                                                                         '' END +
                                     CASE WHEN isnull(CONVERT(VARCHAR, cc.tk10_val), '') > '' THEN ' | '+cc.tk10_val ELSE '' END AS cost_code
                          FROM       Capspay.Pr_Invoice inv
                          INNER JOIN Capspay.Pr_Invoice_Group ig ON inv.invoice_group_id = ig.invoice_group_id
                                                                    AND 0 = ig.is_deleted
                                                                    AND 0 = inv.is_deleted
                          INNER JOIN Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                                             AND 0 = cl.is_deleted
                          INNER JOIN Capspay.Cc_Cost_Group cg ON cl.eor_id = cg.eor_id
                                                                 AND cl.cost_group_id = cg.cost_group_id
                                                                 AND cg.is_deleted = 0
                          INNER JOIN Capspay.Cc_Cost_Group_Detail cgd ON cg.cost_group_id = cgd.cost_group_id
                                                                         AND cgd.is_deleted = 0
                          INNER JOIN Capspay.Cc_Cost_Code cc ON cgd.cost_code_id = cc.cost_code_id
                                                                AND cl.eor_id = cc.eor_id
                                                                AND cc.is_deleted = 0
                          INNER JOIN Capspay.Cc_Cat_Type ct ON cgd.cat_type_id = ct.cat_type_id
                                                               AND cl.eor_id = ct.eor_id
                                                               AND ct.is_deleted = 0
                          WHERE      inv.invoice_id = @P_Invoice_Id
                          GROUP      BY
                           cl.client_id,
                           CASE WHEN cc.tk1_val = '' THEN '000' ELSE cc.tk1_val END + CASE WHEN isnull(CONVERT(VARCHAR, cc.tk2_val), '') > '' THEN ' | '+cc.tk2_val ELSE '' END + CASE WHEN isnull(
                         CONVERT
                         ( VARCHAR,
                         cc.tk3_val),
                           '' ) > '' THEN ' | '+cc.tk3_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, cc.tk4_val), '') > '' THEN ' | '+cc.tk4_val ELSE '' END + CASE WHEN isnull(CONVERT ( VARCHAR,
                         cc.tk5_val),
                                                                                                  '') > ''
                         THEN
                           ' |'+cc.tk5_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, cc.tk6_val), '') > '' THEN ' | '+cc.tk6_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, cc.tk7_val), '')
                         >
                         '' THEN
                         ' | '+cc.tk7_val
                           ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, cc.tk8_val), '') > '' THEN ' | '+cc.tk8_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, cc.tk9_val), '') > '' THEN
                         ' | '+cc.tk9_val
                                                                                                  ELSE '' END +
                           CASE WHEN isnull(CONVERT(VARCHAR, cc.tk10_val), '') > '' THEN ' | '+cc.tk10_val ELSE '' END,
                           cgd.description) cc ON cl.client_id = cc.client_id
                                                  AND CASE WHEN tcg.tk1_val = '' THEN '' ELSE tcg.tk1_val END + CASE WHEN isnull(CONVERT(VARCHAR, tcg.tk2_val), '') > '' THEN ' | '+tcg.tk2_val ELSE ''
                                                      END
                                                      + CASE
                                                      WHEN isnull(CONVERT(VARCHAR, tcg.tk3_val),
                                                      '') > '' THEN ' | '+tcg.tk3_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcg.tk4_val), '') > '' THEN ' | '+tcg.tk4_val ELSE '' END + CASE
                                                      WHEN
                                                      isnull(
                                                      CONVERT ( VARCHAR, tcg.tk5_val), '') >
                                                      ''
                                                      THEN ' |'+tcg.tk5_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcg.tk6_val), '') > '' THEN ' | '+tcg.tk6_val ELSE '' END + CASE WHEN isnull
                                                      (
                                                      CONVERT(
                                                      VARCHAR, tcg.tk7_val), '') > '' THEN
                                                      ' | '
                                                      + tcg.tk7_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcg.tk8_val), '') > '' THEN ' | '+ tcg.tk8_val ELSE '' END + CASE WHEN isnull(
                                                      CONVERT(
                                                      VARCHAR,
                                                      tcg.tk9_val), '') > '' THEN
                                                      ' | '+tcg.tk9_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcg.tk10_val), '') > '' THEN ' | '+tcg.tk10_val ELSE '' END = cc.cost_code
              WHERE      inv.invoice_id = @P_Invoice_Id
                         AND inv.is_deleted = 0
              GROUP      BY
                inv.invoice_id,
                CASE WHEN tcg.tk1_val = '' THEN '' ELSE tcg.tk1_val END + CASE WHEN isnull(CONVERT(VARCHAR, tcg.tk2_val), '') > '' THEN ' | '+tcg.tk2_val ELSE '' END + CASE WHEN isnull ( CONVERT(
              VARCHAR,
                tcg.tk3_val), '') > '' THEN ' | '+tcg.tk3_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcg.tk4_val), '') > '' THEN ' | '+tcg.tk4_val ELSE '' END + CASE WHEN isnull( CONVERT(
              VARCHAR,
                tcg.tk5_val), '') >
                '' THEN ' |'+tcg.tk5_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcg.tk6_val), '') > '' THEN ' | '+tcg.tk6_val ELSE '' END + CASE WHEN isnull( CONVERT(VARCHAR, tcg.tk7_val), ''
              )
              >
              '' THEN
                ' | '+tcg.tk7_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcg.tk8_val), '') > '' THEN ' | '+tcg.tk8_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcg.tk9_val), '') > ''
              THEN
                ' | '+tcg.tk9_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcg.tk10_val), '') > '' THEN ' | '+tcg.tk10_val ELSE '' END,
                cc.cost_code_desc,
                cc.cost_code_desc,
                tcg.tk1_val) AS outerselect
      ORDER  BY
        idInvoice,
        category_order,
        CASE
          WHEN (CAST('Payment Types' AS CHAR(50)) = 'Payment Types'
                AND isnull(CONVERT(VARCHAR, REPLACE('[a-z, A-Z,-]', ',', item_code)), '') = '') THEN
            2
          ELSE
            1
        END,
        CASE
          WHEN CAST('Payment Types' AS CHAR(50)) = 'Payment Types' THEN
            CAST(REPLACE('[a-z, A-Z,-]', ',', item_code)AS CHAR(50))
          ELSE
            ''
        END,
        CASE
          WHEN CAST('Payment Types' AS CHAR(50)) = 'Payment Types' THEN
            item_code
          ELSE
            ''
        END,
        sort_order,
        item_description
  END

Go 
