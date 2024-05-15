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
[Project_Location_Id] [int] NULL,
[Is_Home_State] [BIT] NULL
) ON [PRIMARY]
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