CREATE TABLE [CapsPay].[Pr_Vendor]
(
[Pr_Vendor_Id] [int] NOT NULL IDENTITY(37981, 1) NOT FOR REPLICATION,
[Eor_Id] [tinyint] NULL,
[Am_Vendor_No] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Vendor_Name] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Addr_Line_1] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Addr_Line_2] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[City] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[State] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Zip] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Country] [varchar] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Active] [bit] NULL CONSTRAINT [DF_Pr_Vendor_Is_Active] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Pr_Vendor_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Pr_Vendor_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Type] [varchar] (20) NULL,
[Paygroup] [varchar] (20) NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Pr_Vendor] PRIMARY KEY CLUSTERED
(
	[Pr_Vendor_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Pr_Vendor])
--)
--GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Pr_Vendor]
ON [CapsPay].[Pr_Vendor]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Pr_Vendor
    (
        Pr_Vendor_Id,
        Eor_Id,
        Am_Vendor_No,
        Vendor_Name,
        Addr_Line_1,
        Addr_Line_2,
        City,
        State,
        Zip,
        Country,
        Is_Active,
        Created_On,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By,
        Type,
        Paygroup
    )
    SELECT dd.Pr_Vendor_Id,
           dd.Eor_Id,
           dd.Am_Vendor_No,
           dd.Vendor_Name,
           dd.Addr_Line_1,
           dd.Addr_Line_2,
           dd.City,
           dd.State,
           dd.Zip,
           dd.Country,
           dd.Is_Active,
           dd.Created_On,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By,
           dd.Type,
           dd.Paygroup
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Pr_Vendor_Id = dd.Pr_Vendor_Id
    WHERE (
              ISNULL(id.Eor_Id, 0) != ISNULL(dd.Eor_Id, 0)
              OR ISNULL(id.Am_Vendor_No, '') != ISNULL(dd.Am_Vendor_No, '')
              OR ISNULL(id.Vendor_Name, '') != ISNULL(dd.Vendor_Name, '')
              OR ISNULL(id.Addr_Line_1, '') != ISNULL(dd.Addr_Line_1, '')
              OR ISNULL(id.Addr_Line_2, '') != ISNULL(dd.Addr_Line_2, '')
              OR ISNULL(id.City, '') != ISNULL(dd.City, '')
              OR ISNULL(id.State, '') != ISNULL(dd.State, '')
              OR ISNULL(id.Zip, '') != ISNULL(dd.Zip, '')
              OR ISNULL(id.Country, '') != ISNULL(dd.Country, '')
              OR ISNULL(id.Is_Active, 0) != ISNULL(dd.Is_Active, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Type, '') != ISNULL(dd.Type, '')
              OR ISNULL(id.Paygroup, '') != ISNULL(dd.Paygroup, '')
          );
END;
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Vendor_Created_On] ON [CapsPay].[Pr_Vendor] ([Created_On]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Vendor_Eor_Id_Am_Vendor_No] ON [CapsPay].[Pr_Vendor] ([Eor_Id], [Am_Vendor_No]) INCLUDE ([Addr_Line_1], [Addr_Line_2], [City], [Country], [Is_Active], [Is_Deleted], [State], [Update_Count], [Updated_By], [Updated_On], [Vendor_Name], [Zip]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Vendor_Eor_Id_Is_Active_Is_Deleted] ON [CapsPay].[Pr_Vendor] ([Eor_Id], [Is_Active], [Is_Deleted]) INCLUDE ([Addr_Line_1], [Addr_Line_2], [Am_Vendor_No], [City], [Country], [Pr_Vendor_Id], [State], [Update_Count], [Updated_By], [Updated_On], [Vendor_Name], [Zip]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Vendor_State] ON [CapsPay].[Pr_Vendor] ([State]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Vendor_Updated_On] ON [CapsPay].[Pr_Vendor] ([Updated_On]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Pr_Vendor] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Vendor_Eor_Id_Aa_Eor] FOREIGN KEY ([Eor_Id]) REFERENCES [CapsPay].[Aa_Eor] ([Eor_Id])
GO
