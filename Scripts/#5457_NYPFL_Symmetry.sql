UPDATE  CapsPay.Pr_Tax_Type
SET     Is_Symmetry = 1 ,
        Symmetry_Id = ( SELECT  MAX(Symmetry_Id) + 1
                        FROM    CapsPay.Pr_Tax_Type
                      ) ,
        Is_Employer = 0
FROM    CapsPay.Pr_Tax_Type
WHERE   Tax_Type LIKE '36-000-0000-FLI-000';