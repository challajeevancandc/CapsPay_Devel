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
	ALTER TABLE capspay.cl_client ADD ACH_Debit_Consolidate_To_One_Transaction BIT NOT NULL CONSTRAINT Cl_Client_ACH_Debit_Consolidate_To_One_Transaction DEFAULT (0);

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' AND TABLE_NAME = 'Cl_Client' AND COLUMN_NAME = 'ACH_Debit_Special_Requirements')
	ALTER TABLE capspay.cl_client ADD ACH_Debit_Special_Requirements BIT NOT NULL CONSTRAINT Cl_Client_ACH_Debit_Special_Requirements DEFAULT (0);

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' AND TABLE_NAME = 'Pr_Invoice' AND COLUMN_NAME = 'Credit_Terms')
	ALTER TABLE CapsPay.Pr_Invoice ADD Credit_Terms VARCHAR(10) NULL DEFAULT '';

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' AND TABLE_NAME = 'Pr_Invoice' AND COLUMN_NAME = 'Payment_Due_On')
	ALTER TABLE CapsPay.Pr_Invoice ADD Payment_Due_On DATETIME NULL;

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' AND TABLE_NAME = 'Pr_Invoice' AND COLUMN_NAME = 'Is_Payment_On_Hold')
	ALTER TABLE CapsPay.Pr_Invoice ADD Is_Payment_On_Hold BIT DEFAULT (0);

GO

UPDATE capspay.cl_client SET ACH_Debit_Consolidate_To_One_Transaction = 0 WHERE ACH_Debit_Consolidate_To_One_Transaction IS NULL

UPDATE capspay.cl_client SET ACH_Debit_Special_Requirements = 0 WHERE ACH_Debit_Special_Requirements IS NULL;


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
		[Priority] [int] NULL,
		[Prenote_Status] [varchar](2) NULL,
		[Prenote_Status_Date] DATE,
		[Comments] [nvarchar](255) NULL,
		[Sequence] [int] NULL DEFAULT ((10)),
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
GO

UPDATE [CapsPay].[Cl_Client_Bank] set is_active = 1, Sequence = 10 WHERE is_active IS NULL
GO

