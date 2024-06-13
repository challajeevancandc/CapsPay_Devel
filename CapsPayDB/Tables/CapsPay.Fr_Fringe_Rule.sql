CREATE TABLE [CapsPay].[Fr_Fringe_Rule]
(
[Fr_Fringe_Rule_Id] [int] NOT NULL IDENTITY(752, 1) NOT FOR REPLICATION,
[Fringe_Code] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Fringe_Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Fr_Fringe_Rule] PRIMARY KEY CLUSTERED 
(
	[Fr_Fringe_Rule_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Fr_Fringe_Rule] )
--)
--GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Fr_Fringe_Rule]
ON [CapsPay].[Fr_Fringe_Rule]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Fr_Fringe_Rule
    (
        Fr_Fringe_Rule_Id,
        Fringe_Code,
        Fringe_Description,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By
    )
    SELECT dd.Fr_Fringe_Rule_Id,
           dd.Fringe_Code,
           dd.Fringe_Description,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Fr_Fringe_Rule_Id = dd.Fr_Fringe_Rule_Id
    WHERE (
              ISNULL(id.Fringe_Code, '') != ISNULL(dd.Fringe_Code, '')
              OR ISNULL(id.Fringe_Description, '') != ISNULL(dd.Fringe_Description, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;

GO