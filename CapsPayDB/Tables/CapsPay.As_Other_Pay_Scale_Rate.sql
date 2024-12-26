CREATE TABLE [CapsPay].[As_Other_Pay_Scale_Rate]
(
[Other_Pay_Scale_Rate_Id] [smallint] NOT NULL IDENTITY(82, 1) NOT FOR REPLICATION,
[Other_Pay_Definition_Id] [smallint] NULL,
[Contract_Id] [int] NULL,
[Scale_Rate] [decimal] (16, 6) NULL,
[Is_Affects_Ot_Rate] [bit] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[is_affects_night_premium] [bit] NOT NULL CONSTRAINT [DF__As_Other___is_af__40B451D3] DEFAULT ((0))
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_As_Other_Pay_Scale_Rate] PRIMARY KEY CLUSTERED 
(
	[Other_Pay_Scale_Rate_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[As_Other_Pay_Scale_Rate] )
--)
--GO
ALTER TABLE [CapsPay].[As_Other_Pay_Scale_Rate] WITH NOCHECK ADD CONSTRAINT [FK_As_Other_Pay_Scale_Rate_Contract_Id_Hg_Contract] FOREIGN KEY ([Contract_Id]) REFERENCES [CapsPay].[Hg_Contract] ([Contract_Id])
GO
ALTER TABLE [CapsPay].[As_Other_Pay_Scale_Rate] WITH NOCHECK ADD CONSTRAINT [FK_As_Other_Pay_Scale_Rate_Other_Pay_Definition_Id_As_Other_Pay_Definition] FOREIGN KEY ([Other_Pay_Definition_Id]) REFERENCES [CapsPay].[As_Other_Pay_Definition] ([Other_Pay_Definition_Id])
GO
