


-- NET 
UPDATE capspay.ps_pay_sheet set net_amount = 0.00, updated_by = 30819, updated_on = getdate() where pay_sheet_id in (10727464); 

UPDATE capspay.ps_payment     set   amount = 0.00, updated_by = 30819, updated_on = getdate() where ps_payment_id in (17312907); 


DECLARE @RC INT;
DECLARE @P_Invoice_Group_Id bigint=    	1011866 ;
DECLARE @P_Is_Finalize bit=0;
DECLARE @P_User_Id int;
DECLARE @P_Return_Code int;
DECLARE @P_Error_Message varchar(255);
DECLARE @P_Is_Check_Printing int=0;
DECLARE @P_IsAdjust_Taxes_Billing int=0;
DECLARE @P_Net_Pay decimal(16,2);

EXECUTE @RC = [CapsPay].[usp_update_invoice_total] 
    @P_Invoice_Group_Id
 
EXECUTE @RC = [CapsPay].[usp_post_gtn_by_invg] 
   @P_Invoice_Group_Id
  ,@P_Is_Finalize
  ,@P_User_Id
  ,@P_Return_Code OUTPUT
  ,@P_Error_Message OUTPUT
  ,@P_Is_Check_Printing
  ,@P_IsAdjust_Taxes_Billing

GO
