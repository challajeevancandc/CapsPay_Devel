SELECT cg.Cost_Group_Id,
       cg.Cost_Group,
       cc.Tk1_Val AS labor_tk1_val,
       ctype.Cat_Type,
       ctype.Description,
       cotype.Overhead_Type,
       cotype.Description,
       cgo.Tk1_Val AS fringe_tk1_val
FROM   CapsPay.Cc_Cost_Group cg
       INNER JOIN CapsPay.Cc_Cost_Group_Overhead cgo ON cgo.Cost_Group_Id = cg.Cost_Group_Id
       INNER JOIN CapsPay.Cc_Cat_Type ctype ON ctype.Cat_Type_Id = cgo.Cat_Type_Id
                                               AND ctype.Is_Deleted = 0
       INNER JOIN CapsPay.Cc_Overhead_Type cotype ON cotype.Overhead_Type_Id = cgo.Overhead_Type_Id
                                                     AND cotype.Is_Deleted = 0
       INNER JOIN CapsPay.Cc_Cost_Group_Detail cgd ON cgd.Cost_Group_Id = cg.Cost_Group_Id
                                                      AND cgd.Cat_Type_Id = cgo.Cat_Type_Id
                                                      AND cgd.Is_Deleted = 0
       INNER JOIN CapsPay.Cc_Cost_Code cc ON cc.Cost_Code_Id = cgd.Cost_Code_Id
                                             AND cc.Is_Deleted = 0
WHERE  cg.Is_Deleted = 0
       AND cgo.Is_Deleted = 0
       AND cg.Eor_Id = 3
       -- AND cg.Cost_Group_Id = 2209
--       AND cgd.Cost_Code_Id = 77906 
ORDER BY cg.Description, ctype.Cat_Type