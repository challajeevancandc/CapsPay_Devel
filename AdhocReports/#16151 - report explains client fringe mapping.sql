SELECT DISTINCT cl.Am_Customer_Num,cl.Client_Id,cl.Client_Name,fr.Fringe_Code,fr.Fringe_Description
FROM CapsPay.Fr_Fringe_Mapping frm
JOIN CapsPay.Cl_Client cl ON cl.Client_Id = frm.Client_Id AND cl.Is_Deleted=0
JOIN CapsPay.Fr_Fringe_Rule_Assignment fra ON fra.Fr_Fringe_Rule_Id = frm.Fr_Fringe_Rule_Id AND fra.Is_Deleted=0
JOIN CapsPay.Hg_Contract cont ON cont.Contract_Id = fra.Contract_Id AND cont.Is_Deleted=0
JOIN CapsPay.Fr_Fringe_Rule fr ON fr.Fr_Fringe_Rule_Id = frm.Fr_Fringe_Rule_Id AND fr.Is_Deleted=0
WHERE frm.Is_Deleted=0
ORDER BY cl.Client_Id,fr.Fringe_Code

SELECT DISTINCT cl.Am_Customer_Num,cl.Client_Id,cl.Client_Name,fr.Fringe_Code,fr.Fringe_Description,cont.Contract_Name
FROM CapsPay.Fr_Fringe_Mapping frm
JOIN CapsPay.Cl_Client cl ON cl.Client_Id = frm.Client_Id AND cl.Is_Deleted=0
JOIN CapsPay.Fr_Fringe_Rule_Assignment fra ON fra.Fr_Fringe_Rule_Id = frm.Fr_Fringe_Rule_Id AND fra.Is_Deleted=0
JOIN CapsPay.Hg_Contract cont ON cont.Contract_Id = fra.Contract_Id AND cont.Is_Deleted=0
JOIN CapsPay.Fr_Fringe_Rule fr ON fr.Fr_Fringe_Rule_Id = frm.Fr_Fringe_Rule_Id AND fr.Is_Deleted=0
WHERE frm.Is_Deleted=0
ORDER BY cl.Client_Id,fr.Fringe_Code,cont.Contract_Name