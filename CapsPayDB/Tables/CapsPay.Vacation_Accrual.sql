CREATE TABLE [CapsPay].[Vacation_Accrual]
(
[Vacation_Accrual_Id] [INT] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Client_Id] [INT] NOT NULL,
[Wait_Period] [SMALLINT] NOT NULL CONSTRAINT [DF_Vacation_Accrual_Wait_Period] DEFAULT ((0)),
[Band1_Duration] [SMALLINT] NOT NULL CONSTRAINT [DF_Vacation_Accrual_Band1_Duration] DEFAULT ((0)),
[Band1_Accrual_Hours] [SMALLINT] NOT NULL CONSTRAINT [DF_Vacation_Accrual_Band1_Accrual_Hours] DEFAULT ((0)),
[Band1_Max_Accrual_Hours] [SMALLINT] NOT  NULL CONSTRAINT [DF_Vacation_Accrual_Band1_Max_Accrual_Hours] DEFAULT ((0)),
[Band1_Accrual_Rate] DECIMAL(18,6),
[Band2_Duration] [SMALLINT] NOT NULL CONSTRAINT [DF_Vacation_Accrual_Band2_Duration] DEFAULT ((0)),
[Band2_Accrual_Hours] [SMALLINT] NOT NULL CONSTRAINT [DF_Vacation_Accrual_Band2_Accrual_Hours] DEFAULT ((0)),
[Band2_Max_Accrual_Hours] [SMALLINT] NOT  NULL CONSTRAINT [DF_Vacation_Accrual_Band2_Max_Accrual_Hours] DEFAULT ((0)),
[Band2_Accrual_Rate] DECIMAL(18,6),
[Band3_Duration] [SMALLINT] NOT NULL CONSTRAINT [DF_Vacation_Accrual_Band3_Duration] DEFAULT ((0)),
[Band3_Accrual_Hours] [SMALLINT] NOT NULL CONSTRAINT [DF_Vacation_Accrual_Band3_Accrual_Hours] DEFAULT ((0)),
[Band3_Max_Accrual_Hours] [SMALLINT] NOT  NULL CONSTRAINT [DF_Vacation_Accrual_Band3_Max_Accrual_Hours] DEFAULT ((0)),
[Band3_Accrual_Rate] DECIMAL(18,6) ,
[Band4_Duration] [SMALLINT] NOT NULL CONSTRAINT [DF_Vacation_Accrual_Band4_Duration] DEFAULT ((0)),
[Band4_Accrual_Hours] [SMALLINT] NOT NULL CONSTRAINT [DF_Vacation_Accrual_Band4_Accrual_Hours] DEFAULT ((0)),
[Band4_Max_Accrual_Hours] [SMALLINT] NOT  NULL CONSTRAINT [DF_Vacation_Accrual_Band4_Max_Accrual_Hours] DEFAULT ((0)),
[Band4_Accrual_Rate] DECIMAL(18,6) ,
[Is_Active] BIT  NOT NULL CONSTRAINT [DF_Vacation_Accrual_Is_Active] DEFAULT ((0)),
[Is_Deleted] [BIT] NOT NULL CONSTRAINT [DF_Vacation_Accrual_Is_Deleted] DEFAULT ((0)),
[Updated_By] [INT] NULL CONSTRAINT [DF_Vacation_Accrual_Updated_By] DEFAULT ((0)),
[Update_Count] [INT] NULL,
[Updated_On] DATETIME CONSTRAINT [DF_Vacation_Accrual_Updated_On] DEFAULT ((GETDATE()))
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Vacation_Accrual] PRIMARY KEY CLUSTERED 
(
	[Vacation_Accrual_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Vacation_Accrual] )
--)
GO

