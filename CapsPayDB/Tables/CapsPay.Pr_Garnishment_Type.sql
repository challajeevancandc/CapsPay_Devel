CREATE TABLE [CapsPay].[Pr_Garnishment_Type]
(
[Garnishment_Type_Id] [tinyint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Garnishment_Type] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Garnishment_Type_Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Value_Number] [decimal] (12, 6) NULL,
[Gl_Acct] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL,
CONSTRAINT [PK_Pr_Garnishment_Type] PRIMARY KEY CLUSTERED 
(
	[Garnishment_Type_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Pr_Garnishment_Type] )
--)
--GO

--ALTER TABLE [CapsPay].[Pr_Garnishment_Type] ADD CONSTRAINT [PK__Pr_Garni__69C1F90DE9BB5263] PRIMARY KEY CLUSTERED  ([Garnishment_Type_Id]) ON [PRIMARY]
--GO

GO