CREATE TABLE [CapsPay].[Sys_Iso_Country]
(
[Iso_Country_Id] [smallint] NOT NULL IDENTITY(241, 1) NOT FOR REPLICATION,
[Display_Order] [smallint] NULL,
[Iso] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Country] [varchar] (128) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
)
GO
ALTER TABLE [CapsPay].[Sys_Iso_Country] ADD CONSTRAINT [PK_Sys_Iso_Country] PRIMARY KEY CLUSTERED  ([Iso_Country_Id])
GO