ALTER TABLE [CapsPay].[Vacation_Accrual] WITH NOCHECK ADD CONSTRAINT FK_Vacation_Accrual_Updated_By FOREIGN KEY (Updated_By) REFERENCES CapsPay.Sys_Security_User(Security_User_Id)
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Vacation_Accrual]
ON [CapsPay].[Vacation_Accrual]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Vacation_Accrual (Vacation_Accrual_Id,
                                                                Client_Id,
                                                                Wait_Period,
                                                                Band1_Duration,
                                                                Band1_Accrual_Hours,
                                                                Band1_Max_Accrual_Hours,
                                                                Band1_Accrual_Rate,
                                                                Band2_Duration,
                                                                Band2_Accrual_Hours,
                                                                Band2_Max_Accrual_Hours,
                                                                Band2_Accrual_Rate,
                                                                Band3_Duration,
                                                                Band3_Accrual_Hours,
                                                                Band3_Max_Accrual_Hours,
                                                                Band3_Accrual_Rate,
                                                                Band4_Duration,
                                                                Band4_Accrual_Hours,
                                                                Band4_Max_Accrual_Hours,
                                                                Band4_Accrual_Rate,
                                                                Is_Active,
                                                                Is_Deleted,
                                                                Updated_By,
                                                                Update_Count,
															    Updated_On)
    SELECT      dd.Vacation_Accrual_Id,
                dd.Client_Id,
                dd.Wait_Period,
                dd.Band1_Duration,
                dd.Band1_Accrual_Hours,
                dd.Band1_Max_Accrual_Hours,
                dd.Band1_Accrual_Rate,
                dd.Band2_Duration,
                dd.Band2_Accrual_Hours,
                dd.Band2_Max_Accrual_Hours,
                dd.Band2_Accrual_Rate,
                dd.Band3_Duration,
                dd.Band3_Accrual_Hours,
                dd.Band3_Max_Accrual_Hours,
                dd.Band3_Accrual_Rate,
                dd.Band4_Duration,
                dd.Band4_Accrual_Hours,
                dd.Band4_Max_Accrual_Hours,
                dd.Band4_Accrual_Rate,
                dd.Is_Active,
                dd.Is_Deleted,
                dd.Updated_By,
                dd.Update_Count,
				dd.Updated_On
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Vacation_Accrual_Id = dd.Vacation_Accrual_Id
     WHERE      (   ISNULL(id.Client_Id, 0) != ISNULL(dd.Client_Id, 0)
               OR   ISNULL(id.Wait_Period, 0) != ISNULL(dd.Wait_Period, 0)
               OR   ISNULL(id.Band1_Duration, 0) != ISNULL(dd.Band1_Duration, 0)
               OR   ISNULL(id.Band1_Accrual_Hours, 0) != ISNULL(dd.Band1_Accrual_Hours, 0)
               OR   ISNULL(id.Band1_Max_Accrual_Hours, 0) != ISNULL(dd.Band1_Max_Accrual_Hours, 0)
               OR   ISNULL(id.Band1_Accrual_Rate, 0) != ISNULL(dd.Band1_Accrual_Rate, 0)
               OR   ISNULL(id.Band2_Duration, 0) != ISNULL(dd.Band2_Duration, 0)
               OR   ISNULL(id.Band2_Accrual_Hours, 0) != ISNULL(dd.Band2_Accrual_Hours, 0)
               OR   ISNULL(id.Band2_Max_Accrual_Hours, 0) != ISNULL(dd.Band2_Max_Accrual_Hours, 0)
               OR   ISNULL(id.Band2_Accrual_Rate, 0) != ISNULL(dd.Band2_Accrual_Rate, 0)
               OR   ISNULL(id.Band3_Duration, 0) != ISNULL(dd.Band3_Duration, 0)
               OR   ISNULL(id.Band3_Accrual_Hours, 0) != ISNULL(dd.Band3_Accrual_Hours, 0)
               OR   ISNULL(id.Band3_Max_Accrual_Hours, 0) != ISNULL(dd.Band3_Max_Accrual_Hours, 0)
               OR   ISNULL(id.Band3_Accrual_Rate, 0) != ISNULL(dd.Band3_Accrual_Rate, 0)
               OR   ISNULL(id.Band4_Duration, 0) != ISNULL(dd.Band4_Duration, 0)
               OR   ISNULL(id.Band4_Accrual_Hours, 0) != ISNULL(dd.Band4_Accrual_Hours, 0)
               OR   ISNULL(id.Band4_Max_Accrual_Hours, 0) != ISNULL(dd.Band4_Max_Accrual_Hours, 0)
               OR   ISNULL(id.Band4_Accrual_Rate, 0) != ISNULL(dd.Band4_Accrual_Rate, 0)
               OR   ISNULL(id.Is_Active, 0) != ISNULL(dd.Is_Active, 0)
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
               OR   ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
               OR   ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
			   OR   ISNULL(id.Updated_On, 0) != ISNULL(dd.Updated_On, 0));
END;
GO


