--ALTER TABLE dbo.pr_tax_states DROP CONSTRAINT DF_Pr_Tax_States_Is_Default_Fed_W4
--GO

sp_rename 'dbo.pr_tax_states','pr_tax_states_old','object'
GO

CREATE TABLE [dbo].[Pr_Tax_States](
    Pr_Tax_States_Id SMALLINT IDENTITY PRIMARY KEY,
	[State_Num] [VARCHAR](2),
	[State_Code] [VARCHAR](2) NULL,
	[Is_Default_Fed_W4] [BIT] NULL,
	[State_Name] [VARCHAR](25) NULL,
	Is_Deleted BIT DEFAULT 0,
	Created_On DATETIME DEFAULT GETDATE(),
	Updated_On DATETIME DEFAULT GETDATE(),
	Updated_By INT
) ON [PRIMARY]

GO


--ALTER TABLE [dbo].[Pr_Tax_States] ADD  CONSTRAINT [DF_Pr_Tax_States_Is_Default_Fed_W4]  DEFAULT ((0)) FOR [Is_Default_Fed_W4]
--GO


INSERT INTO dbo.pr_tax_states
SELECT state_num,[state],default_fed_w4,name,0,GETDATE(),GETDATE(),NULL FROM dbo.pr_tax_states_old
GO

DROP TABLE dbo.pr_tax_states_old
GO