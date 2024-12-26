CREATE TABLE [CapsPay].[Cl_Client_Fee]
(
[Client_Fee_Id] [int] NOT NULL IDENTITY(106565, 1) NOT FOR REPLICATION,
[Client_Id] [int] NULL,
[Fee_Type_Id] [int] NULL,
[Tk1_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk2_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk3_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk4_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk5_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk6_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk7_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk8_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk9_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk10_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Default] [bit] NULL CONSTRAINT [DF_Cl_Client_Fee_Is_Default] DEFAULT ((0)),
[Rate] [decimal] (16, 4) NULL,
[Not_Before_Client_Total_Gross] [decimal] (16, 2) NULL,
[Not_Before_Client_Payroll_Weeks] [int] NULL,
[Not_Before_Pay_Date] [date] NULL,
[Min_Invoice_Amt] [decimal] (16, 2) NULL,
[Min_Person_Invoice_Amt] [decimal] (16, 2) NULL,
[Cap_Person_Invoice_Amt] [decimal] (16, 2) NULL,
[Min_Person_Day_Invoice_Amt] [decimal] (16, 2) NULL,
[Cap_Person_Day_Invoice_Amt] [decimal] (16, 2) NULL,
[Min_Person_Period_Invoice_Amt] [decimal] (16, 2) NULL,
[Cap_Person_Period_Invoice_Amt] [decimal] (16, 2) NULL,
[Cap_Total_Invoice_Amt] [decimal] (16, 2) NULL,
[Cap_Ytd_Limit_Amt] [decimal] (16, 2) NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Cl_Client_Fee_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Cl_Client_Fee_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL CONSTRAINT [DF_Cl_Client_Fee_Updated_By] DEFAULT ((0)),
[Min_Amt] [decimal] (16, 2) NULL,
[Limit] [decimal] (16, 2) NULL,
[Am_Customer_Num] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Rebate_Rate] [decimal] (16, 4) NULL,
[Is_Tech_Fee] [bit] NOT NULL CONSTRAINT [DF_Cl_Client_Fee_Is_Tech_Fee] DEFAULT ((0)),
[Tech_Fee_Rate] [decimal] (16,4) NULL,
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL,
[Effective_Date] [date] NULL,
[Expiry_Date] [date] NULL
 CONSTRAINT [PK_Cl_Client_Fee] PRIMARY KEY CLUSTERED 
(
	[Client_Fee_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cl_Client_Fee] )
--)
--GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Fee_Client_Id_Fee_Type_Id_Is_Deleted] ON [CapsPay].[Cl_Client_Fee] ([Client_Id], [Fee_Type_Id], [Is_Deleted]) INCLUDE ([Cap_Person_Day_Invoice_Amt], [Cap_Person_Invoice_Amt], [Cap_Person_Period_Invoice_Amt], [Cap_Total_Invoice_Amt], [Is_Default], [Limit], [Min_Amt], [Min_Invoice_Amt], [Min_Person_Day_Invoice_Amt], [Min_Person_Invoice_Amt], [Min_Person_Period_Invoice_Amt], [Rate]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Fee_Client_Id_Is_Deleted] ON [CapsPay].[Cl_Client_Fee] ([Client_Id], [Is_Deleted]) INCLUDE ([Cap_Person_Day_Invoice_Amt], [Cap_Person_Invoice_Amt], [Cap_Person_Period_Invoice_Amt], [Cap_Total_Invoice_Amt], [Cap_Ytd_Limit_Amt], [Fee_Type_Id], [Is_Default], [Min_Amt], [Min_Invoice_Amt], [Min_Person_Day_Invoice_Amt], [Min_Person_Invoice_Amt], [Min_Person_Period_Invoice_Amt], [Not_Before_Client_Payroll_Weeks], [Not_Before_Client_Total_Gross], [Rate]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Fee_Fee_Type_Id_Is_Deleted] ON [CapsPay].[Cl_Client_Fee] ([Fee_Type_Id], [Is_Deleted]) INCLUDE ([Rate]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Fee_Is_Deleted] ON [CapsPay].[Cl_Client_Fee] ([Is_Deleted]) INCLUDE ([Cap_Person_Day_Invoice_Amt], [Cap_Person_Invoice_Amt], [Cap_Person_Period_Invoice_Amt], [Cap_Total_Invoice_Amt], [Cap_Ytd_Limit_Amt], [Client_Id], [Fee_Type_Id], [Is_Default], [Min_Amt], [Min_Invoice_Amt], [Min_Person_Day_Invoice_Amt], [Min_Person_Invoice_Amt], [Min_Person_Period_Invoice_Amt], [Not_Before_Client_Payroll_Weeks], [Not_Before_Client_Total_Gross], [Rate]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cl_Client_Fee] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Client_Fee_Client_Id_Cl_Client] FOREIGN KEY ([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
ALTER TABLE [CapsPay].[Cl_Client_Fee] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Client_Fee_Fee_Type_Id_Cf_Fee_Type] FOREIGN KEY ([Fee_Type_Id]) REFERENCES [CapsPay].[Cf_Fee_Type] ([Fee_Type_Id])
GO
