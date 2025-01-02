

/* OLD ONE

-- = 0 
INSERT INTO [CapsPay].[Cf_Wc_State]
           ([Wc_Group_Id]
           ,[Wc_Code_Id]
           ,[State]
           ,[Effective_Date]
           ,[Import_Datetime]
           ,[Import_File_Name]
           ,[Is_Based_On_Hours]
           ,[Is_Exclude_Corp]
           ,[Rate]
           ,[Limit]
           ,[Is_Deleted]
           ,[Update_Count]
           ,[Updated_On]
           ,[Updated_By]
           ,[Is_Employee_Workers_Comp]
           ,[sub_wc_code])
 
SELECT DISTINCT
st.Wc_Group_Id
,st.Wc_Code_Id
,st.State
,'01/01/2023' AS Effective_Date
,null Import_Datetime
,NULL Import_File_Name
,1 AS Is_Based_On_Hours
,0 AS Is_Exclude_Corp
,3.070000 AS Rate
,0 AS Limit
,0 AS Is_Deleted
,1 Update_Count
,GETDATE() AS Updated_On
,30819 AS Updated_By
,st.Is_Employee_Workers_Comp
,st.sub_wc_code
FROM CapsPay.Cf_Wc_State st
WHERE st.State='WA'
AND st.Effective_Date='2022-01-01'
--AND st.Wc_Group_Id IS NOT NULL
--AND st.Wc_Group_Id NOT IN (2,711)
AND st.Is_Deleted=0
AND st.Is_Employee_Workers_Comp=0
GO

-- = 1
INSERT INTO [CapsPay].[Cf_Wc_State]
           ([Wc_Group_Id]
           ,[Wc_Code_Id]
           ,[State]
           ,[Effective_Date]
           ,[Import_Datetime]
           ,[Import_File_Name]
           ,[Is_Based_On_Hours]
           ,[Is_Exclude_Corp]
           ,[Rate]
           ,[Limit]
           ,[Is_Deleted]
           ,[Update_Count]
           ,[Updated_On]
           ,[Updated_By]
           ,[Is_Employee_Workers_Comp]
           ,[sub_wc_code])
 
SELECT DISTINCT
st.Wc_Group_Id
,st.Wc_Code_Id
,st.State
,'01/01/2023' AS Effective_Date
,null Import_Datetime
,NULL Import_File_Name
,1 AS Is_Based_On_Hours
,0 AS Is_Exclude_Corp
,1.361800 AS Rate
,0 AS Limit
,0 AS Is_Deleted
,1 Update_Count
,GETDATE() AS Updated_On
,30819 AS Updated_By
,st.Is_Employee_Workers_Comp
,st.sub_wc_code
FROM CapsPay.Cf_Wc_State st
WHERE st.State='WA'
AND st.Effective_Date='2022-01-01'
--AND st.Wc_Group_Id IS NOT NULL
--AND st.Wc_Group_Id NOT IN (2,711)
AND st.Is_Deleted=0
AND st.Is_Employee_Workers_Comp=1
GO




INSERT INTO [CapsPay].[Cf_Wc_State]
([Wc_Group_Id]
,[Wc_Code_Id]
,[State]
,[Effective_Date]
,[Import_Datetime]
,[Import_File_Name]
,[Is_Based_On_Hours]
,[Is_Exclude_Corp]
,[Rate]
,[Limit]
,[Is_Deleted]
,[Update_Count]
,[Updated_On]
,[Updated_By]
,[Is_Employee_Workers_Comp]
,[sub_wc_code])
select
st.sub_wc_code,
st.wc_group_id,
st.wc_code_id,
st.state,
'2019-01-01' as effective_date,
GETDATE() AS import_datetime,
'WAWCRates2019.xlsx' as import_file_name,
ISNULL(st.is_based_on_hours, 0) is_based_on_hours,
ISNULL(st.is_exclude_corp, 0) is_exclude_corp,
case
when wc.wc_code = '4504' AND isnull(st.Is_Based_On_Hours, 0) = 1 AND isnull(st.Is_Exclude_Corp, 0) = 0 AND isnull(st.Is_Employee_Workers_Comp, 0) = 0 then 0.230300
when wc.wc_code = '4504' AND isnull(st.Is_Based_On_Hours, 0) = 1 AND isnull(st.Is_Exclude_Corp, 0) = 0 AND isnull(st.Is_Employee_Workers_Comp, 0) = 1 then 0.106000
when wc.wc_code = '4904' AND isnull(st.Is_Based_On_Hours, 0) = 1 AND isnull(st.Is_Exclude_Corp, 0) = 0 AND isnull(st.Is_Employee_Workers_Comp, 0) = 0 then 0.083150
when wc.wc_code = '4904' AND isnull(st.Is_Based_On_Hours, 0) = 1 AND isnull(st.Is_Exclude_Corp, 0) = 0 AND isnull(st.Is_Employee_Workers_Comp, 0) = 1 then 0.063350
when wc.wc_code = '6510' AND isnull(st.Is_Based_On_Hours, 0) = 1 AND isnull(st.Is_Exclude_Corp, 0) = 0 AND isnull(st.Is_Employee_Workers_Comp, 0) = 0 then 0.795900
when wc.wc_code = '6510' AND isnull(st.Is_Based_On_Hours, 0) = 1 AND isnull(st.Is_Exclude_Corp, 0) = 0 AND isnull(st.Is_Employee_Workers_Comp, 0) = 1 then 0.195500
when wc.wc_code = '6605' AND isnull(st.Is_Based_On_Hours, 0) = 1 AND isnull(st.Is_Exclude_Corp, 0) = 0 AND isnull(st.Is_Employee_Workers_Comp, 0) = 0 then 0.461850
when wc.wc_code = '6605' AND isnull(st.Is_Based_On_Hours, 0) = 1 AND isnull(st.Is_Exclude_Corp, 0) = 0 AND isnull(st.Is_Employee_Workers_Comp, 0) = 1 then 0.155750
when wc.wc_code = '6608' AND isnull(st.Is_Based_On_Hours, 0) = 1 AND isnull(st.Is_Exclude_Corp, 0) = 0 AND isnull(st.Is_Employee_Workers_Comp, 0) = 0 then 1.045250
when wc.wc_code = '6608' AND isnull(st.Is_Based_On_Hours, 0) = 1 AND isnull(st.Is_Exclude_Corp, 0) = 0 AND isnull(st.Is_Employee_Workers_Comp, 0) = 1 then 0.195650
end as rate,
st.limit,
st.is_deleted,
0 as update_count,
GETDATE() AS Updated_On,
707 AS updated_by,
ISNULL(st.Is_Employee_Workers_Comp, 0) AS is_employee_workers_comp,
st.sub_wc_code
from
[CapsPay].[Cf_Wc_State] st
join [CapsPay].[Cf_Wc_Code] wc
on st.Wc_Code_Id = wc.Wc_Code_Id
and st.is_deleted = 0 and wc.is_deleted = 0
and st.state = 'WA'
join [CapsPay].[Cf_Wc_Group] wgrp
on wgrp.wc_group_id = st.wc_group_id
and wgrp.is_deleted = 0
where wc.Wc_Code in (
'4504',
'4904',
'6510',
'6605',
'6608')
and st.effective_date = '2018-01-01'
order by wgrp.wc_group, wc.wc_code, st.Effective_Date;
*/


