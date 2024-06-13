CREATE TABLE CapsPay.API_Log
(
    API_Log_Id BIGINT NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
    Method_Name VARCHAR(1000) NULL,
    Step VARCHAR(1000) NULL,
    Msg VARCHAR(MAX) NULL,
    Created_On DATETIME NULL,
    Created_By VARCHAR(50) NULL
) ON [PRIMARY];
GO
ALTER TABLE [CapsPay].[API_Log]
ADD CONSTRAINT [PK_API_Log]
    PRIMARY KEY CLUSTERED ([API_Log_Id]) ON [PRIMARY];
GO
CREATE INDEX IX_API_Log_Created_On ON CapsPay.API_Log(Created_On) INCLUDE(API_Log_Id)
GO 

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_API_Log]
ON [CapsPay].[API_Log]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.API_Log
    (
        API_Log_Id,
        Method_Name,
        Step,
        Msg,
        Created_On,
        Created_By
    )
    SELECT dd.API_Log_Id,
           dd.Method_Name,
           dd.Step,
           dd.Msg,
           dd.Created_On,
           dd.Created_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.API_Log_Id = dd.API_Log_Id
    WHERE (
              ISNULL(id.Method_Name, '') != ISNULL(dd.Method_Name, '')
              OR ISNULL(id.Step, '') != ISNULL(dd.Step, '')
              OR ISNULL(id.Msg, '') != ISNULL(dd.Msg, '')
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Created_By, '') != ISNULL(dd.Created_By, '')
          );
END;
GO