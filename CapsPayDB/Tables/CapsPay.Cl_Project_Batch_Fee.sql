CREATE TABLE [CapsPay].[Cl_Project_Batch_Fee]
(
[Project_Batch_Fee_Id] [SMALLINT] NOT NULL IDENTITY(160, 1) NOT FOR REPLICATION,
[Project_Id] [INT] NULL,
[Fee_Type_Id] [INT] NULL,
[Contract_Id] [INT] NULL,
[Union_Local_Id] [INT] NULL,
[Is_Flat_Fee_For_Batch] [BIT] NULL CONSTRAINT [DF_Cl_Project_Batch_Fee_Is_Flat_Fee_For_Batch] DEFAULT ((0)),
[Is_Default] [BIT] NULL CONSTRAINT [DF_Cl_Project_Batch_Fee_Is_Default] DEFAULT ((0)),
[Rate] [decimal] (16, 6) NULL,
[Amount] [decimal] (18, 2) NULL,
[Min_Invoice_Amt] [decimal] (16, 2) NULL,
[Min_Person_Invoice_Amt] [decimal] (16, 2) NULL,
[Cap_Person_Invoice_Amt] [decimal] (16, 2) NULL,
[Min_Person_Day_Invoice_Amt] [decimal] (16, 2) NULL,
[Cap_Person_Day_Invoice_Amt] [decimal] (16, 2) NULL,
[Min_Person_Period_Invoice_Amt] [decimal] (16, 2) NULL,
[Cap_Person_Period_Invoice_Amt] [decimal] (16, 2) NULL,
[Cap_Total_Invoice_Amt] [decimal] (16, 2) NULL,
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
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Cl_Project_Batch_Fee_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Cl_Project_Batch_Fee_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL CONSTRAINT [DF_Cl_Project_Batch_Fee_Updated_By] DEFAULT ((0)),
[Tech_Fee_Rate] [decimal] (16, 4) NULL,
[Is_Tech_Fee] [bit] NOT NULL CONSTRAINT [DF_Cl_Project_Batch_Fee_Is_Tech_Fee] DEFAULT ((0)),
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL,
[Effective_Date] [date] NULL,
[Expiry_Date] [date] NULL
CONSTRAINT [PK_Cl_Project_Batch_Fee] PRIMARY KEY CLUSTERED
(
	[Project_Batch_Fee_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cl_Project_Batch_Fee])
--)
--GO
ALTER TABLE [CapsPay].[Cl_Project_Batch_Fee] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Project_Batch_Fee_Contract_Id_Hg_Contract] FOREIGN KEY ([Contract_Id]) REFERENCES [CapsPay].[Hg_Contract] ([Contract_Id])
GO
ALTER TABLE [CapsPay].[Cl_Project_Batch_Fee] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Project_Batch_Fee_Fee_Type_Id_Cf_Fee_Type] FOREIGN KEY ([Fee_Type_Id]) REFERENCES [CapsPay].[Cf_Fee_Type] ([Fee_Type_Id])
GO
ALTER TABLE [CapsPay].[Cl_Project_Batch_Fee] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Project_Batch_Fee_Project_Id_Cl_Project] FOREIGN KEY ([Project_Id]) REFERENCES [CapsPay].[Cl_Project] ([Project_Id])
GO
ALTER TABLE [CapsPay].[Cl_Project_Batch_Fee] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Project_Batch_Fee_Union_Local_Id_Ax_Union_Local] FOREIGN KEY ([Union_Local_Id]) REFERENCES [CapsPay].[Ax_Union_Local] ([Union_Local_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Cl_Project_Batch_Fee]
ON [CapsPay].[Cl_Project_Batch_Fee]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Cl_Project_Batch_Fee
    (
        Project_Batch_Fee_Id,
        Project_Id,
        Fee_Type_Id,
        Contract_Id,
        Union_Local_Id,
        Is_Flat_Fee_For_Batch,
        Is_Default,
        Rate,
        Amount,
        Min_Invoice_Amt,
        Min_Person_Invoice_Amt,
        Cap_Person_Invoice_Amt,
        Min_Person_Day_Invoice_Amt,
        Cap_Person_Day_Invoice_Amt,
        Min_Person_Period_Invoice_Amt,
        Cap_Person_Period_Invoice_Amt,
        Cap_Total_Invoice_Amt,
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
        Is_Deleted,
        Update_Count,
        Created_On,
        Updated_On,
        Updated_By,
        Tech_Fee_Rate,
        Is_Tech_Fee,
        Effective_Date,
        Expiry_Date
    )
    SELECT dd.Project_Batch_Fee_Id,
           dd.Project_Id,
           dd.Fee_Type_Id,
           dd.Contract_Id,
           dd.Union_Local_Id,
           dd.Is_Flat_Fee_For_Batch,
           dd.Is_Default,
           dd.Rate,
           dd.Amount,
           dd.Min_Invoice_Amt,
           dd.Min_Person_Invoice_Amt,
           dd.Cap_Person_Invoice_Amt,
           dd.Min_Person_Day_Invoice_Amt,
           dd.Cap_Person_Day_Invoice_Amt,
           dd.Min_Person_Period_Invoice_Amt,
           dd.Cap_Person_Period_Invoice_Amt,
           dd.Cap_Total_Invoice_Amt,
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
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Created_On,
           dd.Updated_On,
           dd.Updated_By,
           dd.Tech_Fee_Rate,
           dd.Is_Tech_Fee,
           dd.Effective_Date,
           dd.Expiry_Date
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Project_Batch_Fee_Id = dd.Project_Batch_Fee_Id
    WHERE (
              ISNULL(id.Project_Id, 0) != ISNULL(dd.Project_Id, 0)
              OR ISNULL(id.Fee_Type_Id, 0) != ISNULL(dd.Fee_Type_Id, 0)
              OR ISNULL(id.Contract_Id, 0) != ISNULL(dd.Contract_Id, 0)
              OR ISNULL(id.Union_Local_Id, 0) != ISNULL(dd.Union_Local_Id, 0)
              OR ISNULL(id.Is_Flat_Fee_For_Batch, 0) != ISNULL(dd.Is_Flat_Fee_For_Batch, 0)
              OR ISNULL(id.Is_Default, 0) != ISNULL(dd.Is_Default, 0)
              OR ISNULL(id.Rate, 0) != ISNULL(dd.Rate, 0)
              OR ISNULL(id.Amount, 0) != ISNULL(dd.Amount, 0)
              OR ISNULL(id.Min_Invoice_Amt, 0) != ISNULL(dd.Min_Invoice_Amt, 0)
              OR ISNULL(id.Min_Person_Invoice_Amt, 0) != ISNULL(dd.Min_Person_Invoice_Amt, 0)
              OR ISNULL(id.Cap_Person_Invoice_Amt, 0) != ISNULL(dd.Cap_Person_Invoice_Amt, 0)
              OR ISNULL(id.Min_Person_Day_Invoice_Amt, 0) != ISNULL(dd.Min_Person_Day_Invoice_Amt, 0)
              OR ISNULL(id.Cap_Person_Day_Invoice_Amt, 0) != ISNULL(dd.Cap_Person_Day_Invoice_Amt, 0)
              OR ISNULL(id.Min_Person_Period_Invoice_Amt, 0) != ISNULL(dd.Min_Person_Period_Invoice_Amt, 0)
              OR ISNULL(id.Cap_Person_Period_Invoice_Amt, 0) != ISNULL(dd.Cap_Person_Period_Invoice_Amt, 0)
              OR ISNULL(id.Cap_Total_Invoice_Amt, 0) != ISNULL(dd.Cap_Total_Invoice_Amt, 0)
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
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Tech_Fee_Rate, 0) != ISNULL(dd.Tech_Fee_Rate, 0)
              OR ISNULL(id.Is_Tech_Fee, 0) != ISNULL(dd.Is_Tech_Fee, 0)
              OR ISNULL(id.Effective_Date, '') != ISNULL(dd.Effective_Date, '')
              OR ISNULL(id.Expiry_Date, '') != ISNULL(dd.Expiry_Date, '')
          );
END;

GO