
CREATE TABLE [CapsPay].[Schedule_Error_Log](
	[Schedule_Error_Log_Id] [bigint] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
	[Key_Value] [VARCHAR](200) NULL,
	[Error_Message] [VARCHAR](MAX) NULL,
	[Is_Deleted] [BIT] NULL,
	[Created_On] [DATETIME] NULL,
	[Schedule_Job_Id] [INT] NULL,
 )ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Schedule_Error_Log] ADD CONSTRAINT [PK_Schedule_Error_Log] PRIMARY KEY CLUSTERED ([Schedule_Error_Log_Id]) ON [PRIMARY]
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Schedule_Error_Log]
ON [CapsPay].[Schedule_Error_Log]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Schedule_Error_Log
    (
        Schedule_Error_Log_Id,
        Key_Value,
        Error_Message,
        Is_Deleted,
        Created_On,
        Schedule_Job_Id
    )
    SELECT dd.Schedule_Error_Log_Id,
           dd.Key_Value,
           dd.Error_Message,
           dd.Is_Deleted,
           dd.Created_On,
           dd.Schedule_Job_Id
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Schedule_Error_Log_Id = dd.Schedule_Error_Log_Id
    WHERE (
              ISNULL(id.Key_Value, '') != ISNULL(dd.Key_Value, '')
              OR ISNULL(id.Error_Message, '') != ISNULL(dd.Error_Message, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Schedule_Job_Id, 0) != ISNULL(dd.Schedule_Job_Id, 0)
          );
END;
GO