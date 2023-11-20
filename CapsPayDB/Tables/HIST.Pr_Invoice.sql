CREATE TABLE [HIST].[Pr_Invoice]
(
[Invoice_Id] [bigint] NOT NULL,
[Invoice_Num] [bigint] NULL,
[Invoice_Group_Id] [bigint] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Payment_Due_On] [datetime] NULL,
[Is_Payment_On_Hold] [bit] NOT NULL,
[Credit_Terms] [varchar] (10),
[Invoice_Balance] [decimal] (18, 2) NOT NULL
)
ALTER TABLE [HIST].[Pr_Invoice] ADD CONSTRAINT [PK_Pr_Invoice_History] PRIMARY KEY CLUSTERED  ([Pr_Invoice_History_id]) ON [PRIMARY]
GO