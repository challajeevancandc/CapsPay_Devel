CREATE TABLE [CapsPay].[Pool_Employee_Sick_Time_Accrual]
(
[Pool_Employee_Sick_Time_Accrual_Id] [bigint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Sick_Time_Rule_Id] [bigint] NOT NULL,
[Client_Sick_Time_Pool_Id] [int] NOT NULL,
[Eor_Employee_Id] [bigint] NOT NULL,
[Max_Accrual_Per_Year] [int] NULL,
[Is_Apply_Sick_Time] [bit] NULL CONSTRAINT [DF_Pool_Employee_Sick_Time_Accrual_Is_Apply_Sick_Time] DEFAULT ((1)),
[Updated_On] [datetime] NULL CONSTRAINT [DF_Pool_Employee_Sick_Time_Accrual_Updated_On] DEFAULT (getdate()),
[Updated_By] [int] NULL CONSTRAINT [DF_Pool_Employee_Sick_Time_Accrual_Updated_By] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Pool_Employee_Sick_Time_Accrual_Update_Count] DEFAULT ((0)),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Pool_Employee_Sick_Time_Accrual_Is_Deleted] DEFAULT ((0)),
[Available_Balance_Cap] [int] NOT NULL CONSTRAINT [DF_Pool_Employee_Sick_Time_Accrual_Available_Balance_Cap] DEFAULT ((0)),
[Front_Load_Hours] [int] NULL CONSTRAINT [DF_Pool_Employee_Sick_Time_Accrual_Front_Load_Hours] DEFAULT (NULL),
[Is_Force_Eligibility] [bit] NOT NULL CONSTRAINT [DF_Pool_Employee_Sick_Time_Accrual_Is_Force_Eligibility] DEFAULT ((0))
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Pool_Employee_Sick_Time_Accrual] ADD CONSTRAINT [PK_Pool_Employee_Sick_Time_Accrual] PRIMARY KEY CLUSTERED  ([Pool_Employee_Sick_Time_Accrual_Id]) ON [PRIMARY]
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Pool_Employee_Sick_Time_Accrual]
ON [CapsPay].[Pool_Employee_Sick_Time_Accrual]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON 
    INSERT INTO Caps_Pay_Payroll_History.HIST.Pool_Employee_Sick_Time_Accrual
    (
        Pool_Employee_Sick_Time_Accrual_Id,
        Sick_Time_Rule_Id,
        Client_Sick_Time_Pool_Id,
        Eor_Employee_Id,
        Max_Accrual_Per_Year,
        Is_Apply_Sick_Time,
        Updated_On,
        Updated_By,
        Update_Count,
        Is_Deleted,
        Available_Balance_Cap,
        Front_Load_Hours,
        Is_Force_Eligibility
    )
    SELECT dd.Pool_Employee_Sick_Time_Accrual_Id,
           dd.Sick_Time_Rule_Id,
           dd.Client_Sick_Time_Pool_Id,
           dd.Eor_Employee_Id,
           dd.Max_Accrual_Per_Year,
           dd.Is_Apply_Sick_Time,
           dd.Updated_On,
           dd.Updated_By,
           dd.Update_Count,
           dd.Is_Deleted,
           dd.Available_Balance_Cap,
           dd.Front_Load_Hours,
           dd.Is_Force_Eligibility
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Pool_Employee_Sick_Time_Accrual_Id = dd.Pool_Employee_Sick_Time_Accrual_Id
    WHERE (
              ISNULL(id.Sick_Time_Rule_Id, 0) != ISNULL(dd.Sick_Time_Rule_Id, 0)
              OR ISNULL(id.Client_Sick_Time_Pool_Id, 0) != ISNULL(dd.Client_Sick_Time_Pool_Id, 0)
              OR ISNULL(id.Eor_Employee_Id, 0) != ISNULL(dd.Eor_Employee_Id, 0)
              OR ISNULL(id.Max_Accrual_Per_Year, 0) != ISNULL(dd.Max_Accrual_Per_Year, 0)
              OR ISNULL(id.Is_Apply_Sick_Time, 0) != ISNULL(dd.Is_Apply_Sick_Time, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Available_Balance_Cap, 0) != ISNULL(dd.Available_Balance_Cap, 0)
              OR ISNULL(id.Front_Load_Hours, 0) != ISNULL(dd.Front_Load_Hours, 0)
              OR ISNULL(id.Is_Force_Eligibility, 0) != ISNULL(dd.Is_Force_Eligibility, 0)
          );
END;
GO