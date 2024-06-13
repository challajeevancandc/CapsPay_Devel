CREATE TABLE [CapsPay].[Aa_Eor_Invoice_Num]
(
[Eor_Invoice_Num_Id] [tinyint] NOT NULL IDENTITY(4, 1) NOT FOR REPLICATION,
[Eor_Id] [tinyint] NULL,
[Last_Invoice_Num] [bigint] NULL,
[Lock_Number] [bigint] NULL,
[Lock_Datetime] [datetime] NULL,
[Lock_User] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Aa_Eor_Invoice_Num] ADD CONSTRAINT [PK_Aa_Eor_Invoice_Num] PRIMARY KEY CLUSTERED  ([Eor_Invoice_Num_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Aa_Eor_Invoice_Num] WITH NOCHECK ADD CONSTRAINT [FK_Aa_Eor_Invoice_Num_Eor_Id_Aa_Eor] FOREIGN KEY ([Eor_Id]) REFERENCES [CapsPay].[Aa_Eor] ([Eor_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Aa_Eor_Invoice_Num]
ON [CapsPay].[Aa_Eor_Invoice_Num]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Aa_Eor_Invoice_Num
    (
        Eor_Invoice_Num_Id,
        Eor_Id,
        Last_Invoice_Num,
        Lock_Number,
        Lock_Datetime,
        Lock_User
    )
    SELECT dd.Eor_Invoice_Num_Id,
           dd.Eor_Id,
           dd.Last_Invoice_Num,
           dd.Lock_Number,
           dd.Lock_Datetime,
           dd.Lock_User
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Eor_Invoice_Num_Id = dd.Eor_Invoice_Num_Id
    WHERE (
              ISNULL(id.Eor_Id, 0) != ISNULL(dd.Eor_Id, 0)
              OR ISNULL(id.Last_Invoice_Num, 0) != ISNULL(dd.Last_Invoice_Num, 0)
              OR ISNULL(id.Lock_Number, 0) != ISNULL(dd.Lock_Number, 0)
              OR ISNULL(id.Lock_Datetime, '') != ISNULL(dd.Lock_Datetime, '')
              OR ISNULL(id.Lock_User, 0) != ISNULL(dd.Lock_User, 0)
          );
END;
GO