CREATE TABLE [CapsPay].[Cc_Cost_Group_Overhead]
(
[Cost_Overhead_Id] [int] NOT NULL IDENTITY(218834, 1) NOT FOR REPLICATION,
[Cost_Group_Id] [int] NULL,
[Eor_Id] [tinyint] NULL,
[Cat_Type_Id] [int] NULL,
[Overhead_Type_Id] [smallint] NULL,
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
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Cc_Cost_Group_Overhead_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Cc_Cost_Group_Overhead_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Cc_Cost_Group_Overhead] PRIMARY KEY CLUSTERED 
(
	[Cost_Overhead_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cc_Cost_Group_Overhead] )
--)
--GO
CREATE NONCLUSTERED INDEX [IX_Cc_Cost_Group_Overhead_Eor_Id_Overhead_Type_Id_Is_Deleted] ON [CapsPay].[Cc_Cost_Group_Overhead] (  Eor_Id ASC  , Overhead_Type_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Cat_Type_Id , Cost_Group_Id , Tk1_Val )  WITH (  PAD_INDEX = OFF ,FILLFACTOR = 90   ,SORT_IN_TEMPDB = ON , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = OFF , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  ) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cc_Cost_Group_Overhead_Cost_Group_Id_Eor_Id_Cat_Type_Id_Is_Deleted] ON [CapsPay].[Cc_Cost_Group_Overhead] ([Cost_Group_Id], [Eor_Id], [Cat_Type_Id], [Is_Deleted]) INCLUDE ([Cost_Overhead_Id], [Overhead_Type_Id], [Tk1_Val], [Tk2_Val], [Tk3_Val], [Tk4_Val], [Tk5_Val], [Update_Count], [Updated_By], [Updated_On]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cc_Cost_Group_Overhead_Cost_Group_Id_Eor_Id_Overhead_Type_Id_Is_Deleted] ON [CapsPay].[Cc_Cost_Group_Overhead] ([Cost_Group_Id], [Eor_Id], [Overhead_Type_Id], [Is_Deleted]) INCLUDE ([Cat_Type_Id], [Tk1_Val]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cc_Cost_Group_Overhead_Cost_Group_Id_Is_Deleted] ON [CapsPay].[Cc_Cost_Group_Overhead] ([Cost_Group_Id], [Is_Deleted]) INCLUDE ([Cat_Type_Id], [Eor_Id], [Overhead_Type_Id], [Tk1_Val], [Tk10_Val], [Tk2_Val], [Tk3_Val], [Tk4_Val], [Tk5_Val], [Tk6_Val], [Tk7_Val], [Tk8_Val], [Tk9_Val]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cc_Cost_Group_Overhead_Eor_Id_Cat_Type_Id_Is_Deleted] ON [CapsPay].[Cc_Cost_Group_Overhead] ([Eor_Id], [Cat_Type_Id], [Is_Deleted]) INCLUDE ([Cost_Group_Id], [Overhead_Type_Id], [Tk1_Val]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cc_Cost_Group_Overhead_Is_Deleted] ON [CapsPay].[Cc_Cost_Group_Overhead] ([Is_Deleted]) INCLUDE ([Cat_Type_Id], [Cost_Group_Id], [Eor_Id], [Overhead_Type_Id], [Tk1_Val]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cc_Cost_Group_Overhead_Overhead_Type_Id_Is_Deleted] ON [CapsPay].[Cc_Cost_Group_Overhead] ([Overhead_Type_Id], [Is_Deleted]) INCLUDE ([Cost_Group_Id], [Eor_Id], [Cat_Type_Id], [Tk1_Val]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cc_Cost_Group_Overhead_Updated_On] ON [CapsPay].[Cc_Cost_Group_Overhead] ([Updated_On]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cc_Cost_Group_Overhead] WITH NOCHECK ADD CONSTRAINT [FK_Cc_Cost_Group_Overhead_Cat_Type_Id_Cc_Cat_Type] FOREIGN KEY ([Cat_Type_Id]) REFERENCES [CapsPay].[Cc_Cat_Type] ([Cat_Type_Id])
GO
ALTER TABLE [CapsPay].[Cc_Cost_Group_Overhead] WITH NOCHECK ADD CONSTRAINT [FK_Cc_Cost_Group_Overhead_Cost_Group_Id_Cc_Cost_Group] FOREIGN KEY ([Cost_Group_Id]) REFERENCES [CapsPay].[Cc_Cost_Group] ([Cost_Group_Id])
GO
ALTER TABLE [CapsPay].[Cc_Cost_Group_Overhead] WITH NOCHECK ADD CONSTRAINT [FK_Cc_Cost_Group_Overhead_Eor_Id_Aa_Eor] FOREIGN KEY ([Eor_Id]) REFERENCES [CapsPay].[Aa_Eor] ([Eor_Id])
GO
ALTER TABLE [CapsPay].[Cc_Cost_Group_Overhead] WITH NOCHECK ADD CONSTRAINT [FK_Cc_Cost_Group_Overhead_Overhead_Type_Id_Cc_Overhead_Type] FOREIGN KEY ([Overhead_Type_Id]) REFERENCES [CapsPay].[Cc_Overhead_Type] ([Overhead_Type_Id])
GO
