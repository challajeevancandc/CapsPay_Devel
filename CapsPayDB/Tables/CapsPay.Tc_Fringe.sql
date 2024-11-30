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
[Pay_Period_Week_Number] [decimal] (3, 1) NULL
 CONSTRAINT [PK_Tc_Fringe] PRIMARY KEY NONCLUSTERED
( [Tc_Fringe_Id] ASC,[Updated_On] ASC )WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [Partition_By_Year_PS]([Updated_On])
GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Tc_Fringe]
ON [CapsPay].[Tc_Fringe]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Tc_Fringe (Tc_Fringe_Id,
                                                         Fr_Fringe_Line_Id,
                                                         Timecard_Header_Id,
                                                         Timecard_Day_Id,
                                                         Schedule_Occupation_Id,
                                                         Multiplier_Code,
                                                         Fringe_Rate,
                                                         Calc_By,
                                                         Fringe_Quantity,
                                                         Fringe_Amount,
                                                         Client_Prod_Job_Num_Id,
                                                         Tk1_Val_Fringe,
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
                                                         Is_Payout_Pending,
                                                         Fringe_Effective_Date,
                                                         Is_Deleted,
                                                         Update_Count,
                                                         Updated_On,
                                                         Updated_By,
                                                         Temp_Id,
														 Er_Match_Max_Percent,
														 Fr_Fringe_Line_Detail_Id,
														 Is_Welfare_Day_Fringe,
														 Pay_Period_Week_Number)
    SELECT      dd.Tc_Fringe_Id,
                dd.Fr_Fringe_Line_Id,
                dd.Timecard_Header_Id,
                dd.Timecard_Day_Id,
                dd.Schedule_Occupation_Id,
                dd.Multiplier_Code,
                dd.Fringe_Rate,
                dd.Calc_By,
                dd.Fringe_Quantity,
                dd.Fringe_Amount,
                dd.Client_Prod_Job_Num_Id,
                dd.Tk1_Val_Fringe,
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
                dd.Is_Payout_Pending,
                dd.Fringe_Effective_Date,
                dd.Is_Deleted,
                dd.Update_Count,
                dd.Updated_On,
                dd.Updated_By,
                dd.Temp_Id,
				dd.Er_Match_Max_Percent,
				dd.Fr_Fringe_Line_Detail_Id,
				dd.Is_Welfare_Day_Fringe,
				dd.Pay_Period_Week_Number
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Tc_Fringe_Id = dd.Tc_Fringe_Id
     WHERE      (   ISNULL(id.Fr_Fringe_Line_Id, 0) != ISNULL(dd.Fr_Fringe_Line_Id, 0)
               OR   ISNULL(id.Timecard_Header_Id, 0) != ISNULL(dd.Timecard_Header_Id, 0)
               OR   ISNULL(id.Timecard_Day_Id, 0) != ISNULL(dd.Timecard_Day_Id, 0)
               OR   ISNULL(id.Schedule_Occupation_Id, 0) != ISNULL(dd.Schedule_Occupation_Id, 0)
               OR   ISNULL(id.Multiplier_Code, '') != ISNULL(dd.Multiplier_Code, '')
               OR   ISNULL(id.Fringe_Rate, 0) != ISNULL(dd.Fringe_Rate, 0)
               OR   ISNULL(id.Calc_By, '') != ISNULL(dd.Calc_By, '')
               OR   ISNULL(id.Fringe_Quantity, 0) != ISNULL(dd.Fringe_Quantity, 0)
               OR   ISNULL(id.Fringe_Amount, 0) != ISNULL(dd.Fringe_Amount, 0)
               OR   ISNULL(id.Client_Prod_Job_Num_Id, 0) != ISNULL(dd.Client_Prod_Job_Num_Id, 0)
               OR   ISNULL(id.Tk1_Val_Fringe, '') != ISNULL(dd.Tk1_Val_Fringe, '')
               OR   ISNULL(id.Tk1_Val, '') != ISNULL(dd.Tk1_Val, '')
               OR   ISNULL(id.Tk2_Val, '') != ISNULL(dd.Tk2_Val, '')
               OR   ISNULL(id.Tk3_Val, '') != ISNULL(dd.Tk3_Val, '')
               OR   ISNULL(id.Tk4_Val, '') != ISNULL(dd.Tk4_Val, '')
               OR   ISNULL(id.Tk5_Val, '') != ISNULL(dd.Tk5_Val, '')
               OR   ISNULL(id.Tk6_Val, '') != ISNULL(dd.Tk6_Val, '')
               OR   ISNULL(id.Tk7_Val, '') != ISNULL(dd.Tk7_Val, '')
               OR   ISNULL(id.Tk8_Val, '') != ISNULL(dd.Tk8_Val, '')
               OR   ISNULL(id.Tk9_Val, '') != ISNULL(dd.Tk9_Val, '')
               OR   ISNULL(id.Tk10_Val, '') != ISNULL(dd.Tk10_Val, '')
               OR   ISNULL(id.Is_Payout_Pending, 0) != ISNULL(dd.Is_Payout_Pending, 0)
               OR   ISNULL(id.Fringe_Effective_Date, '') != ISNULL(dd.Fringe_Effective_Date, '')
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
               OR   ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
               OR   ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
               OR   ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
               OR   ISNULL(id.Temp_Id, 0) != ISNULL(dd.Temp_Id, 0)
			   OR   ISNULL(id.Er_Match_Max_Percent, 0.00) != ISNULL(dd.Er_Match_Max_Percent, 0.00))
			   OR   ISNULL(id.Fr_Fringe_Line_Detail_Id, 0) != ISNULL(dd.Fr_Fringe_Line_Detail_Id, 0)
			   OR   ISNULL(id.Is_Welfare_Day_Fringe, 0) != ISNULL(dd.Is_Welfare_Day_Fringe, 0)
			   OR   ISNULL(id.Pay_Period_Week_Number, 0.00) != ISNULL(dd.Pay_Period_Week_Number, 0.00));
END;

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
