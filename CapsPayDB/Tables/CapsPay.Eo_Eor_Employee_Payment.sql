CREATE TABLE [CapsPay].[Eo_Eor_Employee_Payment]
(
[Eor_Employee_Payment_Id] [int] NOT NULL IDENTITY(64119, 1) NOT FOR REPLICATION,
[Eor_Employee_Id] [int] NULL,
[Bank_Name] [varchar] (78) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Bank_Route] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Acct_Type] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Bank_Acct] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Limit_Amount] [DECIMAL] (16, 2) NULL CONSTRAINT [DF_Eo_Eor_Employee_Payment_Limit_Amount] DEFAULT ((0.00)),
[Prenote_Status] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Prenote_Status_Date] [date] NULL,
[Sequence] [int] NULL CONSTRAINT [DF_Eo_Eor_Employee_Payment_Sequence] DEFAULT ((0)),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Eo_Eor_Employee_Payment_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Eo_Eor_Employee_Payment_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Is_Paperless_Check_Stub] [bit] NULL CONSTRAINT [DF_Eo_Eor_Employee_Payment_Is_Paperless_Check_Stub] DEFAULT ((0)),
[Split_By] [varchar] (2) NOT NULL CONSTRAINT [DF_Eo_Eor_Employee_Payment_Split_By]  DEFAULT ('F'),
[Percent_Amount] [TINYINT] NULL,
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL,
[Last_Payroll_Input_Id] [bigint] NULL,
 CONSTRAINT [PK_Eo_Eor_Employee_Payment] PRIMARY KEY CLUSTERED 
(
	[Eor_Employee_Payment_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Eo_Eor_Employee_Payment] )
--)
--GO
--ALTER TABLE [CapsPay].[Eo_Eor_Employee_Payment] ADD CONSTRAINT [PK_Eo_Eor_Employee_Payment] PRIMARY KEY CLUSTERED ([Eor_Employee_Payment_Id]) ON [PRIMARY]
--GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Payment_Eor_Employee_Id_Is_Deleted] ON [CapsPay].[Eo_Eor_Employee_Payment] ([Eor_Employee_Id], [Is_Deleted]) INCLUDE ([Is_Paperless_Check_Stub], Split_By, Limit_Amount, Bank_Name, Bank_Route, Acct_Type, Bank_Acct, Sequence, Percent_Amount) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Payment_Is_Deleted] ON [CapsPay].[Eo_Eor_Employee_Payment] ([Is_Deleted]) INCLUDE ([Eor_Employee_Id], [Is_Paperless_Check_Stub]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Payment_Is_Deleted_Is_Paperless_Check_Stub] ON [CapsPay].[Eo_Eor_Employee_Payment] ([Is_Deleted], [Is_Paperless_Check_Stub]) INCLUDE ([Eor_Employee_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Payment_Is_Deleted_Eor_Employee_Payment_Id] ON [CapsPay].[Eo_Eor_Employee_Payment] ([Is_Deleted],[Eor_Employee_Payment_Id]) INCLUDE ([Eor_Employee_Id], [Bank_Acct]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_Payment] WITH NOCHECK ADD CONSTRAINT [FK_Eo_Eor_Employee_Payment_Eor_Employee_Id_Eo_Eor_Employee] FOREIGN KEY ([Eor_Employee_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee] ([Eor_Employee_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Eo_Eor_Employee_Payment]
ON [CapsPay].[Eo_Eor_Employee_Payment]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Payment
    (
        Eor_Employee_Payment_Id,
        Eor_Employee_Id,
        Bank_Name,
        Bank_Route,
        Acct_Type,
        Bank_Acct,
        Limit_Amount,
        Prenote_Status,
        Prenote_Status_Date,
        Sequence,
        Is_Deleted,
        Update_Count,
        Created_On,
        Updated_On,
        Updated_By,
        Is_Paperless_Check_Stub,
        Split_By,
        Percent_Amount,
        Last_Payroll_Input_Id
    )
    SELECT dd.Eor_Employee_Payment_Id,
           dd.Eor_Employee_Id,
           dd.Bank_Name,
           dd.Bank_Route,
           dd.Acct_Type,
           dd.Bank_Acct,
           dd.Limit_Amount,
           dd.Prenote_Status,
           dd.Prenote_Status_Date,
           dd.Sequence,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Created_On,
           dd.Updated_On,
           dd.Updated_By,
           dd.Is_Paperless_Check_Stub,
           dd.Split_By,
           dd.Percent_Amount,
           dd.Last_Payroll_Input_Id
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Eor_Employee_Payment_Id = dd.Eor_Employee_Payment_Id
    WHERE (
              ISNULL(id.Eor_Employee_Id, 0) != ISNULL(dd.Eor_Employee_Id, 0)
              OR ISNULL(id.Bank_Name, '') != ISNULL(dd.Bank_Name, '')
              OR ISNULL(id.Bank_Route, '') != ISNULL(dd.Bank_Route, '')
              OR ISNULL(id.Acct_Type, '') != ISNULL(dd.Acct_Type, '')
              OR ISNULL(id.Bank_Acct, '') != ISNULL(dd.Bank_Acct, '')
              OR ISNULL(id.Limit_Amount, 0) != ISNULL(dd.Limit_Amount, 0)
              OR ISNULL(id.Prenote_Status, '') != ISNULL(dd.Prenote_Status, '')
              OR ISNULL(id.Prenote_Status_Date, '') != ISNULL(dd.Prenote_Status_Date, '')
              OR ISNULL(id.Sequence, 0) != ISNULL(dd.Sequence, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Is_Paperless_Check_Stub, 0) != ISNULL(dd.Is_Paperless_Check_Stub, 0)
              OR ISNULL(id.Split_By, '') != ISNULL(dd.Split_By, '')
              OR ISNULL(id.Percent_Amount, 0) != ISNULL(dd.Percent_Amount, 0)
              OR ISNULL(id.Last_Payroll_Input_Id, 0) != ISNULL(dd.Last_Payroll_Input_Id, 0)
          );
END;

GO