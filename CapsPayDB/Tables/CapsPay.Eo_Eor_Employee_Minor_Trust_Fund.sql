CREATE TABLE [CapsPay].[Eo_Eor_Employee_Minor_Trust_Fund]
(
[Eor_Employee_Minor_Trust_Fund_Id] [int] NOT NULL IDENTITY(36221, 1) NOT FOR REPLICATION,
[Eor_Employee_Id] [int] NULL,
[Pr_Vendor_Id] [int] NULL,
[Pr_Vendor2_Id] [int] NULL,
[State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Effective_Date] [date] NULL,
[Expiry_Date] [date] NULL,
[Account_Number] [varchar] (60) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Withhold_Percent] [decimal] (9, 6) NULL,
[Minimum_Contract] [decimal] (9, 2) NULL,
[Is_Active] [bit] NULL CONSTRAINT [DF_Eo_Eor_Employee_Minor_Trust_Fund_Is_Active] DEFAULT ((1)),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Eo_Eor_Employee_Minor_Trust_Fund_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Eo_Eor_Employee_Minor_Trust_Fund_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Bank_Name] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Bank_Route] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Bank_Account] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Bank_Address] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Bank_City] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Bank_State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Zip] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Preferred_Payment_Method] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Last_Payroll_Input_Id] [bigint] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Eo_Eor_Employee_Minor_Trust_Fund] PRIMARY KEY CLUSTERED
(
	[Eor_Employee_Minor_Trust_Fund_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Eo_Eor_Employee_Minor_Trust_Fund])
--)
--GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Minor_Trust_Fund_Created_On] ON [CapsPay].[Eo_Eor_Employee_Minor_Trust_Fund] ([Created_On]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Minor_Trust_Fund_Eor_Employee_Id_Is_Deleted] ON [CapsPay].[Eo_Eor_Employee_Minor_Trust_Fund] ([Eor_Employee_Id], [Is_Deleted]) INCLUDE ([Is_Active], [State]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Minor_Trust_Fund_Is_Deleted_Updated_By] ON [CapsPay].[Eo_Eor_Employee_Minor_Trust_Fund] ([Is_Deleted], [Updated_By]) INCLUDE ([Account_Number], [Created_On], [Effective_Date], [Eor_Employee_Id], [Eor_Employee_Minor_Trust_Fund_Id], [Expiry_Date], [Is_Active], [Minimum_Contract], [Pr_Vendor_Id], [Pr_Vendor2_Id], [State], [Update_Count], [Updated_On], [Withhold_Percent]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Minor_Trust_Fund_State] ON [CapsPay].[Eo_Eor_Employee_Minor_Trust_Fund] ([State]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_Minor_Trust_Fund] WITH NOCHECK ADD CONSTRAINT [FK_Eo_Eor_Employee_Minor_Trust_Fund_Eor_Employee_Id_Eo_Eor_Employee] FOREIGN KEY ([Eor_Employee_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee] ([Eor_Employee_Id])
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_Minor_Trust_Fund] WITH NOCHECK ADD CONSTRAINT [FK_Eo_Eor_Employee_Minor_Trust_Fund_Pr_Vendor_Id_Pr_Vendor] FOREIGN KEY ([Pr_Vendor_Id]) REFERENCES [CapsPay].[Pr_Vendor] ([Pr_Vendor_Id])
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_Minor_Trust_Fund] WITH NOCHECK ADD CONSTRAINT [FK_Eo_Eor_Employee_Minor_Trust_Fund_Pr_Vendor2_Id_Pr_Vendor] FOREIGN KEY ([Pr_Vendor2_Id]) REFERENCES [CapsPay].[Pr_Vendor] ([Pr_Vendor_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Eo_Eor_Employee_Minor_Trust_Fund]
ON [CapsPay].[Eo_Eor_Employee_Minor_Trust_Fund]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Minor_Trust_Fund
    (
        Eor_Employee_Minor_Trust_Fund_Id,
        Eor_Employee_Id,
        Pr_Vendor_Id,
        Pr_Vendor2_Id,
        State,
        Effective_Date,
        Expiry_Date,
        Account_Number,
        Withhold_Percent,
        Minimum_Contract,
        Is_Active,
        Is_Deleted,
        Update_Count,
        Created_On,
        Updated_On,
        Updated_By,
        Bank_Name,
        Bank_Route,
        Bank_Account,
        Bank_Address,
        Bank_City,
        Bank_State,
        Zip,
        Preferred_Payment_Method,
        Last_Payroll_Input_Id
    )
    SELECT dd.Eor_Employee_Minor_Trust_Fund_Id,
           dd.Eor_Employee_Id,
           dd.Pr_Vendor_Id,
           dd.Pr_Vendor2_Id,
           dd.State,
           dd.Effective_Date,
           dd.Expiry_Date,
           dd.Account_Number,
           dd.Withhold_Percent,
           dd.Minimum_Contract,
           dd.Is_Active,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Created_On,
           dd.Updated_On,
           dd.Updated_By,
           dd.Bank_Name,
           dd.Bank_Route,
           dd.Bank_Account,
           dd.Bank_Address,
           dd.Bank_City,
           dd.Bank_State,
           dd.Zip,
           dd.Preferred_Payment_Method,
           dd.Last_Payroll_Input_Id
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Eor_Employee_Minor_Trust_Fund_Id = dd.Eor_Employee_Minor_Trust_Fund_Id
    WHERE (
              ISNULL(id.Eor_Employee_Id, 0) != ISNULL(dd.Eor_Employee_Id, 0)
              OR ISNULL(id.Pr_Vendor_Id, 0) != ISNULL(dd.Pr_Vendor_Id, 0)
              OR ISNULL(id.Pr_Vendor2_Id, 0) != ISNULL(dd.Pr_Vendor2_Id, 0)
              OR ISNULL(id.State, '') != ISNULL(dd.State, '')
              OR ISNULL(id.Effective_Date, '') != ISNULL(dd.Effective_Date, '')
              OR ISNULL(id.Expiry_Date, '') != ISNULL(dd.Expiry_Date, '')
              OR ISNULL(id.Account_Number, '') != ISNULL(dd.Account_Number, '')
              OR ISNULL(id.Withhold_Percent, 0) != ISNULL(dd.Withhold_Percent, 0)
              OR ISNULL(id.Minimum_Contract, 0) != ISNULL(dd.Minimum_Contract, 0)
              OR ISNULL(id.Is_Active, 0) != ISNULL(dd.Is_Active, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Bank_Name, '') != ISNULL(dd.Bank_Name, '')
              OR ISNULL(id.Bank_Route, '') != ISNULL(dd.Bank_Route, '')
              OR ISNULL(id.Bank_Account, '') != ISNULL(dd.Bank_Account, '')
              OR ISNULL(id.Bank_Address, '') != ISNULL(dd.Bank_Address, '')
              OR ISNULL(id.Bank_City, '') != ISNULL(dd.Bank_City, '')
              OR ISNULL(id.Bank_State, '') != ISNULL(dd.Bank_State, '')
              OR ISNULL(id.Zip, '') != ISNULL(dd.Zip, '')
              OR ISNULL(id.Preferred_Payment_Method, '') != ISNULL(dd.Preferred_Payment_Method, '')
              OR ISNULL(id.Last_Payroll_Input_Id, 0) != ISNULL(dd.Last_Payroll_Input_Id, 0)
          );
END;

GO