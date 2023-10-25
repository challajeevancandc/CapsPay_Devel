USE Caps_Pay_Payroll_Prod
GO


SELECT * FROM CapsPay.Hg_Contract
WHERE is_deleted = 0
AND Is_Active = 1
ORDER BY Contract_Name

SELECT * FROM CapsPay.Cl_Client_Contract

1116 --52 AICP - NY ZONE
449  --399 AICP AT
847  --817 TEAMSTERS LOCATION SCOUTS/MANAGERS
432  --817 AICP COMMERCIAL
447  --829 AICP
4006 --399 COMM AT - ALTERNATIVE SUPPLEMENT
423  --CPA - AICP COMMERCIAL PROD AGREEMENT
427  --DGA - AICP


SELECT DISTINCT C.Client_Name ,hgc.Contract_Name, C.Am_Customer_Num , CASE WHEN C.Is_AICP_Member = 1 THEN 'Y'
											  WHEN 	C.Is_AICP_Member = 0 THEN 'N'
											  END AS Is_AICP_Member,
						
									 CASE WHEN CC.Is_Non_AICP = 1 THEN 'Y'
										  WHEN CC.Is_Non_AICP = 0 THEN 'N'
										  END AS Is_Non_AICP,
										CASE WHEN c.Is_Active = 1 THEN 'Y'
										     WHEN c.Is_Active = 0 THEN 'N'
										  END	AS Is_Active
										

FROM CapsPay.Cl_Client C  
INNER JOIN CapsPay.Cl_Client_Contract CC ON CC.Client_Id = C.Client_Id
										AND c.Is_Deleted = 0
										AND cc.Is_Deleted= 0
INNER JOIN CapsPay.Hg_Contract	hgc ON hgc.Contract_Id = CC.Contract_Id
										AND hgc.Is_Deleted =0

WHERE hgc.Contract_Id IN 
(
1116,
449 ,
847 ,
432 ,
447 ,
4006,
423 ,
427 
)
AND hgc.Is_Active = 1

UNION


SELECT DISTINCT C.Client_Name ,hgc.Contract_Name, C.Am_Customer_Num , CASE WHEN C.Is_AICP_Member = 1 THEN 'Y'
										  WHEN 	C.Is_AICP_Member = 0 THEN 'N'
										  END AS Is_AICP_Member,
						
									 CASE WHEN pc.Is_Non_AICP = 1 THEN 'Y'
										  WHEN pc.Is_Non_AICP = 0 THEN 'N'
										  END AS Is_Non_AICP,
										CASE WHEN c.Is_Active = 1 THEN 'Y'
										     WHEN c.Is_Active = 0 THEN 'N'
										  END	AS Is_Active						

FROM CapsPay.Cl_Client C  
INNER JOIN CapsPay.Cl_Project p ON p.Client_Id = C.Client_Id
								AND p.is_deleted = 0
								AND c.Is_Deleted =0
INNER JOIN CapsPay.Cl_Project_Contract pc ON pc.Project_Id = p.Project_Id
										AND pc.Is_Deleted = 0
INNER JOIN CapsPay.Hg_Contract	hgc ON hgc.Contract_Id = pc.Contract_Id
										AND hgc.Is_Deleted =0

WHERE hgc.Contract_Id IN 
(
1116,
449 ,
847 ,
432 ,
447 ,
4006,
423 ,
427 
)
AND hgc.Is_Active = 1

ORDER BY 1