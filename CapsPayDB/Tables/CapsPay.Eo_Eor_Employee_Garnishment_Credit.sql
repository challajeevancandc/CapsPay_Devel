CREATE TABLE [CapsPay].[Eo_Eor_Employee_Garnishment_Credit]
(
[Eor_Employee_Garnishment_Credit_Id] [int] NOT NULL IDENTITY(638, 1) NOT FOR REPLICATION,
[Eor_Employee_Garnishment_Id] [int] NULL,
[Invoice_Group_Id] [bigint] NULL,
[Timecard_Deduction_Id] [bigint] NULL,
[Amount] [decimal] (18, 2) NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Eo_Eor_Employee_Garnishment_Credit_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Eo_Eor_Employee_Garnishment_Credit_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Pay_Sheet_Id] [bigint] NULL,
[Eor_Employee_Id] [int] NULL,
[Garnishment_Type_Id] [tinyint] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Eo_Eor_Employee_Garnishment_Credit] PRIMARY KEY CLUSTERED 
(
	[Eor_Employee_Garnishment_Credit_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Eo_Eor_Employee_Garnishment_Credit] )
--)
--GO
--ALTER TABLE [CapsPay].[Eo_Eor_Employee_Garnishment_Credit] ADD CONSTRAINT [PK_Eo_Eor_Employee_Garnishment_Credit] PRIMARY KEY CLUSTERED  ([Eor_Employee_Garnishment_Credit_Id]) ON [PRIMARY]
--GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_Garnishment_Credit] WITH NOCHECK ADD CONSTRAINT [FK_Eo_Eor_Employee_Garnishment_Credit_Eor_Employee_Garnishment_Id_Eo_Eor_Employee_Garnishment] FOREIGN KEY ([Eor_Employee_Garnishment_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee_Garnishment] ([Eor_Employee_Garnishment_Id])
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_Garnishment_Credit] WITH NOCHECK ADD CONSTRAINT [FK_Eo_Eor_Employee_Garnishment_Credit_Invoice_Group_Id_Pr_Invoice_Group] FOREIGN KEY ([Invoice_Group_Id]) REFERENCES [CapsPay].[Pr_Invoice_Group] ([Invoice_Group_Id])
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_Garnishment_Credit] WITH NOCHECK ADD CONSTRAINT [FK_Eo_Eor_Employee_Garnishment_Credit_Timecard_Deduction_Id_Tc_Timecard_Deduction] FOREIGN KEY ([Timecard_Deduction_Id]) REFERENCES [CapsPay].[Tc_Timecard_Deduction] ([Timecard_Deduction_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Eo_Eor_Employee_Garnishment_Credit]
ON [CapsPay].[Eo_Eor_Employee_Garnishment_Credit]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Garnishment_Credit
    (
        Eor_Employee_Garnishment_Credit_Id,
        Eor_Employee_Garnishment_Id,
        Invoice_Group_Id,
        Timecard_Deduction_Id,
        Amount,
        Is_Deleted,
        Update_Count,
        Created_On,
        Updated_On,
        Updated_By,
        Pay_Sheet_Id,
        Eor_Employee_Id,
        Garnishment_Type_Id
    )
    SELECT dd.Eor_Employee_Garnishment_Credit_Id,
           dd.Eor_Employee_Garnishment_Id,
           dd.Invoice_Group_Id,
           dd.Timecard_Deduction_Id,
           dd.Amount,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Created_On,
           dd.Updated_On,
           dd.Updated_By,
           dd.Pay_Sheet_Id,
           dd.Eor_Employee_Id,
           dd.Garnishment_Type_Id
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Eor_Employee_Garnishment_Credit_Id = dd.Eor_Employee_Garnishment_Credit_Id
    WHERE (
              ISNULL(id.Eor_Employee_Garnishment_Id, 0) != ISNULL(dd.Eor_Employee_Garnishment_Id, 0)
              OR ISNULL(id.Invoice_Group_Id, 0) != ISNULL(dd.Invoice_Group_Id, 0)
              OR ISNULL(id.Timecard_Deduction_Id, 0) != ISNULL(dd.Timecard_Deduction_Id, 0)
              OR ISNULL(id.Amount, 0) != ISNULL(dd.Amount, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Pay_Sheet_Id, 0) != ISNULL(dd.Pay_Sheet_Id, 0)
              OR ISNULL(id.Eor_Employee_Id, 0) != ISNULL(dd.Eor_Employee_Id, 0)
              OR ISNULL(id.Garnishment_Type_Id, 0) != ISNULL(dd.Garnishment_Type_Id, 0)
          );
END;

GO