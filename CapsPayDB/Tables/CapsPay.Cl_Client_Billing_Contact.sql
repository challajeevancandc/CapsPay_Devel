CREATE TABLE [CapsPay].[Cl_Client_Billing_Contact](
	[Client_Billing_Contact_Id] [int] IDENTITY(10037,1) NOT FOR REPLICATION NOT NULL,
	[Client_Id] [int] NULL,
	[Addr_Type] [varchar](10) NULL,
	[Addr_Line_1] [varchar](50) NULL,
	[Addr_Line_2] [varchar](50) NULL,
	[City] [varchar](50) NULL,
	[State] [varchar](15) NULL,
	[Zip] [varchar](10) NULL,
	[Country] [varchar](25) NULL,
	[Contact_Title] [varchar](30) NULL,
	[Contact_First_Name] [varchar](50) NULL,
	[Contact_Last_Name] [varchar](50) NULL,
	[Phone1] [varchar](20) NULL,
	[Phone2] [varchar](20) NULL,
	[Fax] [varchar](20) NULL,
	[Email] [varchar](1000) NULL,
	[Production_Company] [varchar](100) NULL,
	[Is_Deleted] [bit] NULL,
	[Update_Count] [int] NULL,
	[Updated_On] [datetime] NULL,
	[Updated_By] [int] NULL,
	[Am_Customer_Num] [varchar](10) NULL,
	[WORKSITE_EMPLOYER] [varchar](100) NULL,
	[Check_Addr_Line_1] [varchar](50) NULL,
	[Check_Addr_Line_2] [varchar](50) NULL,
	[Check_City] [varchar](50) NULL,
	[Check_State] [varchar](50) NULL,
	[Check_Zip] [varchar](10) NULL,
	[Check_Country] [varchar](50) NULL,
	[Is_Cpas] [bit] NOT NULL,
	[Is_Lajit] [bit] NOT NULL,
	[Is_Caps_Pay] [bit] NOT NULL,
	[Is_ETC] [bit] NOT NULL,
	[Is_Production_Incentives] [bit] NOT NULL,
	[Is_Labor_Relations] [bit] NOT NULL,
	[Is_Commercial_Freelancers] [bit] NOT NULL,
	[Is_Executives] [bit] NOT NULL,
	[Is_Finance] [bit] NOT NULL,
	[Is_Film_Commissioners_Office] [bit] NOT NULL,
	[Is_Production_Accountants] [bit] NOT NULL,
	[Is_Sales] [bit] NOT NULL,
	[Is_Receive_AR_Communications] [bit] NOT NULL,
	[StartTime] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
	[EndTime] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL,
 CONSTRAINT [PK_Cl_Client_Billing_Contact] PRIMARY KEY CLUSTERED 
(
	[Client_Billing_Contact_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	PERIOD FOR SYSTEM_TIME ([StartTime], [EndTime])
) ON [PRIMARY]
WITH
(
SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [Hist].[Cl_Client_Billing_Contact] )
)
GO

ALTER TABLE [CapsPay].[Cl_Client_Billing_Contact] ADD  CONSTRAINT [DF_Cl_Client_Billing_Contact_Is_Cpas]  DEFAULT ((0)) FOR [Is_Cpas]
GO

ALTER TABLE [CapsPay].[Cl_Client_Billing_Contact] ADD  CONSTRAINT [DF_Cl_Client_Billing_Contact_Is_Lajit]  DEFAULT ((0)) FOR [Is_Lajit]
GO

ALTER TABLE [CapsPay].[Cl_Client_Billing_Contact] ADD  CONSTRAINT [DF_Cl_Client_Billing_Contact_Is_Caps_Pay]  DEFAULT ((0)) FOR [Is_Caps_Pay]
GO

ALTER TABLE [CapsPay].[Cl_Client_Billing_Contact] ADD  CONSTRAINT [DF_Cl_Client_Billing_Contact_Is_ETC]  DEFAULT ((0)) FOR [Is_ETC]
GO

ALTER TABLE [CapsPay].[Cl_Client_Billing_Contact] ADD  CONSTRAINT [DF_Cl_Client_Billing_Contact_Is_Production_Incentives]  DEFAULT ((0)) FOR [Is_Production_Incentives]
GO

ALTER TABLE [CapsPay].[Cl_Client_Billing_Contact] ADD  CONSTRAINT [DF_Cl_Client_Billing_Contact_Is_Labor_Relations]  DEFAULT ((0)) FOR [Is_Labor_Relations]
GO

ALTER TABLE [CapsPay].[Cl_Client_Billing_Contact] ADD  CONSTRAINT [DF_Cl_Client_Billing_Contact_Is_Commercial_Freelancers]  DEFAULT ((0)) FOR [Is_Commercial_Freelancers]
GO

ALTER TABLE [CapsPay].[Cl_Client_Billing_Contact] ADD  CONSTRAINT [DF_Cl_Client_Billing_Contact_Is_Executives]  DEFAULT ((0)) FOR [Is_Executives]
GO

ALTER TABLE [CapsPay].[Cl_Client_Billing_Contact] ADD  CONSTRAINT [DF_Cl_Client_Billing_Contact_Is_Finance]  DEFAULT ((0)) FOR [Is_Finance]
GO

ALTER TABLE [CapsPay].[Cl_Client_Billing_Contact] ADD  CONSTRAINT [DF_Cl_Client_Billing_Contact_Is_Film_Commissioners_Office]  DEFAULT ((0)) FOR [Is_Film_Commissioners_Office]
GO

ALTER TABLE [CapsPay].[Cl_Client_Billing_Contact] ADD  CONSTRAINT [DF_Cl_Client_Billing_Contact_Is_Production_Accountants]  DEFAULT ((0)) FOR [Is_Production_Accountants]
GO

ALTER TABLE [CapsPay].[Cl_Client_Billing_Contact] ADD  CONSTRAINT [DF_Cl_Client_Billing_Contact_Is_Sales]  DEFAULT ((0)) FOR [Is_Sales]
GO

ALTER TABLE [CapsPay].[Cl_Client_Billing_Contact] ADD  CONSTRAINT [DF_Cl_Client_Billing_Contact_Is_Receive_AR_Communications]  DEFAULT ((0)) FOR [Is_Receive_AR_Communications]
GO

ALTER TABLE [CapsPay].[Cl_Client_Billing_Contact] ADD  DEFAULT (sysutcdatetime()) FOR [StartTime]
GO

ALTER TABLE [CapsPay].[Cl_Client_Billing_Contact] ADD  DEFAULT (CONVERT([datetime2],'9999-12-31 23:59:59.9999999')) FOR [EndTime]
GO

ALTER TABLE [CapsPay].[Cl_Client_Billing_Contact]  WITH NOCHECK ADD  CONSTRAINT [FK_Cl_Client_Billing_Contact_Client_Id_Cl_Client] FOREIGN KEY([Client_Id])
REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO

ALTER TABLE [CapsPay].[Cl_Client_Billing_Contact] CHECK CONSTRAINT [FK_Cl_Client_Billing_Contact_Client_Id_Cl_Client]
GO
