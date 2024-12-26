CREATE TABLE [CapsPay].[Tc_Fringe]
(
[Tc_Fringe_Id] [bigint] NOT NULL IDENTITY(38180620, 1) NOT FOR REPLICATION,
[Fr_Fringe_Line_Id] [int] NULL,
[Timecard_Header_Id] [bigint] NULL,
[Timecard_Day_Id] [bigint] NULL,
[Schedule_Occupation_Id] [int] NULL,
[Multiplier_Code] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Fringe_Rate] [decimal] (16, 6) NULL CONSTRAINT [DF_Tc_Fringe_Fringe_Rate] DEFAULT ((0.000000)),
[Calc_By] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Fringe_Quantity] [decimal] (13, 4) NULL,
[Fringe_Amount] [decimal] (13, 2) NULL,
[Client_Prod_Job_Num_Id] [int] NULL,
[Tk1_Val_Fringe] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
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
[Is_Payout_Pending] [bit] NULL CONSTRAINT [DF_Tc_Fringe_Payout_Pending] DEFAULT ((0)),
[Fringe_Effective_Date] [date] NULL,
[Is_Deleted] [smallint] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NOT NULL CONSTRAINT [DF_Tc_Fringe_Updated_On] DEFAULT (((1990)-(1))-(1)),
[Updated_By] [int] NULL,
[Temp_Id] [bigint] NULL,
[Er_Match_Max_Percent] [decimal] (11, 6)  NULL CONSTRAINT [DF_Tc_Fringe_Er_Match_Max_Percent] DEFAULT ((0.0000)),
[Fr_Fringe_Line_Detail_Id] [int] NULL,
[Is_Welfare_Day_Fringe] [bit] NULL CONSTRAINT [DF_Tc_Fringe_Is_Welfare_Day_Fringe] DEFAULT ((0)),
[Pay_Period_Week_Number] [int] NULL
 CONSTRAINT [PK_Tc_Fringe] PRIMARY KEY NONCLUSTERED
( [Tc_Fringe_Id] ASC,[Updated_On] ASC )WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [Partition_By_Year_PS]([Updated_On])
GO

