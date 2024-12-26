CREATE TABLE [CapsPay].[Cc_Cost_Code]
(
[Cost_Code_Id] [int] NOT NULL IDENTITY(118239, 1) NOT FOR REPLICATION,
[Eor_Id] [tinyint] NULL,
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
[Description] [varchar] (250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Acct_Type] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Cc_Cost_Code_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Cc_Cost_Code_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Cc_Cost_Code] PRIMARY KEY CLUSTERED 
(
	[Cost_Code_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cc_Cost_Code] )
--)
--GO
CREATE NONCLUSTERED INDEX [IX_Cc_Cost_Code_Eor_Id] ON [CapsPay].[Cc_Cost_Code] ([Eor_Id]) INCLUDE ([Acct_Type], [Cost_Code_Id], [Tk1_Val]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX IX_Cc_Cost_Code_Eor_Id_Acct_Type_Is_Deleted ON CapsPay.Cc_Cost_Code ( Eor_Id, Acct_Type, Is_Deleted) INCLUDE ( Cost_Code_Id , Description , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cc_Cost_Code_Eor_Id_Is_Deleted] ON [CapsPay].[Cc_Cost_Code] ([Eor_Id], [Is_Deleted]) INCLUDE ([Cost_Code_Id], [Tk1_Val]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cc_Cost_Code_Eor_Id_Tk1_Val_Is_Deleted] ON [CapsPay].[Cc_Cost_Code] ([Eor_Id], [Tk1_Val], [Is_Deleted]) INCLUDE ([Acct_Type], [Cost_Code_Id], [Description]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cc_Cost_Code_Is_Deleted] ON [CapsPay].[Cc_Cost_Code] ([Is_Deleted]) INCLUDE ([Acct_Type], [Cost_Code_Id], [Eor_Id], [Tk1_Val], [Tk2_Val], [Tk3_Val], [Tk4_Val], [Tk5_Val], [Description], [Update_Count]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cc_Cost_Code_Tk1_Val_Is_Deleted] ON [CapsPay].[Cc_Cost_Code] ([Tk1_Val], [Is_Deleted]) INCLUDE ([Cost_Code_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cc_Cost_Code_Updated_On] ON [CapsPay].[Cc_Cost_Code] ([Updated_On]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cc_Cost_Code] WITH NOCHECK ADD CONSTRAINT [FK_Cc_Cost_Code_Eor_Id_Aa_Eor] FOREIGN KEY ([Eor_Id]) REFERENCES [CapsPay].[Aa_Eor] ([Eor_Id])
GO
