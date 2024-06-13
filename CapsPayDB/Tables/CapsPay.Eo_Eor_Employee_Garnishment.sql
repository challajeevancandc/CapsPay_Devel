CREATE TABLE [CapsPay].[Eo_Eor_Employee_Garnishment]
(
[Eor_Employee_Garnishment_Id] [int] NOT NULL IDENTITY(32126, 1) NOT FOR REPLICATION,
[Eor_Employee_Id] [int] NULL,
[Pr_Vendor_Id] [int] NULL,
[Priority] [smallint] NULL CONSTRAINT [DF_Eo_Eor_Employee_Garnishment_Priority] DEFAULT ((10)),
[Effective_Date] [date] NULL,
[Expiry_Date] [date] NULL,
[Employee_Ganishment_Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Identifier] [varchar] (60) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Account_Number] [varchar] (60) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Pay_Period_Amt] [decimal] (9, 2) NULL,
[Doc_Id] [varchar] (60) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Inactive_Reason] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Amt_Due] [decimal] (9, 2) NULL,
[Final_Amt] [decimal] (9, 2) NULL,
[Starting_Balance] [decimal] (9, 2) NULL,
[Pay_Period_Exempt_Amt] [decimal] (9, 2) NULL,
[Pay_Cycle] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Addl_Standard_Deduction] [int] NULL,
[Filing_Status] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Received_668D] [datetime] NULL,
[State] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Order_Identifier] [varchar] (60) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Case_Identifier] [varchar] (60) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Ccpa_Max] [decimal] (9, 6) NULL,
[Exempt_Pct] [decimal] (9, 6) NULL,
[Initial_Amt] [decimal] (9, 2) NULL,
[Multiple_Orders] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Lump_Sum_Pmt] [decimal] (9, 2) NULL,
[Exclude_S125] [smallint] NULL,
[Is_Exclude_401K] [bit] NULL,
[Max_Period_Pct] [decimal] (9, 6) NULL,
[Max_Order_Pct] [decimal] (9, 6) NULL,
[Is_Min_Wage_X30] [bit] NULL,
[Min_Wage_Multiplier] [int] NULL,
[Credit_Amt] [decimal] (9, 2) NULL,
[Is_Active] [bit] NULL CONSTRAINT [DF_Eo_Eor_Employee_Garnishment_Is_Active] DEFAULT ((1)),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Eo_Eor_Employee_Garnishment_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Eo_Eor_Employee_Garnishment_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Credit_Garnishment_Type_Id] [tinyint] NULL,
[Garnishment_Type_Id] [tinyint] NULL,
[FIPS_Code] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Pay_Period_Weekly_Amount] DECIMAL(9, 2) NULL,
[Pay_Period_Bi_Weekly_Amount] DECIMAL(9, 2) NULL,
[Pay_Period_Semi_Monthly_Amount] DECIMAL(9, 2) NULL,
[Pay_Period_Monthly_Amount] DECIMAL(9, 2) NULL,
[Pay_Period_Annual_Amount] DECIMAL(9, 2) NULL,
[Pay_Period_Weekly_Exempt_Amount] DECIMAL(9, 2) NULL,
[Pay_Period_Bi_Weekly_Exempt_Amount] DECIMAL(9, 2) NULL,
[Pay_Period_Semi_Monthly_Exempt_Amount] DECIMAL(9, 2) NULL,
[Pay_Period_Monthly_Exempt_Amount] DECIMAL(9, 2) NULL,
[Pay_Period_Annual_Exempt_Amount] DECIMAL(9, 2) NULL,
[Amount_Due_Weekly] DECIMAL(9, 2) NULL,
[Amount_Due_Bi_Weekly] DECIMAL(9, 2) NULL,
[Amount_Due_Semi_Monthly] DECIMAL(9, 2) NULL,
[Amount_Due_Monthly] DECIMAL(9, 2) NULL,
[Amount_Due_Annual] DECIMAL(9, 2) NULL,
[Minimum_Wage_Multiplier_Weekly] INT NULL,
[Minimum_Wage_Multiplier_Bi_Weekly] INT NULL,
[Minimum_Wage_Multiplier_Semi_Monthly] INT NULL,
[Minimum_Wage_Multiplier_Monthly] INT NULL,
[Minimum_Wage_Multiplier_Annual] INT NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL,

 CONSTRAINT [PK_Eo_Eor_Employee_Garnishment] PRIMARY KEY CLUSTERED 
