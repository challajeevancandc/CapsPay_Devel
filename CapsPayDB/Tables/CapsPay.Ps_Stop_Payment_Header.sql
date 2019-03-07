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
