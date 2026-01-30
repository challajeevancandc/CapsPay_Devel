DROP TABLE IF EXISTS #Contracts;
CREATE TABLE #Contracts
(
    Contract_Id INT
);

INSERT INTO #Contracts
(
    Contract_Id
)
SELECT Contract_Id
FROM CapsPay.Hg_Contract
WHERE Contract_Name IN ( 'PWA LOCAL 111', 'PWA LOCAL 111 - NON-BFPE', 'PWA LOCAL 111 - LOW', 'PWA LOCAL 111 - PSA',
                         'PWA LOCAL 111 - NON-BFPE - LOW', 'PWA LOCAL 111 - NON-BFPE - PSA'
                       )
      AND Is_Deleted = 0;

UPDATE cl
SET cl.Is_111_Line_Producer_OT_Approved = 1,
    cl.Updated_By = 53042,
    cl.Updated_On = GETDATE()
/*
SELECT cl.Client_Id,
 cl.Client_Name,
 cl.Am_Customer_Num
 */
FROM CapsPay.Cl_Client cl
WHERE cl.Is_Active = 1
      AND cl.Is_Deleted = 0
      AND EXISTS
(
    SELECT 1
    FROM CapsPay.Cl_Client_Contract ccc
        JOIN #Contracts hc
            ON hc.Contract_Id = ccc.Contract_Id
        JOIN CapsPay.Hg_Ot_Rule_Assignment ht
            ON ht.Contract_Id = ccc.Contract_Id
               AND ht.Is_Deleted = 0
    WHERE ccc.Client_Id = cl.Client_Id
          AND ccc.Is_Deleted = 0
          AND ht.Is_111_Line_Producer_OT_Approved = 1
)
      AND NOT EXISTS
(
    SELECT 1
    FROM CapsPay.Cl_Project_Special_Rule psr
    WHERE psr.Project_Special_Rule_Id = cl.Project_Special_Rule_Id
          AND psr.Project_Special_Rule IN ( '111 MP NO PERM', '111 MP&OT NO PERM', '111 OT NO PERM' )
)
      AND (ISNULL(cl.Is_111_Line_Producer_OT_Approved, 0) = 0);



UPDATE cl
SET cl.Is_111_MP_Approved = 1,
    cl.Updated_By = 53042,
    cl.Updated_On = GETDATE()
/*
SELECT cl.Client_Id,
 cl.Client_Name,
 cl.Am_Customer_Num
 */
FROM CapsPay.Cl_Client cl
WHERE cl.Is_Active = 1
      AND cl.Is_Deleted = 0
      AND EXISTS
(
    SELECT 1
    FROM CapsPay.Cl_Client_Contract ccc
        JOIN #Contracts hc
            ON hc.Contract_Id = ccc.Contract_Id
        JOIN CapsPay.Hg_Meal_Penalty_Assignment ht
            ON ht.Contract_Id = ccc.Contract_Id
               AND ht.Is_Deleted = 0
    WHERE ccc.Client_Id = cl.Client_Id
          AND ccc.Is_Deleted = 0
          AND ht.Is_111_MP_Approved = 1
)
      AND NOT EXISTS
(
    SELECT 1
    FROM CapsPay.Cl_Project_Special_Rule psr
    WHERE psr.Project_Special_Rule_Id = cl.Project_Special_Rule_Id
          AND psr.Project_Special_Rule IN ( '111 MP NO PERM', '111 MP&OT NO PERM', '111 OT NO PERM' )
)
      AND (ISNULL(cl.Is_111_MP_Approved, 0) = 0);


UPDATE proj
SET proj.Is_111_Line_Producer_OT_Approved = 1,
    proj.Updated_By = 53042,
    proj.Updated_On = GETDATE()
/*

SELECT *
*/
FROM CapsPay.Cl_Project proj
    JOIN CapsPay.Cl_Client cl
        ON cl.Client_Id = proj.Client_Id
           AND cl.Is_Deleted = 0
