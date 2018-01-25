CREATE TABLE [CapsPay].[Sick_Time_City_Zip_Code_Mapping]
(
[Sick_Time_City_Zip_Code_Mapping_Id] [int] NOT NULL IDENTITY(607, 1) NOT FOR REPLICATION,
[State] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[City] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[County] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[zip_from] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[zip_to] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[effective_date] [date] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Sick_Time_City_Zip_Code_Mapping] ADD CONSTRAINT [PK_Sick_Time_City_Zip_Code_Mapping] PRIMARY KEY CLUSTERED  ([Sick_Time_City_Zip_Code_Mapping_Id]) ON [PRIMARY]
GO
