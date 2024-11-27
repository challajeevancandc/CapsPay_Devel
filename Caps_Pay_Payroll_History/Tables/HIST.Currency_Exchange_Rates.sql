SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE HIST.Currency_Exchange_Rates 
(Currency_Exchange_Rate_Id BIGINT,
Iso_Country_Id INT,
Exchange_Rate DECIMAL(5,2)  NULL,
Versus_Iso_Country_Id INT  NULL,
Updated_On DATETIME  NULL,
Updated_By INT,
[Record_Inserted_Date] [datetime] NOT NULL CONSTRAINT [DF_Currency_Exchange_Rates_Record_Inserted_Date]  DEFAULT (getdate())
) ON [PRIMARY]
GO