
/*

SELECT *
FROM CapsPay.Hg_Contract AS hc
WHERE hc.Contract_Name LIKE '%111%'


Contract_Id	Contract_Name
4657		PWA LOCAL 111
4674		PWA LOCAL 111 - NON-BFPE
4683		PWA LOCAL 111 - LOW
4684		PWA LOCAL 111 - PSA
4685		PWA LOCAL 111 - NON-BFPE - LOW
4686		PWA LOCAL 111 - NON-BFPE - PSA

*/

-- update client 111 mp and ot flag for given contracts , open bacthes and open timecards

UPDATE
        cl
SET
        cl.Is_111_Line_Producer_OT_Approved = 1,
        cl.Is_111_MP_Approved = 1,
        cl.Updated_By = 10347,
        cl.Updated_On = GETDATE()

--SELECT DISTINCT ccc.Contract_Id,hc.Contract_Name, cc.Client_Id,cc.Client_Name,cp.Project_Id,cp.Proj_Name, pb.Batch_Id, tth.Timecard_Header_Id, pb.Batch_Status 
--,cl.Is_111_Line_Producer_OT_Approved,cl.Is_111_MP_Approved

FROM
        CapsPay.Hg_Contract        AS hc
    INNER JOIN
        CapsPay.Cl_Client_Contract AS ccc
            ON ccc.Contract_Id = hc.Contract_Id
               AND hc.Is_Deleted = 0
               AND ccc.Is_Deleted = 0
    INNER JOIN
        CapsPay.Cl_Client          AS cc
            ON cc.Client_Id = ccc.Client_Id
               AND cc.Is_Deleted = 0
    INNER JOIN
        CapsPay.Cl_Project         AS cp
            ON cp.Client_Id = cc.Client_Id
               AND cp.Is_Deleted = 0
    INNER JOIN
        CapsPay.Pa_Batch           AS pb
            ON pb.Project_Id = cp.Project_Id
               AND pb.Is_Deleted = 0
    LEFT JOIN
        CapsPay.Tc_Timecard_Header AS tth
            ON tth.Batch_Id = pb.Batch_Id
               AND tth.Is_Deleted = 0
WHERE
        pb.Batch_Status = 'Open'
        AND cp.Is_Active = 1
        AND cc.Is_Active = 1
        AND ccc.Contract_Id IN (
                                   4657, 4674, 4683, 4684, 4685, 4686
                               );