CREATE TABLE [CapsPay].[Ax_Disk_Format]
(
[Disk_Format_Id] [smallint] NOT NULL IDENTITY(45, 1) NOT FOR REPLICATION,
[Disk_Format] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Am_Customer_Num] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Ax_Disk_Format] PRIMARY KEY CLUSTERED 
(
	[Disk_Format_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Ax_Disk_Format] )
--)
--GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Ax_Disk_Format]
ON [CapsPay].[Ax_Disk_Format]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Ax_Disk_Format
    (
        Disk_Format_Id,
        Disk_Format,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By,
        Am_Customer_Num
    )
    SELECT dd.Disk_Format_Id,
           dd.Disk_Format,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By,
           dd.Am_Customer_Num
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Disk_Format_Id = dd.Disk_Format_Id
    WHERE (
              ISNULL(id.Disk_Format, '') != ISNULL(dd.Disk_Format, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Am_Customer_Num, '') != ISNULL(dd.Am_Customer_Num, '')
             
          );
END;
GO