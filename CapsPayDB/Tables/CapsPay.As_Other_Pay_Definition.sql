CREATE TABLE [CapsPay].[As_Other_Pay_Definition]
(
[Other_Pay_Definition_Id] [smallint] NOT NULL IDENTITY(23, 1) NOT FOR REPLICATION,
[Other_Pay_Code] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Am_Pay_Code] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Scale_Rate] [decimal] (16, 6) NULL,
[Is_Affects_Ot_Rate] [bit] NULL,
[Is_Pay_Using_Occ_Scale_Rate] [bit] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Is_Supplemental_Pay] [bit] NULL,
[is_affects_night_premium] [bit] NOT NULL CONSTRAINT [DF__As_Other___is_af__3ECC0961] DEFAULT ((0))
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_As_Other_Pay_Definition] PRIMARY KEY CLUSTERED 
(
	[Other_Pay_Definition_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[As_Other_Pay_Definition] )
--)
--GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_As_Other_Pay_Definition]
ON [CapsPay].[As_Other_Pay_Definition]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.As_Other_Pay_Definition
    (
        Other_Pay_Definition_Id,
        Other_Pay_Code,
        Description,
        Am_Pay_Code,
        Scale_Rate,
        Is_Affects_Ot_Rate,
        Is_Pay_Using_Occ_Scale_Rate,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By,
        Is_Supplemental_Pay,
        is_affects_night_premium
    )
    SELECT dd.Other_Pay_Definition_Id,
           dd.Other_Pay_Code,
           dd.Description,
           dd.Am_Pay_Code,
           dd.Scale_Rate,
           dd.Is_Affects_Ot_Rate,
           dd.Is_Pay_Using_Occ_Scale_Rate,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By,
           dd.Is_Supplemental_Pay,
           dd.is_affects_night_premium
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Other_Pay_Definition_Id = dd.Other_Pay_Definition_Id
    WHERE (
              ISNULL(id.Other_Pay_Code, '') != ISNULL(dd.Other_Pay_Code, '')
              OR ISNULL(id.Description, '') != ISNULL(dd.Description, '')
              OR ISNULL(id.Am_Pay_Code, '') != ISNULL(dd.Am_Pay_Code, '')
              OR ISNULL(id.Scale_Rate, 0) != ISNULL(dd.Scale_Rate, 0)
              OR ISNULL(id.Is_Affects_Ot_Rate, 0) != ISNULL(dd.Is_Affects_Ot_Rate, 0)
              OR ISNULL(id.Is_Pay_Using_Occ_Scale_Rate, 0) != ISNULL(dd.Is_Pay_Using_Occ_Scale_Rate, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Is_Supplemental_Pay, 0) != ISNULL(dd.Is_Supplemental_Pay, 0)
              OR ISNULL(id.is_affects_night_premium, 0) != ISNULL(dd.is_affects_night_premium, 0)
              
          );
END;
GO