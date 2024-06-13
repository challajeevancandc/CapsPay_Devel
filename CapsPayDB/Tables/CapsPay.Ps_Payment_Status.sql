SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE CapsPay.Ps_Payment_Status (
	[Payment_Status_Id] [int] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
	[Payment_Status_Type] [varchar](20) NULL,
	[Short_Description] [varchar](30) NULL,
	[Description] [varchar](50) NULL,
	[Sort_Order] INT NULL,
	[Is_Deleted] [bit] NULL,
	[Created_On] [datetime] NULL,
	[Created_By] [int] NULL,
	[Updated_On] [datetime] NULL,
	[Updated_By] [int] NULL,
	[Update_Count] [int] NULL
 CONSTRAINT [PK_Ps_Payment_Status] PRIMARY KEY CLUSTERED 
(
	[Payment_Status_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Ps_Payment_Status]
ON [CapsPay].[Ps_Payment_Status]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON 
    INSERT INTO Caps_Pay_Payroll_History.HIST.Ps_Payment_Status
    (
        Payment_Status_Id,
        Payment_Status_Type,
        Short_Description,
        Description,
        Sort_Order,
        Is_Deleted,
        Created_On,
        Created_By,
        Updated_On,
        Updated_By,
        Update_Count
    )
    SELECT dd.Payment_Status_Id,
           dd.Payment_Status_Type,
           dd.Short_Description,
           dd.Description,
           dd.Sort_Order,
           dd.Is_Deleted,
           dd.Created_On,
           dd.Created_By,
           dd.Updated_On,
           dd.Updated_By,
           dd.Update_Count
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Payment_Status_Id = dd.Payment_Status_Id
    WHERE (
              ISNULL(id.Payment_Status_Type, '') != ISNULL(dd.Payment_Status_Type, '')
              OR ISNULL(id.Short_Description, '') != ISNULL(dd.Short_Description, '')
              OR ISNULL(id.Description, '') != ISNULL(dd.Description, '')
              OR ISNULL(id.Sort_Order, 0) != ISNULL(dd.Sort_Order, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Created_By, 0) != ISNULL(dd.Created_By, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
          );
END;
GO

