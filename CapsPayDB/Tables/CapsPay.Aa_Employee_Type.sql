CREATE TABLE [CapsPay].[Aa_Employee_Type]
(
[Employee_Type_Id] [smallint] NOT NULL CONSTRAINT [DF_Aa_Employee_Type_Employee_Type_Id] DEFAULT ((0)),
[Employee_Type] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Exempt_Fwt] [bit] NULL CONSTRAINT [DF_Aa_Employee_Type_Is_Exempt_Fwt] DEFAULT ((0)),
[Is_Exempt_Swt] [bit] NULL CONSTRAINT [DF_Aa_Employee_Type_Is_Exempt_Swt] DEFAULT ((0)),
[Is_Exempt_Lwt] [bit] NULL CONSTRAINT [DF_Aa_Employee_Type_Is_Exempt_Lwt] DEFAULT ((0)),
[Is_Exempt_Fica] [bit] NULL CONSTRAINT [DF_Aa_Employee_Type_Is_Exempt_Fica] DEFAULT ((0)),
[Is_Exempt_Medi] [bit] NULL CONSTRAINT [DF_Aa_Employee_Type_Is_Exempt_Medi] DEFAULT ((0)),
[Is_Exempt_Futa] [bit] NULL CONSTRAINT [DF_Aa_Employee_Type_Is_Exempt_Futa] DEFAULT ((0)),
[Is_Exempt_Suta] [bit] NULL CONSTRAINT [DF_Aa_Employee_Type_Is_Exempt_Suta] DEFAULT ((0)),
[Is_Exempt_Sdi] [bit] NULL CONSTRAINT [DF_Aa_Employee_Type_Is_Exempt_Sdi] DEFAULT ((0)),
[Is_Symmetry_Nra] [bit] NULL CONSTRAINT [DF_Aa_Employee_Type_Is_Symmetry_Nra] DEFAULT ((0)),
[Is_Allow_Fed_W4_Override] [bit] NULL CONSTRAINT [DF_Aa_Employee_Type_Is_Allow_Fed_W4_Override] DEFAULT ((0)),
[Display_Order] [smallint] NULL CONSTRAINT [DF_Aa_Employee_Type_Display_Order] DEFAULT ((0)),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Aa_Employee_Type_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Aa_Employee_Type_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Aa_Employee_Type] PRIMARY KEY CLUSTERED 
(
	[Employee_Type_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Aa_Employee_Type] )
--)
--GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER CapsPay.utrig_Aa_Employee_Type
ON CapsPay.Aa_Employee_Type
AFTER UPDATE
AS
BEGIN
    INSERT INTO Caps_Pay_Payroll_History.HIST.Aa_Employee_Type
    (
        Employee_Type_Id,
        Employee_Type,
        Description,
        Is_Exempt_Fwt,
        Is_Exempt_Swt,
        Is_Exempt_Lwt,
        Is_Exempt_Fica,
        Is_Exempt_Medi,
        Is_Exempt_Futa,
        Is_Exempt_Suta,
        Is_Exempt_Sdi,
        Is_Symmetry_Nra,
        Is_Allow_Fed_W4_Override,
        Display_Order,
        Is_Deleted,
        Update_Count,
        Created_On,
        Updated_On,
        Updated_By,
        Valid_From,
        Valid_To
    )
    SELECT dd.Employee_Type_Id,
           dd.Employee_Type,
           dd.Description,
           dd.Is_Exempt_Fwt,
           dd.Is_Exempt_Swt,
           dd.Is_Exempt_Lwt,
           dd.Is_Exempt_Fica,
           dd.Is_Exempt_Medi,
           dd.Is_Exempt_Futa,
           dd.Is_Exempt_Suta,
           dd.Is_Exempt_Sdi,
           dd.Is_Symmetry_Nra,
           dd.Is_Allow_Fed_W4_Override,
           dd.Display_Order,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Created_On,
           dd.Updated_On,
           dd.Updated_By,
           dd.Valid_From,
           dd.Valid_To
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Employee_Type_Id = dd.Employee_Type_Id
    WHERE (
              ISNULL(id.Employee_Type, '') != ISNULL(dd.Employee_Type, '')
              OR ISNULL(id.Description, '') != ISNULL(dd.Description, '')
              OR ISNULL(id.Is_Exempt_Fwt, 0) != ISNULL(dd.Is_Exempt_Fwt, 0)
              OR ISNULL(id.Is_Exempt_Swt, 0) != ISNULL(dd.Is_Exempt_Swt, 0)
              OR ISNULL(id.Is_Exempt_Lwt, 0) != ISNULL(dd.Is_Exempt_Lwt, 0)
              OR ISNULL(id.Is_Exempt_Fica, 0) != ISNULL(dd.Is_Exempt_Fica, 0)
              OR ISNULL(id.Is_Exempt_Medi, 0) != ISNULL(dd.Is_Exempt_Medi, 0)
              OR ISNULL(id.Is_Exempt_Futa, 0) != ISNULL(dd.Is_Exempt_Futa, 0)
              OR ISNULL(id.Is_Exempt_Suta, 0) != ISNULL(dd.Is_Exempt_Suta, 0)
              OR ISNULL(id.Is_Exempt_Sdi, 0) != ISNULL(dd.Is_Exempt_Sdi, 0)
              OR ISNULL(id.Is_Symmetry_Nra, 0) != ISNULL(dd.Is_Symmetry_Nra, 0)
              OR ISNULL(id.Is_Allow_Fed_W4_Override, 0) != ISNULL(dd.Is_Allow_Fed_W4_Override, 0)
              OR ISNULL(id.Display_Order, 0) != ISNULL(dd.Display_Order, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Valid_From, '') != ISNULL(dd.Valid_From, '')
              OR ISNULL(id.Valid_To, '') != ISNULL(dd.Valid_To, '')
          );
END;
GO