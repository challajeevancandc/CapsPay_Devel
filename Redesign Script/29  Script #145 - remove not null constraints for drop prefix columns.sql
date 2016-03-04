SELECT t.NAME tablename,
       c.NAME columnname,
       tp.NAME datatype,
       c.length size,
       c.xprec prec,
       c.xscale scl,
	  --'Alter table '+t.name+' Alter Column '+c.name+' '
'Alter table ' + t.NAME
       + ' Alter Column ' + c.NAME + ' '
       + tp.NAME + CASE WHEN tp.NAME IN ('varchar', 'char', 'nvarchar') THEN '('+IIF(CONVERT(VARCHAR, c.length)='-1','Max',CONVERT(VARCHAR, c.length))+')' WHEN tp.NAME = 'decimal' THEN '('+CONVERT(VARCHAR, c.xprec)+','+CONVERT(VARCHAR,
       c.xscale)+')'
       ELSE '' END+' NULL'
       + CHAR(10) + 'GO'
--INTO tbl_new_col_backup
FROM   syscolumns c
JOIN   sys.tables t ON t.object_id = c.id
                       AND t.schema_id = 6
JOIN   systypes tp ON tp.xusertype = c.xusertype
WHERE  t.NAME NOT LIKE 'zz%'
       AND t.NAME NOT LIKE 'etc%'
       AND t.NAME NOT LIKE 'W2%'
       AND t.NAME NOT LIKE 'vi%'
 AND c.isnullable=0
AND c.name LIKE 'Drop%'