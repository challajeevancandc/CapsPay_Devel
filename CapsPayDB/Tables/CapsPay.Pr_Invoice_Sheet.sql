CREATE TABLE [CapsPay].[Pr_Invoice_Sheet]
(
[Invoice_Sheet_Id] [int] NOT NULL IDENTITY(1960303, 1) NOT FOR REPLICATION,
[Invoice_Id] [bigint] NULL,
[Pay_Date] [date] NULL,
[Pay_Year] [int] NULL,
[Pay_Year_Month] [int] NULL,
[Project_Employee_Id] [int] NULL,
[Eor_Employee_Id] [int] NULL,
[Is_Error] [bit] NULL CONSTRAINT [DF_Pr_Invoice_Sheet_Is_Error] DEFAULT ((0)),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Pr_Invoice_Sheet_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Pr_Invoice_Sheet_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Pr_Invoice_Sheet] ADD CONSTRAINT [PK_Pr_Invoice_Sheet] PRIMARY KEY CLUSTERED  ([Invoice_Sheet_Id]) ON [PRIMARY]
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Pr_Invoice_Sheet]
ON [CapsPay].[Pr_Invoice_Sheet]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Pr_Invoice_Sheet
    (
        Invoice_Sheet_Id,
        Invoice_Id,
        Pay_Date,
        Pay_Year,
        Pay_Year_Month,
        Project_Employee_Id,
        Eor_Employee_Id,
        Is_Error,
        Is_Deleted,
        Update_Count,
        Created_On,
        Updated_On,
        Updated_By
    )
    SELECT dd.Invoice_Sheet_Id,
           dd.Invoice_Id,
           dd.Pay_Date,
           dd.Pay_Year,
           dd.Pay_Year_Month,
           dd.Project_Employee_Id,
           dd.Eor_Employee_Id,
           dd.Is_Error,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Created_On,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Invoice_Sheet_Id = dd.Invoice_Sheet_Id
    WHERE (
              ISNULL(id.Invoice_Id, 0) != ISNULL(dd.Invoice_Id, 0)
              OR ISNULL(id.Pay_Date, '') != ISNULL(dd.Pay_Date, '')
              OR ISNULL(id.Pay_Year, 0) != ISNULL(dd.Pay_Year, 0)
              OR ISNULL(id.Pay_Year_Month, 0) != ISNULL(dd.Pay_Year_Month, 0)
              OR ISNULL(id.Project_Employee_Id, 0) != ISNULL(dd.Project_Employee_Id, 0)
              OR ISNULL(id.Eor_Employee_Id, 0) != ISNULL(dd.Eor_Employee_Id, 0)
              OR ISNULL(id.Is_Error, 0) != ISNULL(dd.Is_Error, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Sheet_Eor_Employee_Id_Is_Deleted] ON [CapsPay].[Pr_Invoice_Sheet] ([Eor_Employee_Id], [Is_Deleted]) INCLUDE ([Invoice_Id], [Invoice_Sheet_Id], [Project_Employee_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Sheet_Eor_Employee_Id_Is_Deleted_Pay_Date] ON [CapsPay].[Pr_Invoice_Sheet] ([Eor_Employee_Id], [Is_Deleted], [Pay_Date]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Sheet_Invoice_Id_Is_Deleted] ON [CapsPay].[Pr_Invoice_Sheet] ([Invoice_Id], [Is_Deleted], [Eor_Employee_Id], [Pay_Date]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Sheet_Project_Employee_Id_Is_Deleted] ON [CapsPay].[Pr_Invoice_Sheet] ([Project_Employee_Id], [Is_Deleted]) INCLUDE ([Invoice_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Sheet_Is_Deleted] ON [CapsPay].[Pr_Invoice_Sheet] ([Is_Deleted]) INCLUDE ([Project_Employee_Id], [Invoice_Id], [Eor_Employee_Id]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Pr_Invoice_Sheet] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Invoice_Sheet_Eor_Employee_Id_Eo_Eor_Employee] FOREIGN KEY ([Eor_Employee_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee] ([Eor_Employee_Id])
GO
ALTER TABLE [CapsPay].[Pr_Invoice_Sheet] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Invoice_Sheet_Invoice_Id_Pr_Invoice] FOREIGN KEY ([Invoice_Id]) REFERENCES [CapsPay].[Pr_Invoice] ([Invoice_Id])
GO
ALTER TABLE [CapsPay].[Pr_Invoice_Sheet] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Invoice_Sheet_Project_Employee_Id_Em_Project_Employee] FOREIGN KEY ([Project_Employee_Id]) REFERENCES [CapsPay].[Em_Project_Employee] ([Project_Employee_Id])
GO
