CREATE TABLE [CapsPay].[Office_Bank_Mapping]
(
[Office_Bank_Mapping_Id] [int] NOT NULL IDENTITY(10912, 1) NOT FOR REPLICATION,
[Office_Id] [tinyint],
[Bank_Id] [tinyint],
[Eor_Id] [tinyint],
[Is_Deleted] [int],
[Created_On] [datetime] NOT NULL CONSTRAINT [DF_Office_Bank_Mapping_Created_On] DEFAULT ((getdate())),
[Created_By] [int],
[Updated_On] [datetime] NULL,
[Updated_By] [INT]
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Office_Bank_Mapping] PRIMARY KEY CLUSTERED
(
	[Office_Bank_Mapping_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Office_Bank_Mapping] )
--)
--GO
GO
CREATE NONCLUSTERED INDEX [IX_Office_Bank_Mapping_Office_Id_Bank_Id_Eor_Id_Is_Deleted] ON [CapsPay].[Office_Bank_Mapping] ([Office_Id], [Bank_Id], [Eor_Id]) INCLUDE ( [Created_On], [Updated_On], [Created_By], [Updated_By]) ON [PRIMARY]
GO