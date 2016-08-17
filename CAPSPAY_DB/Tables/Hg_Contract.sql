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
[Contract_Type_Id] [smallint] NULL
)
GO
ALTER TABLE [CapsPay].[Hg_Contract] ADD CONSTRAINT [PK_Hg_Contract] PRIMARY KEY CLUSTERED  ([Contract_Id])
GO
ALTER TABLE [CapsPay].[Hg_Contract] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Contract_Contract_Type_Id_Hg_Contract_Type] FOREIGN KEY ([Contract_Type_Id]) REFERENCES [CapsPay].[Hg_Contract_Type] ([Contract_Type_Id])
GO
