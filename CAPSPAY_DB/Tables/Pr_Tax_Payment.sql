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
[Is_Sent_To_Gl] [bit] NULL CONSTRAINT [DF_Pr_Tax_Payment_Is_Sent_To_Gl] DEFAULT ((0)),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Pr_Tax_Payment_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Pr_Tax_Payment_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
)
GO
ALTER TABLE [CapsPay].[Pr_Tax_Payment] ADD CONSTRAINT [PK_Pr_Tax_Payment] PRIMARY KEY CLUSTERED  ([Tax_Payment_Id])
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Tax_Payment_Eor_Id_Is_Deleted_Tax_Year_Month] ON [CapsPay].[Pr_Tax_Payment] ([Eor_Id], [Is_Deleted], [Tax_Year_Month]) INCLUDE ([Amount], [Tax_Type_Id])
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Tax_Payment_Eor_Id_Tax_Year_Month_Is_Deleted] ON [CapsPay].[Pr_Tax_Payment] ([Eor_Id], [Tax_Year_Month], [Is_Deleted]) INCLUDE ([Amount], [Tax_Type_Id])
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Tax_Payment_Tax_Type_Id_Eor_Id_Is_Deleted_Tax_Year_Month] ON [CapsPay].[Pr_Tax_Payment] ([Tax_Type_Id], [Eor_Id], [Is_Deleted], [Tax_Year_Month]) INCLUDE ([Amount])
GO
