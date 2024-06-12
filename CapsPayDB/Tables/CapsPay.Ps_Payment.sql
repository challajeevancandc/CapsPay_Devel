CREATE TABLE [CapsPay].[Ps_Payment]
(
[Ps_Payment_Id] [bigint] NOT NULL IDENTITY(2826997, 1) NOT FOR REPLICATION,
[Pay_Sheet_Id] [bigint] NULL,
[Bank_Id] [tinyint] NULL,
[Ps_Payment_Void_From_Id] [bigint] NULL,
[Ps_Payment_Reissue_From_Id] [bigint] NULL,
[Payment_Type] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Sep_Expense] [bit] NULL CONSTRAINT [DF_Ps_Payment_Is_Sep_Expense] DEFAULT ((0)),
[Payment_Status] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Payment_Number] [smallint] NULL CONSTRAINT [DF_Ps_Payment_Payment_Number] DEFAULT ((0)),
[Amount] [decimal] (18, 2) NULL,
[Check_Number] [int] NULL,
[Bank_Name] [varchar] (78) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Bank_Route] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Acct_Type] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Bank_Acct] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Limit_Amount] [decimal] (18, 2) NULL CONSTRAINT [DF_Ps_Payment_Limit_Amount] DEFAULT ((0.00)),
[Memo_Line] [varchar] (80) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Ps_Payment_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Ps_Payment_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Cleared_Datetime] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Timecard_Header_Void_Id] [bigint] NULL,
[Is_Sent_To_Bank] [bit] NOT NULL CONSTRAINT [DF__Ps_Paymen__Is_Se__4C701D42] DEFAULT ((0)),
[Dd_Batch_Num] [int] NULL,
[Stop_Payment_Status_Id] [int] NULL,
[Payment_Status_Id] [int] NULL,
[Sent_To_Bank_On] [datetime] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Ps_Payment] ADD CONSTRAINT [PK_Ps_Payment] PRIMARY KEY CLUSTERED  ([Ps_Payment_Id]) ON [PRIMARY]
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER CapsPay.utrig_Ps_Payment
ON CapsPay.Ps_Payment
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON 
    INSERT INTO Caps_Pay_Payroll_History.HIST.Ps_Payment
    (
        Ps_Payment_Id,
        Pay_Sheet_Id,
        Bank_Id,
        Ps_Payment_Void_From_Id,
        Ps_Payment_Reissue_From_Id,
        Payment_Type,
        Is_Sep_Expense,
        Payment_Status,
        Payment_Number,
        Amount,
        Check_Number,
        Bank_Name,
        Bank_Route,
        Acct_Type,
        Bank_Acct,
        Limit_Amount,
        Memo_Line,
        Is_Deleted,
        Update_Count,
        Created_On,
        Cleared_Datetime,
        Updated_On,
        Updated_By,
        Timecard_Header_Void_Id,
        Is_Sent_To_Bank,
        Dd_Batch_Num,
        Stop_Payment_Status_Id,
        Payment_Status_Id,
        Sent_To_Bank_On
    )
    SELECT dd.Ps_Payment_Id,
           dd.Pay_Sheet_Id,
           dd.Bank_Id,
           dd.Ps_Payment_Void_From_Id,
           dd.Ps_Payment_Reissue_From_Id,
           dd.Payment_Type,
           dd.Is_Sep_Expense,
           dd.Payment_Status,
           dd.Payment_Number,
           dd.Amount,
           dd.Check_Number,
           dd.Bank_Name,
           dd.Bank_Route,
           dd.Acct_Type,
           dd.Bank_Acct,
           dd.Limit_Amount,
           dd.Memo_Line,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Created_On,
           dd.Cleared_Datetime,
           dd.Updated_On,
           dd.Updated_By,
           dd.Timecard_Header_Void_Id,
           dd.Is_Sent_To_Bank,
           dd.Dd_Batch_Num,
           dd.Stop_Payment_Status_Id,
           dd.Payment_Status_Id,
           dd.Sent_To_Bank_On
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Ps_Payment_Id = dd.Ps_Payment_Id
    WHERE (
              ISNULL(id.Pay_Sheet_Id, 0) != ISNULL(dd.Pay_Sheet_Id, 0)
              OR ISNULL(id.Bank_Id, 0) != ISNULL(dd.Bank_Id, 0)
              OR ISNULL(id.Ps_Payment_Void_From_Id, 0) != ISNULL(dd.Ps_Payment_Void_From_Id, 0)
              OR ISNULL(id.Ps_Payment_Reissue_From_Id, 0) != ISNULL(dd.Ps_Payment_Reissue_From_Id, 0)
              OR ISNULL(id.Payment_Type, '') != ISNULL(dd.Payment_Type, '')
              OR ISNULL(id.Is_Sep_Expense, 0) != ISNULL(dd.Is_Sep_Expense, 0)
              OR ISNULL(id.Payment_Status, '') != ISNULL(dd.Payment_Status, '')
              OR ISNULL(id.Payment_Number, 0) != ISNULL(dd.Payment_Number, 0)
              OR ISNULL(id.Amount, 0) != ISNULL(dd.Amount, 0)
              OR ISNULL(id.Check_Number, 0) != ISNULL(dd.Check_Number, 0)
              OR ISNULL(id.Bank_Name, '') != ISNULL(dd.Bank_Name, '')
              OR ISNULL(id.Bank_Route, '') != ISNULL(dd.Bank_Route, '')
              OR ISNULL(id.Acct_Type, '') != ISNULL(dd.Acct_Type, '')
              OR ISNULL(id.Bank_Acct, '') != ISNULL(dd.Bank_Acct, '')
              OR ISNULL(id.Limit_Amount, 0) != ISNULL(dd.Limit_Amount, 0)
              OR ISNULL(id.Memo_Line, '') != ISNULL(dd.Memo_Line, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Cleared_Datetime, '') != ISNULL(dd.Cleared_Datetime, '')
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Timecard_Header_Void_Id, 0) != ISNULL(dd.Timecard_Header_Void_Id, 0)
              OR ISNULL(id.Is_Sent_To_Bank, 0) != ISNULL(dd.Is_Sent_To_Bank, 0)
              OR ISNULL(id.Dd_Batch_Num, 0) != ISNULL(dd.Dd_Batch_Num, 0)
              OR ISNULL(id.Stop_Payment_Status_Id, 0) != ISNULL(dd.Stop_Payment_Status_Id, 0)
              OR ISNULL(id.Payment_Status_Id, 0) != ISNULL(dd.Payment_Status_Id, 0)
              OR ISNULL(id.Sent_To_Bank_On, '') != ISNULL(dd.Sent_To_Bank_On, '')
          );
