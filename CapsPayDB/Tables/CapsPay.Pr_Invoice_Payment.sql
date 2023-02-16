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
