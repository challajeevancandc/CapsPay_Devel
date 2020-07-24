CREATE TABLE [CapsPay].[Work_List_History]
(
[Work_List_History_Id] [bigint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Batch_Id] BIGINT NOT NULL,
[Is_Master_Filed] [bit] NULL,
[Master_Filed_Updated_By] [int] NULL,
[Is_Checked_Keyed] [bit] NULL,
[Checked_Keyed_Updated_By] [int] NULL,
[Is_Audit_Sent] [bit] NULL,
[Audit_Sent] [date] NULL,
[Is_Followed_Up] [bit] NULL,
[Followed_Up] [date] NULL,
[Notes] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_QC_QA] [bit] NULL,
[QC_QA_Updated_By] [int] NULL,
[Is_Deleted] [bit] NULL,
[Created_On] DATETIME,
[Created_By] INT,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO

ALTER TABLE [CapsPay].[Work_List_History] ADD CONSTRAINT [PK_Work_List_History] PRIMARY KEY CLUSTERED  ([Work_List_History_Id]) ON [PRIMARY]
GO

CREATE INDEX IX_Work_List_History_Batch_Id ON CapsPay.Work_List_History(Batch_Id) INCLUDE(Is_Master_Filed,Master_Filed_Updated_By,Is_Checked_Keyed,Checked_Keyed_Updated_By,
Is_Audit_Sent,Audit_Sent,Is_Followed_Up,Followed_Up,Notes,Is_QC_QA,QC_QA_Updated_By,Is_Deleted,Created_On,Created_By,Updated_On, Updated_By) ON [PRIMARY];
GO
