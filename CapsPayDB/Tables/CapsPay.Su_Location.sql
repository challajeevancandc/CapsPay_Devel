CREATE TABLE [CapsPay].[Su_Location]
(
[Location_Id] [smallint] NOT NULL IDENTITY(266, 1) NOT FOR REPLICATION,
[Loc_Code] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Loc_Name] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Loc_State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Loc_Local_Tax_Code] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Addr_Line_1] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[City] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[State] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Zip] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Country] [varchar] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Geocode] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Municipality_Code] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[School_District_Code] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Transit_District_Code] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Hide_On_External] [bit] NULL CONSTRAINT [DF_Su_Location_Is_Hide_On_External] DEFAULT ((0)),
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Su_Location] ADD CONSTRAINT [PK_Su_Location] PRIMARY KEY CLUSTERED  ([Location_Id]) ON [PRIMARY]
GO
