CREATE TABLE [CapsPay].[Pr_Tax_Type_Rate]
(
[Tax_Type_Rates_Id] [smallint] NOT NULL IDENTITY(197, 1) NOT FOR REPLICATION,
[Tax_Type_Id] [int] NULL,
[Effective_Date] [date] NULL,
[Tax_Res_Rate] [decimal] (16, 6) NULL CONSTRAINT [DF_Pr_Tax_Type_Rate_Tax_Res_Rate] DEFAULT ((0.000000)),
[Tax_Nonres_Rate] [decimal] (16, 6) NULL CONSTRAINT [DF_Pr_Tax_Type_Rate_Tax_Nonres_Rate] DEFAULT ((0.000000)),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Pr_Tax_Type_Rate_Is_Deleted] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Pr_Tax_Type_Rate] ADD CONSTRAINT [PK_Pr_Tax_Type_Rate] PRIMARY KEY CLUSTERED  ([Tax_Type_Rates_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Pr_Tax_Type_Rate] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Tax_Type_Rate_Tax_Type_Id_Pr_Tax_Type] FOREIGN KEY ([Tax_Type_Id]) REFERENCES [CapsPay].[Pr_Tax_Type] ([Tax_Type_Id])
GO
