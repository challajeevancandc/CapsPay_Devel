CREATE TABLE [CapsPay].[Sick_Time_Pay_Sheet]
(
[Sick_Time_Pay_Sheet_Id] [BIGINT] NOT NULL IDENTITY(1, 1) ,
[Pay_Sheet_Id] [BIGINT] NOT NULL,
[Sick_Time_Processed_History_Id] BIGINT  NOT NULL,
[Eor_Employee_Id] [int] NOT NULL,
[Is_Deleted] [bit] NOT NULL CONSTRAINT [DF_Sick_Time_Pay_Sheet_Is_Deleted] DEFAULT ((0)),
[Created_By] [int] NOT NULL,
[Created_On] [datetime] NOT  NULL CONSTRAINT [DF_Sick_Time_Pay_Sheet_Created_On]  DEFAULT (getdate()),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
)
GO
ALTER TABLE [CapsPay].[Sick_Time_Pay_Sheet] ADD CONSTRAINT [PK_Sick_Time_Pay_Sheet] PRIMARY KEY CLUSTERED ([Sick_Time_Pay_Sheet_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Sick_Time_Pay_Sheet] WITH NOCHECK ADD CONSTRAINT [FK_Sick_Time_Pay_Sheet_Pay_Sheet_Id_Ps_Pay_Sheet] FOREIGN KEY ([Pay_Sheet_Id]) REFERENCES [CapsPay].[Ps_Pay_Sheet] ([Pay_Sheet_Id])
GO
ALTER TABLE [CapsPay].[Sick_Time_Pay_Sheet] WITH NOCHECK ADD CONSTRAINT [FK_Sick_Time_Pay_Sheet_Sick_Time_Processed_History_Id_Sick_Time_Accrual_Processed_History_Data] FOREIGN KEY ([Sick_Time_Processed_History_Id]) REFERENCES [CapsPay].[Sick_Time_Accrual_Processed_History_Data] ([Processeed_History_Id])
GO
ALTER TABLE [CapsPay].[Sick_Time_Pay_Sheet] WITH NOCHECK ADD CONSTRAINT [FK_Sick_Time_Pay_Sheet_Created_By_Sys_Security_User] FOREIGN KEY ([Created_By]) REFERENCES [CapsPay].[Sys_Security_User] ([Security_User_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Sick_Time_Pay_Sheet]
ON [CapsPay].[Sick_Time_Pay_Sheet]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON 
    INSERT INTO Hist.Sick_Time_Pay_Sheet
    (
			Sick_Time_Pay_Sheet_Id,
			Pay_Sheet_Id,
			Sick_Time_Processed_History_Id,
			Eor_Employee_Id,
			Is_Deleted,
			Created_By,
			Created_On,
			Updated_On,
			Updated_By
    )
    SELECT  dd.Sick_Time_Pay_Sheet_Id,
			dd.Pay_Sheet_Id,
			dd.Sick_Time_Processed_History_Id,
			dd.Eor_Employee_Id,
			dd.Is_Deleted,
			dd.Created_By,
			dd.Created_On,
			dd.Updated_On,
			dd.Updated_By	
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Sick_Time_Pay_Sheet_Id = dd.Sick_Time_Pay_Sheet_Id
    WHERE (
              ISNULL(id.Sick_Time_Processed_History_Id, 0)	!= ISNULL(dd.Sick_Time_Processed_History_Id, 0)
              OR ISNULL(id.Pay_Sheet_Id, 0)			!= ISNULL(dd.Pay_Sheet_Id, 0)
              OR ISNULL(id.Eor_Employee_Id, 0)		!= ISNULL(dd.Eor_Employee_Id, 0)
              OR ISNULL(id.Is_Deleted, 0)			!= ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Created_By, 0)			!= ISNULL(dd.Created_By, 0)
              OR ISNULL(id.Created_On, '')			!= ISNULL(dd.Created_On, '')
              OR ISNULL(id.Updated_On, '')			!= ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0)			!= ISNULL(dd.Updated_By, 0)
          );
END;
GO