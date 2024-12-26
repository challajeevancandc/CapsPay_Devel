CREATE TABLE [CapsPay].[Cl_Client_Protocol]
(
[Client_Protocol_Id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Client_Id] [int] NULL,
[Description] [VARCHAR](1000) NULL,
[Is_Deleted] [BIT] NULL,
[Update_Count] [INT] NULL,
[Updated_On] [DATETIME] NULL,
[Updated_By] [INT] NULL,
[Client_Contacts] [VARCHAR](500) NULL,
[Check_Delivery] [VARCHAR](50) NULL,
[Other_Check_Delivery] [VARCHAR](500) NULL,
[Invoice_Delivery] [VARCHAR](50) NULL,
[Other_Invoice_Delivery] [VARCHAR](500) NULL,
[Is_Non_Union_Only] [BIT] NULL CONSTRAINT [Cl_Client_Protocol_Is_Non_Union_Only] DEFAULT ((0)),
[Signatory_To] [VARCHAR](500) NULL,
[Is_Upload_Files] [BIT] NULL CONSTRAINT [Cl_Client_Protocol_Is_Upload_Files] DEFAULT ((0)),
[Upload_File_Type] [VARCHAR](500) NULL,
[Is_Line_Numbers] [BIT] NULL CONSTRAINT [Cl_Client_Protocol_Is_Line_Numbers] DEFAULT ((0)),
[Is_Uses_Interface] [BIT] NULL CONSTRAINT [Cl_Client_Protocol_Is_Uses_Interface] DEFAULT ((0)),
[Interface_Format] [VARCHAR](500) NULL,
[Uses_Software] [TINYINT] NULL,
[Etc_Used_For] [TINYINT] NULL,
[Is_Set_Work_Week] [BIT] NULL CONSTRAINT [Cl_Client_Protocol_Is_Set_Work_Week] DEFAULT ((0)),
[Work_Week] [VARCHAR](500) NULL,
[Egnyte_Folder_Name] [VARCHAR](500) NULL,
[Is_Accepts_Non_Union_Guarantees] [BIT] NULL CONSTRAINT [Cl_Client_Protocol_Is_Accepts_Non_Union_Guarantees] DEFAULT ((0)),
[Is_Round_To_The_Penny] [BIT] NULL CONSTRAINT [Cl_Client_Protocol_Is_Round_To_The_Penny] DEFAULT ((0)),
[Additional_Processing_Protocol] [VARCHAR](2000) NULL,
[Questions_Sent_To] [VARCHAR](500) NULL,
[Audit_Is_Sent_To] [VARCHAR](500) NULL,
[Find_Approval_Is_From] [VARCHAR](500) NULL,
[Invoice_Is_Sent_To] [VARCHAR](500) NULL,
[Client_Terms] [VARCHAR](500) NULL,
[Regular_Payroll_Release_Date] [VARCHAR](500) NULL,
[Client_Setup_Notes] [VARCHAR](1000) NULL,
[Clerks] [VARCHAR](1000) NULL,
[Coordinators] [VARCHAR](1000) NULL,
[Duplicate_Checking_For_All] [VARCHAR](1000) NULL,
[Notes_Processing] [VARCHAR](1000) NULL,
[FR_First_Follow_Up_Hours] [SMALLINT] NOT NULL CONSTRAINT [Cl_Client_Protocol_FR_First_Follow_Up_Hours] DEFAULT ((72)),
[FR_Follow_Up_Hours] [SMALLINT] NOT NULL CONSTRAINT [Cl_Client_Protocol_FR_Follow_Up_Hours] DEFAULT ((48)),
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL,
[Client_Services_Notes] [VARCHAR](1000) NULL,
[Caps_Ext_Timecards] [BIT] NULL CONSTRAINT [Cl_Client_Protocol_Caps_Ext_Timecards] DEFAULT ((0)),
[Caps_Ext_Onboarding] [BIT] NULL CONSTRAINT [Cl_Client_Protocol_Caps_Ext_Onboarding] DEFAULT ((0)),
[Etc_Timecards] [BIT] NULL CONSTRAINT [Cl_Client_Protocol_Etc_Timecards] DEFAULT ((0)),
[Etc_Onboarding] [BIT] NULL CONSTRAINT [Cl_Client_Protocol_Etc_Onboarding] DEFAULT ((0)),
[Fps_Timecards] [BIT] NULL CONSTRAINT [Cl_Client_Protocol_Fps_Timecards] DEFAULT ((0)),
[Fps_Onboarding] [BIT] NULL CONSTRAINT [Cl_Client_Protocol_Fps_Onboarding] DEFAULT ((0)),
[Ttco_Timecards] [BIT] NULL CONSTRAINT [Cl_Client_Protocol_Ttco_Timecards] DEFAULT ((0)),
[Ttco_Onboarding] [BIT] NULL CONSTRAINT [Cl_Client_Protocol_Ttco_Onboarding] DEFAULT ((0))
 CONSTRAINT [PK_Cl_Client_Protocol] PRIMARY KEY CLUSTERED 
(
	[Client_Protocol_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cl_Client_Protocol] )
--)
--GO
--ALTER TABLE [CapsPay].[Cl_Client_Protocol] ADD CONSTRAINT [PK_Cl_Client_Protocol] PRIMARY KEY CLUSTERED  ([Client_Protocol_Id]) ON [PRIMARY]
--GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Protocol_Client_Id_Is_Deleted] ON [CapsPay].[Cl_Client_Protocol] ([Client_Id], [Is_Deleted]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cl_Client_Protocol] ADD CONSTRAINT [FK_Cl_Client_Protocol_Client_Id_Cl_Client] FOREIGN KEY ([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
