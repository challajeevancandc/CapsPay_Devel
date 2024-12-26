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
[Is_Home_Plan] [bit] NOT NULL CONSTRAINT [DF_Hg_Contract_Is_Home_Plan] DEFAULT ((0)),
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
