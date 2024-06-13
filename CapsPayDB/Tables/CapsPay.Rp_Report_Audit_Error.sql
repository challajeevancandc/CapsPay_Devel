CREATE TABLE [CapsPay].[Rp_Report_Audit_Error]
(
[Report_Audit_Error_Id] [int] NOT NULL IDENTITY(10588, 1) NOT FOR REPLICATION,
[Report_Audit_Id] [int] NULL,
[Err_Msg] [varchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Rp_Report_Audit_Error] ADD CONSTRAINT [PK_Rp_Report_Audit_Error] PRIMARY KEY CLUSTERED  ([Report_Audit_Error_Id]) ON [PRIMARY]
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Rp_Report_Audit_Error]
ON [CapsPay].[Rp_Report_Audit_Error]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON 
    INSERT INTO Caps_Pay_Payroll_History.HIST.Rp_Report_Audit_Error
    (
        Report_Audit_Error_Id,
        Report_Audit_Id,
        Err_Msg
    )
    SELECT dd.Report_Audit_Error_Id,
           dd.Report_Audit_Id,
           dd.Err_Msg
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Report_Audit_Error_Id = dd.Report_Audit_Error_Id
    WHERE (
              ISNULL(id.Report_Audit_Id, 0) != ISNULL(dd.Report_Audit_Id, 0)
              OR ISNULL(id.Err_Msg, '') != ISNULL(dd.Err_Msg, '')
          );
END;
GO