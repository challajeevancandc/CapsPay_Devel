SET Ansi_nulls ON

Go

SET Quoted_identifier OFF

Go

CREATE PROCEDURE [CapsPay].[rp_payroll_register_aeg_gross] @P_Invoice_Group BIGINT,
                                                           @P_Ps_Payment    BIGINT,
                                                           @P_Employee      BIGINT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @V_Timecard_Header_Id AS Capspay.UTP_TBL_ID
      DECLARE @V_Gross_Lines AS Capspay.UTP_TBL_GROSS_LINES

      -- --------------------------------------------------------------------------------
      -- Target DB:   CAPS_PAYROLL
      --
      -- Description: Returns Payroll Register (AEG) Subreport Data for Gross
      --
      -- Params:     
      --
      -- Test:        CALL rp_payroll_register_aeg_gross (NULL, NULL, NULL)
      --
      -- History:     2/8/2012 - Jack Gaw
      --                  Created SP
      --				4/22/13 - Jack Gaw - Misc changes
      --
      -- --------------------------------------------------------------------------------
      ----------------------------------------------------------------------------------------------------
      -- Temp tables   
      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#tGross') IS NOT NULL
        DROP TABLE #tgross

      ----------------------------------------------------------------------------------------------------
      CREATE TABLE #tresult
        (
           payment_type     VARCHAR(50),
           hours            DECIMAL(18, 2),
           rate             DECIMAL(18, 2),
           wages            DECIMAL(18, 2),
           taxable_hours    DECIMAL(18, 2),
           nontaxable_hours DECIMAL(18, 2),
           taxable_wages    DECIMAL(18, 2),
           nontaxable_wages DECIMAL(18, 2),
           sort_order       SMALLINT
        )

      CREATE TABLE #tgross
        (
           idbatch          BIGINT,
           idinvoice        BIGINT,
           idinvoice_group  BIGINT,
           idpay_sheet      BIGINT,
           idps_payment     BIGINT,
           ideor_employee   BIGINT,
           payment_type     VARCHAR(50),
           hours            DECIMAL(18, 2),
           rate             DECIMAL(18, 2),
           wages            DECIMAL(18, 2),
           taxable_hours    DECIMAL(18, 2),
           nontaxable_hours DECIMAL(18, 2),
           taxable_wages    DECIMAL(18, 2),
           nontaxable_wages DECIMAL(18, 2),
           sort_order       SMALLINT
        )

      SELECT     tch.timecard_header_id,
                 batch.batch_id,
                 inv.invoice_id,
                 inv_grp.invoice_group_id,
                 ps.pay_sheet_id,
                 pay.ps_payment_id,
                 emp.eor_employee_id
      INTO       #tmpkeys
      FROM       Capspay.Tc_Timecard_Header tch
      INNER JOIN Capspay.Pa_Batch batch ON batch.batch_id = tch.batch_id
                                           AND batch.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_id = batch.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv_grp.invoice_group_id = inv.invoice_group_id
                                                     AND inv_grp.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                            AND ps.invoice_group_id = inv_grp.invoice_group_id
                                            AND ps.is_deleted = 0
      INNER JOIN Capspay.Ps_Payment pay ON pay.pay_sheet_id = ps.pay_sheet_id
                                           AND pay.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = ps.eor_employee_id
      WHERE      @P_Invoice_Group = inv_grp.invoice_group_id
                 AND (@P_Ps_Payment = pay.ps_payment_id
                       OR @P_Ps_Payment = 0
                       OR @P_Ps_Payment IS NULL)
                 AND (@P_Employee = emp.eor_employee_id
                       OR @P_Employee = 0
                       OR @P_Employee IS NULL)

      INSERT INTO @V_Timecard_Header_Id
      SELECT DISTINCT
             timecard_header_id
      FROM   #tmpkeys
      WHERE  timecard_header_id > 0

      INSERT INTO @V_Gross_Lines
      EXEC Capspay.[rp_gross_lines]
        @V_Timecard_Header_Id;

      INSERT INTO #tgross
                  (idbatch,
                   idinvoice,
                   idinvoice_group,
                   idpay_sheet,
                   idps_payment,
                   ideor_employee,
                   payment_type,
                   hours,
                   rate,
                   wages,
                   taxable_hours,
                   nontaxable_hours,
                   taxable_wages,
                   nontaxable_wages,
                   sort_order)
      SELECT     batch.batch_id,
                 inv.invoice_id,
                 inv_grp.invoice_group_id,
                 Pay_Sheet.pay_sheet_id,
                 Payment.ps_payment_id,
                 gross.eor_employee_id,
                 Pay_Type.description AS payment_type,
                 gross.pay_units AS hours,
                 (CASE
                    WHEN isnull(CONVERT(VARCHAR, @P_Employee), '') = '' THEN
                      0
                    ELSE
                      gross.pay_rate
                  END) AS rate,
                 gross.pay_amount AS wages,
                 (CASE
                    WHEN gross.is_taxable = 1 THEN
                      gross.pay_units
                    ELSE
                      0
                  END) AS taxable_hours,
                 (CASE
                    WHEN gross.is_taxable = 1 THEN
                      0
                    ELSE
                      gross.pay_units
                  END) AS nontaxable_hours,
                 (CASE
                    WHEN gross.is_taxable = 1 THEN
                      gross.pay_amount
                    ELSE
                      0
                  END) AS taxable_wages,
                 (CASE
                    WHEN gross.is_taxable = 1 THEN
                      0
                    ELSE
                      gross.pay_amount
                  END) AS nontaxable_wages,
                 Pay_Type.sort_order
      FROM       @V_Gross_Lines gross
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = gross.timecard_header_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch batch ON batch.batch_id = tch.batch_id
                                           AND batch.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_id = batch.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv_grp.invoice_group_id = inv.invoice_group_id
                                                     AND inv_grp.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet pay_sheet ON pay_sheet.pay_sheet_id = gross.pay_sheet_id
                                                   AND pay_sheet.is_deleted = 0
      INNER JOIN Capspay.Ps_Payment payment ON payment.pay_sheet_id = pay_sheet.pay_sheet_id
                                               AND payment.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = gross.eor_employee_id
                                                AND emp.is_deleted = 0
      INNER JOIN Capspay.Pr_Pay_Type pay_type ON pay_type.pay_type_id = gross.pay_type_id
                                                 AND pay_type.is_deleted = 0
      WHERE      @P_Invoice_Group = inv_grp.invoice_group_id
                 AND (@P_Ps_Payment = payment.ps_payment_id
                       OR @P_Ps_Payment = 0
                       OR @P_Ps_Payment IS NULL)
                 AND (@P_Employee = emp.eor_employee_id
                       OR @P_Employee = 0
                       OR @P_Employee IS NULL)

      INSERT INTO #tresult
                  (payment_type,
                   hours,
                   rate,
                   wages,
                   taxable_hours,
                   nontaxable_hours,
                   taxable_wages,
                   nontaxable_wages,
                   sort_order)
      SELECT payment_type,
             SUM(hours) AS hours,
             rate,
             SUM(wages) AS wages,
             SUM(taxable_hours) AS taxable_hours,
             SUM(nontaxable_hours) AS nontaxable_hours,
             SUM(taxable_wages) AS taxable_wages,
             SUM(nontaxable_wages) AS nontaxable_wages,
             sort_order
      FROM   #tgross
      GROUP  BY
        payment_type,
        rate,
        sort_order

      SELECT *
      FROM   #tresult
      ORDER  BY
        sort_order,
        payment_type,
        rate

      ----------------------------------------------------------------------------------------------------
      -- Drop Temp tables   
      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#tGross') IS NOT NULL
        DROP TABLE #tgross
  ----------------------------------------------------------------------------------------------------
  END

Go 
