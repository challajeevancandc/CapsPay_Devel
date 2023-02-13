INSERT INTO CapsPay.Symmetry_Taxes_State_Parms
(
    stateabbrev,
    stateno,
    description,
    internalparmname,
    regex,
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
    Is_Current_State_W4,
    uTaxID
)
VALUES
(   'CA',        -- stateabbrev - varchar(10)
    '06',   -- stateno - char(2)
    'Exempt Expriry',        -- description - varchar(128)
    'EXEMPTEXPIRY',        -- internalparmname - varchar(128)
    '^\d{4}\-(0?[1-9]|1[012])\-(0?[1-9]|[12][0-9]|3[01])$',        -- regex - varchar(512)
    1,   -- regextype - smallint
    1,   -- internaluseonly - smallint
    '',        -- regexdescription - varchar(512)
    '',        -- certificatelineno - varchar(128)
    GETDATE(), -- taxactivationdate - date
    '9999-12-31', -- taxterminationdate - date
    NULL,   -- listvalues - varchar(5000)
    NULL,   -- defaultvalue - varchar(30)
    100,   -- sortorder - smallint
    '',   -- helptext - varchar(256)
    1,   -- Is_Current_State_W4 - bit
    NULL    -- uTaxID - varchar(50)
    )
	
---------------------------------------------------------------
DROP TABLE IF EXISTS #tmp;
SELECT w4state.Eor_Employee_Id,w4state.State,MAX(w4state.Eor_Employee_W4_State_Id) AS Eor_Employee_W4_State_Id,
RIGHT(empm.SSN,4) AS last4ssn,empm.First_Name,empm.Last_Name
INTO #tmp
FROM CapsPay.Eo_Eor_Employee_W4_State w4state
JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = w4state.Eor_Employee_Id AND emp.Is_Deleted=0
JOIN CapsPay.Eo_Eor_Employee_Master empm ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id AND empm.Is_Deleted=0
WHERE w4state.State='CA' AND w4state.Internal_Param_Name LIKE '%exempt%'
AND w4state.Value ='TRUE' AND w4state.Is_Deleted=0
GROUP BY w4state.Eor_Employee_Id,w4state.State,RIGHT(empm.SSN,4),empm.First_Name,empm.Last_Name



UPDATE w4state SET w4state.Value='2023-02-15',w4state.Effective_Date=GETDATE(),w4state.Updated_On=GETDATE(),w4state.Updated_By=10347
--SELECT DISTINCT     t.Eor_Employee_Id AS Eor_Employee_Id,
--    'CA' AS State,
--    GETDATE() AS Effective_Date,
--    'EXEMPTEXPIRY' AS Internal_Param_Name,
--    '2023-02-15' AS Value,
--    0 AS Is_Deleted,
--    0 AS Update_Count,
--    GETDATE() AS Created_On,
--    0 AS Updated_On,
--    10347 AS Updated_By,
--    1 AS Is_Current_State_W4
FROM #tmp t
JOIN CapsPay.Eo_Eor_Employee_W4_State w4state ON w4state.Eor_Employee_W4_State_Id = t.Eor_Employee_W4_State_Id

WHERE w4state.Is_Deleted=0