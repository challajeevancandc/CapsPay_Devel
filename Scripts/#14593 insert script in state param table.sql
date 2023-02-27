IF NOT EXISTS
(
    SELECT 1
    FROM CapsPay.Symmetry_Taxes_State_Parms
    WHERE internalparmname = 'EXEMPTEXPIRY'
       
)
BEGIN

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
SELECT w4state.Eor_Employee_Id,w4state.State,MAX(w4state.Eor_Employee_W4_State_Id) AS Eor_Employee_W4_State_Id
INTO #tmp
FROM CapsPay.Eo_Eor_Employee_W4_State w4state
WHERE w4state.State='CA' AND w4state.Internal_Param_Name LIKE '%exempt%'
AND w4state.Value ='TRUE' AND w4state.Is_Deleted=0
GROUP BY w4state.Eor_Employee_Id,w4state.State

SELECT t.Eor_Employee_Id,w4st.Effective_Date
INTO #eff
FROM #tmp t
JOIN CapsPay.Eo_Eor_Employee_W4_State w4st ON w4st.Eor_Employee_W4_State_Id = t.Eor_Employee_W4_State_Id

INSERT INTO CapsPay.Eo_Eor_Employee_W4_State
(
    Eor_Employee_Id,
    State,
    Effective_Date,
    Internal_Param_Name,
    Value,
    Is_Deleted,
    Update_Count,
    Created_On,
    Updated_On,
    Updated_By,
    Is_Current_State_W4
)

SELECT DISTINCT     t.Eor_Employee_Id AS Eor_Employee_Id,
    'CA' AS State,
    e.Effective_Date AS Effective_Date,
    'EXEMPTEXPIRY' AS Internal_Param_Name,
    '2024-02-15' AS Value,
    0 AS Is_Deleted,
    0 AS Update_Count,
    GETDATE() AS Created_On,
    0 AS Updated_On,
    10347 AS Updated_By,
    1 AS Is_Current_State_W4
FROM #tmp t
JOIN CapsPay.Eo_Eor_Employee_W4_State w4state ON w4state.Eor_Employee_W4_State_Id = t.Eor_Employee_W4_State_Id
JOIN #eff e ON e.Eor_Employee_Id = w4state.Eor_Employee_Id
WHERE w4state.Is_Deleted=0
END
ELSE 
BEGIN
    PRINT 'Already EXISTS';
END;