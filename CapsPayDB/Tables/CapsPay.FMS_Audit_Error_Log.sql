CREATE TABLE [CapsPay].[Fms_Audit_Error_Log]
          (
             [fms_audit_id]  [SMALLINT] IDENTITY(1, 1) NOT NULL,
             [check_number]  [VARCHAR](20) NULL,
             [error_message] [VARCHAR](1000) NULL,
             [is_deleted]    [BIT] NULL,
             [updated_on]    [DATETIME] NULL,
             CONSTRAINT [PK_FMS_Audit_Error_Log] PRIMARY KEY CLUSTERED ( [fms_audit_id] ASC )WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS =
             ON) ON [PRIMARY]
          )
        ON [PRIMARY] 