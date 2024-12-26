CREATE TABLE [CapsPay].[Su_Holiday_Date]
(
[Holiday_Date_Id] [smallint] NOT NULL IDENTITY(107, 1) NOT FOR REPLICATION,
[Holiday_Def_Id] [smallint] NULL,
[Holiday_Date] [date] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Su_Holiday_Date] PRIMARY KEY CLUSTERED
(
	[Holiday_Date_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Su_Holiday_Date])
--)
--GO
ALTER TABLE [CapsPay].[Su_Holiday_Date] WITH NOCHECK ADD CONSTRAINT [FK_Su_Holiday_Date_Holiday_Def_Id_Su_Holiday_Def] FOREIGN KEY ([Holiday_Def_Id]) REFERENCES [CapsPay].[Su_Holiday_Def] ([Holiday_Def_Id])
GO
