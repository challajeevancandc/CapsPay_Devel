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
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Su_Location] PRIMARY KEY CLUSTERED
(
	[Location_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Su_Location])
--)
--GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Su_Location]
ON [CapsPay].[Su_Location]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Su_Location (Location_Id,
                                                           Loc_Code,
                                                           Loc_Name,
                                                           Loc_State,
                                                           Loc_Local_Tax_Code,
                                                           Addr_Line_1,
                                                           City,
                                                           State,
                                                           Zip,
                                                           Country,
                                                           Geocode,
                                                           Municipality_Code,
                                                           School_District_Code,
                                                           Transit_District_Code,
                                                           Is_Hide_On_External,
                                                           Is_Deleted,
                                                           Update_Count,
                                                           Updated_On,
                                                           Updated_By)
    SELECT      dd.Location_Id,
                dd.Loc_Code,
                dd.Loc_Name,
                dd.Loc_State,
                dd.Loc_Local_Tax_Code,
                dd.Addr_Line_1,
                dd.City,
                dd.State,
                dd.Zip,
                dd.Country,
                dd.Geocode,
                dd.Municipality_Code,
                dd.School_District_Code,
                dd.Transit_District_Code,
                dd.Is_Hide_On_External,
                dd.Is_Deleted,
                dd.Update_Count,
                dd.Updated_On,
                dd.Updated_By
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Location_Id = dd.Location_Id
     WHERE      (   ISNULL(id.Loc_Code, '') != ISNULL(dd.Loc_Code, '')
               OR   ISNULL(id.Loc_Name, '') != ISNULL(dd.Loc_Name, '')
               OR   ISNULL(id.Loc_State, '') != ISNULL(dd.Loc_State, '')
               OR   ISNULL(id.Loc_Local_Tax_Code, '') != ISNULL(dd.Loc_Local_Tax_Code, '')
               OR   ISNULL(id.Addr_Line_1, '') != ISNULL(dd.Addr_Line_1, '')
               OR   ISNULL(id.City, '') != ISNULL(dd.City, '')
               OR   ISNULL(id.State, '') != ISNULL(dd.State, '')
               OR   ISNULL(id.Zip, '') != ISNULL(dd.Zip, '')
               OR   ISNULL(id.Country, '') != ISNULL(dd.Country, '')
               OR   ISNULL(id.Geocode, '') != ISNULL(dd.Geocode, '')
               OR   ISNULL(id.Municipality_Code, '') != ISNULL(dd.Municipality_Code, '')
               OR   ISNULL(id.School_District_Code, '') != ISNULL(dd.School_District_Code, '')
               OR   ISNULL(id.Transit_District_Code, '') != ISNULL(dd.Transit_District_Code, '')
               OR   ISNULL(id.Is_Hide_On_External, 0) != ISNULL(dd.Is_Hide_On_External, 0)
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
               OR   ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
               OR   ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
               OR   ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0));
END;

GO