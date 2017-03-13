-- Ticket #2223 Direct Deposit File Automation
select * from CAPSPAY.AA_BANK WHERE is_deleted = 0;
IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Ach_Banking_Type')
BEGIN
	CREATE TABLE [CapsPay].[Aa_Ach_Banking_Type]
	(
		Ach_Bank_Type_Id [TINYINT] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
		Transaction_Code CHAR(2) NOT NULL DEFAULT (''),
		Bank_Account_Type CHAR(1) NOT NULL DEFAULT (''),
		Transaction_Type CHAR(1) NOT NULL DEFAULT (''),
		Description VARCHAR(50) NOT NULL DEFAULT ('')
		CONSTRAINT [PK_Aa_Ach_Banking_Type] PRIMARY KEY CLUSTERED 
		(
			[Ach_Bank_Type_Id] ASC
		) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	)
	INSERT INTO [CapsPay].[Aa_Ach_Banking_Type] (Transaction_Code, Bank_Account_Type, Transaction_Type, Description) SELECT '22', 'C', 'C', 'Checking Credit';
	INSERT INTO [CapsPay].[Aa_Ach_Banking_Type] (Transaction_Code, Bank_Account_Type, Transaction_Type, Description) SELECT '27', 'C', 'D', 'Checking Debit';
	INSERT INTO [CapsPay].[Aa_Ach_Banking_Type] (Transaction_Code, Bank_Account_Type, Transaction_Type, Description) SELECT '32', 'S', 'C', 'Savings Credit';
	INSERT INTO [CapsPay].[Aa_Ach_Banking_Type] (Transaction_Code, Bank_Account_Type, Transaction_Type, Description) SELECT '37', 'S', 'D', 'Savings Debit';
END

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Ach_Service_Class_Code')
BEGIN
	CREATE TABLE [CapsPay].[Aa_Ach_Service_Class_Code]
	(
		Ach_Service_Class_Code_Id [TINYINT] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
		Service_Class_Code CHAR(3) NOT NULL DEFAULT (''),
		Description VARCHAR(50) NOT NULL DEFAULT ('')
		CONSTRAINT [PK_Aa_Ach_Service_Class_Code] PRIMARY KEY CLUSTERED 
		(
			[Ach_Service_Class_Code_Id] ASC
		) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	)
	INSERT INTO [CapsPay].[Aa_Ach_Service_Class_Code] (Service_Class_Code, Description) SELECT '200', 'Mixed Debits and Credits';
	INSERT INTO [CapsPay].[Aa_Ach_Service_Class_Code] (Service_Class_Code, Description) SELECT '220', 'ACH Credits';
	INSERT INTO [CapsPay].[Aa_Ach_Service_Class_Code] (Service_Class_Code, Description) SELECT '225', 'ACH Debits';
END

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Ach_Standard_Entry_Class_Code')
BEGIN
	CREATE TABLE [CapsPay].[Aa_Ach_Standard_Entry_Class_Code]
	(
		Ach_Standard_Entry_Class_Code_Id [TINYINT] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
		Standard_Entry_Class_Code CHAR(3) NOT NULL DEFAULT (''),
		Description VARCHAR(50) NOT NULL DEFAULT ('')
		CONSTRAINT [PK_Aa_Ach_Standard_Entry_Class_Code] PRIMARY KEY CLUSTERED 
		(
			[Ach_Standard_Entry_Class_Code_Id] ASC
		) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	)
	INSERT INTO [CapsPay].[Aa_Ach_Standard_Entry_Class_Code] (Standard_Entry_Class_Code, Description) SELECT 'PPD', 'Prearranged Payments and Deposits';
	INSERT INTO [CapsPay].[Aa_Ach_Standard_Entry_Class_Code] (Standard_Entry_Class_Code, Description) SELECT 'CCD', 'Cash Concentration or Disbursement';

END


IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Ach_Entry_Detail_Individual_Id')
BEGIN
	CREATE TABLE [CapsPay].[Aa_Ach_Entry_Detail_Individual_Id]
	(
		Ach_Entry_Detail_Individual_Id [TINYINT] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
		Column_Name VARCHAR(50) NOT NULL DEFAULT (''),
		Description VARCHAR(50) NOT NULL DEFAULT ('')
		CONSTRAINT [PK_Aa_Ach_Entry_Detail_Individual_Id] PRIMARY KEY CLUSTERED 
		(
			[Ach_Entry_Detail_Individual_Id] ASC
		) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	)
	INSERT INTO [CapsPay].[Aa_Ach_Entry_Detail_Individual_Id] (Column_Name, Description) SELECT 'Eo_Eor_Employee_Id', 'Employee Number';
	INSERT INTO [CapsPay].[Aa_Ach_Entry_Detail_Individual_Id] (Column_Name, Description) SELECT 'SSN', 'SSN / FEIN';
