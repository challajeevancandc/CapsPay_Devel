CREATE TABLE [CapsPay].[Cf_Wc_Department_Type]
(
	[Wc_Department_Type_Id] [int] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
	[Department_Type] [varchar](40) NULL,
	[Description] [varchar] (100) NULL,
	[Is_Deleted] [bit] NULL,
	[Update_Count] [int] NULL,
	[Created_On] [datetime] NULL,
	[Updated_On] [datetime] NULL,
	[Updated_By] [INT] NULL
--[Valid_From] [DATETIME2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [DATETIME2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Cf_Wc_Department_Type] PRIMARY KEY CLUSTERED 
(
	[Wc_Department_Type_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cf_Wc_Department_Type] )
--)
--GO
CREATE NONCLUSTERED INDEX cf_wc_department_type_idx ON [CapsPay].[Cf_Wc_Department_Type] ([Department_Type], [Is_Deleted]);




