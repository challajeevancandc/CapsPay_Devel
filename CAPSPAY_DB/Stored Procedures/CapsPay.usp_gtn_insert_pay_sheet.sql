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
  @p_User_Id          INT
AS
  BEGIN
      SET Nocount ON;

      INSERT INTO Capspay.ps_Pay_Sheet
                  (invoice_group_id,
                   eor_employee_id,
                   pay_date,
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
                   is_deleted,
                   update_count,
                   created_on,
                   updated_on,
                   updated_by)
      SELECT     ig.invoice_group_id AS invoiceGroupId,
                 COALESCE(tch.eor_employee_id, em.eor_employee_id) AS eorEmployeeId,
                 @P_Pay_Date,
                 DATEPART(YYYY, @P_Pay_Date) AS pay_year,
                 concat(DATEPART(YYYY, @P_Pay_Date), format(DATEPART(Month, @P_Pay_Date), '00')) AS payYearMonth,
                 DATEPART(YYYY, @P_Pay_Date) * 1000 + DATEPART(Dd, @P_Pay_Date) AS payPeriodDay,
                 DATEPART(YYYY, @P_Pay_Date) * 100 + DATEPART(Wk, @P_Pay_Date) AS payPeriodWeek,
                 DATEPART(YYYY, @P_Pay_Date) * 100 + FLOOR(DATEPART(Wk, @P_Pay_Date) / 2) + DATEPART(Wk, @P_Pay_Date) % 2 AS payPeriodBw,
                 DATEPART(YYYY, @P_Pay_Date) * 100 + CASE
                                                       WHEN DATEPART(Dd, @P_Pay_Date) <= 15 THEN
                                                         ((DATEPART(Mm, @P_Pay_Date) * 2) - 1)
                                                       ELSE
                                                         (DATEPART(Mm, @P_Pay_Date) * 2)
                                                     END AS payPeriodSm,
                 concat(DATEPART(YYYY, @P_Pay_Date), DATEPART(Month, @P_Pay_Date)) AS payPeriodMonth,
                 DATEPART(YYYY, @P_Pay_Date) * 100 + DATEPART(Qq, @P_Pay_Date) AS payPeriodQ,
                 DATEPART(YYYY, @P_Pay_Date) * 100 + CASE
                                                       WHEN DATEPART(Mm, @P_Pay_Date) < 7 THEN
                                                         1
                                                       ELSE
                                                         2
                                                     END AS payPeriodSa,
                 MIN(tch.project_employee_id) AS projectEmployeeId,
                 0,
                 0,
                 GETDATE(),
                 GETDATE(),
                 @p_User_Id
      FROM       Capspay.pr_Invoice_Group ig
      INNER JOIN Capspay.pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch bat ON bat.invoice_id = inv.invoice_id
                                         AND bat.is_deleted = 0
      INNER JOIN Capspay.tc_TimeCard_Header tch ON tch.batch_id = bat.batch_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.em_Project_Employee epe ON epe.project_employee_id = tch.project_employee_id
                                                    AND epe.is_deleted = 0
      INNER JOIN Capspay.em_Employee em ON em.employee_id = epe.employee_id
                                           AND em.is_deleted = 0
      WHERE      ig.invoice_group_id = @P_Invoice_Group_Id
                 AND COALESCE(tch.eor_employee_id, em.eor_employee_id) IS NOT NULL
      GROUP      BY
        ig.invoice_group_id,
        COALESCE(tch.eor_employee_id, em.eor_employee_id)

      -- Insert PR_INVOICE_SHEET
      INSERT INTO Capspay.pr_Invoice_Sheet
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
                 DATEPART(YYYY, @P_Pay_Date) AS pay_year,
                 concat(DATEPART(YYYY, @P_Pay_Date), format(DATEPART(Month, @P_Pay_Date), '00')) AS payYearMonth,
                 MIN(tch.project_employee_id) AS projectEmployeeId,
                 COALESCE(tch.eor_employee_id, em.eor_employee_id) AS eorEmployeeId,
                 0,
                 0,
                 0,
                 GETDATE(),
                 GETDATE(),
                 @p_User_Id
      FROM       Capspay.pr_Invoice_Group ig
      INNER JOIN Capspay.pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch bat ON bat.invoice_id = inv.invoice_id
                                         AND bat.is_deleted = 0
      INNER JOIN Capspay.tc_TimeCard_Header tch ON tch.batch_id = bat.batch_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.em_Project_Employee epe ON epe.project_employee_id = tch.project_employee_id
                                                    AND epe.is_deleted = 0
      INNER JOIN Capspay.em_Employee em ON em.employee_id = epe.employee_id
                                           AND em.is_deleted = 0
      WHERE      ig.invoice_group_id = @P_Invoice_Group_Id
                 AND em.eor_employee_id IS NOT NULL
      GROUP      BY
        inv.invoice_id,
        COALESCE(tch.eor_employee_id, em.eor_employee_id)
  END

GO
