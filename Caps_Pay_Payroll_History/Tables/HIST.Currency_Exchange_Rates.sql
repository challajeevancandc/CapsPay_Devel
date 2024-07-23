CREATE TABLE HIST.Currency_Exchange_Rates 
(Currency_Exchange_Rate_Id BIGINT,
Iso_Country_Id INT,
Currency_Type VARCHAR(50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
Exchange_Rate DECIMAL(5,2) NOT NULL,
Versus_Iso_Country_Id INT NOT NULL,
Versus_Country_Currency_Type VARCHAR(50) NOT NULL,
Updated_On DATETIME NOT NULL,
Updated_By INT,
[Record_Inserted_Date] [datetime] NOT NULL CONSTRAINT [DF_Currency_Exchange_Rates_Record_Inserted_Date]  DEFAULT (getdate())
) ON [PRIMARY]
GO