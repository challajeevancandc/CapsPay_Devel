set nocount on;
IF OBJECT_ID('tempdb..#tmp') IS NOT NULL
  DROP TABLE #tmp

SELECT     proj_emp.contract_id,
           un.union_local_id,
           occ.schedule_occupation_id,
           occ.project_employee_id,
           proj_emp.schedule_id,occ.Rate_Units,
           COUNT(occ.occupation_id) AS c
INTO       #tmp
FROM       Capspay.Em_Occupation occ
INNER JOIN Capspay.Em_Project_Employee proj_emp ON proj_emp.project_employee_id = occ.project_employee_id
                                                   AND proj_emp.is_deleted = 0
INNER JOIN Capspay.Hg_Union_Contract uncont ON uncont.union_contract_id = proj_emp.union_contract_id
                                               AND uncont.is_deleted = 0
INNER JOIN Capspay.Ax_Union_Local un ON un.union_local_id = uncont.union_local_id
                                        AND un.is_deleted = 0
WHERE      occ.is_deleted = 0
GROUP      BY
  proj_emp.contract_id,
  un.union_local_id,
  occ.schedule_occupation_id,
  occ.project_employee_id,
  proj_emp.schedule_id,occ.Rate_Units
HAVING
  COUNT(occ.occupation_id) > 1

CREATE INDEX Ix_#tmp
  ON #tmp(contract_id, union_local_id, schedule_occupation_id, project_employee_id, schedule_id,Rate_Units)

IF OBJECT_ID('tempdb..#tmp_keep_max_occ_id') IS NOT NULL
  DROP TABLE #tmp_keep_max_occ_id

SELECT     t.contract_id,
           t.union_local_id,
           t.schedule_occupation_id,
           t.project_employee_id,
           t.schedule_id,t.Rate_Units,
           MAX(occ.occupation_id) AS max_occ_id
INTO       #tmp_keep_max_occ_id
FROM       Capspay.Em_Occupation occ
INNER JOIN #tmp t ON t.project_employee_id = occ.project_employee_id
                     AND t.schedule_occupation_id = occ.schedule_occupation_id
INNER JOIN Capspay.Em_Project_Employee proj_emp ON proj_emp.project_employee_id = occ.project_employee_id
                                                   AND proj_emp.schedule_id = t.schedule_id
                                                   AND proj_emp.contract_id = t.contract_id
                                                   AND proj_emp.is_deleted = 0
INNER JOIN Capspay.Hg_Union_Contract uncont ON uncont.union_contract_id = proj_emp.union_contract_id
                                               AND uncont.is_deleted = 0
INNER JOIN Capspay.Ax_Union_Local un ON un.union_local_id = uncont.union_local_id
                                        AND un.union_local_id = t.union_local_id
                                        AND un.is_deleted = 0
WHERE      occ.is_deleted = 0
GROUP      BY
  t.contract_id,
  t.union_local_id,
  t.schedule_occupation_id,
  t.project_employee_id,
  t.schedule_id,t.Rate_Units

CREATE INDEX Ix_#tmp_keep_max_occ_id
  ON #tmp_keep_max_occ_id(contract_id, union_local_id, schedule_occupation_id, project_employee_id, schedule_id, max_occ_id,Rate_Units)

IF OBJECT_ID('tempdb..#tmp_final_list') IS NOT NULL
  DROP TABLE #tmp_final_list

SELECT *
INTO   #tmp_final_list
FROM   (SELECT     DISTINCT
                   occ.occupation_id AS occ_delete_id,
                   minocc.max_occ_id occ_keep_id
        FROM       Capspay.Em_Occupation occ
        INNER JOIN #tmp t ON t.project_employee_id = occ.project_employee_id
                             AND t.schedule_occupation_id = occ.schedule_occupation_id
        INNER JOIN Capspay.Em_Project_Employee proj_emp ON proj_emp.project_employee_id = occ.project_employee_id
                                                           AND proj_emp.schedule_id = t.schedule_id
                                                           AND proj_emp.contract_id = t.contract_id
                                                           AND proj_emp.is_deleted = 0
        INNER JOIN Capspay.Hg_Union_Contract uncont ON uncont.union_contract_id = proj_emp.union_contract_id
                                                       AND uncont.is_deleted = 0
        INNER JOIN Capspay.Ax_Union_Local un ON un.union_local_id = uncont.union_local_id
                                                AND un.union_local_id = t.union_local_id
                                                AND un.is_deleted = 0
        INNER JOIN #tmp_keep_max_occ_id minocc ON minocc.project_employee_id = proj_emp.project_employee_id
                                                  AND minocc.union_local_id = uncont.union_local_id
                                                  AND minocc.contract_id = proj_emp.contract_id
                                                  AND minocc.schedule_id = proj_emp.schedule_id
                                                  AND minocc.schedule_occupation_id = occ.schedule_occupation_id
										AND minocc.Rate_Units = occ.Rate_Units
        WHERE      occ.is_deleted = 0) AS a
WHERE  a.occ_delete_id != a.occ_keep_id

CREATE INDEX IX_#tmp_final_list ON #tmp_final_list(occ_delete_id) INCLUDE(occ_keep_id)


UPDATE CapsPay.Tc_Timecard_Day
SET Occupation_Id=occ_keep_id
FROM   #tmp_final_list t
JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.Occupation_Id = t.occ_delete_id AND tcd.Is_Deleted=0

UPDATE CapsPay.Tc_Timecard_Header
SET Occupation_Id=occ_keep_id
FROM   #tmp_final_list t
JOIN CapsPay.Tc_Timecard_Header tcd ON tcd.Occupation_Id = t.occ_delete_id AND tcd.Is_Deleted=0


UPDATE CapsPay.Tc_Timecard_Gross
SET Occupation_Id=occ_keep_id
FROM   #tmp_final_list t
JOIN CapsPay.Tc_Timecard_Gross tcd ON tcd.Occupation_Id = t.occ_delete_id AND tcd.Is_Deleted=0


UPDATE CapsPay.Em_Occupation
SET Is_Deleted=1
FROM   #tmp_final_list t
JOIN CapsPay.Em_Occupation tcd ON tcd.Occupation_Id = t.occ_delete_id AND tcd.Is_Deleted=0