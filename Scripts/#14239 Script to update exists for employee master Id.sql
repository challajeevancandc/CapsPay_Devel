DROP TABLE IF EXISTS #SSN;
SELECT
    SSN
INTO
    #SSN
FROM
    CapsPay.Eo_Eor_Employee_Master
WHERE
    Is_Deleted = 0
GROUP BY
    SSN
HAVING
    COUNT(*) > 1;




DROP TABLE IF EXISTS #emplist;
SELECT
        em.SSN,
        Eor_Employee_Master_Id,
        DENSE_RANK() OVER (PARTITION BY
                               em.SSN
                           ORDER BY
                               Eor_Employee_Master_Id DESC
                          ) AS ROW_NUM
INTO
        #emplist
FROM
        CapsPay.Eo_Eor_Employee_Master em
    JOIN
        #SSN                           ssn
            ON ssn.SSN = em.SSN
WHERE
        Is_Deleted = 0;





DROP TABLE IF EXISTS #updatemasteremplist;
SELECT  DISTINCT
        ee.Eor_Employee_Id,
        firstemplist.Eor_Employee_Master_Id
INTO
        #updatemasteremplist
FROM
        #emplist                emplist
    JOIN
        #emplist                firstemplist
            ON firstemplist.SSN          = emplist.SSN
               AND  firstemplist.ROW_NUM = 1
    JOIN
        CapsPay.Eo_Eor_Employee ee
            ON ee.Eor_Employee_Master_Id = emplist.Eor_Employee_Master_Id
WHERE
        ee.Is_Deleted       = 0
        AND emplist.ROW_NUM > 1;



UPDATE
        emp
SET
        emp.Eor_Employee_Master_Id = empl.Eor_Employee_Master_Id
FROM
        CapsPay.Eo_Eor_Employee emp
    JOIN
        #updatemasteremplist    empl
            ON empl.Eor_Employee_Id = emp.Eor_Employee_Id;



UPDATE
        empm
SET
        empm.Is_Deleted = 1
FROM
        CapsPay.Eo_Eor_Employee_Master empm
    JOIN
        #emplist                       emplist
            ON emplist.Eor_Employee_Master_Id = empm.Eor_Employee_Master_Id
WHERE
        emplist.ROW_NUM > 1;