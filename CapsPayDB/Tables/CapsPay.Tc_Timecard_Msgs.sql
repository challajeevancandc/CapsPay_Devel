CREATE TABLE [CapsPay].[Tc_Timecard_Msgs]
(
[Message_Id] [bigint] NOT NULL IDENTITY(2083251, 1) NOT FOR REPLICATION,
[Batch_Id] [bigint] NULL,
[Timecard_Header_Id] [bigint] NULL,
[SSN] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Created_On] [datetime] NULL,
[Process_Type] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Severity] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Compute_Msg] [varchar] (8000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [smallint] NULL,
[Updated_By] [int] NULL,
[Is_Resolved] [BIT] CONSTRAINT DF_Tc_Timecard_Msgs_Is_Resolved DEFAULT ((0))
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Msgs] ADD CONSTRAINT [PK_Tc_Timecard_Msgs] PRIMARY KEY CLUSTERED  ([Message_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Msgs_Batch_Id] ON [CapsPay].[Tc_Timecard_Msgs] ([Batch_Id]) ON [PRIMARY]
GO
Create Index IX_Tc_Timecard_Msgs_Is_Deleted ON CapsPay.Tc_Timecard_Msgs(Is_Deleted)INCLUDE(Timecard_Header_Id, Batch_Id) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Msgs_Batch_Id_Is_Deleted] ON [CapsPay].[Tc_Timecard_Msgs] ([Batch_Id], [Is_Deleted]) INCLUDE ([Compute_Msg], [Process_Type], [Severity], [Timecard_Header_Id], [Updated_By]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Msgs_Is_Deleted_process_type] ON [CapsPay].[Tc_Timecard_Msgs] ([Is_Deleted], [Process_Type]) INCLUDE ([Batch_Id], [Compute_Msg], [Severity], [Timecard_Header_Id], [Updated_By]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Msgs_Timecard_Header_Id_Is_Deleted] ON [CapsPay].[Tc_Timecard_Msgs] ([Timecard_Header_Id], [Is_Deleted]) INCLUDE ([Batch_Id], [Compute_Msg], [Process_Type], [Severity], [Updated_By]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Msgs_Severity_Is_Deleted] ON [CapsPay].[Tc_Timecard_Msgs] ([Severity], [Is_Deleted]) INCLUDE ([Timecard_Header_Id], [Compute_Msg]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Msgs] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Msgs_Batch_Id_Pa_Batch] FOREIGN KEY ([Batch_Id]) REFERENCES [CapsPay].[Pa_Batch] ([Batch_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Msgs] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Msgs_Timecard_Header_Id_Tc_Timecard_Header] FOREIGN KEY ([Timecard_Header_Id]) REFERENCES [CapsPay].[Tc_Timecard_Header] ([Timecard_Header_Id])
GO
