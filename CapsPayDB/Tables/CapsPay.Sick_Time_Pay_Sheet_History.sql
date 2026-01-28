
CREATE TABLE [CapsPay].[Sick_Time_Pay_Sheet_History]
(
[Sick_Time_Pay_Sheet_History_Id] [bigint] NOT NULL IDENTITY(1, 1) ,
[Pay_Sheet_Id] [bigint] NOT NULL,
[Sick_Time_Processed_History_Id] BIGINT  NOT NULL,
[Eor_Employee_Id] [int] NOT NULL,
[Is_Deleted] [bit] NOT NULL,
[Created_By] [int] NOT NULL,
[Created_On] [datetime] NOT  NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
)
GO
ALTER TABLE [CapsPay].[Sick_Time_Pay_Sheet_History] ADD CONSTRAINT [PK_Sick_Time_Pay_Sheet_History] PRIMARY KEY CLUSTERED ([Sick_Time_Pay_Sheet_History_Id]) ON [PRIMARY]
