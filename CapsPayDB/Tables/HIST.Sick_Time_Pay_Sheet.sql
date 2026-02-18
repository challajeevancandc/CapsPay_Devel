CREATE TABLE [HIST].[Sick_Time_Pay_Sheet]
(
[Sick_Time_Pay_Sheet_Id] [BIGINT] NULL ,
[Pay_Sheet_Id] [bigint] NULL,
[Sick_Time_Processed_History_Id] BIGINT  NULL,
[Eor_Employee_Id] [int] NULL,
[Is_Deleted] [bit] NULL,
[Created_By] [int] NULL,
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Record_Inserted_Date] [datetime] NOT NULL  CONSTRAINT [DF_Sick_Time_Pay_Sheet_Record_Inserted_Date]  DEFAULT (getdate()),
) ON [PRIMARY]
GO
