CREATE TABLE [CapsPay].[Hg_Contract_Work_Location]
(
[Contract_Work_Location_Id] [int] NOT NULL IDENTITY(54492, 1) NOT FOR REPLICATION,
[Location_Id] [smallint] NULL,
[Contract_Id] [int] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Hg_Contract_Work_Location] ADD CONSTRAINT [PK_Hg_Contract_Work_Location] PRIMARY KEY CLUSTERED  ([Contract_Work_Location_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Contract_Work_Location_Contract_Id_Is_Deleted] ON [CapsPay].[Hg_Contract_Work_Location] ([Contract_Id], [Is_Deleted]) INCLUDE ([Location_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Contract_Work_Location_Is_Deleted] ON [CapsPay].[Hg_Contract_Work_Location] ([Is_Deleted]) INCLUDE ([Contract_Id], [Location_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Contract_Work_Location_Location_Id_Contract_Id_Is_Deleted] ON [CapsPay].[Hg_Contract_Work_Location] ([Location_Id], [Contract_Id], [Is_Deleted]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Contract_Work_Location_Location_Id_Is_Deleted] ON [CapsPay].[Hg_Contract_Work_Location] ([Location_Id], [Is_Deleted]) INCLUDE ([Contract_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Hg_Contract_Work_Location] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Contract_Work_Location_Contract_Id_Hg_Contract] FOREIGN KEY ([Contract_Id]) REFERENCES [CapsPay].[Hg_Contract] ([Contract_Id])
GO
ALTER TABLE [CapsPay].[Hg_Contract_Work_Location] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Contract_Work_Location_Location_Id_Su_Location] FOREIGN KEY ([Location_Id]) REFERENCES [CapsPay].[Su_Location] ([Location_Id])
GO
