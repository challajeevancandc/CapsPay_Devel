

/* 1. Rename Original tables to _Orig once data is populated */

EXEC sp_rename 'CapsPay.Tc_Timecard_Gross'			,'Tc_Timecard_Gross_Orig'
EXEC sp_rename 'CapsPay.Tc_Timecard_Billing_Tax'	,'Tc_Timecard_Billing_Tax_Orig'
EXEC sp_rename 'CapsPay.Ps_Eor_Tax'					,'Ps_Eor_Tax_Orig'
EXEC sp_rename 'CapsPay.Tc_Timecard_Billing_Fee'	,'Tc_Timecard_Billing_Fee_Orig'
EXEC sp_rename 'CapsPay.Tc_Fringe'					,'Tc_Fringe_Orig'


/* 2. Rename _Pt Partition Tables tables to be the real one */

EXEC sp_rename 'CapsPay.Tc_Timecard_Gross_Pt'			,'Tc_Timecard_Gross'
EXEC sp_rename 'CapsPay.Tc_Timecard_Billing_Tax_Pt'		,'Tc_Timecard_Billing_Tax'
EXEC sp_rename 'CapsPay.Ps_Eor_Tax_Pt'					,'Ps_Eor_Tax'
EXEC sp_rename 'CapsPay.Tc_Timecard_Billing_Fee_Pt'		,'Tc_Timecard_Billing_Fee'
EXEC sp_rename 'CapsPay.Tc_Fringe_Pt'					,'Tc_Fringe'


/* 3. DROP PK Constraint in the _Orig Table */

ALTER TABLE CapsPay.Tc_Timecard_Gross_Orig			DROP CONSTRAINT [PK_Tc_Timecard_Gross]
ALTER TABLE CapsPay.Tc_Timecard_Billing_Tax_Orig	DROP CONSTRAINT [PK_Tc_Timecard_Billing_Tax]
ALTER TABLE CapsPay.Ps_Eor_Tax_Orig					DROP CONSTRAINT [PK_Ps_Eor_Tax]
ALTER TABLE CapsPay.Tc_Timecard_Billing_Fee_Orig	DROP CONSTRAINT [PK_Tc_Timecard_Billing_Fee]
ALTER TABLE CapsPay.Tc_Fringe_Orig					DROP CONSTRAINT [PK_Tc_Fringe]


/* 4. Rename _Pt PK Constraint to Original in the Newly created table */

EXEC sp_rename '[CapsPay].[Tc_Timecard_Gross].[PK_Tc_Timecard_Gross_Pt]'					, '[PK_Tc_Timecard_Gross]'
EXEC sp_rename '[CapsPay].[Tc_Timecard_Billing_Tax].[PK_Tc_Timecard_Billing_Tax_Pt]'		, '[PK_Tc_Timecard_Billing_Tax]'
EXEC sp_rename '[CapsPay].[Ps_Eor_Tax].[PK_Ps_Eor_Tax_Pt]'									, '[PK_Ps_Eor_Tax]'
EXEC sp_rename '[CapsPay].[Tc_Timecard_Billing_Fee].[PK_Tc_Timecard_Billing_Fee_Pt]'		, '[PK_Tc_Timecard_Billing_Fee]'
EXEC sp_rename '[CapsPay].[Tc_Fringe].[PK_Tc_Fringe_Pt]'									, '[PK_Tc_Fringe]'


