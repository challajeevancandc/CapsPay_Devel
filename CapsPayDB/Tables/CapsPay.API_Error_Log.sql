CREATE TABLE [CapsPay].[API_Error_Log](
	[API_Error_Log_Id] [int]  IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
	[API_URL_Id] [int]  CONSTRAINT [API_Error_Log_API_URL_Id] DEFAULT NULL ,
	[User_Id] [int]   CONSTRAINT [API_Error_Log_User_Id] DEFAULT NULL,
	[Created_On] [datetime] CONSTRAINT [API_Error_Log_Created_On] DEFAULT NULL
 )
GO
ALTER TABLE [CapsPay].[API_Error_Log] ADD CONSTRAINT [PK_API_Error_Log] PRIMARY KEY CLUSTERED  ([API_Error_Log_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_API_Error_Log]
ON [CapsPay].[API_Error_Log]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.API_Error_Log
    (
        API_Error_Log_Id,
        API_URL_Id,
        User_Id,
        Created_On
    )
    SELECT dd.API_Error_Log_Id,
           dd.API_URL_Id,
           dd.User_Id,
           dd.Created_On
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.API_Error_Log_Id = dd.API_Error_Log_Id
    WHERE (
              ISNULL(id.API_URL_Id, 0) != ISNULL(dd.API_URL_Id, 0)
              OR ISNULL(id.User_Id, 0) != ISNULL(dd.User_Id, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
          );
END;
GO