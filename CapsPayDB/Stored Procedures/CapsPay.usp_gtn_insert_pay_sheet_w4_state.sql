SET ANSI_NULLS ON;

GO

SET QUOTED_IDENTIFIER ON;

GO

CREATE PROCEDURE [CapsPay].[usp_gtn_insert_pay_sheet_w4_state]
  -- Add the parameters for the stored procedure here
    @P_Invoice_Group_Id BIGINT,
    @P_Pay_Date DATE,
    @P_User_Id INT
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
			 
        INSERT  CapsPay.Eo_Eor_Employee_Pay_Sheet_W4_State
                ( eor_employee_w4_state_id,
                  pay_sheet_id,
                  eor_employee_id,
                  state,
                  effective_date,
                  internal_param_name,
                  value,
                  Is_Deleted,
				  Is_Current_State_W4,
				  Exempt_Expiry_Date
                )
                SELECT  estate.eor_employee_w4_state_id,
                        sheet.pay_sheet_id,
                        sheet.eor_employee_id,
                        estate.state,
                        estate.Effective_Date,
                        estate.internal_param_name,
                        estate.value,
                        0,
						estate.Is_Current_State_W4,
						estate.Exempt_Expiry_Date
                FROM    Capspay.Pr_Invoice_Group ig
                        INNER JOIN Capspay.Ps_Pay_Sheet sheet ON sheet.invoice_group_id = ig.invoice_group_id
                        INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                        INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                        INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                              AND tch.eor_employee_id = sheet.eor_employee_id
                        LEFT JOIN Capspay.Eo_Eor_Employee_W4_State estate ON estate.eor_employee_id = sheet.eor_employee_id
                                                              AND estate.is_deleted = 0
                WHERE   ig.is_deleted = 0
                        AND sheet.is_deleted = 0
                        AND inv.is_deleted = 0
                        AND pb.is_deleted = 0
                        AND tch.is_deleted = 0
                        AND ig.invoice_group_id = @P_Invoice_Group_Id; 

        UPDATE  ps
        SET     ps.State_W4_Effective_Date = w4ps.Effective_Date
        FROM    CapsPay.Ps_Pay_Sheet ps
                JOIN CapsPay.Eo_Eor_Employee_Pay_Sheet_W4_State w4ps ON w4ps.Pay_sheet_id = ps.Pay_Sheet_Id
                                                              AND w4ps.Is_Deleted = 0
        WHERE   ps.Invoice_Group_Id = @P_Invoice_Group_Id;

    END;