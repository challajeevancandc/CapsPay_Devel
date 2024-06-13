CREATE TABLE [CapsPay].[Su_Lookup]
(
[Lookup_Id] [smallint] NOT NULL IDENTITY(294, 1) NOT FOR REPLICATION,
[Lookup_Name] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Value] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Value_Number] [decimal] (12, 6) NULL,
[Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Su_Lookup] PRIMARY KEY CLUSTERED
(
	[Lookup_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Su_Lookup])
--)
--GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Su_Lookup]
ON [CapsPay].[Su_Lookup]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Su_Lookup (Lookup_Id,
                                                         Lookup_Name,
                                                         Value,
                                                         Value_Number,
                                                         Description,
                                                         Is_Deleted,
                                                         Update_Count,
                                                         Updated_On,
                                                         Updated_By)
    SELECT      dd.Lookup_Id,
                dd.Lookup_Name,
                dd.Value,
                dd.Value_Number,
                dd.Description,
                dd.Is_Deleted,
                dd.Update_Count,
                dd.Updated_On,
                dd.Updated_By
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Lookup_Id = dd.Lookup_Id
     WHERE      (   ISNULL(id.Lookup_Name, '') != ISNULL(dd.Lookup_Name, '')
               OR   ISNULL(id.Value, '') != ISNULL(dd.Value, '')
               OR   ISNULL(id.Value_Number, 0) != ISNULL(dd.Value_Number, 0)
               OR   ISNULL(id.Description, '') != ISNULL(dd.Description, '')
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
               OR   ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
               OR   ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
               OR   ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0));
END;


GO
