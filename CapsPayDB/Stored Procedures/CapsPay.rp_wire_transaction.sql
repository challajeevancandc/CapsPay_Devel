SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE PROCEDURE [CapsPay].[rp_wire_transaction]
(
    @P_Office VARCHAR(45),
    @P_Client_Id VARCHAR(MAX),
    @P_Project_Id VARCHAR(MAX),
    @P_Invoice_Group_Id_From BIGINT,
    @P_Invoice_Group_Id_To BIGINT,
    @P_Invoice_From BIGINT,
    @P_Invoice_To BIGINT,
    @P_Batch_From BIGINT,
    @P_Batch_To BIGINT,
    @P_Ssn_From VARCHAR(10),
    @P_Ssn_To VARCHAR(10),
    @P_Invoice_Date_From DATE,
    @P_Invoice_Date_To DATE,
    @P_Check_Date_From DATE,
    @P_Check_Date_To DATE,
    @P_Sortby VARCHAR(50),
    @P_Printparams BIT,
    @P_Eor TINYINT,
    @P_User_Id INT,
    @P_Is_Gtn_Process BIT
)

AS

SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

 INSERT INTO CapsPay.API_Log
    (
        Method_Name,
        Step,
        Msg,
        Created_On,
        Created_By
    )
    VALUES
    (   'wire_transaction', 
        '1',                     
        CONCAT(
                  'Parameters:@P_Client_Id |',
                   @P_Client_Id,
				  '@P_Project_Id | ',
                   @P_Project_Id,
				  '@P_Office |',
                   @P_Office,
				  '@P_Invoice_Group_Id_From  | ',
                   CONVERT(VARCHAR(50),@P_Invoice_Group_Id_From) ,
				  '@P_Invoice_Group_Id_To|',
                    CONVERT(VARCHAR(50),@P_Invoice_Group_Id_To),
				  '@P_Invoice_From | ',
                   CONVERT(VARCHAR(50),@P_Invoice_From),
				  '@P_Invoice_To |',
                   CONVERT(VARCHAR(50),@P_Invoice_To),
				  '@P_Batch_From| ',
                    CONVERT(VARCHAR(50),@P_Batch_From),
				  '@P_Batch_To|',
                    CONVERT(VARCHAR(50),@P_Batch_To),
				  '@P_Ssn_From | ',
                   @P_Ssn_From,
				  '@P_Ssn_To |',
                   @P_Ssn_To,
				  '@P_Invoice_Date_From | ',
                   CONVERT(VARCHAR(50),@P_Invoice_Date_From),
				   '@P_Invoice_Date_To | ',
                   CONVERT(VARCHAR(50),@P_Invoice_Date_To),
                   CONVERT(VARCHAR(50),@P_Check_Date_From),
				  '@P_Check_Date_To |',
                   CONVERT(VARCHAR(50),@P_Check_Date_To),
				  '@P_Sortby | ',
                   CONVERT(VARCHAR(1),@P_Sortby),
				  '@P_Printparams| ',
                    CONVERT(VARCHAR(1),@P_Printparams),
				  '@P_Is_Gtn_Process |',
                   CONVERT(VARCHAR(1),@P_Is_Gtn_Process)
              ),                      
        GETDATE(),                    
        10347                        
        );
