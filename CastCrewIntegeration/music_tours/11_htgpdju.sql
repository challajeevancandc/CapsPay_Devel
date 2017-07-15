--SELECT * FROM htgpdju
DELETE FROM dbo.htgpdju;

IF Object_id('tempdb..#zz_htgpdju') IS NOT NULL
  DROP TABLE #zz_htgpdju;

SELECT DISTINCT NULL                                               AS production_comp,
                cl.CC_ProdCo                                       AS HJU_PROJ_PJ_PRDCO,
                cp.CC_Project                                      AS HJU_PROJ_PJ_NUM,
                'NON-UNION'                                        AS htg_contract_id,
                'NONE'                                             AS union_id,
                NULL                                               AS effective_date,
                NULL                                               AS expiration_date,
                'Y'                                                AS valid,
                NULL                                               AS comments,
                NULL                                               AS special_options,
                'caps'                                             AS entry_login_name,
                Upper(Format(cl_cont.updated_on, 'MM/dd/yyyy'))    AS DATE_ENTERED,
                Upper(Format(cl_cont.updated_on, 'hh:mm'))         AS TIME_ENTERED,
                0                                                  AS in_use,
                Dense_rank()
                  OVER(
                    Partition BY cl.cc_prodco, cp.CC_Project
                    ORDER BY date_entered DESC, time_entered DESC) AS rowid
INTO   #zz_htgpdju
FROM   Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Cl_Project cp
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Cl_Client cl ON cl.Client_Id = cp.Client_Id
                                          AND cl.Is_Deleted = 0
                                          AND cp.Is_Deleted = 0
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Cl_Client_Contract cl_cont ON cl_cont.Client_Id = cl.Client_Id
                                                        AND cl_cont.Is_Deleted = 0
       INNER JOIN dbo.project t1 ON cl.CC_ProdCo = t1.production_comp
                                    AND cp.CC_Project = t1.project_number
WHERE  cl_cont.Is_Deleted = 0
ORDER  BY HJU_PROJ_PJ_PRDCO,
          HJU_PROJ_PJ_NUM;

DELETE FROM #zz_htgpdju
WHERE  rowid > 1;

INSERT INTO dbo.htgpdju
            (production_comp,
             hju_proj_pj_prdco,
             hju_proj_pj_num,
             htg_contract_id,
             union_id,
             effective_date,
             expiration_date,
             valid,
             comments,
             special_options,
             entry_login_name,
             date_entered,
             time_entered,
             in_use)
SELECT production_comp,
       hju_proj_pj_prdco,
       hju_proj_pj_num,
       htg_contract_id,
       union_id,
       effective_date,
       expiration_date,
       valid,
       comments,
       special_options,
       entry_login_name,
       date_entered,
       time_entered,
       in_use
FROM   #zz_htgpdju; 

