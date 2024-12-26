CREATE TABLE [CapsPay].[Pr_Invoice_Payment]
(
[Invoice_Payment_Id] [bigint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Invoice_Id] [bigint] NOT NULL,
[Individual_Id_Number] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Individual_Name] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Payment_Processed_On] [datetime] NULL,
[Amount] [decimal] (18, 2) NOT NULL CONSTRAINT [DF__Pr_Invoic__Amoun__5C3C70B7] DEFAULT ((0)),
[Invoice_Payment_Batch_Id] [bigint] NULL,
[Is_Sent_To_Bank] [bit] NOT NULL CONSTRAINT [Pr_Invoice_Payment_Is_Sent_To_Bank] DEFAULT ((0)),
[Is_EMail_Sent_To_Client] [bit] NOT NULL CONSTRAINT [Pr_Invoice_Payment_Is_EMail_Sent_To_Clent] DEFAULT ((0)),
[Payment_Type] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [Pr_Invoice_Payment_Payment_Type] DEFAULT (''),
[Payment_Status] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [Pr_Invoice_Payment_Payment_Status] DEFAULT (''),
[Payment_Number] [smallint] NOT NULL CONSTRAINT [Pr_Invoice_Payment_Payment_Number] DEFAULT ((0)),
[Bank_Name] [varchar] (78) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [Pr_Invoice_Payment_Bank_Name] DEFAULT (''),
[Bank_Route] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [Pr_Invoice_Payment_Bank_Route] DEFAULT (''),
[Bank_Acct] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [Pr_Invoice_Payment_Bank_Acct] DEFAULT (''),
[Acct_Type] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [Pr_Invoice_Payment_Acct_Type] DEFAULT ('C'),
[Is_Deleted] [bit] NOT NULL CONSTRAINT [Pr_Invoice_Payment_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NOT NULL CONSTRAINT [Pr_Invoice_Payment_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NOT NULL CONSTRAINT [Pr_Invoice_Payment_Created_On] DEFAULT (getdate()),
[Cleared_Datetime] [datetime] NULL,
[Updated_On] [datetime] NOT NULL CONSTRAINT [Pr_Invoice_Payment_Updated_On] DEFAULT (getdate()),
[Updated_By] [int] NULL,
[Addenda_Data] [varchar] (80) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [Pr_Invoice_Payment_Addenda_Data] DEFAULT (''),
[ACH_Debit_Consolidate_To_One_Transaction] [bit] NOT NULL CONSTRAINT [Pr_Invoice_Payment_ACH_Debit_Consolidate_To_One_Transaction] DEFAULT ((0)),
[Transaction_Code] [char] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [Pr_Invoice_Payment_Transaction_Code] DEFAULT ('')
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Pr_Invoice_Payment] ADD CONSTRAINT [PK_Pr_Invoice_Payment] PRIMARY KEY CLUSTERED  ([Invoice_Payment_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Payment_Invoice_Payment_Batch_Id_Is_Deleted_Payment_Processed_On] ON [CapsPay].[Pr_Invoice_Payment] ([Invoice_Payment_Batch_Id], [Is_Deleted],[Payment_Processed_On]) INCLUDE ([Invoice_Id], [Individual_Id_Number], [Individual_Name], [Amount], [Bank_Name], [Bank_Route], [Bank_Acct], [Acct_Type], [Addenda_Data], [ACH_Debit_Consolidate_To_One_Transaction]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Payment_Invoice_Payment_Batch_Id_Is_Deleted_ACH_Debit_Consolidate_To_One_Transaction] ON [CapsPay].[Pr_Invoice_Payment] ([Invoice_Payment_Batch_Id], [Is_Deleted], [ACH_Debit_Consolidate_To_One_Transaction]) INCLUDE ([Invoice_Id], [Individual_Id_Number], [Individual_Name], [Payment_Processed_On], [Amount], [Bank_Name], [Bank_Route], [Bank_Acct], [Acct_Type], [Addenda_Data], [Transaction_Code]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Payment_Invoice_Id_Is_Deleted] ON [CapsPay].[Pr_Invoice_Payment] ([Invoice_Id], [Is_Deleted]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Payment_Invoice_Payment_Batch_Id_Is_Deleted] ON [CapsPay].[Pr_Invoice_Payment] ([Invoice_Payment_Batch_Id], [Is_Deleted]) INCLUDE ([Invoice_Id], [Amount]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Payment_Is_Deleted] ON [CapsPay].[Pr_Invoice_Payment] ([Is_Deleted]) INCLUDE ([Invoice_Id], [Invoice_Payment_Batch_Id], [Bank_Acct], [Amount]) ON [PRIMARY]
GO