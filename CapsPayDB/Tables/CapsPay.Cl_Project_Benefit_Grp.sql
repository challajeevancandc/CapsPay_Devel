CREATE TABLE [CapsPay].[Cl_Project_Benefit_Grp]
(
[Project_Benefit_Grp_Id] [int] NOT NULL IDENTITY(63855, 1) NOT FOR REPLICATION,
[Project_Id] [int] NULL,
[Benefit_Group_Id] [tinyint] NULL,
[Benefit_Grp_Id] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Picture_Length] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Other_Rate] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Cl_Project_Benefit_Grp_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Cl_Project_Benefit_Grp_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Benefit_Sub_Project_Id] [tinyint] NULL,
[Benefit_Project_Id] [tinyint] NULL,
[Sag_Xml_Contract_Type_Id] [int] NULL,
[Signatory_Name] [VARCHAR](90) NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Cl_Project_Benefit_Grp] PRIMARY KEY CLUSTERED
(
	[Project_Benefit_Grp_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cl_Project_Benefit_Grp])
--)
--GO
CREATE NONCLUSTERED INDEX [IX_Cl_Project_Benefit_Grp_Project_Id_Is_Deleted] ON [CapsPay].[Cl_Project_Benefit_Grp] ([Project_Id], [Is_Deleted]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cl_Project_Benefit_Grp] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Project_Benefit_Grp_Benefit_Group_Id_Cc_Benefit_Group] FOREIGN KEY ([Benefit_Group_Id]) REFERENCES [CapsPay].[Cc_Benefit_Group] ([Benefit_Group_Id])
GO
ALTER TABLE [CapsPay].[Cl_Project_Benefit_Grp] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Project_Benefit_Grp_Benefit_Project_Id_Cl_Benefit_Project_Mapping] FOREIGN KEY ([Benefit_Project_Id]) REFERENCES [CapsPay].[Cl_Benefit_Project_Mapping] ([Benefit_Project_Id])
GO
ALTER TABLE [CapsPay].[Cl_Project_Benefit_Grp] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Project_Benefit_Grp_Benefit_Sub_Project_Id_Cl_Benefit_Sub_Project_Mapping] FOREIGN KEY ([Benefit_Sub_Project_Id]) REFERENCES [CapsPay].[Cl_Benefit_Sub_Project_Mapping] ([Benefit_Sub_Project_Id])
GO
ALTER TABLE [CapsPay].[Cl_Project_Benefit_Grp] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Project_Benefit_Grp_Project_Id_Cl_Project] FOREIGN KEY ([Project_Id]) REFERENCES [CapsPay].[Cl_Project] ([Project_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Cl_Project_Benefit_Grp]
ON [CapsPay].[Cl_Project_Benefit_Grp]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Cl_Project_Benefit_Grp
    (
        Project_Benefit_Grp_Id,
        Project_Id,
        Benefit_Group_Id,
        Benefit_Grp_Id,
        Picture_Length,
        Other_Rate,
        Is_Deleted,
        Update_Count,
        Created_On,
        Updated_On,
        Updated_By,
        Benefit_Sub_Project_Id,
        Benefit_Project_Id,
        Sag_Xml_Contract_Type_Id,
        Signatory_Name
    )
    SELECT dd.Project_Benefit_Grp_Id,
           dd.Project_Id,
           dd.Benefit_Group_Id,
           dd.Benefit_Grp_Id,
           dd.Picture_Length,
           dd.Other_Rate,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Created_On,
           dd.Updated_On,
           dd.Updated_By,
           dd.Benefit_Sub_Project_Id,
           dd.Benefit_Project_Id,
           dd.Sag_Xml_Contract_Type_Id,
           dd.Signatory_Name
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Project_Benefit_Grp_Id = dd.Project_Benefit_Grp_Id
    WHERE (
              ISNULL(id.Project_Id, 0) != ISNULL(dd.Project_Id, 0)
              OR ISNULL(id.Benefit_Group_Id, 0) != ISNULL(dd.Benefit_Group_Id, 0)
              OR ISNULL(id.Benefit_Grp_Id, '') != ISNULL(dd.Benefit_Grp_Id, '')
              OR ISNULL(id.Picture_Length, '') != ISNULL(dd.Picture_Length, '')
              OR ISNULL(id.Other_Rate, '') != ISNULL(dd.Other_Rate, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Benefit_Sub_Project_Id, 0) != ISNULL(dd.Benefit_Sub_Project_Id, 0)
              OR ISNULL(id.Benefit_Project_Id, 0) != ISNULL(dd.Benefit_Project_Id, 0)
              OR ISNULL(id.Sag_Xml_Contract_Type_Id, 0) != ISNULL(dd.Sag_Xml_Contract_Type_Id, 0)
              OR ISNULL(id.Signatory_Name, '') != ISNULL(dd.Signatory_Name, '')
          );
END;

GO