CREATE TABLE [CapsPay].[Cl_Project_Contract]
(
[Project_Contract_Id] [int] NOT NULL IDENTITY(1727, 1) NOT FOR REPLICATION,
[Project_Id] [int] NULL,
[Contract_Id] [int] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Is_Non_AICP] [bit] NOT NULL CONSTRAINT [DF__Cl_Project_Contract_Is_Non_AICP] DEFAULT ((0))
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Cl_Project_Contract] PRIMARY KEY CLUSTERED
(
	[Project_Contract_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cl_Project_Contract] )
--)
--GO
CREATE NONCLUSTERED INDEX [ix_cl_project_contract_project_id_is_deleted] ON [CapsPay].[Cl_Project_Contract] ([Project_Id], [Is_Deleted]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Project_Contract_Contract_Id] ON [CapsPay].[Cl_Project_Contract] ([Contract_Id]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cl_Project_Contract] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Project_Contract_Contract_Id_Hg_Contract] FOREIGN KEY ([Contract_Id]) REFERENCES [CapsPay].[Hg_Contract] ([Contract_Id])
GO
ALTER TABLE [CapsPay].[Cl_Project_Contract] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Project_Contract_Project_Id_Cl_Project] FOREIGN KEY ([Project_Id]) REFERENCES [CapsPay].[Cl_Project] ([Project_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Cl_Project_Contract]
ON [CapsPay].[Cl_Project_Contract]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Cl_Project_Contract
    (
        Project_Contract_Id,
        Project_Id,
        Contract_Id,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By,
        Is_Non_AICP
    )
    SELECT dd.Project_Contract_Id,
           dd.Project_Id,
           dd.Contract_Id,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By,
           dd.Is_Non_AICP
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Project_Contract_Id = dd.Project_Contract_Id
    WHERE (
              ISNULL(id.Project_Id, 0) != ISNULL(dd.Project_Id, 0)
              OR ISNULL(id.Contract_Id, 0) != ISNULL(dd.Contract_Id, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Is_Non_AICP, 0) != ISNULL(dd.Is_Non_AICP, 0)
          );
END;

GO