/* 5. DROP Defaults from the _Orig tables */


ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Orig] DROP CONSTRAINT [DF__tc_timecard_gross_Is_Cfwt_Exempt]				GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Orig] DROP CONSTRAINT [DF__Tc_Timeca__is_wo__6EF0E926]						GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Orig] DROP CONSTRAINT [DF__Tc_Timeca__Is_Pa__6DFCC4ED]						GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Orig] DROP CONSTRAINT [DF__Tc_Timeca__Is_Sp__6D08A0B4]						GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Orig] DROP CONSTRAINT [DF__Tc_Timeca__Is_Us__6C147C7B]						GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Orig] DROP CONSTRAINT [DF__Tc_Timeca__Is_Mu__6B205842]						GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Orig] DROP CONSTRAINT [DF__Tc_Timeca__Sort___6A2C3409]						GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Orig] DROP CONSTRAINT [DF__Tc_Timeca__Actua__69380FD0]						GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Orig] DROP CONSTRAINT [DF__Tc_Timeca__Sick___6843EB97]						GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Orig] DROP CONSTRAINT [DF__Tc_Timeca__Is_Ov__674FC75E]						GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Orig] DROP CONSTRAINT [DF__Tc_Timeca__Is_Hi__665BA325]						GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Orig] DROP CONSTRAINT [DF__Tc_Timeca__Benef__65677EEC]						GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Orig] DROP CONSTRAINT [DF__Tc_Timeca__Hourl__64735AB3]						GO																											
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Orig] DROP CONSTRAINT [DF_Tc_Timecard_Gross_Updated_On]					GO

ALTER TABLE [CapsPay].[Tc_Timecard_Billing_Tax_Orig] DROP CONSTRAINT [DF_Tc_Timecard_Billing_Tax_Is_Tax_Relief]	GO
ALTER TABLE [CapsPay].[Tc_Timecard_Billing_Tax_Orig] DROP CONSTRAINT [DF_Tc_Timecard_Billing_Tax_Updated_On]	GO
ALTER TABLE [CapsPay].[Tc_Timecard_Billing_Tax_Orig] DROP CONSTRAINT [DF_Tc_Timecard_Billing_Tax_Update_Count]	GO
ALTER TABLE [CapsPay].[Tc_Timecard_Billing_Tax_Orig] DROP CONSTRAINT [DF_Tc_Timecard_Billing_Tax_Is_Deleted]	GO
ALTER TABLE [CapsPay].[Tc_Timecard_Billing_Tax_Orig] DROP CONSTRAINT [DF_Tc_Timecard_Billing_Tax_Country]		GO
ALTER TABLE [CapsPay].[Tc_Timecard_Billing_Tax_Orig] DROP CONSTRAINT [DF_Tc_Timecard_Billing_Tax_Is_Flat]		GO
																												
ALTER TABLE [CapsPay].[Tc_Timecard_Billing_Fee_Orig] DROP CONSTRAINT [DF_Tc_Timecard_Billing_Fee_Updated_On]	GO
ALTER TABLE [CapsPay].[Tc_Timecard_Billing_Fee_Orig] DROP CONSTRAINT [DF_Tc_Timecard_Billing_Fee_Update_Count]	GO
ALTER TABLE [CapsPay].[Tc_Timecard_Billing_Fee_Orig] DROP CONSTRAINT [DF_Tc_Timecard_Billing_Fee_Is_Deleted]	GO
ALTER TABLE [CapsPay].[Tc_Timecard_Billing_Fee_Orig] DROP CONSTRAINT [DF_Tc_Timecard_Billing_Fee_Country]		GO
ALTER TABLE [CapsPay].[Tc_Timecard_Billing_Fee_Orig] DROP CONSTRAINT [DF_Tc_Timecard_Billing_Fee_Is_Flat]		GO
																												
ALTER TABLE [CapsPay].[Tc_Fringe_Orig] DROP CONSTRAINT [DF_Tc_Fringe_Updated_On]								GO
ALTER TABLE [CapsPay].[Tc_Fringe_Orig] DROP CONSTRAINT [DF_Tc_Fringe_Payout_Pending]							GO
ALTER TABLE [CapsPay].[Tc_Fringe_Orig] DROP CONSTRAINT [DF_Tc_Fringe_Fringe_Rate]								GO
																												