IF NOT EXISTS (SELECT 1 FROM capspay.aa_bank WHERE is_deleted = 0 AND bank_no = 'BOFA ACH' AND eor_id = 1)
BEGIN
INSERT INTO [CapsPay].[Aa_Bank]
           ([Eor_Id]
           ,[Bank_No]
           ,[Disbursement_Type]
           ,[Bank_Name]
           ,[Bank_Account]
           ,[Description]
           ,[Bank_Route]
           ,[Gl_Acct]
           ,[Acct_Type]
           ,[Curr_Code]
           ,[Stmt_Begin]
           ,[Next_Comp]
           ,[Next_Hand]
           ,[Next_Trs_No]
           ,[Next_Dep_No]
           ,[Is_Auto_Dep_No]
           ,[Is_Share]
           ,[Is_Use_Ap]
           ,[Is_Use_Pr]
           ,[Is_Use_Ar_So]
           ,[Max_Comp]
           ,[Max_Hand]
           ,[Branch_No]
           ,[City]
           ,[State]
           ,[Zip]
           ,[Country]
           ,[Trace_No]
           ,[Chk_Format]
           ,[Signature]
           ,[File_Name]
           ,[Pos_Pay]
           ,[Next_Batch]
           ,[Export_Dir_Ap]
           ,[Export_Dir_Pr]
           ,[Ach_Dir]
           ,[Is_Ach_Offset]
           ,[Ach_Route]
           ,[Is_Ach_Zero_Debit]
           ,[Is_Deleted]
           ,[Update_Count]
           ,[Created_On]
           ,[Updated_On]
           ,[Updated_By]
           ,[Ach_Prefix]
           ,[Ach_Next_Batch_Id]
           ,[Ach_Description]
           ,[Ach_File_Header_Record_Type]
           ,[Ach_File_Header_Priority_Code]
           ,[Ach_File_Header_Immediate_Origin]
           ,[Ach_File_Header_Immediate_Origin_Name]
           ,[Ach_File_Header_Immediate_Destination]
           ,[Ach_File_Header_Immediate_Destination_Name]
           ,[Ach_File_Header_Create_Date]
           ,[Ach_File_Header_Create_Time]
           ,[Ach_File_Header_File_Id_Modifier]
           ,[Ach_File_Header_Record_Size]
           ,[Ach_File_Header_Block_Factor]
           ,[Ach_File_Header_Format_Code]
           ,[Ach_File_Header_Reference_Code]
           ,[Ach_Batch_Header_Record_Type]
           ,[Ach_Batch_Header_Service_Class_Code]
           ,[Ach_Batch_Header_Company_Name]
           ,[Ach_Batch_Header_Discretionary_Data]
           ,[Ach_Batch_Header_Company_Id]
           ,[Ach_Batch_Header_Standard_Entry_Class_Code]
           ,[Ach_Batch_Header_Company_Entry_Description]
           ,[Ach_Batch_Header_Descriptive_Date]
           ,[Ach_Batch_Header_Effective_Entry_Date]
           ,[Ach_Batch_Header_Settlement_Julian_Date]
           ,[Ach_Batch_Header_Origin_Status_Code]
           ,[Ach_Batch_Header_Origin_DFI]
           ,[Ach_Batch_Header_Batch_Number]
           ,[Ach_Entry_Detail_Record_Type]
           ,[Ach_Entry_Detail_Transaction_Code]
           ,[Ach_Entry_Detail_Receiving_DFI]
           ,[Ach_Entry_Detail_Check_Digit]
           ,[Ach_Entry_Detail_DFI_Account_Number]
           ,[Ach_Entry_Detail_Discretionary_Data]
           ,[Ach_Entry_Detail_Addenda_Record_Indicator]
           ,[Ach_Entry_Detail_Individual_ID_Source]
           ,[Ach_Entry_Detail_Trace_Number]
           ,[Ach_Batch_Control_Record_Type]
           ,[Ach_Batch_Control_Service_Class_Code]
           ,[Ach_Batch_Control_Entry_Addenda_Count]
           ,[Ach_Batch_Control_Entry_Hash]
           ,[Ach_Batch_Control_Total_Debit_Entry_Dollar_Amount]
           ,[Ach_Batch_Control_Total_Credit_Entry_Dollar_Amount]
           ,[Ach_Batch_Control_Company_Identification]
           ,[Ach_Batch_Control_Message_Authenication_Code]
           ,[Ach_Batch_Control_Reserved]
           ,[Ach_Batch_Control_Origin_DFI]
           ,[Ach_Batch_Control_Batch_Number]
           ,[Ach_File_Control_Record_Type]
           ,[Ach_File_Control_Batch_Count]
           ,[Ach_File_Control_Block_Count]
           ,[Ach_File_Control_Entry_Addenda_Count]
           ,[Ach_File_Control_Entry_Hash]
           ,[Ach_File_Control_Total_Debit_Entry_Dollar_Amount_In_File]
           ,[Ach_File_Control_Total_Credit_Entry_Dollar_Amount_In_File]
           ,[Ach_File_Control_Reserved]
           ,[Ach_Include_Debit_Entry_Record]
           ,[Ach_Include_Blocking_Factor_Record]
           ,[Dd_Batch_Num])
		SELECT [Eor_Id]
           ,'BOFA ACH'
           ,[Disbursement_Type]
           ,[Bank_Name]
           ,[Bank_Account]
           ,'Bank Of America - AR Collections'
           ,[Bank_Route]
           ,[Gl_Acct]
           ,[Acct_Type]
           ,[Curr_Code]
           ,[Stmt_Begin]
           ,[Next_Comp]
           ,[Next_Hand]
           ,[Next_Trs_No]
           ,[Next_Dep_No]
           ,[Is_Auto_Dep_No]
           ,[Is_Share]
           ,0
           ,0
           ,1
           ,[Max_Comp]
           ,[Max_Hand]
           ,[Branch_No]
           ,[City]
           ,[State]
           ,[Zip]
           ,[Country]
           ,[Trace_No]
           ,[Chk_Format]
           ,[Signature]
           ,[File_Name]
           ,[Pos_Pay]
           ,[Next_Batch]
           ,[Export_Dir_Ap]
           ,[Export_Dir_Pr]
           ,[Ach_Dir]
           ,[Is_Ach_Offset]
           ,[Ach_Route]
           ,[Is_Ach_Zero_Debit]
           ,[Is_Deleted]
           ,[Update_Count]
           ,[Created_On]
           ,[Updated_On]
           ,[Updated_By]
           ,[Ach_Prefix]
           ,[Ach_Next_Batch_Id]
           ,[Ach_Description]
           ,[Ach_File_Header_Record_Type]
           ,[Ach_File_Header_Priority_Code]
           ,'071923284'
           ,[Ach_File_Header_Immediate_Origin_Name]
           ,[Ach_File_Header_Immediate_Destination]
           ,[Ach_File_Header_Immediate_Destination_Name]
           ,[Ach_File_Header_Create_Date]
           ,[Ach_File_Header_Create_Time]
           ,[Ach_File_Header_File_Id_Modifier]
           ,[Ach_File_Header_Record_Size]
           ,[Ach_File_Header_Block_Factor]
           ,[Ach_File_Header_Format_Code]
           ,[Ach_File_Header_Reference_Code]
           ,[Ach_Batch_Header_Record_Type]
           ,'200'
           ,[Ach_Batch_Header_Company_Name]
           ,[Ach_Batch_Header_Discretionary_Data]
           ,'1274216271'
           ,'CCD'
           ,'AR INVOICE'
           ,[Ach_Batch_Header_Descriptive_Date]
           ,[Ach_Batch_Header_Effective_Entry_Date]
           ,[Ach_Batch_Header_Settlement_Julian_Date]
           ,[Ach_Batch_Header_Origin_Status_Code]
           ,'07192328'
           ,[Ach_Batch_Header_Batch_Number]
           ,[Ach_Entry_Detail_Record_Type]
           ,[Ach_Entry_Detail_Transaction_Code]
           ,[Ach_Entry_Detail_Receiving_DFI]
           ,[Ach_Entry_Detail_Check_Digit]
           ,[Ach_Entry_Detail_DFI_Account_Number]
           ,[Ach_Entry_Detail_Discretionary_Data]
           ,[Ach_Entry_Detail_Addenda_Record_Indicator]
           ,[Ach_Entry_Detail_Individual_ID_Source]
           ,[Ach_Entry_Detail_Trace_Number]
           ,[Ach_Batch_Control_Record_Type]
           ,'200'
           ,[Ach_Batch_Control_Entry_Addenda_Count]
           ,[Ach_Batch_Control_Entry_Hash]
           ,[Ach_Batch_Control_Total_Debit_Entry_Dollar_Amount]
           ,[Ach_Batch_Control_Total_Credit_Entry_Dollar_Amount]
           ,[Ach_Batch_Control_Company_Identification]
           ,[Ach_Batch_Control_Message_Authenication_Code]
           ,[Ach_Batch_Control_Reserved]
           ,'07192328'
           ,[Ach_Batch_Control_Batch_Number]
           ,[Ach_File_Control_Record_Type]
           ,[Ach_File_Control_Batch_Count]
           ,[Ach_File_Control_Block_Count]
           ,[Ach_File_Control_Entry_Addenda_Count]
           ,[Ach_File_Control_Entry_Hash]
           ,[Ach_File_Control_Total_Debit_Entry_Dollar_Amount_In_File]
           ,[Ach_File_Control_Total_Credit_Entry_Dollar_Amount_In_File]
           ,[Ach_File_Control_Reserved]
           ,[Ach_Include_Debit_Entry_Record]
           ,[Ach_Include_Blocking_Factor_Record]
           ,[Dd_Batch_Num]
	FROM CapsPay.aa_bank WHERE bank_no = 'BOFA CA' AND eor_id = 1 AND is_deleted = 0;
