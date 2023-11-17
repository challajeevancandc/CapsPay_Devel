CREATE TABLE [CapsPay].[Ps_Payment_History]
(
[Ps_Payment_History_Id] [BIGINT] NOT NULL IDENTITY(2826997, 1) NOT FOR REPLICATION,
[Ps_Payment_Id] [BIGINT] NOT NULL,
[Pay_Sheet_Id] [BIGINT] NULL,
[Bank_Id] [TINYINT] NULL,
[Ps_Payment_Void_From_Id] [BIGINT] NULL,
[Ps_Payment_Reissue_From_Id] [BIGINT] NULL,
[Payment_Type] [VARCHAR] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Sep_Expense] [BIT] NULL DEFAULT ((0)),
[Payment_Status] [VARCHAR] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Payment_Number] [SMALLINT] NULL DEFAULT ((0)),
[Amount] [DECIMAL] (18, 2) NULL,
[Check_Number] [INT] NULL,
[Bank_Name] [VARCHAR] (78) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Bank_Route] [VARCHAR] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Acct_Type] [VARCHAR] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Bank_Acct] [VARCHAR] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Limit_Amount] [DECIMAL] (18, 2) NULL DEFAULT ((0.00)),
[Memo_Line] [VARCHAR] (80) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [BIT] NULL,
[Update_Count] [INT] NULL ,
[Created_On] [DATETIME] NULL,
[Cleared_Datetime] [DATETIME] NULL,
[Updated_On] [DATETIME] NULL,
[Updated_By] [INT] NULL,
[Timecard_Header_Void_Id] [BIGINT] NULL,
[Is_Sent_To_Bank] [BIT] NOT NULL,
[Dd_Batch_Num] [INT] NULL,
[Stop_Payment_Status_Id] [INT] NULL,
[Payment_Status_Id] [INT] NULL,
[Sent_To_Bank_On] [DATETIME] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Ps_Payment_History] ADD CONSTRAINT [PK_Ps_Payment_History] PRIMARY KEY CLUSTERED  ([Ps_Payment_History_Id]) ON [PRIMARY]
GO