----------------------------
/* TESTING
SELECT wcstate.*--wcgroup.Wc_Group, wcstate.State, wccode.Wc_Code,wccode.Description,wcstate.Rate,wcstate.Effective_Date,wcstate.Is_Employee_Workers_Comp
--UPDATE wcstate
--SET wcstate.Is_Deleted = 1
FROM CapsPay.Cf_Wc_State wcstate
JOIN CapsPay.Cf_Wc_Code wccode ON wccode.Wc_Code_Id = wcstate.Wc_Code_Id AND wccode.Is_Deleted=0
JOIN CapsPay.Cf_Wc_Group wcgroup ON wcgroup.Wc_Group_Id = wcstate.Wc_Group_Id AND wcgroup.Is_Deleted=0
WHERE wcstate.State='WA' 
--AND wccode.Wc_Code IN ('6608' ,'6605' , '6510' , '4904','4504')
--AND wcstate.Effective_Date='2021-01-01' 
AND wcstate.Is_Deleted=0
--AND Is_Employee_Workers_Comp = 1
AND YEAR(wcstate.Effective_Date)=2024
AND wcstate.Updated_By = 30819
--AND wcgroup.Wc_Group_Id IN (2,711)
AND wcstate.updated_by = 30819
order by 2
*/



INSERT INTO [CapsPay].[Cf_Wc_State]
([Wc_Group_Id]
,[Wc_Code_Id]
,[State]
,[Effective_Date]
,[Import_Datetime]
,[Import_File_Name]
,[Is_Based_On_Hours]
,[Is_Exclude_Corp]
,[Rate]
,[Limit]
,[Is_Deleted]
,[Update_Count]
,[Updated_On]
,[Updated_By]
,[Is_Employee_Workers_Comp]
,[sub_wc_code])
select
st.wc_group_id,
st.wc_code_id,
st.state,
'2025-01-05' as effective_date,
GETDATE() AS import_datetime,
'WAWCRates2025_12272024.xlsx' as import_file_name,
ISNULL(st.is_based_on_hours, 0) is_based_on_hours,
ISNULL(st.is_exclude_corp, 0) is_exclude_corp,
case
when wc.wc_code = '4504' AND isnull(st.Is_Based_On_Hours, 0) = 1 AND isnull(st.Is_Exclude_Corp, 0) = 0 AND isnull(st.Is_Employee_Workers_Comp, 0) = 0 then 3.160000
when wc.wc_code = '4504' AND isnull(st.Is_Based_On_Hours, 0) = 1 AND isnull(st.Is_Exclude_Corp, 0) = 0 AND isnull(st.Is_Employee_Workers_Comp, 0) = 1 then 0.178550

