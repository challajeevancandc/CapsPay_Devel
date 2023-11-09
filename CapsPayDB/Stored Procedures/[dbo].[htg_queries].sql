USE [Caps_Pay_Payroll_Test]
GO

/****** Object:  Table [dbo].[htg_queries]    Script Date: 09-11-2023 12:29:05 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[htg_queries](
	[LoginName] [NVARCHAR](255) NULL,
	[TextData] [NVARCHAR](MAX) NULL,
	[StartTime] [DATETIME] NULL,
	[EndTime] [DATETIME] NULL,
	[ObjectName] [NVARCHAR](255) NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO


