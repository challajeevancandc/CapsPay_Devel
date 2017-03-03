-- ----------------------------------------------------------------------------
-- Ticket #2639 : ACH AR Debit deployment ticket for new columns and new tables
-- ----------------------------------------------------------------------------
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' AND TABLE_NAME = 'Cl_Client' AND COLUMN_NAME = 'ACH_Debit_Consolidate_To_One_Transaction')
	ALTER TABLE capspay.cl_client ADD ACH_Debit_Consolidate_To_One_Transaction BIT DEFAULT (0);

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' AND TABLE_NAME = 'Cl_Client' AND COLUMN_NAME = 'ACH_Debit_Special_Requirements')
	ALTER TABLE capspay.cl_client ADD ACH_Debit_Special_Requirements BIT DEFAULT (0);

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' AND TABLE_NAME = 'Cl_Project' AND COLUMN_NAME = 'ACH_Debit_Consolidate_To_One_Transaction')
	ALTER TABLE capspay.cl_project ADD ACH_Debit_Consolidate_To_One_Transaction BIT DEFAULT (0);

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' AND TABLE_NAME = 'Pr_Invoice' AND COLUMN_NAME = 'Credit_Terms')
	ALTER TABLE CapsPay.Pr_Invoice ADD Credit_Terms VARCHAR(10) NULL DEFAULT '';

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' AND TABLE_NAME = 'Pr_Invoice' AND COLUMN_NAME = 'Payment_Due_On')
	ALTER TABLE CapsPay.Pr_Invoice ADD Payment_Due_On DATETIME NULL;

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' AND TABLE_NAME = 'Pr_Invoice_Group' AND COLUMN_NAME = 'Is_Payment_On_Hold')
	ALTER TABLE CapsPay.Pr_Invoice_Group ADD Is_Payment_On_Hold BIT DEFAULT (0);



GO

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_SCHEMA = 'CapsPay' AND TABLE_NAME = 'Pr_Invoice_Payment_Batch' )
BEGIN
	CREATE TABLE [CapsPay].[Pr_Invoice_Payment_Batch]
	(
		Invoice_Payment_Batch_Id BIGINT  IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
		Bank_Id INT NULL,
		Batch_Processed_On DATETIME NULL,
		Batch_Sent_On DATETIME NULL,
		Total_Invoices_Paid INT NULL  CONSTRAINT [DF_Pr_Invoice_Payment_Batch_Total_Invoices_Paid] DEFAULT (0),
		Total_Invoices_Sent INT NULL  CONSTRAINT [DF_Pr_Invoice_Payment_Batch_Total_Invoices_Sent] DEFAULT (0),
		Batch_Total DECIMAL(18, 2) NULL  CONSTRAINT [DF_Pr_Invoice_Payment_Batch_Batch_Total] DEFAULT (0),
		Sent_Total DECIMAL(18, 2) NULL  CONSTRAINT [DF_Pr_Invoice_Payment_Batch_Sent_Total] DEFAULT (0),
		Batch_File_Name VARCHAR(2000) NULL  CONSTRAINT [DF_Pr_Invoice_Payment_Batch_Batch_File_Name] DEFAULT '',
		Is_Prenote BIT NULL CONSTRAINT [DF_Pr_Invoice_Payment_Batch_Is_Prenote]  DEFAULT ((0)),
		Is_Deleted BIT NULL  CONSTRAINT [DF_Pr_Invoice_Payment_Batch_Is_Deleted]  DEFAULT ((0)),
		Update_Count INT NULL  CONSTRAINT [DF_Pr_Invoice_Payment_Batch_Update_Count]  DEFAULT ((0)),
		Created_On DATETIME NULL,
		Updated_On DATETIME NULL,
		Updated_By INT NULL,
		CONSTRAINT [PK_Pr_Invoice_Payment_Batch] PRIMARY KEY CLUSTERED 
		(
				[Invoice_Payment_Batch_Id] ASC
		) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	)
