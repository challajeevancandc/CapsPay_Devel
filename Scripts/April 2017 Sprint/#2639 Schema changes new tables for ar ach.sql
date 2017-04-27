SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO


IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_SCHEMA = 'CapsPay' AND TABLE_NAME = 'Cl_Client_Bank')
BEGIN
		CREATE TABLE [CapsPay].[Cl_Client_Bank](
			[Client_Name] [varchar](100) NULL,
			[Am_Customer_Num] [varchar](15) NULL,
			[Credit_Terms] [nvarchar](255) NULL,
			[Bank_Route] [varchar](15) NULL,
			[Bank_Acct] [varchar](20) NULL,
			[Acct_Type] [varchar](10) NULL,
			[Comments] [nvarchar](255) NULL,
			[Client_Bank_Id] [bigint] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
			[Client_Id] [int] NULL,
			[Is_Deleted] [bit] NULL CONSTRAINT [DF_cl_client_bank_Is_Deleted]  DEFAULT ((0)),
			[Update_Count] [int] NULL CONSTRAINT [DF_cl_client_bank_Update_Count]  DEFAULT ((0)),
			[Created_On] [datetime] NULL,
			[Updated_On] [datetime] NULL,
			[Updated_By] [int] NULL,
			[Limit_Amount] [decimal](18, 2) NULL,
			[Prenote_Status] [varchar](2) NULL,
			[Prenote_Status_Date] [date] NULL,
			[Bank_Name] [varchar](45) NULL,
			[Is_Active] [bit] NULL CONSTRAINT [DF_cl_client_bank_Is_Active]  DEFAULT ((1)),
			[Sequence] [int] NULL,
		 CONSTRAINT [PK_cl_client_bank] PRIMARY KEY CLUSTERED 
		(
			[Client_Bank_Id] ASC
		)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
		) ON [PRIMARY]
END
GO

IF NOT EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' AND TABLE_NAME = 'Cl_Client' AND COLUMN_NAME = 'ACH_Debit_Consolidate_To_One_Transaction')
	ALTER TABLE [CapsPay].[Cl_Client] ADD	[ACH_Debit_Consolidate_To_One_Transaction] [bit] NOT NULL CONSTRAINT [cl_client_ACH_Debit_Consolidate_To_One_Transaction]  DEFAULT ((0))

IF NOT EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' AND TABLE_NAME = 'Cl_Client' AND COLUMN_NAME = 'ACH_Debit_Special_Requirements')
	ALTER TABLE [CapsPay].[Cl_Client] ADD 	[ACH_Debit_Special_Requirements] [bit] NOT NULL CONSTRAINT [cl_client_ACH_Debit_Special_Requirements]  DEFAULT ((0))

IF NOT EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' AND TABLE_NAME = 'Pr_Invoice' AND COLUMN_NAME = 'Payment_Due_On')
	ALTER TABLE [CapsPay].[Pr_Invoice] ADD	[Payment_Due_On] [datetime] NULL;
GO
IF NOT EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' AND TABLE_NAME = 'Pr_Invoice' AND COLUMN_NAME = 'Is_Payment_On_Hold')
	ALTER TABLE [CapsPay].[Pr_Invoice] ADD [Is_Payment_On_Hold] [bit] NOT NULL CONSTRAINT [pr_invoice_is_payment_on_hold]  DEFAULT ((0))
GO
IF NOT EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' AND TABLE_NAME = 'Pr_Invoice' AND COLUMN_NAME = 'Credit_Terms')
	ALTER TABLE [CapsPay].[Pr_Invoice] ADD [Credit_Terms] [varchar](10) NOT NULL CONSTRAINT [pr_invoice_credit_terms]  DEFAULT ('');
GO
IF NOT EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' AND TABLE_NAME = 'Pr_Invoice' AND COLUMN_NAME = 'Invoice_Balance')
	ALTER TABLE [CapsPay].[Pr_Invoice] ADD [Invoice_Balance] [Decimal](18, 2) NOT NULL CONSTRAINT [pr_invoice_Invoice_Balance]  DEFAULT (0);
GO

