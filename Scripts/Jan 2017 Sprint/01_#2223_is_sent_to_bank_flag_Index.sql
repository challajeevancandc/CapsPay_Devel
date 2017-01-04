ALTER TABLE CapsPay.Ps_Payment ADD Is_Sent_To_Bank BIT NOT NULL DEFAULT 0
GO

CREATE NONCLUSTERED INDEX IX_Ps_Payment_Payment_Type_Bank_Id_Is_Deleted_Cleared_Datetime_Is_Sent_To_Bank
ON [CapsPay].[Ps_Payment] ([Payment_Type],[Bank_Id],[Is_Deleted],[Cleared_Datetime],[Is_Sent_To_Bank])
INCLUDE ([Pay_Sheet_Id],[Payment_Status],[Amount],[Check_Number]) 
GO


CREATE NONCLUSTERED INDEX IX_Ps_Payment_Payment_Type_Is_Deleted_Cleared_Datetime_Is_Sent_To_Bank
ON [CapsPay].[Ps_Payment] ([Payment_Type],[Is_Deleted],[Cleared_Datetime],[Is_Sent_To_Bank])
INCLUDE ([Pay_Sheet_Id],[Payment_Status])
GO

CREATE NONCLUSTERED INDEX IX_Ps_Payment_Pay_Sheet_Id ON CapsPay.Ps_Payment (  Pay_Sheet_Id ASC  )   INCLUDE ( Acct_Type , Amount , Bank_Acct , Bank_Id , Bank_Name , Bank_Route , Check_Number , Cleared_Datetime , Created_On , Is_Deleted , Is_Sep_Expense , Limit_Amount , Memo_Line , Payment_Number , Payment_Status , Payment_Type , Ps_Payment_Id , Ps_Payment_Reissue_From_Id , Ps_Payment_Void_From_Id , Update_Count , Updated_By , Updated_On,Is_Sent_To_Bank )  With Drop_Existing 
GO