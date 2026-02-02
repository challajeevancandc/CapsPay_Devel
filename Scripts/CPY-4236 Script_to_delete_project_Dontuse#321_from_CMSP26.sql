
/*==========================================================
     CPY-4236 : We need to delete a project out of CMSP26. Project is "do not use #321".

===========================================================*/

/*

SELECT * FROM CapsPay.Cl_Client AS cc   WHERE cc.Am_Customer_Num = 'CMSP26'

SELECT * FROM CapsPay.cl_project  WHERE Client_Id = 19357

SELECT * FROM CapsPay.Pa_Batch AS pb WHERE pb.Project_Id = 188940

*/


-- Origonal values : 0,2026-01-30 11:40:09.737, 42948

UPDATE pb
SET  pb.Is_Deleted = 1
    ,pb.Updated_On = GETDATE()
	,pb.Updated_By = 10347
-- SELECT pb.Is_Deleted,pb.Updated_On,pb.Updated_By,*
FROM CapsPay.Pa_Batch AS pb WHERE pb.Project_Id = 188940


-- Origonal values : 0,2026-01-30 17:18:48.103, 45852

UPDATE proj
SET  proj.Is_Deleted = 1
    ,proj.Updated_On = GETDATE()
	,proj.Updated_By = 10347
-- SELECT proj.Is_Deleted,proj.Updated_On,proj.Updated_By,*
FROM CapsPay.cl_project proj  WHERE Project_Id = 188940