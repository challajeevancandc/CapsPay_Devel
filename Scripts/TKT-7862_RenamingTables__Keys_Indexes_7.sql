
/* 1. Rename Original tables to _Orig once data is populated */

EXEC sp_rename 'CapsPay.Rp_Report_Audit'			,'Rp_Report_Audit_Orig'

/* 2. Rename _Pt Partition Tables tables to be the real one */

EXEC sp_rename 'CapsPay.Rp_Report_Audit_Pt'			,'Rp_Report_Audit'

/* 3. DROP PK Constraint in the _Orig Table */
EXEC sp_rename 'CapsPay.Rp_Report_Audit_Orig.PK_Rp_Report_Audit'			,'PK_Rp_Report_Audit_Orig'
--ALTER TABLE CapsPay.Rp_Report_Audit_Orig			DROP CONSTRAINT [PK_Rp_Report_Audit]

/* 4. Rename _Pt PK Constraint to Original in the Newly created table */

EXEC sp_rename '[CapsPay].[Rp_Report_Audit].[PK_Rp_Report_Audit_Pt]'		, 'PK_Rp_Report_Audit'


/* 5. DROP Defaults from the _Orig tables */

ALTER TABLE [CapsPay].[Rp_Report_Audit_Orig] DROP CONSTRAINT [DF_Rp_Report_Audit_Is_Error]	
GO
ALTER TABLE [CapsPay].[Rp_Report_Audit_Orig] DROP CONSTRAINT [DF_Rp_Report_Audit_Viewed_Count]
GO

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
('Rp_Report_Audit'
)
*/


EXEC sp_rename 'CapsPay.DF_Rp_Report_Audit_Viewed_Count_Pt','DF_Rp_Report_Audit_Viewed_Count','OBJECT'
EXEC sp_rename 'CapsPay.DF_Rp_Report_Audit_Is_Error_Pt','DF_Rp_Report_Audit_Is_Error','OBJECT'
EXEC sp_rename 'CapsPay.DF_Rp_Report_Audit_Created_On_Pt','DF_Rp_Report_Audit_Created_On','OBJECT'


/* 7. DROP FK's from the _Orig tables */

-- NO FK's

/* 6. Rename _Pt FK's to Original in the Newly created tables */

-- NO FK's
---