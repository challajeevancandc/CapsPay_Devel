CREATE PROCEDURE CapsPay.usp_ar_add_payment_record
(
	@P_Invoice_ID       BIGINT,
	@P_Amount			DECIMAL(18, 2),
	@P_Notes			VARCHAR(80),
	@P_User_Id          INT
)
AS
BEGIN
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
DECLARE @P_Invoice_Payment_Batch_Id BIGINT;

INSERT INTO [CapsPay].[Pr_Invoice_Payment_Batch]
           ([Bank_Id]
           ,[Batch_Processed_On]
           ,[Batch_Sent_On]
           ,[Total_Invoices_Paid]
           ,[Total_Invoices_Sent]
           ,[Batch_Total]
           ,[Sent_Total]
           ,[Batch_File_Name]
           ,[Is_Prenote]
           ,[Is_EMail_Sent_To_CNC]
           ,[Batch_Data]
           ,[Is_Deleted]
           ,[Update_Count]
           ,[Created_On]
           ,[Updated_On]
           ,[Updated_By])
     VALUES
           (NULL
           ,GETDATE()
           ,NULL
           ,1
           ,1
           ,@P_Amount
           ,@p_Amount
           ,''
           ,0
           ,0
           ,''
           ,0
           ,0
           ,GETDATE()
           ,GETDATE()
           ,@P_User_Id)

SET @P_Invoice_Payment_Batch_Id = SCOPE_IDENTITY();


INSERT INTO [CapsPay].[Pr_Invoice_Payment]
           ([Invoice_Id]
           ,[Individual_Id_Number]
           ,[Individual_Name]
           ,[Payment_Processed_On]
           ,[Amount]
           ,[Invoice_Payment_Batch_Id]
           ,[Is_Sent_To_Bank]
           ,[Is_EMail_Sent_To_Client]
           ,[Payment_Type]
           ,[Payment_Status]
           ,[Payment_Number]
           ,[Bank_Name]
           ,[Bank_Route]
           ,[Bank_Acct]
           ,[Acct_Type]
           ,[Is_Deleted]
           ,[Update_Count]
           ,[Created_On]
           ,[Cleared_Datetime]
           ,[Updated_On]
           ,[Updated_By]
           ,[Addenda_Data]
           ,[ACH_Debit_Consolidate_To_One_Transaction]
           ,[Transaction_Code])
     VALUES
           (@P_Invoice_ID
           ,''
           ,''
           ,GETDATE()
           ,@P_Amount
           ,@P_Invoice_Payment_Batch_Id
           ,0
           ,0
           ,''
           ,''
           ,1
           ,''
           ,''
           ,''
           ,''
           ,0
           ,0
           ,GETDATE()
           ,NULL
           ,GETDATE()
           ,@P_User_Id
           ,@P_Notes
           ,0
           ,'');
END