BEGIN
    DECLARE @V_User_Name VARCHAR(250);
    DECLARE @V_Eor VARCHAR(45);
    DECLARE @V_Pay_Sheets INT;
    DECLARE @V_Min_Work_Date DATE;
    DECLARE @V_Max_Work_Date DATE;
    DECLARE @V_Date_Diff INT;
    DECLARE @I INT = 0;
    DECLARE @J INT = 0;
    DECLARE @Sql NVARCHAR(MAX);
    DECLARE @V_Param_String VARCHAR(8000);
    SET @V_Param_String = '';

	  IF @P_Is_Gtn_Process IS NULL
		SET @P_Is_Gtn_Process = 0 


    IF @P_Office IS NOT NULL
        SET @V_Param_String = CONCAT(   @V_Param_String,
                                        'Office: ',
                              (
                                  SELECT Process_Center_Name
                                  FROM CapsPay.Ax_Office
                                  WHERE Office_Id = @P_Office
                              ),
                                        ';    '
                                    );

    SET @V_Eor =
    (
        SELECT Corp_Name
        FROM CapsPay.Aa_Eor
        WHERE Eor_Id = @P_Eor
              AND Is_Deleted = 0
    );

    DROP TABLE IF EXISTS #tmp_client_id;


    CREATE TABLE #tmp_client_id
    (
        client_id INT
    );
    IF @P_Client_Id IS NOT NULL
    BEGIN

        SET @Sql = N'INSERT INTO #tmp_client_id Select ' + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ');

        EXEC sp_executesql @Sql;
    END;

    DROP TABLE IF EXISTS #tmp_project_id;
    CREATE TABLE #tmp_project_id
    (
        project_id INT
    );
    IF @P_Project_Id IS NOT NULL
    BEGIN

        SET @Sql = N'INSERT INTO #tmp_project_id Select ' + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ');

        EXEC sp_executesql @Sql;

    END;

    IF @P_Invoice_Group_Id_From IS NOT NULL
    BEGIN
        SET @V_Param_String = CONCAT(@V_Param_String, 'Invoice Group: ', @P_Invoice_Group_Id_From);

        IF @P_Invoice_Group_Id_To IS NOT NULL
           AND @P_Invoice_Group_Id_To != @P_Invoice_Group_Id_From
            SET @V_Param_String = CONCAT(@V_Param_String, ' to ', @P_Invoice_Group_Id_To, ';    ');
        ELSE
            SET @V_Param_String = CONCAT(@V_Param_String, ';    ');
    END;

    IF @P_Invoice_From IS NOT NULL
    BEGIN
        SET @V_Param_String = CONCAT(@V_Param_String, 'Invoice Number: ', @P_Invoice_From);

        IF @P_Invoice_To IS NOT NULL
           AND @P_Invoice_To != @P_Invoice_From
            SET @V_Param_String = CONCAT(@V_Param_String, ' to ', @P_Invoice_To, ';    ');
        ELSE
            SET @V_Param_String = CONCAT(@V_Param_String, ';    ');
    END;

    IF @P_Batch_From IS NOT NULL
    BEGIN
        SET @V_Param_String = CONCAT(@V_Param_String, 'Batch: ', @P_Batch_From);

        IF @P_Batch_To IS NOT NULL
           AND @P_Batch_To != @P_Batch_From
            SET @V_Param_String = CONCAT(@V_Param_String, ' to ', @P_Batch_To, ';    ');
        ELSE
            SET @V_Param_String = CONCAT(@V_Param_String, ';    ');
    END;

    IF @P_Client_Id IS NOT NULL
    BEGIN
        SET @V_Param_String = CONCAT(   @V_Param_String,
                                        'Client: ',
                              (
                                  SELECT STUFF(
                                         (
                                             SELECT DISTINCT
                                                    CONCAT(';', icl.Am_Customer_Num)
                                             FROM CapsPay.Cl_Client icl
                                                 JOIN #tmp_client_id tc
                                                     ON tc.client_id = icl.Client_Id
                                             ORDER BY CONCAT(';', icl.Am_Customer_Num)
                                             FOR XML PATH('')
                                         ),
                                         1,
                                         1,
                                         ''
                                              ) AS clientNum
                              ),
                                        ';    '
                                    );
    END;

    IF @P_Project_Id IS NOT NULL
    BEGIN
        SET @V_Param_String = CONCAT(   @V_Param_String,
                                        'Project: ',
                              (
                                  SELECT STUFF(
                                         (
                                             SELECT DISTINCT
                                                    CONCAT(';', icl.Proj_Name)
                                             FROM CapsPay.Cl_Project icl
                                                 JOIN #tmp_project_id tc
                                                     ON tc.project_id = icl.Project_Id
                                             ORDER BY CONCAT(';', icl.Proj_Name)
                                             FOR XML PATH('')
                                         ),
                                         1,
                                         1,
                                         ''
                                              ) AS Proj_Name
                              ),
                                        ';    '
                                    );
    END;



    IF @P_Ssn_From IS NOT NULL
    BEGIN
        SET @V_Param_String = CONCAT(@V_Param_String, 'SSN: ', @P_Ssn_From);

        IF @P_Ssn_To IS NOT NULL
           AND @P_Ssn_To != @P_Ssn_From
            SET @V_Param_String = CONCAT(@V_Param_String, ' to ', @P_Ssn_To, ';    ');
        ELSE
            SET @V_Param_String = CONCAT(@V_Param_String, ';    ');
    END;

    IF @P_Invoice_Date_From IS NOT NULL
    BEGIN
        SET @V_Param_String
            = CONCAT(@V_Param_String, 'Invoice Date: ', FORMAT(CONVERT(DATE, @P_Invoice_Date_From), 'MM/dd/yyyy'));

        IF @P_Invoice_Date_To IS NOT NULL
           AND @P_Invoice_Date_To != @P_Invoice_Date_From
            SET @V_Param_String
                = CONCAT(@V_Param_String, ' to ', FORMAT(CONVERT(DATE, @P_Invoice_Date_To), 'MM/dd/yyyy'), ';    ');
        ELSE
            SET @V_Param_String = CONCAT(@V_Param_String, ';    ');
    END;

    IF @P_Check_Date_From IS NOT NULL
    BEGIN
        SET @V_Param_String
            = CONCAT(@V_Param_String, 'Check Date: ', FORMAT(CONVERT(DATE, @P_Check_Date_From), 'MM/dd/yyyy'));

        IF @P_Check_Date_To IS NOT NULL
           AND @P_Check_Date_To != @P_Check_Date_From
            SET @V_Param_String
                = CONCAT(@V_Param_String, ' to ', FORMAT(CONVERT(DATE, @P_Check_Date_To), 'MM/dd/yyyy'), ';    ');
        ELSE
            SET @V_Param_String = CONCAT(@V_Param_String, ';    ');
    END;

    IF @P_Sortby IS NOT NULL
        SET @V_Param_String = CONCAT(@V_Param_String, 'Sort By: ', @P_Sortby, ';    ');



    SET @V_User_Name =
    (
        SELECT CONCAT(ISNULL((First_Name), ''), ' ', ISNULL((Last_Name), ''))
        FROM CapsPay.Sys_Security_User
        WHERE Is_Deleted = 0
              AND Security_User_Id = @P_User_Id
    );


    DROP TABLE IF EXISTS #tmpkeys;
    CREATE TABLE #tmpkeys
    (
        ssn VARCHAR(20),
        last_name VARCHAR(50),
        first_name VARCHAR(50),
        pay_date DATE,
        Check_Number INT,
        wire_template_id VARCHAR(10),
        amount DECIMAL(18, 2),
        eor_name VARCHAR(50),
        user_name VARCHAR(8000),
        parameters VARCHAR(8000)
    );


    IF (@P_Is_Gtn_Process = 1)
    BEGIN
        INSERT INTO #tmpkeys
        SELECT CONCAT('xxx-xx-', RIGHT(ps.Ssn, 4)) ssn,
               ps.Last_Name,
               ps.First_Name,
               ps.Pay_Date,
               ps.Check_Number,
               tcded.Wire_Template_Id,
               tcded.Amount,
               aa_eor.Corp_Name,
               @V_User_Name,
               @V_Param_String
        FROM CapsPay.Ps_Pay_Sheet ps (NOLOCK)
            JOIN CapsPay.Tc_Timecard_Header tch (NOLOCK)
                ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                   AND tch.Is_Deleted = 0
            JOIN CapsPay.Pr_Invoice_Group ig
                ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                   AND ig.Is_Deleted = 0
                   AND ig.Is_Sent_To_Accounting = 1
            JOIN CapsPay.Pa_Batch pb (NOLOCK)
                ON pb.Batch_Id = tch.Batch_Id
                   AND pb.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Project proj
                ON pb.Project_Id = proj.Project_Id
                   AND proj.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Client cl
                ON proj.Client_Id = cl.Client_Id
                   AND cl.Is_Deleted = 0
            INNER JOIN CapsPay.Aa_Eor aa_eor
                ON aa_eor.Eor_Id = cl.Eor_Id
                   AND aa_eor.Is_Deleted = 0
            INNER JOIN CapsPay.Pr_Invoice inv (NOLOCK)
                ON inv.Invoice_Id = pb.Invoice_Id
                   AND inv.Is_Deleted = 0
            INNER JOIN CapsPay.Tc_Timecard_Deduction tcded
                ON tcded.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcded.Is_Deleted = 0
            JOIN CapsPay.Pr_Deduction_Type dedtype
                ON dedtype.Deduction_Type_Id = tcded.Deduction_Type_Id
                   AND dedtype.Is_Deleted = 0
				   AND dedtype.Deduction_Type LIKE 'WIRE%' 
				   AND ISNULL(dedtype.Deduction_Type,'')!='WIREFEE'
        WHERE ps.Invoice_Group_Id >= @P_Invoice_Group_Id_From
              AND ps.Invoice_Group_Id <= @P_Invoice_Group_Id_To
              AND ps.Is_Deleted = 0;


    END;
    ELSE IF (@P_Is_Gtn_Process = 0)
    BEGIN
        INSERT INTO #tmpkeys
        SELECT CONCAT('xxx-xx-', RIGHT(ps.Ssn, 4)) ssn,
               ps.Last_Name,
               ps.First_Name,
               ps.Pay_Date,
               ps.Check_Number,
               tcded.Wire_Template_Id,
               tcded.Amount,
               aa_eor.Corp_Name,
               @V_User_Name,
               @V_Param_String
        FROM CapsPay.Pr_Invoice_Group ig
            INNER JOIN CapsPay.Pr_Invoice inv
                ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
                   AND inv.Is_Deleted = 0
                   AND ig.Is_Sent_To_Accounting = 1
            INNER JOIN CapsPay.Pa_Batch pb
                ON inv.Invoice_Id = pb.Invoice_Id
                   AND pb.Is_Deleted = 0
            INNER JOIN CapsPay.Ps_Pay_Sheet ps
                ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
                   AND ig.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Project proj
                ON pb.Project_Id = proj.Project_Id
                   AND proj.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Client cl
                ON proj.Client_Id = cl.Client_Id
                   AND cl.Is_Deleted = 0
            INNER JOIN CapsPay.Aa_Eor aa_eor
                ON aa_eor.Eor_Id = cl.Eor_Id
                   AND aa_eor.Is_Deleted = 0
            INNER JOIN CapsPay.Ax_Office ofc
                ON pb.Office_Id = ofc.Office_Id
                   AND ofc.Is_Deleted = 0
            INNER JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
				   AND pb.Batch_Id = tch.Batch_Id
                   AND tch.Is_Deleted = 0
            INNER JOIN CapsPay.Tc_Timecard_Deduction tcded
                ON tcded.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcded.Is_Deleted = 0
            JOIN CapsPay.Pr_Deduction_Type dedtype
                ON dedtype.Deduction_Type_Id = tcded.Deduction_Type_Id
                   AND dedtype.Is_Deleted = 0
				   AND dedtype.Deduction_Type LIKE 'WIRE%' 
				   AND ISNULL(dedtype.Deduction_Type,'')!='WIREFEE'
        WHERE ig.Eor_Id = @P_Eor
              AND
              (
                  @P_Invoice_Group_Id_From IS NULL
                  OR
                  (
                      ig.Invoice_Group_Id >= @P_Invoice_Group_Id_From
                      AND ig.Invoice_Group_Id <= @P_Invoice_Group_Id_To
                  )
              )
              AND
              (
                  @P_Invoice_From IS NULL
                  OR
                  (
                      inv.Invoice_Num >= @P_Invoice_From
                      AND inv.Invoice_Num <= @P_Invoice_To
                  )
              )
              AND
              (
                  @P_Batch_From IS NULL
                  OR
                  (
                      pb.Batch_Id >= @P_Batch_From
                      AND pb.Batch_Id <= @P_Batch_To
                  )
              )
              AND
              (
                  @P_Ssn_From IS NULL
                  OR
                  (
                      ps.Ssn >= @P_Ssn_From
                      AND ps.Ssn <= @P_Ssn_To
                  )
              )
              AND
              (
                  @P_Office IS NULL
                  OR (ofc.Office_Id = @P_Office)
              )
              AND
              (
                  @P_Client_Id IS NULL
                  OR (cl.Client_Id IN
                      (
                          SELECT * FROM #tmp_client_id
                      )
                     )
              )
              AND
              (
                  @P_Project_Id IS NULL
                  OR (proj.Project_Id IN
                      (
                          SELECT * FROM #tmp_project_id
                      )
                     )
              )
              AND
              (
                  @P_Invoice_Date_From IS NULL
                  OR
                  (
                      ig.Pay_Date >= @P_Invoice_Date_From
                      AND ig.Pay_Date <= @P_Invoice_Date_To
                  )
              )
              AND
              (
                  @P_Check_Date_From IS NULL
                  OR
                  (
                      ps.Pay_Date >= @P_Check_Date_From
                      AND ps.Pay_Date <= @P_Check_Date_To
                  )
              )
              AND
              (
                  ig.Is_Sent_To_Accounting = 1
                  OR
                  (
                      (
                          @P_Invoice_Group_Id_From IS NOT NULL
                          AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To
                      )
                      OR
                      (
                          @P_Invoice_From IS NOT NULL
                          AND @P_Invoice_From = @P_Invoice_To
                      )
                      OR
                      (
                          @P_Batch_From IS NOT NULL
                          AND @P_Batch_From = @P_Batch_To
                      )
                  )
              )
              AND ig.Is_Deleted = 0;

    END;


    SELECT ssn,
           last_name,
           first_name,
           pay_date,
           Check_Number,
           wire_template_id,
           eor_name,
           user_name,
           parameters,
           SUM(amount) Amount
    FROM #tmpkeys tmp
    GROUP BY ssn,
             last_name,
             first_name,
             pay_date,
             Check_Number,
             wire_template_id,
             eor_name,
             user_name,
             parameters
    ORDER BY CASE
                 WHEN @P_Sortby = 'Employee' THEN
                     tmp.last_name
                 ELSE
                     CONVERT(VARCHAR(100),tmp.Check_Number)
             END ,
             CASE
                 WHEN @P_Sortby = 'Employee' THEN
                     tmp.first_name
                 ELSE
                      CONVERT(VARCHAR(100),tmp.Check_Number)
             END ;

END;
