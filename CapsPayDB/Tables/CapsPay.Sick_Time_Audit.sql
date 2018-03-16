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
