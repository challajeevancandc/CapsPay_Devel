CREATE TABLE CapsPay.File_Formats
(File_Formats_Id TINYINT NOT NULL IDENTITY(1,1) NOT FOR REPLICATION,
Category VARCHAR(50) NOT NULL CONSTRAINT [DF_File_Formats_Category] DEFAULT (('')),
File_Format_Type VARCHAR(10) NOT NULL CONSTRAINT [DF_File_Formats_File_Format_Type] DEFAULT (('')),
Is_Deleted BIT NOT NULL CONSTRAINT [DF_File_Formats_Is_Deleted] DEFAULT ((0)),
Created_On DATETIME NOT NULL CONSTRAINT [DF_File_Formats_Created_On] DEFAULT ((GETDATE())),
Created_By INT NOT NULL CONSTRAINT [DF_File_Formats_Created_By] DEFAULT ((0)),
App_Format VARCHAR(150) NOT NULL CONSTRAINT [DF_File_Formats_App_Format] DEFAULT ((''))
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_File_Formats] PRIMARY KEY CLUSTERED
(
	[File_Formats_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[File_Formats])
--)
--GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_File_Formats]
ON [CapsPay].[File_Formats]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.File_Formats
    (
        File_Formats_Id,
        Category,
        File_Format_Type,
        Is_Deleted,
        Created_On,
        Created_By,
        App_Format
    )
    SELECT dd.File_Formats_Id,
           dd.Category,
           dd.File_Format_Type,
           dd.Is_Deleted,
           dd.Created_On,
           dd.Created_By,
           dd.App_Format
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.File_Formats_Id = dd.File_Formats_Id
    WHERE (
              ISNULL(id.Category, '') != ISNULL(dd.Category, '')
              OR ISNULL(id.File_Format_Type, '') != ISNULL(dd.File_Format_Type, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Created_By, 0) != ISNULL(dd.Created_By, 0)
              OR ISNULL(id.App_Format, '') != ISNULL(dd.App_Format, '')
          );
END;

GO