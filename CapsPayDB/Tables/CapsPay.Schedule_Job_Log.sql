CREATE TABLE [CapsPay].[Schedule_Job_Log]
(
[Schedule_Job_Log_Id] [INT] NOT NULL IDENTITY(1,1) NOT FOR REPLICATION,
[Job_Type] [varchar] (30)  ,
[Params] [varchar] (20) ,
[Msg] [varchar] (max),
[Creation_Time] [datetime] NOT NULL DEFAULT GETDATE() 
)
GO