WHERE proj.Project_Id IN ( '184523', '188218', '188721', '187521', '187179', '183416', '188434', '188275', '182550',
                           '185015', '186796', '187653', '185655', '183293', '188253', '188675', '188314', '187986',
                           '188527', '185774', '186998', '187306', '188348', '188666', '188810', '188549', '185296',
                           '188318', '188671', '186000', '182956', '188084', '186007', '186001', '188310', '187847',
                           '185324', '188526', '187202', '185262', '185254', '187510', '185867', '186980', '188227',
                           '185730', '188411', '188682', '188332', '188117', '188621', '188008', '188837', '188746',
                           '185685', '188876', '187724', '188496', '187099', '187191', '188734', '188712', '188772',
                           '188180', '188531', '188774', '188600', '188779', '185193', '187889', '188384', '188722',
                           '188226', '188543', '187995', '188300', '184833', '188801', '188663', '188664', '188665',
                           '188872', '188274', '184944', '184769', '187949', '188566', '188380', '188486', '188795',
                           '188333', '188552', '188693', '187213', '188700', '188878', '188355', '188879', '188590',
                           '181778', '181292', '187833', '184812', '187963', '187088', '188002', '186847', '185995',
                           '185261', '186315', '186907', '185263', '187245', '187141', '186026', '186028', '188770',
                           '188403', '171763', '187474', '188674', '188413', '186499', '187670', '188877', '187675',
                           '188421', '188217', '188676', '188869', '188870', '188673', '188652', '188529', '188342',
                           '188556', '188209', '188662', '185799', '187921', '188378', '186986', '186367', '187523',
                           '187096', '184349', '188363', '188364', '188341', '188550', '188320', '188758', '188653',
                           '187112', '187093', '188580', '188715', '188285', '187399', '188794', '188661', '188793',
                           '187594', '188831', '183297', '188516', '188766', '188281', '188716', '188515', '188714',
                           '188139', '186743', '188138', '188528', '186792', '184054', '188807', '187232', '187892',
                           '187066', '188415', '185425', '188431', '186834', '188432', '186842', '185131', '180649',
                           '188581', '175623', '185309', '188296', '188401', '188511', '188560', '188610', '188681',
                           '188718', '169280', '188731', '186671', '186264', '188778', '188307', '187968', '188283',
                           '185245', '188315'
                         )
      AND proj.Is_Deleted = 0
      AND cl.Is_111_Line_Producer_OT_Approved = 1
      AND NOT EXISTS
(
    SELECT 1
    FROM CapsPay.Cl_Project_Special_Rule projspec
    WHERE projspec.Project_Special_Rule_Id = proj.Project_Special_Rule_Id
          AND projspec.Is_Deleted = 0
          AND projspec.Project_Special_Rule IN ( '111 MP NO PERM', '111 MP&OT NO PERM', '111 OT NO PERM' )
);



UPDATE proj
SET proj.Is_111_MP_Approved = 1,
    proj.Updated_By = 53042,
    proj.Updated_On = GETDATE()
/*

SELECT *
*/
FROM CapsPay.Cl_Project proj
    JOIN CapsPay.Cl_Client cl
        ON cl.Client_Id = proj.Client_Id
           AND cl.Is_Deleted = 0
WHERE proj.Project_Id IN ( '184523', '188218', '188721', '187521', '187179', '183416', '188434', '188275', '182550',
                           '185015', '186796', '187653', '185655', '183293', '188253', '188675', '188314', '187986',
                           '188527', '185774', '186998', '187306', '188348', '188666', '188810', '188549', '185296',
                           '188318', '188671', '186000', '182956', '188084', '186007', '186001', '188310', '187847',
                           '185324', '188526', '187202', '185262', '185254', '187510', '185867', '186980', '188227',
                           '185730', '188411', '188682', '188332', '188117', '188621', '188008', '188837', '188746',
                           '185685', '188876', '187724', '188496', '187099', '187191', '188734', '188712', '188772',
                           '188180', '188531', '188774', '188600', '188779', '185193', '187889', '188384', '188722',
                           '188226', '188543', '187995', '188300', '184833', '188801', '188663', '188664', '188665',
                           '188872', '188274', '184944', '184769', '187949', '188566', '188380', '188486', '188795',
                           '188333', '188552', '188693', '187213', '188700', '188878', '188355', '188879', '188590',
                           '181778', '181292', '187833', '184812', '187963', '187088', '188002', '186847', '185995',
                           '185261', '186315', '186907', '185263', '187245', '187141', '186026', '186028', '188770',
                           '188403', '171763', '187474', '188674', '188413', '186499', '187670', '188877', '187675',
                           '188421', '188217', '188676', '188869', '188870', '188673', '188652', '188529', '188342',
                           '188556', '188209', '188662', '185799', '187921', '188378', '186986', '186367', '187523',
                           '187096', '184349', '188363', '188364', '188341', '188550', '188320', '188758', '188653',
                           '187112', '187093', '188580', '188715', '188285', '187399', '188794', '188661', '188793',
                           '187594', '188831', '183297', '188516', '188766', '188281', '188716', '188515', '188714',
                           '188139', '186743', '188138', '188528', '186792', '184054', '188807', '187232', '187892',
                           '187066', '188415', '185425', '188431', '186834', '188432', '186842', '185131', '180649',
                           '188581', '175623', '185309', '188296', '188401', '188511', '188560', '188610', '188681',
                           '188718', '169280', '188731', '186671', '186264', '188778', '188307', '187968', '188283',
                           '185245', '188315'
                         )
      AND proj.Is_Deleted = 0
      AND cl.Is_111_MP_Approved = 1
      AND NOT EXISTS
