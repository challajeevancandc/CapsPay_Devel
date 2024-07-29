CREATE TABLE [CapsPay].[Hg_Contract]
(
[Contract_Id] [int] NOT NULL IDENTITY(1963, 1) NOT FOR REPLICATION,
[Contract_Name] [varchar] (128) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Time_Rounding_Punch_Mins] [int] NULL CONSTRAINT [DF_Hg_Contract_Time_Rounding_Punch_Mins] DEFAULT ((0)),
[Time_Rounding_Day_Mins] [int] NULL CONSTRAINT [DF_Hg_Contract_Time_Rounding_Day_Mins] DEFAULT ((0)),
[Ot_Rounding_Mins] [int] NULL,
[Is_Gold_Time_Supported] [bit] NULL,
[Travel_Hours_Min] [decimal] (9, 2) NULL,
[Travel_Hours_Max] [decimal] (9, 2) NULL,
[Am_Contract_Type] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Prev_Wk_Consec_Days] [bit] NULL,
[Is_Sunday_Is_Day_7] [bit] NULL,
[Is_Calc_Fringes] [bit] NULL CONSTRAINT [DF_Hg_Contract_Calc_Fringes] DEFAULT ((0)),
[Is_Hire_Locations_Not_Required] [bit] NULL CONSTRAINT [DF_Hg_Contract_Is_Hire_Locations_Not_Required] DEFAULT ((0)),
[Is_Same_Bump_On_Premium_Day] [bit] NULL CONSTRAINT [DF_Hg_Contract_Is_Same_Bump_On_Premium_Day] DEFAULT ((0)),
[Is_Ndb_Allowed] [bit] NULL,
[Is_Half_Day_Allowed] [bit] NULL CONSTRAINT [DF_Hg_Contract_Is_Half_Day_Allowed] DEFAULT ((1)),
[Is_Force_Prem_Ot_Based_10] [bit] NULL,
[Is_Hide_Drive_Time] [bit] NULL CONSTRAINT [DF_Hg_Contract_Is_Hide_Drive_Time] DEFAULT ((0)),
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Is_Non_Union] [bit] NULL CONSTRAINT [DF_Hg_Contract_Is_Non_Union] DEFAULT ((0)),
[Contract_Type_Id] [smallint] NULL,
[Is_Sick_Time_Accrual] [bit] NOT NULL CONSTRAINT [DF_Hg_Contract_Is_Sick_Time_Accrual] DEFAULT ((1)),
[Is_Active] [bit] NOT NULL CONSTRAINT [DF_Hg_Contract_Is_Active] DEFAULT ((1)),
[Is_Apply_Producers_Week] [bit] NOT NULL CONSTRAINT [DF_Hg_Contract_Is_Apply_Producers_Week] DEFAULT ((0)),
[Is_Display_Employer_Contributions] [bit] NOT NULL CONSTRAINT [DF_Hg_Contract_Is_Display_Employer_Contributions] DEFAULT ((0)),
[Is_Hide_Unpaid_Travel] [bit] NOT NULL CONSTRAINT [DF_Hg_Contract_Is_Hide_Unpaid_Travel] DEFAULT ((0)),
[DGA_Agreement_Code] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Home_Plan] [bit] NOT NULL CONSTRAINT [DF__Hg_Contract__Is_Home_Plan] DEFAULT ((0)),
[Is_Soh_Applies] [bit] NOT NULL CONSTRAINT [DF_Hg_Contract_Is_Soh_Applies] DEFAULT ((0)),
[Scale_Notes] [VARCHAR](250) NULL,
[Rule_Notes] [VARCHAR](250) NULL,
[Fringe_Notes] [VARCHAR](250) NULL,
[Contract_Expiration_Date] [date] NULL,
[Is_At_Scale] [bit] NOT NULL CONSTRAINT [DF_Hg_Contract_Is_At_Scale] DEFAULT ((0)),
[Is_MDR_Applies] [bit] NOT NULL CONSTRAINT [DF_Hg_Contract_Is_MDR_Applies] DEFAULT ((0)),
[Is_Do_Not_Show_Sick_Time] [BIT] NOT NULL  CONSTRAINT [DF_Hg_Contract_Is_Do_Not_Show_Sick_Time]  DEFAULT((0))
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Hg_Contract] PRIMARY KEY CLUSTERED 
(
	[Contract_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Hg_Contract] )
