CREATE TABLE [CapsPay].[Ps_Garnishment]
(
[Ps_Garnishment_Id] [tinyint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Pay_Sheet_Id] [bigint] NULL,
[Eor_Employee_Garnishment_Id] [int] NULL,
[Garnishment_Date] [date] NULL,
[Amount] [decimal] (18, 2) NULL,
[Amount_Calculated_On] [decimal] (18, 2) NULL,
[Is_Not_Taken] [bit] NULL CONSTRAINT [DF_Ps_Garnishment_Is_Not_Taken] DEFAULT ((0)),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Ps_Garnishment_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Ps_Garnishment_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Ps_Garnishment] ADD CONSTRAINT [PK_Ps_Garnishment] PRIMARY KEY CLUSTERED  ([Ps_Garnishment_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Ps_Garnishment] WITH NOCHECK ADD CONSTRAINT [FK_Ps_Garnishment_Eor_Employee_Garnishment_Id_Eo_Eor_Employee_Garnishment] FOREIGN KEY ([Eor_Employee_Garnishment_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee_Garnishment] ([Eor_Employee_Garnishment_Id])
GO
ALTER TABLE [CapsPay].[Ps_Garnishment] WITH NOCHECK ADD CONSTRAINT [FK_Ps_Garnishment_Pay_Sheet_Id_Ps_Pay_Sheet] FOREIGN KEY ([Pay_Sheet_Id]) REFERENCES [CapsPay].[Ps_Pay_Sheet] ([Pay_Sheet_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Ps_Garnishment]
ON [CapsPay].[Ps_Garnishment]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON 
    INSERT INTO Caps_Pay_Payroll_History.HIST.Ps_Garnishment
    (
        Ps_Garnishment_Id,
        Pay_Sheet_Id,
        Eor_Employee_Garnishment_Id,
        Garnishment_Date,
        Amount,
        Amount_Calculated_On,
        Is_Not_Taken,
        Is_Deleted,
        Update_Count,
        Created_On,
        Updated_On,
        Updated_By
    )
    SELECT dd.Ps_Garnishment_Id,
           dd.Pay_Sheet_Id,
           dd.Eor_Employee_Garnishment_Id,
           dd.Garnishment_Date,
           dd.Amount,
           dd.Amount_Calculated_On,
           dd.Is_Not_Taken,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Created_On,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Ps_Garnishment_Id = dd.Ps_Garnishment_Id
    WHERE (
              ISNULL(id.Pay_Sheet_Id, 0) != ISNULL(dd.Pay_Sheet_Id, 0)
              OR ISNULL(id.Eor_Employee_Garnishment_Id, 0) != ISNULL(dd.Eor_Employee_Garnishment_Id, 0)
              OR ISNULL(id.Garnishment_Date, '') != ISNULL(dd.Garnishment_Date, '')
              OR ISNULL(id.Amount, 0) != ISNULL(dd.Amount, 0)
              OR ISNULL(id.Amount_Calculated_On, 0) != ISNULL(dd.Amount_Calculated_On, 0)
              OR ISNULL(id.Is_Not_Taken, 0) != ISNULL(dd.Is_Not_Taken, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;
GO