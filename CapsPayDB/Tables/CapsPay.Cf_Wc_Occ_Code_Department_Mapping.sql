CREATE TABLE [CapsPay].[Cf_Wc_Occ_Code_Department_Mapping](
	[Wc_Occ_Code_Department_Mapping_Id] [bigint] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
	[Occ_Code] [varchar](20) NULL,
	[Description] [varchar] (255) NULL,
	[Wc_Department_Type_Id] [bigint] NULL,
	[Is_Deleted] [bit] NULL,
	[Update_Count] [int] NULL,
	[Created_On] [datetime] NULL,
	[Updated_On] [datetime] NULL,
	[Updated_By] [int] NULL
	--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
	--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Cf_Wc_Occ_Code_Department_Mapping] PRIMARY KEY CLUSTERED
(
	[Wc_Occ_Code_Department_Mapping_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cf_Wc_Occ_Code_Department_Mapping])
--)
--GO
CREATE NONCLUSTERED INDEX IX_Cf_Wc_Occ_Code_Department_Mapping ON [CapsPay].[Cf_Wc_Occ_Code_Department_Mapping] ([Occ_Code], [Wc_Department_Type_Id], [Is_Deleted]);



