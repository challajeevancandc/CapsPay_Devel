CREATE TABLE [CapsPay].[Eo_Eor_Employee_Address]
(
[Eor_Employee_Address_Id] [bigint] NOT NULL IDENTITY(1830916, 1) NOT FOR REPLICATION,
[Eor_Employee_Id] [int] NULL,
[Effective_Date] [datetime] NULL,
[Addr_Type] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Addr_Line_1] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Addr_Line_2] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[City] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Zip] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Country] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_Eo_Eor_Employee_Address_Country] DEFAULT ('US'),
[Phone] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Addr_Geocode] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Municipality_Code] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[School_District_Code] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Transit_District_Code] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Mailing_Active] [bit] NULL CONSTRAINT [DF_Eo_Eor_Employee_Address_Is_Mailing_Active] DEFAULT ((0)),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Eo_Eor_Employee_Address_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Eo_Eor_Employee_Address_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Is_Latest] [bit] NULL CONSTRAINT [DF__eo_eor_em__Is_La__01F739F4] DEFAULT ((1)),
[Last_Payroll_Input_Id] [bigint] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Eo_Eor_Employee_Address] PRIMARY KEY CLUSTERED 
(
	[Eor_Employee_Address_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Eo_Eor_Employee_Address] )
--)
--GO
CREATE NONCLUSTERED INDEX ix_Eo_Eor_Employee_Address_Is_Deleted ON CapsPay.Eo_Eor_Employee_Address ( Is_Deleted ASC )   INCLUDE ( Country , Eor_Employee_Id , State)  ON [PRIMARY] 
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Address_Addr_Type_Is_Deleted_Is_Latest] ON [CapsPay].[Eo_Eor_Employee_Address] (  Addr_Type ASC  , Is_Deleted ASC  , Is_Latest ASC  ) INCLUDE ([Eor_Employee_Id], [Addr_Line_1], [Addr_Line_2], [City], [State], [Zip], [Country]) WITH (  PAD_INDEX = OFF ,FILLFACTOR = 90   ,SORT_IN_TEMPDB = ON , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = OFF , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  ) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Address_Is_Mailing_Active] ON [CapsPay].[Eo_Eor_Employee_Address] (  Is_Mailing_Active ASC  )   INCLUDE ( Addr_Line_1 , Addr_Line_2 , City , Country , State , Zip )  WITH (  PAD_INDEX = OFF ,FILLFACTOR = 90   ,SORT_IN_TEMPDB = ON , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = OFF , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  ) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_eo_eor_employee_address_addr_type_country_is_deleted] ON [CapsPay].[Eo_Eor_Employee_Address] ([Addr_Type], [Country], [Is_Deleted]) INCLUDE ([Eor_Employee_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Address_Addr_Type_Is_Deleted_Eor_Employee_Id_Addr_Geocode] ON [CapsPay].[Eo_Eor_Employee_Address] ([Addr_Type], [Is_Deleted], [Eor_Employee_Id], [Addr_Geocode]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Address_Addr_Type_Is_Deleted_Is_Latest_Effective_Date] ON [CapsPay].[Eo_Eor_Employee_Address] ([Addr_Type], [Is_Deleted], [Is_Latest], [Effective_Date]) INCLUDE ([Addr_Line_1], [Addr_Line_2], [City], [Eor_Employee_Id], [State], [Zip]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Address_Addr_Type_State_Is_Deleted_Is_Latest_City] ON [CapsPay].[Eo_Eor_Employee_Address] ([Addr_Type], [State], [Is_Deleted], [Is_Latest], [City]) INCLUDE ([Eor_Employee_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Address_Eor_Employee_Id_Addr_Type] ON [CapsPay].[Eo_Eor_Employee_Address] ([Eor_Employee_Id], [Addr_Type]) INCLUDE ([Addr_Geocode], [Addr_Line_1], [Addr_Line_2], [City], [Country], [Effective_Date], [Is_Deleted], [Is_Latest], [Is_Mailing_Active], [Municipality_Code], [School_District_Code], [State], [Transit_District_Code], [Update_Count], [Updated_By], [Updated_On], [Zip]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [ix_eo_eor_employee_address_eor_employee_id_is_deleted_is_latest] ON [CapsPay].[Eo_Eor_Employee_Address] ([Eor_Employee_Id], [Is_Deleted], [Is_Latest]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Address_State] ON [CapsPay].[Eo_Eor_Employee_Address] ([State]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Address_State_Is_Deleted] ON [CapsPay].[Eo_Eor_Employee_Address] ([State], [Is_Deleted]) INCLUDE ([Eor_Employee_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Address_Addr_Type_Country_Is_Latest] ON [CapsPay].[Eo_Eor_Employee_Address] ([Addr_Type], [Country], [Is_Latest]) INCLUDE ([Eor_Employee_Id])
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Address_Addr_Type_Is_Latest] ON [CapsPay].[Eo_Eor_Employee_Address] ([Addr_Type], [Is_Latest]) INCLUDE ([Eor_Employee_Id], [Addr_Line_1], [Addr_Line_2], [City], [State], [Zip], [Country])
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_Address] WITH NOCHECK ADD CONSTRAINT [FK_Eo_Eor_Employee_Address_Eor_Employee_Id_Eo_Eor_Employee] FOREIGN KEY ([Eor_Employee_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee] ([Eor_Employee_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Eo_Eor_Employee_Address]
ON [CapsPay].[Eo_Eor_Employee_Address]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Address
    (
        Eor_Employee_Address_Id,
        Eor_Employee_Id,
        Effective_Date,
        Addr_Type,
        Addr_Line_1,
        Addr_Line_2,
        City,
        State,
        Zip,
        Country,
        Phone,
        Addr_Geocode,
        Municipality_Code,
        School_District_Code,
        Transit_District_Code,
        Is_Mailing_Active,
        Is_Deleted,
        Update_Count,
        Created_On,
        Updated_On,
        Updated_By,
        Is_Latest,
        Last_Payroll_Input_Id
    )
    SELECT dd.Eor_Employee_Address_Id,
           dd.Eor_Employee_Id,
           dd.Effective_Date,
           dd.Addr_Type,
           dd.Addr_Line_1,
           dd.Addr_Line_2,
           dd.City,
           dd.State,
           dd.Zip,
           dd.Country,
           dd.Phone,
           dd.Addr_Geocode,
           dd.Municipality_Code,
           dd.School_District_Code,
           dd.Transit_District_Code,
           dd.Is_Mailing_Active,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Created_On,
           dd.Updated_On,
           dd.Updated_By,
           dd.Is_Latest,
           dd.Last_Payroll_Input_Id
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Eor_Employee_Address_Id = dd.Eor_Employee_Address_Id
    WHERE (
              ISNULL(id.Eor_Employee_Id, 0) != ISNULL(dd.Eor_Employee_Id, 0)
              OR ISNULL(id.Effective_Date, '') != ISNULL(dd.Effective_Date, '')
              OR ISNULL(id.Addr_Type, '') != ISNULL(dd.Addr_Type, '')
              OR ISNULL(id.Addr_Line_1, '') != ISNULL(dd.Addr_Line_1, '')
              OR ISNULL(id.Addr_Line_2, '') != ISNULL(dd.Addr_Line_2, '')
              OR ISNULL(id.City, '') != ISNULL(dd.City, '')
              OR ISNULL(id.State, '') != ISNULL(dd.State, '')
              OR ISNULL(id.Zip, '') != ISNULL(dd.Zip, '')
              OR ISNULL(id.Country, '') != ISNULL(dd.Country, '')
              OR ISNULL(id.Phone, '') != ISNULL(dd.Phone, '')
              OR ISNULL(id.Addr_Geocode, '') != ISNULL(dd.Addr_Geocode, '')
              OR ISNULL(id.Municipality_Code, '') != ISNULL(dd.Municipality_Code, '')
              OR ISNULL(id.School_District_Code, '') != ISNULL(dd.School_District_Code, '')
              OR ISNULL(id.Transit_District_Code, '') != ISNULL(dd.Transit_District_Code, '')
              OR ISNULL(id.Is_Mailing_Active, 0) != ISNULL(dd.Is_Mailing_Active, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Is_Latest, 0) != ISNULL(dd.Is_Latest, 0)
              OR ISNULL(id.Last_Payroll_Input_Id, 0) != ISNULL(dd.Last_Payroll_Input_Id, 0)
          );
END;

GO