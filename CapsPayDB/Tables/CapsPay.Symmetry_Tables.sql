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

 