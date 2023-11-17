CREATE TABLE [CapsPay].[Pr_Invoice_History]
(
[Pr_Invoice_History_id] [bigint] NOT NULL IDENTITY(159633, 1) NOT FOR REPLICATION,
[Invoice_Id] [bigint] NOT NULL,
[Invoice_Num] [bigint] NULL,
[Invoice_Group_Id] [bigint] NULL,
[Is_Deleted] [bit] NULL DEFAULT ((0)),
[Update_Count] [int] NULL DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL DEFAULT ((0)),
[Payment_Due_On] [datetime] NULL,
[Is_Payment_On_Hold] [bit] NOT NULL DEFAULT ((0)),
[Credit_Terms] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL DEFAULT (''),
[Invoice_Balance] [decimal] (18, 2) NOT NULL DEFAULT ((0))
)
ALTER TABLE [CapsPay].[Pr_Invoice_History] ADD CONSTRAINT [PK_Pr_Invoice_History] PRIMARY KEY CLUSTERED  ([Pr_Invoice_History_id]) ON [PRIMARY]
GO