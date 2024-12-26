CREATE TABLE [CapsPay].[Tc_Timecard_Gross_Alloc]
(
[Timecard_Gross_Alloc_Id] [bigint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Timecard_Gross_Id] [bigint] NULL,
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
[Split_Type] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Calc_By] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Split_Units] [decimal] (20, 6) NOT NULL,
[Split_Hours] [decimal] (9, 6) NOT NULL,
[Split_Gross] [decimal] (20, 6) NOT NULL,
[Is_Deleted] [smallint] NULL,
[Created_On] [datetime] NOT NULL,
[Created_By] [int] NOT NULL,
[Updated_On] [datetime] NOT NULL,
[Updated_By] [int] NOT NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Alloc] ADD CONSTRAINT [PK_Tc_Timecard_Gross_Alloc] PRIMARY KEY CLUSTERED  ([Timecard_Gross_Alloc_Id]) ON [PRIMARY]
GO
--ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Alloc] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Gross_Alloc_Timecard_Gross_Id_Tc_Timecard_Gross] FOREIGN KEY ([Timecard_Gross_Id]) REFERENCES [CapsPay].[Tc_Timecard_Gross] ([Timecard_Gross_Id])
--GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Gross_Alloc_Timecard_Gross_Id_Is_Deleted ON [CapsPay].[Tc_Timecard_Gross_Alloc] ([Timecard_Gross_Id], [Is_Deleted]) INCLUDE([Tk1_Val], [Tk2_Val],[Tk3_Val],[Tk4_Val],[Tk5_Val],[Tk6_Val],[Tk7_Val],[Tk8_Val],[Tk9_Val],[Tk10_Val],[Split_Type],[Calc_By],[Split_Units],[Split_Hours],[Split_Gross]) ON [PRIMARY] 
GO
