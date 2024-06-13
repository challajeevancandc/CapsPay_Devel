CREATE TABLE [CapsPay].[Pr_Futa_Credit_Reduction_Billing]
(
[Futa_Credit_Reduction_Billing_Id] [smallint] NOT NULL IDENTITY(114, 1) NOT FOR REPLICATION,
[State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Year] [int] NULL,
[Rate] [decimal] (16, 6) NULL,
[Effective_Date] [date] NULL CONSTRAINT [DF_Pr_Futa_Credit_Reduction_Billing_Effective_Date] DEFAULT ('2001-01-01'),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Pr_Futa_Credit_Reduction_Billing_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Pr_Futa_Credit_Reduction_Billing_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Pr_Futa_Credit_Reduction_Billingn] PRIMARY KEY CLUSTERED
(
	[Futa_Credit_Reduction_Billing_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Pr_Futa_Credit_Reduction_Billing] )
--)
--GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Pr_Futa_Credit_Reduction_Billing]
ON [CapsPay].[Pr_Futa_Credit_Reduction_Billing]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Pr_Futa_Credit_Reduction_Billing
    (
        Futa_Credit_Reduction_Billing_Id,
        State,
        Year,
        Rate,
        Effective_Date,
        Is_Deleted,
        Update_Count,
        Created_On,
        Updated_On,
        Updated_By
    )
    SELECT dd.Futa_Credit_Reduction_Billing_Id,
           dd.State,
           dd.Year,
           dd.Rate,
           dd.Effective_Date,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Created_On,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Futa_Credit_Reduction_Billing_Id = dd.Futa_Credit_Reduction_Billing_Id
    WHERE (
              ISNULL(id.State, '') != ISNULL(dd.State, '')
              OR ISNULL(id.Year, 0) != ISNULL(dd.Year, 0)
              OR ISNULL(id.Rate, 0) != ISNULL(dd.Rate, 0)
              OR ISNULL(id.Effective_Date, '') != ISNULL(dd.Effective_Date, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;

GO