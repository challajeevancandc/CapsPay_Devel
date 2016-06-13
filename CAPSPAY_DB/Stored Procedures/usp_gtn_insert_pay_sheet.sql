SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Author:		Patil
-- Create date: <4/27/2016
-- Description:	Insert PS_PAY_SHEET AND PR_INVOICE_SHEET
-- =============================================
CREATE PROCEDURE [CapsPay].[usp_gtn_insert_pay_sheet]
  -- Add the parameters for the stored procedure here
  @P_Invoice_Group_Id BIGINT,
  @P_Pay_Date         DATE,
  @P_User_Id          INT
AS
  BEGIN
      SET Nocount ON;

      INSERT INTO Capspay.Ps_Pay_Sheet
                  (invoice_group_id,
                   eor_employee_id,
			    Employee_Type_Id,
                   pay_date,
			    State_W4_Effective_Date,
                   pay_year,
                   pay_year_month,
                   pay_period_d,
                   pay_period_w,
                   pay_period_bw,
                   pay_period_sm,
                   pay_period_m,
                   pay_period_q,
                   pay_period_sa,
                   project_employee_id,
			    Ssn,
			    Eor_Loan_Out_Corp_Id,
			    Is_Pay_To_Agent,
			    Agent_Id,
			    Pay_Frequency,
			    Last_Name,
			    First_Name,
			    Middle_Initial,
			    Payee,
			    Eor_Employee_Address_Res_Id,
			    Eor_Employee_Address_Mail_Id,
			    Eor_Employee_W4_Fed_Id,
                   is_deleted,
                   update_count,
                   created_on,
                   updated_on,
                   updated_by)
      SELECT    DISTINCT ig.invoice_group_id AS invoiceGroupId,
                 COALESCE(tch.eor_employee_id, em.eor_employee_id) AS eorEmployeeId,
			  emp.Employee_Type_Id,
                 @P_Pay_Date,
			  emp_w4_fed.effective_date,
                 DATEPART(Yyyy, @P_Pay_Date) AS pay_year,
                 concat(DATEPART(Yyyy, @P_Pay_Date), format(DATEPART(Month, @P_Pay_Date), '00')) AS payYearMonth,
                 DATEPART(Yyyy, @P_Pay_Date) * 1000 + DATEPART(Dd, @P_Pay_Date) AS payPeriodDay,
                 DATEPART(Yyyy, @P_Pay_Date) * 100 + DATEPART(Wk, @P_Pay_Date) AS payPeriodWeek,
                 DATEPART(Yyyy, @P_Pay_Date) * 100 + FLOOR(DATEPART(Wk, @P_Pay_Date) / 2) + DATEPART(Wk, @P_Pay_Date) % 2 AS payPeriodBw,
                 DATEPART(Yyyy, @P_Pay_Date) * 100 + CASE
                                                       WHEN DATEPART(Dd, @P_Pay_Date) <= 15 THEN
                                                         ((DATEPART(Mm, @P_Pay_Date) * 2) - 1)
                                                       ELSE
                                                         (DATEPART(Mm, @P_Pay_Date) * 2)
                                                     END AS payPeriodSm,
                 concat(DATEPART(Yyyy, @P_Pay_Date), DATEPART(Month, @P_Pay_Date)) AS payPeriodMonth,
                 DATEPART(Yyyy, @P_Pay_Date) * 100 + DATEPART(Qq, @P_Pay_Date) AS payPeriodQ,
                 DATEPART(Yyyy, @P_Pay_Date) * 100 + CASE
                                                       WHEN DATEPART(Mm, @P_Pay_Date) < 7 THEN
                                                         1
                                                       ELSE
                                                         2
                                                     END AS payPeriodSa,
                 tch.project_employee_id AS projectEmployeeId,
			  emp_m.ssn,
			  emp.Eor_Loan_Out_Corp_Id,
			  emp.Is_Pay_To_Agent,
			  emp.Agent_Id,
			  emp.Pay_Frequency,
			  emp_m.Last_Name,
			  emp_m.First_Name,
			  emp_m.Middle_Initial,
			  CONCAT(emp_m.First_Name,' ',emp_m.Middle_Initial,' ',emp_m.Last_Name) AS payee,
			  emp_addr_res.Eor_Employee_Address_Id,
			  emp_addr_mail.Eor_Employee_Address_Id,
			  emp_w4_fed.Eor_Employee_W4_Fed_Id,
                 0,
                 0,
                 GETDATE(),
                 GETDATE(),
                 @P_User_Id
      FROM       Capspay.Pr_Invoice_Group ig
      INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch bat ON bat.invoice_id = inv.invoice_id
                                         AND bat.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = bat.batch_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Em_Project_Employee epe ON epe.project_employee_id = tch.project_employee_id
                                                    AND epe.is_deleted = 0
      INNER JOIN Capspay.Em_Employee em ON em.employee_id = epe.employee_id
                                           AND em.is_deleted = 0
      INNER JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = em.Eor_Employee_Id AND emp.Is_Deleted=0
	 Left JOIN CapsPay.Eo_Eor_Employee_Address emp_addr_res ON emp_addr_res.Eor_Employee_Id = emp.Eor_Employee_Id AND emp_addr_res.Addr_Type='P' AND emp_addr_res.Is_Latest=1 AND emp_addr_res.Is_Deleted=0
	 Left JOIN CapsPay.Eo_Eor_Employee_Address emp_addr_mail ON emp_addr_mail.Eor_Employee_Id = emp.Eor_Employee_Id AND emp_addr_mail.Addr_Type='M' AND emp_addr_res.Is_Latest=1 AND emp_addr_mail.Is_Mailing_Active=1 AND emp_addr_mail.Is_Deleted=0
	 Left JOIN CapsPay.Eo_Eor_Employee_W4_Fed emp_w4_fed ON emp_w4_fed.Eor_Employee_Id = emp.Eor_Employee_Id AND emp_w4_fed.Is_Latest=1 AND emp_w4_fed.Is_Deleted=0
	 INNER JOIN CapsPay.Eo_Eor_Employee_Master emp_m ON emp_m.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id AND emp_m.Is_Deleted=0
      WHERE      ig.invoice_group_id = @P_Invoice_Group_Id AND ig.Is_Deleted=0
                 AND COALESCE(tch.eor_employee_id, em.eor_employee_id) IS NOT NULL

      -- Insert PR_INVOICE_SHEET
      INSERT INTO Capspay.Pr_Invoice_Sheet
                  (invoice_id,
                   pay_date,
                   pay_year,
                   pay_year_month,
                   project_employee_id,
                   eor_employee_id,
                   is_error,
                   is_deleted,
                   update_count,
                   created_on,
                   updated_on,
                   updated_by)
      SELECT     inv.invoice_id AS invoiceId,
                 @P_Pay_Date,
                 DATEPART(Yyyy, @P_Pay_Date) AS pay_year,
                 concat(DATEPART(Yyyy, @P_Pay_Date), format(DATEPART(Month, @P_Pay_Date), '00')) AS payYearMonth,
                 MIN(tch.project_employee_id) AS projectEmployeeId,
                 COALESCE(tch.eor_employee_id, em.eor_employee_id) AS eorEmployeeId,
                 0,
                 0,
                 0,
                 GETDATE(),
                 GETDATE(),
                 @P_User_Id
      FROM       Capspay.Pr_Invoice_Group ig
      INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch bat ON bat.invoice_id = inv.invoice_id
                                         AND bat.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = bat.batch_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Em_Project_Employee epe ON epe.project_employee_id = tch.project_employee_id
                                                    AND epe.is_deleted = 0
      INNER JOIN Capspay.Em_Employee em ON em.employee_id = epe.employee_id
                                           AND em.is_deleted = 0
      WHERE      ig.invoice_group_id = @P_Invoice_Group_Id
                 AND em.eor_employee_id IS NOT NULL
      GROUP      BY
        inv.invoice_id,
        COALESCE(tch.eor_employee_id, em.eor_employee_id)

      -- Update TC_HEADER TABLE 
      UPDATE Capspay.Tc_Timecard_Header
      SET    pay_sheet_id = sheet.pay_sheet_id
      FROM   Capspay.Pr_Invoice_Group ig
             INNER JOIN Capspay.Ps_Pay_Sheet sheet ON sheet.invoice_group_id = ig.invoice_group_id
             INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
             INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
             INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
             INNER JOIN Capspay.Em_Project_Employee epe ON epe.project_employee_id = tch.project_employee_id
             INNER JOIN Capspay.Em_Employee em ON em.employee_id = epe.employee_id
      WHERE  ig.is_deleted = 0
             AND sheet.is_deleted = 0
             AND inv.is_deleted = 0
             AND pb.is_deleted = 0
             AND tch.is_deleted = 0
             AND epe.is_deleted = 0
             AND em.is_deleted = 0
             AND ig.invoice_group_id = @P_Invoice_Group_Id

      --Update tc_expense pay_type flags;
      UPDATE Capspay.Tc_Expense
      SET    is_vacation = Pt.is_vacation,
             is_taxable = Pt.is_taxable,
             is_expense = Pt.is_expense,
             is_multiple = Pt.is_multiple,
             is_holiday = Pt.is_holiday,
             is_fringeable = Pt.is_fringeable,
             is_compable = Pt.is_compable,
             is_usage = Pt.is_usage,
             is_misc = Pt.is_misc,
             is_feesable = Pt.is_feesable,
             is_commissionable = Pt.is_commissionable,
             is_supplemental_pay = Pt.is_supplemental_pay,
             exp_mask = Pt.exp_mask,
             exp_mask_corp = Pt.exp_mask_corp,
             rev_mask = Pt.rev_mask,
             rev_mask_corp = Pt.rev_mask_corp,
             pay_type_id = pt.pay_type_id
      FROM   Capspay.Pr_Invoice_Group ig
             INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
             INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
             INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
             INNER JOIN Capspay.Tc_Expense tce ON Tch.timecard_header_id = Tce.timecard_header_id
                                                  AND Tce.is_deleted = 0
             INNER JOIN Capspay.As_Expense_Definition expense_def ON Tce.expense_definition_id = Expense_def.expense_definition_id
                                                                     AND Expense_def.is_deleted = 0
             INNER JOIN Capspay.Pr_Pay_Type pt ON Expense_def.am_pay_code = Pt.pay_type
                                                  AND Pt.is_deleted = 0
      WHERE  ig.is_deleted = 0
             AND ig.invoice_group_id = @P_Invoice_Group_Id

      --Update tc_otherpay pay_type flags;
      UPDATE Capspay.Tc_Other_Pay
      SET    is_vacation = Pt.is_vacation,
             is_taxable = Pt.is_taxable,
             is_expense = Pt.is_expense,
             is_multiple = Pt.is_multiple,
             is_holiday = Pt.is_holiday,
             is_fringeable = Pt.is_fringeable,
             is_compable = Pt.is_compable,
             is_usage = Pt.is_usage,
             is_misc = Pt.is_misc,
             is_feesable = Pt.is_feesable,
             is_commissionable = Pt.is_commissionable,
             is_supplemental_pay = Pt.is_supplemental_pay,
             exp_mask = Pt.exp_mask,
             exp_mask_corp = Pt.exp_mask_corp,
             rev_mask = Pt.rev_mask,
             rev_mask_corp = Pt.rev_mask_corp,
             pay_type_id = pt.pay_type_id
      FROM   Capspay.Pr_Invoice_Group ig
             INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
             INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
             INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
             INNER JOIN Capspay.Tc_Other_Pay tco ON Tch.timecard_header_id = tco.timecard_header_id
                                                    AND tco.Is_deleted = 0
             INNER JOIN Capspay.As_other_pay_definition other_pay_def ON tco.other_pay_definition_id = other_pay_def.other_pay_definition_id
                                                                         AND other_pay_def.is_deleted = 0
             INNER JOIN Capspay.Pr_Pay_Type pt ON other_pay_def.am_pay_code = Pt.pay_type
                                                  AND Pt.is_deleted = 0
      WHERE  ig.is_deleted = 0
             AND ig.invoice_group_id = @P_Invoice_Group_Id
  END

GO
