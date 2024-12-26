CREATE TABLE [CapsPay].[Hg_Ot_Rule_Multiplier]
(
[Ot_Rule_Multiplier_Id] [int] NOT NULL IDENTITY(1735, 1) NOT FOR REPLICATION,
[Rule_Sort_Index] [int] NULL,
[Rule_Multiplier_Name] [varchar] (128) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL,
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Hg_Ot_Rule_Multiplier] PRIMARY KEY CLUSTERED 
(
	[Ot_Rule_Multiplier_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Hg_Ot_Rule_Multiplier] )
--)
--GO
GO