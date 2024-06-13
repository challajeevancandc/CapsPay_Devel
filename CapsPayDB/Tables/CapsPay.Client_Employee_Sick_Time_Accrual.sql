CREATE TABLE [CapsPay].[Client_Employee_Sick_Time_Accrual]
(
[Client_Employee_Sick_Time_Accrual_Id] [bigint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Sick_Time_Rule_Id] [bigint] NOT NULL,
[Client_Id] [bigint] NOT NULL,
[Eor_Employee_Id] [bigint] NOT NULL,
[Max_Accrual_Per_Year] [int] NULL,
[Is_Apply_Sick_Time] [bit] NULL CONSTRAINT [DF__Client_Em__Is_Ap__3AA672C2] DEFAULT ((1)),
[Updated_On] [datetime] NULL CONSTRAINT [DF__Client_Em__Updat__3B9A96FB] DEFAULT (getdate()),
[Updated_By] [int] NULL CONSTRAINT [DF__Client_Em__Updat__3C8EBB34] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF__Client_Em__Updat__3D82DF6D] DEFAULT ((0)),
[Is_Deleted] [bit] NULL CONSTRAINT [DF__Client_Em__Is_De__3E7703A6] DEFAULT ((0)),
[Available_Balance_Cap] [int] NOT NULL CONSTRAINT [DF__Client_Em__Avail__153FE3E9] DEFAULT ((0)),
[Front_Load_Hours] [int] NULL CONSTRAINT [DF__Client_Em__Front__16340822] DEFAULT (NULL),
[Is_Force_Eligibility] [bit] NOT NULL CONSTRAINT [DF__Client_Employee_Sick_Time_Accrual_Is_Force_Eligibility] DEFAULT ((0))
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL,
 CONSTRAINT [PK_Client_Employee_Sick_Time_Accrual] PRIMARY KEY CLUSTERED 
(
	[Client_Employee_Sick_Time_Accrual_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Client_Employee_Sick_Time_Accrual] )
--)
--GO
--ALTER TABLE [CapsPay].[Client_Employee_Sick_Time_Accrual] ADD CONSTRAINT [PK__Client_E__31F920790A6C8FA3] PRIMARY KEY CLUSTERED  ([Client_Employee_Sick_Time_Accrual_Id]) ON [PRIMARY]
--GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Client_Employee_Sick_Time_Accrual]
ON [CapsPay].[Client_Employee_Sick_Time_Accrual]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Client_Employee_Sick_Time_Accrual
    (
        Client_Employee_Sick_Time_Accrual_Id,
        Sick_Time_Rule_Id,
        Client_Id,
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
    SELECT dd.Client_Employee_Sick_Time_Accrual_Id,
           dd.Sick_Time_Rule_Id,
           dd.Client_Id,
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
            ON id.Client_Employee_Sick_Time_Accrual_Id = dd.Client_Employee_Sick_Time_Accrual_Id
    WHERE (
              ISNULL(id.Sick_Time_Rule_Id, 0) != ISNULL(dd.Sick_Time_Rule_Id, 0)
              OR ISNULL(id.Client_Id, 0) != ISNULL(dd.Client_Id, 0)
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