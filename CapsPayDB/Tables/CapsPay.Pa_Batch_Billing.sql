CREATE TABLE [CapsPay].[Pa_Batch_Billing]
(
[Batch_Billing_Id] [int] NOT NULL IDENTITY(14657, 1) NOT FOR REPLICATION,
[Batch_Id] [bigint] NULL,
[Fee_Type_Id] [int] NULL,
[Amount] [decimal] (18, 2) NULL,
[Calc_By] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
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
[Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Pa_Batch_Billing_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Pa_Batch_Billing_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]

GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Pa_Batch_Billing]
ON [CapsPay].[Pa_Batch_Billing]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Pa_Batch_Billing
    (
        Batch_Billing_Id,
        Batch_Id,
        Fee_Type_Id,
        Amount,
        Calc_By,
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
        Description,
        Is_Deleted,
        Update_Count,
        Created_On,
        Updated_On,
        Updated_By
    )
    SELECT dd.Batch_Billing_Id,
           dd.Batch_Id,
           dd.Fee_Type_Id,
           dd.Amount,
           dd.Calc_By,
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
           dd.Description,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Created_On,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Batch_Billing_Id = dd.Batch_Billing_Id
    WHERE (
              ISNULL(id.Batch_Id, 0) != ISNULL(dd.Batch_Id, 0)
              OR ISNULL(id.Fee_Type_Id, 0) != ISNULL(dd.Fee_Type_Id, 0)
              OR ISNULL(id.Amount, 0) != ISNULL(dd.Amount, 0)
              OR ISNULL(id.Calc_By, '') != ISNULL(dd.Calc_By, '')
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
              OR ISNULL(id.Description, '') != ISNULL(dd.Description, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;
GO
ALTER TABLE [CapsPay].[Pa_Batch_Billing] ADD CONSTRAINT [PK_Pa_Batch_Billing] PRIMARY KEY CLUSTERED  ([Batch_Billing_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pa_Batch_Billing_Batch_Id_Is_Deleted] ON [CapsPay].[Pa_Batch_Billing] ([Batch_Id], [Is_Deleted]) INCLUDE ([Amount], [Calc_By], [Description], [Fee_Type_Id], [Tk1_Val], [Tk10_Val], [Tk2_Val], [Tk3_Val], [Tk4_Val], [Tk5_Val], [Tk6_Val], [Tk7_Val], [Tk8_Val], [Tk9_Val]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pa_Batch_Billing_Fee_Type_Id_Is_Deleted] ON [CapsPay].[Pa_Batch_Billing] ([Fee_Type_Id], [Is_Deleted]) INCLUDE ([Amount], [Batch_Id], [Calc_By], [Description]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pa_Batch_Billing_Is_Deleted] ON [CapsPay].[Pa_Batch_Billing] ([Is_Deleted]) INCLUDE ([Amount], [Batch_Id], [Calc_By], [Description], [Fee_Type_Id],[Batch_Billing_Id],[Updated_On],[Updated_By],[Created_On]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Pa_Batch_Billing] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Billing_Batch_Id_Pa_Batch] FOREIGN KEY ([Batch_Id]) REFERENCES [CapsPay].[Pa_Batch] ([Batch_Id])
GO
ALTER TABLE [CapsPay].[Pa_Batch_Billing] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Billing_Fee_Type_Id_Cf_Fee_Type] FOREIGN KEY ([Fee_Type_Id]) REFERENCES [CapsPay].[Cf_Fee_Type] ([Fee_Type_Id])
GO
