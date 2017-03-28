INSERT INTO CapsPay.Rp_Param
        ( Param_Name ,
          Param_Prompt ,
          Param_Type ,
          Param_Java_Type ,
          Filter ,
          Source_Sql ,
          Source_Table ,
          Source_Display_Value ,
          Source_Report_Value ,
          Default_Sql ,
          Param_Dependent ,
          Is_Fixed_Dependent ,
          Is_Ignore_If_Empty ,
          Is_Deleted ,
          Update_Count ,
          Updated_On ,
          Updated_By
        )
SELECT Param_Name ,
          Param_Prompt ,
          'GENERICTEXT' AS Param_Type ,
          Param_Java_Type ,
          Filter ,
          Source_Sql ,
          Source_Table ,
          Source_Display_Value ,
          Source_Report_Value ,
          Default_Sql ,
          Param_Dependent ,
          Is_Fixed_Dependent ,
          Is_Ignore_If_Empty ,
          Is_Deleted ,
          Update_Count ,
          Updated_On ,
          Updated_By
FROM CapsPay.Rp_Param
WHERE Param_Id=5


UPDATE rp_par
SET rp_par.Param_Id=(SELECT TOP 1 Param_Id
FROM CapsPay.Rp_Param
WHERE Param_Name='pInvoice' AND Param_Type='GENERICTEXT' AND Is_Deleted=0)
FROM CapsPay.Rp_Report rpt
JOIN CapsPay.Rp_Report_Param rp_par ON rp_par.Report_Id = rpt.Report_Id AND rp_par.Is_Deleted=0
WHERE rpt.Is_Deleted=0
AND rpt.Report_Name LIKE '%export%' AND rpt.Report_Name LIKE '%cost%'
AND rp_par.Param_Id=5