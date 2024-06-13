CREATE TABLE [CapsPay].[Sick_Time_Audit]
(
[sick_time_audit_id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[invoice_groups] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[rerun_start_date] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[rerun_end_date] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[run_on] [datetime] NULL,
[run_by] [int] NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Sick_Time_Audit] ADD CONSTRAINT [PK_Sick_Time_Audit] PRIMARY KEY CLUSTERED  ([sick_time_audit_id]) ON [PRIMARY]
GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Sick_Time_Audit]
ON [CapsPay].[Sick_Time_Audit]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Sick_Time_Audit (sick_time_audit_id,
                                                               invoice_groups,
                                                               rerun_start_date,
                                                               rerun_end_date,
                                                               run_on,
                                                               run_by)
    SELECT      dd.sick_time_audit_id,
                dd.invoice_groups,
                dd.rerun_start_date,
                dd.rerun_end_date,
                dd.run_on,
                dd.run_by
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.sick_time_audit_id = dd.sick_time_audit_id
     WHERE      (   ISNULL(id.invoice_groups, '') != ISNULL(dd.invoice_groups, '')
               OR   ISNULL(id.rerun_start_date, '') != ISNULL(dd.rerun_start_date, '')
               OR   ISNULL(id.rerun_end_date, '') != ISNULL(dd.rerun_end_date, '')
               OR   ISNULL(id.run_on, '') != ISNULL(dd.run_on, '')
               OR   ISNULL(id.run_by, 0) != ISNULL(dd.run_by, 0));
END;

GO