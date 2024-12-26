CREATE TABLE [CapsPay].[Pa_Batch_Deduction]
(
[Batch_Deduction_Id] [smallint] NOT NULL IDENTITY(151, 1) NOT FOR REPLICATION,
[Batch_Id] [bigint] NULL,
[Deduction_Type_Id] [int] NULL,
[Deduction_Date] [date] NULL,
[Is_Billable_Deduction] [bit] NULL CONSTRAINT [DF_Pa_Batch_Deduction_Is_Billable_Deduction] DEFAULT ((0)),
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
[Calc_By] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Calc_Rate] [decimal] (16, 6) NULL,
[Pr_Vendor_Id] [int] NULL,
[Note] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Pa_Batch_Deduction_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Pa_Batch_Deduction_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Pa_Batch_Deduction] PRIMARY KEY CLUSTERED
(
	[Batch_Deduction_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Pa_Batch_Deduction])
--)
--GO
GO
ALTER TABLE [CapsPay].[Pa_Batch_Deduction] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Deduction_Batch_Id_Pa_Batch] FOREIGN KEY ([Batch_Id]) REFERENCES [CapsPay].[Pa_Batch] ([Batch_Id])
GO
ALTER TABLE [CapsPay].[Pa_Batch_Deduction] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Deduction_Deduction_Type_Id_Pr_Deduction_Type] FOREIGN KEY ([Deduction_Type_Id]) REFERENCES [CapsPay].[Pr_Deduction_Type] ([Deduction_Type_Id])
GO
ALTER TABLE [CapsPay].[Pa_Batch_Deduction] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Deduction_Pr_Vendor_Id_Pr_Vendor] FOREIGN KEY ([Pr_Vendor_Id]) REFERENCES [CapsPay].[Pr_Vendor] ([Pr_Vendor_Id])
GO