ALTER TABLE [CapsPay].[Ps_Eor_Tax_Orig] DROP CONSTRAINT [DF_Ps_Eor_Tax_Is_Tax_Relief]							GO
ALTER TABLE [CapsPay].[Ps_Eor_Tax_Orig] DROP CONSTRAINT [DF_Ps_Eor_Tax_Is_Courtesy_Tax]							GO
ALTER TABLE [CapsPay].[Ps_Eor_Tax_Orig] DROP CONSTRAINT [DF_Ps_Eor_Tax_Updated_On]								GO
ALTER TABLE [CapsPay].[Ps_Eor_Tax_Orig] DROP CONSTRAINT [DF_Ps_Eor_Tax_Update_Count]							GO
ALTER TABLE [CapsPay].[Ps_Eor_Tax_Orig] DROP CONSTRAINT [DF_Ps_Eor_Tax_Is_Deleted]								GO
ALTER TABLE [CapsPay].[Ps_Eor_Tax_Orig] DROP CONSTRAINT [DF_Ps_Eor_Tax_Taxable_Amount]							GO
ALTER TABLE [CapsPay].[Ps_Eor_Tax_Orig] DROP CONSTRAINT [DF_Ps_Eor_Tax_Country]									GO
ALTER TABLE [CapsPay].[Ps_Eor_Tax_Orig] DROP CONSTRAINT [DF_Ps_Eor_Tax_Is_Pending]								GO
ALTER TABLE [CapsPay].[Ps_Eor_Tax_Orig] DROP CONSTRAINT [DF_Ps_Eor_Tax_Is_Supplemental_Pay]						GO

/* 6. Rename _Pt Defaults to Original in the Newly created tables */
/*
 SELECT 'EXEC SP_RENAME '''
    +'['+Schema_name(d.Schema_id)+'].[' 
	+Object_name(t.object_id)+'].[' 
    + '' + d.Name +']'+ ''''
    + ','
	+ ''''+'[' + REPLACE(d.Name,'_Pt','') +']'+ ''''

FROM sys.default_constraints d
INNER JOIN sys.columns c ON
    d.parent_object_id = c.object_id
    AND d.parent_column_id = c.column_id
INNER JOIN sys.tables t ON
    t.object_id = c.object_id
WHERE t.name IN 
('Tc_Timecard_Gross',
 'Tc_Timecard_Billing_Tax',
 'Ps_Eor_Tax',
 'Tc_Timecard_Billing_Fee',
 'Tc_Fringe'
)
*/
EXEC SP_RENAME '[CapsPay].[Ps_Eor_Tax].[DF_Ps_Eor_Tax_Is_Supplemental_Pay_Pt]','[DF_Ps_Eor_Tax_Is_Supplemental_Pay]'
EXEC SP_RENAME '[CapsPay].[Ps_Eor_Tax].[DF_Ps_Eor_Tax_Is_Pending_Pt]','[DF_Ps_Eor_Tax_Is_Pending]'
EXEC SP_RENAME '[CapsPay].[Ps_Eor_Tax].[DF_Ps_Eor_Tax_Country_Pt]','[DF_Ps_Eor_Tax_Country]'
EXEC SP_RENAME '[CapsPay].[Ps_Eor_Tax].[DF_Ps_Eor_Tax_Taxable_Amount_Pt]','[DF_Ps_Eor_Tax_Taxable_Amount]'
EXEC SP_RENAME '[CapsPay].[Ps_Eor_Tax].[DF_Ps_Eor_Tax_Is_Deleted_Pt]','[DF_Ps_Eor_Tax_Is_Deleted]'
EXEC SP_RENAME '[CapsPay].[Ps_Eor_Tax].[DF_Ps_Eor_Tax_Update_Count_Pt]','[DF_Ps_Eor_Tax_Update_Count]'
EXEC SP_RENAME '[CapsPay].[Ps_Eor_Tax].[DF_Ps_Eor_Tax_Updated_On_Pt]','[DF_Ps_Eor_Tax_Updated_On]'
EXEC SP_RENAME '[CapsPay].[Ps_Eor_Tax].[DF_Ps_Eor_Tax_Is_Courtesy_Tax_Pt]','[DF_Ps_Eor_Tax_Is_Courtesy_Tax]'
EXEC SP_RENAME '[CapsPay].[Ps_Eor_Tax].[DF_Ps_Eor_Tax_Is_Tax_Relief_Pt]','[DF_Ps_Eor_Tax_Is_Tax_Relief]'