when wc.wc_code = '4904' AND isnull(st.Is_Based_On_Hours, 0) = 1 AND isnull(st.Is_Exclude_Corp, 0) = 0 AND isnull(st.Is_Employee_Workers_Comp, 0) = 0 then 3.160000
when wc.wc_code = '4904' AND isnull(st.Is_Based_On_Hours, 0) = 1 AND isnull(st.Is_Exclude_Corp, 0) = 0 AND isnull(st.Is_Employee_Workers_Comp, 0) = 1 then 0.095050

when wc.wc_code = '6510' AND isnull(st.Is_Based_On_Hours, 0) = 1 AND isnull(st.Is_Exclude_Corp, 0) = 0 AND isnull(st.Is_Employee_Workers_Comp, 0) = 0 then 3.160000
when wc.wc_code = '6510' AND isnull(st.Is_Based_On_Hours, 0) = 1 AND isnull(st.Is_Exclude_Corp, 0) = 0 AND isnull(st.Is_Employee_Workers_Comp, 0) = 1 then 0.244500

when wc.wc_code = '6605' AND isnull(st.Is_Based_On_Hours, 0) = 1 AND isnull(st.Is_Exclude_Corp, 0) = 0 AND isnull(st.Is_Employee_Workers_Comp, 0) = 0 then 3.160000
when wc.wc_code = '6605' AND isnull(st.Is_Based_On_Hours, 0) = 1 AND isnull(st.Is_Exclude_Corp, 0) = 0 AND isnull(st.Is_Employee_Workers_Comp, 0) = 1 THEN 0.260600

when wc.wc_code = '6608' AND isnull(st.Is_Based_On_Hours, 0) = 1 AND isnull(st.Is_Exclude_Corp, 0) = 0 AND isnull(st.Is_Employee_Workers_Comp, 0) = 0 then 3.160000
when wc.wc_code = '6608' AND isnull(st.Is_Based_On_Hours, 0) = 1 AND isnull(st.Is_Exclude_Corp, 0) = 0 AND isnull(st.Is_Employee_Workers_Comp, 0) = 1 then 0.242200


end as rate,
st.limit,
st.is_deleted,
0 as update_count,
GETDATE() AS Updated_On,
53042 AS updated_by,
ISNULL(st.Is_Employee_Workers_Comp, 0) AS is_employee_workers_comp,
st.sub_wc_code
from
[CapsPay].[Cf_Wc_State] st
join [CapsPay].[Cf_Wc_Code] wc
on st.Wc_Code_Id = wc.Wc_Code_Id
and st.is_deleted = 0 and wc.is_deleted = 0
and st.state = 'WA'
join [CapsPay].[Cf_Wc_Group] wgrp
on wgrp.wc_group_id = st.wc_group_id
and wgrp.is_deleted = 0
where wc.Wc_Code in 
(
'4504',
'4904',
'6510',
'6605',
'6608')
and st.effective_date = '2024-01-01'
order by wgrp.wc_group, wc.wc_code, st.Effective_Date;



/*
/*query to check the results after insert*/
;WITH wawceffectivedates
AS (   SELECT
               wc.Wc_Code,
               ISNULL(st.Is_Employee_Workers_Comp, 0) AS Is_Employee_Workers_Comp,
               MAX(st.Effective_Date)                 AS Effective_Date
       FROM
               CapsPay.Cf_Wc_State st
           JOIN
               CapsPay.Cf_Wc_Code  wc
                   ON st.Wc_Code_Id = wc.Wc_Code_Id
       WHERE
               st.Is_Deleted = 0
               AND st.Effective_Date = '2025-01-05'
               AND st.State = 'WA'
       GROUP BY
               wc.Wc_Code,
               ISNULL(st.Is_Employee_Workers_Comp, 0))
SELECT  DISTINCT
        wc.Wc_Code,
        wcs.Effective_Date,
        ISNULL(wcs.Is_Employee_Workers_Comp, 0) AS Is_Employee_Workers_Comp,
        wcs.Rate
FROM
        wawceffectivedates  wceff
    JOIN
        CapsPay.Cf_Wc_Code  wc
            ON wc.Wc_Code = wceff.Wc_Code
               AND wc.Is_Deleted = 0
    JOIN
        CapsPay.Cf_Wc_State wcs
            ON wcs.Wc_Code_Id = wc.Wc_Code_Id
               AND wcs.Is_Deleted = 0
               AND wcs.Effective_Date = wceff.Effective_Date
WHERE
        wcs.State = 'WA';
*/