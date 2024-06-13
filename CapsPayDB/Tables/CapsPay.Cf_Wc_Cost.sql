CREATE TABLE [CapsPay].[Cf_Wc_Cost](
	[Wc_Cost_Id] [int] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
	[Wc_Type_Id] [int] NULL,
	[State] [varchar](15) NULL,
	[Country] [varchar](25) NULL,
	[Year] [int] NULL,
	[Month_1] [decimal](16, 6) NULL,
	[Month_2] [decimal](16, 6) NULL,
	[Month_3] [decimal](16, 6) NULL,
	[Month_4] [decimal](16, 6) NULL,
	[Month_5] [decimal](16, 6) NULL,
	[Month_6] [decimal](16, 6) NULL,
	[Month_7] [decimal](16, 6) NULL,
	[Month_8] [decimal](16, 6) NULL,
	[Month_9] [decimal](16, 6) NULL,
	[Month_10] [decimal](16, 6) NULL,
	[Month_11] [decimal](16, 6) NULL,
	[Month_12] [decimal](16, 6) NULL,
	[Is_Deleted] [bit] NULL,
	[Update_Count] [int] NULL,
	[Created_On] [datetime] NULL,
	[Updated_On] [datetime] NULL,
	[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Cf_Wc_Cost] PRIMARY KEY CLUSTERED 
(
	[Wc_Cost_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cf_Wc_Cost] )
--)
--GO
CREATE NONCLUSTERED INDEX cf_wc_cost_idx ON [CapsPay].[Cf_Wc_Cost] ([State], [Country], [Year], [Is_Deleted]);
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Cf_Wc_Cost]
ON [CapsPay].[Cf_Wc_Cost]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Cf_Wc_Cost
    (
        Wc_Cost_Id,
        Wc_Type_Id,
        State,
        Country,
        Year,
        Month_1,
        Month_2,
        Month_3,
        Month_4,
        Month_5,
        Month_6,
        Month_7,
        Month_8,
        Month_9,
        Month_10,
        Month_11,
        Month_12,
        Is_Deleted,
        Update_Count,
        Created_On,
        Updated_On,
        Updated_By
    )
    SELECT dd.Wc_Cost_Id,
           dd.Wc_Type_Id,
           dd.State,
           dd.Country,
           dd.Year,
           dd.Month_1,
           dd.Month_2,
           dd.Month_3,
           dd.Month_4,
           dd.Month_5,
           dd.Month_6,
           dd.Month_7,
           dd.Month_8,
           dd.Month_9,
           dd.Month_10,
           dd.Month_11,
           dd.Month_12,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Created_On,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Wc_Cost_Id = dd.Wc_Cost_Id
    WHERE (
              ISNULL(id.Wc_Type_Id, 0) != ISNULL(dd.Wc_Type_Id, 0)
              OR ISNULL(id.State, '') != ISNULL(dd.State, '')
              OR ISNULL(id.Country, '') != ISNULL(dd.Country, '')
              OR ISNULL(id.Year, 0) != ISNULL(dd.Year, 0)
              OR ISNULL(id.Month_1, 0) != ISNULL(dd.Month_1, 0)
              OR ISNULL(id.Month_2, 0) != ISNULL(dd.Month_2, 0)
              OR ISNULL(id.Month_3, 0) != ISNULL(dd.Month_3, 0)
              OR ISNULL(id.Month_4, 0) != ISNULL(dd.Month_4, 0)
              OR ISNULL(id.Month_5, 0) != ISNULL(dd.Month_5, 0)
              OR ISNULL(id.Month_6, 0) != ISNULL(dd.Month_6, 0)
              OR ISNULL(id.Month_7, 0) != ISNULL(dd.Month_7, 0)
              OR ISNULL(id.Month_8, 0) != ISNULL(dd.Month_8, 0)
              OR ISNULL(id.Month_9, 0) != ISNULL(dd.Month_9, 0)
              OR ISNULL(id.Month_10, 0) != ISNULL(dd.Month_10, 0)
              OR ISNULL(id.Month_11, 0) != ISNULL(dd.Month_11, 0)
              OR ISNULL(id.Month_12, 0) != ISNULL(dd.Month_12, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
             
          );
END;
GO





