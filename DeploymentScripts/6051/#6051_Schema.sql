--------------------schema------------------------------

GO
PRINT N'Altering [CapsPay].[Hg_Rest_Violation_Rule_Detail]'
GO

GO
ALTER TABLE [CapsPay].[Hg_Rest_Violation_Rule_Detail] ALTER COLUMN [Rule_1_Payment_Daily] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
GO

GO
ALTER TABLE [CapsPay].[Hg_Rest_Violation_Rule_Detail] ALTER COLUMN [Rule_2_Payment_Daily] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
GO

GO
ALTER TABLE [CapsPay].[Hg_Rest_Violation_Rule_Detail] ALTER COLUMN [Rule_3_Payment_Daily] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
GO