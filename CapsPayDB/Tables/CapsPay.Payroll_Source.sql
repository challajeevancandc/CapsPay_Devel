CREATE TABLE [CapsPay].[Payroll_Source](
	[Payroll_Source_Id] [TINYINT] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
	[Payroll_Source] [VARCHAR](200) NULL,
	[Package_Tracking_Id] [VARCHAR] (200) NULL
) ON [PRIMARY]

GO
  -- Constraints and Indexes

ALTER TABLE [CapsPay].[Payroll_Source] ADD CONSTRAINT [PK_Payroll_Source] PRIMARY KEY CLUSTERED  ([Payroll_Source_Id]) ON [PRIMARY]
GO