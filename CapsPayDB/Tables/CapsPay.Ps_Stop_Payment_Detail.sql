CREATE TABLE [CapsPay].[Ps_Stop_Payment_Detail](
	[Stop_Payment_Detail_Id] [bigint] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
	[Stop_Payment_Header_Id] [bigint] NULL,
	[Ps_Payment_Id] [bigint] NULL,
	[Check_Number] [int] NULL,
	[Request_Date] [datetime] NULL,
	[Stop_Payment_Action_Type] [varchar](1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Expire_Date] [datetime] NULL,
	[Status_Out] [int] NULL,
	[Status_Description] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Created_On] [datetime] NULL,
	[Created_By] [int] NULL,
	[Updated_On] [datetime] NULL,
	[Updated_By] [int] NULL,
	[Update_Count] [int] NULL,
	[Is_Deleted] [bit] NULL,
 CONSTRAINT [Pk_Stop_Payment_Detail_Id] PRIMARY KEY CLUSTERED 
(
	[Stop_Payment_Detail_Id] ASC
)
) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Stop_Payment_Detail_Stop_Payment_Header_Id_Ps_Payment_Id_Is_Deleted] ON [CapsPay].[Ps_Stop_Payment_Detail] ([Stop_Payment_Header_Id], [Ps_Payment_Id], [Is_Deleted]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Stop_Payment_Detail_Ps_Payment_Id_Is_Deleted] ON [CapsPay].[Ps_Stop_Payment_Detail] (  Ps_Payment_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Stop_Payment_Header_Id )  WITH (  PAD_INDEX = OFF ,FILLFACTOR = 90   ,SORT_IN_TEMPDB = ON , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = OFF , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  ) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Stop_Payment_Detail_Check_Number] ON [CapsPay].[Ps_Stop_Payment_Detail] ([Stop_Payment_Detail_Id] ASC) INCLUDE([Check_Number]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Stop_Payment_Detail_Ps_Payment_Id_Check_Number_Stop_Payment_Action_Type] ON [CapsPay].[Ps_Stop_Payment_Detail] ([Check_Number],[Stop_Payment_Action_Type]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Ps_Stop_Payment_Detail]  WITH NOCHECK ADD  CONSTRAINT [FK_Ps_Stop_Payment_Header_Id] FOREIGN KEY([Stop_Payment_Header_Id]) REFERENCES [CapsPay].[Ps_Stop_Payment_Header] ([Stop_Payment_Header_Id]) 
GO
ALTER TABLE [CapsPay].[Ps_Stop_Payment_Detail]  WITH NOCHECK ADD  CONSTRAINT [FK_Ps_Payment_Id] FOREIGN KEY([Ps_Payment_Id]) REFERENCES [CapsPay].[Ps_Payment] ([Ps_Payment_Id]);
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Ps_Stop_Payment_Detail]
ON [CapsPay].[Ps_Stop_Payment_Detail]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON 
    INSERT INTO Caps_Pay_Payroll_History.HIST.Ps_Stop_Payment_Detail
    (
        Stop_Payment_Detail_Id,
        Stop_Payment_Header_Id,
        Ps_Payment_Id,
        Check_Number,
        Request_Date,
        Stop_Payment_Action_Type,
        Expire_Date,
        Status_Out,
        Status_Description,
        Created_On,
        Created_By,
        Updated_On,
        Updated_By,
        Update_Count,
        Is_Deleted
    )
    SELECT dd.Stop_Payment_Detail_Id,
           dd.Stop_Payment_Header_Id,
           dd.Ps_Payment_Id,
           dd.Check_Number,
           dd.Request_Date,
           dd.Stop_Payment_Action_Type,
           dd.Expire_Date,
           dd.Status_Out,
           dd.Status_Description,
           dd.Created_On,
           dd.Created_By,
           dd.Updated_On,
           dd.Updated_By,
           dd.Update_Count,
           dd.Is_Deleted
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Stop_Payment_Detail_Id = dd.Stop_Payment_Detail_Id
    WHERE (
              ISNULL(id.Stop_Payment_Header_Id, 0) != ISNULL(dd.Stop_Payment_Header_Id, 0)
              OR ISNULL(id.Ps_Payment_Id, 0) != ISNULL(dd.Ps_Payment_Id, 0)
              OR ISNULL(id.Check_Number, 0) != ISNULL(dd.Check_Number, 0)
              OR ISNULL(id.Request_Date, '') != ISNULL(dd.Request_Date, '')
              OR ISNULL(id.Stop_Payment_Action_Type, '') != ISNULL(dd.Stop_Payment_Action_Type, '')
              OR ISNULL(id.Expire_Date, '') != ISNULL(dd.Expire_Date, '')
              OR ISNULL(id.Status_Out, 0) != ISNULL(dd.Status_Out, 0)
              OR ISNULL(id.Status_Description, '') != ISNULL(dd.Status_Description, '')
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Created_By, 0) != ISNULL(dd.Created_By, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
          );
END;

GO