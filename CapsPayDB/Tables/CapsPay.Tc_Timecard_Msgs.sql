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
[Updated_By] [int] NULL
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

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Tc_Timecard_Msgs]
ON [CapsPay].[Tc_Timecard_Msgs]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Tc_Timecard_Msgs (Message_Id,
                                                                Batch_Id,
                                                                Timecard_Header_Id,
                                                                SSN,
                                                                Created_On,
                                                                Process_Type,
                                                                Severity,
                                                                Compute_Msg,
                                                                Is_Deleted,
                                                                Updated_By)
    SELECT      dd.Message_Id,
                dd.Batch_Id,
                dd.Timecard_Header_Id,
                dd.SSN,
                dd.Created_On,
                dd.Process_Type,
                dd.Severity,
                dd.Compute_Msg,
                dd.Is_Deleted,
                dd.Updated_By
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Message_Id = dd.Message_Id
     WHERE      (   ISNULL(id.Batch_Id, 0) != ISNULL(dd.Batch_Id, 0)
               OR   ISNULL(id.Timecard_Header_Id, 0) != ISNULL(dd.Timecard_Header_Id, 0)
               OR   ISNULL(id.SSN, '') != ISNULL(dd.SSN, '')
               OR   ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
               OR   ISNULL(id.Process_Type, '') != ISNULL(dd.Process_Type, '')
               OR   ISNULL(id.Severity, '') != ISNULL(dd.Severity, '')
               OR   ISNULL(id.Compute_Msg, '') != ISNULL(dd.Compute_Msg, '')
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
               OR   ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0));
END;

GO
