CREATE TABLE CapsPay.Tc_Htg_Log
(
    [Tc_Htg_Log_Id] BIGINT NOT NULL IDENTITY(1, 1)NOT FOR REPLICATION,
    [Batch_Id] BIGINT,
    [Timecard_Header_Id] BIGINT,
    [Last_Name] [VARCHAR](50),
    [First_Name] [VARCHAR](50),
    [Last_4_SSN] VARCHAR(20),
    [Msg] [VARCHAR](MAX),
    [Created_On] [DATETIME] NOT NULL
        DEFAULT GETDATE(),
    [Created_By] INT,
	[Step] VARCHAR(50)
	);
  -- Constraints and Indexes

ALTER TABLE [CapsPay].[Tc_Htg_Log] ADD CONSTRAINT [PK_Tc_Htg_Log] PRIMARY KEY CLUSTERED ([Tc_Htg_Log_Id]) ON [PRIMARY]
GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Tc_Htg_Log]
ON [CapsPay].[Tc_Htg_Log]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Tc_Htg_Log (Tc_Htg_Log_Id,
                                                          Batch_Id,
                                                          Timecard_Header_Id,
                                                          Last_Name,
                                                          First_Name,
                                                          Last_4_SSN,
                                                          Msg,
                                                          Created_On,
                                                          Created_By,
                                                          Step)
    SELECT      dd.Tc_Htg_Log_Id,
                dd.Batch_Id,
                dd.Timecard_Header_Id,
                dd.Last_Name,
                dd.First_Name,
                dd.Last_4_SSN,
                dd.Msg,
                dd.Created_On,
                dd.Created_By,
                dd.Step
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Tc_Htg_Log_Id = dd.Tc_Htg_Log_Id
     WHERE      (   ISNULL(id.Batch_Id, 0) != ISNULL(dd.Batch_Id, 0)
               OR   ISNULL(id.Timecard_Header_Id, 0) != ISNULL(dd.Timecard_Header_Id, 0)
               OR   ISNULL(id.Last_Name, '') != ISNULL(dd.Last_Name, '')
               OR   ISNULL(id.First_Name, '') != ISNULL(dd.First_Name, '')
               OR   ISNULL(id.Last_4_SSN, '') != ISNULL(dd.Last_4_SSN, '')
               OR   ISNULL(id.Msg, '') != ISNULL(dd.Msg, '')
               OR   ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
               OR   ISNULL(id.Created_By, 0) != ISNULL(dd.Created_By, 0)
               OR   ISNULL(id.Step, '') != ISNULL(dd.Step, ''));
END;

GO