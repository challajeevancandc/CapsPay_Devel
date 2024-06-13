CREATE TABLE [CapsPay].[Cl_Project_Special_Rule]
(
[Project_Special_Rule_Id] [smallint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Project_Special_Rule] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Project_Special_Rule_Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Value_Number] [decimal] (12, 6) NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Cl_Project_Special_Rule] PRIMARY KEY CLUSTERED 
(
	[Project_Special_Rule_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cl_Project_Special_Rule] )
--)
--GO
--ALTER TABLE [CapsPay].[Cl_Project_Special_Rule] ADD CONSTRAINT [PK__Cl_Proje__2279AAAE62D2BDC1] PRIMARY KEY CLUSTERED  ([Project_Special_Rule_Id]) ON [PRIMARY]
--GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Cl_Project_Special_Rule]
ON [CapsPay].[Cl_Project_Special_Rule]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Cl_Project_Special_Rule
    (
        Project_Special_Rule_Id,
        Project_Special_Rule,
        Project_Special_Rule_Description,
        Value_Number,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By
    )
    SELECT dd.Project_Special_Rule_Id,
           dd.Project_Special_Rule,
           dd.Project_Special_Rule_Description,
           dd.Value_Number,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Project_Special_Rule_Id = dd.Project_Special_Rule_Id
    WHERE (
              ISNULL(id.Project_Special_Rule, '') != ISNULL(dd.Project_Special_Rule, '')
              OR ISNULL(id.Project_Special_Rule_Description, '') != ISNULL(dd.Project_Special_Rule_Description, '')
              OR ISNULL(id.Value_Number, 0) != ISNULL(dd.Value_Number, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;

GO