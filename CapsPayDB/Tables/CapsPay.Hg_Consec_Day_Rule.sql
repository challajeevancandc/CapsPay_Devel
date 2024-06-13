CREATE TABLE [CapsPay].[Hg_Consec_Day_Rule]
(
[Hg_Consec_Day_Rule_Id] [int] NOT NULL IDENTITY(252, 1) NOT FOR REPLICATION,
[Rule_Name] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Any_2_Idle_Days_Break_Wk] [bit] NULL,
[Must_Work_Before] [smallint] NULL CONSTRAINT [DF_Hg_Consec_Day_Rule_Must_Work_Before] DEFAULT ((0)),
[Must_Work_After] [smallint] NULL CONSTRAINT [DF_Hg_Consec_Day_Rule_Must_Work_After] DEFAULT ((0)),
[Is_Idle_Before_After_Ok] [bit] NULL,
[Is_Must_Be_Day_1_5] [bit] NULL CONSTRAINT [DF_Hg_Consec_Day_Rule_Is_Must_Be_Day_1_5] DEFAULT ((0)),
[Rounding_Mins] [int] NULL CONSTRAINT [DF_Hg_Consec_Day_Rule_Rounding_Mins] DEFAULT ((0)),
[Is_Work] [bit] NULL CONSTRAINT [DF_Hg_Consec_Day_Rule_Is_Work] DEFAULT ((0)),
[Is_Active] [bit] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Hg_Consec_Day_Rule] PRIMARY KEY CLUSTERED 
(
	[Hg_Consec_Day_Rule_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Hg_Consec_Day_Rule] )
--)
--GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Hg_Consec_Day_Rule]
ON [CapsPay].[Hg_Consec_Day_Rule]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Hg_Consec_Day_Rule
    (
        Hg_Consec_Day_Rule_Id,
        Rule_Name,
        Description,
        Is_Any_2_Idle_Days_Break_Wk,
        Must_Work_Before,
        Must_Work_After,
        Is_Idle_Before_After_Ok,
        Is_Must_Be_Day_1_5,
        Rounding_Mins,
        Is_Work,
        Is_Active,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By
    )
    SELECT dd.Hg_Consec_Day_Rule_Id,
           dd.Rule_Name,
           dd.Description,
           dd.Is_Any_2_Idle_Days_Break_Wk,
           dd.Must_Work_Before,
           dd.Must_Work_After,
           dd.Is_Idle_Before_After_Ok,
           dd.Is_Must_Be_Day_1_5,
           dd.Rounding_Mins,
           dd.Is_Work,
           dd.Is_Active,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Hg_Consec_Day_Rule_Id = dd.Hg_Consec_Day_Rule_Id
    WHERE (
              ISNULL(id.Rule_Name, '') != ISNULL(dd.Rule_Name, '')
              OR ISNULL(id.Description, '') != ISNULL(dd.Description, '')
              OR ISNULL(id.Is_Any_2_Idle_Days_Break_Wk, 0) != ISNULL(dd.Is_Any_2_Idle_Days_Break_Wk, 0)
              OR ISNULL(id.Must_Work_Before, 0) != ISNULL(dd.Must_Work_Before, 0)
              OR ISNULL(id.Must_Work_After, 0) != ISNULL(dd.Must_Work_After, 0)
              OR ISNULL(id.Is_Idle_Before_After_Ok, 0) != ISNULL(dd.Is_Idle_Before_After_Ok, 0)
              OR ISNULL(id.Is_Must_Be_Day_1_5, 0) != ISNULL(dd.Is_Must_Be_Day_1_5, 0)
              OR ISNULL(id.Rounding_Mins, 0) != ISNULL(dd.Rounding_Mins, 0)
              OR ISNULL(id.Is_Work, 0) != ISNULL(dd.Is_Work, 0)
              OR ISNULL(id.Is_Active, 0) != ISNULL(dd.Is_Active, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;

GO