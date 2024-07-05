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
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Cl_Client_Billing_Contact]
ON [CapsPay].[Cl_Client_Billing_Contact]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Cl_Client_Billing_Contact
    (
        Client_Billing_Contact_Id,
        Client_Id,
        Addr_Type,
        Addr_Line_1,
        Addr_Line_2,
        City,
        State,
        Zip,
        Country,
        Contact_Title,
        Contact_First_Name,
        Contact_Last_Name,
        Phone1,
        Phone2,
        Fax,
        Email,
        Production_Company,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By,
        Am_Customer_Num,
        WORKSITE_EMPLOYER,
        Check_Addr_Line_1,
        Check_Addr_Line_2,
        Check_City,
        Check_State,
        Check_Zip,
        Check_Country,
        Is_Cpas,
        Is_Lajit,
        Is_Caps_Pay,
        Is_ETC,
        Is_Production_Incentives,
        Is_Labor_Relations,
        Is_Commercial_Freelancers,
        Is_Executives,
        Is_Finance,
        Is_Film_Commissioners_Office,
        Is_Production_Accountants,
        Is_Sales,
        Is_Receive_AR_Communications,
        Is_Worksite,
        Is_Staffing
    )
    SELECT dd.Client_Billing_Contact_Id,
           dd.Client_Id,
           dd.Addr_Type,
           dd.Addr_Line_1,
           dd.Addr_Line_2,
           dd.City,
           dd.State,
           dd.Zip,
           dd.Country,
           dd.Contact_Title,
           dd.Contact_First_Name,
           dd.Contact_Last_Name,
           dd.Phone1,
           dd.Phone2,
           dd.Fax,
           dd.Email,
           dd.Production_Company,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By,
           dd.Am_Customer_Num,
           dd.WORKSITE_EMPLOYER,
           dd.Check_Addr_Line_1,
           dd.Check_Addr_Line_2,
           dd.Check_City,
           dd.Check_State,
           dd.Check_Zip,
           dd.Check_Country,
           dd.Is_Cpas,
           dd.Is_Lajit,
           dd.Is_Caps_Pay,
           dd.Is_ETC,
           dd.Is_Production_Incentives,
           dd.Is_Labor_Relations,
           dd.Is_Commercial_Freelancers,
           dd.Is_Executives,
           dd.Is_Finance,
           dd.Is_Film_Commissioners_Office,
           dd.Is_Production_Accountants,
           dd.Is_Sales,
           dd.Is_Receive_AR_Communications,
           dd.Is_Worksite,
           dd.Is_Staffing
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Client_Billing_Contact_Id = dd.Client_Billing_Contact_Id
    WHERE (
              ISNULL(id.Client_Id, 0) != ISNULL(dd.Client_Id, 0)
              OR ISNULL(id.Addr_Type, '') != ISNULL(dd.Addr_Type, '')
              OR ISNULL(id.Addr_Line_1, '') != ISNULL(dd.Addr_Line_1, '')
              OR ISNULL(id.Addr_Line_2, '') != ISNULL(dd.Addr_Line_2, '')
              OR ISNULL(id.City, '') != ISNULL(dd.City, '')
              OR ISNULL(id.State, '') != ISNULL(dd.State, '')
              OR ISNULL(id.Zip, '') != ISNULL(dd.Zip, '')
              OR ISNULL(id.Country, '') != ISNULL(dd.Country, '')
              OR ISNULL(id.Contact_Title, '') != ISNULL(dd.Contact_Title, '')
              OR ISNULL(id.Contact_First_Name, '') != ISNULL(dd.Contact_First_Name, '')
              OR ISNULL(id.Contact_Last_Name, '') != ISNULL(dd.Contact_Last_Name, '')
              OR ISNULL(id.Phone1, '') != ISNULL(dd.Phone1, '')
              OR ISNULL(id.Phone2, '') != ISNULL(dd.Phone2, '')
              OR ISNULL(id.Fax, '') != ISNULL(dd.Fax, '')
              OR ISNULL(id.Email, '') != ISNULL(dd.Email, '')
              OR ISNULL(id.Production_Company, '') != ISNULL(dd.Production_Company, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Am_Customer_Num, '') != ISNULL(dd.Am_Customer_Num, '')
              OR ISNULL(id.WORKSITE_EMPLOYER, '') != ISNULL(dd.WORKSITE_EMPLOYER, '')
              OR ISNULL(id.Check_Addr_Line_1, '') != ISNULL(dd.Check_Addr_Line_1, '')
              OR ISNULL(id.Check_Addr_Line_2, '') != ISNULL(dd.Check_Addr_Line_2, '')
              OR ISNULL(id.Check_City, '') != ISNULL(dd.Check_City, '')
              OR ISNULL(id.Check_State, '') != ISNULL(dd.Check_State, '')
              OR ISNULL(id.Check_Zip, '') != ISNULL(dd.Check_Zip, '')
              OR ISNULL(id.Check_Country, '') != ISNULL(dd.Check_Country, '')
              OR ISNULL(id.Is_Cpas, 0) != ISNULL(dd.Is_Cpas, 0)
              OR ISNULL(id.Is_Lajit, 0) != ISNULL(dd.Is_Lajit, 0)
              OR ISNULL(id.Is_Caps_Pay, 0) != ISNULL(dd.Is_Caps_Pay, 0)
              OR ISNULL(id.Is_ETC, 0) != ISNULL(dd.Is_ETC, 0)
              OR ISNULL(id.Is_Production_Incentives, 0) != ISNULL(dd.Is_Production_Incentives, 0)
              OR ISNULL(id.Is_Labor_Relations, 0) != ISNULL(dd.Is_Labor_Relations, 0)
              OR ISNULL(id.Is_Commercial_Freelancers, 0) != ISNULL(dd.Is_Commercial_Freelancers, 0)
              OR ISNULL(id.Is_Executives, 0) != ISNULL(dd.Is_Executives, 0)
              OR ISNULL(id.Is_Finance, 0) != ISNULL(dd.Is_Finance, 0)
              OR ISNULL(id.Is_Film_Commissioners_Office, 0) != ISNULL(dd.Is_Film_Commissioners_Office, 0)
              OR ISNULL(id.Is_Production_Accountants, 0) != ISNULL(dd.Is_Production_Accountants, 0)
              OR ISNULL(id.Is_Sales, 0) != ISNULL(dd.Is_Sales, 0)
              OR ISNULL(id.Is_Receive_AR_Communications, 0) != ISNULL(dd.Is_Receive_AR_Communications, 0)
              OR ISNULL(id.Is_Worksite, 0) != ISNULL(dd.Is_Worksite, 0)
              OR ISNULL(id.Is_Staffing, 0) != ISNULL(dd.Is_Staffing, 0)
          );
END;

GO