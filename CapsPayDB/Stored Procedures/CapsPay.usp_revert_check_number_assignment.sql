CREATE PROCEDURE [CapsPay].[usp_revert_check_number_assignment]
    (
        @P_Invoice_Group_Id BIGINT ,
        @P_User_Id INT
    )
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

        UPDATE pp
        SET    pp.Check_Number = NULL ,
               pp.Updated_On = GETDATE() ,
               pp.Updated_By = @P_User_Id
        FROM   CapsPay.Pr_Invoice_Group ig
               JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
                                               AND ps.Is_Deleted = 0
               JOIN CapsPay.Ps_Payment pp ON pp.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                             AND pp.Is_Deleted = 0
        WHERE  ig.Invoice_Group_Id = @P_Invoice_Group_Id;



        UPDATE ps
        SET    ps.Check_Number = NULL ,
			   ps.Expense_Check_Number = NULL,
               ps.Updated_On = GETDATE() ,
               ps.Updated_By = @P_User_Id
        FROM   CapsPay.Pr_Invoice_Group ig
               JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
                                               AND ps.Is_Deleted = 0
        WHERE  ig.Invoice_Group_Id = @P_Invoice_Group_Id;


        UPDATE ig
        SET    ig.Is_Checks_Printed = 0 ,
               ig.Checks_Printed_On = NULL ,
               ig.Updated_On = GETDATE() ,
               ig.Updated_By = @P_User_Id,
			   ig.Is_Check_Numbers_Assigned = 0
        FROM   CapsPay.Pr_Invoice_Group ig
        WHERE  ig.Invoice_Group_Id = @P_Invoice_Group_Id;

		DELETE FROM CapsPay.Aa_Bank_Check_Num_Audit WHERE Invoice_Group_Id=@P_Invoice_Group_Id;

    END;

	