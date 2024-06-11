CREATE TABLE [CapsPay].[Pr_Tax_Limits]
(
[Tax_Limit_Id] [smallint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Tax_Type_Id] [int] NULL,
[Tax_Limit_Amount] [decimal] (18, 2) NULL,
[Tax_Limit_Frequency] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Location_Id] [smallint] NULL,
[City_Tax_Type_Id] [int] NULL,
[City_Tax_Rates] [decimal] (16, 6) NULL,
[Is_Deleted] [bit] NULL,
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Pr_Tax_Limits] PRIMARY KEY CLUSTERED
(
	[Tax_Limit_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Pr_Tax_Limits])
--)
--GO
ALTER TABLE [CapsPay].[Pr_Tax_Limits] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Tax_Limits_City_Tax_Type_Id_Pr_Tax_Type] FOREIGN KEY ([City_Tax_Type_Id]) REFERENCES [CapsPay].[Pr_Tax_Type] ([Tax_Type_Id])
GO
ALTER TABLE [CapsPay].[Pr_Tax_Limits] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Tax_Limits_Location_Id_Su_Location] FOREIGN KEY ([Location_Id]) REFERENCES [CapsPay].[Su_Location] ([Location_Id])
GO
ALTER TABLE [CapsPay].[Pr_Tax_Limits] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Tax_Limits_Tax_Type_Id_Pr_Tax_Type] FOREIGN KEY ([Tax_Type_Id]) REFERENCES [CapsPay].[Pr_Tax_Type] ([Tax_Type_Id])
GO
