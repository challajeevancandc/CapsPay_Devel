CREATE TABLE [CapsPay].[Pr_Deduction_Limit]
(
[Deduction_Limit_Id] [tinyint] NOT NULL IDENTITY(15, 1) NOT FOR REPLICATION,
[Symmetry_Tax_Id] [int] NULL,
[Year] [int] NULL,
[Ytd_Limit] [decimal] (16, 2) NULL,
[Min_Age_For_Top_Up] [int] NULL,
[Top_Up_Limit] [decimal] (16, 2) NULL,
[Super_Catch_Up_Limit] [decimal] (16, 2) NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Pr_Deduction_Limit_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Pr_Deduction_Limit_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Minimum_Age_For_Super_Catch_Up] [int] NULL CONSTRAINT [DF_Pr_Deduction_Limit_Minimum_Age_For_Super_Catch_Up] DEFAULT ((0)),
[Maximum_Age_For_Super_Catch_Up] [int] NULL CONSTRAINT [DF_Pr_Deduction_Limit_Maximum_Age_For_Super_Catch_Up] DEFAULT ((0)),
[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Pr_Deduction_Limit] PRIMARY KEY CLUSTERED
(
	[Deduction_Limit_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
WITH
(
SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Pr_Deduction_Limit] )
)
GO
