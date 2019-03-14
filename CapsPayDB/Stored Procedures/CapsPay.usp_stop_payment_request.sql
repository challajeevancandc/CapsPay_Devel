SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO 
CREATE PROCEDURE CapsPay.usp_stop_payment_request
(
@P_Check_Number  INT,
@P_Stop_Payment_Action_Type VARCHAR(1),
@P_User_Id  INT
)
AS
BEGIN
	INSERT INTO [CapsPay].[Ps_Stop_Payment_Detail] (Check_Number, Request_Date, Stop_Payment_Action_Type, Created_On, Created_By, Updated_On, Updated_By, Update_Count, Is_Deleted)
	VALUES (@P_Check_Number, GETDATE(), @P_Stop_Payment_Action_Type, GETDATE(), @P_User_Id, GETDATE(), @P_User_Id, 0, 0);
END
