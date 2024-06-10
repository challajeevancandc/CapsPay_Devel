CREATE TABLE [CapsPay].[Cf_Wc_Type](
	[Wc_Type_Id] [int] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
	[Wc_Type] [varchar](20) NULL,
	[Description] [varchar] (40) NULL,
	[Is_Monopolistic] [bit] NULL CONSTRAINT [DF__Cf_Wc_Typ__Is_Mo__234ED775] DEFAULT ((0)),
	[Is_Deleted] [bit] NULL,
	[Update_Count] [int] NULL,
	[Created_On] [datetime] NULL,
	[Updated_On] [datetime] NULL,
	[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Cf_Wc_Type] PRIMARY KEY CLUSTERED 
(
	[Wc_Type_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cf_Wc_Type] )
--)
--GO

CREATE NONCLUSTERED INDEX cf_wc_type_idx ON [CapsPay].[Cf_Wc_Type] ([Wc_Type], [Is_Deleted]);
