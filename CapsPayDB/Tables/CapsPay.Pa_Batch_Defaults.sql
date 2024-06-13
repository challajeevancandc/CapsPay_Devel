CREATE TABLE [CapsPay].[Pa_Batch_Defaults]
(
[Batch_Defaults_Id] [int] NOT NULL IDENTITY(209802, 1) NOT FOR REPLICATION,
[Batch_Id] [bigint] NULL,
[Shoot_Date] [date] NULL,
[Work_Zone] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Crew_Call_Time] [decimal] (5, 2) NULL,
[Is_Ndb_Flag] [bit] NULL,
[Is_Walking_Meal] [bit] NULL,
[Is_Grace_Meal1] [bit] NULL,
[Is_Grace_Meal2] [bit] NULL,
[Is_Grace_Wrap] [bit] NULL,
[Time_In] [decimal] (5, 2) NULL,
[Time_M1_Out] [decimal] (5, 2) NULL,
[Time_M1_In] [decimal] (5, 2) NULL,
[Time_Out] [decimal] (5, 2) NULL,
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
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Project_Location_Id] [int] NULL
) ON [PRIMARY]
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Pa_Batch_Defaults]
ON [CapsPay].[Pa_Batch_Defaults]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Pa_Batch_Defaults
    (
        Batch_Defaults_Id,
        Batch_Id,
        Shoot_Date,
        Work_Zone,
        Crew_Call_Time,
        Is_Ndb_Flag,
        Is_Walking_Meal,
        Is_Grace_Meal1,
        Is_Grace_Meal2,
        Is_Grace_Wrap,
        Time_In,
        Time_M1_Out,
        Time_M1_In,
        Time_Out,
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
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By,
        Project_Location_Id
    )
    SELECT dd.Batch_Defaults_Id,
           dd.Batch_Id,
           dd.Shoot_Date,
           dd.Work_Zone,
           dd.Crew_Call_Time,
           dd.Is_Ndb_Flag,
           dd.Is_Walking_Meal,
           dd.Is_Grace_Meal1,
           dd.Is_Grace_Meal2,
           dd.Is_Grace_Wrap,
           dd.Time_In,
           dd.Time_M1_Out,
           dd.Time_M1_In,
           dd.Time_Out,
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
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By,
           dd.Project_Location_Id
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Batch_Defaults_Id = dd.Batch_Defaults_Id
    WHERE (
              ISNULL(id.Batch_Id, 0) != ISNULL(dd.Batch_Id, 0)
              OR ISNULL(id.Shoot_Date, '') != ISNULL(dd.Shoot_Date, '')
              OR ISNULL(id.Work_Zone, '') != ISNULL(dd.Work_Zone, '')
              OR ISNULL(id.Crew_Call_Time, 0) != ISNULL(dd.Crew_Call_Time, 0)
              OR ISNULL(id.Is_Ndb_Flag, 0) != ISNULL(dd.Is_Ndb_Flag, 0)
              OR ISNULL(id.Is_Walking_Meal, 0) != ISNULL(dd.Is_Walking_Meal, 0)
              OR ISNULL(id.Is_Grace_Meal1, 0) != ISNULL(dd.Is_Grace_Meal1, 0)
              OR ISNULL(id.Is_Grace_Meal2, 0) != ISNULL(dd.Is_Grace_Meal2, 0)
              OR ISNULL(id.Is_Grace_Wrap, 0) != ISNULL(dd.Is_Grace_Wrap, 0)
              OR ISNULL(id.Time_In, 0) != ISNULL(dd.Time_In, 0)
              OR ISNULL(id.Time_M1_Out, 0) != ISNULL(dd.Time_M1_Out, 0)
              OR ISNULL(id.Time_M1_In, 0) != ISNULL(dd.Time_M1_In, 0)
              OR ISNULL(id.Time_Out, 0) != ISNULL(dd.Time_Out, 0)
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
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Project_Location_Id, 0) != ISNULL(dd.Project_Location_Id, 0)
          );
END;
GO
ALTER TABLE [CapsPay].[Pa_Batch_Defaults] ADD CONSTRAINT [PK_Pa_Batch_Defaults] PRIMARY KEY CLUSTERED  ([Batch_Defaults_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pa_Batch_Defaults_Batch_Id_Is_Deleted] ON [CapsPay].[Pa_Batch_Defaults] ([Batch_Id], [Is_Deleted]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pa_Batch_Defaults_Is_Deleted] ON [CapsPay].[Pa_Batch_Defaults] ([Is_Deleted]) INCLUDE ([Batch_Defaults_Id],[Updated_On]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Pa_Batch_Defaults] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Defaults_Batch_Id_Pa_Batch] FOREIGN KEY ([Batch_Id]) REFERENCES [CapsPay].[Pa_Batch] ([Batch_Id])
GO
ALTER TABLE [CapsPay].[Pa_Batch_Defaults] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Defaults_Project_Location_Id_Cl_Project_Location] FOREIGN KEY ([Project_Location_Id]) REFERENCES [CapsPay].[Cl_Project_Location] ([Project_Location_Id])
GO