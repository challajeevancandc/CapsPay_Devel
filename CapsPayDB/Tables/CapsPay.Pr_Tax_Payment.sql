CREATE TABLE [CapsPay].[Pr_Tax_Payment]
(
[Tax_Payment_Id] [int] NOT NULL IDENTITY(13058, 1) NOT FOR REPLICATION,
[Tax_Type_Id] [int] NULL,
[Bank_Id] [tinyint] NULL,
[Eor_Id] [tinyint] NULL,
[Amount] [decimal] (18, 2) NULL,
[Tax_Year_Month] [int] NULL,
[Pmt_Year_Month] [int] NULL,
[Check_Type] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Check_Number] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Check_Date] [date] NULL,
[Liability_Date] [date] NULL,
[Payment_Comment] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Sent_To_Gl] [tinyint] NULL CONSTRAINT [DF_Pr_Tax_Payment_Is_Sent_To_Gl] DEFAULT ((0)),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Pr_Tax_Payment_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Pr_Tax_Payment_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Is_Send_To_Gl] [bit] NULL CONSTRAINT [DF__Pr_Tax_Pa__Is_Se__69767044] DEFAULT ((0)),
[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Pr_Tax_Non_Symmetry_Location] PRIMARY KEY CLUSTERED
(
	[Tax_Non_Symmetry_Location_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
WITH
(
SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Pr_Tax_Non_Symmetry_Location])
)
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Tax_Payment_Tax_Type_Id_Eor_Id_Pmt_Year_Month_Is_Deleted] on [CapsPay].[Pr_Tax_Payment] ([Tax_Type_Id], [Eor_Id], [Pmt_Year_Month], [Is_Deleted])  include ([Amount], [Tax_year_month], [Check_number], [Check_date], [Liability_Date], [Payment_Comment]) WITH (sort_in_tempdb = on, online = off, drop_existing = off) on [PRIMARY]
GO
ALTER TABLE [CapsPay].[Pr_Tax_Payment] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Tax_Payment_Bank_Id_Aa_Bank] FOREIGN KEY ([Bank_Id]) REFERENCES [CapsPay].[Aa_Bank] ([Bank_Id])
GO
ALTER TABLE [CapsPay].[Pr_Tax_Payment] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Tax_Payment_Eor_Id_Aa_Eor] FOREIGN KEY ([Eor_Id]) REFERENCES [CapsPay].[Aa_Eor] ([Eor_Id])
GO
ALTER TABLE [CapsPay].[Pr_Tax_Payment] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Tax_Payment_Tax_Type_Id_Pr_Tax_Type] FOREIGN KEY ([Tax_Type_Id]) REFERENCES [CapsPay].[Pr_Tax_Type] ([Tax_Type_Id])
GO
