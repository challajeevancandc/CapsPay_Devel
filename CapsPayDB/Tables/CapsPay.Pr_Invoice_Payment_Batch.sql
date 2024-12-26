CREATE TABLE [CapsPay].[Pr_Invoice_Payment_Batch]
(
[Invoice_Payment_Batch_Id] [bigint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Bank_Id] [int] NULL,
[Batch_Processed_On] [datetime] NULL,
[Batch_Sent_On] [datetime] NULL,
[Total_Invoices_Paid] [int] NOT NULL CONSTRAINT [Pr_Invoice_Payment_Batch_Total_Invoices_Paid] DEFAULT ((0)),
[Total_Invoices_Sent] [int] NOT NULL CONSTRAINT [Pr_Invoice_Payment_Batch_Total_Invoices_Sent] DEFAULT ((0)),
[Batch_Total] [decimal] (18, 2) NOT NULL CONSTRAINT [Pr_Invoice_Payment_Batch_Batch_Total] DEFAULT ((0)),
[Sent_Total] [decimal] (18, 2) NOT NULL CONSTRAINT [Pr_Invoice_Payment_Batch_Sent_Total] DEFAULT ((0)),
[Batch_File_Name] [varchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [Pr_Invoice_Payment_Batch_Batch_File_Name] DEFAULT (''),
[Is_Prenote] [bit] NOT NULL CONSTRAINT [Pr_Invoice_Payment_Batch_Is_Prenote] DEFAULT ((0)),
[Is_EMail_Sent_To_CNC] [bit] NOT NULL CONSTRAINT [Pr_Invoice_Payment_Batch_Is_EMail_Sent_To_CNC] DEFAULT ((0)),
[Batch_Data] [varchar] (MAX) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NOT NULL CONSTRAINT [Pr_Invoice_Payment_Batch_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NOT NULL CONSTRAINT [Pr_Invoice_Payment_Batch_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NOT NULL CONSTRAINT [Pr_Invoice_Payment_Batch_Created_On] DEFAULT (GETDATE()),
[Updated_On] [datetime] NOT NULL CONSTRAINT [Pr_Invoice_Payment_Batch_Updated_On] DEFAULT (GETDATE()),
[Updated_By] [int] NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Pr_Invoice_Payment_Batch] ADD CONSTRAINT [PK_Pr_Invoice_Payment_Batch] PRIMARY KEY CLUSTERED  ([Invoice_Payment_Batch_Id]) ON [PRIMARY]
GO
GO
CREATE NONCLUSTERED INDEX ix_Pr_Invoice_Payment_Batch_Is_Deleted_Created_On ON CapsPay.Pr_Invoice_Payment_Batch ( Is_Deleted ASC  , Created_On ASC )   INCLUDE ( Batch_Processed_On)  ON [PRIMARY] 
GO