CREATE TABLE [CapsPay].[Rp_Report]
(
[Report_Id] [int] NOT NULL IDENTITY(1011, 1) NOT FOR REPLICATION,
[Report_Code] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Report_Name] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Usercol] [bit] NULL CONSTRAINT [DF_Rp_Report_Is_Usercol] DEFAULT ((0)),
[Is_Kodak_Report] [bit] NULL CONSTRAINT [DF_Rp_Report_Is_Kodak_Report] DEFAULT ((0)),
[Export_Dir] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Child_Report_Code] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Exportpdf] [bit] NULL CONSTRAINT [DF_Rp_Report_Is_Exportpdf] DEFAULT ((0)),
[Is_Check] [bit] NULL CONSTRAINT [DF_Rp_Report_Is_Check] DEFAULT ((0)),
[Is_Run_By_Invoice] [bit] NULL CONSTRAINT [DF_Rp_Report_Is_Run_By_Invoice] DEFAULT ((0)),
[Is_Run_By_Cpjn] [bit] NULL CONSTRAINT [DF_Rp_Report_Is_Run_By_Cpjn] DEFAULT ((0)),
[Is_Generic_Disk_Export] [bit] NULL CONSTRAINT [DF_Rp_Report_Is_Generic_Disk_Export] DEFAULT ((0)),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Rp_Report_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Rp_Report_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Is_Crystal] [bit] NULL CONSTRAINT [DF_Rp_Report_Is_Crystal] DEFAULT ((1)),
[File_Name] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Output_File_Name_Style] [smallint] NULL CONSTRAINT [DF_Rp_Report_Output_File_Name_Style] DEFAULT ((0)),
[Is_Database_Connection] [bit] NULL CONSTRAINT [DF_Rp_Report_Is_Database_Connection] DEFAULT ((0)),
[Report_Formats] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Sproc] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Rp_Report] PRIMARY KEY CLUSTERED 
 (
	[Report_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Rp_Report] )
--)
--GO

--ALTER TABLE [CapsPay].[Rp_Report] ADD CONSTRAINT [PK_Rp_Report] PRIMARY KEY CLUSTERED  ([Report_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Rp_Report_Report_Code] ON [CapsPay].[Rp_Report]([Report_Code]) INCLUDE([Report_Id],[Is_Deleted],[Report_Name],[Is_Kodak_Report],[Is_Usercol],[Is_Exportpdf],[Export_Dir],[Is_Crystal],[File_Name],[Is_Database_Connection],[Report_Formats],[Sproc],[Is_Generic_Disk_Export],[Updated_On],[Updated_By]) ON [PRIMARY] 
GO
CREATE NONCLUSTERED INDEX [IX_Rp_Report_Report_Code_Is_Deleted] ON [CapsPay].[Rp_Report](Report_Code,Is_Deleted) INCLUDE([Report_Id],[Report_Name],[Is_Kodak_Report],[Is_Usercol],[Is_Exportpdf],[Export_Dir],[Is_Crystal],[File_Name],[Is_Database_Connection],[Report_Formats],[Sproc],[Is_Generic_Disk_Export],[Updated_On],[Updated_By], [Update_Count]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Rp_Report_Report_Id_Report_Code_Is_Deleted] ON [CapsPay].[Rp_Report](Report_Id,Report_Code,Is_Deleted) INCLUDE([Report_Name],[Is_Kodak_Report],[Is_Usercol],[Is_Exportpdf],[Export_Dir],[Is_Crystal],[File_Name],[Is_Database_Connection],[Report_Formats],[Sproc],[Is_Generic_Disk_Export],[Updated_On],[Updated_By]) ON [PRIMARY]
GO