CREATE TABLE [CapsPay].[Aa_Bank]
(
[Bank_Id] [tinyint] NOT NULL IDENTITY(52, 1) NOT FOR REPLICATION,
[Eor_Id] [tinyint] NULL CONSTRAINT [DF_Aa_Bank_Eor_Id] DEFAULT ((0)),
[Bank_No] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Disbursement_Type] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_Aa_Bank_Disbursement_Type] DEFAULT ('B'),
[Bank_Name] [varchar] (35) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Bank_Account] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (35) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Bank_Route] [varchar] (9) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Gl_Acct] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Acct_Type] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Curr_Code] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Stmt_Begin] [datetime] NULL,
[Next_Comp] [int] NULL CONSTRAINT [DF_Aa_Bank_Next_Comp] DEFAULT ((0)),
[Next_Hand] [int] NULL CONSTRAINT [DF_Aa_Bank_Next_Hand] DEFAULT ((0)),
[Next_Trs_No] [int] NULL CONSTRAINT [DF_Aa_Bank_Next_Trs_No] DEFAULT ((0)),
[Next_Dep_No] [int] NULL CONSTRAINT [DF_Aa_Bank_Next_Dep_No] DEFAULT ((0)),
[Is_Auto_Dep_No] [bit] NULL CONSTRAINT [DF_Aa_Bank_Is_Auto_Dep_No] DEFAULT ((0)),
[Is_Share] [bit] NULL CONSTRAINT [DF_Aa_Bank_Is_Share] DEFAULT ((0)),
[Is_Use_Ap] [bit] NULL CONSTRAINT [DF_Aa_Bank_Is_Use_Ap] DEFAULT ((0)),
[Is_Use_Pr] [bit] NULL CONSTRAINT [DF_Aa_Bank_Is_Use_Pr] DEFAULT ((0)),
[Is_Use_Ar_So] [bit] NULL CONSTRAINT [DF_Aa_Bank_Is_Use_Ar_So] DEFAULT ((0)),
[Max_Comp] [decimal] (18, 4) NULL CONSTRAINT [DF_Aa_Bank_Max_Comp] DEFAULT ((0.0000)),
[Max_Hand] [decimal] (18, 4) NULL CONSTRAINT [DF_Aa_Bank_Max_Hand] DEFAULT ((0.0000)),
[Branch_No] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[City] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[State] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Zip] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Country] [varchar] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Trace_No] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Chk_Format] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Signature] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[File_Name] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Pos_Pay] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Next_Batch] [int] NULL CONSTRAINT [DF_Aa_Bank_Next_Batch] DEFAULT ((0)),
[Export_Dir_Ap] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Export_Dir_Pr] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Ach_Dir] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Ach_Offset] [bit] NULL CONSTRAINT [DF_Aa_Bank_Is_Ach_Offset] DEFAULT ((0)),
[Ach_Route] [varchar] (9) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Ach_Zero_Debit] [bit] NULL CONSTRAINT [DF_Aa_Bank_Is_Ach_Zero_Debit] DEFAULT ((0)),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Aa_Bank_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Aa_Bank_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL CONSTRAINT [DF_Aa_Bank_Updated_By] DEFAULT ((0)),
[Ach_Prefix] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__Aa_Bank__Ach_Pre__662FEF45] DEFAULT (''),
[Ach_Next_Batch_Id] [int] NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Nex__681837B7] DEFAULT ((0)),
[Ach_Description] [varchar] (35) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Des__6A008029] DEFAULT (''),
[Ach_File_Header_Record_Type] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Fil__6BE8C89B] DEFAULT (''),
[Ach_File_Header_Priority_Code] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Fil__6DD1110D] DEFAULT (''),
[Ach_File_Header_Immediate_Origin] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Fil__6FB9597F] DEFAULT (''),
[Ach_File_Header_Immediate_Origin_Name] [varchar] (23) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Fil__71A1A1F1] DEFAULT (''),
[Ach_File_Header_Immediate_Destination] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Fil__7389EA63] DEFAULT (''),
[Ach_File_Header_Immediate_Destination_Name] [varchar] (23) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Fil__757232D5] DEFAULT (''),
[Ach_File_Header_Create_Date] [date] NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Fil__775A7B47] DEFAULT (''),
[Ach_File_Header_Create_Time] [char] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Fil__7942C3B9] DEFAULT (''),
[Ach_File_Header_File_Id_Modifier] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Fil__7B2B0C2B] DEFAULT (''),
[Ach_File_Header_Record_Size] [char] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Fil__7D13549D] DEFAULT ('094'),
[Ach_File_Header_Block_Factor] [char] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Fil__7EFB9D0F] DEFAULT ('10'),
[Ach_File_Header_Format_Code] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Fil__00E3E581] DEFAULT ('1'),
[Ach_File_Header_Reference_Code] [char] (8) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Fil__02CC2DF3] DEFAULT (''),
[Ach_Batch_Header_Record_Type] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Bat__04B47665] DEFAULT ('5'),
[Ach_Batch_Header_Service_Class_Code] [char] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Bat__069CBED7] DEFAULT ('200'),
[Ach_Batch_Header_Company_Name] [char] (16) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Bat__08850749] DEFAULT (''),
[Ach_Batch_Header_Discretionary_Data] [char] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Bat__0A6D4FBB] DEFAULT (''),
[Ach_Batch_Header_Company_Id] [char] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Bat__0C55982D] DEFAULT (''),
[Ach_Batch_Header_Standard_Entry_Class_Code] [char] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Bat__0E3DE09F] DEFAULT ('PPD'),
[Ach_Batch_Header_Company_Entry_Description] [char] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Bat__10262911] DEFAULT (''),
[Ach_Batch_Header_Descriptive_Date] [char] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Bat__120E7183] DEFAULT (''),
[Ach_Batch_Header_Effective_Entry_Date] [char] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Bat__13F6B9F5] DEFAULT (''),
[Ach_Batch_Header_Settlement_Julian_Date] [char] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Bat__15DF0267] DEFAULT (''),
[Ach_Batch_Header_Origin_Status_Code] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Bat__17C74AD9] DEFAULT ('1'),
[Ach_Batch_Header_Origin_DFI] [char] (8) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Bat__19AF934B] DEFAULT (''),
[Ach_Batch_Header_Batch_Number] [int] NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Bat__1B97DBBD] DEFAULT ((0)),
[Ach_Entry_Detail_Record_Type] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Ent__1D80242F] DEFAULT ('6'),
[Ach_Entry_Detail_Transaction_Code] [char] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Ent__1F686CA1] DEFAULT ('22'),
[Ach_Entry_Detail_Receiving_DFI] [char] (8) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Ent__2150B513] DEFAULT (''),
[Ach_Entry_Detail_Check_Digit] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Ent__2338FD85] DEFAULT (''),
[Ach_Entry_Detail_DFI_Account_Number] [char] (17) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Ent__252145F7] DEFAULT (''),
[Ach_Entry_Detail_Discretionary_Data] [char] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Ent__27098E69] DEFAULT (''),
[Ach_Entry_Detail_Addenda_Record_Indicator] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Ent__28F1D6DB] DEFAULT ('0'),
[Ach_Entry_Detail_Individual_ID_Source] [tinyint] NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Ent__2ADA1F4D] DEFAULT ((0)),
[Ach_Entry_Detail_Trace_Number] [char] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Ent__2CC267BF] DEFAULT (''),
[Ach_Batch_Control_Record_Type] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Bat__2EAAB031] DEFAULT ('8'),
[Ach_Batch_Control_Service_Class_Code] [char] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Bat__3092F8A3] DEFAULT ('200'),
[Ach_Batch_Control_Entry_Addenda_Count] [decimal] (10, 0) NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Bat__327B4115] DEFAULT ((0)),
[Ach_Batch_Control_Entry_Hash] [int] NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Bat__34638987] DEFAULT ((0)),
[Ach_Batch_Control_Total_Debit_Entry_Dollar_Amount] [decimal] (20, 2) NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Bat__364BD1F9] DEFAULT ((0)),
[Ach_Batch_Control_Total_Credit_Entry_Dollar_Amount] [decimal] (20, 2) NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Bat__38341A6B] DEFAULT ((0)),
[Ach_Batch_Control_Company_Identification] [char] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Bat__3A1C62DD] DEFAULT (''),
[Ach_Batch_Control_Message_Authenication_Code] [char] (19) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Bat__3C04AB4F] DEFAULT (''),
[Ach_Batch_Control_Reserved] [char] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Bat__3DECF3C1] DEFAULT (''),
[Ach_Batch_Control_Origin_DFI] [char] (8) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Bat__3FD53C33] DEFAULT (''),
[Ach_Batch_Control_Batch_Number] [decimal] (7, 0) NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Bat__41BD84A5] DEFAULT ((0)),
[Ach_File_Control_Record_Type] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Fil__43A5CD17] DEFAULT ('9'),
[Ach_File_Control_Batch_Count] [decimal] (6, 0) NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Fil__458E1589] DEFAULT ((0)),
[Ach_File_Control_Block_Count] [decimal] (6, 0) NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Fil__47765DFB] DEFAULT ((0)),
[Ach_File_Control_Entry_Addenda_Count] [decimal] (8, 0) NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Fil__495EA66D] DEFAULT ((0)),
[Ach_File_Control_Entry_Hash] [decimal] (10, 0) NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Fil__4B46EEDF] DEFAULT ((0)),
[Ach_File_Control_Total_Debit_Entry_Dollar_Amount_In_File] [decimal] (12, 2) NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Fil__4D2F3751] DEFAULT ((0)),
[Ach_File_Control_Total_Credit_Entry_Dollar_Amount_In_File] [decimal] (12, 2) NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Fil__4F177FC3] DEFAULT ((0)),
[Ach_File_Control_Reserved] [char] (39) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Fil__50FFC835] DEFAULT (''),
[Ach_Include_Debit_Entry_Record] [tinyint] NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Inc__52E810A7] DEFAULT ((0)),
[Ach_Include_Blocking_Factor_Record] [tinyint] NOT NULL CONSTRAINT [DF__Aa_Bank__Ach_Inc__54D05919] DEFAULT ((0)),
[Dd_Batch_Num] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Aa_Bank] PRIMARY KEY CLUSTERED 
(
	[Bank_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Aa_Bank] )
