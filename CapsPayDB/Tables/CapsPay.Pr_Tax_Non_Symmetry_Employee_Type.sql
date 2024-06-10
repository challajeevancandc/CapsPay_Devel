CREATE TABLE [CapsPay].[Pr_Tax_Non_Symmetry_Employee_Type]
(
[Tax_Non_Symmetry_Employee_Type_Id] [smallint] NOT NULL IDENTITY(2, 1) NOT FOR REPLICATION,
[Tax_Non_Symmetry_Id] [smallint] NULL,
[Employee_Type_Id] [smallint] NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Pr_Tax_Non_Symmetry_Employee_Type_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Pr_Tax_Non_Symmetry_Employee_Type_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Pr_Tax_Non_Symmetry_Employee_Type] PRIMARY KEY CLUSTERED
(
	[Tax_Non_Symmetry_Employee_Type_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Pr_Tax_Non_Symmetry_Employee_Type])
--)
--GO
ALTER TABLE [CapsPay].[Pr_Tax_Non_Symmetry_Employee_Type] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Tax_Non_Symmetry_Employee_Type_Employee_Type_Id_Aa_Employee_Type] FOREIGN KEY ([Employee_Type_Id]) REFERENCES [CapsPay].[Aa_Employee_Type] ([Employee_Type_Id])
GO
ALTER TABLE [CapsPay].[Pr_Tax_Non_Symmetry_Employee_Type] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Tax_Non_Symmetry_Employee_Type_Tax_Non_Symmetry_Id_Pr_Tax_Non_Symmetry] FOREIGN KEY ([Tax_Non_Symmetry_Id]) REFERENCES [CapsPay].[Pr_Tax_Non_Symmetry] ([Tax_Non_Symmetry_Id])
GO
