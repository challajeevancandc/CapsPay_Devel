CREATE TABLE [CapsPay].[Em_Occupation]
(
[Occupation_Id] [int] NOT NULL IDENTITY(1452447, 1) NOT FOR REPLICATION,
[Project_Employee_Id] [int] NULL,
[Schedule_Occupation_Id] [int] NULL,
[Effective_Date] [date] NULL,
[Pay_Rate] [decimal] (16, 6) NULL,
[Distant_Pay_Rate] [decimal] (16, 6) NULL,
[Rate_Units] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Hourly_Pay_Rate] [decimal] (16, 6) NULL,
[Distant_Hourly_Pay_Rate] [decimal] (16, 6) NULL,
[Is_Pay_Premium_Ot] [bit] NULL CONSTRAINT [DF_Em_Occupation_Is_Pay_Premium_Ot] DEFAULT ((0)),
[Ot_Premium_Based_On] [decimal] (6, 4) NULL CONSTRAINT [DF_Em_Occupation_Ot_Premium_Based_On] DEFAULT ((0.0000)),
[Distant_Ot_Premium_Based_On] [decimal] (6, 4) NULL,
[Hourly_Ot_Rate] [decimal] (16, 6) NULL,
[Distant_Hourly_Ot_Rate] [decimal] (16, 6) NULL,
[Min_Call_Hrs] [decimal] (9, 2) NULL,
[Guarantee_Hours] [decimal] (9, 2) NULL,
[Distant_Guarantee_Hours] [decimal] (9, 2) NULL,
[Guarantee_Days] [int] NULL,
[Distant_Guarantee_Days] [int] NULL,
[Prod_Fee] [decimal] (9, 2) NULL,
[Distant_Prod_Fee] [decimal] (9, 2) NULL,
[Prod_Fee_Cap] [decimal] (9, 2) NULL,
[Distant_Prod_Fee_Cap] [decimal] (9, 2) NULL,
[Prod_Fee_Units] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk1_Default] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk2_Default] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk3_Default] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk4_Default] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk5_Default] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk6_Default] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk7_Default] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk8_Default] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk9_Default] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk10_Default] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Distant_Tk1_Default] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Distant_Tk2_Default] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Distant_Tk3_Default] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Distant_Tk4_Default] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Distant_Tk5_Default] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Distant_Tk6_Default] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Distant_Tk7_Default] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Distant_Tk8_Default] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Distant_Tk9_Default] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Distant_Tk10_Default] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Em_Occupation] PRIMARY KEY CLUSTERED
(
	[Occupation_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Em_Occupation])
