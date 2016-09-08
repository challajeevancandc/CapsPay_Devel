SET Quoted_identifier ON

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[usp_adjustment_wage_move_timecards] (@P_Original_Pay_Sheet_Id BIGINT,
                                                                @P_User_Id               INT,
                                                                @P_Batch_Notes           VARCHAR(255),
                                                                @P_Customer_Notes        VARCHAR(255),
                                                                @P_Eor_Employee_Id_To    INT)
AS
    SET Nocount ON;

  BEGIN
      BEGIN Try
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
          DECLARE @V_Eor_Employee_W4_Fed_Id INT

          SELECT @V_Last_Name = Emp_m.last_name,
                 @V_First_Name = Emp_m.first_name,
                 @V_Middle_Initial = emp_m.middle_initial,
                 @V_Payee = concat(emp_m.first_name, ' ', emp_m.middle_initial, ' ', emp_m.last_name),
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
                 @V_Pay_Frequency = emp.pay_frequency
          FROM   Capspay.Eo_Eor_Employee emp
          WHERE  Emp.eor_employee_id = @P_Eor_Employee_Id_To
                 AND Emp.is_deleted = 0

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
          FROM   Capspay.Eo_Eor_Employee_W4_Fed
          WHERE  eor_employee_id = @P_Eor_Employee_Id_To
                 AND is_deleted = 0
                 AND is_latest = 1

          UPDATE Cl_emp
          SET    Cl_emp.First_name = @V_First_Name,
                 Cl_emp.Last_name = @V_Last_Name,
                 Cl_emp.Ssn = @V_Ssn,
                 Cl_emp.Email = @V_Email,
                 Cl_emp.Update_count = cl_emp.update_count + 1,
                 Cl_emp.Updated_on = GETDATE(),
                 Cl_emp.Updated_by = @P_User_Id,
			  cl_emp.Eor_Employee_Id=@P_Eor_Employee_Id_To
          FROM   Capspay.Em_Employee cl_emp
          WHERE  Cl_emp.eor_employee_id = @V_Eor_Employee_Id_From
                 AND Cl_emp.is_deleted = 0

          UPDATE Tch
          SET    Tch.Eor_employee_id = @P_Eor_Employee_Id_To,
                 Tch.Update_count = Tch.update_count + 1,
                 Tch.Updated_on = GETDATE(),
                 Tch.Updated_by = @P_User_Id
          FROM   Capspay.Tc_Timecard_Header tch
          WHERE  Tch.eor_employee_id = @V_Eor_Employee_Id_From
                 AND Tch.is_deleted = 0

          UPDATE Ps
          SET    Ps.Eor_employee_id = @P_Eor_Employee_Id_To,
                 Ps.Employee_type_id = @V_Employee_Type_Id,
                 Ps.Ssn = @V_Ssn,
                 Ps.Eor_Loan_Out_Corp_Id = @V_Eor_Loan_Out_Corp_Id,
                 Ps.Is_Pay_To_Agent = @V_Is_Pay_To_Agent,
                 Ps.Agent_Id = @V_Agent_Id,
                 Ps.Pay_Frequency = @V_Pay_Frequency,
                 Ps.Last_Name = @V_Last_Name,
                 Ps.First_Name = @V_First_Name,
                 Ps.Middle_Initial = @V_Middle_Initial,
                 Ps.Payee = @V_Payee,
                 Ps.Eor_Employee_Address_Res_Id = @V_Eor_Employee_Address_Res_Id,
                 Ps.Eor_Employee_Address_Mail_Id = @V_Eor_Employee_Address_Mail_Id,
                 Ps.Eor_Employee_W4_Fed_Id = @V_Eor_Employee_W4_Fed_Id,
                 Ps.Update_count = Ps.update_count + 1,
                 Ps.Updated_on = GETDATE(),
                 Ps.Updated_by = @P_User_Id
          FROM   Capspay.Ps_Pay_Sheet Ps
          WHERE  Ps.eor_employee_id = @V_Eor_Employee_Id_From
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

Go 
