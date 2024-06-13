CREATE TABLE [CapsPay].[Hg_Ot_Rule]
(
[Ot_Rule_Id] [smallint] NOT NULL IDENTITY(399, 1) NOT FOR REPLICATION,
[Rule_Name] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Standard_Rule] [bit] NULL,
[Is_Active] [bit] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Hg_Ot_Rule] PRIMARY KEY CLUSTERED 
(
	[Ot_Rule_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Hg_Ot_Rule] )
--)
--GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Hg_Ot_Rule]
ON [CapsPay].[Hg_Ot_Rule]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Hg_Ot_Rule
    (
        Ot_Rule_Id,
        Rule_Name,
        Description,
        Is_Standard_Rule,
        Is_Active,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By
    )
    SELECT dd.Ot_Rule_Id,
           dd.Rule_Name,
           dd.Description,
           dd.Is_Standard_Rule,
           dd.Is_Active,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Ot_Rule_Id = dd.Ot_Rule_Id
    WHERE (
              ISNULL(id.Rule_Name, '') != ISNULL(dd.Rule_Name, '')
              OR ISNULL(id.Description, '') != ISNULL(dd.Description, '')
              OR ISNULL(id.Is_Standard_Rule, 0) != ISNULL(dd.Is_Standard_Rule, 0)
              OR ISNULL(id.Is_Active, 0) != ISNULL(dd.Is_Active, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;
GO
EXEC sp_addextendedproperty N'MS_Description', 'if Y, then day 7 rule is for Sunday', 'SCHEMA', N'CapsPay', 'TABLE', N'Hg_Ot_Rule', 'COLUMN', N'Is_Active'
GO
EXEC sp_addextendedproperty N'MS_Description', 'look back at prev week to see if the first day of this week is not the first day worked after a two-day break', 'SCHEMA', N'CapsPay', 'TABLE', N'Hg_Ot_Rule', 'COLUMN', N'Is_Standard_Rule'
GO
