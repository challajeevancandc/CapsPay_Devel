CREATE TABLE [CapsPay].[Ax_Office]
(
[Office_Id] [tinyint] NOT NULL IDENTITY(11, 1) NOT FOR REPLICATION,
[Process_Center_Name] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Addr_Line_1] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Addr_Line_2] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Addr_City] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Addr_State] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Addr_Zip] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Addr_Country] [varchar] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Office_Abrev] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Phone] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Fax] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Virtual_Office] [bit] NULL,
[Mail_Server] [varchar] (60) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Check_Memo] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Ax_Office] PRIMARY KEY CLUSTERED 
(
	[Office_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Ax_Office] )
--)
--GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Ax_Office]
ON [CapsPay].[Ax_Office]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Ax_Office
    (
        Office_Id,
        Process_Center_Name,
        Addr_Line_1,
        Addr_Line_2,
        Addr_City,
        Addr_State,
        Addr_Zip,
        Addr_Country,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By,
        Office_Abrev,
        Phone,
        Fax,
        Is_Virtual_Office,
        Mail_Server,
        Check_Memo
    )
    SELECT dd.Office_Id,
           dd.Process_Center_Name,
           dd.Addr_Line_1,
           dd.Addr_Line_2,
           dd.Addr_City,
           dd.Addr_State,
           dd.Addr_Zip,
           dd.Addr_Country,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By,
           dd.Office_Abrev,
           dd.Phone,
           dd.Fax,
           dd.Is_Virtual_Office,
           dd.Mail_Server,
           dd.Check_Memo
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Office_Id = dd.Office_Id
    WHERE (
              ISNULL(id.Process_Center_Name, '') != ISNULL(dd.Process_Center_Name, '')
              OR ISNULL(id.Addr_Line_1, '') != ISNULL(dd.Addr_Line_1, '')
              OR ISNULL(id.Addr_Line_2, '') != ISNULL(dd.Addr_Line_2, '')
              OR ISNULL(id.Addr_City, '') != ISNULL(dd.Addr_City, '')
              OR ISNULL(id.Addr_State, '') != ISNULL(dd.Addr_State, '')
              OR ISNULL(id.Addr_Zip, '') != ISNULL(dd.Addr_Zip, '')
              OR ISNULL(id.Addr_Country, '') != ISNULL(dd.Addr_Country, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Office_Abrev, '') != ISNULL(dd.Office_Abrev, '')
              OR ISNULL(id.Phone, '') != ISNULL(dd.Phone, '')
              OR ISNULL(id.Fax, '') != ISNULL(dd.Fax, '')
              OR ISNULL(id.Is_Virtual_Office, 0) != ISNULL(dd.Is_Virtual_Office, 0)
              OR ISNULL(id.Mail_Server, '') != ISNULL(dd.Mail_Server, '')
              OR ISNULL(id.Check_Memo, '') != ISNULL(dd.Check_Memo, '')
              
          );
END;
GO