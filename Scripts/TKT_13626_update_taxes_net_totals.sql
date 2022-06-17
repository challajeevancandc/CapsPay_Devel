-- ERNEST
--FICA
UPDATE capspay.ps_eor_tax SET amount = 144.21 , updated_by = 30819, updated_on = GETDATE() WHERE ps_eor_tax_id in (188575977);
--SDI
UPDATE capspay.ps_eor_tax SET amount =  33.72, updated_by = 30819, updated_on = GETDATE() WHERE ps_eor_tax_id in (188575979);
--SIT
UPDATE capspay.ps_eor_tax SET amount =  314.78, updated_by = 30819, updated_on = GETDATE() WHERE ps_eor_tax_id in (188575948);

-- LADERA
-- FICA
UPDATE capspay.ps_eor_tax SET amount =  29.42, updated_by = 30819, updated_on = GETDATE() WHERE ps_eor_tax_id in (188576049);
--MED
UPDATE capspay.ps_eor_tax SET amount =  6.89, updated_by = 30819, updated_on = GETDATE() WHERE ps_eor_tax_id in (188576051);
--FIT
UPDATE capspay.ps_eor_tax SET amount =  134.48, updated_by = 30819, updated_on = GETDATE() WHERE ps_eor_tax_id in (188576038);
--SIT
UPDATE capspay.ps_eor_tax SET amount =  17.59, updated_by = 30819, updated_on = GETDATE() WHERE ps_eor_tax_id in (188576032);
--SDI
UPDATE capspay.ps_eor_tax SET amount =  5.7, updated_by = 30819, updated_on = GETDATE() WHERE ps_eor_tax_id in (188576055);

--VICTOR
--FIT
UPDATE capspay.ps_eor_tax SET amount =  98.82, updated_by = 30819, updated_on = GETDATE() WHERE ps_eor_tax_id in (188576014);
--FICA
UPDATE capspay.ps_eor_tax SET amount =  62.25, updated_by = 30819, updated_on = GETDATE() WHERE ps_eor_tax_id in (188576013);
--Med
UPDATE capspay.ps_eor_tax SET amount =  14.56, updated_by = 30819, updated_on = GETDATE() WHERE ps_eor_tax_id in (188576015);
-- SIT
UPDATE capspay.ps_eor_tax SET amount =  35.95, updated_by = 30819, updated_on = GETDATE() WHERE ps_eor_tax_id in (188576020);

UPDATE capspay.ps_eor_tax SET amount =  12.05, updated_by = 30819, updated_on = GETDATE() WHERE ps_eor_tax_id in (188576019);



UPDATE capspay.tc_timecard_gross
SET pay_type_id = 1807
WHERE Timecard_Gross_Id IN (104629711 ,104629713)


DECLARE @RC INT;
DECLARE @P_Invoice_Group_Id bigint=939402;
DECLARE @P_Is_Finalize bit=0;
DECLARE @P_User_Id int;
DECLARE @P_Return_Code int;
DECLARE @P_Error_Message varchar(255);
DECLARE @P_Is_Check_Printing int=0;
DECLARE @P_IsAdjust_Taxes_Billing int=0;
DECLARE @P_Net_Pay decimal(16,2);

-- update capspay.pr_invoice_messages set is_deleted = 1 where invoice_group_id = @P_invoice_group_id and severity = 'E' AND is_deleted = 0;

-- UPDATE capspay.pr_invoice_group set status = 'Processed', is_finalized = 1, finalized_date = GETDATE() where invoice_group_id = @P_invoice_group_id; -- Errored, Open, Processed, Running

-- UPDATE capspay.pr_invoice_group set net_amount = ISNULL(@P_Net_Pay, net_amount) WHERE invoice_group_id = @P_Invoice_Group_Id

-- EXECUTE @RC = [CapsPay].[usp_gtn_check_payment_net] 
--    @P_Invoice_Group_Id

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

select @P_error_message
GO

   	