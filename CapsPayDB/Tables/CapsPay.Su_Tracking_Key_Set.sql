CREATE TABLE [CapsPay].[Su_Tracking_Key_Set]
(
[Tracking_Key_Set_Id] [smallint] NOT NULL IDENTITY(17, 1) NOT FOR REPLICATION,
[Set_Name] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk1_Name] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk2_Name] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk3_Name] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk4_Name] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk5_Name] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk6_Name] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk7_Name] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk8_Name] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk9_Name] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk10_Name] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Tk1_Allow] [bit] NULL,
[Is_Tk2_Allow] [bit] NULL,
[Is_Tk3_Allow] [bit] NULL,
[Is_Tk4_Allow] [bit] NULL,
[Is_Tk5_Allow] [bit] NULL,
[Is_Tk6_Allow] [bit] NULL CONSTRAINT [DF_Su_Tracking_Key_Set_Is_Tk6_Allow] DEFAULT ((0)),
[Is_Tk7_Allow] [bit] NULL CONSTRAINT [DF_Su_Tracking_Key_Set_Is_Tk7_Allow] DEFAULT ((0)),
[Is_Tk8_Allow] [bit] NULL CONSTRAINT [DF_Su_Tracking_Key_Set_Is_Tk8_Allow] DEFAULT ((0)),
[Is_Tk9_Allow] [bit] NULL CONSTRAINT [DF_Su_Tracking_Key_Set_Is_Tk9_Allow] DEFAULT ((0)),
[Is_Tk10_Allow] [bit] NULL CONSTRAINT [DF_Su_Tracking_Key_Set_Is_Tk10_Allow] DEFAULT ((0)),
[Is_Tk1_Req] [bit] NULL,
[Is_Tk2_Req] [bit] NULL,
[Is_Tk3_Req] [bit] NULL,
[Is_Tk4_Req] [bit] NULL,
[Is_Tk5_Req] [bit] NULL,
[Is_Tk6_Req] [bit] NULL CONSTRAINT [DF_Su_Tracking_Key_Set_Is_Tk6_Req] DEFAULT ((0)),
[Is_Tk7_Req] [bit] NULL CONSTRAINT [DF_Su_Tracking_Key_Set_Is_Tk7_Req] DEFAULT ((0)),
[Is_Tk8_Req] [bit] NULL CONSTRAINT [DF_Su_Tracking_Key_Set_Is_Tk8_Req] DEFAULT ((0)),
[Is_Tk9_Req] [bit] NULL CONSTRAINT [DF_Su_Tracking_Key_Set_Is_Tk9_Req] DEFAULT ((0)),
[Is_Tk10_Req] [bit] NULL CONSTRAINT [DF_Su_Tracking_Key_Set_Is_Tk10_Req] DEFAULT ((0)),
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Su_Tracking_Key_Set] PRIMARY KEY CLUSTERED
(
	[Tracking_Key_Set_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Su_Tracking_Key_Set])
