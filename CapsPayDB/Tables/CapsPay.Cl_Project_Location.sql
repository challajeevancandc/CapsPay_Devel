CREATE TABLE [CapsPay].[Cl_Project_Location]
(
[Project_Location_Id] [int] NOT NULL IDENTITY(228207, 1) NOT FOR REPLICATION,
[Location_Id] [smallint] NULL,
[Project_Id] [int] NULL,
[Addr_Line_1] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[City] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[State] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Zip] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Country] [varchar] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Geocode] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Municipality_Code] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[School_District_Code] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Transit_District_Code] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Source] [varchar](50) NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Cl_Project_Location] PRIMARY KEY CLUSTERED
(
	[Project_Location_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cl_Project_Location] )
--)
--GO

CREATE NONCLUSTERED INDEX [IX_Cl_Project_Location_Is_Deleted] ON [CapsPay].[Cl_Project_Location] ([Is_Deleted]) INCLUDE ([Geocode], [Location_Id], [Project_Id], [Project_Location_Id], [State], [Update_Count], [Zip]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Project_Location_Location_Id_Is_Deleted] ON [CapsPay].[Cl_Project_Location] ([Location_Id], [Is_Deleted]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Project_Location_Project_Id_Is_Deleted] ON [CapsPay].[Cl_Project_Location] ([Project_Id], [Is_Deleted]) INCLUDE ([Addr_Line_1], [City], [Country], [Geocode], [Location_Id], [Project_Location_Id], [State], [Update_Count], [Zip]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [ix_Cl_Project_Location_Location_Id_Project_Id_Is_Deleted] ON [CapsPay].[Cl_Project_Location] ([Location_Id], [Project_Id], [Is_Deleted]) INCLUDE ([Addr_Line_1], [City], [State], [Zip], [Country]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Project_Location_State] ON [CapsPay].[Cl_Project_Location] ([State]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Project_Location_Is_Deleted_Zip] ON [CapsPay].[Cl_Project_Location] ([Is_Deleted],[Zip]) INCLUDE ([Project_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cl_Project_Location] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Project_Location_Location_Id_Su_Location] FOREIGN KEY ([Location_Id]) REFERENCES [CapsPay].[Su_Location] ([Location_Id])
GO
ALTER TABLE [CapsPay].[Cl_Project_Location] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Project_Location_Project_Id_Cl_Project] FOREIGN KEY ([Project_Id]) REFERENCES [CapsPay].[Cl_Project] ([Project_Id])
GO
