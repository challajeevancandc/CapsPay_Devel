CREATE TABLE [CapsPay].[Pa_Batch_Am_Tran]
(
[Batch_Am_Tran_Id] [int] NOT NULL IDENTITY(164063, 1) NOT FOR REPLICATION,
[Batch_Id] [bigint] NULL,
[State] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Job_Number] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Transno] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
)
GO
ALTER TABLE [CapsPay].[Pa_Batch_Am_Tran] ADD CONSTRAINT [PK_Pa_Batch_Am_Tran] PRIMARY KEY CLUSTERED  ([Batch_Am_Tran_Id])
GO
CREATE NONCLUSTERED INDEX [IX_Pa_Batch_Am_Tran_State] ON [CapsPay].[Pa_Batch_Am_Tran] ([State])
GO
