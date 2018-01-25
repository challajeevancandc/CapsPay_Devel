CREATE TABLE [CapsPay].[Eo_Eor_Employee_I9]
(
[Eor_Employee_I9_Id] [bigint] NOT NULL IDENTITY(2302133, 1) NOT FOR REPLICATION,
[Eor_Employee_Id] [int] NULL,
[A_Document] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[A_Issuing_Authority] [varchar] (128) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[A_Document_Num] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[A_Expiry_Date] [date] NULL,
[B_Document] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[B_Issuing_Authority] [varchar] (128) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[B_Document_Num] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[B_Expiry_Date] [date] NULL,
[C_Document] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[C_Issuing_Authority] [varchar] (128) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[C_Document_Num] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[C_Expiry_Date] [date] NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Eo_Eor_Employee_I9_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Eo_Eor_Employee_I9_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_I9] ADD CONSTRAINT [PK_Eo_Eor_Employee_I9] PRIMARY KEY CLUSTERED  ([Eor_Employee_I9_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_I9_Eor_Employee_Id_Is_Deleted] ON [CapsPay].[Eo_Eor_Employee_I9] ([Eor_Employee_Id], [Is_Deleted]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_I9_Is_Deleted_Updated_By] ON [CapsPay].[Eo_Eor_Employee_I9] ([Is_Deleted], [Updated_By]) INCLUDE ([A_Document], [A_Document_Num], [A_Expiry_Date], [A_Issuing_Authority], [B_Document], [B_Document_Num], [B_Expiry_Date], [B_Issuing_Authority], [C_Document], [C_Document_Num], [C_Expiry_Date], [C_Issuing_Authority], [Created_On], [Eor_Employee_I9_Id], [Eor_Employee_Id], [Update_Count], [Updated_On]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_I9] WITH NOCHECK ADD CONSTRAINT [FK_Eo_Eor_Employee_I9_Eor_Employee_Id_Eo_Eor_Employee] FOREIGN KEY ([Eor_Employee_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee] ([Eor_Employee_Id])
GO
