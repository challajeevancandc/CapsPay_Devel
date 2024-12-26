CREATE TABLE [CapsPay].[Cl_Project_Category]
(
[Project_Category_Id] [tinyint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Project_Category] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Project_Category_Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Value_Number] [decimal] (12, 6) NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Cl_Project_Category] PRIMARY KEY CLUSTERED 
(
	[Project_Category_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cl_Project_Category] )
--)
--GO
--ALTER TABLE [CapsPay].[Cl_Project_Category] ADD CONSTRAINT [PK__Cl_Proje__17A1F7A606A21029] PRIMARY KEY CLUSTERED  ([Project_Category_Id]) ON [PRIMARY]
--GO
