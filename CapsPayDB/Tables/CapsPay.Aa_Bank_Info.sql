SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO
 
CREATE TABLE [CapsPay].[Aa_Bank_Info](
	[Bank_Info_Id] [int] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
	[Bank_No] [varchar](10) NULL,
	[Bank_Name] [varchar](50) NULL,
	[Bank_Route] [varchar](9) NOT NULL,
	[ACH_Route] [varchar](9) NULL,
	[Branch_No] [varchar](10) NULL,
	[Addr_Line_1] [varchar](50) NULL,
	[Addr_Line_2] [varchar](50) NULL,
	[City] [varchar](50) NULL,
	[State] [varchar](15) NULL,
	[Zip] [varchar](10) NULL,
	[Country] [varchar](25) NULL,
	[Phone] [varchar](20) NULL,
	[FAX] [varchar](20) NULL,
	[e-mail] [varchar](100) NULL,
	[Contact_Name] [varchar](50) NULL,
	[Contact_Department] [varchar](30) NULL,
	[Description] [varchar](50) NULL,
	[Status] [varchar](2) NULL,
	[Is_Deleted] [bit] NULL,
	[Created_On] [datetime] NULL,
	[Created_By] [int] NULL,
	[Updated_On] [datetime] NULL,
	[Updated_By] [int] NULL,
	[Update_Count] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Aa_Bank_Info] PRIMARY KEY CLUSTERED 
(
	[Bank_Info_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Aa_Bank_Info] )
--)
--GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Aa_Bank_Info]
ON [CapsPay].[Aa_Bank_Info]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Aa_Bank_Info
    (
        Bank_Info_Id,
        Bank_No,
        Bank_Name,
        Bank_Route,
        ACH_Route,
        Branch_No,
        Addr_Line_1,
        Addr_Line_2,
        City,
        State,
        Zip,
        Country,
        Phone,
        FAX,
        [e-mail],
        Contact_Name,
        Contact_Department,
        Description,
        Status,
        Is_Deleted,
        Created_On,
        Created_By,
        Updated_On,
        Updated_By,
        Update_Count
    )
    SELECT dd.Bank_Info_Id,
           dd.Bank_No,
           dd.Bank_Name,
           dd.Bank_Route,
           dd.ACH_Route,
           dd.Branch_No,
           dd.Addr_Line_1,
           dd.Addr_Line_2,
           dd.City,
           dd.State,
           dd.Zip,
           dd.Country,
           dd.Phone,
           dd.FAX,
           dd.[e-mail],
           dd.Contact_Name,
           dd.Contact_Department,
           dd.Description,
           dd.Status,
           dd.Is_Deleted,
           dd.Created_On,
           dd.Created_By,
           dd.Updated_On,
           dd.Updated_By,
           dd.Update_Count
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Bank_Info_Id = dd.Bank_Info_Id
    WHERE (
              ISNULL(id.Bank_No, '') != ISNULL(dd.Bank_No, '')
              OR ISNULL(id.Bank_Name, '') != ISNULL(dd.Bank_Name, '')
              OR ISNULL(id.Bank_Route, '') != ISNULL(dd.Bank_Route, '')
              OR ISNULL(id.ACH_Route, '') != ISNULL(dd.ACH_Route, '')
              OR ISNULL(id.Branch_No, '') != ISNULL(dd.Branch_No, '')
              OR ISNULL(id.Addr_Line_1, '') != ISNULL(dd.Addr_Line_1, '')
              OR ISNULL(id.Addr_Line_2, '') != ISNULL(dd.Addr_Line_2, '')
              OR ISNULL(id.City, '') != ISNULL(dd.City, '')
              OR ISNULL(id.State, '') != ISNULL(dd.State, '')
              OR ISNULL(id.Zip, '') != ISNULL(dd.Zip, '')
              OR ISNULL(id.Country, '') != ISNULL(dd.Country, '')
              OR ISNULL(id.Phone, '') != ISNULL(dd.Phone, '')
              OR ISNULL(id.FAX, '') != ISNULL(dd.FAX, '')
              OR ISNULL(id.[e-mail], '') != ISNULL(dd.[e-mail], '')
              OR ISNULL(id.Contact_Name, '') != ISNULL(dd.Contact_Name, '')
              OR ISNULL(id.Contact_Department, '') != ISNULL(dd.Contact_Department, '')
              OR ISNULL(id.Description, '') != ISNULL(dd.Description, '')
              OR ISNULL(id.Status, '') != ISNULL(dd.Status, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Created_By, 0) != ISNULL(dd.Created_By, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
          );
END;


