CREATE TABLE [CapsPay].[Eo_Eor_Employee_Mapping_Errors_Audit]
(
    [Eor_Employee_Mapping_Erorrs_Audit_Id] [INT] NOT NULL IDENTITY(1,1) NOT FOR REPLICATION,
    [Request_Id] [VARCHAR](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [Timecard_Header_Id] [BIGINT] NULL,
    [Request] [VARCHAR](MAX) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [Response] [VARCHAR](MAX) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [Status] [INT] NULL,
    [Is_Deleted] [bit] NULL,
    [External_Reference_Id] Varchar(500) NULL,
    [Created_On] [DATETIME] NULL,
    [Created_By] [INT] NULL,
    [Updated_On] [DATETIME] NULL,
    [Updated_By] [INT] NULL,
    CONSTRAINT [PK_EOR_Employee_Mapping_Errors_Audit] PRIMARY KEY CLUSTERED ( [Eor_Employee_Mapping_Erorrs_Audit_Id] ASC )
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_EOR_Audit_Request_Id] ON [CapsPay].[Eo_Eor_Employee_Mapping_Errors_Audit] ([Request_Id]) INCLUDE ([Status], [Created_On]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_EOR_Audit_Timecard_Header_Id] ON [CapsPay].[Eo_Eor_Employee_Mapping_Errors_Audit] ([Timecard_Header_Id]) INCLUDE ([Status], [Created_On]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_EOR_Audit_Is_Deleted] ON [CapsPay].[Eo_Eor_Employee_Mapping_Errors_Audit] ([Is_Deleted]) INCLUDE ([Request_Id], [Timecard_Header_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_EOR_Audit_Created_On] ON [CapsPay].[Eo_Eor_Employee_Mapping_Errors_Audit] ([Created_On] DESC) ON [PRIMARY]
GO