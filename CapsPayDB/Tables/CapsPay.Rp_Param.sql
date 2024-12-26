CREATE TABLE [CapsPay].[Rp_Param]
(
[Param_Id] [smallint] NOT NULL IDENTITY(97, 1) NOT FOR REPLICATION,
[Param_Name] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Param_Prompt] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Param_Type] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Param_Java_Type] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Filter] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Source_Sql] [varchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Source_Table] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Source_Display_Value] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Source_Report_Value] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Default_Sql] [varchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Param_Dependent] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Fixed_Dependent] [bit] NULL,
[Is_Ignore_If_Empty] [bit] NULL CONSTRAINT [DF_Rp_Param_Is_Ignore_If_Empty] DEFAULT ((0)),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Rp_Param_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Rp_Param_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [DATETIME2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Rp_Param] PRIMARY KEY CLUSTERED 
([Param_Id] ASC)

WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Rp_Param] )
--)
--GO
--) ON [PRIMARY]
--GO
--ALTER TABLE [CapsPay].[Rp_Param] ADD CONSTRAINT [PK_Rp_Param] PRIMARY KEY CLUSTERED  ([Param_Id]) ON [PRIMARY]
--GO
GO