CREATE TABLE [CapsPay].[Ps_Stop_Payment_Header](
	[Stop_Payment_Header_Id] [bigint] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
	[Send_To_Bank_Date] [datetime] NULL,
	[File_Name] [varchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Bank_Id] [tinyint] NULL,
	[Total_Number_Of_Stops] [int] NULL,
	[Total_Amount_Of_Stops] [decimal] (18, 2) NULL,
	[Date_Processed] [datetime] NULL,
	[Created_On] [datetime] NULL,
	[Created_By] [int] NULL,
	[Updated_On] [datetime] NULL,
	[Updated_By] [int] NULL,
	[Update_Count] [int] NULL,
	[Is_Deleted] [bit] NULL,
 CONSTRAINT [Pk_Stop_Payment_Header_Id] PRIMARY KEY CLUSTERED 
(
	[Stop_Payment_Header_Id] ASC
)
) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Stop_Payment_Header_Bank_Id_Is_Deleted] ON [CapsPay].[Ps_Stop_Payment_Header] ([Bank_Id], [Is_Deleted]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Ps_Stop_Payment_Header]  WITH NOCHECK ADD  CONSTRAINT [FK_AA_Bank_Id] FOREIGN KEY([Bank_Id]) REFERENCES [CapsPay].[Aa_Bank] ([Bank_Id]);
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Ps_Stop_Payment_Header]
ON [CapsPay].[Ps_Stop_Payment_Header]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON 
    INSERT INTO Caps_Pay_Payroll_History.HIST.Ps_Stop_Payment_Header
    (
        Stop_Payment_Header_Id,
        Send_To_Bank_Date,
        File_Name,
        Bank_Id,
        Total_Number_Of_Stops,
        Total_Amount_Of_Stops,
        Date_Processed,
        Created_On,
        Created_By,
        Updated_On,
        Updated_By,
        Update_Count,
        Is_Deleted
    )
    SELECT dd.Stop_Payment_Header_Id,
           dd.Send_To_Bank_Date,
           dd.File_Name,
           dd.Bank_Id,
           dd.Total_Number_Of_Stops,
           dd.Total_Amount_Of_Stops,
           dd.Date_Processed,
           dd.Created_On,
           dd.Created_By,
           dd.Updated_On,
           dd.Updated_By,
           dd.Update_Count,
           dd.Is_Deleted
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Stop_Payment_Header_Id = dd.Stop_Payment_Header_Id
    WHERE (
              ISNULL(id.Send_To_Bank_Date, '') != ISNULL(dd.Send_To_Bank_Date, '')
              OR ISNULL(id.File_Name, '') != ISNULL(dd.File_Name, '')
              OR ISNULL(id.Bank_Id, 0) != ISNULL(dd.Bank_Id, 0)
              OR ISNULL(id.Total_Number_Of_Stops, 0) != ISNULL(dd.Total_Number_Of_Stops, 0)
              OR ISNULL(id.Total_Amount_Of_Stops, 0) != ISNULL(dd.Total_Amount_Of_Stops, 0)
              OR ISNULL(id.Date_Processed, '') != ISNULL(dd.Date_Processed, '')
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Created_By, 0) != ISNULL(dd.Created_By, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
          );
END;
GO