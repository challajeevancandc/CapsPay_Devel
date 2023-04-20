CREATE TABLE [CapsPay].[Schedule_Job_Log]
(
[Schedule_Job_Log_Id] [INT] NOT NULL IDENTITY(1,1) PRIMARY KEY ,
[Job_Type] [varchar] (30)  ,
[Params] [varchar] (20) ,
[Msg] [varchar] (max),
[Creation_Time] [datetime] NOT NULL DEFAULT GETDATE() 
)
GO
ALTER TABLE [CapsPay].[Schedule_Job_Log] ADD CONSTRAINT [PK_Schedule_Job_Log_Schedule_Job_Log_Id] PRIMARY KEY CLUSTERED ([Schedule_Job_Log_Id]) WITH (FILLFACTOR=90) ON [PRIMARY]
GO

