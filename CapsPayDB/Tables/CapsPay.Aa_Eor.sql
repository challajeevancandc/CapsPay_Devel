CREATE TABLE [CapsPay].[Aa_Eor]
(
[Eor_Id] [tinyint] NOT NULL IDENTITY(4, 1) NOT FOR REPLICATION,
[Corp_Code] [varchar] (8) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Corp_Name] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Mastertax_Code] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Dba_Name] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Fed_Id] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Sui_Id] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Accountmate_Db] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Addr_Line_1] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Addr_Line_2] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[City] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[State] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Zip] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Country] [varchar] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Last_Invoice_Num] [bigint] NULL,
[Max_Pmt_Amt] [decimal] (18, 2) NULL,
[Logo_Path] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Export_Path] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Employer_Number] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Force_Sui_On_Res] [bit] NULL CONSTRAINT [DF_Aa_Eor_Is_Force_Sui_On_Res] DEFAULT ((0)),
[Is_Active] [bit] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Legal_Name] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Aa_Eor] PRIMARY KEY CLUSTERED 
(
	[Eor_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Aa_Eor] )
--)
--GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Aa_Eor]
ON [CapsPay].[Aa_Eor]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Caps_Pay_Payroll_History.HIST.Aa_Eor
    (
        Eor_Id,
        Corp_Code,
        Corp_Name,
        Mastertax_Code,
        Dba_Name,
        Fed_Id,
        Sui_Id,
        Accountmate_Db,
        Addr_Line_1,
        Addr_Line_2,
        City,
        State,
        Zip,
        Country,
        Last_Invoice_Num,
        Max_Pmt_Amt,
        Logo_Path,
        Export_Path,
        Employer_Number,
        Is_Force_Sui_On_Res,
        Is_Active,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By,
        Legal_Name
    )
    SELECT dd.Eor_Id,
           dd.Corp_Code,
           dd.Corp_Name,
           dd.Mastertax_Code,
           dd.Dba_Name,
           dd.Fed_Id,
           dd.Sui_Id,
           dd.Accountmate_Db,
           dd.Addr_Line_1,
           dd.Addr_Line_2,
           dd.City,
           dd.State,
           dd.Zip,
           dd.Country,
           dd.Last_Invoice_Num,
           dd.Max_Pmt_Amt,
           dd.Logo_Path,
           dd.Export_Path,
           dd.Employer_Number,
           dd.Is_Force_Sui_On_Res,
           dd.Is_Active,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By,
           dd.Legal_Name
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Eor_Id = dd.Eor_Id
    WHERE (
              ISNULL(id.Corp_Code, '') != ISNULL(dd.Corp_Code, '')
              OR ISNULL(id.Corp_Name, '') != ISNULL(dd.Corp_Name, '')
              OR ISNULL(id.Mastertax_Code, '') != ISNULL(dd.Mastertax_Code, '')
              OR ISNULL(id.Dba_Name, '') != ISNULL(dd.Dba_Name, '')
              OR ISNULL(id.Fed_Id, '') != ISNULL(dd.Fed_Id, '')
              OR ISNULL(id.Sui_Id, '') != ISNULL(dd.Sui_Id, '')
              OR ISNULL(id.Accountmate_Db, '') != ISNULL(dd.Accountmate_Db, '')
              OR ISNULL(id.Addr_Line_1, '') != ISNULL(dd.Addr_Line_1, '')
              OR ISNULL(id.Addr_Line_2, '') != ISNULL(dd.Addr_Line_2, '')
              OR ISNULL(id.City, '') != ISNULL(dd.City, '')
              OR ISNULL(id.State, '') != ISNULL(dd.State, '')
              OR ISNULL(id.Zip, '') != ISNULL(dd.Zip, '')
              OR ISNULL(id.Country, '') != ISNULL(dd.Country, '')
              OR ISNULL(id.Last_Invoice_Num, 0) != ISNULL(dd.Last_Invoice_Num, 0)
              OR ISNULL(id.Max_Pmt_Amt, 0) != ISNULL(dd.Max_Pmt_Amt, 0)
              OR ISNULL(id.Logo_Path, '') != ISNULL(dd.Logo_Path, '')
              OR ISNULL(id.Export_Path, '') != ISNULL(dd.Export_Path, '')
              OR ISNULL(id.Employer_Number, '') != ISNULL(dd.Employer_Number, '')
              OR ISNULL(id.Is_Force_Sui_On_Res, 0) != ISNULL(dd.Is_Force_Sui_On_Res, 0)
              OR ISNULL(id.Is_Active, 0) != ISNULL(dd.Is_Active, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Legal_Name, '') != ISNULL(dd.Legal_Name, '')
          );
END;
GO
