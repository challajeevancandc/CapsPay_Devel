SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [CapsPay].[Symmetry_Minimum_Wage_Industry_Type]
(
[Minimum_Wage_Industry_Type_Id] INT IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
[mwUid] VARCHAR(50) NULL,
[State] VARCHAR(50) NULL,
[Authority] VARCHAR(50) NULL,
[Authority_Type] VARCHAR(20) NULL,
[Rate] DECIMAL(18,4 ) NULL,
[Effective_Date] DATE NULL,
[Inherits] VARCHAR(20) NULL,
[Major_Type] VARCHAR(10) NULL,
[Industry_Type] VARCHAR(50) NULL,
[Minor_Type] VARCHAR(128) NULL,
[Details] VARCHAR(2000) NULL,
[Is_Deleted] INT NULL DEFAULT(0),
[Updated_On] DATETIME NULL,
[Created_On] DATETIME NULL,
[Updated_By] INT NULL,
[CREATED_By] INT NULL,
[Update_Count] [int] NULL DEFAULT(0),
CONSTRAINT [PK_Minimum_Wage_Industry_Type] PRIMARY KEY CLUSTERED 
(
	[Minimum_Wage_Industry_Type_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
);

CREATE NONCLUSTERED INDEX [IX_Symmetry_Minimum_Wage_Industry_Type] ON [CapsPay].[Symmetry_Minimum_Wage_Industry_Type]
(
	[mwUid] ASC,
	[Is_Deleted] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO


SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Symmetry_Minimum_Wage_Industry_Type]
ON [CapsPay].[Symmetry_Minimum_Wage_Industry_Type]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Symmetry_Minimum_Wage_Industry_Type (Minimum_Wage_Industry_Type_Id,
                                                                                   mwUid,
                                                                                   State,
                                                                                   Authority,
                                                                                   Authority_Type,
                                                                                   Rate,
                                                                                   Effective_Date,
                                                                                   Inherits,
                                                                                   Major_Type,
                                                                                   Industry_Type,
                                                                                   Minor_Type,
                                                                                   Details,
                                                                                   Is_Deleted,
                                                                                   Updated_On,
                                                                                   Created_On,
                                                                                   Updated_By,
                                                                                   CREATED_By,
                                                                                   Update_Count)
    SELECT      dd.Minimum_Wage_Industry_Type_Id,
                dd.mwUid,
                dd.State,
                dd.Authority,
                dd.Authority_Type,
                dd.Rate,
                dd.Effective_Date,
                dd.Inherits,
                dd.Major_Type,
                dd.Industry_Type,
                dd.Minor_Type,
                dd.Details,
                dd.Is_Deleted,
                dd.Updated_On,
                dd.Created_On,
                dd.Updated_By,
                dd.CREATED_By,
                dd.Update_Count
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Minimum_Wage_Industry_Type_Id = dd.Minimum_Wage_Industry_Type_Id
     WHERE      (   ISNULL(id.mwUid, '') != ISNULL(dd.mwUid, '')
               OR   ISNULL(id.State, '') != ISNULL(dd.State, '')
               OR   ISNULL(id.Authority, '') != ISNULL(dd.Authority, '')
               OR   ISNULL(id.Authority_Type, '') != ISNULL(dd.Authority_Type, '')
               OR   ISNULL(id.Rate, 0) != ISNULL(dd.Rate, 0)
               OR   ISNULL(id.Effective_Date, '') != ISNULL(dd.Effective_Date, '')
               OR   ISNULL(id.Inherits, '') != ISNULL(dd.Inherits, '')
               OR   ISNULL(id.Major_Type, '') != ISNULL(dd.Major_Type, '')
               OR   ISNULL(id.Industry_Type, '') != ISNULL(dd.Industry_Type, '')
               OR   ISNULL(id.Minor_Type, '') != ISNULL(dd.Minor_Type, '')
               OR   ISNULL(id.Details, '') != ISNULL(dd.Details, '')
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
               OR   ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
               OR   ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
               OR   ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
               OR   ISNULL(id.CREATED_By, 0) != ISNULL(dd.CREATED_By, 0)
               OR   ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0));
END;

GO