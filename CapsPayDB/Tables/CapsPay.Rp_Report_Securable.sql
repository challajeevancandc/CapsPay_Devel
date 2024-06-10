CREATE TABLE [CapsPay].[Rp_Report_Securable]
(
[Report_Securable_Id] [tinyint] NOT NULL IDENTITY(7, 1) NOT FOR REPLICATION,
[Report_Id] [int] NULL,
[Security_Securable_Id] [int] NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Rp_Report_Securable_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Rp_Report_Securable_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Rp_Report_Securable] PRIMARY KEY CLUSTERED
(
	[Report_Securable_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Rp_Report_Securable])
--)
--GO
ALTER TABLE [CapsPay].[Rp_Report_Securable] WITH NOCHECK ADD CONSTRAINT [FK_Rp_Report_Securable_Report_Id_Rp_Report] FOREIGN KEY ([Report_Id]) REFERENCES [CapsPay].[Rp_Report] ([Report_Id])
GO
ALTER TABLE [CapsPay].[Rp_Report_Securable] WITH NOCHECK ADD CONSTRAINT [FK_Rp_Report_Securable_Security_Securable_Id_Sys_Security_Securable] FOREIGN KEY ([Security_Securable_Id]) REFERENCES [CapsPay].[Sys_Security_Securable] ([Security_Securable_Id])
GO