--)
--GO
CREATE NONCLUSTERED INDEX [IX_Em_Occupation_Effective_Date_Is_Deleted] ON [CapsPay].[Em_Occupation] ([Effective_Date], [Is_Deleted]) INCLUDE ([Distant_Guarantee_Days], [Distant_Guarantee_Hours], [Distant_Hourly_Ot_Rate], [Distant_Hourly_Pay_Rate], [Distant_Ot_Premium_Based_On], [Distant_Pay_Rate], [Distant_Prod_Fee], [Distant_Prod_Fee_Cap], [Distant_Tk1_Default], [Distant_Tk10_Default], [Distant_Tk2_Default], [Distant_Tk3_Default], [Distant_Tk4_Default], [Distant_Tk5_Default], [Distant_Tk6_Default], [Distant_Tk7_Default], [Distant_Tk8_Default], [Distant_Tk9_Default], [Guarantee_Days], [Guarantee_Hours], [Hourly_Ot_Rate], [Hourly_Pay_Rate], [Is_Pay_Premium_Ot], [Min_Call_Hrs], [Occupation_Id], [Ot_Premium_Based_On], [Pay_Rate], [Prod_Fee], [Prod_Fee_Cap], [Prod_Fee_Units], [Project_Employee_Id], [Rate_Units], [Schedule_Occupation_Id], [Tk1_Default], [Tk10_Default], [Tk2_Default], [Tk3_Default], [Tk4_Default], [Tk5_Default], [Tk6_Default], [Tk7_Default], [Tk8_Default], [Tk9_Default], [Update_Count], [Updated_By], [Updated_On]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Occupation_Is_Deleted] ON [CapsPay].[Em_Occupation] ([Is_Deleted]) INCLUDE ([Guarantee_Days], [Guarantee_Hours], [Hourly_Ot_Rate], [Is_Pay_Premium_Ot], [Min_Call_Hrs], [Occupation_Id], [Ot_Premium_Based_On], [Pay_Rate], [Project_Employee_Id], [Rate_Units], [Schedule_Occupation_Id], [Update_Count], [Updated_On]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Occupation_Project_Employee_Id_Is_Deleted] ON [CapsPay].[Em_Occupation] ([Project_Employee_Id], [Is_Deleted]) INCLUDE ([Guarantee_Days], [Guarantee_Hours], [Hourly_Ot_Rate], [Is_Pay_Premium_Ot], [Min_Call_Hrs], [Occupation_Id], [Ot_Premium_Based_On], [Pay_Rate], [Rate_Units], [Schedule_Occupation_Id], [Update_Count], [Updated_On]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Occupation_Schedule_Occupation_Id] ON [CapsPay].[Em_Occupation] ([Schedule_Occupation_Id]) INCLUDE ([Distant_Guarantee_Days], [Distant_Guarantee_Hours], [Distant_Hourly_Ot_Rate], [Distant_Hourly_Pay_Rate], [Distant_Ot_Premium_Based_On], [Distant_Pay_Rate], [Distant_Prod_Fee], [Distant_Prod_Fee_Cap], [Distant_Tk1_Default], [Distant_Tk10_Default], [Distant_Tk2_Default], [Distant_Tk3_Default], [Distant_Tk4_Default], [Distant_Tk5_Default], [Distant_Tk6_Default], [Distant_Tk7_Default], [Distant_Tk8_Default], [Distant_Tk9_Default], [Effective_Date], [Guarantee_Days], [Guarantee_Hours], [Hourly_Ot_Rate], [Hourly_Pay_Rate], [Is_Deleted], [Is_Pay_Premium_Ot], [Min_Call_Hrs], [Occupation_Id], [Ot_Premium_Based_On], [Pay_Rate], [Prod_Fee], [Prod_Fee_Cap], [Prod_Fee_Units], [Project_Employee_Id], [Rate_Units], [Tk1_Default], [Tk10_Default], [Tk2_Default], [Tk3_Default], [Tk4_Default], [Tk5_Default], [Tk6_Default], [Tk7_Default], [Tk8_Default], [Tk9_Default], [Update_Count], [Updated_By], [Updated_On]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Occupation_Schedule_Occupation_Id_Is_Deleted] ON [CapsPay].[Em_Occupation] ([Schedule_Occupation_Id], [Is_Deleted]) INCLUDE ([Occupation_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Occupation_Updated_By] ON [CapsPay].[Em_Occupation] ([Updated_By]) INCLUDE ([Distant_Guarantee_Days], [Distant_Guarantee_Hours], [Distant_Hourly_Ot_Rate], [Distant_Hourly_Pay_Rate], [Distant_Ot_Premium_Based_On], [Distant_Pay_Rate], [Distant_Prod_Fee], [Distant_Prod_Fee_Cap], [Distant_Tk1_Default], [Distant_Tk10_Default], [Distant_Tk2_Default], [Distant_Tk3_Default], [Distant_Tk4_Default], [Distant_Tk5_Default], [Distant_Tk6_Default], [Distant_Tk7_Default], [Distant_Tk8_Default], [Distant_Tk9_Default], [Effective_Date], [Guarantee_Days], [Guarantee_Hours], [Hourly_Ot_Rate], [Hourly_Pay_Rate], [Is_Deleted], [Is_Pay_Premium_Ot], [Min_Call_Hrs], [Occupation_Id], [Ot_Premium_Based_On], [Pay_Rate], [Prod_Fee], [Prod_Fee_Cap], [Prod_Fee_Units], [Project_Employee_Id], [Rate_Units], [Schedule_Occupation_Id], [Tk1_Default], [Tk10_Default], [Tk2_Default], [Tk3_Default], [Tk4_Default], [Tk5_Default], [Tk6_Default], [Tk7_Default], [Tk8_Default], [Tk9_Default], [Update_Count], [Updated_On]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Occupation_Updated_On] ON [CapsPay].[Em_Occupation] ([Updated_On]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Em_Occupation] WITH NOCHECK ADD CONSTRAINT [FK_Em_Occupation_Project_Employee_Id_Em_Project_Employee] FOREIGN KEY ([Project_Employee_Id]) REFERENCES [CapsPay].[Em_Project_Employee] ([Project_Employee_Id])
GO
ALTER TABLE [CapsPay].[Em_Occupation] WITH NOCHECK ADD CONSTRAINT [FK_Em_Occupation_Schedule_Occupation_Id_Hg_Schedule_Occupation] FOREIGN KEY ([Schedule_Occupation_Id]) REFERENCES [CapsPay].[Hg_Schedule_Occupation] ([Schedule_Occupation_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Em_Occupation]
ON [CapsPay].[Em_Occupation]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Em_Occupation
    (
        Occupation_Id,
        Project_Employee_Id,
        Schedule_Occupation_Id,
        Effective_Date,
        Pay_Rate,
        Distant_Pay_Rate,
        Rate_Units,
        Hourly_Pay_Rate,
        Distant_Hourly_Pay_Rate,
        Is_Pay_Premium_Ot,
        Ot_Premium_Based_On,
        Distant_Ot_Premium_Based_On,
        Hourly_Ot_Rate,
        Distant_Hourly_Ot_Rate,
        Min_Call_Hrs,
        Guarantee_Hours,
        Distant_Guarantee_Hours,
        Guarantee_Days,
        Distant_Guarantee_Days,
        Prod_Fee,
        Distant_Prod_Fee,
        Prod_Fee_Cap,
        Distant_Prod_Fee_Cap,
        Prod_Fee_Units,
        Tk1_Default,
        Tk2_Default,
        Tk3_Default,
        Tk4_Default,
        Tk5_Default,
        Tk6_Default,
        Tk7_Default,
        Tk8_Default,
        Tk9_Default,
        Tk10_Default,
        Distant_Tk1_Default,
        Distant_Tk2_Default,
        Distant_Tk3_Default,
        Distant_Tk4_Default,
        Distant_Tk5_Default,
        Distant_Tk6_Default,
        Distant_Tk7_Default,
        Distant_Tk8_Default,
        Distant_Tk9_Default,
        Distant_Tk10_Default,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By
    )
    SELECT dd.Occupation_Id,
           dd.Project_Employee_Id,
           dd.Schedule_Occupation_Id,
           dd.Effective_Date,
           dd.Pay_Rate,
           dd.Distant_Pay_Rate,
           dd.Rate_Units,
           dd.Hourly_Pay_Rate,
           dd.Distant_Hourly_Pay_Rate,
           dd.Is_Pay_Premium_Ot,
           dd.Ot_Premium_Based_On,
           dd.Distant_Ot_Premium_Based_On,
           dd.Hourly_Ot_Rate,
           dd.Distant_Hourly_Ot_Rate,
           dd.Min_Call_Hrs,
           dd.Guarantee_Hours,
           dd.Distant_Guarantee_Hours,
           dd.Guarantee_Days,
           dd.Distant_Guarantee_Days,
           dd.Prod_Fee,
           dd.Distant_Prod_Fee,
           dd.Prod_Fee_Cap,
           dd.Distant_Prod_Fee_Cap,
           dd.Prod_Fee_Units,
           dd.Tk1_Default,
           dd.Tk2_Default,
           dd.Tk3_Default,
           dd.Tk4_Default,
           dd.Tk5_Default,
           dd.Tk6_Default,
           dd.Tk7_Default,
           dd.Tk8_Default,
           dd.Tk9_Default,
           dd.Tk10_Default,
           dd.Distant_Tk1_Default,
           dd.Distant_Tk2_Default,
           dd.Distant_Tk3_Default,
           dd.Distant_Tk4_Default,
           dd.Distant_Tk5_Default,
           dd.Distant_Tk6_Default,
           dd.Distant_Tk7_Default,
           dd.Distant_Tk8_Default,
           dd.Distant_Tk9_Default,
           dd.Distant_Tk10_Default,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Occupation_Id = dd.Occupation_Id
    WHERE (
              ISNULL(id.Project_Employee_Id, 0) != ISNULL(dd.Project_Employee_Id, 0)
              OR ISNULL(id.Schedule_Occupation_Id, 0) != ISNULL(dd.Schedule_Occupation_Id, 0)
              OR ISNULL(id.Effective_Date, '') != ISNULL(dd.Effective_Date, '')
              OR ISNULL(id.Pay_Rate, 0) != ISNULL(dd.Pay_Rate, 0)
              OR ISNULL(id.Distant_Pay_Rate, 0) != ISNULL(dd.Distant_Pay_Rate, 0)
              OR ISNULL(id.Rate_Units, '') != ISNULL(dd.Rate_Units, '')
              OR ISNULL(id.Hourly_Pay_Rate, 0) != ISNULL(dd.Hourly_Pay_Rate, 0)
              OR ISNULL(id.Distant_Hourly_Pay_Rate, 0) != ISNULL(dd.Distant_Hourly_Pay_Rate, 0)
              OR ISNULL(id.Is_Pay_Premium_Ot, 0) != ISNULL(dd.Is_Pay_Premium_Ot, 0)
              OR ISNULL(id.Ot_Premium_Based_On, 0) != ISNULL(dd.Ot_Premium_Based_On, 0)
              OR ISNULL(id.Distant_Ot_Premium_Based_On, 0) != ISNULL(dd.Distant_Ot_Premium_Based_On, 0)
              OR ISNULL(id.Hourly_Ot_Rate, 0) != ISNULL(dd.Hourly_Ot_Rate, 0)
              OR ISNULL(id.Distant_Hourly_Ot_Rate, 0) != ISNULL(dd.Distant_Hourly_Ot_Rate, 0)
              OR ISNULL(id.Min_Call_Hrs, 0) != ISNULL(dd.Min_Call_Hrs, 0)
              OR ISNULL(id.Guarantee_Hours, 0) != ISNULL(dd.Guarantee_Hours, 0)
              OR ISNULL(id.Distant_Guarantee_Hours, 0) != ISNULL(dd.Distant_Guarantee_Hours, 0)
              OR ISNULL(id.Guarantee_Days, 0) != ISNULL(dd.Guarantee_Days, 0)
              OR ISNULL(id.Distant_Guarantee_Days, 0) != ISNULL(dd.Distant_Guarantee_Days, 0)
              OR ISNULL(id.Prod_Fee, 0) != ISNULL(dd.Prod_Fee, 0)
              OR ISNULL(id.Distant_Prod_Fee, 0) != ISNULL(dd.Distant_Prod_Fee, 0)
              OR ISNULL(id.Prod_Fee_Cap, 0) != ISNULL(dd.Prod_Fee_Cap, 0)
              OR ISNULL(id.Distant_Prod_Fee_Cap, 0) != ISNULL(dd.Distant_Prod_Fee_Cap, 0)
              OR ISNULL(id.Prod_Fee_Units, '') != ISNULL(dd.Prod_Fee_Units, '')
              OR ISNULL(id.Tk1_Default, '') != ISNULL(dd.Tk1_Default, '')
              OR ISNULL(id.Tk2_Default, '') != ISNULL(dd.Tk2_Default, '')
              OR ISNULL(id.Tk3_Default, '') != ISNULL(dd.Tk3_Default, '')
              OR ISNULL(id.Tk4_Default, '') != ISNULL(dd.Tk4_Default, '')
              OR ISNULL(id.Tk5_Default, '') != ISNULL(dd.Tk5_Default, '')
              OR ISNULL(id.Tk6_Default, '') != ISNULL(dd.Tk6_Default, '')
              OR ISNULL(id.Tk7_Default, '') != ISNULL(dd.Tk7_Default, '')
              OR ISNULL(id.Tk8_Default, '') != ISNULL(dd.Tk8_Default, '')
              OR ISNULL(id.Tk9_Default, '') != ISNULL(dd.Tk9_Default, '')
              OR ISNULL(id.Tk10_Default, '') != ISNULL(dd.Tk10_Default, '')
              OR ISNULL(id.Distant_Tk1_Default, '') != ISNULL(dd.Distant_Tk1_Default, '')
              OR ISNULL(id.Distant_Tk2_Default, '') != ISNULL(dd.Distant_Tk2_Default, '')
              OR ISNULL(id.Distant_Tk3_Default, '') != ISNULL(dd.Distant_Tk3_Default, '')
              OR ISNULL(id.Distant_Tk4_Default, '') != ISNULL(dd.Distant_Tk4_Default, '')
              OR ISNULL(id.Distant_Tk5_Default, '') != ISNULL(dd.Distant_Tk5_Default, '')
              OR ISNULL(id.Distant_Tk6_Default, '') != ISNULL(dd.Distant_Tk6_Default, '')
              OR ISNULL(id.Distant_Tk7_Default, '') != ISNULL(dd.Distant_Tk7_Default, '')
              OR ISNULL(id.Distant_Tk8_Default, '') != ISNULL(dd.Distant_Tk8_Default, '')
              OR ISNULL(id.Distant_Tk9_Default, '') != ISNULL(dd.Distant_Tk9_Default, '')
              OR ISNULL(id.Distant_Tk10_Default, '') != ISNULL(dd.Distant_Tk10_Default, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;

GO