CREATE TABLE [CapsPay].[Hg_Spread_Of_Hours_Rule]
(
[Spread_Of_Hours_Rule_Id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Soh_Rule_Name] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Active] [bit] NULL CONSTRAINT [DF_Hg_Spread_Of_Hours_Rule_Is_Active] DEFAULT ((0)),
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Created_On] [datetime] NULL,
[Created_By] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Hg_Spread_Of_Hours_Rule] PRIMARY KEY CLUSTERED
(
	[Spread_Of_Hours_Rule_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Hg_Spread_Of_Hours_Rule] )
--)
--GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Hg_Spread_Of_Hours_Rule]
ON [CapsPay].[Hg_Spread_Of_Hours_Rule]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Hg_Spread_Of_Hours_Rule
    (
        Spread_Of_Hours_Rule_Id,
        Soh_Rule_Name,
        Description,
        Is_Active,
        Is_Deleted,
        Update_Count,
        Created_On,
        Created_By,
        Updated_On,
        Updated_By
    )
    SELECT dd.Spread_Of_Hours_Rule_Id,
           dd.Soh_Rule_Name,
           dd.Description,
           dd.Is_Active,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Created_On,
           dd.Created_By,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Spread_Of_Hours_Rule_Id = dd.Spread_Of_Hours_Rule_Id
    WHERE (
              ISNULL(id.Soh_Rule_Name, '') != ISNULL(dd.Soh_Rule_Name, '')
              OR ISNULL(id.Description, '') != ISNULL(dd.Description, '')
              OR ISNULL(id.Is_Active, 0) != ISNULL(dd.Is_Active, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Created_By, 0) != ISNULL(dd.Created_By, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;

GO