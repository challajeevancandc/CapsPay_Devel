CREATE TABLE [CapsPay].[Symmetry_Tables]
([Symmetry_Tables_Id] INT IDENTITY(1,1) NOT FOR REPLICATION,
[Table_Name] VARCHAR(100) NOT NULL,
[Release_Num] VARCHAR(100) NOT NULL,
[Input_Json] varchar(MAX),
[Is_Proessed] BIT CONSTRAINT [DF_Symmetry_Tables_Is_Proessed] DEFAULT((0)),
[Created_On] DATETIME  CONSTRAINT [DF_Symmetry_Tables_Created_On] DEFAULT GETDATE(),
[Created_By] INT,
[Valid_From] [datetime2] NOT NULL,
[Valid_To] [datetime2] NOT NULL
) ON [PRIMARY]
ALTER TABLE [CapsPay].[Symmetry_Tables] ADD CONSTRAINT [PK_Symmetry_Tables] PRIMARY KEY CLUSTERED ([Symmetry_Tables_Id]) ON [PRIMARY]
GO

 SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Symmetry_Tables]
ON [CapsPay].[Symmetry_Tables]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Symmetry_Tables (Symmetry_Tables_Id,
                                                               Table_Name,
                                                               Release_Num,
                                                               Input_Json,
                                                               Is_Proessed,
                                                               Created_On,
                                                               Created_By)
    SELECT      dd.Symmetry_Tables_Id,
                dd.Table_Name,
                dd.Release_Num,
                dd.Input_Json,
                dd.Is_Proessed,
                dd.Created_On,
                dd.Created_By
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Symmetry_Tables_Id = dd.Symmetry_Tables_Id
     WHERE      (   ISNULL(id.Table_Name, '') != ISNULL(dd.Table_Name, '')
               OR   ISNULL(id.Release_Num, '') != ISNULL(dd.Release_Num, '')
               OR   ISNULL(id.Input_Json, '') != ISNULL(dd.Input_Json, '')
               OR   ISNULL(id.Is_Proessed, 0) != ISNULL(dd.Is_Proessed, 0)
               OR   ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
               OR   ISNULL(id.Created_By, 0) != ISNULL(dd.Created_By, 0));
END;

GO