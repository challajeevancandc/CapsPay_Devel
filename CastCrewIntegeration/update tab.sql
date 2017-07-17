UPDATE dbo.project
SET title = REPLACE(title, CHAR(9), '');

UPDATE dbo.project
SET address_line_1 = REPLACE(address_line_1, CHAR(9), '');

UPDATE dbo.project
SET address_line_2 = REPLACE(address_line_2, CHAR(9), '');


UPDATE dbo.employee
SET address_line_1 = REPLACE(address_line_1, CHAR(9), '');

UPDATE dbo.employee
SET address_line_2 = REPLACE(address_line_2, CHAR(9), '');


UPDATE dbo.batch
SET description = REPLACE(description, CHAR(9), '');

UPDATE dbo.batch
SET tc_description = REPLACE(tc_description, CHAR(9), '');

UPDATE dbo.dealmemo
SET job_description = REPLACE(job_description, CHAR(10), ' ')

UPDATE dbo.batch
SET description = REPLACE(description, CHAR(10), ' ')

UPDATE dbo.batch
SET tc_description = REPLACE(tc_description, CHAR(10), ' ')


UPDATE dbo.project
SET title = REPLACE(title, '<', ' ');

UPDATE dbo.project
SET title = REPLACE(title, '>', ' ');

IF Object_id('tempdb..#zz_ct_w4') IS NOT NULL
  DROP TABLE #zz_ct_w4;


SELECT DISTINCT w4.ssn, wstate.Value 
INTO #zz_ct_w4
FROM dbo.w4
INNER JOIN CapsPay.Eo_Eor_Employee_Master em ON em.SSN = REPLACE(w4.ssn, '-', '')
INNER JOIN CapsPay.Eo_Eor_Employee eo ON eo.Eor_Employee_Master_Id = em.Eor_Employee_Master_Id
INNER JOIN CapsPay.Eo_Eor_Employee_W4_State wstate ON wstate.Eor_Employee_Id = eo.Eor_Employee_Id
WHERE em.Is_Deleted = 0 AND eo.Is_Deleted = 0 
AND wstate.Is_Deleted = 0
AND eo.Eor_Id = 3
AND wstate.State ='CT'
AND wstate.Internal_Param_Name = 'WITHHOLDINGCODE'
AND COALESCE(wstate.Value, '') != ''
;

UPDATE dbo.w4
SET ct_withhold_code = t2.Value
FROM 
dbo.w4 t1
INNER JOIN  #zz_ct_w4 t2 ON t2.ssn = t1.ssn;
