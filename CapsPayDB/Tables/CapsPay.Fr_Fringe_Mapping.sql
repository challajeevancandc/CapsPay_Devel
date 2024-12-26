CREATE TABLE [CapsPay].[Fr_Fringe_Mapping]
(
[Fr_Fringe_Mapping_Id] [int] NOT NULL IDENTITY(347, 1) NOT FOR REPLICATION,
[Client_Id] [int] NULL,
[Fr_Fringe_Rule_Id] [int] NULL,
[Fr_Fringe_Type_Id] [smallint] NULL,
[Day_Keys] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk1_From] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk2_From] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk3_From] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk4_From] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk5_From] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk6_From] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk7_From] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk8_From] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk9_From] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk10_From] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk1_To] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk2_To] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk3_To] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk4_To] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk5_To] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk6_To] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk7_To] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk8_To] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk9_To] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk10_To] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Map_Type] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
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
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Fr_Fringe_Mapping] PRIMARY KEY CLUSTERED 
(
	[Fr_Fringe_Mapping_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Fr_Fringe_Mapping] )
--)
--GO
CREATE NONCLUSTERED INDEX [IX_Fr_Fringe_Mapping_Client_Id_Is_Deleted] ON [CapsPay].[Fr_Fringe_Mapping] ([Client_Id], [Is_Deleted]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Fr_Fringe_Mapping_Client_Id_Fr_Fringe_Rule_Id_Fr_Fringe_Type_Id_Tk1_Val_Is_Deleted_Tk1_From_Tk1_To] ON [CapsPay].[Fr_Fringe_Mapping] ([Client_Id], [Fr_Fringe_Rule_Id], [Fr_Fringe_Type_Id], [Tk1_Val], [Is_Deleted],[Tk1_From], [Tk1_To]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Fr_Fringe_Mapping_Is_Deleted] ON [CapsPay].[Fr_Fringe_Mapping] ([Is_Deleted]) INCLUDE ([Client_Id], [Fr_Fringe_Rule_Id], [Fr_Fringe_Type_Id], [Tk1_From], [Tk1_To], [Tk1_Val]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Fr_Fringe_Mapping] WITH NOCHECK ADD CONSTRAINT [FK_Fr_Fringe_Mapping_Client_Id_Cl_Client] FOREIGN KEY ([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
ALTER TABLE [CapsPay].[Fr_Fringe_Mapping] WITH NOCHECK ADD CONSTRAINT [FK_Fr_Fringe_Mapping_Fr_Fringe_Rule_Id_Fr_Fringe_Rule] FOREIGN KEY ([Fr_Fringe_Rule_Id]) REFERENCES [CapsPay].[Fr_Fringe_Rule] ([Fr_Fringe_Rule_Id])
GO
ALTER TABLE [CapsPay].[Fr_Fringe_Mapping] WITH NOCHECK ADD CONSTRAINT [FK_Fr_Fringe_Mapping_Fr_Fringe_Type_Id_Fr_Fringe_Type] FOREIGN KEY ([Fr_Fringe_Type_Id]) REFERENCES [CapsPay].[Fr_Fringe_Type] ([Fr_Fringe_Type_Id])
GO
