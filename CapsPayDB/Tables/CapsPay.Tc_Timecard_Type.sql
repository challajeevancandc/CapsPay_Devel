CREATE TABLE [CapsPay].[Tc_Timecard_Type]
(
[Timecard_Type_Id] [tinyint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Timecard_Type] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL,
[Created_By] [int] NULL,
[Updated_By] [int] NULL,
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Tc_Timecard_Type] PRIMARY KEY CLUSTERED
(
	[Timecard_Type_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Tc_Timecard_Type])
--)
--GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Type_Is_Deleted] ON [CapsPay].[Tc_Timecard_Type] ([Is_Deleted]) INCLUDE ([Timecard_Type]) ON [PRIMARY]
GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Tc_Timecard_Type]
ON [CapsPay].[Tc_Timecard_Type]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Tc_Timecard_Type (Timecard_Type_Id,
                                                                Timecard_Type,
                                                                Is_Deleted,
                                                                Created_By,
                                                                Updated_By,
                                                                Created_On,
                                                                Updated_On)
    SELECT      dd.Timecard_Type_Id,
                dd.Timecard_Type,
                dd.Is_Deleted,
                dd.Created_By,
                dd.Updated_By,
                dd.Created_On,
                dd.Updated_On
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Timecard_Type_Id = dd.Timecard_Type_Id
     WHERE      (   ISNULL(id.Timecard_Type, '') != ISNULL(dd.Timecard_Type, '')
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
               OR   ISNULL(id.Created_By, 0) != ISNULL(dd.Created_By, 0)
               OR   ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
               OR   ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
               OR   ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, ''));
END;

GO