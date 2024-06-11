CREATE TABLE [CapsPay].[Rp_Report_Category]
(
[Report_Category_Id] [int] NOT NULL IDENTITY(803, 1) NOT FOR REPLICATION,
[Category_Id] [smallint] NULL,
[Report_Id] [int] NULL,
[Display_Order] [smallint] NULL CONSTRAINT [DF_Rp_Report_Category_Display_Order] DEFAULT ((0)),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Rp_Report_Category_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Rp_Report_Category_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Rp_Report_Category] PRIMARY KEY CLUSTERED
(
	[Report_Category_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Rp_Report_Category])
--)
--GO
ALTER TABLE [CapsPay].[Rp_Report_Category] WITH NOCHECK ADD CONSTRAINT [FK_Rp_Report_Category_Category_Id_Rp_Category] FOREIGN KEY ([Category_Id]) REFERENCES [CapsPay].[Rp_Category] ([Category_Id])
GO
ALTER TABLE [CapsPay].[Rp_Report_Category] WITH NOCHECK ADD CONSTRAINT [FK_Rp_Report_Category_Report_Id_Rp_Report] FOREIGN KEY ([Report_Id]) REFERENCES [CapsPay].[Rp_Report] ([Report_Id])
GO
