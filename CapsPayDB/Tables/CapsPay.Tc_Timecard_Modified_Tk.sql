CREATE TABLE [CapsPay].[Tc_Timecard_Modified_Tk]
(
    [Timecard_Modified_Tk_Id] [INT] IDENTITY(1, 1) NOT FOR REPLICATION NOT NULL,
    [Timecard_Header_Id]  [BIGINT] NULL,
    [Current_Tk_Json] [VARCHAR](MAX) NULL,
    [Previous_Tk_Json] [VARCHAR](MAX) NULL,
    [Created_By] [INT] NULL,
    [Created_On] [DATETIME] NOT NULL CONSTRAINT [DF_Tc_Timecard_Modified_Tk_Created_On] DEFAULT ((GETDATE()))
) ON [PRIMARY];
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Modified_Tk]
ADD CONSTRAINT [PK_Tc_Timecard_Modified_Tk]
    PRIMARY KEY CLUSTERED ([Timecard_Modified_Tk_Id]) ON [PRIMARY];
GO