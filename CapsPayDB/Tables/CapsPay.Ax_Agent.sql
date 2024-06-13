CREATE TABLE [CapsPay].[Ax_Agent]
(
[Agent_Id] [int] NOT NULL IDENTITY(4427, 1) NOT FOR REPLICATION,
[Agent_Num] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Agent_Name] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Addr_Line_1] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Addr_Line_2] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[City] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[State] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Zip] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Country] [varchar] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Phone1] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Phone2] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Fax] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Email] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Active] [bit] NULL CONSTRAINT [DF_Ax_Agent_Is_Active] DEFAULT ((1)),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Ax_Agent_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Ax_Agent_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Ax_Agent] PRIMARY KEY CLUSTERED 
(
	[Agent_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Ax_Agent] )
--)
--GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Ax_Agent]
ON [CapsPay].[Ax_Agent]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Ax_Agent
    (
        Agent_Id,
        Agent_Num,
        Agent_Name,
        Addr_Line_1,
        Addr_Line_2,
        City,
        State,
        Zip,
        Country,
        Phone1,
        Phone2,
        Fax,
        Email,
        Is_Active,
        Is_Deleted,
        Update_Count,
        Created_On,
        Updated_On,
        Updated_By
    )
    SELECT dd.Agent_Id,
           dd.Agent_Num,
           dd.Agent_Name,
           dd.Addr_Line_1,
           dd.Addr_Line_2,
           dd.City,
           dd.State,
           dd.Zip,
           dd.Country,
           dd.Phone1,
           dd.Phone2,
           dd.Fax,
           dd.Email,
           dd.Is_Active,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Created_On,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Agent_Id = dd.Agent_Id
    WHERE (
              ISNULL(id.Agent_Num, '') != ISNULL(dd.Agent_Num, '')
              OR ISNULL(id.Agent_Name, '') != ISNULL(dd.Agent_Name, '')
              OR ISNULL(id.Addr_Line_1, '') != ISNULL(dd.Addr_Line_1, '')
              OR ISNULL(id.Addr_Line_2, '') != ISNULL(dd.Addr_Line_2, '')
              OR ISNULL(id.City, '') != ISNULL(dd.City, '')
              OR ISNULL(id.State, '') != ISNULL(dd.State, '')
              OR ISNULL(id.Zip, '') != ISNULL(dd.Zip, '')
              OR ISNULL(id.Country, '') != ISNULL(dd.Country, '')
              OR ISNULL(id.Phone1, '') != ISNULL(dd.Phone1, '')
              OR ISNULL(id.Phone2, '') != ISNULL(dd.Phone2, '')
              OR ISNULL(id.Fax, '') != ISNULL(dd.Fax, '')
              OR ISNULL(id.Email, '') != ISNULL(dd.Email, '')
              OR ISNULL(id.Is_Active, 0) != ISNULL(dd.Is_Active, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
             
          );
END;
GO