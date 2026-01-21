








/*


SELECT *
FROM CapsPay.Vacation_Accrual WHERE Is_Deleted=0 AND Is_Active=1



SELECT *
FROM CapsPay.Cl_Client WHERE Client_Id IN
(
16133,
8289,
11712,
8648
)

*/

UPDATE
        ps
SET
        Vacation_Taken = 0.0,
        Updated_On = GETDATE(),
        Updated_By = 530402
--SELECT ps.*
FROM
        CapsPay.Ps_Pay_Sheet     ps
    JOIN
        CapsPay.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
               AND ig.Is_Deleted = 0
WHERE
        ps.Is_Deleted = 0
        AND ig.Client_Id = 11712
        AND ps.Vacation_Taken > 0;