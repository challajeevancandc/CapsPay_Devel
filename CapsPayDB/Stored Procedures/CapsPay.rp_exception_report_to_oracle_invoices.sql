SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[rp_exception_report_to_oracle_invoices] (@P_Check_Date_From DATETIME = NULL,
                                                                     @P_Check_Date_To   DATETIME = NULL,
                                                                     @P_Eor_Id          TINYINT = NULL,
                                                                     @P_User_Id         INT = NULL)
AS
  BEGIN
      /*      Ticket #2942   exec [CapsPay].[rp_exception_report_to_oracle_invoices] */
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      IF @P_Check_Date_From IS NULL
        SET @P_Check_Date_From = format(GETDATE(), 'yyyy-MM-dd')

      IF @P_Check_Date_To IS NULL
        SET @P_Check_Date_To = format(GETDATE(), 'yyyy-MM-dd')

      DECLARE @Rc INT
      DECLARE @P_Office_Id_From INT
      DECLARE @P_Client_Name_From VARCHAR(100)
      DECLARE @P_Client_Name_To VARCHAR(100)
      DECLARE @P_Proj_Name_From VARCHAR(100)
      DECLARE @P_Proj_Name_To VARCHAR(100)
      DECLARE @P_Invoice_Group_Id_From INT
      DECLARE @P_Invoice_Group_Id_To INT
      DECLARE @P_Invoice_Number_From BIGINT
      DECLARE @P_Invoice_Number_To BIGINT
      DECLARE @P_Batch_Id_From INT
      DECLARE @P_Batch_Id_To INT
      DECLARE @P_Invoice_Date_From DATE
      DECLARE @P_Invoice_Date_To DATE
      DECLARE @P_Invoice_State SMALLINT
      DECLARE @P_Order_By VARCHAR(100) = 'Invoice'
	  DECLARE @CC_ProdCo BIGINT
	  DECLARE @CC_Project BIGINT
	  DECLARE @num BIGINT
	  DECLARE @duplicate_prodco_prod VARCHAR(MAX) = '';

      EXECUTE @Rc = [CapsPay].[rp_invoice_to_oracle]
        @P_Office_Id_From,
        @P_Client_Name_From,
        @P_Client_Name_To,
        @P_Proj_Name_From,
        @P_Proj_Name_To,
        @P_Invoice_Group_Id_From,
        @P_Invoice_Group_Id_To,
        @P_Invoice_Number_From,
        @P_Invoice_Number_To,
        @P_Batch_Id_From,
        @P_Batch_Id_To,
        @P_Check_Date_From,
        @P_Check_Date_To,
        @P_Invoice_Date_From,
        @P_Invoice_Date_To,
        @P_Invoice_State,
        @P_Order_By,
        @P_Eor_Id,
        @P_User_Id

      DECLARE
        @Message_Body            VARCHAR(Max),
        @File_Name               VARCHAR(256),
        @Subject                 VARCHAR(256),
        @Invoice_Exception_Count BIGINT,
        @Check_Exception_Count   BIGINT,
        @Missing_Gl_Account      BIGINT,
        @Missing_Cc_Prodco       BIGINT,
        @Missing_Cc_Project      BIGINT;

      IF OBJECT_ID('tempdb..##caps_invoice_detail') IS NOT NULL
        DROP TABLE ##caps_invoice_detail

      IF OBJECT_ID('tempdb..##caps_invoice_summary') IS NOT NULL
        DROP TABLE ##caps_invoice_summary

      IF OBJECT_ID('tempdb..##caps_checks') IS NOT NULL
        DROP TABLE ##caps_checks

      IF OBJECT_ID('tempdb..##oracle_invoice_summary') IS NOT NULL
        DROP TABLE ##oracle_invoice_summary

      IF OBJECT_ID('tempdb..##oracle_checks') IS NOT NULL
        DROP TABLE ##oracle_checks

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

      CREATE TABLE ##caps_checks
        (
           pay_date          DATE,
           office_id         INT,
           corp_name         VARCHAR(45),
           payee             VARCHAR(200),
           check_number      BIGINT,
           caps_chk_amount   DECIMAL(18, 2),
           caps_ele_amount   DECIMAL(18, 2),
           caps_total_amount DECIMAL(18, 2)
        );

      CREATE TABLE ##oracle_checks
        (
           corp_name    VARCHAR(45),
           pay_date     DATE,
           check_number BIGINT,
           net_amount   DECIMAL(18, 2)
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
      INNER JOIN CapsPay.vw_tc_timecard_gross tcGross ON tch.timecard_header_id = tcGross.timecard_header_id
                                                      AND tcGross.is_deleted = 0
      INNER JOIN Capspay.Aa_Eor eor ON cli.eor_id = eor.eor_id
      WHERE      tcGross.is_taxable = 1
                 AND inv_grp.pay_date BETWEEN @P_Check_Date_From AND @P_Check_Date_To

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
      INNER JOIN CapsPay.vw_tc_expense expense ON tch.timecard_header_id = expense.timecard_header_id
                                               AND expense.is_deleted = 0
      INNER JOIN Capspay.Aa_Eor eor ON cli.eor_id = eor.eor_id
      WHERE      expense.is_taxable = 1
                 AND inv_grp.pay_date BETWEEN @P_Check_Date_From AND @P_Check_Date_To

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
      INNER JOIN CapsPay.vw_Tc_Other_Pay other ON tch.timecard_header_id = other.timecard_header_id
                                               AND other.is_deleted = 0
      INNER JOIN Capspay.Aa_Eor eor ON cli.eor_id = eor.eor_id
      WHERE      other.is_taxable = 1
                 AND inv_grp.pay_date BETWEEN @P_Check_Date_From AND @P_Check_Date_To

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
      WHERE      inv_grp.pay_date BETWEEN @P_Check_Date_From AND @P_Check_Date_To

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
                                               AND frl.is_bill_to_client = 1AND frl.Is_Info_Only=0
      INNER JOIN Capspay.Fr_Fringe_Type frt ON frl.fr_fringe_type_id = frt.fr_fringe_type_id
      INNER JOIN Capspay.Aa_Eor eor ON cli.eor_id = eor.eor_id
      WHERE      inv_grp.pay_date BETWEEN @P_Check_Date_From AND @P_Check_Date_To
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
      WHERE      inv_grp.pay_date BETWEEN @P_Check_Date_From AND @P_Check_Date_To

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
      WHERE      inv_grp.pay_date BETWEEN @P_Check_Date_From AND @P_Check_Date_To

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
      LEFT JOIN  Capspay.Cl_Client_Fee cli_fee ON cli.client_id = cli_fee.client_id AND cli_fee.Is_Deleted = 0
                                                  AND bil.fee_type_id = cli_fee.fee_type_id                                                  
                                                 	AND cli_fee.Effective_Date=(SELECT MAX(fee.Effective_Date)
																				FROM CapsPay.Cl_Client_Fee fee
																				WHERE fee.Client_Fee_Id=cli_fee.Client_Fee_Id
																				AND fee.Effective_Date<inv_grp.Pay_Date
																				AND (CASE WHEN fee.Expiry_Date IS NOT NULL
																				THEN
                                                                                 fee.Expiry_Date
																				 ELSE
																				 DATEADD(DAY,1,inv_grp.Pay_Date)
																				 END )>inv_grp.Pay_Date
																				AND fee.Is_Deleted=0)																			

      INNER JOIN Capspay.Aa_Eor eor ON cli.eor_id = eor.eor_id
      WHERE      inv_grp.pay_date BETWEEN @P_Check_Date_From AND @P_Check_Date_To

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
      WHERE      inv_grp.pay_date BETWEEN @P_Check_Date_From AND @P_Check_Date_To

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
      INNER JOIN CapsPay.vw_tc_timecard_gross tcGross ON tch.timecard_header_id = tcGross.timecard_header_id
                                                      AND tcGross.is_deleted = 0
      INNER JOIN Capspay.Pr_Pay_Type pay_type ON tcGross.pay_type_id = pay_type.pay_type_id
      INNER JOIN Capspay.Aa_Eor eor ON cli.eor_id = eor.eor_id
      WHERE      pay_type.is_taxable = 0
                 AND pay_type.is_vacation = 0
                 AND pay_type.is_holiday = 0
                 AND inv_grp.pay_date BETWEEN @P_Check_Date_From AND @P_Check_Date_To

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
      INNER JOIN CapsPay.vw_tc_expense expense ON tch.timecard_header_id = expense.timecard_header_id
                                               AND expense.is_deleted = 0
      INNER JOIN Capspay.Pr_Pay_Type pay_type ON expense.pay_type_id = pay_type.pay_type_id
      INNER JOIN Capspay.Aa_Eor eor ON cli.eor_id = eor.eor_id
      WHERE      pay_type.is_taxable = 0
                 AND pay_type.is_vacation = 0
                 AND pay_type.is_holiday = 0
                 AND inv_grp.pay_date BETWEEN @P_Check_Date_From AND @P_Check_Date_To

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
      INNER JOIN CapsPay.vw_Tc_Other_Pay other ON tch.timecard_header_id = other.timecard_header_id
                                               AND other.is_deleted = 0
      INNER JOIN Capspay.Pr_Pay_Type pay_type ON other.pay_type_id = pay_type.pay_type_id
      INNER JOIN Capspay.Aa_Eor eor ON cli.eor_id = eor.eor_id
      WHERE      pay_type.is_taxable = 0
                 AND pay_type.is_vacation = 0
                 AND pay_type.is_holiday = 0
                 AND inv_grp.pay_date BETWEEN @P_Check_Date_From AND @P_Check_Date_To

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
      WHERE  invoice_date BETWEEN @P_Check_Date_From AND @P_Check_Date_To;

      SELECT    @Invoice_Exception_Count = COUNT(*)
      FROM      ##caps_invoice_summary
      LEFT JOIN ##oracle_invoice_summary ON ##caps_Invoice_Summary.invoice_num = ##oracle_Invoice_Summary.invoice_num
      WHERE     ##caps_Invoice_Summary.caps_amount != ##oracle_Invoice_Summary.invoice_total


	  SELECT invoice_num, SUM(caps_amount) 
	  FROM ##caps_invoice_detail
	  GROUP BY invoice_num
	  HAVING SUM(caps_amount) != 0;

      INSERT INTO ##caps_checks
      SELECT     chk_min_date.pay_date,
                 chk_min_date.office_id,
                 eor.corp_name,
                 MIN(pay_sht.payee) payee,
                 pay.check_number,
                 SUM(CASE
                       WHEN pay.payment_type = 'C' THEN
                         COALESCE(pay.amount, '0.00')
                       ELSE
                         '0.00'
                     END) caps_chk_amount,
                 SUM(CASE
                       WHEN pay.payment_type = 'D' THEN
                         COALESCE(pay.amount, '0.00')
                       ELSE
                         '0.00'
                     END) AS caps_ele_amount,
                 SUM(pay.amount) caps_total_amount
      FROM       Capspay.Pr_Invoice_Group inv_grp
      INNER JOIN Capspay.Cl_Client cli ON cli.client_id = inv_grp.client_id
                                          AND cli.is_deleted = 0
                                          AND inv_grp.is_deleted = 0
                                          AND inv_grp.is_error = 0
                                          AND inv_grp.is_sent_to_accounting = 1
      INNER JOIN Capspay.Ps_Pay_Sheet pay_sht ON inv_grp.invoice_group_id = pay_sht.invoice_group_id
                                                 AND pay_sht.is_deleted = 0
      INNER JOIN Capspay.Aa_Eor eor ON cli.eor_id = eor.eor_id
                                       AND eor.is_deleted = 0
      INNER JOIN Capspay.Ps_Payment pay ON pay_sht.pay_sheet_id = pay.pay_sheet_id
                                           AND pay.is_deleted = 0
      INNER JOIN (SELECT     MIN(grp.pay_date) AS pay_date,
                             MIN(grp.office_id) AS Office_Id,
                             pay.check_number
                  FROM       Capspay.Ps_Payment pay
                  INNER JOIN Capspay.Ps_Pay_Sheet sht ON pay.pay_sheet_id = sht.pay_sheet_id
                                                         AND pay.is_deleted = 0
                                                         AND sht.is_deleted = 0
                  INNER JOIN Capspay.Pr_Invoice_Group grp ON sht.invoice_group_id = grp.invoice_group_id
                                                             AND grp.is_deleted = 0
                                                             AND grp.is_error = 0
                                                             AND grp.is_sent_to_accounting = 1
                  GROUP      BY
                   pay.check_number) chk_min_date ON pay.check_number = chk_min_date.check_number
      LEFT JOIN  Capspay.Ps_Payment pay_reiss ON pay.ps_payment_reissue_from_id = pay_reiss.ps_payment_id
                                                 AND pay_reiss.is_deleted = 0
      LEFT JOIN  Capspay.Ps_Pay_Sheet pay_sht_reiss ON pay_reiss.pay_sheet_id = pay_sht_reiss.pay_sheet_id
                                                       AND pay_sht_reiss.is_deleted = 0
      LEFT JOIN  Capspay.Pr_Invoice_Group inv_grp_reiss ON pay_sht_reiss.invoice_group_id = inv_grp_reiss.invoice_group_id
                                                           AND inv_grp_reiss.is_deleted = 0
      WHERE      inv_grp.pay_date BETWEEN @P_Check_Date_From AND @P_Check_Date_To
      GROUP      BY
        chk_min_date.pay_date,
        chk_min_date.office_id,
        eor.corp_name,
        pay.check_number

      INSERT INTO ##oracle_checks
                  (corp_name,
                   pay_date,
                   check_number,
                   net_amount)
      SELECT corp_name,
             pay_date,
             check_number,
             SUM(amount) amount
      FROM   [CapsPay].[Vw_Payroll_Check]
      WHERE  is_sent_to_accounting = 1
             AND pay_date BETWEEN @P_Check_Date_From AND @P_Check_Date_To
      GROUP  BY
        corp_name,
        pay_date,
        check_number

      SELECT @Missing_Gl_Account = isnull(COUNT(*), 0)
      FROM   ##rp_invoice_to_oracle
      WHERE  gl_account IS NULL
              OR LEN(RTRIM(LTRIM(gl_account))) = 0

      SELECT @Missing_Cc_Prodco = isnull(COUNT(*), 0)
      FROM   ##rp_invoice_to_oracle
      WHERE  cc_prodco IS NULL
              OR LEN(RTRIM(LTRIM(CONVERT(VARCHAR(20), cc_prodco)))) = 0

      SELECT @Missing_Cc_Project = isnull(COUNT(*), 0)
      FROM   ##rp_invoice_to_oracle
      WHERE  cc_project IS NULL
              OR LEN(RTRIM(LTRIM(CONVERT(VARCHAR(20), cc_project)))) = 0

      SELECT @Check_Exception_Count = COUNT(*)
      FROM   ##oracle_checks
      WHERE  net_amount != 0;

	  SELECT * FROM ##oracle_checks WHERE net_amount != 0

	  DECLARE C_DUPE_PRODCO_PROJECT CURSOR FOR
	  SELECT cli.CC_ProdCo, proj.CC_Project, COUNT(*) AS num
	  FROM Capspay.cl_client cli
	  JOIN Capspay.cl_project proj
		ON cli.client_id = proj.client_id
		AND cli.is_deleted = 0
		AND proj.is_deleted = 0
		AND proj.cc_project is not null
		AND cli.cc_ProdCo is not null
	  GROUP BY cli.CC_ProdCo, proj.CC_Project
	  HAVING COUNT(*) > 1;

	  OPEN C_DUPE_PRODCO_PROJECT;
	  FETCH NEXT FROM C_DUPE_PRODCO_PROJECT INTO @CC_ProdCo, @CC_Project, @num;
	  WHILE @@FETCH_STATUS = 0
	  BEGIN

			FETCH NEXT FROM C_DUPE_PRODCO_PROJECT INTO @CC_ProdCo, @CC_Project, @num;
	  END
	  CLOSE C_DUPE_PRODCO_PROJECT;
	  DEALLOCATE C_DUPE_PRODCO_PROJECT;




      SET @Subject = concat(N'CapsPay Oracle Interface Exceptions ', format(@P_Check_Date_From, 'MM-dd-yyyy'));
      SET @Message_Body = concat(@Message_Body, '');
      SET @File_Name = concat('CapsPay_Oracle_Interface_exceptions_', format(@P_Check_Date_From, 'yyyyMMdd_HHmmss'), '.csv')

      IF @Invoice_Exception_Count = 0
         AND @Check_Exception_Count = 0
        BEGIN
            SET @Message_Body = concat(N'0 new invoice exceptions ', CHAR(13), CHAR(10), N'0 new check exceptions ', CHAR(13), CHAR(10), CONVERT(VARCHAR(Max), @Missing_Gl_Account),
                                N' missing GL Accounts ',
                                CHAR(13), CHAR(10),
                                                    CONVERT(VARCHAR(Max), @Missing_Cc_Prodco), N' missing or zero CC ProdCo Numbers', CHAR(13), CHAR(10), CONVERT(VARCHAR(Max), @Missing_Cc_Project),
                                                    N' missing or zero CC Project Numbers', CHAR(13), CHAR(10));

            EXEC Msdb.Dbo.sp_send_dbmail
              @Recipients =
N'kchou@capspayroll.com; dbilka@capspayroll.com; bpatil@capspayroll.com; jhart@capspayroll.com; dperera@capspayroll.com; npaik@capspayroll.com; gbrower@capspayroll.com; tvelasquez@capspayroll.com; vmora@capspayroll.com; rsoto@capspayroll.com; jguzman@capspayroll.com;',
  @Subject = @Subject,
  @Body = @Message_Body,
  @Body_Format = 'text',
  @Profile_Name = 'Exceptions';
  END
  ELSE IF @Invoice_Exception_Count > 0
   AND @Check_Exception_Count = 0
  BEGIN
      SET @Message_Body = concat(CONVERT(VARCHAR(Max), @Invoice_Exception_Count), N' new invoice exceptions ', CHAR(13), CHAR(10), N'0 new check exceptions ', CHAR(13), CHAR(10),
                          CONVERT(VARCHAR(Max), @Missing_Gl_Account),
                                              N' missing GL Accounts ', CHAR(13), CHAR(10), CONVERT(VARCHAR(Max), @Missing_Cc_Prodco), N' missing or zero CC ProdCo Numbers', CHAR(13), CHAR(10),
                                              CONVERT(VARCHAR(Max), @Missing_Cc_Project), N' missing or zero CC Project Numbers', CHAR(13), CHAR(10));

      EXEC Msdb.Dbo.sp_send_dbmail
        @Recipients =
N'kchou@capspayroll.com; dbilka@capspayroll.com; bpatil@capspayroll.com; jhart@capspayroll.com; dperera@capspayroll.com; npaik@capspayroll.com; gbrower@capspayroll.com; tvelasquez@capspayroll.com; vmora@capspayroll.com; rsoto@capspayroll.com; jguzman@capspayroll.com;',
  @Subject = @Subject,
  @Body = @Message_Body,
  @Body_Format = 'text',
  @Query=
'SET NOCOUNT ON; SELECT ##caps_invoice_summary.corp_name, ##caps_invoice_summary.invoice_num, ##caps_invoice_summary.pay_date, ##caps_invoice_summary.caps_amount, ##oracle_invoice_summary.invoice_total FROM ##caps_invoice_summary LEFT JOIN ##oracle_invoice_summary ON ##caps_invoice_summary.invoice_num = ##oracle_invoice_summary.invoice_num WHERE ##caps_invoice_summary.caps_amount != ##oracle_invoice_summary.invoice_total'
  ,
@Attach_Query_Result_As_File=1,
@Query_Result_Header=0,
@Query_Attachment_Filename = @File_Name,
@Exclude_Query_Output =1,
@Profile_Name = 'Exceptions',
@Query_Result_No_Padding= 1;
END
ELSE IF @Invoice_Exception_Count = 0
 AND @Check_Exception_Count > 0
BEGIN
    SET @Message_Body = concat(CONVERT(VARCHAR(Max), @Invoice_Exception_Count), N' new invoice exceptions ', CHAR(13), CHAR(10), CONVERT(VARCHAR(Max), @Check_Exception_Count),
                        N' new check exceptions ', CHAR(13), CHAR(10),
                                            CONVERT(VARCHAR(Max), @Missing_Gl_Account), N' missing GL Accounts ', CHAR(13), CHAR(10), CONVERT(VARCHAR(Max), @Missing_Cc_Prodco),
                        N' missing or zero CC ProdCo Numbers', CHAR(13)
                        , CHAR(10), CONVERT(VARCHAR(Max), @Missing_Cc_Project), N' missing or zero CC Project Numbers', CHAR(13), CHAR(10));

    EXEC Msdb.Dbo.sp_send_dbmail
      @Recipients =
N'kchou@capspayroll.com; dbilka@capspayroll.com; bpatil@capspayroll.com; jhart@capspayroll.com; dperera@capspayroll.com; npaik@capspayroll.com; gbrower@capspayroll.com; tvelasquez@capspayroll.com; vmora@capspayroll.com; rsoto@capspayroll.com; jguzman@capspayroll.com;',
@Subject = @Subject,
@Body = @Message_Body,
@Body_Format = 'text',
@Query= 'SET NOCOUNT ON; SELECT * FROM ##oracle_checks WHERE net_amount != 0 ',
@Attach_Query_Result_As_File=1,
@Query_Result_Header=0,
@Query_Attachment_Filename = @File_Name,
@Exclude_Query_Output =1,
@Profile_Name = 'Exceptions',
@Query_Result_No_Padding= 1;
END
ELSE
BEGIN
		SELECT @Invoice_Exception_Count AS Invoice_Exception_Count, @Check_Exception_Count Check_Exception_Count;
END

    IF OBJECT_ID('tempdb..##caps_invoice_summary') IS NOT NULL
      DROP TABLE ##caps_invoice_summary

    IF OBJECT_ID('tempdb..##caps_invoice_detail') IS NOT NULL
      DROP TABLE ##caps_invoice_detail

    IF OBJECT_ID('tempdb..##caps_checks') IS NOT NULL
      DROP TABLE ##caps_checks

    IF OBJECT_ID('tempdb..##oracle_checks') IS NOT NULL
      DROP TABLE ##oracle_checks

    IF OBJECT_ID('tempdb..##oracle_invoice_summary') IS NOT NULL
      DROP TABLE ##oracle_invoice_summary
END
GO