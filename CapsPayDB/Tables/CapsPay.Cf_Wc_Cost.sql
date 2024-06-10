CREATE TABLE [CapsPay].[Cf_Wc_Cost](
	[Wc_Cost_Id] [int] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
	[Wc_Type_Id] [int] NULL,
	[State] [varchar](15) NULL,
	[Country] [varchar](25) NULL,
	[Year] [int] NULL,
	[Month_1] [decimal](16, 6) NULL,
	[Month_2] [decimal](16, 6) NULL,
	[Month_3] [decimal](16, 6) NULL,
	[Month_4] [decimal](16, 6) NULL,
	[Month_5] [decimal](16, 6) NULL,
	[Month_6] [decimal](16, 6) NULL,
	[Month_7] [decimal](16, 6) NULL,
	[Month_8] [decimal](16, 6) NULL,
	[Month_9] [decimal](16, 6) NULL,
	[Month_10] [decimal](16, 6) NULL,
	[Month_11] [decimal](16, 6) NULL,
	[Month_12] [decimal](16, 6) NULL,
	[Is_Deleted] [bit] NULL,
	[Update_Count] [int] NULL,
	[Created_On] [datetime] NULL,
	[Updated_On] [datetime] NULL,
	[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Cf_Wc_Cost] PRIMARY KEY CLUSTERED 
(
	[Wc_Cost_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cf_Wc_Cost] )
--)
--GO
CREATE NONCLUSTERED INDEX cf_wc_cost_idx ON [CapsPay].[Cf_Wc_Cost] ([State], [Country], [Year], [Is_Deleted]);






