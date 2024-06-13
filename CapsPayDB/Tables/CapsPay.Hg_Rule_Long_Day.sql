CREATE TABLE [CapsPay].[Hg_Rule_Long_Day]
(
[Rule_Long_Day_Id] [int] NOT NULL IDENTITY(20, 1) NOT FOR REPLICATION,
[Long_Day_Name] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Number_Of_Hours] [decimal] (9, 2) NULL,
[Penalty_Start_Hours] [decimal] (9, 2) NULL,
[Is_Elapsed_Hours] [bit] NULL,
[Is_Include_Travel] [bit] NULL,
[Is_Replace_Hours_After_Penalty] [bit] NULL,
[Is_Active] [bit] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Hg_Rule_Long_Day] PRIMARY KEY CLUSTERED
(
	[Rule_Long_Day_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Hg_Rule_Long_Day] )
--)
--GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Hg_Rule_Long_Day]
ON [CapsPay].[Hg_Rule_Long_Day]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Hg_Rule_Long_Day
    (
        Rule_Long_Day_Id,
        Long_Day_Name,
        Description,
        Number_Of_Hours,
        Penalty_Start_Hours,
        Is_Elapsed_Hours,
        Is_Include_Travel,
        Is_Replace_Hours_After_Penalty,
        Is_Active,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By
    )
    SELECT dd.Rule_Long_Day_Id,
           dd.Long_Day_Name,
           dd.Description,
           dd.Number_Of_Hours,
           dd.Penalty_Start_Hours,
           dd.Is_Elapsed_Hours,
           dd.Is_Include_Travel,
           dd.Is_Replace_Hours_After_Penalty,
           dd.Is_Active,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Rule_Long_Day_Id = dd.Rule_Long_Day_Id
    WHERE (
              ISNULL(id.Long_Day_Name, '') != ISNULL(dd.Long_Day_Name, '')
              OR ISNULL(id.Description, '') != ISNULL(dd.Description, '')
              OR ISNULL(id.Number_Of_Hours, 0) != ISNULL(dd.Number_Of_Hours, 0)
              OR ISNULL(id.Penalty_Start_Hours, 0) != ISNULL(dd.Penalty_Start_Hours, 0)
              OR ISNULL(id.Is_Elapsed_Hours, 0) != ISNULL(dd.Is_Elapsed_Hours, 0)
              OR ISNULL(id.Is_Include_Travel, 0) != ISNULL(dd.Is_Include_Travel, 0)
              OR ISNULL(id.Is_Replace_Hours_After_Penalty, 0) != ISNULL(dd.Is_Replace_Hours_After_Penalty, 0)
              OR ISNULL(id.Is_Active, 0) != ISNULL(dd.Is_Active, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;
GO