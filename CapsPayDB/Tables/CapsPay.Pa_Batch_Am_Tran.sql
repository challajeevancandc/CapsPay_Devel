CREATE TABLE [CapsPay].[Pa_Batch_Am_Tran]
(
[Batch_Am_Tran_Id] [int] NOT NULL IDENTITY(164063, 1) NOT FOR REPLICATION,
[Batch_Id] [bigint] NULL,
[State] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Job_Number] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Transno] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Pa_Batch_Am_Tran]
ON [CapsPay].[Pa_Batch_Am_Tran]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Pa_Batch_Am_Tran
    (
        Batch_Am_Tran_Id,
        Batch_Id,
        State,
        Job_Number,
        Transno
    )
    SELECT dd.Batch_Am_Tran_Id,
           dd.Batch_Id,
           dd.State,
           dd.Job_Number,
           dd.Transno
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Batch_Am_Tran_Id = dd.Batch_Am_Tran_Id
    WHERE (
              ISNULL(id.Batch_Id, 0) != ISNULL(dd.Batch_Id, 0)
              OR ISNULL(id.State, '') != ISNULL(dd.State, '')
              OR ISNULL(id.Job_Number, '') != ISNULL(dd.Job_Number, '')
              OR ISNULL(id.Transno, '') != ISNULL(dd.Transno, '')
          );
END;
GO
ALTER TABLE [CapsPay].[Pa_Batch_Am_Tran] ADD CONSTRAINT [PK_Pa_Batch_Am_Tran] PRIMARY KEY CLUSTERED  ([Batch_Am_Tran_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pa_Batch_Am_Tran_State] ON [CapsPay].[Pa_Batch_Am_Tran] ([State]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX IX_Pa_Batch_Am_Tran_Batch_Id ON [CapsPay].[Pa_Batch_Am_Tran] ([Batch_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Pa_Batch_Am_Tran] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Am_Tran_Batch_Id_Pa_Batch] FOREIGN KEY ([Batch_Id]) REFERENCES [CapsPay].[Pa_Batch] ([Batch_Id])
GO
