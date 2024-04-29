CREATE TABLE [CapsPay].[Pr_Gtn_Invoice_Log]
(
[Gtn_Invoice_Log_Id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Invoice_Group_Id] [bigint] NULL,
[Process_Type] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Process_Start_Time] [datetime] NULL,
[Updated_By] [int] NULL,
[Check_Print_Date] [Date] NULL,
[Approval_Status][tinyint] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Pr_Gtn_Invoice_Log] ADD CONSTRAINT [PK__Pr_Gtn_I__9C99DA204A2574E2] PRIMARY KEY CLUSTERED  ([Gtn_Invoice_Log_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX ix_Pr_Gtn_Invoice_Log_Invoice_Group_Id ON CapsPay.Pr_Gtn_Invoice_Log ( Invoice_Group_Id ASC )   INCLUDE ( Process_Start_Time , Process_Type)  ON [PRIMARY] 
GO
CREATE NONCLUSTERED INDEX ix_Pr_Gtn_Invoice_Log_Process_Start_Time ON CapsPay.Pr_Gtn_Invoice_Log ([Process_Start_Time]) ON [PRIMARY] 
GO