--)
--GO
ALTER TABLE [CapsPay].[Aa_Bank] WITH NOCHECK ADD CONSTRAINT [FK_Aa_Bank_Eor_Id_Aa_Eor] FOREIGN KEY ([Eor_Id]) REFERENCES [CapsPay].[Aa_Eor] ([Eor_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER CapsPay.utrig_Aa_Bank
ON CapsPay.Aa_Bank
AFTER UPDATE
AS
BEGIN
    INSERT INTO Caps_Pay_Payroll_History.HIST.Aa_Bank
    (
        Bank_Id,
        Eor_Id,
        Bank_No,
        Disbursement_Type,
        Bank_Name,
        Bank_Account,
        Description,
        Bank_Route,
        Gl_Acct,
        Acct_Type,
        Curr_Code,
        Stmt_Begin,
        Next_Comp,
        Next_Hand,
        Next_Trs_No,
        Next_Dep_No,
        Is_Auto_Dep_No,
        Is_Share,
        Is_Use_Ap,
        Is_Use_Pr,
        Is_Use_Ar_So,
        Max_Comp,
        Max_Hand,
        Branch_No,
        City,
        State,
        Zip,
        Country,
        Trace_No,
        Chk_Format,
        Signature,
        File_Name,
        Pos_Pay,
        Next_Batch,
        Export_Dir_Ap,
        Export_Dir_Pr,
        Ach_Dir,
        Is_Ach_Offset,
        Ach_Route,
        Is_Ach_Zero_Debit,
        Is_Deleted,
        Update_Count,
        Created_On,
        Updated_On,
        Updated_By,
        Ach_Prefix,
        Ach_Next_Batch_Id,
        Ach_Description,
        Ach_File_Header_Record_Type,
        Ach_File_Header_Priority_Code,
        Ach_File_Header_Immediate_Origin,
        Ach_File_Header_Immediate_Origin_Name,
        Ach_File_Header_Immediate_Destination,
        Ach_File_Header_Immediate_Destination_Name,
        Ach_File_Header_Create_Date,
        Ach_File_Header_Create_Time,
        Ach_File_Header_File_Id_Modifier,
        Ach_File_Header_Record_Size,
        Ach_File_Header_Block_Factor,
        Ach_File_Header_Format_Code,
        Ach_File_Header_Reference_Code,
        Ach_Batch_Header_Record_Type,
        Ach_Batch_Header_Service_Class_Code,
        Ach_Batch_Header_Company_Name,
        Ach_Batch_Header_Discretionary_Data,
        Ach_Batch_Header_Company_Id,
        Ach_Batch_Header_Standard_Entry_Class_Code,
        Ach_Batch_Header_Company_Entry_Description,
        Ach_Batch_Header_Descriptive_Date,
        Ach_Batch_Header_Effective_Entry_Date,
        Ach_Batch_Header_Settlement_Julian_Date,
        Ach_Batch_Header_Origin_Status_Code,
        Ach_Batch_Header_Origin_DFI,
        Ach_Batch_Header_Batch_Number,
        Ach_Entry_Detail_Record_Type,
        Ach_Entry_Detail_Transaction_Code,
        Ach_Entry_Detail_Receiving_DFI,
        Ach_Entry_Detail_Check_Digit,
        Ach_Entry_Detail_DFI_Account_Number,
        Ach_Entry_Detail_Discretionary_Data,
        Ach_Entry_Detail_Addenda_Record_Indicator,
        Ach_Entry_Detail_Individual_ID_Source,
        Ach_Entry_Detail_Trace_Number,
        Ach_Batch_Control_Record_Type,
        Ach_Batch_Control_Service_Class_Code,
        Ach_Batch_Control_Entry_Addenda_Count,
        Ach_Batch_Control_Entry_Hash,
        Ach_Batch_Control_Total_Debit_Entry_Dollar_Amount,
        Ach_Batch_Control_Total_Credit_Entry_Dollar_Amount,
        Ach_Batch_Control_Company_Identification,
        Ach_Batch_Control_Message_Authenication_Code,
        Ach_Batch_Control_Reserved,
        Ach_Batch_Control_Origin_DFI,
        Ach_Batch_Control_Batch_Number,
        Ach_File_Control_Record_Type,
        Ach_File_Control_Batch_Count,
        Ach_File_Control_Block_Count,
        Ach_File_Control_Entry_Addenda_Count,
        Ach_File_Control_Entry_Hash,
        Ach_File_Control_Total_Debit_Entry_Dollar_Amount_In_File,
        Ach_File_Control_Total_Credit_Entry_Dollar_Amount_In_File,
        Ach_File_Control_Reserved,
        Ach_Include_Debit_Entry_Record,
        Ach_Include_Blocking_Factor_Record,
        Dd_Batch_Num,
        Valid_From,
        Valid_To
    )
    SELECT dd.Bank_Id,
           dd.Eor_Id,
           dd.Bank_No,
           dd.Disbursement_Type,
           dd.Bank_Name,
           dd.Bank_Account,
           dd.Description,
           dd.Bank_Route,
           dd.Gl_Acct,
           dd.Acct_Type,
           dd.Curr_Code,
           dd.Stmt_Begin,
           dd.Next_Comp,
           dd.Next_Hand,
           dd.Next_Trs_No,
           dd.Next_Dep_No,
           dd.Is_Auto_Dep_No,
           dd.Is_Share,
           dd.Is_Use_Ap,
           dd.Is_Use_Pr,
           dd.Is_Use_Ar_So,
           dd.Max_Comp,
           dd.Max_Hand,
           dd.Branch_No,
           dd.City,
           dd.State,
           dd.Zip,
           dd.Country,
           dd.Trace_No,
           dd.Chk_Format,
           dd.Signature,
           dd.File_Name,
           dd.Pos_Pay,
           dd.Next_Batch,
           dd.Export_Dir_Ap,
           dd.Export_Dir_Pr,
           dd.Ach_Dir,
           dd.Is_Ach_Offset,
           dd.Ach_Route,
           dd.Is_Ach_Zero_Debit,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Created_On,
           dd.Updated_On,
           dd.Updated_By,
           dd.Ach_Prefix,
           dd.Ach_Next_Batch_Id,
           dd.Ach_Description,
           dd.Ach_File_Header_Record_Type,
           dd.Ach_File_Header_Priority_Code,
           dd.Ach_File_Header_Immediate_Origin,
           dd.Ach_File_Header_Immediate_Origin_Name,
           dd.Ach_File_Header_Immediate_Destination,
           dd.Ach_File_Header_Immediate_Destination_Name,
           dd.Ach_File_Header_Create_Date,
           dd.Ach_File_Header_Create_Time,
           dd.Ach_File_Header_File_Id_Modifier,
           dd.Ach_File_Header_Record_Size,
           dd.Ach_File_Header_Block_Factor,
           dd.Ach_File_Header_Format_Code,
           dd.Ach_File_Header_Reference_Code,
           dd.Ach_Batch_Header_Record_Type,
           dd.Ach_Batch_Header_Service_Class_Code,
           dd.Ach_Batch_Header_Company_Name,
           dd.Ach_Batch_Header_Discretionary_Data,
           dd.Ach_Batch_Header_Company_Id,
           dd.Ach_Batch_Header_Standard_Entry_Class_Code,
           dd.Ach_Batch_Header_Company_Entry_Description,
           dd.Ach_Batch_Header_Descriptive_Date,
           dd.Ach_Batch_Header_Effective_Entry_Date,
           dd.Ach_Batch_Header_Settlement_Julian_Date,
           dd.Ach_Batch_Header_Origin_Status_Code,
           dd.Ach_Batch_Header_Origin_DFI,
           dd.Ach_Batch_Header_Batch_Number,
           dd.Ach_Entry_Detail_Record_Type,
           dd.Ach_Entry_Detail_Transaction_Code,
           dd.Ach_Entry_Detail_Receiving_DFI,
           dd.Ach_Entry_Detail_Check_Digit,
           dd.Ach_Entry_Detail_DFI_Account_Number,
           dd.Ach_Entry_Detail_Discretionary_Data,
           dd.Ach_Entry_Detail_Addenda_Record_Indicator,
           dd.Ach_Entry_Detail_Individual_ID_Source,
           dd.Ach_Entry_Detail_Trace_Number,
           dd.Ach_Batch_Control_Record_Type,
           dd.Ach_Batch_Control_Service_Class_Code,
           dd.Ach_Batch_Control_Entry_Addenda_Count,
           dd.Ach_Batch_Control_Entry_Hash,
           dd.Ach_Batch_Control_Total_Debit_Entry_Dollar_Amount,
           dd.Ach_Batch_Control_Total_Credit_Entry_Dollar_Amount,
           dd.Ach_Batch_Control_Company_Identification,
           dd.Ach_Batch_Control_Message_Authenication_Code,
           dd.Ach_Batch_Control_Reserved,
           dd.Ach_Batch_Control_Origin_DFI,
           dd.Ach_Batch_Control_Batch_Number,
           dd.Ach_File_Control_Record_Type,
           dd.Ach_File_Control_Batch_Count,
           dd.Ach_File_Control_Block_Count,
           dd.Ach_File_Control_Entry_Addenda_Count,
           dd.Ach_File_Control_Entry_Hash,
           dd.Ach_File_Control_Total_Debit_Entry_Dollar_Amount_In_File,
           dd.Ach_File_Control_Total_Credit_Entry_Dollar_Amount_In_File,
           dd.Ach_File_Control_Reserved,
           dd.Ach_Include_Debit_Entry_Record,
           dd.Ach_Include_Blocking_Factor_Record,
           dd.Dd_Batch_Num,
           dd.Valid_From,
           dd.Valid_To
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Bank_Id = dd.Bank_Id
    WHERE (
              ISNULL(id.Eor_Id, 0) != ISNULL(dd.Eor_Id, 0)
              OR ISNULL(id.Bank_No, '') != ISNULL(dd.Bank_No, '')
              OR ISNULL(id.Disbursement_Type, '') != ISNULL(dd.Disbursement_Type, '')
              OR ISNULL(id.Bank_Name, '') != ISNULL(dd.Bank_Name, '')
              OR ISNULL(id.Bank_Account, '') != ISNULL(dd.Bank_Account, '')
              OR ISNULL(id.Description, '') != ISNULL(dd.Description, '')
              OR ISNULL(id.Bank_Route, '') != ISNULL(dd.Bank_Route, '')
              OR ISNULL(id.Gl_Acct, '') != ISNULL(dd.Gl_Acct, '')
              OR ISNULL(id.Acct_Type, '') != ISNULL(dd.Acct_Type, '')
              OR ISNULL(id.Curr_Code, '') != ISNULL(dd.Curr_Code, '')
              OR ISNULL(id.Stmt_Begin, '') != ISNULL(dd.Stmt_Begin, '')
              OR ISNULL(id.Next_Comp, 0) != ISNULL(dd.Next_Comp, 0)
              OR ISNULL(id.Next_Hand, 0) != ISNULL(dd.Next_Hand, 0)
              OR ISNULL(id.Next_Trs_No, 0) != ISNULL(dd.Next_Trs_No, 0)
              OR ISNULL(id.Next_Dep_No, 0) != ISNULL(dd.Next_Dep_No, 0)
              OR ISNULL(id.Is_Auto_Dep_No, 0) != ISNULL(dd.Is_Auto_Dep_No, 0)
              OR ISNULL(id.Is_Share, 0) != ISNULL(dd.Is_Share, 0)
              OR ISNULL(id.Is_Use_Ap, 0) != ISNULL(dd.Is_Use_Ap, 0)
              OR ISNULL(id.Is_Use_Pr, 0) != ISNULL(dd.Is_Use_Pr, 0)
              OR ISNULL(id.Is_Use_Ar_So, 0) != ISNULL(dd.Is_Use_Ar_So, 0)
              OR ISNULL(id.Max_Comp, 0) != ISNULL(dd.Max_Comp, 0)
              OR ISNULL(id.Max_Hand, 0) != ISNULL(dd.Max_Hand, 0)
              OR ISNULL(id.Branch_No, '') != ISNULL(dd.Branch_No, '')
              OR ISNULL(id.City, '') != ISNULL(dd.City, '')
              OR ISNULL(id.State, '') != ISNULL(dd.State, '')
              OR ISNULL(id.Zip, '') != ISNULL(dd.Zip, '')
              OR ISNULL(id.Country, '') != ISNULL(dd.Country, '')
              OR ISNULL(id.Trace_No, '') != ISNULL(dd.Trace_No, '')
              OR ISNULL(id.Chk_Format, '') != ISNULL(dd.Chk_Format, '')
              OR ISNULL(id.Signature, '') != ISNULL(dd.Signature, '')
              OR ISNULL(id.File_Name, '') != ISNULL(dd.File_Name, '')
              OR ISNULL(id.Pos_Pay, '') != ISNULL(dd.Pos_Pay, '')
              OR ISNULL(id.Next_Batch, 0) != ISNULL(dd.Next_Batch, 0)
              OR ISNULL(id.Export_Dir_Ap, '') != ISNULL(dd.Export_Dir_Ap, '')
              OR ISNULL(id.Export_Dir_Pr, '') != ISNULL(dd.Export_Dir_Pr, '')
              OR ISNULL(id.Ach_Dir, '') != ISNULL(dd.Ach_Dir, '')
              OR ISNULL(id.Is_Ach_Offset, 0) != ISNULL(dd.Is_Ach_Offset, 0)
              OR ISNULL(id.Ach_Route, '') != ISNULL(dd.Ach_Route, '')
              OR ISNULL(id.Is_Ach_Zero_Debit, 0) != ISNULL(dd.Is_Ach_Zero_Debit, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Ach_Prefix, '') != ISNULL(dd.Ach_Prefix, '')
              OR ISNULL(id.Ach_Next_Batch_Id, 0) != ISNULL(dd.Ach_Next_Batch_Id, 0)
              OR ISNULL(id.Ach_Description, '') != ISNULL(dd.Ach_Description, '')
              OR ISNULL(id.Ach_File_Header_Record_Type, '') != ISNULL(dd.Ach_File_Header_Record_Type, '')
              OR ISNULL(id.Ach_File_Header_Priority_Code, '') != ISNULL(dd.Ach_File_Header_Priority_Code, '')
              OR ISNULL(id.Ach_File_Header_Immediate_Origin, '') != ISNULL(dd.Ach_File_Header_Immediate_Origin, '')
              OR ISNULL(id.Ach_File_Header_Immediate_Origin_Name, '') != ISNULL(
                                                                                   dd.Ach_File_Header_Immediate_Origin_Name,
                                                                                   ''
                                                                               )
              OR ISNULL(id.Ach_File_Header_Immediate_Destination, '') != ISNULL(
                                                                                   dd.Ach_File_Header_Immediate_Destination,
                                                                                   ''
                                                                               )
              OR ISNULL(id.Ach_File_Header_Immediate_Destination_Name, '') != ISNULL(
                                                                                        dd.Ach_File_Header_Immediate_Destination_Name,
                                                                                        ''
                                                                                    )
              OR ISNULL(id.Ach_File_Header_Create_Date, '') != ISNULL(dd.Ach_File_Header_Create_Date, '')
              OR ISNULL(id.Ach_File_Header_Create_Time, '') != ISNULL(dd.Ach_File_Header_Create_Time, '')
              OR ISNULL(id.Ach_File_Header_File_Id_Modifier, '') != ISNULL(dd.Ach_File_Header_File_Id_Modifier, '')
              OR ISNULL(id.Ach_File_Header_Record_Size, '') != ISNULL(dd.Ach_File_Header_Record_Size, '')
              OR ISNULL(id.Ach_File_Header_Block_Factor, '') != ISNULL(dd.Ach_File_Header_Block_Factor, '')
              OR ISNULL(id.Ach_File_Header_Format_Code, '') != ISNULL(dd.Ach_File_Header_Format_Code, '')
              OR ISNULL(id.Ach_File_Header_Reference_Code, '') != ISNULL(dd.Ach_File_Header_Reference_Code, '')
              OR ISNULL(id.Ach_Batch_Header_Record_Type, '') != ISNULL(dd.Ach_Batch_Header_Record_Type, '')
              OR ISNULL(id.Ach_Batch_Header_Service_Class_Code, '') != ISNULL(
                                                                                 dd.Ach_Batch_Header_Service_Class_Code,
                                                                                 ''
                                                                             )
              OR ISNULL(id.Ach_Batch_Header_Company_Name, '') != ISNULL(dd.Ach_Batch_Header_Company_Name, '')
              OR ISNULL(id.Ach_Batch_Header_Discretionary_Data, '') != ISNULL(
                                                                                 dd.Ach_Batch_Header_Discretionary_Data,
                                                                                 ''
                                                                             )
              OR ISNULL(id.Ach_Batch_Header_Company_Id, '') != ISNULL(dd.Ach_Batch_Header_Company_Id, '')
              OR ISNULL(id.Ach_Batch_Header_Standard_Entry_Class_Code, '') != ISNULL(
                                                                                        dd.Ach_Batch_Header_Standard_Entry_Class_Code,
                                                                                        ''
                                                                                    )
              OR ISNULL(id.Ach_Batch_Header_Company_Entry_Description, '') != ISNULL(
                                                                                        dd.Ach_Batch_Header_Company_Entry_Description,
                                                                                        ''
                                                                                    )
              OR ISNULL(id.Ach_Batch_Header_Descriptive_Date, '') != ISNULL(dd.Ach_Batch_Header_Descriptive_Date, '')
              OR ISNULL(id.Ach_Batch_Header_Effective_Entry_Date, '') != ISNULL(
                                                                                   dd.Ach_Batch_Header_Effective_Entry_Date,
                                                                                   ''
                                                                               )
              OR ISNULL(id.Ach_Batch_Header_Settlement_Julian_Date, '') != ISNULL(
                                                                                     dd.Ach_Batch_Header_Settlement_Julian_Date,
                                                                                     ''
                                                                                 )
              OR ISNULL(id.Ach_Batch_Header_Origin_Status_Code, '') != ISNULL(
                                                                                 dd.Ach_Batch_Header_Origin_Status_Code,
                                                                                 ''
                                                                             )
              OR ISNULL(id.Ach_Batch_Header_Origin_DFI, '') != ISNULL(dd.Ach_Batch_Header_Origin_DFI, '')
              OR ISNULL(id.Ach_Batch_Header_Batch_Number, 0) != ISNULL(dd.Ach_Batch_Header_Batch_Number, 0)
              OR ISNULL(id.Ach_Entry_Detail_Record_Type, '') != ISNULL(dd.Ach_Entry_Detail_Record_Type, '')
              OR ISNULL(id.Ach_Entry_Detail_Transaction_Code, '') != ISNULL(dd.Ach_Entry_Detail_Transaction_Code, '')
              OR ISNULL(id.Ach_Entry_Detail_Receiving_DFI, '') != ISNULL(dd.Ach_Entry_Detail_Receiving_DFI, '')
              OR ISNULL(id.Ach_Entry_Detail_Check_Digit, '') != ISNULL(dd.Ach_Entry_Detail_Check_Digit, '')
              OR ISNULL(id.Ach_Entry_Detail_DFI_Account_Number, '') != ISNULL(
                                                                                 dd.Ach_Entry_Detail_DFI_Account_Number,
                                                                                 ''
                                                                             )
              OR ISNULL(id.Ach_Entry_Detail_Discretionary_Data, '') != ISNULL(
                                                                                 dd.Ach_Entry_Detail_Discretionary_Data,
                                                                                 ''
                                                                             )
              OR ISNULL(id.Ach_Entry_Detail_Addenda_Record_Indicator, '') != ISNULL(
                                                                                       dd.Ach_Entry_Detail_Addenda_Record_Indicator,
                                                                                       ''
                                                                                   )
              OR ISNULL(id.Ach_Entry_Detail_Individual_ID_Source, 0) != ISNULL(
                                                                                  dd.Ach_Entry_Detail_Individual_ID_Source,
                                                                                  0
                                                                              )
              OR ISNULL(id.Ach_Entry_Detail_Trace_Number, '') != ISNULL(dd.Ach_Entry_Detail_Trace_Number, '')
              OR ISNULL(id.Ach_Batch_Control_Record_Type, '') != ISNULL(dd.Ach_Batch_Control_Record_Type, '')
              OR ISNULL(id.Ach_Batch_Control_Service_Class_Code, '') != ISNULL(
                                                                                  dd.Ach_Batch_Control_Service_Class_Code,
                                                                                  ''
                                                                              )
              OR ISNULL(id.Ach_Batch_Control_Entry_Addenda_Count, 0) != ISNULL(
                                                                                  dd.Ach_Batch_Control_Entry_Addenda_Count,
                                                                                  0
                                                                              )
              OR ISNULL(id.Ach_Batch_Control_Entry_Hash, 0) != ISNULL(dd.Ach_Batch_Control_Entry_Hash, 0)
              OR ISNULL(id.Ach_Batch_Control_Total_Debit_Entry_Dollar_Amount, 0) != ISNULL(
                                                                                              dd.Ach_Batch_Control_Total_Debit_Entry_Dollar_Amount,
                                                                                              0
                                                                                          )
              OR ISNULL(id.Ach_Batch_Control_Total_Credit_Entry_Dollar_Amount, 0) != ISNULL(
                                                                                               dd.Ach_Batch_Control_Total_Credit_Entry_Dollar_Amount,
                                                                                               0
                                                                                           )
              OR ISNULL(id.Ach_Batch_Control_Company_Identification, '') != ISNULL(
                                                                                      dd.Ach_Batch_Control_Company_Identification,
                                                                                      ''
                                                                                  )
              OR ISNULL(id.Ach_Batch_Control_Message_Authenication_Code, '') != ISNULL(
                                                                                          dd.Ach_Batch_Control_Message_Authenication_Code,
                                                                                          ''
                                                                                      )
              OR ISNULL(id.Ach_Batch_Control_Reserved, '') != ISNULL(dd.Ach_Batch_Control_Reserved, '')
              OR ISNULL(id.Ach_Batch_Control_Origin_DFI, '') != ISNULL(dd.Ach_Batch_Control_Origin_DFI, '')
              OR ISNULL(id.Ach_Batch_Control_Batch_Number, 0) != ISNULL(dd.Ach_Batch_Control_Batch_Number, 0)
              OR ISNULL(id.Ach_File_Control_Record_Type, '') != ISNULL(dd.Ach_File_Control_Record_Type, '')
              OR ISNULL(id.Ach_File_Control_Batch_Count, 0) != ISNULL(dd.Ach_File_Control_Batch_Count, 0)
              OR ISNULL(id.Ach_File_Control_Block_Count, 0) != ISNULL(dd.Ach_File_Control_Block_Count, 0)
              OR ISNULL(id.Ach_File_Control_Entry_Addenda_Count, 0) != ISNULL(
                                                                                 dd.Ach_File_Control_Entry_Addenda_Count,
                                                                                 0
                                                                             )
              OR ISNULL(id.Ach_File_Control_Entry_Hash, 0) != ISNULL(dd.Ach_File_Control_Entry_Hash, 0)
              OR ISNULL(id.Ach_File_Control_Total_Debit_Entry_Dollar_Amount_In_File, 0) != ISNULL(
                                                                                                     dd.Ach_File_Control_Total_Debit_Entry_Dollar_Amount_In_File,
                                                                                                     0
                                                                                                 )
              OR ISNULL(id.Ach_File_Control_Total_Credit_Entry_Dollar_Amount_In_File, 0) != ISNULL(
                                                                                                      dd.Ach_File_Control_Total_Credit_Entry_Dollar_Amount_In_File,
                                                                                                      0
                                                                                                  )
              OR ISNULL(id.Ach_File_Control_Reserved, '') != ISNULL(dd.Ach_File_Control_Reserved, '')
              OR ISNULL(id.Ach_Include_Debit_Entry_Record, 0) != ISNULL(dd.Ach_Include_Debit_Entry_Record, 0)
              OR ISNULL(id.Ach_Include_Blocking_Factor_Record, 0) != ISNULL(dd.Ach_Include_Blocking_Factor_Record, 0)
              OR ISNULL(id.Dd_Batch_Num, 0) != ISNULL(dd.Dd_Batch_Num, 0)
              OR ISNULL(id.Valid_From, '') != ISNULL(dd.Valid_From, '')
              OR ISNULL(id.Valid_To, '') != ISNULL(dd.Valid_To, '')
          );
END;
GO