EXEC SP_RENAME '[CapsPay].[Tc_Fringe].[DF_Tc_Fringe_Fringe_Rate_Pt]','[DF_Tc_Fringe_Fringe_Rate]'
EXEC SP_RENAME '[CapsPay].[Tc_Fringe].[DF_Tc_Fringe_Payout_Pending_Pt]','[DF_Tc_Fringe_Payout_Pending]'
EXEC SP_RENAME '[CapsPay].[Tc_Fringe].[DF_Tc_Fringe_Updated_On_Pt]','[DF_Tc_Fringe_Updated_On]'

EXEC SP_RENAME '[CapsPay].[Tc_Timecard_Billing_Fee].[DF_Tc_Timecard_Billing_Fee_Is_Flat_Pt]','[DF_Tc_Timecard_Billing_Fee_Is_Flat]'
EXEC SP_RENAME '[CapsPay].[Tc_Timecard_Billing_Fee].[DF_Tc_Timecard_Billing_Fee_Country_Pt]','[DF_Tc_Timecard_Billing_Fee_Country]'
EXEC SP_RENAME '[CapsPay].[Tc_Timecard_Billing_Fee].[DF_Tc_Timecard_Billing_Fee_Is_Deleted_Pt]','[DF_Tc_Timecard_Billing_Fee_Is_Deleted]'
EXEC SP_RENAME '[CapsPay].[Tc_Timecard_Billing_Fee].[DF_Tc_Timecard_Billing_Fee_Update_Count_Pt]','[DF_Tc_Timecard_Billing_Fee_Update_Count]'
EXEC SP_RENAME '[CapsPay].[Tc_Timecard_Billing_Fee].[DF_Tc_Timecard_Billing_Fee_Updated_On_Pt]','[DF_Tc_Timecard_Billing_Fee_Updated_On]'

EXEC SP_RENAME '[CapsPay].[Tc_Timecard_Billing_Tax].[DF_Tc_Timecard_Billing_Tax_Is_Flat_Pt]','[DF_Tc_Timecard_Billing_Tax_Is_Flat]'
EXEC SP_RENAME '[CapsPay].[Tc_Timecard_Billing_Tax].[DF_Tc_Timecard_Billing_Tax_Country_Pt]','[DF_Tc_Timecard_Billing_Tax_Country]'
EXEC SP_RENAME '[CapsPay].[Tc_Timecard_Billing_Tax].[DF_Tc_Timecard_Billing_Tax_Is_Deleted_Pt]','[DF_Tc_Timecard_Billing_Tax_Is_Deleted]'
EXEC SP_RENAME '[CapsPay].[Tc_Timecard_Billing_Tax].[DF_Tc_Timecard_Billing_Tax_Update_Count_Pt]','[DF_Tc_Timecard_Billing_Tax_Update_Count]'
EXEC SP_RENAME '[CapsPay].[Tc_Timecard_Billing_Tax].[DF_Tc_Timecard_Billing_Tax_Updated_On_Pt]','[DF_Tc_Timecard_Billing_Tax_Updated_On]'
EXEC SP_RENAME '[CapsPay].[Tc_Timecard_Billing_Tax].[DF_Tc_Timecard_Billing_Tax_Is_Tax_Relief_Pt]','[DF_Tc_Timecard_Billing_Tax_Is_Tax_Relief]'

EXEC SP_RENAME '[CapsPay].[Tc_Timecard_Gross].[DF_Tc_Timecard_Gross_Updated_On_Pt]','[DF_Tc_Timecard_Gross_Updated_On]'
EXEC SP_RENAME '[CapsPay].[Tc_Timecard_Gross].[DF__tc_timecard_gross_Is_Cfwt_Exempt_Pt]','[DF__tc_timecard_gross_Is_Cfwt_Exempt]'