END

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Ach_Entry_Detail_Trace_Number')
BEGIN
	CREATE TABLE [CapsPay].[Aa_Ach_Entry_Detail_Trace_Number]
	(
		Ach_Entry_Detail_Trace_Number_Id [TINYINT] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
		Column_Name VARCHAR(50) NOT NULL DEFAULT (''),
		Description VARCHAR(50) NOT NULL DEFAULT ('')
		CONSTRAINT [PK_Aa_Ach_Entry_Detail_Trace_Number] PRIMARY KEY CLUSTERED 
		(
			[Ach_Entry_Detail_Trace_Number_Id] ASC
		) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	)
	INSERT INTO [CapsPay].[Aa_Ach_Entry_Detail_Trace_Number] (Column_Name, Description) SELECT 'Ach_File_Header_Immediate_Destination', 'Immediate Destination';
	INSERT INTO [CapsPay].[Aa_Ach_Entry_Detail_Trace_Number] (Column_Name, Description) SELECT 'Bank_Route', 'Routing Number';
END


IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_Dir' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_Dir VARCHAR(255); 
ELSE
	ALTER TABLE [CapsPay].[Aa_Bank] ALTER COLUMN Ach_Dir VARCHAR(255); 

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Export_Dir_Ap' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Export_Dir_Ap VARCHAR(255); 
ELSE
	ALTER TABLE [CapsPay].[Aa_Bank] ALTER COLUMN Export_Dir_Ap VARCHAR(255); 

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Export_Dir_Pr' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Export_Dir_Pr VARCHAR(255); 
ELSE
	ALTER TABLE [CapsPay].[Aa_Bank] ALTER COLUMN Export_Dir_Pr VARCHAR(255); 

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_Prefix' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_Prefix VARCHAR(50) NOT NULL DEFAULT (''); 
ELSE
	ALTER TABLE [CapsPay].[Aa_Bank] ALTER COLUMN Ach_Prefix VARCHAR(50); 

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_Next_Batch_Id' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_Next_Batch_Id INT NOT NULL DEFAULT 0; 

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_Description' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_Description VARCHAR(35) NOT NULL DEFAULT (''); 

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_File_Header_Record_Type' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_File_Header_Record_Type VARCHAR(1) NOT NULL DEFAULT (''); 

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_File_Header_Priority_Code' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_File_Header_Priority_Code VARCHAR(2) NOT NULL DEFAULT (''); 

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_File_Header_Immediate_Origin' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_File_Header_Immediate_Origin VARCHAR(10) NOT NULL DEFAULT (''); 

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_File_Header_Immediate_Origin_Name' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_File_Header_Immediate_Origin_Name VARCHAR(23) NOT NULL DEFAULT (''); 

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_File_Header_Immediate_Destination' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_File_Header_Immediate_Destination VARCHAR(10) NOT NULL DEFAULT (''); 

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_File_Header_Immediate_Destination_Name' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_File_Header_Immediate_Destination_Name VARCHAR(23) NOT NULL DEFAULT (''); 

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_File_Header_Create_Date' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_File_Header_Create_Date Date NOT NULL DEFAULT (''); 

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_File_Header_Create_Time' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_File_Header_Create_Time CHAR(4) NOT NULL DEFAULT (''); 

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_File_Header_File_Id_Modifier' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_File_Header_File_Id_Modifier CHAR(1) NOT NULL DEFAULT (''); 

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_File_Header_Record_Size' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_File_Header_Record_Size CHAR(3) NOT NULL DEFAULT ('094'); 

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_File_Header_Block_Factor' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_File_Header_Block_Factor CHAR(2) NOT NULL DEFAULT ('10'); 

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_File_Header_Format_Code' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_File_Header_Format_Code CHAR(1) NOT NULL DEFAULT ('1'); 

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_File_Header_Reference_Code' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_File_Header_Reference_Code CHAR(8) NOT NULL DEFAULT (''); 

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_Batch_Header_Record_Type' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_Batch_Header_Record_Type CHAR(1) NOT NULL DEFAULT '5';

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_Batch_Header_Service_Class_Code' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_Batch_Header_Service_Class_Code CHAR(3) NOT NULL DEFAULT '200';

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_Batch_Header_Company_Name' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_Batch_Header_Company_Name CHAR(16) NOT NULL DEFAULT (''); 

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_Batch_Header_Discretionary_Data' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_Batch_Header_Discretionary_Data CHAR(20) NOT NULL DEFAULT (''); 

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_Batch_Header_Company_Id' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_Batch_Header_Company_Id CHAR(10) NOT NULL DEFAULT (''); 

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_Batch_Header_Standard_Entry_Class_Code' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_Batch_Header_Standard_Entry_Class_Code CHAR(3) NOT NULL DEFAULT ('PPD'); 

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_Batch_Header_Company_Entry_Description' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_Batch_Header_Company_Entry_Description CHAR(10) NOT NULL DEFAULT (''); 

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_Batch_Header_Descriptive_Date' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_Batch_Header_Descriptive_Date CHAR(6) NOT NULL DEFAULT (''); 

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_Batch_Header_Effective_Entry_Date' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_Batch_Header_Effective_Entry_Date CHAR(6) NOT NULL DEFAULT (''); 

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_Batch_Header_Settlement_Julian_Date' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_Batch_Header_Settlement_Julian_Date CHAR(3) NOT NULL DEFAULT (''); 

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_Batch_Header_Origin_Status_Code' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_Batch_Header_Origin_Status_Code CHAR(1) NOT NULL DEFAULT ('1'); 

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_Batch_Header_Origin_DFI' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_Batch_Header_Origin_DFI CHAR(8) NOT NULL DEFAULT (''); 

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_Batch_Header_Batch_Number' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_Batch_Header_Batch_Number INT NOT NULL DEFAULT (0); 

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_Entry_Detail_Record_Type' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_Entry_Detail_Record_Type CHAR(1) NOT NULL DEFAULT ('6'); 

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_Entry_Detail_Transaction_Code' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_Entry_Detail_Transaction_Code CHAR(2) NOT NULL DEFAULT ('22'); 

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_Entry_Detail_Receiving_DFI' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_Entry_Detail_Receiving_DFI CHAR(8) NOT NULL DEFAULT (''); 

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_Entry_Detail_Check_Digit' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_Entry_Detail_Check_Digit CHAR(1) NOT NULL DEFAULT (''); 

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_Entry_Detail_DFI_Account_Number' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_Entry_Detail_DFI_Account_Number CHAR(17) NOT NULL DEFAULT (''); 

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_Entry_Detail_Discretionary_Data' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_Entry_Detail_Discretionary_Data CHAR(2) NOT NULL DEFAULT (''); 

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_Entry_Detail_Addenda_Record_Indicator' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_Entry_Detail_Addenda_Record_Indicator CHAR(1) NOT NULL DEFAULT ('0'); 

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_Entry_Detail_Individual_ID_Source' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_Entry_Detail_Individual_ID_Source TINYINT NOT NULL DEFAULT 0; 

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_Entry_Detail_Trace_Number' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_Entry_Detail_Trace_Number CHAR(15) NOT NULL DEFAULT (''); 

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_Batch_Control_Record_Type' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_Batch_Control_Record_Type CHAR(1) NOT NULL DEFAULT '8';

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_Batch_Control_Service_Class_Code' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_Batch_Control_Service_Class_Code CHAR(3) NOT NULL DEFAULT '200';

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_Batch_Control_Entry_Addenda_Count' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_Batch_Control_Entry_Addenda_Count DECIMAL(10, 0) NOT NULL DEFAULT 0;

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_Batch_Control_Entry_Hash' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_Batch_Control_Entry_Hash INT NOT NULL DEFAULT 0;

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_Batch_Control_Total_Debit_Entry_Dollar_Amount' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_Batch_Control_Total_Debit_Entry_Dollar_Amount DECIMAL(20, 2) NOT NULL DEFAULT 0;

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_Batch_Control_Total_Credit_Entry_Dollar_Amount' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_Batch_Control_Total_Credit_Entry_Dollar_Amount DECIMAL(20, 2) NOT NULL DEFAULT 0;

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_Batch_Control_Company_Identification' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_Batch_Control_Company_Identification CHAR(10) NOT NULL DEFAULT '';

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_Batch_Control_Message_Authenication_Code' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_Batch_Control_Message_Authenication_Code CHAR(19) NOT NULL DEFAULT '';

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_Batch_Control_Reserved' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_Batch_Control_Reserved CHAR(6) NOT NULL DEFAULT '';

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_Batch_Control_Origin_DFI' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_Batch_Control_Origin_DFI CHAR(8) NOT NULL DEFAULT '';

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_Batch_Control_Batch_Number' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_Batch_Control_Batch_Number DECIMAL(7, 0) NOT NULL DEFAULT 0;

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_File_Control_Record_Type' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_File_Control_Record_Type CHAR(1) NOT NULL DEFAULT '9';

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_File_Control_Batch_Count' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_File_Control_Batch_Count DECIMAL(6, 0) NOT NULL DEFAULT 0;

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_File_Control_Block_Count' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_File_Control_Block_Count DECIMAL(6, 0) NOT NULL DEFAULT 0;

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_File_Control_Entry_Addenda_Count' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_File_Control_Entry_Addenda_Count DECIMAL(8, 0) NOT NULL DEFAULT 0;

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_File_Control_Entry_Hash' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_File_Control_Entry_Hash DECIMAL(10, 0) NOT NULL DEFAULT 0;

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_File_Control_Total_Debit_Entry_Dollar_Amount_In_File' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_File_Control_Total_Debit_Entry_Dollar_Amount_In_File DECIMAL(12, 2) NOT NULL DEFAULT 0;

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_File_Control_Total_Credit_Entry_Dollar_Amount_In_File' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_File_Control_Total_Credit_Entry_Dollar_Amount_In_File DECIMAL(12, 2) NOT NULL DEFAULT 0;

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_File_Control_Reserved' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_File_Control_Reserved CHAR(39) NOT NULL DEFAULT '';

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_Include_Debit_Entry_Record' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_Include_Debit_Entry_Record TINYINT NOT NULL DEFAULT 0; 

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Aa_Bank' AND COLUMN_NAME = 'Ach_Include_Blocking_Factor_Record' )
	ALTER TABLE [CapsPay].[Aa_Bank] ADD Ach_Include_Blocking_Factor_Record TINYINT NOT NULL DEFAULT 0; 

