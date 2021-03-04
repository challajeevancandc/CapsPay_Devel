CREATE TABLE [CapsPay].[Eo_Eor_Employee_Master_History]
(
[Eo_Eor_Employee_Master_History_Id] [bigint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Eor_Employee_Master_Id] BIGINT NOT NULL,
[SSN] [varchar] (10) NULL,
[Is_Deleted] [bit] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO

ALTER TABLE [CapsPay].[Eo_Eor_Employee_Master_History] ADD CONSTRAINT [PK_Eo_Eor_Employee_Master_History] PRIMARY KEY CLUSTERED  ([Eo_Eor_Employee_Master_History_Id]) ON [PRIMARY]
GO

CREATE INDEX IX_Eo_Eor_Employee_Master_History_Eor_Employee_Master_Id ON CapsPay.Eo_Eor_Employee_Master_History(Eor_Employee_Master_Id) INCLUDE(SSN,Is_Deleted,Updated_On, Updated_By) ON [PRIMARY];
GO