DECLARE @P_Report_ID INT =
        (
            SELECT Report_Id
            FROM CapsPay.Rp_Report
            WHERE Report_Name = 'Payroll Check Generic - Static Pay Period'
                  AND Is_Deleted = 0
        );


SELECT @P_Report_ID;

--SELECT * FROM CapsPay.Cl_Client WHERE Client_Name LIKE '%ventur%' AND Is_Deleted=0

--12323
--7975,
--6581,
--6022,
--12260,
--8398
--7615,
--13248
UPDATE rprede
SET rprede.Report_Id = @P_Report_ID
FROM CapsPay.Cl_Client cl
    JOIN CapsPay.Cl_Project proj
        ON proj.Client_Id = cl.Client_Id
           AND proj.Is_Deleted = 0
    JOIN CapsPay.Rp_Report_Group regro
        ON regro.Report_Group_Id = ISNULL(proj.Report_Group_Id, cl.Report_Group_Id)
           AND regro.Is_Deleted = 0
    JOIN CapsPay.Rp_Report_Group_Detail rprede
        ON rprede.Report_Group_Id = regro.Report_Group_Id
           AND rprede.Is_Deleted = 0
    JOIN CapsPay.Rp_Report rp
        ON rp.Report_Id = rprede.Report_Id
           AND rp.Is_Deleted = 0
WHERE cl.Is_Deleted = 0
      AND cl.Client_Name IN ( 'BISCUIT FILMWORKS', 'BISCUIT FILMWORKS, LLC', 'BLACK DOG FILMS', 'GRAVY FILMS, INC.',
                              'RD INDEPENDENT PRODUCTIONS LLC'
                            );
