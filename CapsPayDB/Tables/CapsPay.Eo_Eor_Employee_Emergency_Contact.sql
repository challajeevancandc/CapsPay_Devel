CREATE TABLE [CapsPay].[Eo_Eor_Employee_Emergency_Contact]
(
[Eor_Employee_Emergency_Contact_Id] [bigint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Eor_Employee_Id] [int] NULL,
[Emergency_Contact_Name] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Addr_Line_1] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Addr_Line_2] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[City] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[State] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Zip] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Country] [varchar] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Home_Phone] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Day_Phone] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Mobile_Phone] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Relationship] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Eo_Eor_Employee_Emergency_Contact_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Eo_Eor_Employee_Emergency_Contact_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Last_Payroll_Input_Id] [bigint] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Eo_Eor_Employee_Emergency_Contact] PRIMARY KEY CLUSTERED
(
	[Eor_Employee_Emergency_Contact_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Eo_Eor_Employee_Emergency_Contact])
--)
--GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_Emergency_Contact] WITH NOCHECK ADD CONSTRAINT [FK_Eo_Eor_Employee_Emergency_Contact_Eor_Employee_Eo_Eor_Employee] FOREIGN KEY ([Eor_Employee_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee] ([Eor_Employee_Id])
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Emergency_Contact_Eor_Employee_Id_Is_Deleted] ON [CapsPay].[Eo_Eor_Employee_Emergency_Contact] ([Eor_Employee_Id], [Is_Deleted]) ON [PRIMARY]
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Eo_Eor_Employee_Emergency_Contact]
ON [CapsPay].[Eo_Eor_Employee_Emergency_Contact]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON 
    INSERT INTO Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Emergency_Contact
    (
        Eor_Employee_Emergency_Contact_Id,
        Eor_Employee_Id,
        Addr_Line_1,
        Addr_Line_2,
        City,
        State,
        Zip,
        Country,
        Home_Phone,
        Day_Phone,
        Mobile_Phone,
        Relationship,
        Is_Deleted,
        Update_Count,
        Created_On,
        Updated_On,
        Updated_By,
        Emergency_Contact_Name,
        Last_Payroll_Input_Id
    )
    SELECT dd.Eor_Employee_Emergency_Contact_Id,
           dd.Eor_Employee_Id,
           dd.Addr_Line_1,
           dd.Addr_Line_2,
           dd.City,
           dd.State,
           dd.Zip,
           dd.Country,
           dd.Home_Phone,
           dd.Day_Phone,
           dd.Mobile_Phone,
           dd.Relationship,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Created_On,
           dd.Updated_On,
           dd.Updated_By,
           dd.Emergency_Contact_Name,
           dd.Last_Payroll_Input_Id
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Eor_Employee_Emergency_Contact_Id = dd.Eor_Employee_Emergency_Contact_Id
    WHERE (
              ISNULL(id.Eor_Employee_Id, 0) != ISNULL(dd.Eor_Employee_Id, 0)
              OR ISNULL(id.Addr_Line_1, '') != ISNULL(dd.Addr_Line_1, '')
              OR ISNULL(id.Addr_Line_2, '') != ISNULL(dd.Addr_Line_2, '')
              OR ISNULL(id.City, '') != ISNULL(dd.City, '')
              OR ISNULL(id.State, '') != ISNULL(dd.State, '')
              OR ISNULL(id.Zip, '') != ISNULL(dd.Zip, '')
              OR ISNULL(id.Country, '') != ISNULL(dd.Country, '')
              OR ISNULL(id.Home_Phone, '') != ISNULL(dd.Home_Phone, '')
              OR ISNULL(id.Day_Phone, '') != ISNULL(dd.Day_Phone, '')
              OR ISNULL(id.Mobile_Phone, '') != ISNULL(dd.Mobile_Phone, '')
              OR ISNULL(id.Relationship, '') != ISNULL(dd.Relationship, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Emergency_Contact_Name, '') != ISNULL(dd.Emergency_Contact_Name, '')
              OR ISNULL(id.Last_Payroll_Input_Id, 0) != ISNULL(dd.Last_Payroll_Input_Id, 0)
          );
END;

GO
