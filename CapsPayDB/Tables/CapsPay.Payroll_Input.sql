CREATE TABLE [CapsPay].[Payroll_Input](
	[Payroll_Input_Id] [bigint] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
	[Payroll_Input] [varchar](max) NULL,
	[Payroll_Input_Type] [varchar](100) NULL,
	[Payroll_Input_Source] [varchar](50) NULL,
	[Package_Tracking_Id] [VARCHAR] (200) NULL,
	[Is_Deleted] [bit] NULL,
	[Created_On] [datetime] NULL,
	[Created_by] [int] NULL,
	[Updated_On] [datetime] NULL,
	[Updated_By] [int] NULL,
	[Is_Errored] [bit] NOT NULL CONSTRAINT DF_Payroll_Input_Is_Errored DEFAULT ((0)),
	[Is_Processed] [bit] NOT NULL CONSTRAINT DF_Payroll_Input_Is_Processed DEFAULT ((0)),
	[Payroll_Input_Sent]  [varchar](MAX) NULL,
	[Child_Package_Tracking_Id] [varchar](200) NULL,

	Exception varchar(max) NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Payroll_Input] ADD CONSTRAINT [PK_Payroll_Input] PRIMARY KEY CLUSTERED  ([Payroll_Input_Id]) ON [PRIMARY]
GO
