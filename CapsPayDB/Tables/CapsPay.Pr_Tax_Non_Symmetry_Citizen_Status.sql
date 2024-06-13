CREATE TABLE [CapsPay].[Pr_Tax_Non_Symmetry_Citizen_Status]
(
[Tax_Non_Symmetry_Citizen_Status_id] [int] NOT NULL IDENTITY(2, 1) NOT FOR REPLICATION,
[Tax_Non_Symmetry_Id] [smallint] NULL,
[Tax_Non_Symmetry_Citizen_Status] [char](2) NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Pr_Tax_Non_Symmetry_Citizen_Status_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Pr_Tax_Non_Symmetry_Citizen_Status_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Pr_Tax_Non_Symmetry_Citizen_Status_id] PRIMARY KEY CLUSTERED
(
    [Tax_Non_Symmetry_Citizen_Status_id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
    --PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Pr_Tax_Non_Symmetry_Citizen_Status])
--)
--GO
ALTER TABLE [CapsPay].[Pr_Tax_Non_Symmetry_Citizen_Status] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Tax_Non_Symmetry_Citizen_Status_Tax_Non_Symmetry_Id_Pr_Tax_Non_Symmetry] FOREIGN KEY ([Tax_Non_Symmetry_Id]) REFERENCES [CapsPay].[Pr_Tax_Non_Symmetry] ([Tax_Non_Symmetry_Id])
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Pr_Tax_Non_Symmetry_Citizen_Status]
ON [CapsPay].[Pr_Tax_Non_Symmetry_Citizen_Status]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Pr_Tax_Non_Symmetry_Citizen_Status
    (
        Tax_Non_Symmetry_Citizen_Status_id,
        Tax_Non_Symmetry_Id,
        Tax_Non_Symmetry_Citizen_Status,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By
    )
    SELECT dd.Tax_Non_Symmetry_Citizen_Status_id,
           dd.Tax_Non_Symmetry_Id,
           dd.Tax_Non_Symmetry_Citizen_Status,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Tax_Non_Symmetry_Citizen_Status_id = dd.Tax_Non_Symmetry_Citizen_Status_id
    WHERE (
              ISNULL(id.Tax_Non_Symmetry_Id, 0) != ISNULL(dd.Tax_Non_Symmetry_Id, 0)
              OR ISNULL(id.Tax_Non_Symmetry_Citizen_Status, '') != ISNULL(dd.Tax_Non_Symmetry_Citizen_Status, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;
GO