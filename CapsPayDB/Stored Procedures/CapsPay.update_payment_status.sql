CREATE PROCEDURE CapsPay.update_payment_status
(@check_number BIGINT)
AS
BEGIN	
UPDATE pp
SET    pp.Cleared_Datetime = GETDATE(),
       pp.Payment_Status = 'C'
FROM   CapsPay.Ps_Payment pp
       JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = pp.pay_sheet_id
                                       AND ps.is_deleted = 0
WHERE  ps.Check_Number = @check_number
       AND pp.is_deleted = 0
END