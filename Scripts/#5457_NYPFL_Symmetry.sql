UPDATE  CapsPay.Pr_Tax_Type
SET     Is_Symmetry = 1 ,
        Symmetry_Id = ( SELECT  MAX(Symmetry_Id) + 1
                        FROM    CapsPay.Pr_Tax_Type
                      ) ,
        Is_Employer = 0
FROM    CapsPay.Pr_Tax_Type
WHERE   Tax_Type LIKE '36-000-0000-FLI-000';


UPDATE  CapsPay.Pr_Tax_Non_Symmetry
SET     Is_Deleted = 1
FROM    CapsPay.Pr_Tax_Non_Symmetry ns
        JOIN CapsPay.Pr_Tax_Type prtype ON prtype.Tax_Type_Id = ns.Tax_Type_Id
                                           AND prtype.Is_Deleted = 0
WHERE   prtype.Tax_Type LIKE '36-000-0000-FLI-000'; 


