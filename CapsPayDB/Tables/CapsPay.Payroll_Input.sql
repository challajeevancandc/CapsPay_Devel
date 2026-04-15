CREATE TABLE [CapsPay].[Payroll_Input]
    (
        [Payroll_Input_Id]          [BIGINT]       IDENTITY(1, 1) NOT FOR REPLICATION NOT NULL,
        [Payroll_Input]             [VARCHAR](MAX) NULL,
        [Payroll_Input_Type]        [VARCHAR](100) NULL,
        [Payroll_Input_Source]      [VARCHAR](50)  NULL,
        [Package_Tracking_Id]       [VARCHAR](200) NULL,
        [Is_Deleted]                [BIT]          NULL,
        [Created_On]                [DATETIME]     NULL,
        [Created_by]                [INT]          NULL,
        [Updated_On]                [DATETIME]     NULL,
        [Updated_By]                [INT]          NULL,
        [Is_Errored]                [BIT]          NOT NULL
            CONSTRAINT DF_Payroll_Input_Is_Errored
                DEFAULT ((0)),
        [Is_Processed]              [BIT]          NOT NULL
            CONSTRAINT DF_Payroll_Input_Is_Processed
                DEFAULT ((0)),
        [Payroll_Input_Sent]        [VARCHAR](MAX) NULL,
        [Child_Package_Tracking_Id] [VARCHAR](200) NULL,
        Exception                   VARCHAR(MAX)   NULL,
        Client_Id                   INT            NULL,
        Project_Id                  INT            NULL,
        Batch_Id                    BIGINT         NULL,
        SSN                         VARCHAR(10),
        Eor_Employee_Master_Id      INT,
        Eor_Employee_Id             INT,
        External_Reference_Id       VARCHAR(200)   NULL
    ) ON [PRIMARY];
GO
ALTER TABLE [CapsPay].[Payroll_Input]
ADD
    CONSTRAINT [PK_Payroll_Input]
    PRIMARY KEY CLUSTERED ([Payroll_Input_Id]) ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Payroll_Input_Payroll_Input_Type_Package_Tracking_Id_Child_Package_Tracking_Id]
    ON [CapsPay].[Payroll_Input] ([Payroll_Input_Type], [Package_Tracking_Id], [Child_Package_Tracking_Id])
    INCLUDE ([Payroll_Input])
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Payroll_Input_Payroll_Input_Type_Child_Package_Tracking_Id]
    ON [CapsPay].[Payroll_Input] ([Payroll_Input_Type], [Child_Package_Tracking_Id])
    INCLUDE ([Payroll_Input], [Package_Tracking_Id])
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Payroll_Input_Payroll_Input_Type_Is_Errored_Is_Processed]
    ON [CapsPay].[Payroll_Input] ([Payroll_Input_Type], [Is_Errored], [Is_Processed])
    INCLUDE ([Package_Tracking_Id])
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Payroll_Input_Package_Tracking_Id_Child_Package_Tracking_Id]
    ON [CapsPay].[Payroll_Input] ([Package_Tracking_Id], [Child_Package_Tracking_Id])
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Payroll_Input_Child_Package_Tracking_Id]
    ON [CapsPay].[Payroll_Input] ([Child_Package_Tracking_Id])
    INCLUDE ([Package_Tracking_Id])
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Payroll_Input_Is_Deleted]
    ON [CapsPay].[Payroll_Input] ([Is_Deleted])
    INCLUDE ([Package_Tracking_Id])
    WITH (SORT_IN_TEMPDB = ON, ONLINE = OFF)
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Payroll_Input_Package_Tracking_Id]
    ON [CapsPay].[Payroll_Input] ([Package_Tracking_Id])
    INCLUDE
    ([Payroll_Input],
     [Payroll_Input_Sent],
     [Payroll_Input_Source],
     [Payroll_Input_Type],
     [Is_Processed],
     [Is_Errored],
     [Is_Deleted],
     [Exception],
     [Child_Package_Tracking_Id],
     [Created_by],
     [Created_On],
     [Updated_On],
     [Updated_By]
    )
    WITH (SORT_IN_TEMPDB = ON, ONLINE = OFF)
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Payroll_Input_Batch_Type_Source_Deleted]
    ON [CapsPay].[Payroll_Input] ([Batch_Id], [Payroll_Input_Type], [Payroll_Input_Source], [Is_Deleted])
    WITH (SORT_IN_TEMPDB = ON, ONLINE = OFF)
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Payroll_Input_Batch_Type_Source_Deleted_ExtRef]
    ON [CapsPay].[Payroll_Input] ([Batch_Id], [Payroll_Input_Type], [Payroll_Input_Source], [Is_Deleted], [External_Reference_Id])
    WITH (SORT_IN_TEMPDB = ON, ONLINE = OFF)
    ON [PRIMARY];
GO