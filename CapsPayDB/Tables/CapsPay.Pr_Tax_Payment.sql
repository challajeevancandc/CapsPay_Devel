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
[Is_Send_To_Gl] [bit] NULL CONSTRAINT [DF__Pr_Tax_Pa__Is_Se__69767044] DEFAULT ((0))
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Pr_Tax_Payment] PRIMARY KEY CLUSTERED
(
	[Tax_Payment_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Pr_Tax_Payment])
--)
--GO
CREATE NONCLUSTERED INDEX [IX_Pr_Tax_Payment_Tax_Type_Id_Eor_Id_Pmt_Year_Month_Is_Deleted] ON [CapsPay].[Pr_Tax_Payment] ([Tax_Type_Id], [Eor_Id], [Pmt_Year_Month], [Is_Deleted])  INCLUDE ([Amount], [Tax_year_month], [Check_number], [Check_date], [Liability_Date], [Payment_Comment]) WITH (SORT_IN_TEMPDB = ON, ONLINE = OFF, DROP_EXISTING = OFF) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Pr_Tax_Payment] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Tax_Payment_Bank_Id_Aa_Bank] FOREIGN KEY ([Bank_Id]) REFERENCES [CapsPay].[Aa_Bank] ([Bank_Id])
GO
ALTER TABLE [CapsPay].[Pr_Tax_Payment] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Tax_Payment_Eor_Id_Aa_Eor] FOREIGN KEY ([Eor_Id]) REFERENCES [CapsPay].[Aa_Eor] ([Eor_Id])
GO
ALTER TABLE [CapsPay].[Pr_Tax_Payment] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Tax_Payment_Tax_Type_Id_Pr_Tax_Type] FOREIGN KEY ([Tax_Type_Id]) REFERENCES [CapsPay].[Pr_Tax_Type] ([Tax_Type_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Pr_Tax_Payment]
ON [CapsPay].[Pr_Tax_Payment]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Pr_Tax_Payment
    (
        Tax_Payment_Id,
        Tax_Type_Id,
        Bank_Id,
        Eor_Id,
        Amount,
        Tax_Year_Month,
        Pmt_Year_Month,
        Check_Type,
        Check_Number,
        Check_Date,
        Liability_Date,
        Payment_Comment,
        Is_Sent_To_Gl,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By,
        Is_Send_To_Gl
    )
    SELECT dd.Tax_Payment_Id,
           dd.Tax_Type_Id,
           dd.Bank_Id,
           dd.Eor_Id,
           dd.Amount,
           dd.Tax_Year_Month,
           dd.Pmt_Year_Month,
           dd.Check_Type,
           dd.Check_Number,
           dd.Check_Date,
           dd.Liability_Date,
           dd.Payment_Comment,
           dd.Is_Sent_To_Gl,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By,
           dd.Is_Send_To_Gl
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Tax_Payment_Id = dd.Tax_Payment_Id
    WHERE (
              ISNULL(id.Tax_Type_Id, 0) != ISNULL(dd.Tax_Type_Id, 0)
              OR ISNULL(id.Bank_Id, 0) != ISNULL(dd.Bank_Id, 0)
              OR ISNULL(id.Eor_Id, 0) != ISNULL(dd.Eor_Id, 0)
              OR ISNULL(id.Amount, 0) != ISNULL(dd.Amount, 0)
              OR ISNULL(id.Tax_Year_Month, 0) != ISNULL(dd.Tax_Year_Month, 0)
              OR ISNULL(id.Pmt_Year_Month, 0) != ISNULL(dd.Pmt_Year_Month, 0)
              OR ISNULL(id.Check_Type, '') != ISNULL(dd.Check_Type, '')
              OR ISNULL(id.Check_Number, '') != ISNULL(dd.Check_Number, '')
              OR ISNULL(id.Check_Date, '') != ISNULL(dd.Check_Date, '')
              OR ISNULL(id.Liability_Date, '') != ISNULL(dd.Liability_Date, '')
              OR ISNULL(id.Payment_Comment, '') != ISNULL(dd.Payment_Comment, '')
              OR ISNULL(id.Is_Sent_To_Gl, 0) != ISNULL(dd.Is_Sent_To_Gl, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Is_Send_To_Gl, 0) != ISNULL(dd.Is_Send_To_Gl, 0)
          );
END;
GO