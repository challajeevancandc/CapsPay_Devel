CREATE TABLE [CapsPay].[Eo_Eor_Employee_Emergency_Contact]
(
[Eor_Employee_Emergency_Contact_Id] [bigint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Eor_Employee_Id] [int] NULL,
[Last_Name] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[First_Name] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Middle_Initial] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Addr_Line_1] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Addr_Line_2] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[City] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[State] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Zip] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Country] [varchar] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Home_Phone] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Day_Phone] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Mobile_Phone] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Relationship] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Eo_Eor_Employee_Emergency_Contact_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Eo_Eor_Employee_Emergency_Contact_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_Emergency_Contact] ADD CONSTRAINT [PK_Eo_Eor_Employee_Emergency_Contact] PRIMARY KEY CLUSTERED ([Eor_Employee_Emergency_Contact_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_Emergency_Contact] WITH NOCHECK ADD CONSTRAINT [FK_Eo_Eor_Employee_Emergency_Contact_Eor_Employee_Eo_Eor_Employee] FOREIGN KEY ([Eor_Employee_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee] ([Eor_Employee_Id])
GO


