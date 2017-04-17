--SELECT * FROM htgpdju
SELECT NULL AS production_comp,
       cl.CC_ProdCo                                   AS HJU_PROJ_PJ_PRDCO,
       cp.CC_Project                                  AS HJU_PROJ_PJ_NUM,
       'NON-UNION'                                    AS htg_contract_id,
       'NONE'                                         AS union_id,
       NULL                                           AS effective_date,
       NULL                                           AS expiration_date,
       'Y'                                            AS valid,
       NULL                                           AS comments,
       NULL                                           AS special_options,
       'caps'                                         AS entry_login_name,
       Upper(Format(cl_cont.updated_on, 'dd-MMM-yy')) AS DATE_ENTERED,
       Upper(Format(cl_cont.updated_on, 'hh:mm'))     AS TIME_ENTERED,
       0                                              AS in_use
FROM   CapsPay.Cl_Project cp
       INNER JOIN CapsPay.Cl_Client cl ON cl.Client_Id = cp.Client_Id
                                          AND cl.Is_Deleted = 0
       INNER JOIN CapsPay.Cl_Client_Contract cl_cont ON cl_cont.Client_Id = cl.Client_Id
                                                        AND cl_cont.Is_Deleted = 0
--INNER JOIN CapsPay.Hg_Union_Contract uncont ON uncont.Contract_Id = cl_cont.Contract_Id
--                                             AND uncont.Is_Deleted = 0
WHERE  cl_cont.Is_Deleted = 0
       AND cl.Eor_Id = 3 
