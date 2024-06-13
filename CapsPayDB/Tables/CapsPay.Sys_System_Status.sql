CREATE TABLE [CapsPay].[Sys_System_Status]
(
[System_Status_Id] [tinyint] NOT NULL IDENTITY(2, 1) NOT FOR REPLICATION,
[Is_System_Down] [bit] NULL CONSTRAINT [DF_Sys_System_Status_Is_System_Down] DEFAULT ((0)),
[System_Message] [varchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Sys_System_Status_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Sys_System_Status_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL,
[Excitement_Banner_Message] [varchar] (8000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
CONSTRAINT [PK_Sys_System_Status] PRIMARY KEY CLUSTERED
(
	[System_Status_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Sys_System_Status])
--)
--GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Sys_System_Status]
ON [CapsPay].[Sys_System_Status]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Sys_System_Status (System_Status_Id,
                                                                 Is_System_Down,
                                                                 System_Message,
                                                                 Is_Deleted,
                                                                 Update_Count,
                                                                 Updated_On,
                                                                 Updated_By,
                                                                 Excitement_Banner_Message)
    SELECT      dd.System_Status_Id,
                dd.Is_System_Down,
                dd.System_Message,
                dd.Is_Deleted,
                dd.Update_Count,
                dd.Updated_On,
                dd.Updated_By,
                dd.Excitement_Banner_Message
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.System_Status_Id = dd.System_Status_Id
     WHERE      (   ISNULL(id.Is_System_Down, 0) != ISNULL(dd.Is_System_Down, 0)
               OR   ISNULL(id.System_Message, '') != ISNULL(dd.System_Message, '')
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
               OR   ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
               OR   ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
               OR   ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
               OR   ISNULL(id.Excitement_Banner_Message, '') != ISNULL(dd.Excitement_Banner_Message, ''));
END;

GO
