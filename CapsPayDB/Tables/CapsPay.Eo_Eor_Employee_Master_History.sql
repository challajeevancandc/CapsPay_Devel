CREATE TABLE [CapsPay].[Eo_Eor_Employee_Master_History]
(
[Eo_Eor_Employee_Master_History_Id] [bigint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Eor_Employee_Master_Id] BIGINT NOT NULL,
[SSN] [varchar] (10) NULL,
[Is_Deleted] [bit] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO

ALTER TABLE [CapsPay].[Eo_Eor_Employee_Master_History] ADD CONSTRAINT [PK_Eo_Eor_Employee_Master_History] PRIMARY KEY CLUSTERED  ([Eo_Eor_Employee_Master_History_Id]) ON [PRIMARY]
GO

CREATE INDEX IX_Eo_Eor_Employee_Master_History_Eor_Employee_Master_Id ON CapsPay.Eo_Eor_Employee_Master_History(Eor_Employee_Master_Id) INCLUDE(SSN,Is_Deleted,Updated_On, Updated_By) ON [PRIMARY];
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Eo_Eor_Employee_Master_History]
ON [CapsPay].[Eo_Eor_Employee_Master_History]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master_History
    (
        Eo_Eor_Employee_Master_History_Id,
        Eor_Employee_Master_Id,
        SSN,
        Is_Deleted,
        Updated_On,
        Updated_By
    )
    SELECT dd.Eo_Eor_Employee_Master_History_Id,
           dd.Eor_Employee_Master_Id,
           dd.SSN,
           dd.Is_Deleted,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Eo_Eor_Employee_Master_History_Id = dd.Eo_Eor_Employee_Master_History_Id
    WHERE (
              ISNULL(id.Eor_Employee_Master_Id, 0) != ISNULL(dd.Eor_Employee_Master_Id, 0)
              OR ISNULL(id.SSN, '') != ISNULL(dd.SSN, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;
GO