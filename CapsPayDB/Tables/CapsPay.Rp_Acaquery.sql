CREATE TABLE [CapsPay].[Rp_Acaquery]
(
[First_Name] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Last_Name] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Gender] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Date_Of_Birth] [date] NULL,
[Zip] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Ssn] [varchar] (11) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Parent_Client_Name] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Occ_Description] [varchar] (128) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Union_Ind] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Phbp_Ind] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Wk_End_Date] [date] NULL,
[Actual_Work_Hours] [decimal] (9, 2) NULL,
[Rate_Units] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Pay_Units] [decimal] (9, 2) NULL,
[Work_Start_Date] [date] NULL,
[Work_End_Date] [date] NULL,
[Location] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Rp_Acaquery_Id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Rp_Acaquery] ADD CONSTRAINT [PK_Rp_Acaquery] PRIMARY KEY CLUSTERED  ([Rp_Acaquery_Id]) ON [PRIMARY]
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Rp_Acaquery]
ON [CapsPay].[Rp_Acaquery]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON 
    INSERT INTO Caps_Pay_Payroll_History.HIST.Rp_Acaquery
    (
        First_Name,
        Last_Name,
        Gender,
        Date_Of_Birth,
        Zip,
        Ssn,
        Parent_Client_Name,
        Occ_Description,
        Union_Ind,
        Phbp_Ind,
        Wk_End_Date,
        Actual_Work_Hours,
        Rate_Units,
        Pay_Units,
        Work_Start_Date,
        Work_End_Date,
        Location,
        Rp_Acaquery_Id
    )
    SELECT dd.First_Name,
           dd.Last_Name,
           dd.Gender,
           dd.Date_Of_Birth,
           dd.Zip,
           dd.Ssn,
           dd.Parent_Client_Name,
           dd.Occ_Description,
           dd.Union_Ind,
           dd.Phbp_Ind,
           dd.Wk_End_Date,
           dd.Actual_Work_Hours,
           dd.Rate_Units,
           dd.Pay_Units,
           dd.Work_Start_Date,
           dd.Work_End_Date,
           dd.Location,
           dd.Rp_Acaquery_Id
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Rp_Acaquery_Id = dd.Rp_Acaquery_Id
    WHERE (
              ISNULL(id.First_Name, '') != ISNULL(dd.First_Name, '')
              OR ISNULL(id.Last_Name, '') != ISNULL(dd.Last_Name, '')
              OR ISNULL(id.Gender, '') != ISNULL(dd.Gender, '')
              OR ISNULL(id.Date_Of_Birth, '') != ISNULL(dd.Date_Of_Birth, '')
              OR ISNULL(id.Zip, '') != ISNULL(dd.Zip, '')
              OR ISNULL(id.Ssn, '') != ISNULL(dd.Ssn, '')
              OR ISNULL(id.Parent_Client_Name, '') != ISNULL(dd.Parent_Client_Name, '')
              OR ISNULL(id.Occ_Description, '') != ISNULL(dd.Occ_Description, '')
              OR ISNULL(id.Union_Ind, '') != ISNULL(dd.Union_Ind, '')
              OR ISNULL(id.Phbp_Ind, '') != ISNULL(dd.Phbp_Ind, '')
              OR ISNULL(id.Wk_End_Date, '') != ISNULL(dd.Wk_End_Date, '')
              OR ISNULL(id.Actual_Work_Hours, 0) != ISNULL(dd.Actual_Work_Hours, 0)
              OR ISNULL(id.Rate_Units, '') != ISNULL(dd.Rate_Units, '')
              OR ISNULL(id.Pay_Units, 0) != ISNULL(dd.Pay_Units, 0)
              OR ISNULL(id.Work_Start_Date, '') != ISNULL(dd.Work_Start_Date, '')
              OR ISNULL(id.Work_End_Date, '') != ISNULL(dd.Work_End_Date, '')
              OR ISNULL(id.Location, '') != ISNULL(dd.Location, '')
          );
END;
GO