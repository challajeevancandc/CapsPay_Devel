CREATE TABLE [CapsPay].[Pr_Invoice_Payment_Batch]
(
[Invoice_Payment_Batch_Id] [bigint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Bank_Id] [int] NULL,
[Batch_Processed_On] [datetime] NULL,
[Batch_Sent_On] [datetime] NULL,
[Total_Invoices_Paid] [int] NOT NULL CONSTRAINT [Pr_Invoice_Payment_Batch_Total_Invoices_Paid] DEFAULT ((0)),
[Total_Invoices_Sent] [int] NOT NULL CONSTRAINT [Pr_Invoice_Payment_Batch_Total_Invoices_Sent] DEFAULT ((0)),
[Batch_Total] [decimal] (18, 2) NOT NULL CONSTRAINT [Pr_Invoice_Payment_Batch_Batch_Total] DEFAULT ((0)),
[Sent_Total] [decimal] (18, 2) NOT NULL CONSTRAINT [Pr_Invoice_Payment_Batch_Sent_Total] DEFAULT ((0)),
[Batch_File_Name] [varchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [Pr_Invoice_Payment_Batch_Batch_File_Name] DEFAULT (''),
[Is_Prenote] [bit] NOT NULL CONSTRAINT [Pr_Invoice_Payment_Batch_Is_Prenote] DEFAULT ((0)),
[Is_EMail_Sent_To_CNC] [bit] NOT NULL CONSTRAINT [Pr_Invoice_Payment_Batch_Is_EMail_Sent_To_CNC] DEFAULT ((0)),
[Batch_Data] [varchar] (MAX) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NOT NULL CONSTRAINT [Pr_Invoice_Payment_Batch_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NOT NULL CONSTRAINT [Pr_Invoice_Payment_Batch_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NOT NULL CONSTRAINT [Pr_Invoice_Payment_Batch_Created_On] DEFAULT (GETDATE()),
[Updated_On] [datetime] NOT NULL CONSTRAINT [Pr_Invoice_Payment_Batch_Updated_On] DEFAULT (GETDATE()),
[Updated_By] [int] NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Pr_Invoice_Payment_Batch] ADD CONSTRAINT [PK_Pr_Invoice_Payment_Batch] PRIMARY KEY CLUSTERED  ([Invoice_Payment_Batch_Id]) ON [PRIMARY]
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Pr_Invoice_Payment_Batch]
ON [CapsPay].[Pr_Invoice_Payment_Batch]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Pr_Invoice_Payment_Batch
    (
        Invoice_Payment_Batch_Id,
        Bank_Id,
        Batch_Processed_On,
        Batch_Sent_On,
        Total_Invoices_Paid,
        Total_Invoices_Sent,
        Batch_Total,
        Sent_Total,
        Batch_File_Name,
        Is_Prenote,
        Is_EMail_Sent_To_CNC,
        Batch_Data,
        Is_Deleted,
        Update_Count,
        Created_On,
        Updated_On,
        Updated_By
    )
    SELECT dd.Invoice_Payment_Batch_Id,
           dd.Bank_Id,
           dd.Batch_Processed_On,
           dd.Batch_Sent_On,
           dd.Total_Invoices_Paid,
           dd.Total_Invoices_Sent,
           dd.Batch_Total,
           dd.Sent_Total,
           dd.Batch_File_Name,
           dd.Is_Prenote,
           dd.Is_EMail_Sent_To_CNC,
           dd.Batch_Data,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Created_On,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Invoice_Payment_Batch_Id = dd.Invoice_Payment_Batch_Id
    WHERE (
              ISNULL(id.Bank_Id, 0) != ISNULL(dd.Bank_Id, 0)
              OR ISNULL(id.Batch_Processed_On, '') != ISNULL(dd.Batch_Processed_On, '')
              OR ISNULL(id.Batch_Sent_On, '') != ISNULL(dd.Batch_Sent_On, '')
              OR ISNULL(id.Total_Invoices_Paid, 0) != ISNULL(dd.Total_Invoices_Paid, 0)
              OR ISNULL(id.Total_Invoices_Sent, 0) != ISNULL(dd.Total_Invoices_Sent, 0)
              OR ISNULL(id.Batch_Total, 0) != ISNULL(dd.Batch_Total, 0)
              OR ISNULL(id.Sent_Total, 0) != ISNULL(dd.Sent_Total, 0)
              OR ISNULL(id.Batch_File_Name, '') != ISNULL(dd.Batch_File_Name, '')
              OR ISNULL(id.Is_Prenote, 0) != ISNULL(dd.Is_Prenote, 0)
              OR ISNULL(id.Is_EMail_Sent_To_CNC, 0) != ISNULL(dd.Is_EMail_Sent_To_CNC, 0)
              OR ISNULL(id.Batch_Data, '') != ISNULL(dd.Batch_Data, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;

GO
CREATE NONCLUSTERED INDEX ix_Pr_Invoice_Payment_Batch_Is_Deleted_Created_On ON CapsPay.Pr_Invoice_Payment_Batch ( Is_Deleted ASC  , Created_On ASC )   INCLUDE ( Batch_Processed_On)  ON [PRIMARY] 
GO