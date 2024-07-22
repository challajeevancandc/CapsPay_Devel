CREATE TABLE [CapsPay].[Currency_Exchange_Rates]
(
Currency_Exchange_Rate_Id BIGINT NOT NULL IDENTITY(1,1) NOT FOR REPLICATION,
Iso_Country_Id [SMALLINT],
Currency_Type VARCHAR(50),
Exchange_Rate DECIMAL(5,2) NOT NULL CONSTRAINT [DF_Currency_Exchange_Rates_Exchange_Rate] DEFAULT ((0.00)),
Versus_Iso_Country_Id [SMALLINT] NULL,
Versus_Country_Currency_Type VARCHAR(50) NOT NULL,
Updated_On DATETIME NOT NULL,
Updated_By INT NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Currency_Exchange_Rates] ADD CONSTRAINT [PK_Currency_Exchange_Rates] PRIMARY KEY CLUSTERED  ([Currency_Exchange_Rate_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Currency_Exchange_Rates] WITH NOCHECK ADD CONSTRAINT [FK_Currency_Exchange_Rates_Iso_Country_Id_Sys_Iso_Country] FOREIGN KEY ([Iso_Country_Id]) REFERENCES [CapsPay].[Sys_Iso_Country] ([Iso_Country_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Currency_Exchange_Rates]
ON [CapsPay].[Currency_Exchange_Rates]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Caps_Pay_Payroll_History.HIST.Currency_Exchange_Rates
    (
        Currency_Exchange_Rate_Id,
        Iso_Country_Id,
        Currency_Type,
        Exchange_Rate,
        Versus_Iso_Country_Id,
        Versus_Country_Currency_Type,
        Updated_On,
        Updated_By
    )
    SELECT dd.Currency_Exchange_Rate_Id,
           dd.Iso_Country_Id,
           dd.Currency_Type,
           dd.Exchange_Rate,
           dd.Versus_Iso_Country_Id,
           dd.Versus_Country_Currency_Type,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Currency_Exchange_Rate_Id = dd.Currency_Exchange_Rate_Id
    WHERE (
              ISNULL(id.Iso_Country_Id, 0) != ISNULL(dd.Iso_Country_Id, 0)
              OR ISNULL(id.Currency_Type, '') != ISNULL(dd.Currency_Type, '')
              OR ISNULL(id.Exchange_Rate, '') != ISNULL(dd.Exchange_Rate, '')
              OR ISNULL(id.Versus_Iso_Country_Id, 0) != ISNULL(dd.Versus_Iso_Country_Id, 0)
              OR ISNULL(id.Versus_Country_Currency_Type, '') != ISNULL(dd.Versus_Country_Currency_Type, '')
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;
GO