--)
--GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Su_Tracking_Key_Set]
ON [CapsPay].[Su_Tracking_Key_Set]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Su_Tracking_Key_Set (Tracking_Key_Set_Id,
                                                                   Set_Name,
                                                                   Tk1_Name,
                                                                   Tk2_Name,
                                                                   Tk3_Name,
                                                                   Tk4_Name,
                                                                   Tk5_Name,
                                                                   Tk6_Name,
                                                                   Tk7_Name,
                                                                   Tk8_Name,
                                                                   Tk9_Name,
                                                                   Tk10_Name,
                                                                   Is_Tk1_Allow,
                                                                   Is_Tk2_Allow,
                                                                   Is_Tk3_Allow,
                                                                   Is_Tk4_Allow,
                                                                   Is_Tk5_Allow,
                                                                   Is_Tk6_Allow,
                                                                   Is_Tk7_Allow,
                                                                   Is_Tk8_Allow,
                                                                   Is_Tk9_Allow,
                                                                   Is_Tk10_Allow,
                                                                   Is_Tk1_Req,
                                                                   Is_Tk2_Req,
                                                                   Is_Tk3_Req,
                                                                   Is_Tk4_Req,
                                                                   Is_Tk5_Req,
                                                                   Is_Tk6_Req,
                                                                   Is_Tk7_Req,
                                                                   Is_Tk8_Req,
                                                                   Is_Tk9_Req,
                                                                   Is_Tk10_Req,
                                                                   Is_Deleted,
                                                                   Update_Count,
                                                                   Updated_On,
                                                                   Updated_By)
    SELECT      dd.Tracking_Key_Set_Id,
                dd.Set_Name,
                dd.Tk1_Name,
                dd.Tk2_Name,
                dd.Tk3_Name,
                dd.Tk4_Name,
                dd.Tk5_Name,
                dd.Tk6_Name,
                dd.Tk7_Name,
                dd.Tk8_Name,
                dd.Tk9_Name,
                dd.Tk10_Name,
                dd.Is_Tk1_Allow,
                dd.Is_Tk2_Allow,
                dd.Is_Tk3_Allow,
                dd.Is_Tk4_Allow,
                dd.Is_Tk5_Allow,
                dd.Is_Tk6_Allow,
                dd.Is_Tk7_Allow,
                dd.Is_Tk8_Allow,
                dd.Is_Tk9_Allow,
                dd.Is_Tk10_Allow,
                dd.Is_Tk1_Req,
                dd.Is_Tk2_Req,
                dd.Is_Tk3_Req,
                dd.Is_Tk4_Req,
                dd.Is_Tk5_Req,
                dd.Is_Tk6_Req,
                dd.Is_Tk7_Req,
                dd.Is_Tk8_Req,
                dd.Is_Tk9_Req,
                dd.Is_Tk10_Req,
                dd.Is_Deleted,
                dd.Update_Count,
                dd.Updated_On,
                dd.Updated_By
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Tracking_Key_Set_Id = dd.Tracking_Key_Set_Id
     WHERE      (   ISNULL(id.Set_Name, '') != ISNULL(dd.Set_Name, '')
               OR   ISNULL(id.Tk1_Name, '') != ISNULL(dd.Tk1_Name, '')
               OR   ISNULL(id.Tk2_Name, '') != ISNULL(dd.Tk2_Name, '')
               OR   ISNULL(id.Tk3_Name, '') != ISNULL(dd.Tk3_Name, '')
               OR   ISNULL(id.Tk4_Name, '') != ISNULL(dd.Tk4_Name, '')
               OR   ISNULL(id.Tk5_Name, '') != ISNULL(dd.Tk5_Name, '')
               OR   ISNULL(id.Tk6_Name, '') != ISNULL(dd.Tk6_Name, '')
               OR   ISNULL(id.Tk7_Name, '') != ISNULL(dd.Tk7_Name, '')
               OR   ISNULL(id.Tk8_Name, '') != ISNULL(dd.Tk8_Name, '')
               OR   ISNULL(id.Tk9_Name, '') != ISNULL(dd.Tk9_Name, '')
               OR   ISNULL(id.Tk10_Name, '') != ISNULL(dd.Tk10_Name, '')
               OR   ISNULL(id.Is_Tk1_Allow, 0) != ISNULL(dd.Is_Tk1_Allow, 0)
               OR   ISNULL(id.Is_Tk2_Allow, 0) != ISNULL(dd.Is_Tk2_Allow, 0)
               OR   ISNULL(id.Is_Tk3_Allow, 0) != ISNULL(dd.Is_Tk3_Allow, 0)
               OR   ISNULL(id.Is_Tk4_Allow, 0) != ISNULL(dd.Is_Tk4_Allow, 0)
               OR   ISNULL(id.Is_Tk5_Allow, 0) != ISNULL(dd.Is_Tk5_Allow, 0)
               OR   ISNULL(id.Is_Tk6_Allow, 0) != ISNULL(dd.Is_Tk6_Allow, 0)
               OR   ISNULL(id.Is_Tk7_Allow, 0) != ISNULL(dd.Is_Tk7_Allow, 0)
               OR   ISNULL(id.Is_Tk8_Allow, 0) != ISNULL(dd.Is_Tk8_Allow, 0)
               OR   ISNULL(id.Is_Tk9_Allow, 0) != ISNULL(dd.Is_Tk9_Allow, 0)
               OR   ISNULL(id.Is_Tk10_Allow, 0) != ISNULL(dd.Is_Tk10_Allow, 0)
               OR   ISNULL(id.Is_Tk1_Req, 0) != ISNULL(dd.Is_Tk1_Req, 0)
               OR   ISNULL(id.Is_Tk2_Req, 0) != ISNULL(dd.Is_Tk2_Req, 0)
               OR   ISNULL(id.Is_Tk3_Req, 0) != ISNULL(dd.Is_Tk3_Req, 0)
               OR   ISNULL(id.Is_Tk4_Req, 0) != ISNULL(dd.Is_Tk4_Req, 0)
               OR   ISNULL(id.Is_Tk5_Req, 0) != ISNULL(dd.Is_Tk5_Req, 0)
               OR   ISNULL(id.Is_Tk6_Req, 0) != ISNULL(dd.Is_Tk6_Req, 0)
               OR   ISNULL(id.Is_Tk7_Req, 0) != ISNULL(dd.Is_Tk7_Req, 0)
               OR   ISNULL(id.Is_Tk8_Req, 0) != ISNULL(dd.Is_Tk8_Req, 0)
               OR   ISNULL(id.Is_Tk9_Req, 0) != ISNULL(dd.Is_Tk9_Req, 0)
               OR   ISNULL(id.Is_Tk10_Req, 0) != ISNULL(dd.Is_Tk10_Req, 0)
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
               OR   ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
               OR   ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
               OR   ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0));
END;

GO