CREATE PROCEDURE [CapsPay].[usp_gtn_apply_check_numbers_to_ps] (@P_Invoice_Group_Id BIGINT,
                                                                @P_Next_Chk_Num     BIGINT,
                                                                @P_Sort_Order       VARCHAR(20))
AS
  BEGIN
/*SET NOCOUNT ON;*/--java needs row count output so set nocount on should not be used in this sp
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
      SELECT pay_sheet_id,
             last_Name,
			 first_Name,
			 middle_initial,
			 payee,
             is_sep_expense,
             gen_sort,
             row_number()
               OVER (
                 ORDER BY gen_sort) AS row_id,
             row_number() OVER (ORDER BY gen_sort)
             + @P_Next_Chk_Num - 1 AS check_number,
			 check_memo
      INTO   #tmp_gen
      FROM   (SELECT          DISTINCT
                              ps.pay_sheet_id,
							  emp_m.last_name AS last_Name,
							  emp_m.first_name AS first_Name,
							  emp_m.middle_initial AS middle_initial,
							  IIF(emp.Employee_Type_Id = 2,CONCAT(ISNULL(loc_corp.Corp_Name,''),' /FSO ',emp_m.first_name, ' ', emp_m.middle_initial, ' ', emp_m.last_name),CONCAT(emp_m.first_name, ' ', emp_m.middle_initial, ' ', emp_m.last_name)) AS payee,
                              COALESCE(pp.is_sep_expense, 0) AS is_sep_expense,
                              CASE
                                WHEN @P_Sort_Order = 'LastFirst' THEN
                                  concat(ps.Last_Name, ps.First_Name)
                                WHEN @P_Sort_Order = 'BatchLastFirst' THEN
                                  concat(mins.batch_id, ps.Last_Name, ps.First_Name)
                                WHEN @P_Sort_Order = 'ProjectLastFirst' THEN
                                  concat(mins.proj_name, ps.Last_Name, ps.First_Name)
                                WHEN @P_Sort_Order = 'ClientLastFirst' THEN
                                  concat(mins.client_name, ps.Last_Name, ps.First_Name)
                                WHEN @P_Sort_Order = 'DDCheckLast' THEN
                                  concat(CASE
                                           WHEN emp.is_direct_deposit = 1 THEN
                                             0
                                           ELSE
                                             1
                                         END, ps.Last_Name, ps.First_Name)
                                ELSE
                                  concat(ps.Last_Name, ps.First_Name)
                              END AS gen_sort,
							  emp.Check_Memo AS check_memo
              FROM            Capspay.Ps_Pay_Sheet ps              
              INNER JOIN      Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = ps.eor_employee_id
                                                             AND emp.is_deleted = 0	
			  INNER JOIN CapsPay.Eo_Eor_Employee_Master emp_m ON emp_m.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id 
			                                                 AND emp_m.Is_Deleted=0
			  LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp loc_corp ON loc_corp.Eor_Loan_Out_Corp_Id = ps.Eor_Loan_Out_Corp_Id 
			                                                 AND loc_corp.Is_Deleted=0	 
              LEFT OUTER JOIN Capspay.Ps_Payment pp ON pp.pay_sheet_id = ps.pay_sheet_id
                                                       AND pp.is_deleted = 0
                                                       AND pp.is_sep_expense = 1
                                                       AND pp.amount >= 0
                                                       AND COALESCE(pp.payment_status, '') != 'V'
              INNER JOIN      (SELECT     DISTINCT
                                          ps.pay_sheet_id,
                                          MIN(tch.batch_id) AS Batch_Id,
                                          MIN(proj.proj_name) AS proj_name,
                                          MIN(cl.client_name) AS client_name
                               FROM       Capspay.Ps_Pay_Sheet ps
                               INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                                            AND tch.is_deleted = 0
                                                                            AND ps.invoice_group_id = @P_Invoice_Group_Id
                               INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                               INNER JOIN Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                               INNER JOIN Capspay.Cl_Client cl ON cl.client_id = proj.client_id
						 GROUP BY ps.Pay_Sheet_Id) mins ON mins.pay_sheet_id = ps.pay_sheet_id
              WHERE           ps.invoice_group_id = @P_Invoice_Group_Id
                              AND ps.net_amount >= 0
                              AND ps.is_deleted = 0) gen
							  
      UPDATE Capspay.Ps_Pay_Sheet
      SET    Last_Name = #tmp_gen.last_Name,
	         First_Name = #tmp_gen.first_Name,
			 Middle_Initial = #tmp_gen.middle_initial,
			 Payee = #tmp_gen.payee,
	         check_number = #tmp_Gen.check_number,
             expense_check_number = #tmp_Gen.check_number,
		     --Pay_Date = ig.Pay_Date,
		     Check_Memo = #tmp_Gen.check_memo
      FROM   Capspay.Ps_Pay_Sheet
		   INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = Ps_Pay_Sheet.Invoice_Group_Id AND ig.Is_Deleted = 0
             JOIN #tmp_gen ON Ps_Pay_Sheet.pay_sheet_id = #tmp_Gen.pay_sheet_id;

  END
