CREATE TABLE [CapsPay].[Tc_Timecard_Deduction_Alloc]
(
[Timecard_Deduction_Alloc_Id] [bigint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Timecard_Deduction_Id] [bigint] NULL,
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
[Calc_By] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Split_Units] [decimal] (20, 6) NOT NULL,
[Split_Deduction] [decimal] (20, 6) NOT NULL,
[Is_Deleted] [smallint] NULL,
[Created_On] [datetime] NOT NULL,
[Created_By] [int] NOT NULL,
[Updated_On] [datetime] NOT NULL,
[Updated_By] [int] NOT NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Deduction_Alloc] ADD CONSTRAINT [PK_Tc_Timecard_Deduction_Alloc] PRIMARY KEY CLUSTERED  ([Timecard_Deduction_Alloc_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Deduction_Alloc] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Deduction_Alloc_Timecard_Deduction_Id_Tc_Timecard_Deduction] FOREIGN KEY ([Timecard_Deduction_Id]) REFERENCES [CapsPay].[Tc_Timecard_Deduction] ([Timecard_Deduction_Id])
GO