END


IF NOT EXISTS (SELECT 1 FROM capspay.aa_bank WHERE is_deleted = 0 AND bank_no = 'BOFA ACH' AND eor_id = 3)
BEGIN
INSERT INTO [CapsPay].[Aa_Bank]
           ([Eor_Id]
           ,[Bank_No]
           ,[Disbursement_Type]
           ,[Bank_Name]
           ,[Bank_Account]
           ,[Description]
           ,[Bank_Route]
           ,[Gl_Acct]
           ,[Acct_Type]
           ,[Curr_Code]
           ,[Stmt_Begin]
           ,[Next_Comp]
           ,[Next_Hand]
           ,[Next_Trs_No]
           ,[Next_Dep_No]
           ,[Is_Auto_Dep_No]
           ,[Is_Share]
           ,[Is_Use_Ap]
           ,[Is_Use_Pr]
           ,[Is_Use_Ar_So]
           ,[Max_Comp]
           ,[Max_Hand]
           ,[Branch_No]
           ,[City]
           ,[State]
           ,[Zip]
           ,[Country]
           ,[Trace_No]
           ,[Chk_Format]
           ,[Signature]
           ,[File_Name]
           ,[Pos_Pay]
           ,[Next_Batch]
           ,[Export_Dir_Ap]
           ,[Export_Dir_Pr]
           ,[Ach_Dir]
           ,[Is_Ach_Offset]
           ,[Ach_Route]
           ,[Is_Ach_Zero_Debit]
           ,[Is_Deleted]
           ,[Update_Count]
           ,[Created_On]
           ,[Updated_On]
           ,[Updated_By]
           ,[Ach_Prefix]
           ,[Ach_Next_Batch_Id]
           ,[Ach_Description]
           ,[Ach_File_Header_Record_Type]
           ,[Ach_File_Header_Priority_Code]
           ,[Ach_File_Header_Immediate_Origin]
           ,[Ach_File_Header_Immediate_Origin_Name]
           ,[Ach_File_Header_Immediate_Destination]
           ,[Ach_File_Header_Immediate_Destination_Name]
           ,[Ach_File_Header_Create_Date]
           ,[Ach_File_Header_Create_Time]
           ,[Ach_File_Header_File_Id_Modifier]
           ,[Ach_File_Header_Record_Size]
           ,[Ach_File_Header_Block_Factor]
           ,[Ach_File_Header_Format_Code]
           ,[Ach_File_Header_Reference_Code]
           ,[Ach_Batch_Header_Record_Type]
           ,[Ach_Batch_Header_Service_Class_Code]
           ,[Ach_Batch_Header_Company_Name]
           ,[Ach_Batch_Header_Discretionary_Data]
           ,[Ach_Batch_Header_Company_Id]
           ,[Ach_Batch_Header_Standard_Entry_Class_Code]
           ,[Ach_Batch_Header_Company_Entry_Description]
           ,[Ach_Batch_Header_Descriptive_Date]
           ,[Ach_Batch_Header_Effective_Entry_Date]
           ,[Ach_Batch_Header_Settlement_Julian_Date]
           ,[Ach_Batch_Header_Origin_Status_Code]
           ,[Ach_Batch_Header_Origin_DFI]
           ,[Ach_Batch_Header_Batch_Number]
           ,[Ach_Entry_Detail_Record_Type]
           ,[Ach_Entry_Detail_Transaction_Code]
           ,[Ach_Entry_Detail_Receiving_DFI]
           ,[Ach_Entry_Detail_Check_Digit]
           ,[Ach_Entry_Detail_DFI_Account_Number]
           ,[Ach_Entry_Detail_Discretionary_Data]
           ,[Ach_Entry_Detail_Addenda_Record_Indicator]
           ,[Ach_Entry_Detail_Individual_ID_Source]
           ,[Ach_Entry_Detail_Trace_Number]
           ,[Ach_Batch_Control_Record_Type]
           ,[Ach_Batch_Control_Service_Class_Code]
           ,[Ach_Batch_Control_Entry_Addenda_Count]
           ,[Ach_Batch_Control_Entry_Hash]
           ,[Ach_Batch_Control_Total_Debit_Entry_Dollar_Amount]
           ,[Ach_Batch_Control_Total_Credit_Entry_Dollar_Amount]
           ,[Ach_Batch_Control_Company_Identification]
           ,[Ach_Batch_Control_Message_Authenication_Code]
           ,[Ach_Batch_Control_Reserved]
           ,[Ach_Batch_Control_Origin_DFI]
           ,[Ach_Batch_Control_Batch_Number]
           ,[Ach_File_Control_Record_Type]
           ,[Ach_File_Control_Batch_Count]
           ,[Ach_File_Control_Block_Count]
           ,[Ach_File_Control_Entry_Addenda_Count]
           ,[Ach_File_Control_Entry_Hash]
           ,[Ach_File_Control_Total_Debit_Entry_Dollar_Amount_In_File]
           ,[Ach_File_Control_Total_Credit_Entry_Dollar_Amount_In_File]
           ,[Ach_File_Control_Reserved]
           ,[Ach_Include_Debit_Entry_Record]
           ,[Ach_Include_Blocking_Factor_Record]
           ,[Dd_Batch_Num])
		SELECT [Eor_Id]
           ,'BOFA ACH'
           ,[Disbursement_Type]
           ,[Bank_Name]
           ,[Bank_Account]
           ,'Bank of America - AR Collections'
           ,[Bank_Route]
           ,[Gl_Acct]
           ,[Acct_Type]
           ,[Curr_Code]
           ,[Stmt_Begin]
           ,[Next_Comp]
           ,[Next_Hand]
           ,[Next_Trs_No]
           ,[Next_Dep_No]
           ,[Is_Auto_Dep_No]
           ,[Is_Share]
           ,0
           ,0
           ,1
           ,[Max_Comp]
           ,[Max_Hand]
           ,[Branch_No]
           ,[City]
           ,[State]
           ,[Zip]
           ,[Country]
           ,[Trace_No]
           ,[Chk_Format]
           ,[Signature]
           ,[File_Name]
           ,[Pos_Pay]
           ,[Next_Batch]
           ,[Export_Dir_Ap]
           ,[Export_Dir_Pr]
           ,[Ach_Dir]
           ,[Is_Ach_Offset]
           ,[Ach_Route]
           ,[Is_Ach_Zero_Debit]
           ,[Is_Deleted]
           ,[Update_Count]
           ,[Created_On]
           ,[Updated_On]
           ,[Updated_By]
           ,[Ach_Prefix]
           ,[Ach_Next_Batch_Id]
           ,[Ach_Description]
           ,[Ach_File_Header_Record_Type]
           ,[Ach_File_Header_Priority_Code]
           ,'07192328'
           ,[Ach_File_Header_Immediate_Origin_Name]
           ,[Ach_File_Header_Immediate_Destination]
           ,[Ach_File_Header_Immediate_Destination_Name]
           ,[Ach_File_Header_Create_Date]
           ,[Ach_File_Header_Create_Time]
           ,[Ach_File_Header_File_Id_Modifier]
           ,[Ach_File_Header_Record_Size]
           ,[Ach_File_Header_Block_Factor]
           ,[Ach_File_Header_Format_Code]
           ,[Ach_File_Header_Reference_Code]
           ,[Ach_Batch_Header_Record_Type]
           ,'200'
           ,[Ach_Batch_Header_Company_Name]
           ,[Ach_Batch_Header_Discretionary_Data]
           ,'2274216271'
           ,'CCD'
           ,'AR INVOICE'
           ,[Ach_Batch_Header_Descriptive_Date]
           ,[Ach_Batch_Header_Effective_Entry_Date]
           ,[Ach_Batch_Header_Settlement_Julian_Date]
           ,[Ach_Batch_Header_Origin_Status_Code]
           ,'07192328'
           ,[Ach_Batch_Header_Batch_Number]
           ,[Ach_Entry_Detail_Record_Type]
           ,[Ach_Entry_Detail_Transaction_Code]
           ,[Ach_Entry_Detail_Receiving_DFI]
           ,[Ach_Entry_Detail_Check_Digit]
           ,[Ach_Entry_Detail_DFI_Account_Number]
           ,[Ach_Entry_Detail_Discretionary_Data]
           ,[Ach_Entry_Detail_Addenda_Record_Indicator]
           ,[Ach_Entry_Detail_Individual_ID_Source]
           ,[Ach_Entry_Detail_Trace_Number]
           ,[Ach_Batch_Control_Record_Type]
           ,'200'
           ,[Ach_Batch_Control_Entry_Addenda_Count]
           ,[Ach_Batch_Control_Entry_Hash]
           ,[Ach_Batch_Control_Total_Debit_Entry_Dollar_Amount]
           ,[Ach_Batch_Control_Total_Credit_Entry_Dollar_Amount]
           ,[Ach_Batch_Control_Company_Identification]
           ,[Ach_Batch_Control_Message_Authenication_Code]
           ,[Ach_Batch_Control_Reserved]
           ,'07192328'
           ,[Ach_Batch_Control_Batch_Number]
           ,[Ach_File_Control_Record_Type]
           ,[Ach_File_Control_Batch_Count]
           ,[Ach_File_Control_Block_Count]
           ,[Ach_File_Control_Entry_Addenda_Count]
           ,[Ach_File_Control_Entry_Hash]
           ,[Ach_File_Control_Total_Debit_Entry_Dollar_Amount_In_File]
           ,[Ach_File_Control_Total_Credit_Entry_Dollar_Amount_In_File]
           ,[Ach_File_Control_Reserved]
           ,[Ach_Include_Debit_Entry_Record]
           ,[Ach_Include_Blocking_Factor_Record]
           ,[Dd_Batch_Num]
	FROM CapsPay.aa_bank WHERE bank_no = 'BOFA PAI' AND eor_id = 3 AND is_deleted = 0;
END
