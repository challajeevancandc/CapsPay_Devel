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
[Audit_Sent_Time] [varchar] (10) NULL,
[Has_Pay_Period] [BIT] NULL
) ON [PRIMARY]
GO

ALTER TABLE [CapsPay].[Work_List_History] ADD CONSTRAINT [PK_Work_List_History] PRIMARY KEY CLUSTERED  ([Work_List_History_Id]) ON [PRIMARY]
GO

CREATE INDEX IX_Work_List_History_Batch_Id ON CapsPay.Work_List_History(Batch_Id) INCLUDE(Is_Master_Filed,Master_Filed_Updated_By,Master_Filed_Updated_On,Is_Checked_Keyed,Checked_Keyed_Updated_By,Checked_Keyed_Updated_On,
Is_Audit_Sent,Audit_Sent,Audit_Sent_Updated_On,Is_Followed_Up,Followed_Up,Followed_Up_Updated_On,Notes,Notes_Updated_On,Is_QC_QA,QC_QA_Updated_By,QC_QA_Updated_On,Is_Deleted,Created_On,Created_By,Updated_On, Updated_By,
Is_Client_Approved,Client_Approved_On,Client_Approved_Updated_On, Audit_Sent_Time) ON [PRIMARY];
GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Work_List_History_Main_Table]
ON [CapsPay].[Work_List_History]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Work_List_History
    (
        Work_List_History_Id,
        Batch_Id,
        Is_Master_Filed,
        Master_Filed_Updated_By,
        Master_Filed_Updated_On,
        Is_Checked_Keyed,
        Checked_Keyed_Updated_By,
        Checked_Keyed_Updated_On,
        Is_Audit_Sent,
        Audit_Sent,
        Audit_Sent_Updated_On,
        Is_Followed_Up,
        Followed_Up,
        Followed_Up_Updated_On,
        Notes,
        Notes_Updated_On,
        Is_QC_QA,
        QC_QA_Updated_By,
        QC_QA_Updated_On,
        Is_Deleted,
        Created_On,
        Created_By,
        Updated_On,
        Updated_By,
        Is_Client_Approved,
        Client_Approved_On,
        Client_Approved_Updated_On,
        Audit_Sent_Time
    )
    SELECT dd.Work_List_History_Id,
           dd.Batch_Id,
           dd.Is_Master_Filed,
           dd.Master_Filed_Updated_By,
           dd.Master_Filed_Updated_On,
           dd.Is_Checked_Keyed,
           dd.Checked_Keyed_Updated_By,
           dd.Checked_Keyed_Updated_On,
           dd.Is_Audit_Sent,
           dd.Audit_Sent,
           dd.Audit_Sent_Updated_On,
           dd.Is_Followed_Up,
           dd.Followed_Up,
           dd.Followed_Up_Updated_On,
           dd.Notes,
           dd.Notes_Updated_On,
           dd.Is_QC_QA,
           dd.QC_QA_Updated_By,
           dd.QC_QA_Updated_On,
           dd.Is_Deleted,
           dd.Created_On,
           dd.Created_By,
           dd.Updated_On,
           dd.Updated_By,
           dd.Is_Client_Approved,
           dd.Client_Approved_On,
           dd.Client_Approved_Updated_On,
           dd.Audit_Sent_Time
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Work_List_History_Id = dd.Work_List_History_Id
    WHERE (
              ISNULL(id.Batch_Id, 0) != ISNULL(dd.Batch_Id, 0)
              OR ISNULL(id.Is_Master_Filed, 0) != ISNULL(dd.Is_Master_Filed, 0)
              OR ISNULL(id.Master_Filed_Updated_By, 0) != ISNULL(dd.Master_Filed_Updated_By, 0)
              OR ISNULL(id.Master_Filed_Updated_On, '') != ISNULL(dd.Master_Filed_Updated_On, '')
              OR ISNULL(id.Is_Checked_Keyed, 0) != ISNULL(dd.Is_Checked_Keyed, 0)
              OR ISNULL(id.Checked_Keyed_Updated_By, 0) != ISNULL(dd.Checked_Keyed_Updated_By, 0)
              OR ISNULL(id.Checked_Keyed_Updated_On, '') != ISNULL(dd.Checked_Keyed_Updated_On, '')
              OR ISNULL(id.Is_Audit_Sent, 0) != ISNULL(dd.Is_Audit_Sent, 0)
              OR ISNULL(id.Audit_Sent, '') != ISNULL(dd.Audit_Sent, '')
              OR ISNULL(id.Audit_Sent_Updated_On, '') != ISNULL(dd.Audit_Sent_Updated_On, '')
              OR ISNULL(id.Is_Followed_Up, 0) != ISNULL(dd.Is_Followed_Up, 0)
              OR ISNULL(id.Followed_Up, '') != ISNULL(dd.Followed_Up, '')
              OR ISNULL(id.Followed_Up_Updated_On, '') != ISNULL(dd.Followed_Up_Updated_On, '')
              OR ISNULL(id.Notes, '') != ISNULL(dd.Notes, '')
              OR ISNULL(id.Notes_Updated_On, '') != ISNULL(dd.Notes_Updated_On, '')
              OR ISNULL(id.Is_QC_QA, 0) != ISNULL(dd.Is_QC_QA, 0)
              OR ISNULL(id.QC_QA_Updated_By, 0) != ISNULL(dd.QC_QA_Updated_By, 0)
              OR ISNULL(id.QC_QA_Updated_On, '') != ISNULL(dd.QC_QA_Updated_On, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Created_By, 0) != ISNULL(dd.Created_By, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Is_Client_Approved, 0) != ISNULL(dd.Is_Client_Approved, 0)
              OR ISNULL(id.Client_Approved_On, '') != ISNULL(dd.Client_Approved_On, '')
              OR ISNULL(id.Client_Approved_Updated_On, '') != ISNULL(dd.Client_Approved_Updated_On, '')
              OR ISNULL(id.Audit_Sent_Time, '') != ISNULL(dd.Audit_Sent_Time, '')
          );
END;
GO
