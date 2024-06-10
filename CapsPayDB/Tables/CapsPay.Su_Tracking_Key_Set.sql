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
