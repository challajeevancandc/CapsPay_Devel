CREATE TABLE [CapsPay].[Vi_Interface_Employee]
(
[Interface_Employee_Id] [int] NOT NULL IDENTITY(188933, 1) NOT FOR REPLICATION,
[Interface_Batch_Id] [bigint] NOT NULL,
[Ssn] [varchar] (11) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[First_Name] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Last_Name] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Middle_Initial] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Employee_Type] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Fed_Id] [varchar] (11) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Corp_Name] [varchar] (11) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Birth_Date] [date] NOT NULL,
[Addr_Line_1] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Addr_Line_2] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[City] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Zip] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Phone] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Gender] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Ethnicity] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[EEO1_Class] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Hire_Date] [date] NOT NULL,
[Rehire_Date] [date] NULL,
[Service_Date] [date] NULL,
[Term_Date] [date] NULL,
[Union_Id] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Tax_State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Eligible_For_Rehire] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Marital_Status] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Num_Allowances] [smallint] NOT NULL,
[Employee_Id] [int] NULL,
[Project_Employee_Id] [int] NULL,
[Eor_Employee_Id] [int] NULL,
[Eor_Loan_Out_Corp_Id] [int] NULL,
[Is_Deleted] [bit] NOT NULL CONSTRAINT [DF_Vi_Interface_Employee_Deleted] DEFAULT ((0)),
[Status] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Msg] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Misc_1_Info] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Misc_2_Info] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Misc_3_Info] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Misc_4_Info] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Department] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Team_Area] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Wt_Gl_Pr_Code] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Pay_Rate] [decimal] (20, 6) NULL,
[Performance_Type] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Pay_Frequency] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Email] [varchar] (60) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Citizen_Status] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Update_Count] [int] NOT NULL CONSTRAINT [DF_Vi_Interface_Employee_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL CONSTRAINT [DF_Vi_Interface_Employee_Created_On] DEFAULT (getdate()),
[Updated_On] [datetime] NULL CONSTRAINT [DF_Vi_Interface_Employee_Updated_On] DEFAULT (getdate()),
[Updated_By] [int] NOT NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Vi_Interface_Employee] ADD CONSTRAINT [PK__Vi_Inter__D1161C25FBB35574] PRIMARY KEY CLUSTERED  ([Interface_Employee_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [Ix_Vi_Interface_Employee_Vi_Interface_Batch] ON [CapsPay].[Vi_Interface_Employee] ([Interface_Batch_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [Ix_Vi_Interface_Employee] ON [CapsPay].[Vi_Interface_Employee] ([Ssn]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Vi_Interface_Employee_Interface_Batch_Id_Is_Deleted] ON [CapsPay].[Vi_Interface_Employee] ([Interface_Batch_Id], [Is_Deleted]) INCLUDE ([Ssn], [First_Name], [Last_Name], [Middle_Initial], [Employee_Type], [Fed_Id], [Corp_Name], [Birth_Date], [Addr_Line_1], [Addr_Line_2], [City], [State], [Zip], [Phone], [Gender], [Ethnicity], [EEO1_Class], [Hire_Date], [Rehire_Date], [Service_Date], [Term_Date], [Union_Id], [Tax_State], [Eligible_For_Rehire], [Marital_Status], [Num_Allowances], [Employee_Id], [Eor_Employee_Id], [Status], [Msg], [Update_Count], [Created_On], [Updated_On], [Updated_By]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Vi_Interface_Employee] WITH NOCHECK ADD CONSTRAINT [FK_Vi_Interface_Employee_Employee_Id_Em_Employee] FOREIGN KEY ([Employee_Id]) REFERENCES [CapsPay].[Em_Employee] ([Employee_Id])
GO
ALTER TABLE [CapsPay].[Vi_Interface_Employee] WITH NOCHECK ADD CONSTRAINT [FK_Vi_Interface_Employee_Eor_Employee_Id_Eo_Eor_Employee] FOREIGN KEY ([Eor_Employee_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee] ([Eor_Employee_Id])
GO
ALTER TABLE [CapsPay].[Vi_Interface_Employee] WITH NOCHECK ADD CONSTRAINT [FK_Vi_Interface_Employee_Eor_Loan_Out_Corp_Id_Eo_Eor_Loan_Out_Corp] FOREIGN KEY ([Eor_Loan_Out_Corp_Id]) REFERENCES [CapsPay].[Eo_Eor_Loan_Out_Corp] ([Eor_Loan_Out_Corp_Id])
GO
ALTER TABLE [CapsPay].[Vi_Interface_Employee] WITH NOCHECK ADD CONSTRAINT [FK_Vi_Interface_Employee_Interface_Batch_Id_Vi_Interface_Batch] FOREIGN KEY ([Interface_Batch_Id]) REFERENCES [CapsPay].[Vi_Interface_Batch] ([Interface_Batch_Id])
GO
ALTER TABLE [CapsPay].[Vi_Interface_Employee] WITH NOCHECK ADD CONSTRAINT [Fk_Vi_Interface_Employee_Vi_Interface_Batch] FOREIGN KEY ([Interface_Batch_Id]) REFERENCES [CapsPay].[Vi_Interface_Batch] ([Interface_Batch_Id])
GO
ALTER TABLE [CapsPay].[Vi_Interface_Employee] WITH NOCHECK ADD CONSTRAINT [FK_Vi_Interface_Employee_Project_Employee_Id_Em_Project_Employee] FOREIGN KEY ([Project_Employee_Id]) REFERENCES [CapsPay].[Em_Project_Employee] ([Project_Employee_Id])
GO
