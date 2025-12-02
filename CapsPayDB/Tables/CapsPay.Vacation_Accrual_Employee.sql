CREATE TABLE [CapsPay].[Vacation_Accrual_Employee]
    (
        Vacation_Accrual_Employee_Id INT            IDENTITY(1, 1),
        Eor_Employee_Id              INT            NOT NULL,
        Client_Id                    INT            NOT NULL,
        Last_Paysheet_Id             BIGINT         NOT NULL,
        Hire_Date       DATE           NOT NULL,
        Worked_Hours                 DECIMAL(18, 6) NOT NULL
            CONSTRAINT DF_Vacation_Accrual_Employee_Worked_Hours
                DEFAULT ((0.00)),
        Vacation_Accrued             DECIMAL(18, 6) NOT NULL
            CONSTRAINT DF_Vacation_Accrual_Employee_Vacation_Accrued
                DEFAULT ((0.00)),
        Vacation_Taken               DECIMAL(18, 6) NOT NULL
            CONSTRAINT DF_Vacation_Accrual_Employee_Vacation_Taken
                DEFAULT ((0.00)),
        Paysheet_Hours               DECIMAL(18, 6) NOT NULL
            CONSTRAINT DF_Vacation_Accrual_Employee_Paysheet_Hours
                DEFAULT ((0.00)),
        Paysheet_Accrued              DECIMAL(18, 6) NOT NULL
            CONSTRAINT DF_Vacation_Accrual_Employee_Paysheet_Accrued
                DEFAULT ((0.00)),
        Paysheet_Taken                DECIMAL(18, 6) NOT NULL
            CONSTRAINT DF_Vacation_Accrual_Employee_Paysheet_Taken
                DEFAULT ((0.00)),
        Is_Eligible                  BIT            NOT NULL
            CONSTRAINT DF_Vacation_Accrual_Employee_Is_Eligible
                DEFAULT ((0.00)),
        Is_Deleted                   BIT            NOT NULL
            CONSTRAINT DF_Vacation_Accrual_Employee_Is_Deleted
                DEFAULT ((0)),
        Updated_By                   INT            NOT NULL,
        Updated_On                   DATETIME       NOT NULL
            CONSTRAINT DF_Vacation_Accrual_Employee_Updated_On
                DEFAULT ((GETDATE())),
		Is_Exclude_From_Calculation BIT NOT NULL  CONSTRAINT DF_Vacation_Accrual_Employee_Is_Exclude_From_Calculation DEFAULT((0)),
		Is_Front_Loaded BIT NOT NULL  CONSTRAINT DF_Vacation_Accrual_Employee_Is_Front_Loaded DEFAULT((0)),
		Front_Load_Hours DECIMAL(9,4) NULL,
		Excess_Hours DECIMAL(18, 6),
		Is_Per_Pay_Period BIT NOT NULL CONSTRAINT DF_Vacation_Accrual_Employee_Is_Per_Pay_Period DEFAULT((0)),
		Flat_Units DECIMAL(18,6),
        Work_Period INT NULL 
    );
ALTER TABLE [CapsPay].[Vacation_Accrual_Employee] ADD CONSTRAINT [PK_Vacation_Accrual_Employee] PRIMARY KEY CLUSTERED  ([Vacation_Accrual_Employee_Id]) ON [PRIMARY]
GO

SET ANSI_NULLS ON;
GO

SET QUOTED_IDENTIFIER ON;
GO

CREATE TRIGGER [CapsPay].[utrig_vacation_accrual_employee]
ON [CapsPay].[Vacation_Accrual_Employee]
AFTER UPDATE
AS

BEGIN
SET NOCOUNT ON
    INSERT INTO HIST.Vacation_Accrual_Employee (Vacation_Accrual_Employee_Id,
                                                                         Eor_Employee_Id,
                                                                         Client_Id,
                                                                         Last_Paysheet_Id,
                                                                         Hire_Date,
                                                                         Worked_Hours,
                                                                         Vacation_Accrued,
                                                                         Vacation_Taken,
                                                                         Paysheet_Hours,
                                                                         Paysheet_Accrued,
                                                                         Paysheet_Taken,
                                                                         Is_Eligible,
                                                                         Is_Deleted,
                                                                         Updated_By,
                                                                         Updated_On,
																		 Is_Exclude_From_Calculation,
																		 Is_Front_Loaded,
																		 Front_Load_Hours,
																		 Excess_Hours,
																		 Is_Per_Pay_Period,
																		 Flat_Units,
                                                                         Work_Period)
    SELECT      dd.Vacation_Accrual_Employee_Id,
                dd.Eor_Employee_Id,
                dd.Client_Id,
                dd.Last_Paysheet_Id,
                dd.Hire_Date,
                dd.Worked_Hours,
                dd.Vacation_Accrued,
                dd.Vacation_Taken,
                dd.Paysheet_Hours,
                dd.Paysheet_Accrued,
                dd.Paysheet_Taken,
                dd.Is_Eligible,
                dd.Is_Deleted,
                dd.Updated_By,
                dd.Updated_On,
				dd.Is_Exclude_From_Calculation,
				dd.Is_Front_Loaded,
				dd.Front_Load_Hours,
				dd.Excess_Hours,
				dd.Is_Per_Pay_Period,
				dd.Flat_Units,
                dd.Work_Period
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Vacation_Accrual_Employee_Id = dd.Vacation_Accrual_Employee_Id
     WHERE      (   ISNULL(id.Eor_Employee_Id, 0) != ISNULL(dd.Eor_Employee_Id, 0)
               OR   ISNULL(id.Client_Id, 0) != ISNULL(dd.Client_Id, 0)
               OR   ISNULL(id.Last_Paysheet_Id, 0) != ISNULL(dd.Last_Paysheet_Id, 0)
               OR   ISNULL(id.Hire_Date, '') != ISNULL(dd.Hire_Date, '')
               OR   ISNULL(id.Worked_Hours, 0) != ISNULL(dd.Worked_Hours, 0)
               OR   ISNULL(id.Vacation_Accrued, 0) != ISNULL(dd.Vacation_Accrued, 0)
               OR   ISNULL(id.Vacation_Taken, 0) != ISNULL(dd.Vacation_Taken, 0)
               OR   ISNULL(id.Paysheet_Hours, 0) != ISNULL(dd.Paysheet_Hours, 0)
               OR   ISNULL(id.Paysheet_Accrued, 0) != ISNULL(dd.Paysheet_Accrued, 0)
               OR   ISNULL(id.Paysheet_Taken, 0) != ISNULL(dd.Paysheet_Taken, 0)
               OR   ISNULL(id.Is_Eligible, 0) != ISNULL(dd.Is_Eligible, 0)
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
               OR   ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
               OR   ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
			   OR   ISNULL(id.Is_Exclude_From_Calculation, 0) != ISNULL(dd.Is_Exclude_From_Calculation, 0)
			   OR   ISNULL(id.Is_Front_Loaded, 0) != ISNULL(dd.Is_Front_Loaded, 0)
			   OR   ISNULL(id.Front_Load_Hours, 0) != ISNULL(dd.Front_Load_Hours, 0)
			   OR   ISNULL(id.Excess_Hours, 0) != ISNULL(dd.Excess_Hours, 0))
			   OR   ISNULL(id.Is_Per_Pay_Period, 0) != ISNULL(dd.Is_Per_Pay_Period, 0)
			   OR   ISNULL(id.Flat_Units, 0) != ISNULL(dd.Flat_Units, 0)
               OR   ISNULL(id.Work_Period, 0) != ISNULL(dd.Work_Period, 0));
END;
GO
