CREATE TABLE [CapsPay].[Tc_Timecard_Header_Tk]
(
[Timecard_Header_Tk_Id] [bigint] NOT NULL IDENTITY(2631009, 1) NOT FOR REPLICATION,
[Timecard_Header_Id] [bigint] NULL,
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
)
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Header_Tk] ADD CONSTRAINT [PK_Tc_Timecard_Header_Tk] PRIMARY KEY CLUSTERED  ([Timecard_Header_Tk_Id])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Tk_Timecard_Header_Id_Is_Deleted] ON [CapsPay].[Tc_Timecard_Header_Tk] ([Timecard_Header_Id], [Is_Deleted])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Header_Tk] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Header_Tk_Timecard_Header_Id_Tc_Timecard_Header] FOREIGN KEY ([Timecard_Header_Id]) REFERENCES [CapsPay].[Tc_Timecard_Header] ([Timecard_Header_Id])
GO
