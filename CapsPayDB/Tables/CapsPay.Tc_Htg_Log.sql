CREATE TABLE CapsPay.Tc_Htg_Log
(
    [Tc_Htg_Log_Id] BIGINT NOT NULL IDENTITY(1, 1)NOT FOR REPLICATION,
    [Batch_Id] BIGINT,
    [Timecard_Header_Id] BIGINT,
    [Last_Name] [VARCHAR](50),
    [First_Name] [VARCHAR](50),
    [Last_4_SSN] VARCHAR(20),
    [Msg] [VARCHAR](MAX),
    [Creation_On] [DATETIME] NOT NULL
        DEFAULT GETDATE(),
    [Created_By] INT,
	[Step] VARCHAR(50),
	[Exception_Message] VARCHAR(MAX)
	);
  -- Constraints and Indexes

ALTER TABLE [CapsPay].[Tc_Htg_Log] ADD CONSTRAINT [PK_Tc_Htg_Log] PRIMARY KEY CLUSTERED ([Tc_Htg_Log_Id]) ON [PRIMARY]
GO
