CREATE TABLE [CapsPay].[Cl_Benefit_Sub_Project_Mapping]
(
[Benefit_Sub_Project_Id] [tinyint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Benefit_Sub_Project] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Benefit_SubProject_Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Value_Number] [decimal] (12, 6) NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Cl_Benefit_Sub_Project_Mapping] PRIMARY KEY CLUSTERED 
(
	[Benefit_Sub_Project_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cl_Benefit_Sub_Project_Mapping] )
--)
--GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER CapsPay.utrig_Cl_Benefit_Sub_Project_Mapping
ON CapsPay.Cl_Benefit_Sub_Project_Mapping
AFTER UPDATE
AS
BEGIN
    INSERT INTO Caps_Pay_Payroll_History.HIST.Cl_Benefit_Sub_Project_Mapping
    (
        Benefit_Sub_Project_Id,
        Benefit_Sub_Project,
        Benefit_SubProject_Description,
        Value_Number,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By,
        Valid_From,
        Valid_To
    )
    SELECT dd.Benefit_Sub_Project_Id,
           dd.Benefit_Sub_Project,
           dd.Benefit_SubProject_Description,
           dd.Value_Number,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By,
           dd.Valid_From,
           dd.Valid_To
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Benefit_Sub_Project_Id = dd.Benefit_Sub_Project_Id
    WHERE (
              ISNULL(id.Benefit_Sub_Project, '') != ISNULL(dd.Benefit_Sub_Project, '')
              OR ISNULL(id.Benefit_SubProject_Description, '') != ISNULL(dd.Benefit_SubProject_Description, '')
              OR ISNULL(id.Value_Number, 0) != ISNULL(dd.Value_Number, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Valid_From, '') != ISNULL(dd.Valid_From, '')
              OR ISNULL(id.Valid_To, '') != ISNULL(dd.Valid_To, '')
          );
END;
GO