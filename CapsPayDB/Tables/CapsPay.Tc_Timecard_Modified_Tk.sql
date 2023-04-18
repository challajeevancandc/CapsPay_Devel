CREATE TABLE [CapsPay].[Tc_Timecard_Modified_Tk]
(
    [Timecard_Modified_Tk_Id] [BIGINT] IDENTITY(1, 1) NOT FOR REPLICATION NOT NULL,
    [Current_Tk_Json] [VARCHAR](MAX) NULL,
    [Previous_Tk_Json] [VARCHAR](MAX) NULL,
    [Created_By] [INT] NULL,
    [Created_On] [DATETIME] NULL
) ON [PRIMARY];
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Modified_Tk]
ADD CONSTRAINT [PK_Tc_Timecard_Modified_Tk]
    PRIMARY KEY CLUSTERED ([Timecard_Modified_Tk_Id]) ON [PRIMARY];
GO