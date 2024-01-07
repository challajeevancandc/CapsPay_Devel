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
    [Valid_From] [datetime2] NOT NULL,
    [Valid_To] [datetime2] NOT NULL,
    PERIOD FOR SYSTEM_TIME (Valid_From, Valid_To),
        CONSTRAINT PK_Tc_Tax_Override
        PRIMARY KEY CLUSTERED ([Tc_Tax_Override_id] ASC)
        WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON,
              ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
             ) ON [PRIMARY]
    ) ON [PRIMARY]
    WITH
    (
    SYSTEM_VERSIONING = ON (HISTORY_TABLE = [HIST].[Tc_Tax_Override])
    )
GO

