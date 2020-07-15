declare @n_tc bigint = 7348472
INSERT INTO [CapsPay].[Tc_Timecard_Deduction]
           ([Timecard_Header_Id]
           ,[Deduction_Type_Id]
           ,[Eor_Employee_Deduction_Id]
           ,[Union_Contract_Deduction_Id]
           ,[Batch_Deduction_Id]
           ,[Eor_Employee_Garnishment_Id]
           ,[Eor_Employee_Minor_Trust_Fund_Id]
           ,[Client_Prod_Job_Num_Id]
           ,[Deduction_Date]
           ,[Amount]
           ,[Amount_Calculated_On]
           ,[Is_Not_Taken]
           ,[Is_One_Time_Deduction]
           ,[Is_Zero_Net]
           ,[Calc_By]
           ,[Calc_Rate]
           ,[Pr_Vendor_Id]
           ,[Tk1_Val]
           ,[Tk2_Val]
           ,[Tk3_Val]
           ,[Tk4_Val]
           ,[Tk5_Val]
           ,[Tk6_Val]
           ,[Tk7_Val]
           ,[Tk8_Val]
           ,[Tk9_Val]
           ,[Tk10_Val]
           ,[Note]
           ,[Is_Deleted]
           ,[Update_Count]
           ,[Created_On]
           ,[Updated_On]
           ,[Updated_By]
           ,[Is_Split])
SELECT
@n_tc
           ,[Deduction_Type_Id]
           ,[Eor_Employee_Deduction_Id]
           ,[Union_Contract_Deduction_Id]
           ,[Batch_Deduction_Id]
           ,[Eor_Employee_Garnishment_Id]
           ,[Eor_Employee_Minor_Trust_Fund_Id]
           ,ded.[Client_Prod_Job_Num_Id]
           ,ISNULL([Deduction_Date], '2020-04-27')
           ,-amount as [Amount]
           ,-[Amount_Calculated_On]
           ,0 as [Is_Not_Taken]
           ,1 as [Is_One_Time_Deduction]
           ,1 as [Is_Zero_Net]
           ,'F' AS [Calc_By]
           ,-[Calc_Rate]
           ,NULL AS [Pr_Vendor_Id]
           ,'' as [Tk1_Val]
           ,'' as [Tk2_Val]
           ,'' as [Tk3_Val]
           ,'' as [Tk4_Val]
           ,'' as [Tk5_Val]
           ,'' as [Tk6_Val]
           ,'' as [Tk7_Val]
           ,'' as [Tk8_Val]
           ,'' as [Tk9_Val]
           ,'' as [Tk10_Val]
           ,'' as [Note]
           ,0 as [Is_Deleted]
           ,0
           ,GETDATE()
           ,GETDATE()
           ,707
           ,0 as [Is_Split]
from capspay.tc_timecard_deduction ded where timecard_deduction_id = 8990602;



UPDATE CapsPay.ps_deduction
SET is_deleted = 1,
	updated_by = 707,
	updated_on = GETDATE()
WHERE ps_deduction_id in (427539);


DECLARE @RC int;
DECLARE @P_Invoice_Group_Id bigint=  733054;

update capspay.pr_invoice_messages set is_deleted = 1 where invoice_group_id = @P_invoice_group_id and severity = 'E' AND is_deleted = 0;

UPDATE capspay.pr_invoice_group set status = 'Processed' where invoice_group_id = @P_invoice_group_id; -- Errored, Open, Processed, Running


EXECUTE @RC = [CapsPay].[usp_gtn_check_payment_net] 
   @P_Invoice_Group_Id

EXECUTE @RC = [CapsPay].[usp_update_invoice_total] 
   @P_Invoice_Group_Id
GO


