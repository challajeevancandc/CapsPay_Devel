SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [CapsPay].[usp_gtn_apply_check_numbers_to_ps] (@P_Invoice_Group_Id BIGINT,
                                                                @P_Next_Chk_Num     BIGINT,
                                                                @P_Sort_Order       VARCHAR(20))
AS
  BEGIN
      SELECT pay_sheet_id,
             eor_last_name,
             eor_first_name,
             is_sep_expense,
             gen_sort,
             row_number()
               OVER (
                 ORDER BY gen_sort) AS row_id,
             row_number() OVER (ORDER BY gen_sort)
             + @P_Next_Chk_Num - 1 AS check_number
      INTO   #tmp_gen
      FROM   (SELECT          DISTINCT
                              ps.pay_sheet_id,
                              emp_keys.eor_last_name,
                              emp_keys.eor_first_name,
                              COALESCE(pp.is_sep_expense, 0) AS is_sep_expense,
                              CASE
                                WHEN @P_Sort_Order = 'LastFirst' THEN
                                  concat(emp_keys.eor_last_name, emp_keys.eor_first_name)
                                WHEN @P_Sort_Order = 'BatchLastFirst' THEN
                                  concat(mins.batch_id, emp_keys.eor_last_name, emp_keys.eor_first_name)
                                WHEN @P_Sort_Order = 'ProjectLastFirst' THEN
                                  concat(mins.proj_name, emp_keys.eor_last_name, emp_keys.eor_first_name)
                                WHEN @P_Sort_Order = 'ClientLastFirst' THEN
                                  concat(mins.client_name, emp_keys.eor_last_name, emp_keys.eor_first_name)
                                WHEN @P_Sort_Order = 'DDCheckLast' THEN
                                  concat(CASE
                                           WHEN emp.is_direct_deposit = 1 THEN
                                             0
                                           ELSE
                                             1
                                         END, emp_keys.eor_last_name, emp_keys.eor_first_name)
                                ELSE
                                  concat(emp_keys.eor_last_name, emp_keys.eor_first_name)
                              END AS gen_sort
              FROM            Capspay.Ps_Pay_Sheet ps
              INNER JOIN      Capspay.Vw_Employee_Keys emp_keys ON emp_keys.eor_employee_id = ps.eor_employee_id
              INNER JOIN      Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = emp_keys.eor_employee_id
                                                             AND emp.is_deleted = 0
              LEFT OUTER JOIN Capspay.Ps_Payment pp ON pp.pay_sheet_id = ps.pay_sheet_id
                                                       AND pp.is_deleted = 0
                                                       AND pp.is_sep_expense = 1
                                                       AND pp.amount >= 0
                                                       AND COALESCE(pp.payment_status, '') != 'V'
              INNER JOIN      (SELECT     DISTINCT
                                          ps.pay_sheet_id,
                                          tch.batch_id AS Batch_Id,
                                          proj.proj_name AS proj_name,
                                          cl.client_name AS client_name
                               FROM       Capspay.Ps_Pay_Sheet ps
                               INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                                            AND tch.is_deleted = 0
                                                                            AND ps.invoice_group_id = @P_Invoice_Group_Id
                               INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                               INNER JOIN Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                               INNER JOIN Capspay.Cl_Client cl ON cl.client_id = proj.client_id) mins ON mins.pay_sheet_id = ps.pay_sheet_id
              WHERE           ps.invoice_group_id = @P_Invoice_Group_Id
                              AND ps.net_amount >= 0
                              AND ps.is_deleted = 0) gen

      SELECT *
      FROM   #tmp_gen;

      UPDATE Capspay.Ps_Pay_Sheet
      SET    check_number = #tmp_Gen.check_number,
             expense_check_number = #tmp_Gen.check_number,
		     Pay_Date = ig.Pay_Date
      FROM   Capspay.Ps_Pay_Sheet
		     INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = Ps_Pay_Sheet.Invoice_Group_Id AND ig.Is_Deleted = 0
             INNER JOIN #tmp_gen ON Ps_Pay_Sheet.pay_sheet_id = #tmp_Gen.pay_sheet_id;
  END




