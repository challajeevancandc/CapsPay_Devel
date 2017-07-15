DELETE FROM dbo.Unionagr;

IF Object_id('tempdb..#zz_unionagr') IS NOT NULL
  DROP TABLE #zz_unionagr;

SELECT DISTINCT NULL                                               production_comp,
                cl.cc_prodco                                       AS ua_proj_pj_prdco,
                cp.CC_Project                                      AS ua_proj_pj_num,
                NULL                                               AS assume_type,
                'NONUMT'                                             AS union_id,
                'C'                                                AS client_signator,
                NULL                                               AS comments,
                NULL                                               AS date_sent,
                NULL                                               AS date_received,
                NULL                                               AS memorandum_used,
                NULL                                               AS group_id,
                'NONUNMT'                                           AS contract_id,
                NULL                                               AS studio_type,
                NULL                                               AS fringe_cat,
                'Y'                                                AS valid,
                NULL                                               AS entity_id,
                NULL                                               AS signator_code,
                NULL                                               AS signator_number,
                NULL                                               AS signator_name,
                NULL                                               AS sig_request_sent,
                NULL                                               AS con_letter_sent,
                NULL                                               AS con_letter_rcvd,
                NULL                                               AS sig_letter_sent,
                NULL                                               AS sig_letter_rcvd,
                NULL                                               AS sig_number_rcvd,
                NULL                                               AS effective_date,
                NULL                                               AS expiration_date,
                NULL                                               AS starting_year,
                NULL                                               AS ending_year,
                NULL                                               AS starting_episode,
                NULL                                               AS ending_episode,
                'N'                                                AS has_bond,
                NULL                                               AS special_options,
                'caps'                                             AS entry_login_name,
                Upper(Format(cl_cont.updated_on, 'MM/dd/yyyy'))    AS DATE_ENTERED,
                Upper(Format(cl_cont.updated_on, 'hh:mm'))         AS TIME_ENTERED,
                0                                                  AS in_use,
                Dense_rank()
                  OVER(
                    Partition BY cl.cc_prodco, cp.CC_Project
                    ORDER BY date_entered DESC, time_entered DESC) AS rowid
INTO   #zz_unionagr
FROM   Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Cl_Client_Contract cl_cont
       JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Cl_Client cl ON cl.client_id = cl_cont.client_id
                                    AND cl.is_deleted = 0
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Cl_Project cp ON cp.Client_Id = cl.Client_Id
                                           AND cp.Is_Deleted = 0
       LEFT JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Hg_Union_Contract uncont ON uncont.Contract_Id = cl_cont.Contract_Id
                                                     AND uncont.Is_Deleted = 0
       INNER JOIN dbo.project t1 ON cl.CC_ProdCo = t1.production_comp
                                    AND cp.CC_Project = t1.project_number
WHERE  cl_cont.is_deleted = 0
ORDER  BY ua_proj_pj_prdco,
          ua_proj_pj_num;

DELETE FROM #zz_unionagr
WHERE  rowid > 1;

;
INSERT INTO dbo.Unionagr
            (production_comp,
             ua_proj_pj_prdco,
             ua_proj_pj_num,
             assume_type,
             union_id,
             client_signator,
             comments,
             date_sent,
             date_received,
             memorandum_used,
             group_id,
             contract_id,
             studio_type,
             fringe_cat,
             valid,
             entity_id,
             signator_code,
             signator_number,
             signator_name,
             sig_request_sent,
             con_letter_sent,
             con_letter_rcvd,
             sig_letter_sent,
             sig_letter_rcvd,
             sig_number_rcvd,
             effective_date,
             expiration_date,
             starting_year,
             ending_year,
             starting_episode,
             ending_episode,
             has_bond,
             special_options,
             entry_login_name,
             date_entered,
             time_entered,
             in_use)
SELECT production_comp,
       ua_proj_pj_prdco,
       ua_proj_pj_num,
       assume_type,
       union_id,
       client_signator,
       comments,
       date_sent,
       date_received,
       memorandum_used,
       group_id,
       contract_id,
       studio_type,
       fringe_cat,
       valid,
       entity_id,
       signator_code,
       signator_number,
       signator_name,
       sig_request_sent,
       con_letter_sent,
       con_letter_rcvd,
       sig_letter_sent,
       sig_letter_rcvd,
       sig_number_rcvd,
       effective_date,
       expiration_date,
       starting_year,
       ending_year,
       starting_episode,
       ending_episode,
       has_bond,
       special_options,
       entry_login_name,
       date_entered,
       time_entered,
       in_use
FROM   #zz_unionagr 
