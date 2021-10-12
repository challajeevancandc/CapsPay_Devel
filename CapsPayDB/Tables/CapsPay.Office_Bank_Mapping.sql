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
[Updated_By] [int],
[Update_Count] [int]
) ON [PRIMARY]
GO

ALTER TABLE [CapsPay].[Office_Bank_Mapping] ADD CONSTRAINT [PK_Office_Bank_Mapping] PRIMARY KEY CLUSTERED  ([Office_Bank_Mapping_Id]) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX [IX_Office_Bank_Mapping_Office_Id_Bank_Id_Eor_Id_Is_Deleted] ON [CapsPay].[Office_Bank_Mapping] ([Office_Id], [Bank_Id], [Eor_Id]) INCLUDE ([Update_Count], [Created_On], [Updated_On]) ON [PRIMARY]
GO