CREATE TABLE [CapsPay].[Hg_Ot_Rule_Multiplier]
(
[Ot_Rule_Multiplier_Id] [int] NOT NULL IDENTITY(1735, 1) NOT FOR REPLICATION,
[Rule_Sort_Index] [int] NULL,
[Rule_Multiplier_Name] [varchar] (128) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL,
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Hg_Ot_Rule_Multiplier] PRIMARY KEY CLUSTERED 
(
	[Ot_Rule_Multiplier_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Hg_Ot_Rule_Multiplier] )
--)
--GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Hg_Ot_Rule_Multiplier]
ON [CapsPay].[Hg_Ot_Rule_Multiplier]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Hg_Ot_Rule_Multiplier
    (
        Ot_Rule_Multiplier_Id,
        Rule_Sort_Index,
        Rule_Multiplier_Name,
        Is_Deleted,
        Created_On,
        Updated_On,
        Updated_By
    )
    SELECT dd.Ot_Rule_Multiplier_Id,
           dd.Rule_Sort_Index,
           dd.Rule_Multiplier_Name,
           dd.Is_Deleted,
           dd.Created_On,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Ot_Rule_Multiplier_Id = dd.Ot_Rule_Multiplier_Id
    WHERE (
              ISNULL(id.Rule_Sort_Index, 0) != ISNULL(dd.Rule_Sort_Index, 0)
              OR ISNULL(id.Rule_Multiplier_Name, '') != ISNULL(dd.Rule_Multiplier_Name, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;
GO