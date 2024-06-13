CREATE TABLE [CapsPay].[Cl_Client_Training_Trust_Limit_Met]
(
[Client_Training_Trust_Limit_Met_Id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Client_Id] [int] NULL,
[Training_Trust_Limit_Met] [varchar] (4),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Cl_Client_Training_Trust_Limit_Met_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Cl_Client_Training_Trust_Limit_Met_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Cl_Client_Training_Trust_Limit_Met] PRIMARY KEY CLUSTERED 
(
	[Client_Training_Trust_Limit_Met_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cl_Client_Training_Trust_Limit_Met] )
--)
--GO
--ALTER TABLE [CapsPay].[Cl_Client_Training_Trust_Limit_Met] ADD CONSTRAINT [PK_Cl_Client_Training_Trust_Limit_Met] PRIMARY KEY CLUSTERED  ([Client_Training_Trust_Limit_Met_Id]) ON [PRIMARY]
--GO
ALTER TABLE [CapsPay].[Cl_Client_Training_Trust_Limit_Met] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Client_Training_Trust_Limit_Met_Client_Id_Cl_Client] FOREIGN KEY ([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Training_Trust_Limit_Met_Client_Id_Is_Deleted] ON [CapsPay].[Cl_Client_Training_Trust_Limit_Met] ([Client_Id], [Is_Deleted]) INCLUDE ([Training_Trust_Limit_Met]) ON [PRIMARY]
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Cl_Client_Training_Trust_Limit_Met]
ON [CapsPay].[Cl_Client_Training_Trust_Limit_Met]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Cl_Client_Training_Trust_Limit_Met
    (
        Client_Training_Trust_Limit_Met_Id,
        Client_Id,
        Training_Trust_Limit_Met,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By
    )
    SELECT dd.Client_Training_Trust_Limit_Met_Id,
           dd.Client_Id,
           dd.Training_Trust_Limit_Met,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Client_Training_Trust_Limit_Met_Id = dd.Client_Training_Trust_Limit_Met_Id
    WHERE (
              ISNULL(id.Client_Id, 0) != ISNULL(dd.Client_Id, 0)
              OR ISNULL(id.Training_Trust_Limit_Met, '') != ISNULL(dd.Training_Trust_Limit_Met, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;

GO