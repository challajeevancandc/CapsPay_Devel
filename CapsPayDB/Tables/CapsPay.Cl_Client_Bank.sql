CREATE TABLE [CapsPay].[Cl_Client_Bank]
(
[Client_Name] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Am_Customer_Num] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Credit_Terms] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Bank_Route] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Bank_Acct] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Acct_Type] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Comments] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Client_Bank_Id] [bigint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Client_Id] [int] NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_cl_client_bank_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_cl_client_bank_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Limit_Amount] [decimal] (18, 2) NULL,
[Prenote_Status] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Prenote_Status_Date] [date] NULL,
[Bank_Name] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Active] [bit] NULL CONSTRAINT [DF_cl_client_bank_Is_Active] DEFAULT ((1)),
[Sequence] [int] NULL,
[restrict_bank_project_id] [INT] NULL CONSTRAINT [DF__Cl_Client__restr__4F02712A] DEFAULT (NULL)
--[Valid_From] [DATETIME2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [DATETIME2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Cl_Client_Bank] PRIMARY KEY CLUSTERED 
(
	[Client_Bank_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cl_Client_Bank] )
--)
--GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Bank_Client_Id_Is_Deleted_Is_Active_restrict_bank_project_id] ON [CapsPay].[Cl_Client_Bank] ([Client_Id], [Is_Deleted], [Is_Active], [restrict_bank_project_id]) INCLUDE ([Bank_Route], [Bank_Acct], [Acct_Type], [Comments], [Bank_Name], [Sequence]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Bank_Is_Deleted_Is_Active] ON [CapsPay].[Cl_Client_Bank] ([Is_Deleted], [Is_Active]) INCLUDE ([Client_Id], [Sequence], [restrict_bank_project_id]) ON [PRIMARY]
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Cl_Client_Bank]
ON [CapsPay].[Cl_Client_Bank]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Cl_Client_Bank
    (
        Client_Name,
        Am_Customer_Num,
        Credit_Terms,
        Bank_Route,
        Bank_Acct,
        Acct_Type,
        Comments,
        Client_Bank_Id,
        Client_Id,
        Is_Deleted,
        Update_Count,
        Created_On,
        Updated_On,
        Updated_By,
        Limit_Amount,
        Prenote_Status,
        Prenote_Status_Date,
        Bank_Name,
        Is_Active,
        Sequence,
        restrict_bank_project_id
    )
    SELECT dd.Client_Name,
           dd.Am_Customer_Num,
           dd.Credit_Terms,
           dd.Bank_Route,
           dd.Bank_Acct,
           dd.Acct_Type,
           dd.Comments,
           dd.Client_Bank_Id,
           dd.Client_Id,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Created_On,
           dd.Updated_On,
           dd.Updated_By,
           dd.Limit_Amount,
           dd.Prenote_Status,
           dd.Prenote_Status_Date,
           dd.Bank_Name,
           dd.Is_Active,
           dd.Sequence,
           dd.restrict_bank_project_id
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Client_Bank_Id = dd.Client_Bank_Id
    WHERE (
              ISNULL(id.Client_Name, '') != ISNULL(dd.Client_Name, '')
              OR ISNULL(id.Am_Customer_Num, '') != ISNULL(dd.Am_Customer_Num, '')
              OR ISNULL(id.Credit_Terms, '') != ISNULL(dd.Credit_Terms, '')
              OR ISNULL(id.Bank_Route, '') != ISNULL(dd.Bank_Route, '')
              OR ISNULL(id.Bank_Acct, '') != ISNULL(dd.Bank_Acct, '')
              OR ISNULL(id.Acct_Type, '') != ISNULL(dd.Acct_Type, '')
              OR ISNULL(id.Comments, '') != ISNULL(dd.Comments, '')
              OR ISNULL(id.Client_Id, 0) != ISNULL(dd.Client_Id, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Limit_Amount, 0) != ISNULL(dd.Limit_Amount, 0)
              OR ISNULL(id.Prenote_Status, '') != ISNULL(dd.Prenote_Status, '')
              OR ISNULL(id.Prenote_Status_Date, '') != ISNULL(dd.Prenote_Status_Date, '')
              OR ISNULL(id.Bank_Name, '') != ISNULL(dd.Bank_Name, '')
              OR ISNULL(id.Is_Active, 0) != ISNULL(dd.Is_Active, 0)
              OR ISNULL(id.Sequence, 0) != ISNULL(dd.Sequence, 0)
              OR ISNULL(id.restrict_bank_project_id, 0) != ISNULL(dd.restrict_bank_project_id, 0)
              
          );
END;
GO