SET ANSI_PADDING ON
GO

CREATE TABLE [CapsPay].[Schedule_Checkstub_Log](
	[Audit_Id] [bigint] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
	[Check_Number] [VARCHAR](20) NULL,
	[Error_Message] [VARCHAR](1000) NULL,
	[Is_Deleted] [BIT] NULL,
	[Updated_On] [DATETIME] NULL,
 CONSTRAINT [PK_Schedule_Checkstub_Log] PRIMARY KEY CLUSTERED 
(
	[Audit_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Schedule_Checkstub_Log]
ON [CapsPay].[Schedule_Checkstub_Log]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON 
    INSERT INTO Caps_Pay_Payroll_History.HIST.Schedule_Checkstub_Log
    (
        Audit_Id,
        Check_Number,
        Error_Message,
        Is_Deleted,
        Updated_On
    )
    SELECT dd.Audit_Id,
           dd.Check_Number,
           dd.Error_Message,
           dd.Is_Deleted,
           dd.Updated_On
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Audit_Id = dd.Audit_Id
    WHERE (
              ISNULL(id.Check_Number, '') != ISNULL(dd.Check_Number, '')
              OR ISNULL(id.Error_Message, '') != ISNULL(dd.Error_Message, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
          );
END;
GO
SET ANSI_PADDING OFF
GO
