CREATE TABLE [CapsPay].[Schedule_Job_Log]
(
[Schedule_Job_Log_Id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Job_Type] [varchar] (30)  ,
[Params] [varchar] (20) ,
[Msg] [varchar] (max),
[Creation_Time] [datetime] NOT NULL DEFAULT GETDATE() 
)
GO

  -- Constraints and Indexes

ALTER TABLE [CapsPay].[Schedule_Job_Log] ADD CONSTRAINT [PK_Schedule_Job_Log] PRIMARY KEY CLUSTERED ([Schedule_Job_Log_Id]) ON [PRIMARY]

GO

CREATE NONCLUSTERED INDEX [IX_Schedule_Job_Log_Creation_Time] ON [CapsPay].[Schedule_Job_Log] (Creation_Time) INCLUDE (Schedule_Job_Log_Id)
GO
CREATE NONCLUSTERED INDEX [IX_Schedule_Job_Log_Job_Type_Params] ON [CapsPay].[Schedule_Job_Log] ([Job_Type], [Params]) INCLUDE ([Msg], [Creation_Time]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Schedule_Job_Log_Params] ON [CapsPay].[Schedule_Job_Log] ([Params]) INCLUDE ([Job_Type], [Msg], [Creation_Time]) ON [PRIMARY]
GO
