CREATE TABLE [CapsPay].[Pr_W2_Code](
	[W2_Code_Id] [int] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
	[W2_Code] [varchar](2) NULL,
	[Description] [varchar] (100) NULL,
	[Is_Deleted] [bit] NULL,
	[Update_Count] [int] NULL,
	[Created_On] [datetime] NULL,
	[Updated_On] [datetime] NULL,
	[Updated_By] [int] NULL
	--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
	--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Pr_W2_Code] PRIMARY KEY CLUSTERED
(
	[W2_Code_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Pr_W2_Code])
--)
--GO
GO
CREATE NONCLUSTERED INDEX Pr_W2_Code_idx ON [CapsPay].[Pr_W2_Code] ([W2_Code], [Is_Deleted]);
