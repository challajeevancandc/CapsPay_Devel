CREATE TABLE [CapsPay].[Cl_Department]
(
[Department_Id] [tinyint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Department_Name] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Department_Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Value_Number] [decimal] (12, 6) NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Cl_Department] PRIMARY KEY CLUSTERED 
(
	[Department_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cl_Department] )
--)
--GO
--ALTER TABLE [CapsPay].[Cl_Department] ADD CONSTRAINT [PK__Cl_Depar__151675F1A5BC20B0] PRIMARY KEY CLUSTERED  ([Department_Id]) ON [PRIMARY]
--GO
