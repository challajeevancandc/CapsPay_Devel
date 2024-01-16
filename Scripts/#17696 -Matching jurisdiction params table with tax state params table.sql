--inserting into Taxes_State_Parms data into temptable
DROP TABLE IF EXISTS #targeted;
SELECT *
INTO #targeted
FROM CapsPay.Symmetry_Taxes_State_Parms;

-------Storing only recent effective data and deleting rest of the records from source table---
DROP TABLE IF EXISTS #sources;
WITH table_nameCTE
AS (SELECT *,
           ROW_NUMBER() OVER (PARTITION BY internalParmName ORDER BY taxEffectiveDate DESC) AS r
    FROM jurisdiction_parms)
SELECT table_nameCTE.stateAbbrev,
       table_nameCTE.stateNo,
       table_nameCTE.description,
       table_nameCTE.internalParmName,
       table_nameCTE.regex,
       table_nameCTE.regexOverride,
       table_nameCTE.regexType,
       table_nameCTE.internalUseOnly,
       table_nameCTE.regexDescription,
       table_nameCTE.certificateLineNo,
       table_nameCTE.taxEffectiveDate,
       table_nameCTE.taxTerminationDate,
       table_nameCTE.listValues,
       table_nameCTE.defaultValue,
       table_nameCTE.sortOrder,
       table_nameCTE.helpText,
       table_nameCTE.uTaxID,
       table_nameCTE.dataType,
       table_nameCTE.isOptional,
       table_nameCTE.originalStateMiscParm
INTO #sources
FROM table_nameCTE
WHERE r = 1;

----merging source and target and deleting all non matching records---
MERGE #targeted AS [Target]
USING #sources AS Source
ON Source.stateAbbrev = [Target].stateabbrev
   AND Source.uTaxID = [Target].uTaxID
   AND Source.stateNo = [Target].stateno
   AND Source.internalParmName = [Target].internalparmname
   AND Source.taxEffectiveDate = [Target].taxactivationdate
-- For Inserts
WHEN NOT MATCHED BY TARGET THEN
    INSERT
    (
        stateabbrev,
        stateno,
        description,
        internalparmname,
        regex,
        regexoverride,
        regextype,
        internaluseonly,
        regexdescription,
        certificatelineno,
        taxactivationdate,
        taxterminationdate,
        listvalues,
        defaultvalue,
        sortorder,
        helptext,
        uTaxID,
        datatype,
        isoptional,
        originalstatemiscparm,
        Is_Current_State_W4
    )
    VALUES
    (Source.stateAbbrev, Source.stateNo, Source.description, Source.internalParmName, Source.regex,
     Source.regexOverride, Source.regexType, Source.internalUseOnly, Source.regexDescription, Source.certificateLineNo,
     Source.taxEffectiveDate, Source.taxTerminationDate, Source.listValues, Source.defaultValue, Source.sortOrder,
     Source.helpText, Source.uTaxID, Source.dataType, Source.isOptional, Source.originalStateMiscParm, 1)
-- For Updates
WHEN MATCHED THEN
    UPDATE SET Target.stateabbrev = Source.stateAbbrev,
               Target.stateno = Source.stateNo,
               Target.description = Source.description,
               Target.internalparmname = Source.internalParmName,
               Target.regex = Source.regex,
               Target.regextype = Source.regexType,
               Target.internaluseonly = Source.internalUseOnly,
               Target.regexdescription = Source.regexDescription,
               Target.certificatelineno = Source.certificateLineNo,
               Target.taxactivationdate = Source.taxEffectiveDate,
               Target.taxterminationdate = Source.taxTerminationDate,
               Target.listvalues = Source.listValues,
               Target.defaultvalue = Source.defaultValue,
               Target.sortorder = Source.sortOrder,
               Target.helptext = Source.helpText,
               Target.uTaxID = Source.uTaxID,
               Target.isoptional = Source.isOptional,
               Target.originalstatemiscparm = Source.originalStateMiscParm,
               Target.datatype = Source.dataType,
               Target.regexoverride = Source.regexOverride,
               Target.Is_Current_State_W4 = 1
WHEN NOT MATCHED BY SOURCE THEN
    DELETE;


---vefiying sample data to check the merging is successfull or not--

SELECT TOP 222
       *
FROM #targeted
WHERE stateabbrev = 'PA';
--ORDER BY taxactivationdate DESC


SELECT TOP 222
       *
FROM #sources
WHERE stateAbbrev = 'PA';
--ORDER BY taxactivationdate DESC