--)
--GO
CREATE NONCLUSTERED INDEX [IX_Hg_Contract_Contract_Type_Id] ON [CapsPay].[Hg_Contract] (  Contract_Type_Id ASC  )   INCLUDE ( Is_Hire_Locations_Not_Required ) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Contract_Is_Active] ON [CapsPay].[Hg_Contract] ([Is_Active]) INCLUDE ([Contract_Id], [Contract_Name], [Description], [Time_Rounding_Punch_Mins], [Time_Rounding_Day_Mins], [Ot_Rounding_Mins], [Is_Gold_Time_Supported], [Travel_Hours_Min], [Travel_Hours_Max], [Am_Contract_Type], [Is_Prev_Wk_Consec_Days], [Is_Sunday_Is_Day_7], [Is_Calc_Fringes], [Is_Hire_Locations_Not_Required], [Is_Same_Bump_On_Premium_Day], [Is_Ndb_Allowed], [Is_Half_Day_Allowed], [Is_Force_Prem_Ot_Based_10], [Is_Hide_Drive_Time], [Is_Deleted], [Is_Non_Union], [Contract_Type_Id], [Is_Sick_Time_Accrual]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Contract_Is_Deleted_Is_Display_Employer_Contributions] on [CapsPay].[Hg_Contract] ([Is_Deleted])  include ([Is_Display_Employer_Contributions]) on [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [ix_hg_contract_is_deleted_contract_type_id] ON [CapsPay].[Hg_Contract] ([Is_Deleted], [Contract_Type_Id]) INCLUDE ([Is_Hide_Drive_Time], [Is_Hide_Unpaid_Travel]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Contract_Is_Deleted_Is_Active] ON [CapsPay].[Hg_Contract] ([Is_Deleted], [Is_Active]) INCLUDE ([Contract_Name], [Is_Hide_Drive_Time], [Update_Count], [Updated_By], [Contract_Type_Id], [Is_Sick_Time_Accrual], [Is_Apply_Producers_Week]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [ix_Hg_Contract_Contract_Expiration_Date] ON [CapsPay].[Hg_Contract] ([Contract_Expiration_Date]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [ix_Hg_Contract_Is_Deleted_Is_Home_Plan] ON [CapsPay].[Hg_Contract] ([Is_Deleted], [Is_Home_Plan]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Contract_Am_Contract_Type] ON [CapsPay].[Hg_Contract] ([Am_Contract_Type]) INCLUDE ([Contract_Name], [Description], [Contract_Type_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Contract_Is_Deleted] ON [CapsPay].[Hg_Contract] ([Is_Deleted]) INCLUDE ([Contract_Type_Id], [Contract_Name], [Am_Contract_Type], [Is_Force_Prem_Ot_Based_10], [Is_Apply_Producers_Week]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Hg_Contract] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Contract_Contract_Type_Id_Hg_Contract_Type] FOREIGN KEY ([Contract_Type_Id]) REFERENCES [CapsPay].[Hg_Contract_Type] ([Contract_Type_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Hg_Contract]
ON [CapsPay].[Hg_Contract]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Hg_Contract
    (
        Contract_Id,
        Contract_Name,
        Description,
        Time_Rounding_Punch_Mins,
        Time_Rounding_Day_Mins,
        Ot_Rounding_Mins,
        Is_Gold_Time_Supported,
        Travel_Hours_Min,
        Travel_Hours_Max,
        Am_Contract_Type,
        Is_Prev_Wk_Consec_Days,
        Is_Sunday_Is_Day_7,
        Is_Calc_Fringes,
        Is_Hire_Locations_Not_Required,
        Is_Same_Bump_On_Premium_Day,
        Is_Ndb_Allowed,
        Is_Half_Day_Allowed,
        Is_Force_Prem_Ot_Based_10,
        Is_Hide_Drive_Time,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By,
        Is_Non_Union,
        Contract_Type_Id,
        Is_Sick_Time_Accrual,
        Is_Active,
        Is_Apply_Producers_Week,
        is_display_employer_contributions,
        Is_Hide_Unpaid_Travel,
        DGA_Agreement_Code,
        Is_Home_Plan,
        Is_Soh_Applies,
        Scale_Notes,
        Rule_Notes,
        Fringe_Notes,
        Contract_Expiration_Date,
        Is_At_Scale,
        Is_MDR_Applies,
		Is_Do_Not_Show_Sick_Time
    )
    SELECT dd.Contract_Id,
           dd.Contract_Name,
           dd.Description,
           dd.Time_Rounding_Punch_Mins,
           dd.Time_Rounding_Day_Mins,
           dd.Ot_Rounding_Mins,
           dd.Is_Gold_Time_Supported,
           dd.Travel_Hours_Min,
           dd.Travel_Hours_Max,
           dd.Am_Contract_Type,
           dd.Is_Prev_Wk_Consec_Days,
           dd.Is_Sunday_Is_Day_7,
           dd.Is_Calc_Fringes,
           dd.Is_Hire_Locations_Not_Required,
           dd.Is_Same_Bump_On_Premium_Day,
           dd.Is_Ndb_Allowed,
           dd.Is_Half_Day_Allowed,
           dd.Is_Force_Prem_Ot_Based_10,
           dd.Is_Hide_Drive_Time,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By,
           dd.Is_Non_Union,
           dd.Contract_Type_Id,
           dd.Is_Sick_Time_Accrual,
           dd.Is_Active,
           dd.Is_Apply_Producers_Week,
           dd.is_display_employer_contributions,
           dd.Is_Hide_Unpaid_Travel,
           dd.DGA_Agreement_Code,
           dd.Is_Home_Plan,
           dd.Is_Soh_Applies,
           dd.Scale_Notes,
           dd.Rule_Notes,
           dd.Fringe_Notes,
           dd.Contract_Expiration_Date,
           dd.Is_At_Scale,
           dd.Is_MDR_Applies,
		   dd.Is_Do_Not_Show_Sick_Time
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Contract_Id = dd.Contract_Id
    WHERE (
              ISNULL(id.Contract_Name, '') != ISNULL(dd.Contract_Name, '')
              OR ISNULL(id.Description, '') != ISNULL(dd.Description, '')
              OR ISNULL(id.Time_Rounding_Punch_Mins, 0) != ISNULL(dd.Time_Rounding_Punch_Mins, 0)
              OR ISNULL(id.Time_Rounding_Day_Mins, 0) != ISNULL(dd.Time_Rounding_Day_Mins, 0)
              OR ISNULL(id.Ot_Rounding_Mins, 0) != ISNULL(dd.Ot_Rounding_Mins, 0)
              OR ISNULL(id.Is_Gold_Time_Supported, 0) != ISNULL(dd.Is_Gold_Time_Supported, 0)
              OR ISNULL(id.Travel_Hours_Min, 0) != ISNULL(dd.Travel_Hours_Min, 0)
              OR ISNULL(id.Travel_Hours_Max, 0) != ISNULL(dd.Travel_Hours_Max, 0)
              OR ISNULL(id.Am_Contract_Type, '') != ISNULL(dd.Am_Contract_Type, '')
              OR ISNULL(id.Is_Prev_Wk_Consec_Days, 0) != ISNULL(dd.Is_Prev_Wk_Consec_Days, 0)
              OR ISNULL(id.Is_Sunday_Is_Day_7, 0) != ISNULL(dd.Is_Sunday_Is_Day_7, 0)
              OR ISNULL(id.Is_Calc_Fringes, 0) != ISNULL(dd.Is_Calc_Fringes, 0)
              OR ISNULL(id.Is_Hire_Locations_Not_Required, 0) != ISNULL(dd.Is_Hire_Locations_Not_Required, 0)
              OR ISNULL(id.Is_Same_Bump_On_Premium_Day, 0) != ISNULL(dd.Is_Same_Bump_On_Premium_Day, 0)
              OR ISNULL(id.Is_Ndb_Allowed, 0) != ISNULL(dd.Is_Ndb_Allowed, 0)
              OR ISNULL(id.Is_Half_Day_Allowed, 0) != ISNULL(dd.Is_Half_Day_Allowed, 0)
              OR ISNULL(id.Is_Force_Prem_Ot_Based_10, 0) != ISNULL(dd.Is_Force_Prem_Ot_Based_10, 0)
              OR ISNULL(id.Is_Hide_Drive_Time, 0) != ISNULL(dd.Is_Hide_Drive_Time, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Is_Non_Union, 0) != ISNULL(dd.Is_Non_Union, 0)
              OR ISNULL(id.Contract_Type_Id, 0) != ISNULL(dd.Contract_Type_Id, 0)
              OR ISNULL(id.Is_Sick_Time_Accrual, 0) != ISNULL(dd.Is_Sick_Time_Accrual, 0)
              OR ISNULL(id.Is_Active, 0) != ISNULL(dd.Is_Active, 0)
              OR ISNULL(id.Is_Apply_Producers_Week, 0) != ISNULL(dd.Is_Apply_Producers_Week, 0)
              OR ISNULL(id.is_display_employer_contributions, 0) != ISNULL(dd.is_display_employer_contributions, 0)
              OR ISNULL(id.Is_Hide_Unpaid_Travel, 0) != ISNULL(dd.Is_Hide_Unpaid_Travel, 0)
              OR ISNULL(id.DGA_Agreement_Code, '') != ISNULL(dd.DGA_Agreement_Code, '')
              OR ISNULL(id.Is_Home_Plan, 0) != ISNULL(dd.Is_Home_Plan, 0)
              OR ISNULL(id.Is_Soh_Applies, 0) != ISNULL(dd.Is_Soh_Applies, 0)
              OR ISNULL(id.Scale_Notes, '') != ISNULL(dd.Scale_Notes, '')
              OR ISNULL(id.Rule_Notes, '') != ISNULL(dd.Rule_Notes, '')
              OR ISNULL(id.Fringe_Notes, '') != ISNULL(dd.Fringe_Notes, '')
              OR ISNULL(id.Contract_Expiration_Date, '') != ISNULL(dd.Contract_Expiration_Date, '')
              OR ISNULL(id.Is_At_Scale, 0) != ISNULL(dd.Is_At_Scale, 0)
              OR ISNULL(id.Is_MDR_Applies, 0) != ISNULL(dd.Is_MDR_Applies, 0)
              OR ISNULL(id.Is_Do_Not_Show_Sick_Time, 0) != ISNULL(dd.Is_Do_Not_Show_Sick_Time, 0)

          );
END;

GO