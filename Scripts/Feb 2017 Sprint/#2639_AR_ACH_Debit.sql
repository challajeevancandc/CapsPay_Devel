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

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' AND TABLE_NAME = 'Cl_Project' AND COLUMN_NAME = 'ACH_Debit_Special_Requirements')
	ALTER TABLE capspay.cl_project ADD ACH_Debit_Special_Requirements BIT DEFAULT (0);

GO

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_SCHEMA = 'CapsPay' AND TABLE_NAME = 'Pr_Invoice_Payment' )
BEGIN
	CREATE TABLE CapsPay.Pr_Invoice_Payment
	(
		Pr_Invoice_Payment_Id BIGINT  IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
		Invoice_Id BIGINT NOT NULL,
		Payment_Processed_On DATETIME NULL,
		Amount DECIMAL(18, 2) NULL,
		AR_Batch_Num BIGINT NULL,
		Is_Sent_To_Bank BIT NOT NULL CONSTRAINT [DF_Pr_Invoice_Payment_Is_Sent_To_Bank]  DEFAULT ((0)),
		Bank_Id TINYINT,
		Payment_Type VARCHAR(1),
		Payment_Status VARCHAR(1),
		Payment_Number SMALLINT,
		Bank_Name VARCHAR(45) NULL,
		Bank_Route VARCHAR(15) NULL,
		Acct_Type VARCHAR(10) NULL,
		Is_Deleted BIT NULL  CONSTRAINT [DF_Pr_Invoice_Payment_Is_Deleted]  DEFAULT ((0)),
		Update_Count INT NULL  CONSTRAINT [DF_Pr_Invoice_Payment_Update_Count]  DEFAULT ((0)),
		Created_On DATETIME NULL,
		Cleared_Datetime DATETIME NULL,
		Updated_On DATETIME NULL,
		Updated_By INT NULL,
		CONSTRAINT [PK_Pr_Invoice_Payment] PRIMARY KEY CLUSTERED 
		(
				[Pr_Invoice_Payment_Id] ASC
		) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	)
	ALTER TABLE [CapsPay].[Pr_Invoice_Payment]  WITH NOCHECK ADD  CONSTRAINT [FK_Pr_Invoice_Payment_Bank_Id_Aa_Bank] FOREIGN KEY([Bank_Id]) REFERENCES [CapsPay].[Aa_Bank] ([Bank_Id])
	ALTER TABLE [CapsPay].[Pr_Invoice_Payment]  WITH NOCHECK ADD  CONSTRAINT [FK_Pr_Invoice_Payment_Invoice_Id] FOREIGN KEY([Invoice_Id]) REFERENCES [CapsPay].[Pr_Invoice] ([Invoice_Id])
END