CREATE TABLE [CapsPay].[Ps_Stop_Payment_Status](
	[Stop_Payment_Status_Id] [int] IDENTITY(1, 1) NOT FOR REPLICATION NOT NULL,
	[Stop_Status] [varchar] (2) NULL,
	[Short_Description] [varchar](15) NULL,
	[Description] [varchar](50) NULL,
	[Sort_Order] [smallint] NULL,
	[Is_Deleted] [bit] NULL,
	[Update_Count] [int] NULL,
	[Created_On] [datetime] NULL,
	[Created_By] [int] NULL,
	[Updated_On] [datetime] NULL,
	[Updated_By] [int] NULL,
 CONSTRAINT [PK_Ps_Stop_Payment_Status] PRIMARY KEY CLUSTERED 
(
	[Stop_Payment_Status_Id] ASC
)
)
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Ps_Stop_Payment_Status]
ON [CapsPay].[Ps_Stop_Payment_Status]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON 
    INSERT INTO Caps_Pay_Payroll_History.HIST.Ps_Stop_Payment_Status
    (
        Stop_Payment_Status_Id,
        Stop_Status,
        Short_Description,
        Description,
        Sort_Order,
        Is_Deleted,
        Update_Count,
        Created_On,
        Created_By,
        Updated_On,
        Updated_By
    )
    SELECT dd.Stop_Payment_Status_Id,
           dd.Stop_Status,
           dd.Short_Description,
           dd.Description,
           dd.Sort_Order,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Created_On,
           dd.Created_By,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Stop_Payment_Status_Id = dd.Stop_Payment_Status_Id
    WHERE (
              ISNULL(id.Stop_Status, '') != ISNULL(dd.Stop_Status, '')
              OR ISNULL(id.Short_Description, '') != ISNULL(dd.Short_Description, '')
              OR ISNULL(id.Description, '') != ISNULL(dd.Description, '')
              OR ISNULL(id.Sort_Order, 0) != ISNULL(dd.Sort_Order, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Created_By, 0) != ISNULL(dd.Created_By, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;
GO