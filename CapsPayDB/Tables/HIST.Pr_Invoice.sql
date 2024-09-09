CREATE TABLE [HIST].[Pr_Invoice]
(
[Invoice_Id] [bigint] NOT NULL,
[Invoice_Num] [bigint] NULL,
[Invoice_Group_Id] [bigint] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Payment_Due_On] [datetime] NULL,
[Is_Payment_On_Hold] [bit] NOT NULL,
[Credit_Terms] [varchar] (10),
[Invoice_Balance] [decimal] (18, 2) NOT NULL,
[Record_Inserted_Date] [DATETIME] NOT NULL CONSTRAINT [DF_Pr_Invoice_Record_Inserted_Date] DEFAULT ((GETDATE())),
[Sage_Exported_On] DATETIME NULL
)