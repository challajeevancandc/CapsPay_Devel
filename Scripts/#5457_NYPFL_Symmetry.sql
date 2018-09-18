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

ALTER TABLE CapsPay.Pr_Tax_Type
  ADD is_head_tax BIT DEFAULT 0, is_allow_eor_opt_out BIT DEFAULT 0

UPDATE CapsPay.Pr_Tax_Type
SET    is_head_tax = 1,
       is_allow_eor_opt_out = 1
WHERE  tax_type = #{taxTypeId}

UPDATE CapsPay.Eo_Eor_Employee_Head_Tax_Opt_Out
SET    tax_non_symmetry_id = 13192
WHERE  tax_non_symmetry_id = 64 AND Eo_Eor_Employee_Head_Tax_Opt_Out.Is_Deleted=0


