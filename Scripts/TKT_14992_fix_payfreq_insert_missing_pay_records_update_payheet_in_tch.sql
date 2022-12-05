
UPDATE CapsPay.Tc_Timecard_Header 
SET Pay_Freq = 'W'
WHERE Timecard_Header_Id IN (9167098)
GO

----------------------------------------------
EXEC [CapsPay].[usp_gtn_insert_pay_sheet] 981479 ,'2022-12-05',30819   
GO

----------------------------------------------
Declare @paysheetid INT 

-- declare a cursor
DECLARE insert_cursor CURSOR FOR 
SELECT DISTINCT Pay_Sheet_Id AS paysheetid FROM CapsPay.Ps_Pay_Sheet 
WHERE Invoice_Group_Id IN  (981479)
AND is_deleted = 0

-- open cursor and fetch first row into variables
OPEN insert_cursor
FETCH NEXT FROM insert_cursor 
INTO @paysheetid

-- check for a new row
WHILE (@@FETCH_STATUS=0)
BEGIN
-- do complex operation here

DECLARE
            @Bank_Id TINYINT
           ,@Ps_Payment_Void_From_Id BIGINT
           ,@Ps_Payment_Reissue_From_Id BIGINT
           ,@Payment_Type VARCHAR(1) = 'C'
           ,@Is_Sep_Expense BIT = 0
           ,@Payment_Status VARCHAR(1)
           ,@Payment_Number smallint = 1
           ,@Amount decimal(18,2) = 0.0
           ,@Check_Number int  = 0
           ,@Bank_Name varchar(45) = ''
           ,@Bank_Route varchar(15) = ''
           ,@Acct_Type varchar(10) = ''
           ,@Bank_Acct varchar(20) = ''
           ,@Limit_Amount decimal(16,2) =0.00
           ,@Memo_Line varchar(80)
           ,@Is_Deleted bit = 0
           ,@Update_Count int = 0
           ,@Created_On datetime = GETDATE()
           ,@Cleared_Datetime datetime
           ,@Updated_On datetime = GETDATE()
           ,@Updated_By int = 30819
           ,@Timecard_Header_Void_Id bigint
           ,@Is_Sent_To_Bank bit = 0
           ,@Dd_Batch_Num int

INSERT INTO [CapsPay].[Ps_Payment]
           ([Pay_Sheet_Id]
           ,[Bank_Id]
           ,[Ps_Payment_Void_From_Id]
           ,[Ps_Payment_Reissue_From_Id]
           ,[Payment_Type]
           ,[Is_Sep_Expense]
           ,[Payment_Status]
           ,[Payment_Number]
           ,[Amount]
           ,[Check_Number]
           ,[Bank_Name]
           ,[Bank_Route]
           ,[Acct_Type]
           ,[Bank_Acct]
           ,[Limit_Amount]
           ,[Memo_Line]
           ,[Is_Deleted]
           ,[Update_Count]
           ,[Created_On]
           ,[Cleared_Datetime]
           ,[Updated_On]
           ,[Updated_By]
           ,[Timecard_Header_Void_Id]
           ,[Is_Sent_To_Bank]
           ,[Dd_Batch_Num])
--SELECT @paysheetid
           SELECT
           top 1
            ps.Pay_Sheet_Id
           ,@Bank_Id
           ,@Ps_Payment_Void_From_Id
           ,@Ps_Payment_Reissue_From_Id
           ,@Payment_Type
           ,@Is_Sep_Expense
           ,@Payment_Status
           ,@Payment_Number
           ,@Amount
           ,@Check_Number
           ,@Bank_Name
           ,@Bank_Route
           ,@Acct_Type
           ,@Bank_Acct
           ,@Limit_Amount
           ,@Memo_Line
           ,@Is_Deleted
           ,@Update_Count
           ,@Created_On
           ,@Cleared_Datetime
           ,@Updated_On
           ,@Updated_By
           ,@Timecard_Header_Void_Id
           ,@Is_Sent_To_Bank
           ,@Dd_Batch_Num
        FROM capspay.ps_pay_sheet ps
        Where ps.is_deleted = 0
		AND ps.pay_sheet_id = @paysheetid	


-- get next available row into variables
FETCH NEXT FROM insert_cursor
INTO @paysheetid
END

CLOSE insert_cursor
Deallocate insert_cursor
GO
-----------------------------------------------------
UPDATE tch
SET tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
--SELECT DISTINCT tch.Pay_Sheet_Id , ps.Pay_Sheet_Id
FROM capspay.ps_eor_tax tax(NOLOCK)
     JOIN capspay.pr_tax_type tt(NOLOCK) ON tax.tax_type_id = tt.tax_type_id
     JOIN capspay.tc_timecard_header tch(NOLOCK) ON tax.timecard_header_id = tch.timecard_header_id
                                                    AND tch.is_deleted = 0
                                                    AND (tch.batch_id IN (1389212  ))
     JOIN capspay.eo_eor_employee ee(NOLOCK) ON tch.eor_employee_id = ee.eor_employee_id
                                                AND ee.is_deleted = 0
     JOIN capspay.eo_eor_employee_master eem(NOLOCK) ON ee.eor_employee_master_id = eem.eor_employee_master_id
                                                        AND eem.is_deleted = 0
     INNER JOIN capspay.ps_pay_sheet ps(NOLOCK) ON ps.Eor_Employee_Id = tch.Eor_Employee_Id 
												AND ps.Invoice_Group_Id = 981479         
                                                 AND ps.is_deleted = 0
     LEFT JOIN capspay.ps_payment chk(NOLOCK) ON ps.pay_sheet_id = chk.pay_sheet_id
                                                 AND chk.is_deleted = 0
WHERE tt.description LIKE '%New York Assessment Tax%'
AND tch.Pay_Sheet_Id <> ps.Pay_Sheet_Id
GO


GO

-------------------------------------------------------------------

DECLARE @RC INT;
DECLARE @P_Invoice_Group_Id bigint=  981479       ;
DECLARE @P_Is_Finalize bit=0;
DECLARE @P_User_Id int;
DECLARE @P_Return_Code int;
DECLARE @P_Error_Message varchar(255);
DECLARE @P_Is_Check_Printing int=0;
DECLARE @P_IsAdjust_Taxes_Billing int=0;
DECLARE @P_Net_Pay decimal(16,2)=0

update capspay.pr_invoice_messages set is_deleted = 1 where invoice_group_id = @P_invoice_group_id and severity = 'E' AND is_deleted = 0;


UPDATE capspay.pr_invoice_group set net_amount = ISNULL(@P_Net_Pay, net_amount) WHERE invoice_group_id = @P_Invoice_Group_Id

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
----------------------------------------------
