CREATE TABLE [CapsPay].[Pa_Batch_Gross_Defaults] 
(
[Batch_Gross_Defaults_Id] BIGINT NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
  [Batch_Id] BIGINT NOT NULL,
  [Work_Start_Date] DATE NOT NULL CONSTRAINT [DF_Pa_Batch_Gross_Defaults_Work_Start_Date] DEFAULT ((GETDATE())),
  [Work_End_Date] DATE NOT NULL CONSTRAINT [DF_Pa_Batch_Gross_Defaults_Work_End_Date] DEFAULT ((GETDATE())),
  [Project_Location_Id] int NULL,
  [Payment_Type_Id] INT NOT NULL,
  [Units] DECIMAL(11, 2) NOT NULL CONSTRAINT [DF_Pa_Batch_Gross_Defaults_Units] DEFAULT ((0.00)),
  [Amount] DECIMAL(20, 6) NOT NULL CONSTRAINT [DF_Pa_Batch_Gross_Defaults_Amount] DEFAULT ((0.0000)),
  [Is_Deleted] BIT NOT NULL CONSTRAINT [DF_Pa_Batch_Gross_Defaults_Is_Deleted] DEFAULT ((0)),
  [Updated_By] INT NOT NULL,
  --[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
  --[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL,
  [Updated_On] [DATETIME] NULL,
  [Is_Home_State] [BIT] NULL,
  [Row_Identifier] [int] NULL,
  [Column_Identifier] [int] NULL
   CONSTRAINT [PK_Pa_Batch_Gross_Defaults] PRIMARY KEY CLUSTERED 
(
	[Batch_Gross_Defaults_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Pa_Batch_Gross_Defaults] )
--)
--GO
ALTER TABLE [CapsPay].[Pa_Batch_Gross_Defaults] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Gross_Defaults_Batch_Id] FOREIGN KEY ([Batch_Id]) REFERENCES [CapsPay].[Pa_Batch] ([Batch_Id])
GO
ALTER TABLE [CapsPay].[Pa_Batch_Gross_Defaults] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Gross_Defaults_Updated_By] FOREIGN KEY ([Updated_By]) REFERENCES [CapsPay].[Sys_Security_User] ([Security_User_Id])
GO
ALTER TABLE [CapsPay].[Pa_Batch_Gross_Defaults] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Gross_Defaults_Project_Location_Id] FOREIGN KEY ([Project_Location_Id]) REFERENCES [CapsPay].[Cl_Project_Location] ([Project_Location_Id])
GO