END

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_SCHEMA = 'CapsPay' AND TABLE_NAME = 'Pr_Invoice_Payment' )
BEGIN
	CREATE TABLE [CapsPay].[Pr_Invoice_Payment]
	(
		Invoice_Payment_Id BIGINT  IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
		Invoice_Id BIGINT NOT NULL,
		Payment_Processed_On DATETIME NULL,
		Amount DECIMAL(18, 2) NULL,
		Invoice_Payment_Batch_Id BIGINT NULL,
		Is_Sent_To_Bank BIT NOT NULL CONSTRAINT [DF_Pr_Invoice_Payment_Is_Sent_To_Bank]  DEFAULT ((0)),
		Is_EMail_Sent_To_Client BIT NOT NULL CONSTRAINT [DF_Pr_Invoice_Payment_Is_EMail_Sent_To_Client]  DEFAULT ((0)),
		Payment_Type VARCHAR(1) NULL,
		Payment_Status VARCHAR(1) NULL,
		Payment_Number SMALLINT NULL,
		Bank_Name VARCHAR(45) NULL,
		Bank_Route VARCHAR(15) NULL,
		Bank_Acct VARCHAR(20) NULL,
		Acct_Type VARCHAR(10) NULL,
		Is_Deleted BIT NULL  CONSTRAINT [DF_Pr_Invoice_Payment_Is_Deleted]  DEFAULT ((0)),
		Update_Count INT NULL  CONSTRAINT [DF_Pr_Invoice_Payment_Update_Count]  DEFAULT ((0)),
		Created_On DATETIME NULL,
		Cleared_Datetime DATETIME NULL,
		Updated_On DATETIME NULL,
		Updated_By INT NULL,
		CONSTRAINT [PK_Pr_Invoice_Payment] PRIMARY KEY CLUSTERED 
		(
				[Invoice_Payment_Id] ASC
		) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	)
	ALTER TABLE [CapsPay].[Pr_Invoice_Payment]  WITH NOCHECK ADD  CONSTRAINT [FK_Pr_Invoice_Payment_Bank_Id_Aa_Bank] FOREIGN KEY([Bank_Id]) REFERENCES [CapsPay].[Aa_Bank] ([Bank_Id])
	ALTER TABLE [CapsPay].[Pr_Invoice_Payment]  WITH NOCHECK ADD  CONSTRAINT [FK_Pr_Invoice_Payment_Invoice_Id] FOREIGN KEY([Invoice_Id]) REFERENCES [CapsPay].[Pr_Invoice] ([Invoice_Id])
END

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_SCHEMA = 'CapsPay' AND TABLE_NAME = 'Cl_Client_Bank' )
BEGIN
	CREATE TABLE [CapsPay].[Cl_Client_Bank](
		[Client_Bank_Id] [bigint] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
		[Client_Id] [int] NULL,
		[Client_Name] [varchar](100) NULL,
		[Am_Customer_Num] [varchar](15) NULL,
		[Credit_Terms] [varchar](10) NULL,
		[Bank_Name] [varchar](45) NULL,
		[Bank_Route] [varchar](15) NULL,
		[Bank_Acct] [varchar](20) NULL,
		[Acct_Type] [varchar](10) NULL,
		[Limit_Amount] [decimal](18, 2) NULL,
		[Prenote_Status] [varchar](2) NULL,
		[Prenote_Status_Date] DATE,
		[Comments] [nvarchar](255) NULL,
		[Is_Active] [bit] NULL  CONSTRAINT [DF_cl_client_bank_Is_Active]  DEFAULT ((1)),
		[Is_Deleted] [bit] NULL CONSTRAINT [DF_cl_client_bank_Is_Deleted]  DEFAULT ((0)),
		[Update_Count] [int] NULL CONSTRAINT [DF_cl_client_bank_Update_Count]  DEFAULT ((0)),
		[Created_On] [datetime] NULL,
		[Updated_On] [datetime] NULL,
		[Updated_By] [int] NULL,
	 CONSTRAINT [PK_cl_client_bank] PRIMARY KEY CLUSTERED 
	(
		[Client_Bank_Id] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	) ON [PRIMARY]
	ALTER TABLE [CapsPay].[Cl_Client_Bank]  WITH NOCHECK ADD  CONSTRAINT [FK_cl_client_bank_client_id] FOREIGN KEY([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
	ALTER TABLE [CapsPay].[Cl_Client_Bank] CHECK CONSTRAINT [FK_cl_client_bank_client_id]
END
