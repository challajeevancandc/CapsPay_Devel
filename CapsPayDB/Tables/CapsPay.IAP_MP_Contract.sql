CREATE TABLE CapsPay.IAP_MP_Contract
(
    IAP_MP_Contract_Id INT IDENTITY(1, 1) NOT FOR REPLICATION NOT NULL,
    [Contract_Id] INT,
    [Is_Deleted] BIT NOT NULL
        DEFAULT ((0)),
    [Created_By] INT,
    [Updated_By] INT NULL
    --[Valid_From] [DATETIME2](7) GENERATED ALWAYS AS ROW START NOT NULL,
    --[Valid_To] [DATETIME2](7) GENERATED ALWAYS AS ROW END NOT NULL
        CONSTRAINT [PK_IAP_MP_Contract_Id]
        PRIMARY KEY CLUSTERED ([IAP_MP_Contract_Id] ASC)
        WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON,
              ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
             ) ON [PRIMARY],
    --PERIOD FOR SYSTEM_TIME([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH (SYSTEM_VERSIONING = ON (HISTORY_TABLE = [HIST].[IAP_MP_Contract]));
--GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_IAP_MP_Contract]
ON [CapsPay].[IAP_MP_Contract]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.IAP_MP_Contract
    (
        IAP_MP_Contract_Id,
        Contract_Id,
        Is_Deleted,
        Created_By,
        Updated_By
    )
    SELECT dd.IAP_MP_Contract_Id,
           dd.Contract_Id,
           dd.Is_Deleted,
           dd.Created_By,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.IAP_MP_Contract_Id = dd.IAP_MP_Contract_Id
    WHERE (
              ISNULL(id.Contract_Id, 0) != ISNULL(dd.Contract_Id, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Created_By, 0) != ISNULL(dd.Created_By, 0)
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;
GO