(
    SELECT 1
    FROM CapsPay.Cl_Project_Special_Rule projspec
    WHERE projspec.Project_Special_Rule_Id = proj.Project_Special_Rule_Id
          AND projspec.Is_Deleted = 0
          AND projspec.Project_Special_Rule IN ( '111 MP NO PERM', '111 MP&OT NO PERM', '111 OT NO PERM' )
);



UPDATE pb
SET pb.Is_111_MP_Approved = 1,
    pb.Updated_By = 53042,
    pb.Updated_On = GETDATE()
FROM CapsPay.Pa_Batch pb
    JOIN CapsPay.Cl_Project proj
        ON proj.Project_Id = pb.Project_Id
           AND proj.Is_Deleted = 0
WHERE pb.Is_Deleted = 0
      AND NOT EXISTS
(
    SELECT 1
    FROM CapsPay.Pr_Invoice inv
        JOIN CapsPay.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
               AND ig.Is_Deleted = 0
    WHERE pb.Invoice_Id = inv.Invoice_Id
          AND inv.Is_Deleted = 0
          AND ig.Is_Sent_To_Accounting = 1
)
      AND NOT EXISTS
(
    SELECT 1
    FROM CapsPay.Cl_Project_Special_Rule projspec
    WHERE projspec.Project_Special_Rule_Id = pb.Project_Special_Rule_Id
          AND projspec.Is_Deleted = 0
          AND projspec.Project_Special_Rule IN ( '111 MP NO PERM', '111 MP&OT NO PERM', '111 OT NO PERM' )
)
      AND proj.Is_111_MP_Approved = 1;




UPDATE pb
SET pb.Is_111_Line_Producer_OT_Approved = 1,
    pb.Updated_By = 53042,
    pb.Updated_On = GETDATE()
FROM CapsPay.Pa_Batch pb
    JOIN CapsPay.Cl_Project proj
        ON proj.Project_Id = pb.Project_Id
           AND proj.Is_Deleted = 0
WHERE pb.Is_Deleted = 0
      AND NOT EXISTS
(
    SELECT 1
    FROM CapsPay.Pr_Invoice inv
        JOIN CapsPay.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
               AND ig.Is_Deleted = 0
    WHERE pb.Invoice_Id = inv.Invoice_Id
          AND inv.Is_Deleted = 0
          AND ig.Is_Sent_To_Accounting = 1
)
      AND NOT EXISTS
(
    SELECT 1
    FROM CapsPay.Cl_Project_Special_Rule projspec
    WHERE projspec.Project_Special_Rule_Id = pb.Project_Special_Rule_Id
          AND projspec.Is_Deleted = 0
          AND projspec.Project_Special_Rule IN ( '111 MP NO PERM', '111 MP&OT NO PERM', '111 OT NO PERM' )
)
      AND proj.Is_111_Line_Producer_OT_Approved = 1;


UPDATE tcd
SET tcd.Is_111_MP_Approved = 1,
    tcd.Updated_By = 53042,
    tcd.Updated_On = GETDATE()

--SELECT pb.Batch_Id,
--       tch.Timecard_Header_Id
FROM CapsPay.Pa_Batch pb
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Batch_Id = pb.Batch_Id
           AND tch.Is_Deleted = 0
		   JOIN CapsPay.Tc_Timecard_Day tcd 
		   ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
		   AND tcd.Is_Deleted=0
WHERE pb.Is_Deleted = 0
      AND pb.Is_111_MP_Approved = 1
      AND pb.Batch_Status IN ( 'Open', 'Completed', 'Submitted', 'Sent', 'InReview', 'Submitted-ING',
                               'In Progress-ING', 'Completed-ING', 'Error-ING'
                             )
      AND EXISTS
(
    SELECT 1
    FROM CapsPay.Hg_Meal_Penalty_Assignment mpa
    WHERE mpa.Contract_Id = tch.Contract_Id
          AND mpa.Is_111_MP_Approved = 1
)
AND ISNULL(tcd.Is_111_MP_Approved,0)=0




--SELECT pb.Batch_Id,
--       tch.Timecard_Header_Id
--FROM CapsPay.Pa_Batch pb
--    JOIN CapsPay.Tc_Timecard_Header tch
--        ON tch.Batch_Id = pb.Batch_Id
--           AND tch.Is_Deleted = 0
--		   JOIN CapsPay.Tc_Timecard_Day tcd 
--		   ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
--		   AND tcd.Is_Deleted=0
--WHERE pb.Is_Deleted = 0
--      AND tcd.Is_111_MP_Approved = 1