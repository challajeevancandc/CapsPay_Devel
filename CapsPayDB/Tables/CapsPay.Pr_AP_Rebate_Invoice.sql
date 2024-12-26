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
