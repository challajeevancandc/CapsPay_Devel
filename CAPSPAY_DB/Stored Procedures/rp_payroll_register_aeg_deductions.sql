SET Ansi_nulls ON

Go

SET Quoted_identifier OFF

Go

CREATE PROCEDURE [CapsPay].[rp_payroll_register_aeg_deductions] @P_Invoice_Group BIGINT,
                                                                @P_Ps_Payment    BIGINT,
                                                                @P_Employee      BIGINT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      -- This procedure was converted on Wed Feb 18 19:13:13 2015 using Ispirer SQLWays 6.0 Build 2631 64bit Licensed to CAPS Payroll - David Lee - US (Professional License, Ispirer SQLWays 6.0 MySQL to MSSQLServer Database Migration Tool, 200 GB, 3000 Tables, 175000 LOC, 12 Months, 20150815).
      -- --------------------------------------------------------------------------------
      -- Target DB:   CAPS_PAYROLL
      --
      -- Description: Returns Payroll Register (AEG) Subreport Data for Deductions
      -- Params:     
      --
      -- Test:        exec capspay.rp_payroll_register_aeg_deductions 147739, NULL, NULL
      --
      -- History:     2/8/2012 - Jack Gaw
      --                  Created SP
      --				4/22/13 - Jack Gaw - Misc changes
      --				9/16/13 - Jack Gaw - Add tc_timecard_deduction.is_not_taken = 0
      --
      -- --------------------------------------------------------------------------------
      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#tDeductions') IS NOT NULL
        DROP TABLE #tdeductions

      ----------------------------------------------------------------------------------------------------
      CREATE TABLE #tresult
        (
           deduction_type   VARCHAR(50),
           deduction_amount DECIMAL(18, 2)
        )

      CREATE TABLE #tdeductions
        (
           idtimecard_deduction BIGINT,
           idtimecard_header    BIGINT,
           idps_deduction       BIGINT,
           idpay_sheet          BIGINT,
           idps_payment         BIGINT,
           idinvoice_group      BIGINT,
           ideor_employee       BIGINT,
           deduction_type       VARCHAR(50),
           deduction_amount     DECIMAL(18, 2)
        )

      INSERT INTO #tdeductions
                  (idtimecard_deduction,
                   idtimecard_header,
                   idpay_sheet,
                   idps_payment,
                   idinvoice_group,
                   ideor_employee,
                   deduction_type,
                   deduction_amount)
      SELECT     deduction.timecard_deduction_id,
                 tch.timecard_header_id,
                 pay_sheet.pay_sheet_id,
                 payment.ps_payment_id,
                 inv_grp.invoice_group_id,
                 pay_sheet.eor_employee_id,
                 ded_type.description AS deduction_type,
                 deduction.amount AS deduction_amount
      FROM       Capspay.Tc_Timecard_Deduction deduction
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = deduction.timecard_header_id
                                                   AND tch.is_deleted = 0
                                                   AND deduction.is_deleted = 0
                                                   AND deduction.is_not_taken = 0
      INNER JOIN Capspay.Ps_Pay_Sheet pay_sheet ON pay_sheet.pay_sheet_id = tch.pay_sheet_id
                                                   AND pay_sheet.is_deleted = 0
      INNER JOIN Capspay.Ps_Payment payment ON payment.pay_sheet_id = pay_sheet.pay_sheet_id
                                               AND payment.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv_grp.invoice_group_id = pay_sheet.invoice_group_id
                                                     AND inv_grp.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = pay_sheet.eor_employee_id
                                                AND emp.is_deleted = 0
      INNER JOIN Capspay.Pr_Deduction_Type ded_type ON ded_type.deduction_type_id = deduction.deduction_type_id
                                                       AND ded_type.is_deleted = 0
      WHERE      (@P_Invoice_Group = inv_grp.invoice_group_id
                   OR @P_Invoice_Group = 0
                   OR @P_Invoice_Group IS NULL)
                 AND (@P_Ps_Payment = payment.ps_payment_id
                       OR @P_Ps_Payment = 0
                       OR @P_Ps_Payment IS NULL)
                 AND (@P_Employee = emp.eor_employee_id
                       OR @P_Employee = 0
                       OR @P_Employee IS NULL)

      -- GARNIHSMENT
      INSERT INTO #tdeductions
                  (idps_deduction,
                   idpay_sheet,
                   idps_payment,
                   idinvoice_group,
                   ideor_employee,
                   deduction_type,
                   deduction_amount)
      SELECT     deduction.ps_deduction_id,
                 pay_sheet.pay_sheet_id,
                 payment.ps_payment_id,
                 inv_grp.invoice_group_id,
                 pay_sheet.eor_employee_id,
                 concat(emp_garn_type.garnishment_type, '-', emp_garn.identifier) AS deduction_type,
                 deduction.amount AS deduction_amount
      FROM       Capspay.Ps_Deduction deduction
      INNER JOIN Capspay.Ps_Pay_Sheet pay_sheet ON pay_sheet.pay_sheet_id = deduction.pay_sheet_id
                                                   AND pay_sheet.is_deleted = 0
                                                   AND deduction.is_deleted = 0
      INNER JOIN Capspay.Ps_Payment payment ON payment.pay_sheet_id = pay_sheet.pay_sheet_id
                                               AND payment.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv_grp.invoice_group_id = pay_sheet.invoice_group_id
                                                     AND inv_grp.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = pay_sheet.eor_employee_id
                                                AND emp.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Garnishment emp_garn ON emp_garn.eor_employee_garnishment_id = deduction.eor_employee_garnishment_id
                                                                 AND emp_garn.is_deleted = 0
      INNER JOIN Capspay.Pr_Garnishment_Type emp_garn_type ON emp_garn_type.garnishment_type_id = emp_garn.garnishment_type_id
      WHERE      (isnull(CONVERT(VARCHAR, @P_Invoice_Group), '') = ''
                   OR @P_Invoice_Group = inv_grp.invoice_group_id)
                 AND (isnull(CONVERT(VARCHAR, @P_Ps_Payment), '') = ''
                       OR @P_Ps_Payment = payment.ps_payment_id)
                 AND (isnull(CONVERT(VARCHAR, @P_Employee), '') = ''
                       OR @P_Employee = emp.eor_employee_id)

      -- GARNIHSMENT
      INSERT INTO #tdeductions
                  (idps_deduction,
                   idpay_sheet,
                   idps_payment,
                   idinvoice_group,
                   ideor_employee,
                   deduction_type,
                   deduction_amount)
      SELECT     deduction.ps_deduction_id,
                 pay_sheet.pay_sheet_id,
                 payment.ps_payment_id,
                 inv_grp.invoice_group_id,
                 pay_sheet.eor_employee_id,
                 concat('TRUST FUND', '-', emp_minor_trust_fund.state) AS deduction_type,
                 deduction.amount AS deduction_amount
      FROM       Capspay.Ps_Deduction deduction
      INNER JOIN Capspay.Ps_Pay_Sheet pay_sheet ON pay_sheet.pay_sheet_id = deduction.pay_sheet_id
                                                   AND pay_sheet.is_deleted = 0
                                                   AND deduction.is_deleted = 0
      INNER JOIN Capspay.Ps_Payment payment ON payment.pay_sheet_id = pay_sheet.pay_sheet_id
                                               AND payment.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv_grp.invoice_group_id = pay_sheet.invoice_group_id
                                                     AND inv_grp.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = pay_sheet.eor_employee_id
                                                AND emp.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Minor_Trust_Fund emp_minor_trust_fund ON emp_minor_trust_fund.eor_employee_minor_trust_fund_id = deduction.eor_employee_minor_trust_fund_id
                                                                                  AND emp_minor_trust_fund.is_deleted = 0
      WHERE      (isnull(CONVERT(VARCHAR, @P_Invoice_Group), '') = ''
                   OR @P_Invoice_Group = inv_grp.invoice_group_id)
                 AND (isnull(CONVERT(VARCHAR, @P_Ps_Payment), '') = ''
                       OR @P_Ps_Payment = payment.ps_payment_id)
                 AND (isnull(CONVERT(VARCHAR, @P_Employee), '') = ''
                       OR @P_Employee = emp.eor_employee_id)

      INSERT INTO #tresult
                  (deduction_type,
                   deduction_amount)
      SELECT deduction_type,
             SUM(deduction_amount) AS deduction_amount
      FROM   #tdeductions
      GROUP  BY
        deduction_type

      INSERT INTO #tresult
                  (deduction_type,
                   deduction_amount)
      SELECT NULL,
             NULL
      WHERE  NOT EXISTS(SELECT 1
                        FROM   #tdeductions)

      SELECT *
      FROM   #tresult
      ORDER  BY
        deduction_type

      ----------------------------------------------------------------------------------------------------
      -- Drop Temp tables
      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#tDeductions') IS NOT NULL
        DROP TABLE #tdeductions
  ----------------------------------------------------------------------------------------------------
  END

Go 