GO

IF NOT EXISTS (SELECT 1 FROM capspay.aa_bank WHERE is_deleted = 0 AND ach_file_header_record_type = '1')
BEGIN
	UPDATE capspay.aa_bank
	set ach_file_header_record_type = '1',
	ach_file_header_priority_code = '01',
	ach_file_header_immediate_origin = CASE WHEN eor_id = 1 THEN '6952985403' WHEN eor_id = 3 then '2274217256' end,
	ach_file_header_immediate_origin_name = CASE WHEN EOR_ID = 1 THEN 'NEW CAPS LLC' ELSE 'NEW PAYROLL' END,
	ach_file_header_immediate_destination = ' 111000025',
	Ach_File_Header_Immediate_Destination_Name = left(BANK_NAME, 23),
	ach_file_header_record_size = '094',
	Ach_File_Header_Block_Factor = '10',
	ach_file_header_format_code = '1',
	ach_file_header_file_id_modifier = 'A',
	Ach_File_Header_Create_Date = '2017-01-23',
	ach_file_header_create_time = '0730',
	ach_batch_header_record_type = '5',
	ach_batch_header_service_class_code = '200',
	ach_batch_header_company_name = CASE WHEN EOR_ID = 1 THEN 'NEW CAPS LLC' ELSE 'NEW PAYROLL' END,
	ach_batch_header_company_id = CASE WHEN eor_id = 1 THEN '2274217142' WHEN eor_id = 3 then '2274217256' end,
	[Ach_Batch_Header_Origin_Status_Code] = '1',
	[Ach_Batch_Header_Origin_DFI]= left(bank_route, 8), 
	ach_batch_header_standard_entry_class_code = 'PPD',
	ach_batch_header_company_ENTry_description = 'PR DEPOSIT',
	ach_entry_detail_record_type = '6',
	[Ach_Entry_Detail_Transaction_Code] = '22',
	ach_entry_detail_trace_number = bank_route,
	[Ach_Entry_Detail_Addenda_Record_Indicator] =0,
	ach_batch_control_record_type = '8',
	[Ach_Batch_Control_Service_Class_Code] = '200',
	ach_file_control_record_type = '9',
	[Ach_Batch_Control_Entry_Addenda_Count] = 0,
	Ach_Batch_Control_Origin_DFI= left(bank_route, 8),
	[Ach_File_Control_Entry_Addenda_Count] = 0,
	[Ach_Batch_Control_Company_Identification] = CASE WHEN eor_id = 1 THEN '2274217142' WHEN eor_id = 3 then '2274217256' end
	where is_deleted = 0 and eor_id in (1, 3);
END



