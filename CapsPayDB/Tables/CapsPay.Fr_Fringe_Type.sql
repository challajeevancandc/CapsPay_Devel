CREATE TABLE [CapsPay].[Fr_Fringe_Type]
(
[Fr_Fringe_Type_Id] [smallint] NOT NULL IDENTITY(158, 1) NOT FOR REPLICATION,
[Fringe_Type] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Fringe_Sub_Type] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Lia_Gl_Acct] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Print_Order] [int] NULL,
[Calc_Order] [int] NULL CONSTRAINT [DF_Fr_Fringe_Type_Calc_Order] DEFAULT ((0)),
[Is_Holiday] [bit] NULL CONSTRAINT [DF_Fr_Fringe_Type_Is_Holiday] DEFAULT ((0)),
[Is_Vacation] [bit] NULL CONSTRAINT [DF_Fr_Fringe_Type_Is_Vacation] DEFAULT ((0)),
[Is_Pension] [bit] NULL CONSTRAINT [DF_Fr_Fringe_Type_Is_Pension] DEFAULT ((0)),
[Is_Welfare] [bit] NULL CONSTRAINT [DF_Fr_Fringe_Type_Is_Welfare] DEFAULT ((0)),
[Is_Annuity] [bit] NULL CONSTRAINT [DF_Fr_Fringe_Type_Is_Annuity] DEFAULT ((0)),
[Is_401K] [bit] NULL CONSTRAINT [DF_Fr_Fringe_Type_Is_401K] DEFAULT ((0)),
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
[Is_Send_To_AP] [bit] NULL CONSTRAINT [DF_Fr_Fringe_Type_Is_Send_To_AP] DEFAULT ((0))
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Fr_Fringe_Type] PRIMARY KEY CLUSTERED 
(
	[Fr_Fringe_Type_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Fr_Fringe_Type] )
--)
--GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Fr_Fringe_Type]
ON [CapsPay].[Fr_Fringe_Type]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Caps_Pay_Payroll_History.HIST.Fr_Fringe_Type
    (
        Fr_Fringe_Type_Id,
        Fringe_Type,
        Fringe_Sub_Type,
        Description,
        Lia_Gl_Acct,
        Print_Order,
        Calc_Order,
        Is_Holiday,
        Is_Vacation,
        Is_Pension,
        Is_Welfare,
        Is_Annuity,
        Is_401K,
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
        Is_Send_To_AP
    )
    SELECT dd.Fr_Fringe_Type_Id,
           dd.Fringe_Type,
           dd.Fringe_Sub_Type,
           dd.Description,
           dd.Lia_Gl_Acct,
           dd.Print_Order,
           dd.Calc_Order,
           dd.Is_Holiday,
           dd.Is_Vacation,
           dd.Is_Pension,
           dd.Is_Welfare,
           dd.Is_Annuity,
           dd.Is_401K,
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
           dd.Is_Send_To_AP
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Fr_Fringe_Type_Id = dd.Fr_Fringe_Type_Id
    WHERE (
              ISNULL(id.Fringe_Type, '') != ISNULL(dd.Fringe_Type, '')
              OR ISNULL(id.Fringe_Sub_Type, '') != ISNULL(dd.Fringe_Sub_Type, '')
              OR ISNULL(id.Description, '') != ISNULL(dd.Description, '')
              OR ISNULL(id.Lia_Gl_Acct, '') != ISNULL(dd.Lia_Gl_Acct, '')
              OR ISNULL(id.Print_Order, 0) != ISNULL(dd.Print_Order, 0)
              OR ISNULL(id.Calc_Order, 0) != ISNULL(dd.Calc_Order, 0)
              OR ISNULL(id.Is_Holiday, 0) != ISNULL(dd.Is_Holiday, 0)
              OR ISNULL(id.Is_Vacation, 0) != ISNULL(dd.Is_Vacation, 0)
              OR ISNULL(id.Is_Pension, 0) != ISNULL(dd.Is_Pension, 0)
              OR ISNULL(id.Is_Welfare, 0) != ISNULL(dd.Is_Welfare, 0)
              OR ISNULL(id.Is_Annuity, 0) != ISNULL(dd.Is_Annuity, 0)
              OR ISNULL(id.Is_401K, 0) != ISNULL(dd.Is_401K, 0)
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
              OR ISNULL(id.Is_Send_To_AP, 0) != ISNULL(dd.Is_Send_To_AP, 0)
          );
END;
GO