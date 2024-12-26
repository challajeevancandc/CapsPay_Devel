CREATE TABLE [CapsPay].[Sys_Iso_Country]
(
[Iso_Country_Id] [smallint] NOT NULL IDENTITY(241, 1) NOT FOR REPLICATION,
[Display_Order] [smallint] NULL,
[Iso] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Country] [varchar] (128) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Country_Code] [VARCHAR](3) NULL,
[Currency_Code] [VARCHAR](3) NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Sys_Iso_Country] PRIMARY KEY CLUSTERED
(
	[Iso_Country_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Sys_Iso_Country])
--)
--GO

GO
