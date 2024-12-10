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
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Cl_Client_Protocol]
ON [CapsPay].[Cl_Client_Protocol]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Cl_Client_Protocol
    (
        Client_Protocol_Id,
        Client_Id,
        Description,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By,
        Client_Contacts,
        Check_Delivery,
        Other_Check_Delivery,
        Invoice_Delivery,
        Other_Invoice_Delivery,
        Is_Non_Union_Only,
        Signatory_To,
        Is_Upload_Files,
        Upload_File_Type,
        Is_Line_Numbers,
        Is_Uses_Interface,
        Interface_Format,
        Uses_Software,
        Etc_Used_For,
        Is_Set_Work_Week,
        Work_Week,
        Egnyte_Folder_Name,
        Is_Accepts_Non_Union_Guarantees,
        Is_Round_To_The_Penny,
        Additional_Processing_Protocol,
        Questions_Sent_To,
        Audit_Is_Sent_To,
        Find_Approval_Is_From,
        Invoice_Is_Sent_To,
        Client_Terms,
        Regular_Payroll_Release_Date,
        Client_Setup_Notes,
        Clerks,
        Coordinators,
        Duplicate_Checking_For_All,
        Notes_Processing,
        FR_First_Follow_Up_Hours,
        FR_Follow_Up_Hours,
        Client_Services_Notes
    )
    SELECT dd.Client_Protocol_Id,
           dd.Client_Id,
           dd.Description,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By,
           dd.Client_Contacts,
           dd.Check_Delivery,
           dd.Other_Check_Delivery,
           dd.Invoice_Delivery,
           dd.Other_Invoice_Delivery,
           dd.Is_Non_Union_Only,
           dd.Signatory_To,
           dd.Is_Upload_Files,
           dd.Upload_File_Type,
           dd.Is_Line_Numbers,
           dd.Is_Uses_Interface,
           dd.Interface_Format,
           dd.Uses_Software,
           dd.Etc_Used_For,
           dd.Is_Set_Work_Week,
           dd.Work_Week,
           dd.Egnyte_Folder_Name,
           dd.Is_Accepts_Non_Union_Guarantees,
           dd.Is_Round_To_The_Penny,
           dd.Additional_Processing_Protocol,
           dd.Questions_Sent_To,
           dd.Audit_Is_Sent_To,
           dd.Find_Approval_Is_From,
           dd.Invoice_Is_Sent_To,
           dd.Client_Terms,
           dd.Regular_Payroll_Release_Date,
           dd.Client_Setup_Notes,
           dd.Clerks,
           dd.Coordinators,
           dd.Duplicate_Checking_For_All,
           dd.Notes_Processing,
           dd.FR_First_Follow_Up_Hours,
           dd.FR_Follow_Up_Hours,
           dd.Client_Services_Notes
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Client_Protocol_Id = dd.Client_Protocol_Id
    WHERE (
              ISNULL(id.Client_Id, 0) != ISNULL(dd.Client_Id, 0)
              OR ISNULL(id.Description, '') != ISNULL(dd.Description, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Client_Contacts, '') != ISNULL(dd.Client_Contacts, '')
              OR ISNULL(id.Check_Delivery, '') != ISNULL(dd.Check_Delivery, '')
              OR ISNULL(id.Other_Check_Delivery, '') != ISNULL(dd.Other_Check_Delivery, '')
              OR ISNULL(id.Invoice_Delivery, '') != ISNULL(dd.Invoice_Delivery, '')
              OR ISNULL(id.Other_Invoice_Delivery, '') != ISNULL(dd.Other_Invoice_Delivery, '')
              OR ISNULL(id.Is_Non_Union_Only, 0) != ISNULL(dd.Is_Non_Union_Only, 0)
              OR ISNULL(id.Signatory_To, '') != ISNULL(dd.Signatory_To, '')
              OR ISNULL(id.Is_Upload_Files, 0) != ISNULL(dd.Is_Upload_Files, 0)
              OR ISNULL(id.Upload_File_Type, '') != ISNULL(dd.Upload_File_Type, '')
              OR ISNULL(id.Is_Line_Numbers, 0) != ISNULL(dd.Is_Line_Numbers, 0)
              OR ISNULL(id.Is_Uses_Interface, 0) != ISNULL(dd.Is_Uses_Interface, 0)
              OR ISNULL(id.Interface_Format, '') != ISNULL(dd.Interface_Format, '')
              OR ISNULL(id.Uses_Software, 0) != ISNULL(dd.Uses_Software, 0)
              OR ISNULL(id.Etc_Used_For, 0) != ISNULL(dd.Etc_Used_For, 0)
              OR ISNULL(id.Is_Set_Work_Week, 0) != ISNULL(dd.Is_Set_Work_Week, 0)
              OR ISNULL(id.Work_Week, '') != ISNULL(dd.Work_Week, '')
              OR ISNULL(id.Egnyte_Folder_Name, '') != ISNULL(dd.Egnyte_Folder_Name, '')
              OR ISNULL(id.Is_Accepts_Non_Union_Guarantees, 0) != ISNULL(dd.Is_Accepts_Non_Union_Guarantees, 0)
              OR ISNULL(id.Is_Round_To_The_Penny, 0) != ISNULL(dd.Is_Round_To_The_Penny, 0)
              OR ISNULL(id.Additional_Processing_Protocol, '') != ISNULL(dd.Additional_Processing_Protocol, '')
              OR ISNULL(id.Questions_Sent_To, '') != ISNULL(dd.Questions_Sent_To, '')
              OR ISNULL(id.Audit_Is_Sent_To, '') != ISNULL(dd.Audit_Is_Sent_To, '')
              OR ISNULL(id.Find_Approval_Is_From, '') != ISNULL(dd.Find_Approval_Is_From, '')
              OR ISNULL(id.Invoice_Is_Sent_To, '') != ISNULL(dd.Invoice_Is_Sent_To, '')
              OR ISNULL(id.Client_Terms, '') != ISNULL(dd.Client_Terms, '')
              OR ISNULL(id.Regular_Payroll_Release_Date, '') != ISNULL(dd.Regular_Payroll_Release_Date, '')
              OR ISNULL(id.Client_Setup_Notes, '') != ISNULL(dd.Client_Setup_Notes, '')
              OR ISNULL(id.Clerks, '') != ISNULL(dd.Clerks, '')
              OR ISNULL(id.Coordinators, '') != ISNULL(dd.Coordinators, '')
              OR ISNULL(id.Duplicate_Checking_For_All, '') != ISNULL(dd.Duplicate_Checking_For_All, '')
              OR ISNULL(id.Notes_Processing, '') != ISNULL(dd.Notes_Processing, '')
              OR ISNULL(id.FR_First_Follow_Up_Hours, 0) != ISNULL(dd.FR_First_Follow_Up_Hours, 0)
              OR ISNULL(id.FR_Follow_Up_Hours, 0) != ISNULL(dd.FR_Follow_Up_Hours, 0)
              OR ISNULL(id.Client_Services_Notes, '') != ISNULL(dd.Client_Services_Notes, '')
          );
END;

GO
