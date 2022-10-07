CREATE TABLE [CapsPay].[Pa_Batch_Fee]
(
[Batch_Fee_Id] [int] NOT NULL IDENTITY(21152, 1) NOT FOR REPLICATION,
[Batch_Id] [bigint] NULL,
[Fee_Type_Id] [int] NULL,
[Is_Flat_Fee_For_Batch] [bit] NULL CONSTRAINT [DF_Pa_Batch_Fee_Is_Flat_Fee_For_Batch] DEFAULT ((0)),
[Is_Default] [bit] NULL CONSTRAINT [DF_Pa_Batch_Fee_Is_Default] DEFAULT ((0)),
[Rate] [decimal] (16, 4) NULL,
[Amount] [decimal] (18, 2) NULL,
[Min_Invoice_Amt] [decimal] (16, 2) NULL,
[Min_Person_Invoice_Amt] [decimal] (16, 2) NULL,
[Cap_Person_Invoice_Amt] [decimal] (16, 2) NULL,
[Min_Person_Day_Invoice_Amt] [decimal] (16, 2) NULL,
[Cap_Person_Day_Invoice_Amt] [decimal] (16, 2) NULL,
[Min_Person_Period_Invoice_Amt] [decimal] (16, 2) NULL,
[Cap_Person_Period_Invoice_Amt] [decimal] (16, 2) NULL,
[Cap_Total_Invoice_Amt] [decimal] (16, 2) NULL,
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
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Pa_Batch_Fee_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Pa_Batch_Fee_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL CONSTRAINT [DF_Pa_Batch_Fee_Updated_By] DEFAULT ((0)),
[Tech_Fee_Rate] [decimal] (16, 4) NULL,
[Is_Tech_Fee] [bit] NOT NULL CONSTRAINT [DF_Pa_Batch_Fee_Is_Tech_Fee] DEFAULT ((0))
)
GO
ALTER TABLE [CapsPay].[Pa_Batch_Fee] ADD CONSTRAINT [PK_Pa_Batch_Fee] PRIMARY KEY CLUSTERED  ([Batch_Fee_Id])
GO
CREATE NONCLUSTERED INDEX [IX_Pa_Batch_Fee_Batch_Id_Is_Deleted] ON [CapsPay].[Pa_Batch_Fee] ([Batch_Id], [Is_Deleted]) INCLUDE ([Batch_Fee_Id], [Cap_Person_Day_Invoice_Amt], [Cap_Person_Invoice_Amt], [Cap_Person_Period_Invoice_Amt], [Cap_Total_Invoice_Amt], [Created_On], [Fee_Type_Id], [Is_Default], [Is_Flat_Fee_For_Batch], [Min_Invoice_Amt], [Min_Person_Day_Invoice_Amt], [Min_Person_Invoice_Amt], [Min_Person_Period_Invoice_Amt], [Rate], [Tk1_Val], [Tk10_Val], [Tk2_Val], [Tk3_Val], [Tk4_Val], [Tk5_Val], [Tk6_Val], [Tk7_Val], [Tk8_Val], [Tk9_Val], [Update_Count], [Updated_By], [Updated_On])
GO
CREATE NONCLUSTERED INDEX [IX_Pa_Batch_Fee_Is_Flat_Fee_For_Batch_Is_Deleted] ON [CapsPay].[Pa_Batch_Fee] (  Is_Flat_Fee_For_Batch ASC  , Is_Deleted ASC  )   INCLUDE ( Batch_Id , Cap_Person_Day_Invoice_Amt , Cap_Person_Invoice_Amt , Cap_Person_Period_Invoice_Amt , Cap_Total_Invoice_Amt , Fee_Type_Id , Is_Default , Min_Invoice_Amt , Min_Person_Day_Invoice_Amt , Min_Person_Invoice_Amt , Min_Person_Period_Invoice_Amt , Rate )  WITH (  PAD_INDEX = OFF ,FILLFACTOR = 90   ,SORT_IN_TEMPDB = ON , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = OFF , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  ) ON [PRIMARY ]
GO
ALTER TABLE [CapsPay].[Pa_Batch_Fee] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Fee_Batch_Id_Pa_Batch] FOREIGN KEY ([Batch_Id]) REFERENCES [CapsPay].[Pa_Batch] ([Batch_Id])
GO
ALTER TABLE [CapsPay].[Pa_Batch_Fee] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Fee_Fee_Type_Id_Cf_Fee_Type] FOREIGN KEY ([Fee_Type_Id]) REFERENCES [CapsPay].[Cf_Fee_Type] ([Fee_Type_Id])
GO
