CREATE TABLE [CapsPay].[Work_List_History]
(
[Work_List_History_Id] [bigint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Batch_Id] BIGINT NOT NULL,
[Is_Master_Filed] [bit] NULL,
[Master_Filed_Updated_By] [int] NULL,
[Master_Filed_Updated_On] [datetime] NULL,
[Is_Checked_Keyed] [bit] NULL,
[Checked_Keyed_Updated_By] [int] NULL,
[Checked_Keyed_Updated_On] [datetime] NULL,
[Is_Audit_Sent] [bit] NULL,
[Audit_Sent] [date] NULL,
[Audit_Sent_Updated_On] [datetime] NULL,
[Is_Followed_Up] [bit] NULL,
[Followed_Up] [date] NULL,
[Followed_Up_Updated_On] [datetime] NULL,
[Notes] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Notes_Updated_On] [datetime] NULL,
[Is_QC_QA] [bit] NULL,
[QC_QA_Updated_By] [int] NULL,
[QC_QA_Updated_On] [datetime] NULL,
[Is_Deleted] [bit] NULL,
[Created_On] DATETIME,
[Created_By] INT,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Is_Client_Approved] [bit] NULL,
[Client_Approved_On] [date] NULL,
[Client_Approved_Updated_On] [datetime] NULL,
[Audit_Sent_Time] [varchar] (10) NULL
) ON [PRIMARY]
GO

ALTER TABLE [CapsPay].[Work_List_History] ADD CONSTRAINT [PK_Work_List_History] PRIMARY KEY CLUSTERED  ([Work_List_History_Id]) ON [PRIMARY]
GO

CREATE INDEX IX_Work_List_History_Batch_Id ON CapsPay.Work_List_History(Batch_Id) INCLUDE(Is_Master_Filed,Master_Filed_Updated_By,Master_Filed_Updated_On,Is_Checked_Keyed,Checked_Keyed_Updated_By,Checked_Keyed_Updated_On,
Is_Audit_Sent,Audit_Sent,Audit_Sent_Updated_On,Is_Followed_Up,Followed_Up,Followed_Up_Updated_On,Notes,Notes_Updated_On,Is_QC_QA,QC_QA_Updated_By,QC_QA_Updated_On,Is_Deleted,Created_On,Created_By,Updated_On, Updated_By,
Is_Client_Approved,Client_Approved_On,Client_Approved_Updated_On, Audit_Sent_Time) ON [PRIMARY];
GO
