CREATE TABLE [CapsPay].[Currency_Exchange_Rates]
(
Currency_Exchange_Rate_Id BIGINT NOT NULL IDENTITY(1,1) NOT FOR REPLICATION,
Iso_Country_Id [SMALLINT],
Exchange_Rate DECIMAL(5,2) NOT NULL CONSTRAINT [DF_Currency_Exchange_Rates_Exchange_Rate] DEFAULT ((0.00)),
Versus_Iso_Country_Id [SMALLINT] NULL,
Updated_On DATETIME NOT NULL,
Updated_By INT NULL,
[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Currency_Exchange_Rates] PRIMARY KEY CLUSTERED
(
	[Currency_Exchange_Rate_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
WITH
(
SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Currency_Exchange_Rates] )
)
GO
ALTER TABLE [CapsPay].[Currency_Exchange_Rates] WITH NOCHECK ADD CONSTRAINT [FK_Currency_Exchange_Rates_Iso_Country_Id_Sys_Iso_Country] FOREIGN KEY ([Iso_Country_Id]) REFERENCES [CapsPay].[Sys_Iso_Country] ([Iso_Country_Id])
GO
