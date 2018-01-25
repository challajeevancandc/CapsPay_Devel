CREATE TABLE [CapsPay].[Su_Holiday_Date]
(
[Holiday_Date_Id] [smallint] NOT NULL IDENTITY(107, 1) NOT FOR REPLICATION,
[Holiday_Def_Id] [smallint] NULL,
[Holiday_Date] [date] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Su_Holiday_Date] ADD CONSTRAINT [PK_Su_Holiday_Date] PRIMARY KEY CLUSTERED  ([Holiday_Date_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Su_Holiday_Date] WITH NOCHECK ADD CONSTRAINT [FK_Su_Holiday_Date_Holiday_Def_Id_Su_Holiday_Def] FOREIGN KEY ([Holiday_Def_Id]) REFERENCES [CapsPay].[Su_Holiday_Def] ([Holiday_Def_Id])
GO
