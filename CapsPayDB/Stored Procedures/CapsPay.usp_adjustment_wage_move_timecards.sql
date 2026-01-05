SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_adjustment_wage_move_timecards] (@P_Original_Pay_Sheet_Id BIGINT,
                                                                 @P_User_Id               INT,
                                                                 @P_Batch_Notes           VARCHAR(255),
                                                                 @P_Customer_Notes        VARCHAR(255),
                                                                 @P_Eor_Employee_Id_To    INT)
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

  BEGIN
      BEGIN TRY
          DECLARE @V_Eor_Employee_Id_From INT=(SELECT TOP 1 eor_employee_id
            FROM   Capspay.Ps_Pay_Sheet
            WHERE  pay_sheet_id = @P_Original_Pay_Sheet_Id)
          DECLARE @V_Last_Name VARCHAR(100)
          DECLARE @V_First_Name VARCHAR(100)
          DECLARE @V_Middle_Initial VARCHAR(100)
          DECLARE @V_Payee VARCHAR(300)
          DECLARE @V_Ssn VARCHAR(100)
          DECLARE @V_Email VARCHAR(100)
          DECLARE @V_Employee_Type_Id VARCHAR(100)
          DECLARE @V_Eor_Loan_Out_Corp_Id VARCHAR(100)
          DECLARE @V_State_W4_Effective_Date DATE
          DECLARE @V_Is_Pay_To_Agent BIT
          DECLARE @V_Agent_Id INT
          DECLARE @V_Agent_Commission DECIMAL(18, 4)
          DECLARE @V_Term_Date DATE
          DECLARE @V_Pay_Frequency VARCHAR(5)
          DECLARE @V_Eor_Employee_Address_Res_Id BIGINT
          DECLARE @V_Eor_Employee_Address_Mail_Id BIGINT
          DECLARE @V_Eor_Employee_W4_Fed_Id INT;

		  DECLARE @V_Pay_Date DATE=CONVERT(DATE,GETDATE());

		 IF OBJECT_ID('tempdb..#emp_fed_id') IS NOT NULL
		 DROP TABLE #emp_fed_id

		 CREATE TABLE #emp_fed_id
		 (Eor_Employee_W4_Fed_Id BIGINT);

		 INSERT INTO #emp_fed_id(Eor_Employee_W4_Fed_Id)
		 EXEC CapsPay.usp_eor_employee_w4_fed_details NULL,NULL,@P_Eor_Employee_Id_To,@V_Pay_Date;

          SELECT @V_Last_Name = Emp_m.last_name,
                 @V_First_Name = Emp_m.first_name,
                 @V_Middle_Initial = emp_m.middle_initial,
                 @V_Payee = CONCAT(emp_m.first_name, ' ', emp_m.middle_initial, ' ', emp_m.last_name),
                 @V_Ssn = Emp_m.ssn,
                 @V_Email = Emp_m.email
          FROM   Capspay.Eo_Eor_Employee_Master emp_m
          JOIN   Capspay.Eo_Eor_Employee emp ON Emp.eor_employee_master_id = Emp_m.eor_employee_master_id
                                                AND Emp.is_deleted = 0
          WHERE  Emp.eor_employee_id = @P_Eor_Employee_Id_To
                 AND Emp_m.is_deleted = 0

          SELECT @V_Employee_Type_Id = Emp.employee_type_id,
                 @V_Eor_Loan_Out_Corp_Id = Emp.eor_loan_out_corp_id,
                 @V_Is_Pay_To_Agent = emp.is_pay_to_agent,
                 @V_Agent_Id = emp.agent_id,
                 @V_Agent_Commission = emp.agent_commission,
                 @V_Term_Date = emp.term_date,
                 @V_Pay_Frequency = IIF(ps.pay_frequency IS NULL
					 OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),Emp.pay_frequency, ''), ps.pay_frequency)
          FROM   Capspay.Eo_Eor_Employee Emp
          JOIN   CapsPay.Ps_Pay_Sheet ps ON ps.eor_employee_id = Emp.eor_employee_id
                                            AND ps.is_deleted = 0
	  INNER JOIN Capspay.Tc_Timecard_Header tch ON  tch.Pay_Sheet_Id=ps.Pay_Sheet_Id and tch.Is_Deleted=0
	  INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                             AND pb.is_deleted = 0
	  INNER JOIN  Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                           AND proj.is_deleted = 0
          WHERE  Emp.eor_employee_id = @P_Eor_Employee_Id_To
                 AND Emp.is_deleted = 0
                 AND ps.pay_sheet_id = @P_Original_Pay_Sheet_Id

          SELECT @V_State_W4_Effective_Date = MAX(Emp.effective_date)
          FROM   Capspay.Eo_Eor_Employee_W4_State emp
          WHERE  Emp.eor_employee_id = @P_Eor_Employee_Id_To
                 AND Emp.is_deleted = 0

          SELECT @V_Eor_Employee_Address_Res_Id = eor_employee_address_id
          FROM   Capspay.Eo_Eor_Employee_Address
          WHERE  is_deleted = 0
                 AND is_latest = 1
                 AND addr_type = 'P'
                 AND eor_employee_id = @P_Eor_Employee_Id_To

          SELECT @V_Eor_Employee_Address_Mail_Id = eor_employee_address_id
          FROM   Capspay.Eo_Eor_Employee_Address
          WHERE  is_deleted = 0
                 AND is_latest = 1
                 AND addr_type = 'M'
                 AND eor_employee_id = @P_Eor_Employee_Id_To

          SELECT @V_Eor_Employee_W4_Fed_Id = eor_employee_w4_fed_id
          FROM   Capspay.#emp_fed_id

          UPDATE cl_emp
          SET    cl_emp.First_name = @V_First_Name,
                 cl_emp.Last_name = @V_Last_Name,
                 cl_emp.Ssn = @V_Ssn,
                 cl_emp.Email = @V_Email,
                 cl_emp.Update_count = cl_emp.update_count + 1,
                 cl_emp.Updated_on = GETDATE(),
                 cl_emp.Updated_by = @P_User_Id,
                 cl_emp.Eor_Employee_Id = @P_Eor_Employee_Id_To,
                 cl_emp.Source = 'WAGE_MOVE'
          FROM   Capspay.Em_Employee cl_emp
          WHERE  cl_emp.eor_employee_id = @V_Eor_Employee_Id_From
                 AND cl_emp.is_deleted = 0

          DECLARE @V_hir_date  date
          SELECT @V_hir_date = vacemp.Hire_Date
           FROM CapsPay.Vacation_Accrual_Employee vacemp
		   WHERE vacemp.eor_employee_id=@P_Eor_Employee_Id_To
		          AND vacemp.Is_Deleted=0


           UPDATE  vacemp
	    SET vacemp.Is_Deleted=1
           FROM CapsPay.Vacation_Accrual_Employee vacemp
		   WHERE vacemp.eor_employee_id=@P_Eor_Employee_Id_To
		          AND vacemp.Is_Deleted=0

	    UPDATE  vacemp
	    SET vacemp.eor_employee_id=@P_Eor_Employee_Id_To,
		 vacemp.Hire_Date = @V_hir_date
           FROM CapsPay.Vacation_Accrual_Employee vacemp
		   where vacemp.eor_employee_id=@V_Eor_Employee_Id_From
		          AND vacemp.Is_Deleted=0

			
                     
          UPDATE tch
          SET    tch.Eor_employee_id = @P_Eor_Employee_Id_To,
                 tch.Update_count = Tch.update_count + 1,
                 tch.Updated_on = GETDATE(),
                 tch.Updated_by = @P_User_Id
          FROM   Capspay.Tc_Timecard_Header tch
          WHERE  tch.eor_employee_id = @V_Eor_Employee_Id_From
                 AND Tch.is_deleted = 0

          UPDATE ps
          SET    ps.Eor_employee_id = @P_Eor_Employee_Id_To,
                 ps.Employee_type_id = ISNULL(@V_Employee_Type_Id,ps.Employee_type_id),
                 ps.Ssn = @V_Ssn,
                 ps.Eor_Loan_Out_Corp_Id = @V_Eor_Loan_Out_Corp_Id,
                 ps.Is_Pay_To_Agent = @V_Is_Pay_To_Agent,
                 ps.Agent_Id = @V_Agent_Id,
                 ps.Pay_Frequency = @V_Pay_Frequency,
                 ps.Last_Name = @V_Last_Name,
                 ps.First_Name = @V_First_Name,
                 ps.Middle_Initial = @V_Middle_Initial,
                 ps.Payee = @V_Payee,
                 ps.Eor_Employee_Address_Res_Id = @V_Eor_Employee_Address_Res_Id,
                 ps.Eor_Employee_Address_Mail_Id = @V_Eor_Employee_Address_Mail_Id,
                 ps.Eor_Employee_W4_Fed_Id = @V_Eor_Employee_W4_Fed_Id,
                 ps.Update_count = Ps.update_count + 1,
                 ps.Updated_on = GETDATE(),
                 ps.Updated_by = @P_User_Id
          FROM   Capspay.Ps_Pay_Sheet ps
          WHERE  ps.eor_employee_id = @V_Eor_Employee_Id_From
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END

GO 
