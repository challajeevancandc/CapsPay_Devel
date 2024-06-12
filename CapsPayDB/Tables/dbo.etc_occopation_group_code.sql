CREATE TABLE [dbo].[etc_occopation_group_code]
(
[Id] [int] NOT NULL IDENTITY(225, 1) NOT FOR REPLICATION,
[OccCode] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[SortOrder] [smallint] NULL,
[GroupName] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[GroupSort] [smallint] NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[etc_occopation_group_code] ADD CONSTRAINT [PK__etc_occo__3214EC07E40AE4A1] PRIMARY KEY CLUSTERED  ([Id]) ON [PRIMARY]
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER dbo.utrig_etc_occopation_group_code
ON dbo.etc_occopation_group_code
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.etc_occopation_group_code
    (
        Id,
        OccCode,
        Description,
        SortOrder,
        GroupName,
        GroupSort
    )
    SELECT dd.Id,
           dd.OccCode,
           dd.Description,
           dd.SortOrder,
           dd.GroupName,
           dd.GroupSort
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Id = dd.Id
    WHERE (
              ISNULL(id.OccCode, '') != ISNULL(dd.OccCode, '')
              OR ISNULL(id.Description, '') != ISNULL(dd.Description, '')
              OR ISNULL(id.SortOrder, 0) != ISNULL(dd.SortOrder, 0)
              OR ISNULL(id.GroupName, '') != ISNULL(dd.GroupName, '')
              OR ISNULL(id.GroupSort, 0) != ISNULL(dd.GroupSort, 0)
          );
END;

GO