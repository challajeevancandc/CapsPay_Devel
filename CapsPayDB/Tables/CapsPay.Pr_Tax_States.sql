CREATE TABLE [CapsPay].[Pr_Tax_States]
(
[Pr_Tax_States_Id] [smallint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[State_Num] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[State_Code] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Default_Fed_W4] [bit] NULL CONSTRAINT [DF_Pr_Tax_States_Is_Default_Fed_W4] DEFAULT ((0)),
[State_Name] [varchar] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Pr_Tax_States_Is_Deleted] DEFAULT ((0)),
[Created_On] [datetime] NULL CONSTRAINT [DF_Pr_Tax_States_Created_On] DEFAULT (GETDATE()),
[Updated_On] [datetime] NULL CONSTRAINT [DF_Pr_Tax_States_Updated_On] DEFAULT (GETDATE()),
[Updated_By] [int] NULL,
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL,
[Is_Nondiscretionary] [BIT] NOT NULL CONSTRAINT [DF_Pr_Tax_States_Is_Nondiscretionary] DEFAULT((0)),
[Is_Affects_MP_Rule] [BIT] NOT NULL CONSTRAINT [DF_Pr_Tax_States_Is_Affects_MP_Rule] DEFAULT((0)),
[Is_Affects_OT_Rule] [BIT] NOT NULL CONSTRAINT [DF_Pr_Tax_States_Is_Affects_OT_Rule] DEFAULT((0))
CONSTRAINT [PK_Pr_Tax_States] PRIMARY KEY CLUSTERED
(
	[Pr_Tax_States_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Pr_Tax_States])
--)
--GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Pr_Tax_States]
ON [CapsPay].[Pr_Tax_States]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Pr_Tax_States
    (
        Pr_Tax_States_Id,
        State_Num,
        State_Code,
        Is_Default_Fed_W4,
        State_Name,
        Is_Deleted,
        Created_On,
        Updated_On,
        Updated_By,
        Is_Nondiscretionary,
        Is_Affects_MP_Rule,
        Is_Affects_OT_Rule
    )
    SELECT dd.Pr_Tax_States_Id,
           dd.State_Num,
           dd.State_Code,
           dd.Is_Default_Fed_W4,
           dd.State_Name,
           dd.Is_Deleted,
           dd.Created_On,
           dd.Updated_On,
           dd.Updated_By,
           dd.Is_Nondiscretionary,
           dd.Is_Affects_MP_Rule,
           dd.Is_Affects_OT_Rule
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Pr_Tax_States_Id = dd.Pr_Tax_States_Id
    WHERE (
              ISNULL(id.State_Num, '') != ISNULL(dd.State_Num, '')
              OR ISNULL(id.State_Code, '') != ISNULL(dd.State_Code, '')
              OR ISNULL(id.Is_Default_Fed_W4, 0) != ISNULL(dd.Is_Default_Fed_W4, 0)
              OR ISNULL(id.State_Name, '') != ISNULL(dd.State_Name, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Is_Nondiscretionary, 0) != ISNULL(dd.Is_Nondiscretionary, 0)
              OR ISNULL(id.Is_Affects_MP_Rule, 0) != ISNULL(dd.Is_Affects_MP_Rule, 0)
              OR ISNULL(id.Is_Affects_OT_Rule, 0) != ISNULL(dd.Is_Affects_OT_Rule, 0)
          );
END;

GO