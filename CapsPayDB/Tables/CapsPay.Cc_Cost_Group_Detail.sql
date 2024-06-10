CREATE TABLE [CapsPay].[Cc_Cost_Group_Detail]
(
[Cost_Group_Detail_Id] [int] NOT NULL IDENTITY(907909, 1) NOT FOR REPLICATION,
[Cost_Group_Id] [int] NULL,
[Cost_Code_Id] [int] NULL,
[Description] [varchar] (250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Cat_Type_Id] [int] NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Cc_Cost_Group_Detail_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Cc_Cost_Group_Detail_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Cc_Cost_Group_Detail] PRIMARY KEY CLUSTERED 
(
	[Cost_Group_Detail_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cc_Cost_Group_Detail] )
--)
--GO
CREATE NONCLUSTERED INDEX [IX_Cc_Cost_Group_Detail_Cost_Code_Id] ON [CapsPay].[Cc_Cost_Group_Detail] ([Cost_Code_Id]) INCLUDE ([Cat_Type_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cost_Group_Id_Cat_Type_Id_Is_Deleted] ON [CapsPay].[Cc_Cost_Group_Detail] ([Cost_Group_Id], [Cat_Type_Id], [Is_Deleted]) INCLUDE ([Cost_Code_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cc_Cost_Group_Detail_Cost_Group_Id_Cost_Code_Id_Is_Deleted] ON [CapsPay].[Cc_Cost_Group_Detail] ([Cost_Group_Id], [Cost_Code_Id], [Is_Deleted], [Description], [Cat_Type_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cc_Cost_Group_Detail_Cost_Group_Id_Is_Deleted] ON [CapsPay].[Cc_Cost_Group_Detail] ([Cost_Group_Id], [Is_Deleted]) INCLUDE ([Cat_Type_Id], [Cost_Code_Id], [Cost_Group_Detail_Id], [Description], [Update_Count], [Updated_By], [Updated_On]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX IX_Cc_Cost_Group_Detail_Is_Deleted ON CapsPay.Cc_Cost_Group_Detail ( Is_Deleted) INCLUDE ( Cat_Type_Id , Cost_Code_Id , Cost_Group_Id , Description) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cc_Cost_Group_Detail] WITH NOCHECK ADD CONSTRAINT [FK_Cc_Cost_Group_Detail_Cat_Type_Id_Cc_Cat_Type] FOREIGN KEY ([Cat_Type_Id]) REFERENCES [CapsPay].[Cc_Cat_Type] ([Cat_Type_Id])
GO
ALTER TABLE [CapsPay].[Cc_Cost_Group_Detail] WITH NOCHECK ADD CONSTRAINT [FK_Cc_Cost_Group_Detail_Cost_Code_Id_Cc_Cost_Code] FOREIGN KEY ([Cost_Code_Id]) REFERENCES [CapsPay].[Cc_Cost_Code] ([Cost_Code_Id])
GO
ALTER TABLE [CapsPay].[Cc_Cost_Group_Detail] WITH NOCHECK ADD CONSTRAINT [FK_Cc_Cost_Group_Detail_Cost_Group_Id_Cc_Cost_Group] FOREIGN KEY ([Cost_Group_Id]) REFERENCES [CapsPay].[Cc_Cost_Group] ([Cost_Group_Id])
GO
