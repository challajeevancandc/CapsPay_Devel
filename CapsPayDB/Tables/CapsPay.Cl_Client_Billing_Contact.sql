CREATE TABLE [CapsPay].[Cl_Client_Billing_Contact]
(
[Client_Billing_Contact_Id] [INT] NOT NULL IDENTITY(10037, 1) NOT FOR REPLICATION,
[Client_Id] [INT] NULL,
[Addr_Type] [VARCHAR] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Addr_Line_1] [VARCHAR] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Addr_Line_2] [VARCHAR] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[City] [VARCHAR] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[State] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Zip] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Country] [varchar] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Contact_Title] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Contact_First_Name] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Contact_Last_Name] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Phone1] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Phone2] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Fax] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Email] [varchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Production_Company] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Am_Customer_Num] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[WORKSITE_EMPLOYER] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Check_Addr_Line_1] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Check_Addr_Line_2] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Check_City] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Check_State] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Check_Zip] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Check_Country] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
Is_Cpas BIT NOT NULL CONSTRAINT DF_Cl_Client_Billing_Contact_Is_Cpas DEFAULT ((0)),
Is_Lajit BIT NOT NULL CONSTRAINT DF_Cl_Client_Billing_Contact_Is_Lajit DEFAULT ((0)),
Is_Caps_Pay BIT NOT NULL CONSTRAINT DF_Cl_Client_Billing_Contact_Is_Caps_Pay DEFAULT ((0)),
Is_ETC BIT NOT NULL CONSTRAINT DF_Cl_Client_Billing_Contact_Is_ETC DEFAULT ((0)),
Is_Production_Incentives BIT NOT NULL CONSTRAINT DF_Cl_Client_Billing_Contact_Is_Production_Incentives DEFAULT ((0)),
Is_Labor_Relations BIT NOT NULL CONSTRAINT DF_Cl_Client_Billing_Contact_Is_Labor_Relations DEFAULT ((0)),
Is_Commercial_Freelancers BIT NOT NULL CONSTRAINT DF_Cl_Client_Billing_Contact_Is_Commercial_Freelancers DEFAULT ((0)),
Is_Executives BIT NOT NULL CONSTRAINT DF_Cl_Client_Billing_Contact_Is_Executives DEFAULT ((0)),
Is_Finance BIT NOT NULL CONSTRAINT DF_Cl_Client_Billing_Contact_Is_Finance DEFAULT ((0)),
Is_Film_Commissioners_Office BIT NOT NULL CONSTRAINT DF_Cl_Client_Billing_Contact_Is_Film_Commissioners_Office DEFAULT ((0)),
Is_Production_Accountants BIT NOT NULL CONSTRAINT DF_Cl_Client_Billing_Contact_Is_Production_Accountants DEFAULT ((0)),
Is_Sales BIT NOT NULL CONSTRAINT DF_Cl_Client_Billing_Contact_Is_Sales DEFAULT ((0)),
Is_Receive_AR_Communications BIT NOT NULL CONSTRAINT DF_Cl_Client_Billing_Contact_Is_Receive_AR_Communications DEFAULT ((0)),
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL,
Is_Worksite BIT NOT NULL  CONSTRAINT DF_Cl_Client_Billing_Contact_Is_Worksite DEFAULT ((1)),
Is_Staffing BIT NOT NULL CONSTRAINT DF_Cl_Client_Billing_Contact_Is_Staffing DEFAULT ((0)),


 CONSTRAINT [PK_Cl_Client_Billing_Contact] PRIMARY KEY CLUSTERED 
(
	[Client_Billing_Contact_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cl_Client_Billing_Contact] )
--)
--GO
-- ALTER TABLE [CapsPay].[Cl_Client_Billing_Contact] ADD CONSTRAINT [PK_Cl_Client_Billing_Contact] PRIMARY KEY CLUSTERED  ([Client_Billing_Contact_Id]) ON [PRIMARY]
-- GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Billing_Contact_Addr_Type_Is_Deleted] ON [CapsPay].[Cl_Client_Billing_Contact] ([Addr_Type], [Is_Deleted]) INCLUDE ([Addr_Line_1], [Addr_Line_2], [City], [Client_Id], [Production_Company], [State], [Zip]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Billing_Contact_Client_Id_Is_Deleted] ON [CapsPay].[Cl_Client_Billing_Contact] ([Client_Id], [Is_Deleted]) INCLUDE ([Addr_Line_1], [Addr_Line_2], [City], [Contact_First_Name], [Contact_Last_Name], [Country], [Production_Company], [State], [Zip], [Addr_Type]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Billing_Contact_State] ON [CapsPay].[Cl_Client_Billing_Contact] ([State]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Billing_Contact_Is_Deleted] ON [CapsPay].[Cl_Client_Billing_Contact] ([Is_Deleted]) INCLUDE ([Email], [Addr_Line_1], [Addr_Type], [City], [Contact_Title], [Contact_First_Name], [Contact_Last_Name], [Client_Id], [Phone1], [Zip], [State]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cl_Client_Billing_Contact] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Client_Billing_Contact_Client_Id_Cl_Client] FOREIGN KEY ([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
