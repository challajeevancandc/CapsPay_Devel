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
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER CapsPay.utrig_Vi_Interface_Employee
ON CapsPay.Vi_Interface_Employee
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Vi_Interface_Employee (Interface_Employee_Id,
                                                                     Interface_Batch_Id,
                                                                     Ssn,
                                                                     First_Name,
                                                                     Last_Name,
                                                                     Middle_Initial,
                                                                     Employee_Type,
                                                                     Fed_Id,
                                                                     Corp_Name,
                                                                     Birth_Date,
                                                                     Addr_Line_1,
                                                                     Addr_Line_2,
                                                                     City,
                                                                     State,
                                                                     Zip,
                                                                     Phone,
                                                                     Gender,
                                                                     Ethnicity,
                                                                     EEO1_Class,
                                                                     Hire_Date,
                                                                     Rehire_Date,
                                                                     Service_Date,
                                                                     Term_Date,
                                                                     Union_Id,
                                                                     Tax_State,
                                                                     Eligible_For_Rehire,
                                                                     Marital_Status,
                                                                     Num_Allowances,
                                                                     Employee_Id,
                                                                     Project_Employee_Id,
                                                                     Eor_Employee_Id,
                                                                     Eor_Loan_Out_Corp_Id,
                                                                     Is_Deleted,
                                                                     Status,
                                                                     Msg,
                                                                     Misc_1_Info,
                                                                     Misc_2_Info,
                                                                     Misc_3_Info,
                                                                     Misc_4_Info,
                                                                     Department,
                                                                     Team_Area,
                                                                     Wt_Gl_Pr_Code,
                                                                     Pay_Rate,
                                                                     Performance_Type,
                                                                     Pay_Frequency,
                                                                     Email,
                                                                     Citizen_Status,
                                                                     Update_Count,
                                                                     Created_On,
                                                                     Updated_On,
                                                                     Updated_By)
    SELECT      dd.Interface_Employee_Id,
                dd.Interface_Batch_Id,
                dd.Ssn,
                dd.First_Name,
                dd.Last_Name,
                dd.Middle_Initial,
                dd.Employee_Type,
                dd.Fed_Id,
                dd.Corp_Name,
                dd.Birth_Date,
                dd.Addr_Line_1,
                dd.Addr_Line_2,
                dd.City,
                dd.State,
                dd.Zip,
                dd.Phone,
                dd.Gender,
                dd.Ethnicity,
                dd.EEO1_Class,
                dd.Hire_Date,
                dd.Rehire_Date,
                dd.Service_Date,
                dd.Term_Date,
                dd.Union_Id,
                dd.Tax_State,
                dd.Eligible_For_Rehire,
                dd.Marital_Status,
                dd.Num_Allowances,
                dd.Employee_Id,
                dd.Project_Employee_Id,
                dd.Eor_Employee_Id,
                dd.Eor_Loan_Out_Corp_Id,
                dd.Is_Deleted,
                dd.Status,
                dd.Msg,
                dd.Misc_1_Info,
                dd.Misc_2_Info,
                dd.Misc_3_Info,
                dd.Misc_4_Info,
                dd.Department,
                dd.Team_Area,
                dd.Wt_Gl_Pr_Code,
                dd.Pay_Rate,
                dd.Performance_Type,
                dd.Pay_Frequency,
                dd.Email,
                dd.Citizen_Status,
                dd.Update_Count,
                dd.Created_On,
                dd.Updated_On,
                dd.Updated_By
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Interface_Employee_Id = dd.Interface_Employee_Id
     WHERE      (   ISNULL(id.File_Name, '') != ISNULL(dd.File_Name, '')
               OR   ISNULL(id.Description, '') != ISNULL(dd.Description, '')
               OR   ISNULL(id.Batch_Id, 0) != ISNULL(dd.Batch_Id, 0)
               OR   ISNULL(id.Client_Id, 0) != ISNULL(dd.Client_Id, 0)
               OR   ISNULL(id.Project_Id, 0) != ISNULL(dd.Project_Id, 0)
               OR   ISNULL(id.Status, '') != ISNULL(dd.Status, '')
               OR   ISNULL(id.Msg, '') != ISNULL(dd.Msg, '')
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
               OR   ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
               OR   ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
               OR   ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
               OR   ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
               OR   ISNULL(id.Email, '') != ISNULL(dd.Email, '')
               OR   ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
               OR   ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
               OR   ISNULL(id.Citizen_Status, '') != ISNULL(dd.Citizen_Status, ''));
END;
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
