CREATE TABLE [CapsPay].[Pa_Batch_Gross_Defaults] 
(
[Batch_Gross_Defaults_Id] BIGINT NOT NULL IDENTITY(153450, 1) NOT FOR REPLICATION,
  [Batch_Id] BIGINT NOT NULL,
  [Work_Start_Date] DATE NULL,
  [Work_End_Date] DATE NULL,
  [Project_Location_Id] BIGINT NULL,
  [Payment_Type_Id] INT NULL,
  [Gross_Units] DECIMAL(9, 2) NULL,
  [Gross_Amount] DECIMAL(20, 6) NULL,
  [Is_Deleted] BIT NULL,
  [Updated_By] INT NULL,
  [Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
  [Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
   CONSTRAINT [PK_Pa_Batch_Gross_Defaults] PRIMARY KEY CLUSTERED 
(
	[Batch_Gross_Defaults_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
WITH
(
SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Pa_Batch_Gross_Defaults] )
)
GO
ALTER TABLE [CapsPay].[Pa_Batch_Gross_Defaults] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Gross_Defaults_Batch_Id] FOREIGN KEY ([Batch_Id]) REFERENCES [CapsPay].[Pa_Batch] ([Batch_Id])
GO
