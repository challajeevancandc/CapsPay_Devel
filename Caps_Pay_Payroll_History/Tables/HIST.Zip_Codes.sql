SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [HIST].[Zip_Codes]
(
[Zip_Code_Id] [smallint] NULL,
[Zip_Code] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Location_Id] [smallint] NULL,
[Is_Deleted] [bit] NULL,
[Created_On] [datetime] NULL,
[Created_By] [int] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO