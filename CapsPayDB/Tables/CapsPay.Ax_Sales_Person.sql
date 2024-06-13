CREATE TABLE [CapsPay].[Ax_Sales_Person]
(
[Sales_Person_Id] [smallint] NOT NULL IDENTITY(34, 1) NOT FOR REPLICATION,
[Salesperson_Code] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Sales_Person_Name] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Active] [bit] NULL CONSTRAINT [DF_ax_sales_person_Is_Active] DEFAULT ((0)),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_ax_sales_person_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_ax_sales_person_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [INT] NULL CONSTRAINT [DF_ax_sales_person_Updated_By] DEFAULT ((0))
--[Valid_From] [DATETIME2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [DATETIME2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Ax_Sales_Person] PRIMARY KEY CLUSTERED 
(
	[Sales_Person_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Ax_Sales_Person] )
--)
--GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Ax_Sales_Person]
ON [CapsPay].[Ax_Sales_Person]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Ax_Sales_Person
    (
        Sales_Person_Id,
        Salesperson_Code,
        Sales_Person_Name,
        Is_Active,
        Is_Deleted,
        Update_Count,
        Created_On,
        Updated_On,
        Updated_By
    )
    SELECT dd.Sales_Person_Id,
           dd.Salesperson_Code,
           dd.Sales_Person_Name,
           dd.Is_Active,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Created_On,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Sales_Person_Id = dd.Sales_Person_Id
    WHERE (
              ISNULL(id.Salesperson_Code, '') != ISNULL(dd.Salesperson_Code, '')
              OR ISNULL(id.Sales_Person_Name, '') != ISNULL(dd.Sales_Person_Name, '')
              OR ISNULL(id.Is_Active, 0) != ISNULL(dd.Is_Active, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
             
          );
END;
GO