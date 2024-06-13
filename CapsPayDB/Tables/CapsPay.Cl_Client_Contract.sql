CREATE TABLE [CapsPay].[Cl_Client_Contract]
(
[Client_Contract_Id] [int] NOT NULL IDENTITY(37718, 1) NOT FOR REPLICATION,
[Client_Id] [int] NULL,
[Contract_Id] [int] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Is_Non_AICP] [bit] NOT NULL CONSTRAINT [DF__Cl_Client_Contract_Is_Non_AICP] DEFAULT ((0)),
	--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
	--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL,
 CONSTRAINT [PK_Cl_Client_Contract] PRIMARY KEY CLUSTERED 
(
	[Client_Contract_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cl_Client_Contract] )
--)
--GO
--ALTER TABLE [CapsPay].[Cl_Client_Contract] ADD CONSTRAINT [PK_Cl_Client_Contract] PRIMARY KEY CLUSTERED  ([Client_Contract_Id]) ON [PRIMARY]
--GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Contract_Client_Id_Is_Deleted] ON [CapsPay].[Cl_Client_Contract] ([Client_Id], [Is_Deleted]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Contract_Contract_Id_Is_Deleted] ON [CapsPay].[Cl_Client_Contract] ([Contract_Id], [Is_Deleted]) INCLUDE ([Client_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Contract_Is_Deleted] ON [CapsPay].[Cl_Client_Contract] ([Is_Deleted]) INCLUDE ([Client_Contract_Id], [Client_Id], [Contract_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cl_Client_Contract] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Client_Contract_Client_Id_Cl_Client] FOREIGN KEY ([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
ALTER TABLE [CapsPay].[Cl_Client_Contract] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Client_Contract_Contract_Id_Hg_Contract] FOREIGN KEY ([Contract_Id]) REFERENCES [CapsPay].[Hg_Contract] ([Contract_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Cl_Client_Contract]
ON [CapsPay].[Cl_Client_Contract]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Cl_Client_Contract
    (
        Client_Contract_Id,
        Client_Id,
        Contract_Id,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By,
        Is_Non_AICP
    )
    SELECT dd.Client_Contract_Id,
           dd.Client_Id,
           dd.Contract_Id,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By,
           dd.Is_Non_AICP
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Client_Contract_Id = dd.Client_Contract_Id
    WHERE (
              ISNULL(id.Client_Id, 0) != ISNULL(dd.Client_Id, 0)
              OR ISNULL(id.Contract_Id, 0) != ISNULL(dd.Contract_Id, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Is_Non_AICP, 0) != ISNULL(dd.Is_Non_AICP, 0)
          );
END;

GO