IF NOT EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_SCHEMA = 'CapsPay' AND TABLE_NAME = 'Pr_Invoice_Payment_Batch')
CREATE TABLE [CapsPay].[Pr_Invoice_Payment_Batch](
	[Invoice_Payment_Batch_Id] [bigint] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
	[Bank_Id] [int] NULL,
	[Batch_Processed_On] [datetime] NULL,
	[Batch_Sent_On] [datetime] NULL,
	[Total_Invoices_Paid] [int] NOT NULL CONSTRAINT [Pr_Invoice_Payment_Batch_Total_Invoices_Paid]  DEFAULT ((0)),
	[Total_Invoices_Sent] [int] NOT NULL CONSTRAINT [Pr_Invoice_Payment_Batch_Total_Invoices_Sent]  DEFAULT ((0)),
	[Batch_Total] [decimal](18, 2) NOT NULL CONSTRAINT [Pr_Invoice_Payment_Batch_Batch_Total]  DEFAULT ((0)),
	[Sent_Total] [decimal](18, 2) NOT NULL CONSTRAINT [Pr_Invoice_Payment_Batch_Sent_Total]  DEFAULT ((0)),
	[Batch_File_Name] [varchar](2000) NOT NULL CONSTRAINT [Pr_Invoice_Payment_Batch_Batch_File_Name]  DEFAULT (''),
	[Is_Prenote] [bit] NOT NULL CONSTRAINT [Pr_Invoice_Payment_Batch_Is_Prenote]  DEFAULT ((0)),
	[Is_EMail_Sent_To_CNC] [bit] NOT NULL CONSTRAINT [Pr_Invoice_Payment_Batch_Is_EMail_Sent_To_CNC]  DEFAULT ((0)),
	[Batch_Data] [varchar](max) NULL,
	[Is_Deleted] [bit] NOT NULL CONSTRAINT [Pr_Invoice_Payment_Batch_Is_Deleted]  DEFAULT ((0)),
	[Update_Count] [int] NOT NULL CONSTRAINT [Pr_Invoice_Payment_Batch_Update_Count]  DEFAULT ((0)),
	[Created_On] [datetime] NOT NULL CONSTRAINT [Pr_Invoice_Payment_Batch_Created_On]  DEFAULT (getdate()),
	[Updated_On] [datetime] NOT NULL CONSTRAINT [Pr_Invoice_Payment_Batch_Updated_On]  DEFAULT (getdate()),
	[Updated_By] [int] NULL,
 CONSTRAINT [PK_Pr_Invoice_Payment_Batch] PRIMARY KEY CLUSTERED 
(
	[Invoice_Payment_Batch_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO

IF NOT EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_SCHEMA = 'CapsPay' AND TABLE_NAME = 'Pr_Invoice_Payment')
CREATE TABLE [CapsPay].[Pr_Invoice_Payment](
	[Invoice_Payment_Id] [bigint] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
	[Invoice_Id] [bigint] NOT NULL,
	[Individual_Id_Number] [varchar](15) NULL,
	[Individual_Name] [varchar](50) NULL,
	[Payment_Processed_On] [datetime] NULL,
	[Amount] [decimal](18, 2) NOT NULL DEFAULT ((0)),
	[Invoice_Payment_Batch_Id] [bigint] NULL,
	[Is_Sent_To_Bank] [bit] NOT NULL CONSTRAINT [Pr_Invoice_Payment_Is_Sent_To_Bank]  DEFAULT ((0)),
	[Is_EMail_Sent_To_Client] [bit] NOT NULL CONSTRAINT [Pr_Invoice_Payment_Is_EMail_Sent_To_Clent]  DEFAULT ((0)),
	[Payment_Type] [varchar](1) NOT NULL CONSTRAINT [Pr_Invoice_Payment_Payment_Type]  DEFAULT (''),
	[Payment_Status] [varchar](1) NOT NULL CONSTRAINT [Pr_Invoice_Payment_Payment_Status]  DEFAULT (''),
	[Payment_Number] [smallint] NOT NULL CONSTRAINT [Pr_Invoice_Payment_Payment_Number]  DEFAULT ((0)),
	[Bank_Name] [varchar](45) NOT NULL CONSTRAINT [Pr_Invoice_Payment_Bank_Name]  DEFAULT (''),
	[Bank_Route] [varchar](15) NOT NULL CONSTRAINT [Pr_Invoice_Payment_Bank_Route]  DEFAULT (''),
	[Bank_Acct] [varchar](20) NOT NULL CONSTRAINT [Pr_Invoice_Payment_Bank_Acct]  DEFAULT (''),
	[Acct_Type] [varchar](10) NOT NULL CONSTRAINT [Pr_Invoice_Payment_Acct_Type]  DEFAULT ('C'),
	[Is_Deleted] [bit] NOT NULL CONSTRAINT [Pr_Invoice_Payment_Is_Deleted]  DEFAULT ((0)),
	[Update_Count] [int] NOT NULL CONSTRAINT [Pr_Invoice_Payment_Update_Count]  DEFAULT ((0)),
	[Created_On] [datetime] NOT NULL CONSTRAINT [Pr_Invoice_Payment_Created_On]  DEFAULT (getdate()),
	[Cleared_Datetime] [datetime] NULL,
	[Updated_On] [datetime] NOT NULL CONSTRAINT [Pr_Invoice_Payment_Updated_On]  DEFAULT (getdate()),
	[Updated_By] [int] NULL,
	[Addenda_Data] [varchar](80) NOT NULL CONSTRAINT [Pr_Invoice_Payment_Addenda_Data]  DEFAULT (''),
	[ACH_Debit_Consolidate_To_One_Transaction] [bit] NOT NULL CONSTRAINT [Pr_Invoice_Payment_ACH_Debit_Consolidate_To_One_Transaction]  DEFAULT ((0)),
	[Transaction_Code] [char](2) NOT NULL CONSTRAINT [Pr_Invoice_Payment_Transaction_Code]  DEFAULT (''),
 CONSTRAINT [PK_Pr_Invoice_Payment] PRIMARY KEY CLUSTERED 
(
	[Invoice_Payment_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

