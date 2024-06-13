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
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Cl_Client_Fee]
ON [CapsPay].[Cl_Client_Fee]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Cl_Client_Fee
    (
        Client_Fee_Id,
        Client_Id,
        Fee_Type_Id,
        Tk1_Val,
        Tk2_Val,
        Tk3_Val,
        Tk4_Val,
        Tk5_Val,
        Tk6_Val,
        Tk7_Val,
        Tk8_Val,
        Tk9_Val,
        Tk10_Val,
        Is_Default,
        Rate,
        Not_Before_Client_Total_Gross,
        Not_Before_Client_Payroll_Weeks,
        Not_Before_Pay_Date,
        Min_Invoice_Amt,
        Min_Person_Invoice_Amt,
        Cap_Person_Invoice_Amt,
        Min_Person_Day_Invoice_Amt,
        Cap_Person_Day_Invoice_Amt,
        Min_Person_Period_Invoice_Amt,
        Cap_Person_Period_Invoice_Amt,
        Cap_Total_Invoice_Amt,
        Cap_Ytd_Limit_Amt,
        Is_Deleted,
        Update_Count,
        Created_On,
        Updated_On,
        Updated_By,
        Min_Amt,
        Limit,
        Am_Customer_Num,
        Rebate_Rate,
        Is_Tech_Fee,
        Tech_Fee_Rate,
        Effective_Date,
        Expiry_Date
    )
    SELECT dd.Client_Fee_Id,
           dd.Client_Id,
           dd.Fee_Type_Id,
           dd.Tk1_Val,
           dd.Tk2_Val,
           dd.Tk3_Val,
           dd.Tk4_Val,
           dd.Tk5_Val,
           dd.Tk6_Val,
           dd.Tk7_Val,
           dd.Tk8_Val,
           dd.Tk9_Val,
           dd.Tk10_Val,
           dd.Is_Default,
           dd.Rate,
           dd.Not_Before_Client_Total_Gross,
           dd.Not_Before_Client_Payroll_Weeks,
           dd.Not_Before_Pay_Date,
           dd.Min_Invoice_Amt,
           dd.Min_Person_Invoice_Amt,
           dd.Cap_Person_Invoice_Amt,
           dd.Min_Person_Day_Invoice_Amt,
           dd.Cap_Person_Day_Invoice_Amt,
           dd.Min_Person_Period_Invoice_Amt,
           dd.Cap_Person_Period_Invoice_Amt,
           dd.Cap_Total_Invoice_Amt,
           dd.Cap_Ytd_Limit_Amt,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Created_On,
           dd.Updated_On,
           dd.Updated_By,
           dd.Min_Amt,
           dd.Limit,
           dd.Am_Customer_Num,
           dd.Rebate_Rate,
           dd.Is_Tech_Fee,
           dd.Tech_Fee_Rate,
           dd.Effective_Date,
           dd.Expiry_Date
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Client_Fee_Id = dd.Client_Fee_Id
    WHERE (
              ISNULL(id.Client_Id, 0) != ISNULL(dd.Client_Id, 0)
              OR ISNULL(id.Fee_Type_Id, 0) != ISNULL(dd.Fee_Type_Id, 0)
              OR ISNULL(id.Tk1_Val, '') != ISNULL(dd.Tk1_Val, '')
              OR ISNULL(id.Tk2_Val, '') != ISNULL(dd.Tk2_Val, '')
              OR ISNULL(id.Tk3_Val, '') != ISNULL(dd.Tk3_Val, '')
              OR ISNULL(id.Tk4_Val, '') != ISNULL(dd.Tk4_Val, '')
              OR ISNULL(id.Tk5_Val, '') != ISNULL(dd.Tk5_Val, '')
              OR ISNULL(id.Tk6_Val, '') != ISNULL(dd.Tk6_Val, '')
              OR ISNULL(id.Tk7_Val, '') != ISNULL(dd.Tk7_Val, '')
              OR ISNULL(id.Tk8_Val, '') != ISNULL(dd.Tk8_Val, '')
              OR ISNULL(id.Tk9_Val, '') != ISNULL(dd.Tk9_Val, '')
              OR ISNULL(id.Tk10_Val, '') != ISNULL(dd.Tk10_Val, '')
              OR ISNULL(id.Is_Default, 0) != ISNULL(dd.Is_Default, 0)
              OR ISNULL(id.Rate, 0) != ISNULL(dd.Rate, 0)
              OR ISNULL(id.Not_Before_Client_Total_Gross, 0) != ISNULL(dd.Not_Before_Client_Total_Gross, 0)
              OR ISNULL(id.Not_Before_Client_Payroll_Weeks, 0) != ISNULL(dd.Not_Before_Client_Payroll_Weeks, 0)
              OR ISNULL(id.Not_Before_Pay_Date, '') != ISNULL(dd.Not_Before_Pay_Date, '')
              OR ISNULL(id.Min_Invoice_Amt, 0) != ISNULL(dd.Min_Invoice_Amt, 0)
              OR ISNULL(id.Min_Person_Invoice_Amt, 0) != ISNULL(dd.Min_Person_Invoice_Amt, 0)
              OR ISNULL(id.Cap_Person_Invoice_Amt, 0) != ISNULL(dd.Cap_Person_Invoice_Amt, 0)
              OR ISNULL(id.Min_Person_Day_Invoice_Amt, 0) != ISNULL(dd.Min_Person_Day_Invoice_Amt, 0)
              OR ISNULL(id.Cap_Person_Day_Invoice_Amt, 0) != ISNULL(dd.Cap_Person_Day_Invoice_Amt, 0)
              OR ISNULL(id.Min_Person_Period_Invoice_Amt, 0) != ISNULL(dd.Min_Person_Period_Invoice_Amt, 0)
              OR ISNULL(id.Cap_Person_Period_Invoice_Amt, 0) != ISNULL(dd.Cap_Person_Period_Invoice_Amt, 0)
              OR ISNULL(id.Cap_Total_Invoice_Amt, 0) != ISNULL(dd.Cap_Total_Invoice_Amt, 0)
              OR ISNULL(id.Cap_Ytd_Limit_Amt, 0) != ISNULL(dd.Cap_Ytd_Limit_Amt, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Min_Amt, 0) != ISNULL(dd.Min_Amt, 0)
              OR ISNULL(id.Limit, 0) != ISNULL(dd.Limit, 0)
              OR ISNULL(id.Am_Customer_Num, '') != ISNULL(dd.Am_Customer_Num, '')
              OR ISNULL(id.Rebate_Rate, 0) != ISNULL(dd.Rebate_Rate, 0)
              OR ISNULL(id.Is_Tech_Fee, 0) != ISNULL(dd.Is_Tech_Fee, 0)
              OR ISNULL(id.Tech_Fee_Rate, 0) != ISNULL(dd.Tech_Fee_Rate, 0)
              OR ISNULL(id.Effective_Date, '') != ISNULL(dd.Effective_Date, '')
              OR ISNULL(id.Expiry_Date, '') != ISNULL(dd.Expiry_Date, '')
          );
END;

GO
