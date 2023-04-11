CREATE TABLE CapsPay.File_Formats
(File_Formats_Id TINYINT NOT NULL IDENTITY(1,1) NOT FOR REPLICATION,
Category VARCHAR(50) NOT NULL CONSTRAINT [DF_File_Formats_Category] DEFAULT (('')),
File_Format_Type VARCHAR(10) NOT NULL CONSTRAINT [DF_File_Formats_File_Format_Type] DEFAULT (('')),
Is_Deleted BIT NOT NULL CONSTRAINT [DF_File_Formats_Is_Deleted] DEFAULT ((0)),
Created_On DATETIME NOT NULL CONSTRAINT [DF_File_Formats_Created_On] DEFAULT ((GETDATE())),
Created_By INT NOT NULL CONSTRAINT [DF_File_Formats_Created_By] DEFAULT ((0)),
App_Format VARCHAR(150) NOT NULL CONSTRAINT [DF_File_Formats_App_Format] DEFAULT ((''))
)
ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[File_Formats] ADD CONSTRAINT [PK_File_Formats_Id] PRIMARY KEY CLUSTERED  ([File_Formats_Id]) ON [PRIMARY]
GO