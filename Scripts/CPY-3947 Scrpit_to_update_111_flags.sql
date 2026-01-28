SET NOCOUNT ON;

BEGIN TRY
    BEGIN TRAN;




    /* -------------------------------------------------
       1. Define LOCAL 111 Contracts ONCE
    ------------------------------------------------- */

    DROP TABLE IF EXISTS #Contracts;
    CREATE TABLE #Contracts
    (
        Contract_Id INT
    );

    INSERT INTO #Contracts
    (
        Contract_Id
    )
    SELECT Contract_Id
    FROM CapsPay.Hg_Contract
    WHERE Contract_Name IN ( 'PWA LOCAL 111', 'PWA LOCAL 111 - NON-BFPE', 'PWA LOCAL 111 - LOW', 'PWA LOCAL 111 - PSA',
                             'PWA LOCAL 111 - NON-BFPE - LOW', 'PWA LOCAL 111 - NON-BFPE - PSA'
                           )
          AND Is_Deleted = 0;



    --SELECT *
    --FROM #Contracts;
    /* -------------------------------------------------
       2. Update CLIENT
    ------------------------------------------------- */
    UPDATE cl
    SET cl.Is_111_Line_Producer_OT_Approved = 1,
        cl.Is_111_MP_Approved = 1,
        cl.Updated_By = 53042,
        cl.Updated_On = GETDATE()
    FROM CapsPay.Cl_Client cl
        INNER JOIN CapsPay.Cl_Client_Contract ccc
            ON ccc.Client_Id = cl.Client_Id
               AND ccc.Is_Deleted = 0
        INNER JOIN #Contracts c
            ON c.Contract_Id = ccc.Contract_Id
    WHERE cl.Is_Active = 1
          AND cl.Is_Deleted = 0
          AND
          (
              ISNULL(cl.Is_111_MP_Approved, 0) = 0
              OR ISNULL(cl.Is_111_Line_Producer_OT_Approved, 0) = 0
          );


		UPDATE proj
		SET proj.Is_111_Line_Producer_OT_Approved = 1,
			proj.Is_111_MP_Approved = 1,
			proj.Updated_By = 53042,
			proj.Updated_On = GETDATE()
		FROM CapsPay.Cl_Project proj
			INNER JOIN CapsPay.Cl_Client cl
				ON cl.Client_Id = proj.Client_Id
				   AND cl.Is_Deleted = 0
				   AND cl.Is_Active = 1
		WHERE proj.Is_Active = 1
			  AND cl.Is_111_Line_Producer_OT_Approved = 1
			  AND cl.Is_111_MP_Approved = 1
			  AND proj.Is_Deleted = 0
			  AND
			  (
				  ISNULL(proj.Is_111_MP_Approved, 0) = 0
				  OR ISNULL(proj.Is_111_Line_Producer_OT_Approved, 0) = 0
			  );


    /* -------------------------------------------------
       3. Update PROJECT (single canonical path)
    ------------------------------------------------- */
    UPDATE proj
    SET proj.Is_111_Line_Producer_OT_Approved = 1,
        proj.Is_111_MP_Approved = 1,
        proj.Updated_By = 53042,
        proj.Updated_On = GETDATE()
    FROM CapsPay.Cl_Project proj
        INNER JOIN CapsPay.Cl_Project_Contract pc
            ON pc.Project_Id = proj.Project_Id
               AND pc.Is_Deleted = 0
        INNER JOIN #Contracts c
            ON c.Contract_Id = pc.Contract_Id
    WHERE proj.Is_Active = 1
          AND proj.Is_Deleted = 0
          AND
          (
              ISNULL(proj.Is_111_MP_Approved, 0) = 0
              OR ISNULL(proj.Is_111_Line_Producer_OT_Approved, 0) = 0
          );




		UPDATE pb
		SET pb.Is_111_Line_Producer_OT_Approved = 1,
			pb.Is_111_MP_Approved = 1,
			pb.Updated_By = 53042,
			pb.Updated_On = GETDATE()
		FROM CapsPay.Pa_Batch pb
			INNER JOIN CapsPay.Cl_Project proj
				ON proj.Project_Id = pb.Project_Id
			LEFT JOIN CapsPay.Pr_Invoice inv
				ON inv.Invoice_Id = pb.Invoice_Id
				   AND inv.Is_Deleted = 0
		WHERE pb.Invoice_Id IS NULL
			  AND pb.Is_Deleted = 0
			  AND proj.Is_Active = 1
			  AND proj.Is_111_Line_Producer_OT_Approved = 1
			  AND proj.Is_111_MP_Approved = 1
			  AND
			  (
				  ISNULL(pb.Is_111_MP_Approved, 0) = 0
				  OR ISNULL(pb.Is_111_Line_Producer_OT_Approved, 0) = 0
			  )
			  AND YEAR(pb.Created_On) >= 2025;



    COMMIT TRAN;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRAN;

    THROW;
END CATCH;


