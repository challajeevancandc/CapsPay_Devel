CREATE TABLE [CapsPay].[Rp_Report_Audit_Error]
(
[Report_Audit_Error_Id] [int] NOT NULL IDENTITY(10588, 1) NOT FOR REPLICATION,
[Report_Audit_Id] [int] NULL,
[Err_Msg] [varchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Rp_Report_Audit_Error] ADD CONSTRAINT [PK_Rp_Report_Audit_Error] PRIMARY KEY CLUSTERED  ([Report_Audit_Error_Id]) ON [PRIMARY]
GO
