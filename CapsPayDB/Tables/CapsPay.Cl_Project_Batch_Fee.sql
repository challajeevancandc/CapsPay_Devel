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
