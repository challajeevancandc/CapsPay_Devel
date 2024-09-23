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
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Pa_Batch_Gross_Defaults]
ON [CapsPay].[Pa_Batch_Gross_Defaults]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Pa_Batch_Gross_Defaults
    (
        Batch_Gross_Defaults_Id,
        Batch_Id,
        Work_Start_Date,
        Work_End_Date,
        Project_Location_Id,
        Payment_Type_Id,
        Units,
        Amount,
        Is_Deleted,
        Updated_By,
        Updated_On,
        Is_Home_State,
        Row_Identifier
    )
    SELECT dd.Batch_Gross_Defaults_Id,
           dd.Batch_Id,
           dd.Work_Start_Date,
           dd.Work_End_Date,
           dd.Project_Location_Id,
           dd.Payment_Type_Id,
           dd.Units,
           dd.Amount,
           dd.Is_Deleted,
           dd.Updated_By,
           dd.Updated_On,
           dd.Is_Home_State,
           dd.Row_Identifier
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Batch_Gross_Defaults_Id = dd.Batch_Gross_Defaults_Id
    WHERE (
              ISNULL(id.Batch_Id, 0) != ISNULL(dd.Batch_Id, 0)
              OR ISNULL(id.Work_Start_Date, '') != ISNULL(dd.Work_Start_Date, '')
              OR ISNULL(id.Work_End_Date, '') != ISNULL(dd.Work_End_Date, '')
              OR ISNULL(id.Project_Location_Id, 0) != ISNULL(dd.Project_Location_Id, 0)
              OR ISNULL(id.Payment_Type_Id, 0) != ISNULL(dd.Payment_Type_Id, 0)
              OR ISNULL(id.Units, 0) != ISNULL(dd.Units, 0)
              OR ISNULL(id.Amount, 0) != ISNULL(dd.Amount, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Is_Home_State, 0) != ISNULL(dd.Is_Home_State, 0)
              OR ISNULL(id.Row_Identifier, 0) != ISNULL(dd.Row_Identifier, 0)
          );
END;
GO