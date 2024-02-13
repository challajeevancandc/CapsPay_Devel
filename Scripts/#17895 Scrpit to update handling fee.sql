UPDATE nonsymm
SET nonsymm.Is_Calc_On_HF = 1
FROM CapsPay.Pr_Tax_Non_Symmetry nonsymm
WHERE nonsymm.Is_Deleted = 0
      AND nonsymm.Tax_Type_Id IN ( 13236, 13237, 13238, 13239 );