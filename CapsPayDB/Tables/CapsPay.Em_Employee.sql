CREATE TABLE [CapsPay].[Em_Employee]
(
[Employee_Id] [int] NOT NULL IDENTITY(819933, 1) NOT FOR REPLICATION,
[Client_Id] [int] NULL,
[Last_Name] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[First_Name] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Ssn] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Wcomp_Type_Code] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Am_Employee_Num] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Email] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Suta_State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Corp_Ind] [bit] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Eor_Employee_Id] [int] ,
[Source] [VARCHAR](50) NULL,
[Is_Draft] [BIT] NULL CONSTRAINT [DF_Em_Employee_Is_Draft] DEFAULT(0)
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Em_Employee] PRIMARY KEY CLUSTERED
(
	[Employee_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Em_Employee])
--)
--GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Em_Employee]
ON [CapsPay].[Em_Employee]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Caps_Pay_Payroll_History.HIST.Em_Employee
    (
        Employee_Id,
        Client_Id,
        Last_Name,
        First_Name,
        Ssn,
        Wcomp_Type_Code,
        Am_Employee_Num,
        Email,
        Suta_State,
        Is_Corp_Ind,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By,
        Eor_Employee_Id,
        Source,
        Is_Draft
    )
    SELECT dd.Employee_Id,
           dd.Client_Id,
           dd.Last_Name,
           dd.First_Name,
           dd.Ssn,
           dd.Wcomp_Type_Code,
           dd.Am_Employee_Num,
           dd.Email,
           dd.Suta_State,
           dd.Is_Corp_Ind,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By,
           dd.Eor_Employee_Id,
           dd.Source,
           dd.Is_Draft
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Employee_Id = dd.Employee_Id
    WHERE (
              ISNULL(id.Client_Id, 0) != ISNULL(dd.Client_Id, 0)
              OR ISNULL(id.Last_Name, '') != ISNULL(dd.Last_Name, '')
              OR ISNULL(id.First_Name, '') != ISNULL(dd.First_Name, '')
              OR ISNULL(id.Ssn, '') != ISNULL(dd.Ssn, '')
              OR ISNULL(id.Wcomp_Type_Code, '') != ISNULL(dd.Wcomp_Type_Code, '')
              OR ISNULL(id.Am_Employee_Num, '') != ISNULL(dd.Am_Employee_Num, '')
              OR ISNULL(id.Email, '') != ISNULL(dd.Email, '')
              OR ISNULL(id.Suta_State, '') != ISNULL(dd.Suta_State, '')
              OR ISNULL(id.Is_Corp_Ind, 0) != ISNULL(dd.Is_Corp_Ind, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Eor_Employee_Id, 0) != ISNULL(dd.Eor_Employee_Id, 0)
              OR ISNULL(id.Source, '') != ISNULL(dd.Source, '')
              OR ISNULL(id.Is_Draft, 0) != ISNULL(dd.Is_Draft, 0)
          );
END;
GO
CREATE NONCLUSTERED INDEX [IX_Em_Employee_Client_Id_Eor_Employee_Id] ON [CapsPay].[Em_Employee] ([Client_Id], [Eor_Employee_Id]) INCLUDE ([Employee_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Employee_Client_Id_Is_Deleted] ON [CapsPay].[Em_Employee] ([Client_Id], [Is_Deleted]) INCLUDE ([Last_Name], [Ssn], [Suta_State], [Update_Count], [Updated_By], [Updated_On], [Am_Employee_Num], [Email], [Employee_Id], [Eor_Employee_Id], [First_Name], [Is_Corp_Ind]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Employee_Client_Id_Last_Name_Ssn_Am_Employee_Num_Is_Deleted] ON [CapsPay].[Em_Employee] ([Client_Id], [Last_Name], [Ssn], [Am_Employee_Num], [Is_Deleted]) INCLUDE ([Employee_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Employee_Eor_Employee_Id] ON [CapsPay].[Em_Employee] ([Eor_Employee_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Employee_Is_Deleted_Eor_Employee_Id] ON [CapsPay].[Em_Employee] ([Is_Deleted],[Eor_Employee_Id]) INCLUDE ([Last_Name], [First_Name], [Ssn], [Client_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Employee_Is_Deleted_Is_Corp_Ind_Eor_Employee_Id] ON [CapsPay].[Em_Employee] ([Is_Deleted], [Is_Corp_Ind], [Eor_Employee_Id]) INCLUDE ([Client_Id], [Employee_Id], [First_Name], [Last_Name], [Ssn]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Employee_Is_Deleted_Last_Name_First_Name] ON [CapsPay].[Em_Employee] ([Is_Deleted], [Last_Name], [First_Name]) INCLUDE ([Ssn], [Employee_Id], [Eor_Employee_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Employee_Is_Deleted_Updated_By] ON [CapsPay].[Em_Employee] ([Is_Deleted], [Updated_By]) INCLUDE ([Wcomp_Type_Code], [Is_Corp_Ind], [Last_Name], [Ssn], [Suta_State], [Update_Count], [Updated_On], [Am_Employee_Num], [Client_Id], [Email], [Employee_Id], [Eor_Employee_Id], [First_Name]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Employee_Ssn_Is_Deleted] ON [CapsPay].[Em_Employee] ([Ssn], [Is_Deleted]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Employee_Eor_Employee_Id_Is_Deleted] ON [CapsPay].[Em_Employee] ([Eor_Employee_Id], [Is_Deleted]) INCLUDE ([Ssn], [Last_Name], [first_name], [am_employee_num], [update_count], [updated_by], [updated_on], [source]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Employee_Is_Deleted] ON [CapsPay].[Em_Employee] ([Is_Deleted]) INCLUDE ([Last_Name],[First_Name],[Ssn],[Eor_Employee_Id],[Is_Draft])
GO
CREATE NONCLUSTERED INDEX [IX_Em_Employee_Client_Id_Is_Deleted_Eor_Employee_Id] ON [CapsPay].[Em_Employee] ([Client_Id], [Is_Deleted],[Eor_Employee_Id]) INCLUDE ([Last_Name], [First_Name], [Ssn])
GO
CREATE NONCLUSTERED INDEX [IX_Em_Employee_Client_Id_Ssn_Is_Deleted] ON [CapsPay].[Em_Employee] ([Client_Id], [Is_Deleted], [Ssn]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Em_Employee] WITH NOCHECK ADD CONSTRAINT [FK_Em_Employee_Client_Id_Cl_Client] FOREIGN KEY ([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
ALTER TABLE [CapsPay].[Em_Employee] WITH NOCHECK ADD CONSTRAINT [FK_Em_Employee_Eor_Employee_Id_Eo_Eor_Employee] FOREIGN KEY ([Eor_Employee_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee] ([Eor_Employee_Id])
GO