(
	[Eor_Employee_Garnishment_Id] ASC
)WITH (PAD_INDEX = OFF,STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Eo_Eor_Employee_Garnishment] )
--)
--GO
--ALTER TABLE [CapsPay].[Eo_Eor_Employee_Garnishment] ADD CONSTRAINT [PK_Eo_Eor_Employee_Garnishment] PRIMARY KEY CLUSTERED  ([Eor_Employee_Garnishment_Id]) ON [PRIMARY]
--GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Garnishment_Eor_Employee_Id_Is_Deleted] ON [CapsPay].[Eo_Eor_Employee_Garnishment] ([Eor_Employee_Id], [Is_Deleted]) INCLUDE ([Amt_Due], [Case_Identifier], [Ccpa_Max], [Credit_Amt], [Pay_Period_Amt], [Pay_Period_Exempt_Amt], [Priority], [Received_668D], [State], [Max_Order_Pct], [Max_Period_Pct], [Min_Wage_Multiplier], [Multiple_Orders], [Order_Identifier], [Pay_Cycle], [Garnishment_Type_Id], [Identifier], [Initial_Amt], [Is_Active], [Is_Exclude_401K], [Lump_Sum_Pmt], [Credit_Garnishment_Type_Id], [Effective_Date], [Exclude_S125], [Exempt_Pct], [Expiry_Date], [Final_Amt]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Garnishment_Is_Active_Is_Deleted] ON [CapsPay].[Eo_Eor_Employee_Garnishment] ([Is_Active], [Is_Deleted]) INCLUDE ([Amt_Due], [Effective_Date], [Eor_Employee_Id], [Expiry_Date], [Garnishment_Type_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Garnishment_Is_Deleted] ON [CapsPay].[Eo_Eor_Employee_Garnishment] ([Is_Deleted]) INCLUDE ([Case_Identifier], [Effective_Date], [Eor_Employee_Garnishment_Id], [Eor_Employee_Id], [Expiry_Date], [Garnishment_Type_Id], [Identifier], [Order_Identifier], [Pay_Cycle], [State]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Garnishment_State] ON [CapsPay].[Eo_Eor_Employee_Garnishment] ([State]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_Garnishment] WITH NOCHECK ADD CONSTRAINT [FK_Eo_Eor_Employee_Garnishment_Credit_Garnishment_Type_Id_Pr_Garnishment_Type] FOREIGN KEY ([Credit_Garnishment_Type_Id]) REFERENCES [CapsPay].[Pr_Garnishment_Type] ([Garnishment_Type_Id])
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_Garnishment] WITH NOCHECK ADD CONSTRAINT [FK_Eo_Eor_Employee_Garnishment_Eor_Employee_Id_Eo_Eor_Employee] FOREIGN KEY ([Eor_Employee_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee] ([Eor_Employee_Id])
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_Garnishment] WITH NOCHECK ADD CONSTRAINT [FK_Eo_Eor_Employee_Garnishment_Garnishment_Type_Id_Pr_Garnishment_Type] FOREIGN KEY ([Garnishment_Type_Id]) REFERENCES [CapsPay].[Pr_Garnishment_Type] ([Garnishment_Type_Id])
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_Garnishment] WITH NOCHECK ADD CONSTRAINT [FK_Eo_Eor_Employee_Garnishment_Pr_Vendor_Id_Pr_Vendor] FOREIGN KEY ([Pr_Vendor_Id]) REFERENCES [CapsPay].[Pr_Vendor] ([Pr_Vendor_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Eo_Eor_Employee_Garnishment]
ON [CapsPay].[Eo_Eor_Employee_Garnishment]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Garnishment
    (
        Eor_Employee_Garnishment_Id,
        Eor_Employee_Id,
        Pr_Vendor_Id,
        Priority,
        Effective_Date,
        Expiry_Date,
        Employee_Ganishment_Description,
        Identifier,
        Account_Number,
        Pay_Period_Amt,
        Doc_Id,
        Inactive_Reason,
        Amt_Due,
        Final_Amt,
        Starting_Balance,
        Pay_Period_Exempt_Amt,
        Pay_Cycle,
        Addl_Standard_Deduction,
        Filing_Status,
        Received_668D,
        State,
        Order_Identifier,
        Case_Identifier,
        Ccpa_Max,
        Exempt_Pct,
        Initial_Amt,
        Multiple_Orders,
        Lump_Sum_Pmt,
        Exclude_S125,
        Is_Exclude_401K,
        Max_Period_Pct,
        Max_Order_Pct,
        Is_Min_Wage_X30,
        Min_Wage_Multiplier,
        Credit_Amt,
        Is_Active,
        Is_Deleted,
        Update_Count,
        Created_On,
        Updated_On,
        Updated_By,
        Credit_Garnishment_Type_Id,
        Garnishment_Type_Id,
        FIPS_Code,
        Pay_Period_Weekly_Amount,
        Pay_Period_Bi_Weekly_Amount,
        Pay_Period_Semi_Monthly_Amount,
        Pay_Period_Monthly_Amount,
        Pay_Period_Annual_Amount,
        Pay_Period_Weekly_Exempt_Amount,
        Pay_Period_Bi_Weekly_Exempt_Amount,
        Pay_Period_Semi_Monthly_Exempt_Amount,
        Pay_Period_Monthly_Exempt_Amount,
        Pay_Period_Annual_Exempt_Amount,
        Amount_Due_Weekly,
        Amount_Due_Bi_Weekly,
        Amount_Due_Semi_Monthly,
        Amount_Due_Monthly,
        Amount_Due_Annual,
        Minimum_Wage_Multiplier_Weekly,
        Minimum_Wage_Multiplier_Bi_Weekly,
        Minimum_Wage_Multiplier_Semi_Monthly,
        Minimum_Wage_Multiplier_Monthly,
        Minimum_Wage_Multiplier_Annual
    )
    SELECT dd.Eor_Employee_Garnishment_Id,
           dd.Eor_Employee_Id,
           dd.Pr_Vendor_Id,
           dd.Priority,
           dd.Effective_Date,
           dd.Expiry_Date,
           dd.Employee_Ganishment_Description,
           dd.Identifier,
           dd.Account_Number,
           dd.Pay_Period_Amt,
           dd.Doc_Id,
           dd.Inactive_Reason,
           dd.Amt_Due,
           dd.Final_Amt,
           dd.Starting_Balance,
           dd.Pay_Period_Exempt_Amt,
           dd.Pay_Cycle,
           dd.Addl_Standard_Deduction,
           dd.Filing_Status,
           dd.Received_668D,
           dd.State,
           dd.Order_Identifier,
           dd.Case_Identifier,
           dd.Ccpa_Max,
           dd.Exempt_Pct,
           dd.Initial_Amt,
           dd.Multiple_Orders,
           dd.Lump_Sum_Pmt,
           dd.Exclude_S125,
           dd.Is_Exclude_401K,
           dd.Max_Period_Pct,
           dd.Max_Order_Pct,
           dd.Is_Min_Wage_X30,
           dd.Min_Wage_Multiplier,
           dd.Credit_Amt,
           dd.Is_Active,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Created_On,
           dd.Updated_On,
           dd.Updated_By,
           dd.Credit_Garnishment_Type_Id,
           dd.Garnishment_Type_Id,
           dd.FIPS_Code,
           dd.Pay_Period_Weekly_Amount,
           dd.Pay_Period_Bi_Weekly_Amount,
           dd.Pay_Period_Semi_Monthly_Amount,
           dd.Pay_Period_Monthly_Amount,
           dd.Pay_Period_Annual_Amount,
           dd.Pay_Period_Weekly_Exempt_Amount,
           dd.Pay_Period_Bi_Weekly_Exempt_Amount,
           dd.Pay_Period_Semi_Monthly_Exempt_Amount,
           dd.Pay_Period_Monthly_Exempt_Amount,
           dd.Pay_Period_Annual_Exempt_Amount,
           dd.Amount_Due_Weekly,
           dd.Amount_Due_Bi_Weekly,
           dd.Amount_Due_Semi_Monthly,
           dd.Amount_Due_Monthly,
           dd.Amount_Due_Annual,
           dd.Minimum_Wage_Multiplier_Weekly,
           dd.Minimum_Wage_Multiplier_Bi_Weekly,
           dd.Minimum_Wage_Multiplier_Semi_Monthly,
           dd.Minimum_Wage_Multiplier_Monthly,
           dd.Minimum_Wage_Multiplier_Annual
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Eor_Employee_Garnishment_Id = dd.Eor_Employee_Garnishment_Id
    WHERE (
              ISNULL(id.Eor_Employee_Id, 0) != ISNULL(dd.Eor_Employee_Id, 0)
              OR ISNULL(id.Pr_Vendor_Id, 0) != ISNULL(dd.Pr_Vendor_Id, 0)
              OR ISNULL(id.Priority, 0) != ISNULL(dd.Priority, 0)
              OR ISNULL(id.Effective_Date, '') != ISNULL(dd.Effective_Date, '')
              OR ISNULL(id.Expiry_Date, '') != ISNULL(dd.Expiry_Date, '')
              OR ISNULL(id.Employee_Ganishment_Description, '') != ISNULL(dd.Employee_Ganishment_Description, '')
              OR ISNULL(id.Identifier, '') != ISNULL(dd.Identifier, '')
              OR ISNULL(id.Account_Number, '') != ISNULL(dd.Account_Number, '')
              OR ISNULL(id.Pay_Period_Amt, 0) != ISNULL(dd.Pay_Period_Amt, 0)
              OR ISNULL(id.Doc_Id, '') != ISNULL(dd.Doc_Id, '')
              OR ISNULL(id.Inactive_Reason, '') != ISNULL(dd.Inactive_Reason, '')
              OR ISNULL(id.Amt_Due, 0) != ISNULL(dd.Amt_Due, 0)
              OR ISNULL(id.Final_Amt, 0) != ISNULL(dd.Final_Amt, 0)
              OR ISNULL(id.Starting_Balance, 0) != ISNULL(dd.Starting_Balance, 0)
              OR ISNULL(id.Pay_Period_Exempt_Amt, 0) != ISNULL(dd.Pay_Period_Exempt_Amt, 0)
              OR ISNULL(id.Pay_Cycle, '') != ISNULL(dd.Pay_Cycle, '')
              OR ISNULL(id.Addl_Standard_Deduction, 0) != ISNULL(dd.Addl_Standard_Deduction, 0)
              OR ISNULL(id.Filing_Status, '') != ISNULL(dd.Filing_Status, '')
              OR ISNULL(id.Received_668D, '') != ISNULL(dd.Received_668D, '')
              OR ISNULL(id.State, '') != ISNULL(dd.State, '')
              OR ISNULL(id.Order_Identifier, '') != ISNULL(dd.Order_Identifier, '')
              OR ISNULL(id.Case_Identifier, '') != ISNULL(dd.Case_Identifier, '')
              OR ISNULL(id.Ccpa_Max, 0) != ISNULL(dd.Ccpa_Max, 0)
              OR ISNULL(id.Exempt_Pct, 0) != ISNULL(dd.Exempt_Pct, 0)
              OR ISNULL(id.Initial_Amt, 0) != ISNULL(dd.Initial_Amt, 0)
              OR ISNULL(id.Multiple_Orders, '') != ISNULL(dd.Multiple_Orders, '')
              OR ISNULL(id.Lump_Sum_Pmt, 0) != ISNULL(dd.Lump_Sum_Pmt, 0)
              OR ISNULL(id.Exclude_S125, 0) != ISNULL(dd.Exclude_S125, 0)
              OR ISNULL(id.Is_Exclude_401K, 0) != ISNULL(dd.Is_Exclude_401K, 0)
              OR ISNULL(id.Max_Period_Pct, 0) != ISNULL(dd.Max_Period_Pct, 0)
              OR ISNULL(id.Max_Order_Pct, 0) != ISNULL(dd.Max_Order_Pct, 0)
              OR ISNULL(id.Is_Min_Wage_X30, 0) != ISNULL(dd.Is_Min_Wage_X30, 0)
              OR ISNULL(id.Min_Wage_Multiplier, 0) != ISNULL(dd.Min_Wage_Multiplier, 0)
              OR ISNULL(id.Credit_Amt, 0) != ISNULL(dd.Credit_Amt, 0)
              OR ISNULL(id.Is_Active, 0) != ISNULL(dd.Is_Active, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Credit_Garnishment_Type_Id, 0) != ISNULL(dd.Credit_Garnishment_Type_Id, 0)
              OR ISNULL(id.Garnishment_Type_Id, 0) != ISNULL(dd.Garnishment_Type_Id, 0)
              OR ISNULL(id.FIPS_Code, '') != ISNULL(dd.FIPS_Code, '')
              OR ISNULL(id.Pay_Period_Weekly_Amount, 0) != ISNULL(dd.Pay_Period_Weekly_Amount, 0)
              OR ISNULL(id.Pay_Period_Bi_Weekly_Amount, 0) != ISNULL(dd.Pay_Period_Bi_Weekly_Amount, 0)
              OR ISNULL(id.Pay_Period_Semi_Monthly_Amount, 0) != ISNULL(dd.Pay_Period_Semi_Monthly_Amount, 0)
              OR ISNULL(id.Pay_Period_Monthly_Amount, 0) != ISNULL(dd.Pay_Period_Monthly_Amount, 0)
              OR ISNULL(id.Pay_Period_Annual_Amount, 0) != ISNULL(dd.Pay_Period_Annual_Amount, 0)
              OR ISNULL(id.Pay_Period_Weekly_Exempt_Amount, 0) != ISNULL(dd.Pay_Period_Weekly_Exempt_Amount, 0)
              OR ISNULL(id.Pay_Period_Bi_Weekly_Exempt_Amount, 0) != ISNULL(dd.Pay_Period_Bi_Weekly_Exempt_Amount, 0)
              OR ISNULL(id.Pay_Period_Semi_Monthly_Exempt_Amount, 0) != ISNULL(
                                                                                  dd.Pay_Period_Semi_Monthly_Exempt_Amount,
                                                                                  0
                                                                              )
              OR ISNULL(id.Pay_Period_Monthly_Exempt_Amount, 0) != ISNULL(dd.Pay_Period_Monthly_Exempt_Amount, 0)
              OR ISNULL(id.Pay_Period_Annual_Exempt_Amount, 0) != ISNULL(dd.Pay_Period_Annual_Exempt_Amount, 0)
              OR ISNULL(id.Amount_Due_Weekly, 0) != ISNULL(dd.Amount_Due_Weekly, 0)
              OR ISNULL(id.Amount_Due_Bi_Weekly, 0) != ISNULL(dd.Amount_Due_Bi_Weekly, 0)
              OR ISNULL(id.Amount_Due_Semi_Monthly, 0) != ISNULL(dd.Amount_Due_Semi_Monthly, 0)
              OR ISNULL(id.Amount_Due_Monthly, 0) != ISNULL(dd.Amount_Due_Monthly, 0)
              OR ISNULL(id.Amount_Due_Annual, 0) != ISNULL(dd.Amount_Due_Annual, 0)
              OR ISNULL(id.Minimum_Wage_Multiplier_Weekly, 0) != ISNULL(dd.Minimum_Wage_Multiplier_Weekly, 0)
              OR ISNULL(id.Minimum_Wage_Multiplier_Bi_Weekly, 0) != ISNULL(dd.Minimum_Wage_Multiplier_Bi_Weekly, 0)
              OR ISNULL(id.Minimum_Wage_Multiplier_Semi_Monthly, 0) != ISNULL(
                                                                                 dd.Minimum_Wage_Multiplier_Semi_Monthly,
                                                                                 0
                                                                             )
              OR ISNULL(id.Minimum_Wage_Multiplier_Monthly, 0) != ISNULL(dd.Minimum_Wage_Multiplier_Monthly, 0)
              OR ISNULL(id.Minimum_Wage_Multiplier_Annual, 0) != ISNULL(dd.Minimum_Wage_Multiplier_Annual, 0)
          );
END;

GO