END;
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Payment_Check_Number_Is_Deleted] ON [CapsPay].[Ps_Payment] ([Check_Number], [Is_Deleted]) INCLUDE ([Pay_Sheet_Id], [Ps_Payment_Reissue_From_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Payment_Created_On] ON [CapsPay].[Ps_Payment] ([Created_On]) INCLUDE ([Ps_Payment_Id], [Updated_By]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Payment_Is_Deleted] ON [CapsPay].[Ps_Payment] ([Is_Deleted]) INCLUDE ([Amount], [Bank_Id], [Bank_Name], [Check_Number], [Cleared_Datetime], [Memo_Line], [Pay_Sheet_Id], [Payment_Number], [Payment_Status], [Payment_Type], [Ps_Payment_Id], [Ps_Payment_Reissue_From_Id], [Ps_Payment_Void_From_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Payment_Pay_Sheet_Id_Check_Number] ON [CapsPay].[Ps_Payment] ([Is_Deleted]) INCLUDE ([Check_Number], [Pay_Sheet_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Payment_Is_Deleted_Cleared_Datetime] ON [CapsPay].[Ps_Payment] ([Is_Deleted], [Cleared_Datetime]) INCLUDE ([Pay_Sheet_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Payment_Is_Sep_Expense_Is_Deleted_Payment_Status] ON [CapsPay].[Ps_Payment] ([Is_Sep_Expense], [Is_Deleted], [Payment_Status]) INCLUDE ([Amount], [Pay_Sheet_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Payment_Pay_Sheet_Id] ON [CapsPay].[Ps_Payment] ([Pay_Sheet_Id]) INCLUDE ([Acct_Type], [Amount], [Bank_Acct], [Bank_Id], [Bank_Name], [Bank_Route], [Check_Number], [Cleared_Datetime], [Created_On], [Is_Deleted], [Is_Sent_To_Bank], [Is_Sep_Expense], [Limit_Amount], [Memo_Line], [Payment_Number], [Payment_Status], [Payment_Type], [Ps_Payment_Id], [Ps_Payment_Reissue_From_Id], [Ps_Payment_Void_From_Id], [Update_Count], [Updated_By], [Updated_On]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Payment_Payment_Status_Cleared_Datetime] ON [CapsPay].[Ps_Payment] ([Payment_Status], [Cleared_Datetime]) INCLUDE ([Pay_Sheet_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Payment_Payment_Status_Is_Deleted] ON [CapsPay].[Ps_Payment] ([Payment_Status], [Is_Deleted]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Payment_Payment_Type_Bank_Id_Is_Deleted_Cleared_Datetime_Is_Sent_To_Bank] ON [CapsPay].[Ps_Payment] ([Payment_Type], [Bank_Id], [Is_Deleted], [Cleared_Datetime], [Is_Sent_To_Bank]) INCLUDE ([Amount], [Check_Number], [Pay_Sheet_Id], [Payment_Status]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Payment_Payment_Type_Is_Deleted_Cleared_Datetime_Is_Sent_To_Bank] ON [CapsPay].[Ps_Payment] ([Payment_Type], [Is_Deleted], [Cleared_Datetime], [Is_Sent_To_Bank]) INCLUDE ([Pay_Sheet_Id], [Payment_Status]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Payment_Reissue_From_Id_Is_Deleted] ON [CapsPay].[Ps_Payment] ([Ps_Payment_Reissue_From_Id], [Is_Deleted]) INCLUDE ([Ps_Payment_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Payment_Ps_Payment_Void_From_Id_Is_Deleted] ON [CapsPay].[Ps_Payment] ([Ps_Payment_Void_From_Id], [Is_Deleted]) INCLUDE ([Pay_Sheet_Id], [Payment_Status]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Payment_Ps_Payment_Void_From_Id_Payment_Type_Is_Deleted] ON [CapsPay].[Ps_Payment] ([Ps_Payment_Void_From_Id], [Payment_Type], [Is_Deleted]) INCLUDE ([Amount], [Check_Number], [Pay_Sheet_Id], [Payment_Status], [Ps_Payment_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Payment_Timecard_Header_Void_Id] ON [CapsPay].[Ps_Payment] ([Timecard_Header_Void_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Payment_Updated_By] ON [CapsPay].[Ps_Payment] ([Updated_By]) INCLUDE ([Acct_Type], [Amount], [Bank_Acct], [Bank_Id], [Bank_Name], [Bank_Route], [Check_Number], [Cleared_Datetime], [Created_On], [Is_Deleted], [Is_Sep_Expense], [Limit_Amount], [Memo_Line], [Pay_Sheet_Id], [Payment_Number], [Payment_Status], [Payment_Type], [Ps_Payment_Id], [Ps_Payment_Reissue_From_Id], [Ps_Payment_Void_From_Id], [Timecard_Header_Void_Id], [Update_Count], [Updated_On]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Payment_Updated_On] ON [CapsPay].[Ps_Payment] ([Updated_On]) INCLUDE ([Ps_Payment_Id], [Updated_By]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Payment_Payment_Type_Is_Deleted_Cleared_Datetime_Is_Sent_To_Bank_Check_Number] ON [CapsPay].[Ps_Payment] ([Payment_Type], [Is_Deleted], [Cleared_Datetime], [Is_Sent_To_Bank],[Check_Number]) INCLUDE ([Pay_Sheet_Id], [Payment_Status], [Amount], [Bank_Route], [Acct_Type], [Bank_Acct]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Payment_Is_Deleted_Amount] ON [CapsPay].[Ps_Payment] ([Is_Deleted],[Amount]) INCLUDE ([Pay_Sheet_Id], [Check_Number], [Cleared_Datetime]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Payment_Payment_Type_Is_Deleted_Cleared_Datetime_Amount] ON [CapsPay].[Ps_Payment] ([Payment_Type], [Is_Deleted], [Cleared_Datetime],[Amount]) INCLUDE ([Pay_Sheet_Id], [Payment_Status], [Check_Number]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Payment_Payment_Type_Is_Deleted_Amount] ON [CapsPay].[Ps_Payment] ([Payment_Type], [Is_Deleted],[Amount]) INCLUDE ([Pay_Sheet_Id], [Check_Number]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Ps_Payment] WITH NOCHECK ADD CONSTRAINT [FK_Ps_Payment_Bank_Id_Aa_Bank] FOREIGN KEY ([Bank_Id]) REFERENCES [CapsPay].[Aa_Bank] ([Bank_Id])
GO
ALTER TABLE [CapsPay].[Ps_Payment] WITH NOCHECK ADD CONSTRAINT [FK_Ps_Payment_Pay_Sheet_Id_Ps_Pay_Sheet] FOREIGN KEY ([Pay_Sheet_Id]) REFERENCES [CapsPay].[Ps_Pay_Sheet] ([Pay_Sheet_Id])
GO
ALTER TABLE [CapsPay].[Ps_Payment] WITH NOCHECK ADD CONSTRAINT [FK_Ps_Payment_Ps_Payment_Reissue_From_Id_Ps_Payment] FOREIGN KEY ([Ps_Payment_Reissue_From_Id]) REFERENCES [CapsPay].[Ps_Payment] ([Ps_Payment_Id])
GO
ALTER TABLE [CapsPay].[Ps_Payment] WITH NOCHECK ADD CONSTRAINT [FK_Ps_Payment_Ps_Payment_Void_From_Id_Ps_Payment] FOREIGN KEY ([Ps_Payment_Void_From_Id]) REFERENCES [CapsPay].[Ps_Payment] ([Ps_Payment_Id])
GO
ALTER TABLE [CapsPay].[Ps_Payment] WITH NOCHECK ADD CONSTRAINT [FK_Ps_Payment_Timecard_Header_Void_Id_Tc_Timecard_Header] FOREIGN KEY ([Timecard_Header_Void_Id]) REFERENCES [CapsPay].[Tc_Timecard_Header] ([Timecard_Header_Id])
GO
ALTER TABLE [CapsPay].[Ps_Payment] WITH NOCHECK ADD CONSTRAINT [FK_Ps_Payment_Stop_Payment_Status_Id_Ps_Stop_Payment_Status] FOREIGN KEY ([Stop_Payment_Status_Id]) REFERENCES [CapsPay].[Ps_Stop_Payment_Status] ([Stop_Payment_Status_Id])
GO
ALTER TABLE [CapsPay].[Ps_Payment] WITH NOCHECK ADD CONSTRAINT [FK_Ps_Payment_Payment_Status_Id_Ps_Payment_Status] FOREIGN KEY ([Payment_Status_Id]) REFERENCES [CapsPay].[Ps_Payment_Status] ([Payment_Status_Id])
GO

CREATE TRIGGER [CapsPay].[utrig_ps_payment]
ON [CapsPay].[Ps_Payment]
AFTER UPDATE
AS
  BEGIN
INSERT INTO HIST.Ps_Payment
(	
	Ps_Payment_Id,
    Pay_Sheet_Id,
    Bank_Id,
    Ps_Payment_Void_From_Id,
    Ps_Payment_Reissue_From_Id,
    Payment_Type,
    Is_Sep_Expense,
    Payment_Status,
    Payment_Number,
    Amount,
    Check_Number,
    Bank_Name,
    Bank_Route,
    Acct_Type,
    Bank_Acct,
    Limit_Amount,
    Memo_Line,
    Is_Deleted,
    Update_Count,
    Created_On,
    Cleared_Datetime,
    Updated_On,
    Updated_By,
    Timecard_Header_Void_Id,
    Is_Sent_To_Bank,
    Dd_Batch_Num,
    Stop_Payment_Status_Id,
    Payment_Status_Id,
    Sent_To_Bank_On
)
SELECT 	dd.Ps_Payment_Id,
    dd.Pay_Sheet_Id,
    dd.Bank_Id,
    dd.Ps_Payment_Void_From_Id,
    dd.Ps_Payment_Reissue_From_Id,
    dd.Payment_Type,
    dd.Is_Sep_Expense,
    dd.Payment_Status,
    dd.Payment_Number,
    dd.Amount,
    dd.Check_Number,
    dd.Bank_Name,
    dd.Bank_Route,
    dd.Acct_Type,
    dd.Bank_Acct,
    dd.Limit_Amount,
    dd.Memo_Line,
    dd.Is_Deleted,
    dd.Update_Count,
    dd.Created_On,
    dd.Cleared_Datetime,
    dd.Updated_On,
    dd.Updated_By,
    dd.Timecard_Header_Void_Id,
    dd.Is_Sent_To_Bank,
    dd.Dd_Batch_Num,
    dd.Stop_Payment_Status_Id,
    dd.Payment_Status_Id,
    dd.Sent_To_Bank_On
	FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Ps_Payment_Id = dd.Ps_Payment_Id
    WHERE (
	isnull(id.Ps_Payment_Id,0)					!=Isnull(dd.Ps_Payment_Id,0)
    OR isnull(id.Pay_Sheet_Id,0)				!=Isnull(dd.Pay_Sheet_Id,0)
    OR isnull(id.Bank_Id,0)						!=Isnull(dd.Bank_Id,0)
    OR isnull(id.Ps_Payment_Void_From_Id,0)		!=Isnull(dd.Ps_Payment_Void_From_Id,0)
    OR isnull(id.Ps_Payment_Reissue_From_Id,0)  !=Isnull(dd.Ps_Payment_Reissue_From_Id,0)
    OR isnull(id.Payment_Type,'')				!=Isnull(dd.Payment_Type,'')
    OR isnull(id.Is_Sep_Expense,0)				!=Isnull(dd.Is_Sep_Expense,0)
    OR isnull(id.Payment_Status,'')				!=Isnull(dd.Payment_Status,'')
    OR isnull(id.Payment_Number,0)				!=Isnull(dd.Payment_Number,0)
    OR isnull(id.Amount,0)						!=Isnull(dd.Amount,0)
    OR isnull(id.Check_Number,0)				!=Isnull(dd.Check_Number,0)
    OR isnull(id.Bank_Name,'')					!=Isnull(dd.Bank_Name,'')
    OR isnull(id.Bank_Route,'')					!=Isnull(dd.Bank_Route,'')
    OR isnull(id.Acct_Type,'')					!=Isnull(dd.Acct_Type,'')
    OR isnull(id.Bank_Acct,'')					!=Isnull(dd.Bank_Acct,'')
    OR isnull(id.Limit_Amount,0)				!=Isnull(dd.Limit_Amount,0)
    OR isnull(id.Is_Deleted,0)					!=Isnull(dd.Is_Deleted,0)
    OR isnull(id.Update_Count,0)				!=Isnull(dd.Update_Count,0)
    OR isnull(id.Created_On,'')					!=Isnull(dd.Created_On,'')
    OR isnull(id.Cleared_Datetime,'')			!=Isnull(dd.Cleared_Datetime,'')
    OR isnull(id.Updated_On,'')					!=Isnull(dd.Updated_On,'')
    OR isnull(id.Updated_By,0)					!=Isnull(dd.Updated_By,0)
    OR isnull(id.Timecard_Header_Void_Id,0)		!=Isnull(dd.Timecard_Header_Void_Id,0)
    OR isnull(id.Is_Sent_To_Bank,0)				!=Isnull(dd.Is_Sent_To_Bank,0)
    OR isnull(id.Dd_Batch_Num,0)				!=Isnull(dd.Dd_Batch_Num,0)
    OR isnull(id.Stop_Payment_Status_Id,0)		!=Isnull(dd.Stop_Payment_Status_Id,'')
    OR isnull(id.Payment_Status_Id,0)			!=Isnull(dd.Payment_Status_Id,0)
    OR isnull(id.Sent_To_Bank_On,'')			!=Isnull(dd.Sent_To_Bank_On,''))

END;

