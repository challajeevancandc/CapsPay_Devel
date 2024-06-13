CREATE TABLE [CapsPay].[Pr_AP_Rebate_Invoice] (
Ap_Rebate_Invoice_Id [bigint] IDENTITY(1800,1) NOT FOR REPLICATION NOT NULL,
AP_Invoice_Id [bigint] NULL,
Eor_Id [tinyint] NULL,
CC_ProdCo [VARCHAR] (10) NULL,
Client_Id [int] NOT NULL,
AR_Date [date] NULL,
Pay_Code [VARCHAR] (50) NULL,
Is_Deleted [bit] NULL,
Created_By [int] NULL,
Created_On [datetime] NULL,
Updated_By [int] NULL,
Updated_On [datetime] NULL
);
GO
ALTER TABLE [CapsPay].[Pr_AP_Rebate_Invoice] ADD CONSTRAINT [PK_PR_AP_Rebate_Invoice] PRIMARY KEY CLUSTERED  ([Ap_Rebate_Invoice_Id]) ON [PRIMARY]
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Pr_AP_Rebate_Invoice]
ON [CapsPay].[Pr_AP_Rebate_Invoice]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Pr_AP_Rebate_Invoice
    (
        Ap_Rebate_Invoice_Id,
        AP_Invoice_Id,
        Eor_Id,
        CC_ProdCo,
        Client_Id,
        AR_Date,
        Pay_Code,
        Is_Deleted,
        Created_By,
        Created_On,
        Updated_By,
        Updated_On
    )
    SELECT dd.Ap_Rebate_Invoice_Id,
           dd.AP_Invoice_Id,
           dd.Eor_Id,
           dd.CC_ProdCo,
           dd.Client_Id,
           dd.AR_Date,
           dd.Pay_Code,
           dd.Is_Deleted,
           dd.Created_By,
           dd.Created_On,
           dd.Updated_By,
           dd.Updated_On
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Ap_Rebate_Invoice_Id = dd.Ap_Rebate_Invoice_Id
    WHERE (
              ISNULL(id.AP_Invoice_Id, 0) != ISNULL(dd.AP_Invoice_Id, 0)
              OR ISNULL(id.Eor_Id, 0) != ISNULL(dd.Eor_Id, 0)
              OR ISNULL(id.CC_ProdCo, '') != ISNULL(dd.CC_ProdCo, '')
              OR ISNULL(id.Client_Id, 0) != ISNULL(dd.Client_Id, 0)
              OR ISNULL(id.AR_Date, '') != ISNULL(dd.AR_Date, '')
              OR ISNULL(id.Pay_Code, '') != ISNULL(dd.Pay_Code, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Created_By, 0) != ISNULL(dd.Created_By, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
          );
END;
GO