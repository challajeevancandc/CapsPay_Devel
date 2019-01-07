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
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Client_Employee_Sick_Time_Accrual] ADD CONSTRAINT [PK__Client_E__31F920790A6C8FA3] PRIMARY KEY CLUSTERED  ([Client_Employee_Sick_Time_Accrual_Id]) ON [PRIMARY]
GO