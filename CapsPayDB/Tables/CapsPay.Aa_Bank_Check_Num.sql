CREATE TABLE [CapsPay].[Aa_Bank_Check_Num]
(
[Bank_Check_Num_Id] [smallint] NOT NULL IDENTITY(38, 1) NOT FOR REPLICATION,
[Bank_Id] [tinyint] NULL,
[Next_Check_Num] [bigint] NULL CONSTRAINT [DF_Aa_Bank_Check_Num_Next_Check_Num] DEFAULT ((0)),
[Lock_Number] [bigint] NULL,
[Lock_Datetime] [datetime] NULL,
[Lock_User] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Aa_Bank_Check_Num] ADD CONSTRAINT [PK_Aa_Bank_Check_Num] PRIMARY KEY CLUSTERED  ([Bank_Check_Num_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Aa_Bank_Check_Num] WITH NOCHECK ADD CONSTRAINT [FK_Aa_Bank_Check_Num_Bank_Id_Aa_Bank] FOREIGN KEY ([Bank_Id]) REFERENCES [CapsPay].[Aa_Bank] ([Bank_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Aa_Bank_Check_Num]
ON [CapsPay].[Aa_Bank_Check_Num]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Aa_Bank_Check_Num
    (
        Bank_Check_Num_Id,
        Bank_Id,
        Next_Check_Num,
        Lock_Number,
        Lock_Datetime,
        Lock_User
    )
    SELECT dd.Bank_Check_Num_Id,
           dd.Bank_Id,
           dd.Next_Check_Num,
           dd.Lock_Number,
           dd.Lock_Datetime,
           dd.Lock_User
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Bank_Check_Num_Id = dd.Bank_Check_Num_Id
    WHERE (
              ISNULL(id.Bank_Id, 0) != ISNULL(dd.Bank_Id, 0)
              OR ISNULL(id.Next_Check_Num, 0) != ISNULL(dd.Next_Check_Num, 0)
              OR ISNULL(id.Lock_Number, 0) != ISNULL(dd.Lock_Number, 0)
              OR ISNULL(id.Lock_Datetime, '') != ISNULL(dd.Lock_Datetime, '')
              OR ISNULL(id.Lock_User, 0) != ISNULL(dd.Lock_User, 0)
          );
END;
GO