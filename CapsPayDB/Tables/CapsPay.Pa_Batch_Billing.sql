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