CREATE UNIQUE CLUSTERED INDEX [ClusteredIndex_on_Partition_By_Year_PS_Tc_Fringe_Updated_On] ON [CapsPay].[Tc_Fringe] ([Updated_On] ASC, [Tc_Fringe_Id] ASC) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [Partition_By_Year_PS]([Updated_On])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Fringe_Timecard_Day_Id_Is_Deleted_Fringe_Amount] ON [CapsPay].[Tc_Fringe] ([Timecard_Day_Id], [Is_Deleted], [Fringe_Amount]) INCLUDE ([Fr_Fringe_Line_Id], [Tc_Fringe_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Fringe_Fr_Fringe_Line_Id_Is_Deleted] ON [CapsPay].[Tc_Fringe] ([Fr_Fringe_Line_Id], [Is_Deleted]) INCLUDE ([Timecard_Header_Id], [Timecard_Day_Id], [Schedule_Occupation_Id], [Multiplier_Code], [Fringe_Rate], [Fringe_Quantity], [Fringe_Amount], [Client_Prod_Job_Num_Id], [Tk1_Val_Fringe], [Tk1_Val], [Tk2_Val], [Tk3_Val], [Tk4_Val], [Tk5_Val], [Tk6_Val], [Tk7_Val], [Tk8_Val], [Tk9_Val], [Tk10_Val], [Fringe_Effective_Date]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Fringe_Is_Deleted] ON [CapsPay].[Tc_Fringe] ([Is_Deleted]) INCLUDE ([Fr_Fringe_Line_Id], [Timecard_Header_Id], [Timecard_Day_Id], [Schedule_Occupation_Id], [Multiplier_Code], [Fringe_Rate], [Calc_By], [Fringe_Quantity], [Fringe_Amount], [Client_Prod_Job_Num_Id], [Tk1_Val_Fringe], [Tk1_Val], [Tk2_Val], [Tk3_Val], [Tk4_Val], [Tk5_Val], [Tk6_Val], [Tk7_Val], [Tk8_Val], [Tk9_Val], [Tk10_Val], [Is_Payout_Pending], [Fringe_Effective_Date], [Update_Count], [Temp_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Fringe_Timecard_Header_Id_Is_Deleted_Fringe_Amount] ON [CapsPay].[Tc_Fringe] ([Timecard_Header_Id], [Is_Deleted], [Fringe_Amount]) INCLUDE ([Multiplier_Code], [Calc_By], [Er_Match_Max_Percent], [Fr_Fringe_Line_Id], [Fringe_Rate], [Fringe_Effective_Date], [Fringe_Quantity], [Tk8_Val], [Tk7_Val], [Tk9_Val], [Update_Count], [Updated_By], [Schedule_Occupation_Id], [Tk6_Val], [Tk5_Val], [Tk4_Val], [Tk3_Val], [Tk2_Val], [Tk10_Val], [Tk1_Val], [Timecard_Day_Id], [Tc_Fringe_Id], [Updated_On]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Fringe_Timecard_Header_Id_Is_Deleted] ON [CapsPay].[Tc_Fringe] ([Is_Deleted], [Timecard_Header_Id]) INCLUDE ([Timecard_Day_Id], [Temp_Id], [Tk1_Val], [Tk1_Val_Fringe], [Tk10_Val], [Tk2_Val], [Tk3_Val], [Tk4_Val], [Tk5_Val], [Tk6_Val], [Schedule_Occupation_Id], [Updated_By], [Update_Count], [Tk9_Val], [Tk7_Val], [Tk8_Val], [Fringe_Quantity], [Fringe_Amount], [Fringe_Effective_Date], [Fringe_Rate], [Fr_Fringe_Line_Id], [Er_Match_Max_Percent], [Client_Prod_Job_Num_Id], [Calc_By], [Multiplier_Code], [Is_Payout_Pending]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Fringe_Is_Deleted_Fringe_Amount] ON [CapsPay].[Tc_Fringe] ([Is_Deleted], [Fringe_Amount]) INCLUDE ([Fr_Fringe_Line_Id], [Fringe_Quantity], [Timecard_Header_Id], [Timecard_Day_Id], [Tc_Fringe_Id]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Tc_Fringe] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Fringe_Client_Prod_Job_Num_Id_Cl_Client_Prod_Job_Num] FOREIGN KEY ([Client_Prod_Job_Num_Id]) REFERENCES [CapsPay].[Cl_Client_Prod_Job_Num] ([Client_Prod_Job_Num_Id])
GO
ALTER TABLE [CapsPay].[Tc_Fringe] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Fringe_Fr_Fringe_Line_Id_Fr_Fringe_Line] FOREIGN KEY ([Fr_Fringe_Line_Id]) REFERENCES [CapsPay].[Fr_Fringe_Line] ([Fr_Fringe_Line_Id])
GO
ALTER TABLE [CapsPay].[Tc_Fringe] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Fringe_Schedule_Occupation_Id_Hg_Schedule_Occupation] FOREIGN KEY ([Schedule_Occupation_Id]) REFERENCES [CapsPay].[Hg_Schedule_Occupation] ([Schedule_Occupation_Id])
GO
ALTER TABLE [CapsPay].[Tc_Fringe] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Fringe_Timecard_Day_Id_Tc_Timecard_Day] FOREIGN KEY ([Timecard_Day_Id]) REFERENCES [CapsPay].[Tc_Timecard_Day] ([Timecard_Day_Id])
GO
ALTER TABLE [CapsPay].[Tc_Fringe] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Fringe_Timecard_Header_Id_Tc_Timecard_Header] FOREIGN KEY ([Timecard_Header_Id]) REFERENCES [CapsPay].[Tc_Timecard_Header] ([Timecard_Header_Id])
GO
