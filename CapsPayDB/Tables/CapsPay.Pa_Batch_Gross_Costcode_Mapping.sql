CREATE TABLE [CapsPay].[Pa_Batch_Gross_Costcode_Mapping]
(
[Batch_Gross_Costcode_Mapping_Id] [int] NOT NULL IDENTITY(737, 1) NOT FOR REPLICATION,
[Batch_Id] [bigint] NULL,
[Contract_Id] [int] NULL,
[Union_Contract_Id] [int] NULL,
[Schedule_Id] [int] NULL,
[Schedule_Occupation_Id] [int] NULL,
[Htg_Pay_Code] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[G_Mult] [int] NULL,
[Day_Number] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Day_Of_Week] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk1_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk2_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk3_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk4_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk5_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk6_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk7_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk8_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk9_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk10_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Not_Null_Count] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Pa_Batch_Gross_Costcode_Mapping] PRIMARY KEY CLUSTERED
(
	[Batch_Gross_Costcode_Mapping_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Pa_Batch_Gross_Costcode_Mapping])
--)
--GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Pa_Batch_Gross_Costcode_Mapping]
ON [CapsPay].[Pa_Batch_Gross_Costcode_Mapping]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Pa_Batch_Gross_Costcode_Mapping
    (
        Batch_Gross_Costcode_Mapping_Id,
        Batch_Id,
        Contract_Id,
        Union_Contract_Id,
        Schedule_Id,
        Schedule_Occupation_Id,
        Htg_Pay_Code,
        G_Mult,
        Day_Number,
        Day_Of_Week,
        Tk1_Val,
        Tk2_Val,
        Tk3_Val,
        Tk4_Val,
        Tk5_Val,
        Tk6_Val,
        Tk7_Val,
        Tk8_Val,
        Tk9_Val,
        Tk10_Val,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By,
        Not_Null_Count
    )
    SELECT dd.Batch_Gross_Costcode_Mapping_Id,
           dd.Batch_Id,
           dd.Contract_Id,
           dd.Union_Contract_Id,
           dd.Schedule_Id,
           dd.Schedule_Occupation_Id,
           dd.Htg_Pay_Code,
           dd.G_Mult,
           dd.Day_Number,
           dd.Day_Of_Week,
           dd.Tk1_Val,
           dd.Tk2_Val,
           dd.Tk3_Val,
           dd.Tk4_Val,
           dd.Tk5_Val,
           dd.Tk6_Val,
           dd.Tk7_Val,
           dd.Tk8_Val,
           dd.Tk9_Val,
           dd.Tk10_Val,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By,
           dd.Not_Null_Count
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Batch_Gross_Costcode_Mapping_Id = dd.Batch_Gross_Costcode_Mapping_Id
    WHERE (
              ISNULL(id.Batch_Id, 0) != ISNULL(dd.Batch_Id, 0)
              OR ISNULL(id.Contract_Id, 0) != ISNULL(dd.Contract_Id, 0)
              OR ISNULL(id.Union_Contract_Id, 0) != ISNULL(dd.Union_Contract_Id, 0)
              OR ISNULL(id.Schedule_Id, 0) != ISNULL(dd.Schedule_Id, 0)
              OR ISNULL(id.Schedule_Occupation_Id, 0) != ISNULL(dd.Schedule_Occupation_Id, 0)
              OR ISNULL(id.Htg_Pay_Code, '') != ISNULL(dd.Htg_Pay_Code, '')
              OR ISNULL(id.G_Mult, 0) != ISNULL(dd.G_Mult, 0)
              OR ISNULL(id.Day_Number, '') != ISNULL(dd.Day_Number, '')
              OR ISNULL(id.Day_Of_Week, '') != ISNULL(dd.Day_Of_Week, '')
              OR ISNULL(id.Tk1_Val, '') != ISNULL(dd.Tk1_Val, '')
              OR ISNULL(id.Tk2_Val, '') != ISNULL(dd.Tk2_Val, '')
              OR ISNULL(id.Tk3_Val, '') != ISNULL(dd.Tk3_Val, '')
              OR ISNULL(id.Tk4_Val, '') != ISNULL(dd.Tk4_Val, '')
              OR ISNULL(id.Tk5_Val, '') != ISNULL(dd.Tk5_Val, '')
              OR ISNULL(id.Tk6_Val, '') != ISNULL(dd.Tk6_Val, '')
              OR ISNULL(id.Tk7_Val, '') != ISNULL(dd.Tk7_Val, '')
              OR ISNULL(id.Tk8_Val, '') != ISNULL(dd.Tk8_Val, '')
              OR ISNULL(id.Tk9_Val, '') != ISNULL(dd.Tk9_Val, '')
              OR ISNULL(id.Tk10_Val, '') != ISNULL(dd.Tk10_Val, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Not_Null_Count, 0) != ISNULL(dd.Not_Null_Count, 0)
          );
END;
GO
CREATE NONCLUSTERED INDEX [IX_Pa_Batch_Gross_Costcode_Mapping_Batch_Id_Is_Deleted_Contract_Id_Union_Contract_Id_Schedule_Id_Schedule_Occupation_Id_G_Mult] ON [CapsPay].[Pa_Batch_Gross_Costcode_Mapping] ([Batch_Id], [Is_Deleted], [Contract_Id], [Union_Contract_Id], [Schedule_Id], [Schedule_Occupation_Id], [G_Mult]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Pa_Batch_Gross_Costcode_Mapping] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Gross_Costcode_Mapping_Batch_Id_Pa_Batch] FOREIGN KEY ([Batch_Id]) REFERENCES [CapsPay].[Pa_Batch] ([Batch_Id])
GO
ALTER TABLE [CapsPay].[Pa_Batch_Gross_Costcode_Mapping] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Gross_Costcode_Mapping_Contract_Id_Hg_Contract] FOREIGN KEY ([Contract_Id]) REFERENCES [CapsPay].[Hg_Contract] ([Contract_Id])
GO
ALTER TABLE [CapsPay].[Pa_Batch_Gross_Costcode_Mapping] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Gross_Costcode_Mapping_Schedule_Id_Hg_Schedule] FOREIGN KEY ([Schedule_Id]) REFERENCES [CapsPay].[Hg_Schedule] ([Schedule_Id])
GO
ALTER TABLE [CapsPay].[Pa_Batch_Gross_Costcode_Mapping] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Gross_Costcode_Mapping_Schedule_Occupation_Id_Hg_Schedule_Occupation] FOREIGN KEY ([Schedule_Occupation_Id]) REFERENCES [CapsPay].[Hg_Schedule_Occupation] ([Schedule_Occupation_Id])
GO
ALTER TABLE [CapsPay].[Pa_Batch_Gross_Costcode_Mapping] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Gross_Costcode_Mapping_Union_Contract_Id_Hg_Union_Contract] FOREIGN KEY ([Union_Contract_Id]) REFERENCES [CapsPay].[Hg_Union_Contract] ([Union_Contract_Id])
GO
