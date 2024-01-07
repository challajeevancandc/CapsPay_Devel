CREATE TABLE CapsPay.Tc_Tax_Override
(
    Tc_Tax_Override_Id BIGINT NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
    Timecard_Header_Id BIGINT NOT NULL,
    Tax_Type_Id INT NOT NULL,
    Tax_Override_Amount DECIMAL(18, 2),
    Is_Deleted BIT NOT NULL CONSTRAINT [DF_Tc_Tax_Override_Is_Deleted]
        DEFAULT ((0)),
    Created_By INT,
    Calculated_Tax DECIMAL(18, 2),
    [Valid_From] [DATETIME2](7) NOT NULL CONSTRAINT DF_Tc_Tax_Override_Valid_From DEFAULT ('1900-01-01 00:00:00.0000000'),
    [Valid_To] [DATETIME2](7) NOT NULL CONSTRAINT DF_Tc_Tax_Override_Valid_To DEFAULT ('9999-12-31 23:59:59.9999999'),
        CONSTRAINT PK_Tc_Tax_Override
        PRIMARY KEY CLUSTERED ([Tc_Tax_Override_id] ASC)
        WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON,
              ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
             ) ON [PRIMARY],
    PERIOD FOR SYSTEM_TIME([Valid_From], [Valid_To])
) ON [PRIMARY]
WITH (SYSTEM_VERSIONING = ON (HISTORY_TABLE = [HIST].Tc_Tax_Override));
GO

