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
