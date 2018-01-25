SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[rp_payroll_check_payment_register_to_am] (@P_Invoice_Group_Id_From BIGINT)
AS
  BEGIN
      /*
		EXEC capspay.[rp_payroll_check_payment_register_to_am] 192583;
		EXEC capspay.[rp_payroll_check_payment_register_to_am] 217864;
      */
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      SELECT    MAX(Cl_Client.client_name) AS Client_Name,
                MAX(Cl_Client_Type.client_type) AS client_type,
                MAX(Cl_Client.am_customer_num) AS am_customer_num,
                Pr_Invoice_Group.Invoice_Group_Id,
                MAX(Pr_Invoice_Group.Eor_Id) AS Eor_Id,
                MAX(Pr_Invoice_Group.Client_Id) AS Client_Id,
                MAX(Pr_Invoice_Group.pay_date) AS pay_date,
                COALESCE(Ps_Payment.Bank_Id, Pr_Invoice_Group.Bank_Id) Bank_Id,
                Aa_Bank.bank_no,
                MAX(Ps_Pay_Sheet.Eor_Employee_Id) AS Eor_Employee_Id,
                MAX(Ps_Pay_Sheet.last_name) AS last_name,
                MAX(Ps_Pay_Sheet.first_name) AS first_name,
                MAX(Ps_Pay_Sheet.middle_initial) AS middle_initial,
                MAX(Ps_Pay_Sheet.ssn) AS SSN,
                MAX(Ps_Pay_Sheet.payee) AS payee,
                COALESCE(corp.fed_id, Eo_Eor_Employee_master.ssn) employee_number,
                ISNULL(Ps_Payment.payment_status, '') AS payment_status,
                Ps_Payment.payment_number,
                Ps_Payment.payment_type,
                Ps_Payment.check_number,
                SPACE(20) as check_prefix,
                Ps_Payment.bank_name AS bank_name_payee,
                Ps_Payment.bank_acct AS bank_acct_payee,
                Ps_Payment.bank_route AS bank_route_payee,
                Ps_Payment.acct_type,
                MAX(Ps_Payment.limit_amount) AS limit_amount,
                MAX(Ps_Pay_Sheet.pay_date) AS check_date,
                MIN(tc_timecard_Gross.work_start_date) AS work_start_date,
                MAX(tc_timecard_Gross.work_end_date) AS work_end_date,
                MIN(tc_timecard_Gross.work_state) AS work_state,
                MAX(Ps_Pay_Sheet.net_amount) AS check_total,
                MAX(Ps_Payment.amount) AS item_amount,
                MAX(Aa_Eor.accountmate_db) AS accountmate_db
      FROM      CapsPay.Pr_Invoice_Group
      JOIN      CapsPay.Ps_Pay_Sheet ON Ps_Pay_Sheet.Invoice_Group_Id = Pr_Invoice_Group.Invoice_Group_Id
		AND Pr_Invoice_Group.is_Deleted = 0
      JOIN      CapsPay.Ps_Payment ON Ps_Pay_Sheet.Pay_Sheet_Id = Ps_Payment.Pay_Sheet_Id
		and ps_payment.Is_Deleted = 0
      JOIN      CapsPay.Tc_Timecard_Header ON Tc_Timecard_Header.Pay_Sheet_Id = Ps_Pay_Sheet.Pay_Sheet_Id
		and Tc_Timecard_Header.is_Deleted = 0
      JOIN      CapsPay.Cl_Client ON Cl_Client.Client_Id = Pr_Invoice_Group.Client_Id
		and cl_client.is_Deleted = 0
	  JOIN      CapsPay.Cl_Client_Type ON Cl_Client.Client_Type_Id = Cl_Client_Type.Client_Type_Id
		and cl_client_type.is_deleted = 0
      JOIN      CapsPay.Aa_Bank ON Aa_Bank.Bank_Id = COALESCE(Ps_Payment.Bank_Id, Pr_Invoice_Group.Bank_Id)
		and aa_bank.is_deleted = 0
      JOIN      CapsPay.Aa_Eor ON Aa_Bank.Eor_Id = Aa_Eor.Eor_Id
		and aa_eor.is_deleted = 0
      JOIN      CapsPay.Eo_Eor_Employee ON Ps_Pay_Sheet.Eor_Employee_Id = Eo_Eor_Employee.Eor_Employee_Id
		and eo_eor_employee.is_deleted = 0
	  LEFT JOIN  CapsPay.Eo_Eor_Employee_Master ON Eo_Eor_Employee.eor_employee_master_id = Eo_Eor_Employee_Master.eor_employee_master_id
	  and eo_eor_employee_master.is_deleted = 0
      LEFT JOIN CapsPay.tc_timecard_Gross ON Tc_Timecard_Header.Timecard_Header_Id = tc_timecard_Gross.Timecard_Header_Id
		and tc_timecard_gross.is_Deleted  = 0
      LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp corp ON Eo_Eor_Employee.Eor_loan_out_corp_Id = corp.Eor_loan_out_corp_Id
                                             AND Eo_Eor_Employee.Eor_Id = corp.Eor_Id
      WHERE     Pr_Invoice_Group.Is_Deleted = 0
                AND Ps_Pay_Sheet.Is_Deleted = 0
                AND Ps_Payment.Is_Deleted = 0
                AND Tc_Timecard_Header.Is_Deleted = 0
                AND Cl_Client.Is_Deleted = 0
                AND Aa_Bank.Is_Deleted = 0
                AND Aa_Eor.Is_Deleted = 0
                AND Eo_Eor_Employee.Is_Deleted = 0
                AND Pr_Invoice_Group.Invoice_Group_Id = @P_Invoice_Group_Id_From
      GROUP     BY
        Pr_Invoice_Group.Invoice_Group_Id,
        Eo_Eor_Employee.Eor_Employee_Id,
        Ps_Payment.check_number,
        Ps_Payment.payment_number,
        COALESCE(Ps_Payment.Bank_Id, Pr_Invoice_Group.Bank_Id),
        Aa_Bank.bank_no,
        COALESCE(corp.fed_id, Eo_Eor_Employee_Master.ssn),
--        COALESCE(corp.fed_id, Eo_Eor_Employee.employee_number),
        Ps_Payment.payment_status,
        Ps_Payment.payment_type,
--        Ps_Payment.check_prefix,
        Ps_Payment.bank_name,
        Ps_Payment.bank_acct,
        Ps_Payment.bank_route,
        Ps_Payment.acct_type
      ORDER     BY
        Ps_Payment.check_number,
        Ps_Payment.payment_number;
  END


GO
