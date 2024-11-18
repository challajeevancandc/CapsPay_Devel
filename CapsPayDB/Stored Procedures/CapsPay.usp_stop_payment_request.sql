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
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	INSERT INTO [CapsPay].[Ps_Stop_Payment_Detail] (Check_Number, Request_Date, Stop_Payment_Action_Type, Created_On, Created_By, Updated_On, Updated_By, Update_Count, Is_Deleted)
	VALUES (@P_Check_Number, GETDATE(), @P_Stop_Payment_Action_Type, GETDATE(), @P_User_Id, GETDATE(), @P_User_Id, 0, 0);

    UPDATE spd
    SET    spd.Ps_Payment_Id = pp.ps_payment_id
    FROM   CapsPay.Ps_Stop_Payment_Detail spd
           JOIN CapsPay.Ps_Payment pp ON pp.check_number = spd.check_number
    WHERE  pp.payment_type = 'C'
           AND pp.is_deleted = 0
           AND spd.check_number = @P_Check_Number;    

    UPDATE chk
    SET    chk.Stop_Payment_Status_Id = sps.Stop_Payment_Status_Id
    FROM   CapsPay.Ps_Payment chk
	JOIN   CapsPay.Ps_Stop_Payment_status sps
		on sps.Stop_Status = 'SR'
    WHERE  chk.payment_type = 'C'
           AND chk.is_deleted = 0
           AND chk.check_number = @P_Check_Number;    

END
