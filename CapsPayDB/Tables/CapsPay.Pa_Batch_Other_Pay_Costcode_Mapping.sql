CREATE TABLE [CapsPay].[Pa_Batch_Other_Pay_Costcode_Mapping]
(
[Batch_Other_Pay_Costcode_Mapping_Id] [smallint] NOT NULL IDENTITY(76, 1) NOT FOR REPLICATION,
[Batch_Id] [bigint] NULL,
[Other_Pay_Definition_Id] [smallint] NULL,
[Effective_Date] [date] NULL,
[Contract_Id] [int] NULL,
[Union_Contract_Id] [int] NULL,
[Schedule_Id] [int] NULL,
[Schedule_Occupation_Id] [int] NULL,
[Hire_Location_Id] [smallint] NULL,
[Work_Zone] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Prod] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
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
[Contract_Type_Id] [smallint] NULL,
[Budget_Type_Id] [tinyint] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Pa_Batch_Other_Pay_Costcode_Mapping] PRIMARY KEY CLUSTERED
(
	[Batch_Other_Pay_Costcode_Mapping_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Pa_Batch_Other_Pay_Costcode_Mapping])
--)
--GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Pa_Batch_Other_Pay_Costcode_Mapping]
ON [CapsPay].[Pa_Batch_Other_Pay_Costcode_Mapping]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Pa_Batch_Other_Pay_Costcode_Mapping
    (
        Batch_Other_Pay_Costcode_Mapping_Id,
        Batch_Id,
        Other_Pay_Definition_Id,
        Effective_Date,
        Contract_Id,
        Union_Contract_Id,
        Schedule_Id,
        Schedule_Occupation_Id,
        Hire_Location_Id,
        Work_Zone,
        Is_Prod,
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
        Contract_Type_Id,
        Budget_Type_Id
    )
    SELECT dd.Batch_Other_Pay_Costcode_Mapping_Id,
           dd.Batch_Id,
           dd.Other_Pay_Definition_Id,
           dd.Effective_Date,
           dd.Contract_Id,
           dd.Union_Contract_Id,
           dd.Schedule_Id,
           dd.Schedule_Occupation_Id,
           dd.Hire_Location_Id,
           dd.Work_Zone,
           dd.Is_Prod,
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
           dd.Contract_Type_Id,
           dd.Budget_Type_Id
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Batch_Other_Pay_Costcode_Mapping_Id = dd.Batch_Other_Pay_Costcode_Mapping_Id
    WHERE (
              ISNULL(id.Batch_Id, 0) != ISNULL(dd.Batch_Id, 0)
              OR ISNULL(id.Other_Pay_Definition_Id, 0) != ISNULL(dd.Other_Pay_Definition_Id, 0)
              OR ISNULL(id.Effective_Date, '') != ISNULL(dd.Effective_Date, '')
              OR ISNULL(id.Contract_Id, 0) != ISNULL(dd.Contract_Id, 0)
              OR ISNULL(id.Union_Contract_Id, 0) != ISNULL(dd.Union_Contract_Id, 0)
              OR ISNULL(id.Schedule_Id, 0) != ISNULL(dd.Schedule_Id, 0)
              OR ISNULL(id.Schedule_Occupation_Id, 0) != ISNULL(dd.Schedule_Occupation_Id, 0)
              OR ISNULL(id.Hire_Location_Id, 0) != ISNULL(dd.Hire_Location_Id, 0)
              OR ISNULL(id.Work_Zone, '') != ISNULL(dd.Work_Zone, '')
              OR ISNULL(id.Is_Prod, '') != ISNULL(dd.Is_Prod, '')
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
              OR ISNULL(id.Contract_Type_Id, 0) != ISNULL(dd.Contract_Type_Id, 0)
              OR ISNULL(id.Budget_Type_Id, 0) != ISNULL(dd.Budget_Type_Id, 0)
          );
END;
GO
ALTER TABLE [CapsPay].[Pa_Batch_Other_Pay_Costcode_Mapping] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Other_Pay_Costcode_Mapping_Batch_Id_Pa_Batch] FOREIGN KEY ([Batch_Id]) REFERENCES [CapsPay].[Pa_Batch] ([Batch_Id])
GO
ALTER TABLE [CapsPay].[Pa_Batch_Other_Pay_Costcode_Mapping] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Other_Pay_Costcode_Mapping_Budget_Type_Id_Cl_Budget_Type] FOREIGN KEY ([Budget_Type_Id]) REFERENCES [CapsPay].[Cl_Budget_Type] ([Budget_Type_Id])
GO
ALTER TABLE [CapsPay].[Pa_Batch_Other_Pay_Costcode_Mapping] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Other_Pay_Costcode_Mapping_Contract_Id_Hg_Contract] FOREIGN KEY ([Contract_Id]) REFERENCES [CapsPay].[Hg_Contract] ([Contract_Id])
GO
ALTER TABLE [CapsPay].[Pa_Batch_Other_Pay_Costcode_Mapping] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Other_Pay_Costcode_Mapping_Contract_Type_Id_Hg_Contract_Type] FOREIGN KEY ([Contract_Type_Id]) REFERENCES [CapsPay].[Hg_Contract_Type] ([Contract_Type_Id])
GO
ALTER TABLE [CapsPay].[Pa_Batch_Other_Pay_Costcode_Mapping] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Other_Pay_Costcode_Mapping_Hire_Location_Id_Su_Hire_Location] FOREIGN KEY ([Hire_Location_Id]) REFERENCES [CapsPay].[Su_Hire_Location] ([Hire_Location_Id])
GO
ALTER TABLE [CapsPay].[Pa_Batch_Other_Pay_Costcode_Mapping] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Other_Pay_Costcode_Mapping_Other_Pay_Definition_Id_As_Other_Pay_Definition] FOREIGN KEY ([Other_Pay_Definition_Id]) REFERENCES [CapsPay].[As_Other_Pay_Definition] ([Other_Pay_Definition_Id])
GO
ALTER TABLE [CapsPay].[Pa_Batch_Other_Pay_Costcode_Mapping] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Other_Pay_Costcode_Mapping_Schedule_Id_Hg_Schedule] FOREIGN KEY ([Schedule_Id]) REFERENCES [CapsPay].[Hg_Schedule] ([Schedule_Id])
GO
ALTER TABLE [CapsPay].[Pa_Batch_Other_Pay_Costcode_Mapping] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Other_Pay_Costcode_Mapping_Schedule_Occupation_Id_Hg_Schedule_Occupation] FOREIGN KEY ([Schedule_Occupation_Id]) REFERENCES [CapsPay].[Hg_Schedule_Occupation] ([Schedule_Occupation_Id])
GO
ALTER TABLE [CapsPay].[Pa_Batch_Other_Pay_Costcode_Mapping] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Other_Pay_Costcode_Mapping_Union_Contract_Id_Hg_Union_Contract] FOREIGN KEY ([Union_Contract_Id]) REFERENCES [CapsPay].[Hg_Union_Contract] ([Union_Contract_Id])
GO
