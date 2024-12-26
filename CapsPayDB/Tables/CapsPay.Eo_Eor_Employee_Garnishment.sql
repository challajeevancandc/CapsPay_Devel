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
