SET Ansi_nulls ON

Go

SET Quoted_identifier OFF

Go

CREATE PROCEDURE [CapsPay].[rp_exception_report_to_oracle_invoices] (@P_Invoice_Date_From DATETIME,
                                                                     @P_Invoice_Date_To   DATETIME)
AS
  BEGIN
      /*      Ticket #2942    */
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE
        @Message_Body            VARCHAR(Max),
        @File_Name               VARCHAR(256),
        @Invoice_Exception_Count BIGINT;

      IF OBJECT_ID('tempdb..##caps_invoice_detail') IS NOT NULL
        DROP TABLE ##caps_invoice_detail

      IF OBJECT_ID('tempdb..##caps_invoice_summary') IS NOT NULL
        DROP TABLE ##caps_invoice_summary

      IF OBJECT_ID('tempdb..##oracle_invoice_summary') IS NOT NULL
        DROP TABLE ##oracle_invoice_summary

      CREATE TABLE ##caps_invoice_detail
        (
           pay_date         DATETIME,
           office_id        INT,
           corp_name        VARCHAR(45),
           am_customer_num  VARCHAR(15),
           invoice_group_id BIGINT,
           invoice_num      BIGINT,
           caps_amount      DECIMAL (18, 2)
        );

      CREATE TABLE ##caps_invoice_summary
        (
           pay_date         DATETIME,
           office_id        INT,
           corp_name        VARCHAR(45),
           am_customer_num  VARCHAR(15),
           invoice_group_id BIGINT,
           invoice_num      BIGINT,
           caps_amount      DECIMAL (18, 2)
        );

      CREATE TABLE ##oracle_invoice_summary
        (
           cc_prodco          BIGINT,
           cc_project         BIGINT,
           client_name        VARCHAR(100),
           proj_name          VARCHAR(45),
           invoice_num        BIGINT,
           invoice_total      DECIMAL(18, 2),
           invoice_date       DATE,
           email              VARCHAR(100),
           production_company VARCHAR(100),
           invoice_id         BIGINT
        );

      INSERT INTO ##caps_invoice_detail
      SELECT     inv_grp.pay_date,
                 inv_grp.office_id,
                 eor.corp_name,
                 cli.am_customer_num,
                 inv_grp.invoice_group_id,
                 inv.invoice_num,
                 CAST(tcGross.g_gross AS DECIMAL(18, 2)) caps_amount
      FROM       Capspay.Pr_Invoice_Group inv_grp
      INNER JOIN Capspay.Ps_Pay_Sheet pay_sht ON inv_grp.invoice_group_id = pay_sht.invoice_group_id
                                                 AND inv_grp.is_deleted = 0
                                                 AND inv_grp.is_sent_to_accounting = 1
                                                 AND inv_grp.is_error = 0
                                                 AND pay_sht.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = pay_sht.pay_sheet_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch bat ON tch.batch_id = bat.batch_id
                                         AND bat.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cli ON cli.client_id = inv_grp.client_id
      INNER JOIN Capspay.Ax_Product_Line pro_lin ON cli.product_line_id = pro_lin.product_line_id
      INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                           AND bat.invoice_id = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Gross tcGross ON tch.timecard_header_id = tcGross.timecard_header_id
                                                      AND tcGross.is_deleted = 0
      INNER JOIN Capspay.Aa_Eor eor ON cli.eor_id = eor.eor_id
      WHERE      tcGross.is_taxable = 1
                 AND inv_grp.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To

      --Expense
      INSERT INTO ##caps_invoice_detail
      SELECT     inv_grp.pay_date,
                 inv_grp.office_id,
                 eor.corp_name,
                 cli.am_customer_num,
                 inv_grp.invoice_group_id,
                 inv.invoice_num,
                 CAST(expense.expense_amount AS DECIMAL(18, 2)) caps_amount
      FROM       Capspay.Pr_Invoice_Group inv_grp
      INNER JOIN Capspay.Ps_Pay_Sheet pay_sht ON inv_grp.invoice_group_id = pay_sht.invoice_group_id
                                                 AND inv_grp.is_deleted = 0
                                                 AND inv_grp.is_sent_to_accounting = 1
                                                 AND inv_grp.is_error = 0
                                                 AND pay_sht.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = pay_sht.pay_sheet_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch bat ON tch.batch_id = bat.batch_id
                                         AND bat.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cli ON cli.client_id = inv_grp.client_id
      INNER JOIN Capspay.Ax_Product_Line pro_lin ON cli.product_line_id = pro_lin.product_line_id
      INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                           AND bat.invoice_id = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Tc_Expense expense ON tch.timecard_header_id = expense.timecard_header_id
                                               AND expense.is_deleted = 0
      INNER JOIN Capspay.Aa_Eor eor ON cli.eor_id = eor.eor_id
      WHERE      expense.is_taxable = 1
                 AND inv_grp.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To

      --Other Pay
      INSERT INTO ##caps_invoice_detail
      SELECT     inv_grp.pay_date,
                 inv_grp.office_id,
                 eor.corp_name,
                 cli.am_customer_num,
                 inv_grp.invoice_group_id,
                 inv.invoice_num,
                 CAST(other.other_pay_total_gross AS DECIMAL(18, 2)) caps_amount
      FROM       Capspay.Pr_Invoice_Group inv_grp
      INNER JOIN Capspay.Ps_Pay_Sheet pay_sht ON inv_grp.invoice_group_id = pay_sht.invoice_group_id
                                                 AND inv_grp.is_deleted = 0
                                                 AND inv_grp.is_sent_to_accounting = 1
                                                 AND inv_grp.is_error = 0
                                                 AND pay_sht.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = pay_sht.pay_sheet_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch bat ON tch.batch_id = bat.batch_id
                                         AND bat.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cli ON cli.client_id = inv_grp.client_id
      INNER JOIN Capspay.Ax_Product_Line pro_lin ON cli.product_line_id = pro_lin.product_line_id
      INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                           AND bat.invoice_id = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Tc_Other_Pay other ON tch.timecard_header_id = other.timecard_header_id
                                               AND other.is_deleted = 0
      INNER JOIN Capspay.Aa_Eor eor ON cli.eor_id = eor.eor_id
      WHERE      other.is_taxable = 1
                 AND inv_grp.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To

      --Taxes  
      INSERT INTO ##caps_invoice_detail
      SELECT     inv_grp.pay_date,
                 inv_grp.office_id,
                 eor.corp_name,
                 cli.am_customer_num,
                 inv_grp.invoice_group_id,
                 inv.invoice_num,
                 CAST(bil.amount AS DECIMAL (18, 2)) caps_amount
      FROM       Capspay.Pr_Invoice_Group inv_grp
      INNER JOIN Capspay.Ps_Pay_Sheet pay_sht ON inv_grp.invoice_group_id = pay_sht.invoice_group_id
                                                 AND inv_grp.is_deleted = 0
                                                 AND inv_grp.is_sent_to_accounting = 1
                                                 AND inv_grp.is_error = 0
                                                 AND pay_sht.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = pay_sht.pay_sheet_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch bat ON tch.batch_id = bat.batch_id
                                         AND bat.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cli ON cli.client_id = inv_grp.client_id
      INNER JOIN Capspay.Ax_Product_Line pro_lin ON cli.product_line_id = pro_lin.product_line_id
      INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                           AND bat.invoice_id = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Billing_Tax bil ON tch.timecard_header_id = bil.timecard_header_id
                                                        AND bil.is_deleted = 0
      INNER JOIN Capspay.Pr_Tax_Type tax_type ON bil.tax_type_id = tax_type.tax_type_id
                                                 AND tax_type.is_employer = 1
      INNER JOIN Capspay.Aa_Eor eor ON cli.eor_id = eor.eor_id
      WHERE      inv_grp.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To

      --Fringes
      INSERT INTO ##caps_invoice_detail
      SELECT     inv_grp.pay_date,
                 inv_grp.office_id,
                 eor.corp_name,
                 cli.am_customer_num,
                 inv_grp.invoice_group_id,
                 inv.invoice_num,
                 CAST(fringe.fringe_amount AS DECIMAL (18, 2)) caps_amount
      FROM       Capspay.Pr_Invoice_Group inv_grp
      INNER JOIN Capspay.Ps_Pay_Sheet pay_sht ON inv_grp.invoice_group_id = pay_sht.invoice_group_id
                                                 AND inv_grp.is_deleted = 0
                                                 AND inv_grp.is_sent_to_accounting = 1
                                                 AND inv_grp.is_error = 0
                                                 AND pay_sht.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = pay_sht.pay_sheet_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch bat ON tch.batch_id = bat.batch_id
                                         AND bat.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cli ON cli.client_id = inv_grp.client_id
      INNER JOIN Capspay.Ax_Product_Line pro_lin ON cli.product_line_id = pro_lin.product_line_id
      INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                           AND bat.invoice_id = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Tc_Fringe fringe ON tch.timecard_header_id = fringe.timecard_header_id
                                             AND fringe.is_deleted = 0
      INNER JOIN Capspay.Fr_Fringe_Line frl ON fringe.fr_fringe_line_id = frl.fr_fringe_line_id
                                               AND frl.is_pay_to_employee = 0
                                               AND frl.is_bill_to_client = 1
      INNER JOIN Capspay.Fr_Fringe_Type frt ON frl.fr_fringe_type_id = frt.fr_fringe_type_id
      INNER JOIN Capspay.Aa_Eor eor ON cli.eor_id = eor.eor_id
      WHERE      inv_grp.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To
                 AND frt.is_vacation = 0
                 AND frt.is_holiday = 0

      --Fees
      INSERT INTO ##caps_invoice_detail
      SELECT     inv_grp.pay_date,
                 inv_grp.office_id,
                 eor.corp_name,
                 cli.am_customer_num,
                 inv_grp.invoice_group_id,
                 inv.invoice_num,
                 CAST(bil.amount AS DECIMAL (18, 2)) caps_amount
      FROM       Capspay.Pr_Invoice_Group inv_grp
      INNER JOIN Capspay.Ps_Pay_Sheet pay_sht ON inv_grp.invoice_group_id = pay_sht.invoice_group_id
                                                 AND inv_grp.is_deleted = 0
                                                 AND inv_grp.is_sent_to_accounting = 1
                                                 AND inv_grp.is_error = 0
                                                 AND pay_sht.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = pay_sht.pay_sheet_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch bat ON tch.batch_id = bat.batch_id
                                         AND bat.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cli ON cli.client_id = inv_grp.client_id
      INNER JOIN Capspay.Ax_Product_Line pro_lin ON cli.product_line_id = pro_lin.product_line_id
      INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                           AND bat.invoice_id = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Billing_Fee bil ON tch.timecard_header_id = bil.timecard_header_id
                                                        AND bil.is_deleted = 0
      LEFT JOIN  Capspay.Cf_Fee_Type fee_type ON bil.fee_type_id = fee_type.fee_type_id
                                                 AND fee_type.is_deleted = 0
      INNER JOIN Capspay.Aa_Eor eor ON cli.eor_id = eor.eor_id
                                       AND eor.is_deleted = 0
      WHERE      inv_grp.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To

      --Billable Deductions
      INSERT INTO ##caps_invoice_detail
      SELECT     inv_grp.pay_date,
                 inv_grp.office_id,
                 eor.corp_name,
                 cli.am_customer_num,
                 inv_grp.invoice_group_id,
                 inv.invoice_num,
                 CAST(bil.amount AS DECIMAL (18, 2)) caps_amount
      FROM       Capspay.Pr_Invoice_Group inv_grp
      INNER JOIN Capspay.Ps_Pay_Sheet pay_sht ON inv_grp.invoice_group_id = pay_sht.invoice_group_id
                                                 AND inv_grp.is_deleted = 0
                                                 AND inv_grp.is_sent_to_accounting = 1
                                                 AND inv_grp.is_error = 0
                                                 AND pay_sht.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = pay_sht.pay_sheet_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch bat ON tch.batch_id = bat.batch_id
                                         AND bat.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cli ON cli.client_id = inv_grp.client_id
      INNER JOIN Capspay.Ax_Product_Line pro_lin ON cli.product_line_id = pro_lin.product_line_id
      INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                           AND bat.invoice_id = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Billing_Deduction bil ON tch.timecard_header_id = bil.timecard_header_id
                                                              AND bil.is_deleted = 0
      INNER JOIN Capspay.Aa_Eor eor ON cli.eor_id = eor.eor_id
      INNER JOIN Capspay.Pr_Deduction_Type ded_type ON ded_type.deduction_type_id = bil.deduction_type_id
      WHERE      inv_grp.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To

      --Batch Billing
      INSERT INTO ##caps_invoice_detail
      SELECT     inv_grp.pay_date,
                 inv_grp.office_id,
                 eor.corp_name,
                 cli.am_customer_num,
                 inv_grp.invoice_group_id,
                 inv.invoice_num,
                 CAST(bil.amount AS DECIMAL (18, 2)) caps_amount
      FROM       Capspay.Pr_Invoice_Group inv_grp
      INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                           AND inv_grp.is_deleted = 0
                                           AND inv_grp.is_sent_to_accounting = 1
                                           AND inv_grp.is_error = 0
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch bat ON bat.invoice_id = inv.invoice_id
                                         AND bat.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cli ON cli.client_id = inv_grp.client_id
      INNER JOIN Capspay.Ax_Product_Line pro_lin ON cli.product_line_id = pro_lin.product_line_id
      INNER JOIN Capspay.Pa_Batch_Billing bil ON bat.batch_id = bil.batch_id
                                                 AND bil.is_deleted = 0
      LEFT JOIN  Capspay.Cf_Fee_Type fee_type ON bil.fee_type_id = fee_type.fee_type_id
      LEFT JOIN  Capspay.Cl_Client_Fee cli_fee ON cli.client_id = cli_fee.client_id
                                                  AND bil.fee_type_id = cli_fee.fee_type_id
      INNER JOIN Capspay.Aa_Eor eor ON cli.eor_id = eor.eor_id
      WHERE      inv_grp.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To

      INSERT INTO ##caps_invoice_detail
      SELECT     inv_grp.pay_date,
                 inv_grp.office_id,
                 eor.corp_name,
                 cli.am_customer_num,
                 inv_grp.invoice_group_id,
                 inv.invoice_num,
                 CAST(bil.amount AS DECIMAL(18, 2)) caps_amount
      FROM       Capspay.Pr_Invoice_Group inv_grp
      INNER JOIN Capspay.Ps_Pay_Sheet pay_sht ON inv_grp.invoice_group_id = pay_sht.invoice_group_id
                                                 AND inv_grp.is_deleted = 0
                                                 AND inv_grp.is_sent_to_accounting = 1
                                                 AND inv_grp.is_error = 0
                                                 AND pay_sht.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = pay_sht.pay_sheet_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch bat ON tch.batch_id = bat.batch_id
                                         AND bat.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cli ON cli.client_id = inv_grp.client_id
      INNER JOIN Capspay.Ax_Product_Line pro_lin ON cli.product_line_id = pro_lin.product_line_id
      INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                           AND bat.invoice_id = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Billing_Workers_Comp bil ON tch.timecard_header_id = bil.timecard_header_id
                                                                 AND bil.is_deleted = 0
      INNER JOIN Capspay.Aa_Eor eor ON inv_grp.eor_id = eor.eor_id
      WHERE      inv_grp.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To

      --Non Taxable Gross
      INSERT INTO ##caps_invoice_detail
      SELECT     inv_grp.pay_date,
                 inv_grp.office_id,
                 eor.corp_name,
                 cli.am_customer_num,
                 inv_grp.invoice_group_id,
                 inv.invoice_num,
                 CAST(tcGross.g_gross AS DECIMAL(18, 2)) caps_amount
      FROM       Capspay.Pr_Invoice_Group inv_grp
      INNER JOIN Capspay.Ps_Pay_Sheet pay_sht ON inv_grp.invoice_group_id = pay_sht.invoice_group_id
                                                 AND inv_grp.is_deleted = 0
                                                 AND inv_grp.is_sent_to_accounting = 1
                                                 AND inv_grp.is_error = 0
                                                 AND pay_sht.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = pay_sht.pay_sheet_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch bat ON tch.batch_id = bat.batch_id
                                         AND bat.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cli ON cli.client_id = inv_grp.client_id
      INNER JOIN Capspay.Ax_Product_Line pro_lin ON cli.product_line_id = pro_lin.product_line_id
      INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                           AND bat.invoice_id = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Gross tcGross ON tch.timecard_header_id = tcGross.timecard_header_id
                                                      AND tcGross.is_deleted = 0
      INNER JOIN Capspay.Pr_Pay_Type pay_type ON tcGross.pay_type_id = pay_type.pay_type_id
      INNER JOIN Capspay.Aa_Eor eor ON cli.eor_id = eor.eor_id
      WHERE      pay_type.is_taxable = 0
                 AND pay_type.is_vacation = 0
                 AND pay_type.is_holiday = 0
                 AND inv_grp.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To

      --Non Taxable Expense
      INSERT INTO ##caps_invoice_detail
      SELECT     inv_grp.pay_date,
                 inv_grp.office_id,
                 eor.corp_name,
                 cli.am_customer_num,
                 inv_grp.invoice_group_id,
                 inv.invoice_num,
                 CAST(expense.expense_amount AS DECIMAL(18, 2)) caps_amount
      FROM       Capspay.Pr_Invoice_Group inv_grp
      INNER JOIN Capspay.Ps_Pay_Sheet pay_sht ON inv_grp.invoice_group_id = pay_sht.invoice_group_id
                                                 AND inv_grp.is_deleted = 0
                                                 AND inv_grp.is_sent_to_accounting = 1
                                                 AND inv_grp.is_error = 0
                                                 AND pay_sht.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = pay_sht.pay_sheet_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch bat ON tch.batch_id = bat.batch_id
                                         AND bat.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cli ON cli.client_id = inv_grp.client_id
      INNER JOIN Capspay.Ax_Product_Line pro_lin ON cli.product_line_id = pro_lin.product_line_id
      INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                           AND bat.invoice_id = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Tc_Expense expense ON tch.timecard_header_id = expense.timecard_header_id
                                               AND expense.is_deleted = 0
      INNER JOIN Capspay.Pr_Pay_Type pay_type ON expense.pay_type_id = pay_type.pay_type_id
      INNER JOIN Capspay.Aa_Eor eor ON cli.eor_id = eor.eor_id
      WHERE      pay_type.is_taxable = 0
                 AND pay_type.is_vacation = 0
                 AND pay_type.is_holiday = 0
                 AND inv_grp.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To

      --Non Taxable Other Pay
      INSERT INTO ##caps_invoice_detail
      SELECT     inv_grp.pay_date,
                 inv_grp.office_id,
                 eor.corp_name,
                 cli.am_customer_num,
                 inv_grp.invoice_group_id,
                 inv.invoice_num,
                 CAST(other.other_pay_total_gross AS DECIMAL(18, 2)) caps_amount
      FROM       Capspay.Pr_Invoice_Group inv_grp
      INNER JOIN Capspay.Ps_Pay_Sheet pay_sht ON inv_grp.invoice_group_id = pay_sht.invoice_group_id
                                                 AND inv_grp.is_deleted = 0
                                                 AND inv_grp.is_sent_to_accounting = 1
                                                 AND inv_grp.is_error = 0
                                                 AND pay_sht.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = pay_sht.pay_sheet_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch bat ON tch.batch_id = bat.batch_id
                                         AND bat.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cli ON cli.client_id = inv_grp.client_id
      INNER JOIN Capspay.Ax_Product_Line pro_lin ON cli.product_line_id = pro_lin.product_line_id
      INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                           AND bat.invoice_id = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Tc_Other_Pay other ON tch.timecard_header_id = other.timecard_header_id
                                               AND other.is_deleted = 0
      INNER JOIN Capspay.Pr_Pay_Type pay_type ON other.pay_type_id = pay_type.pay_type_id
      INNER JOIN Capspay.Aa_Eor eor ON cli.eor_id = eor.eor_id
      WHERE      pay_type.is_taxable = 0
                 AND pay_type.is_vacation = 0
                 AND pay_type.is_holiday = 0
                 AND inv_grp.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To

      INSERT INTO ##caps_invoice_summary
      SELECT pay_date,
             office_id,
             corp_name,
             am_customer_num,
             invoice_group_id,
             invoice_num,
             CAST(SUM(caps_amount) AS DECIMAL(20, 2)) AS caps_amount
      FROM   ##caps_invoice_detail
      GROUP  BY
        pay_date,
        office_id,
        corp_name,
        am_customer_num,
        invoice_group_id,
        invoice_num

      INSERT INTO ##oracle_invoice_summary
                  ([cc_prodco],
                   [cc_project],
                   [client_name],
                   [proj_name],
                   [invoice_num],
                   [invoice_total],
                   [invoice_date],
                   [email],
                   [production_company],
                   [invoice_id])
      SELECT [cc_prodco],
             [cc_project],
             [client_name],
             [proj_name],
             [invoice_num],
             [invoice_total],
             [invoice_date],
             [email],
             [production_company],
             [invoice_id]
      FROM   Capspay.Vw_Invoice_Summary
      WHERE  invoice_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To;

      SELECT    @Invoice_Exception_Count = COUNT(*)
      FROM      ##caps_invoice_summary
      LEFT JOIN ##oracle_invoice_summary ON ##caps_Invoice_Summary.invoice_num = ##oracle_Invoice_Summary.invoice_num
      WHERE     ##caps_Invoice_Summary.caps_amount != ##oracle_Invoice_Summary.invoice_total

      SET @Message_Body = concat(@Message_Body, '');
      SET @File_Name = concat('Interface invoice exceptions ', format(GETDATE(), 'MM-dd-yyyy'), '.csv')

      IF @Invoice_Exception_Count = 0
        BEGIN
            EXEC Msdb.Dbo.sp_send_dbmail
              @Recipients = N'InvoiceExceptions@capspayroll.com;',
              @Subject = N'Invoice Exception Report',
              @Body = '0 new invoice exceptions found',
              @Body_Format = 'text',
              @Profile_Name = 'Exceptions';
        END
      ELSE
        BEGIN
            EXEC Msdb.Dbo.sp_send_dbmail
              @Recipients = N'InvoiceExceptions@capspayroll.com;',
              @Subject = N'Invoice Exception Report - The following invoices have issues',
              @Body = @Message_Body,
              @Body_Format = 'text',
              @Query= 'SET NOCOUNT ON; SELECT ##caps_invoice_summary.corp_name, ##caps_invoice_summary.invoice_num, ##caps_invoice_summary.pay_date, ##caps_invoice_summary.caps_amount, ##oracle_invoice_summary.invoice_total FROM ##caps_invoice_summary LEFT JOIN ##oracle_invoice_summary ON ##caps_invoice_summary.invoice_num = ##oracle_invoice_summary.invoice_num WHERE ##caps_invoice_summary.caps_amount != ##oracle_invoice_summary.invoice_total',
				@Attach_Query_Result_As_File=1,
				@Query_Result_Header=0,
				@Query_Attachment_Filename = @File_Name,
				@Exclude_Query_Output =1,
				@Profile_Name = 'Exceptions',
				@Query_Result_No_Padding= 1;
			END

    IF OBJECT_ID('tempdb..##caps_invoice_summary') IS NOT NULL
      DROP TABLE ##caps_invoice_summary

    IF OBJECT_ID('tempdb..##caps_invoice_detail') IS NOT NULL
      DROP TABLE ##caps_invoice_detail

    IF OBJECT_ID('tempdb..##oracle_invoice_summary') IS NOT NULL
      DROP TABLE ##oracle_invoice_summary
END 
