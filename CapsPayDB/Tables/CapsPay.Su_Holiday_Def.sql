CREATE TABLE [CapsPay].[Su_Holiday_Def]
(
[Holiday_Def_Id] [smallint] NOT NULL IDENTITY(20, 1) NOT FOR REPLICATION,
[Holiday_Code] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Holiday_Name] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Holiday_Order] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Holiday_Group] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Su_Holiday_Def] PRIMARY KEY CLUSTERED
(
	[Holiday_Def_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Su_Holiday_Def])
--)
--GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Su_Holiday_Def]
ON [CapsPay].[Su_Holiday_Def]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Su_Holiday_Def (Holiday_Def_Id,
                                                              Holiday_Code,
                                                              Holiday_Name,
                                                              Holiday_Order,
                                                              Holiday_Group,
                                                              Is_Deleted,
                                                              Update_Count,
                                                              Updated_On,
                                                              Updated_By)
    SELECT      dd.Holiday_Def_Id,
                dd.Holiday_Code,
                dd.Holiday_Name,
                dd.Holiday_Order,
                dd.Holiday_Group,
                dd.Is_Deleted,
                dd.Update_Count,
                dd.Updated_On,
                dd.Updated_By
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Holiday_Def_Id = dd.Holiday_Def_Id
     WHERE      (   ISNULL(id.Holiday_Code, '') != ISNULL(dd.Holiday_Code, '')
               OR   ISNULL(id.Holiday_Name, '') != ISNULL(dd.Holiday_Name, '')
               OR   ISNULL(id.Holiday_Order, '') != ISNULL(dd.Holiday_Order, '')
               OR   ISNULL(id.Holiday_Group, '') != ISNULL(dd.Holiday_Group, '')
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
               OR   ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
               OR   ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
               OR   ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0));
END;

GO