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
GO