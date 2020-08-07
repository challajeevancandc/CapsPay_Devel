;WITH firstcoordinator
AS(
SELECT coord.Client_Id,MIN(coord.Coordinator_Id) AS Coordinator_Id
FROM CapsPay.Cl_Client_Coordinators coord
JOIN CapsPay.Cl_Client cl ON cl.Client_Id = coord.Client_Id AND cl.Is_Deleted = 0 AND cl.Is_Active = 1
JOIN CapsPay.Sys_Security_User usr ON usr.Security_User_Id = coord.Coordinator_User_Id AND usr.Is_Deleted=0
WHERE coord.Is_Deleted=0
GROUP BY coord.Client_Id)

UPDATE coord SET coord.Coordinator_Type='M'
FROM CapsPay.Cl_Client_Coordinators coord
JOIN firstcoordinator fcoord ON fcoord.Coordinator_Id = coord.Coordinator_Id;

UPDATE coord SET coord.Coordinator_Type='A'
FROM CapsPay.Cl_Client_Coordinators coord
WHERE coord.Coordinator_Type IS NULL AND coord.Is_Deleted=0;