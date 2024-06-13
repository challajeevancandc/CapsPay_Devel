CREATE TABLE [CapsPay].[Hg_Contract_Hire_Location]
(
[Contract_Hire_Location_Id] [int] NOT NULL IDENTITY(10847, 1) NOT FOR REPLICATION,
[Hire_Location_Id] [smallint] NULL,
[Contract_Id] [int] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Hg_Contract_Hire_Location] PRIMARY KEY CLUSTERED 
(
	[Contract_Hire_Location_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Hg_Contract_Hire_Location] )
--)
--GO
CREATE NONCLUSTERED INDEX [IX_Hg_Contract_Hire_Location_Contract_Id_Is_Deleted] ON [CapsPay].[Hg_Contract_Hire_Location] ([Contract_Id], [Is_Deleted]) INCLUDE ([Hire_Location_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Hg_Contract_Hire_Location] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Contract_Hire_Location_Contract_Id_Hg_Contract] FOREIGN KEY ([Contract_Id]) REFERENCES [CapsPay].[Hg_Contract] ([Contract_Id])
GO
ALTER TABLE [CapsPay].[Hg_Contract_Hire_Location] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Contract_Hire_Location_Hire_Location_Id_Su_Hire_Location] FOREIGN KEY ([Hire_Location_Id]) REFERENCES [CapsPay].[Su_Hire_Location] ([Hire_Location_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Hg_Contract_Hire_Location]
ON [CapsPay].[Hg_Contract_Hire_Location]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Hg_Contract_Hire_Location
    (
        Contract_Hire_Location_Id,
        Hire_Location_Id,
        Contract_Id,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By
    )
    SELECT dd.Contract_Hire_Location_Id,
           dd.Hire_Location_Id,
           dd.Contract_Id,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Contract_Hire_Location_Id = dd.Contract_Hire_Location_Id
    WHERE (
              ISNULL(id.Hire_Location_Id, 0) != ISNULL(dd.Hire_Location_Id, 0)
              OR ISNULL(id.Contract_Id, 0) != ISNULL(dd.Contract_Id, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;

GO