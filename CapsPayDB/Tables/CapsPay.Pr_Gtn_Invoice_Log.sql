CREATE TABLE [CapsPay].[Pr_Gtn_Invoice_Log]
(
[Gtn_Invoice_Log_Id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Invoice_Group_Id] [bigint] NULL,
[Process_Type] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Process_Start_Time] [datetime] NULL,
[Updated_By] [int] NULL,
[Check_Print_Date] [Date] NULL,
[Approval_Status][tinyint] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Pr_Gtn_Invoice_Log] ADD CONSTRAINT [PK__Pr_Gtn_I__9C99DA204A2574E2] PRIMARY KEY CLUSTERED  ([Gtn_Invoice_Log_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX ix_Pr_Gtn_Invoice_Log_Invoice_Group_Id ON CapsPay.Pr_Gtn_Invoice_Log ( Invoice_Group_Id ASC )   INCLUDE ( Process_Start_Time , Process_Type)  ON [PRIMARY] 
GO
CREATE NONCLUSTERED INDEX ix_Pr_Gtn_Invoice_Log_Process_Start_Time ON CapsPay.Pr_Gtn_Invoice_Log ([Process_Start_Time]) ON [PRIMARY] 
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Pr_Gtn_Invoice_Log]
ON [CapsPay].[Pr_Gtn_Invoice_Log]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Pr_Gtn_Invoice_Log
    (
        Gtn_Invoice_Log_Id,
        Invoice_Group_Id,
        Process_Type,
        Process_Start_Time,
        Updated_By,
        Check_Print_Date,
        Approval_Status
    )
    SELECT dd.Gtn_Invoice_Log_Id,
           dd.Invoice_Group_Id,
           dd.Process_Type,
           dd.Process_Start_Time,
           dd.Updated_By,
           dd.Check_Print_Date,
           dd.Approval_Status
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Gtn_Invoice_Log_Id = dd.Gtn_Invoice_Log_Id
    WHERE (
              ISNULL(id.Invoice_Group_Id, 0) != ISNULL(dd.Invoice_Group_Id, 0)
              OR ISNULL(id.Process_Type, '') != ISNULL(dd.Process_Type, '')
              OR ISNULL(id.Process_Start_Time, '') != ISNULL(dd.Process_Start_Time, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Check_Print_Date, '') != ISNULL(dd.Check_Print_Date, '')
              OR ISNULL(id.Approval_Status, 0) != ISNULL(dd.Approval_Status, 0)
          );
END;

GO