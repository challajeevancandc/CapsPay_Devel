CREATE TABLE [CapsPay].[Rp_Report_Param]
(
[Report_Param_Id] [int] NOT NULL IDENTITY(11032, 1) NOT FOR REPLICATION,
[Report_Id] [int] NULL,
[Param_Id] [smallint] NULL,
[Display_Order] [smallint] NULL CONSTRAINT [DF_Rp_Report_Param_Display_Order] DEFAULT ((0)),
[Param_Code] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Param_Prompt] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Source_Sql] [varchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Default_Sql] [varchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Required] [bit] NULL CONSTRAINT [DF_Rp_Report_Param_Is_Required] DEFAULT ((0)),
[Is_Ignore_If_Empty] [bit] NULL CONSTRAINT [DF_Rp_Report_Param_Is_Ignore_If_Empty] DEFAULT ((0)),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Rp_Report_Param_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Rp_Report_Param_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [DATETIME2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Rp_Report_Param] PRIMARY KEY CLUSTERED 
([Report_Param_Id] ASC)

WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Rp_Report_Param] )
--)
--GO
--) ON [PRIMARY]
--GO
--ALTER TABLE [CapsPay].[Rp_Report_Param] ADD CONSTRAINT [PK_Rp_Report_Param] PRIMARY KEY CLUSTERED  ([Report_Param_Id]) ON [PRIMARY]
--GO
CREATE NONCLUSTERED INDEX [IX_Rp_Report_Param_Is_Deleted] ON [CapsPay].[Rp_Report_Param] ([Is_Deleted]) INCLUDE ([Param_Id], [Report_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Rp_Report_Param_Param_Id_Is_Deleted] ON [CapsPay].[Rp_Report_Param] ([Param_Id], [Is_Deleted]) INCLUDE ([Report_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Rp_Report_Param_Report_Id_Is_Deleted] ON [CapsPay].[Rp_Report_Param] ([Report_Id], [Is_Deleted]) INCLUDE ([Default_Sql], [Display_Order], [Is_Ignore_If_Empty], [Param_Id], [Param_Prompt], [Source_Sql]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Rp_Report_Param] WITH NOCHECK ADD CONSTRAINT [FK_Rp_Report_Param_Param_Id_Rp_Param] FOREIGN KEY ([Param_Id]) REFERENCES [CapsPay].[Rp_Param] ([Param_Id])
GO
ALTER TABLE [CapsPay].[Rp_Report_Param] WITH NOCHECK ADD CONSTRAINT [FK_Rp_Report_Param_Report_Id_Rp_Report] FOREIGN KEY ([Report_Id]) REFERENCES [CapsPay].[Rp_Report] ([Report_Id])
GO
