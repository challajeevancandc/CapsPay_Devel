CREATE TABLE [CapsPay].[Pa_Batch_Gross_Defaults] 
([Batch_Gross_Defaults_Id] BIGINT NOT NULL IDENTITY(153450, 1) NOT FOR REPLICATION,
  [Batch_Id] BIGINT NULL,
  [Work_Start_Date] DATE NULL,
  [Work_End_Date] DATE NULL,
  [Project_Location_Id] BIGINT NULL,
  [Payment_Type_Id] INT NULL,
  [Gross_Units] DECIMAL(9, 2) NULL,
  [Gross_Amount] DECIMAL(20, 6) NULL,
  [Is_Deleted] BIT NULL,
  [Update_Count] INT NULL,
  [Updated_On] DATETIME NULL,
  [Updated_By] INT NULL,
  [Created_On] DATETIME NULL,
  [Created_By] [INT] NULL CONSTRAINT [DF_Pa_Batch_Gross_Defaults_Created_By] DEFAULT (NULL)
  );

ALTER TABLE [CapsPay].[Pa_Batch_Gross_Defaults] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Gross_Defaults_Batch_Id] FOREIGN KEY ([Batch_Id]) REFERENCES [CapsPay].[Pa_Batch] ([Batch_Id])
GO
