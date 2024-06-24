SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [CapsPay].[rp_sagpphp_new] @P_Office_Id              TINYINT,
                                            @P_Client_Id              VARCHAR(MAX),
                                            @P_Union_Local_Id         VARCHAR(MAX),
                                            @P_Contract_Id            VARCHAR(MAX),
                                            @P_Project_Id             VARCHAR(MAX),
                                            @P_Client_Prod_Job_Num_Id VARCHAR(MAX),
                                            @P_Invoice_From           BIGINT,
                                            @P_Invoice_To             BIGINT,
                                            @P_Batch_From             BIGINT,
                                            @P_Batch_To               BIGINT,
                                            @P_Invoicedate_From       DATE,
                                            @P_Invoicedate_To         DATE,
                                            @P_Checkdate_From         DATE,
                                            @P_Checkdate_To           DATE,
                                            @P_Period_End_Date        VARCHAR(10),
                                            @P_Rptfmt                 VARCHAR(50),
                                            @P_User_Id                BIGINT,
                                            @P_Eor_Id                 TINYINT
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED; 

    DECLARE @Sql NVARCHAR(MAX);
    DECLARE @Totalsignatories BIGINT;
    DECLARE @Totalprojects BIGINT;
    DECLARE @Totalperformers BIGINT;
    DECLARE @Totalnumberpayments BIGINT;
    DECLARE @Grosssubject DECIMAL(18, 2);
    DECLARE @Grossamountpaid DECIMAL(18, 2);
    DECLARE @V_VarDate VARCHAR(10);

    IF OBJECT_ID('tempdb..#tmpExport') IS NOT NULL
        DROP TABLE #tmpExport;

    IF OBJECT_ID('tempdb..#tmp_contract_id') IS NOT NULL
        DROP TABLE #tmp_contract_id;

    IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id;

    IF OBJECT_ID('tempdb..#tmp_inv_num') IS NOT NULL
        DROP TABLE #tmp_inv_num;

    IF OBJECT_ID('tempdb..#columnNames') IS NOT NULL
        DROP TABLE #columnNames;

    IF OBJECT_ID('tempdb..#includecolumnNames') IS NOT NULL
        DROP TABLE #includecolumnNames;


    CREATE TABLE #tmpExport
        (
            record_order INT NOT NULL ,
            ouput_sort VARCHAR(100) ,
            output_record VARCHAR(MAX)
                DEFAULT '' NOT NULL
        );

    SET @V_VarDate = SUBSTRING(@P_Period_End_Date, 0, 3) + '-'
                     + SUBSTRING(@P_Period_End_Date, 3, 2) + '-'
                     + SUBSTRING(@P_Period_End_Date, 5, 4);

    IF @P_Invoice_To IS NULL
        SET @P_Invoice_To = @P_Invoice_From;

    IF @P_Batch_To IS NULL
        SET @P_Batch_To = @P_Batch_From;

    IF ISNULL(CONVERT(VARCHAR, @P_Eor_Id), '') = '' -- running from CR, not Application
        BEGIN
            SET @P_Office_Id = NULL;
            SET @P_Client_Id = NULL;
            SET @P_Union_Local_Id = NULL;
            SET @P_Contract_Id = NULL;
            SET @P_Project_Id = NULL;
            SET @P_Client_Prod_Job_Num_Id = NULL;
            SET @P_Invoice_From = NULL;
            SET @P_Invoice_To = NULL;
            SET @P_Batch_From = NULL;
            SET @P_Batch_To = NULL;
            SET @P_Invoicedate_From = '2013-02-01';
            SET @P_Invoicedate_To = '2013-03-31';
            SET @P_Checkdate_From = NULL;
            SET @P_Checkdate_To = NULL;
            SET @P_Period_End_Date = NULL;
            SET @P_Eor_Id = 57;
            SET @P_User_Id = 8;
        END;

    IF OBJECT_ID('tempdb..#tmp_client_prod_job_num_id') IS NOT NULL
        DROP TABLE #tmp_client_prod_job_num_id;

    IF OBJECT_ID('tempdb..#tmp_union_id') IS NOT NULL
        DROP TABLE #tmp_union_id;

    IF OBJECT_ID('tempdb..#tmp_sag_pphp') IS NOT NULL
        DROP TABLE #tmp_sag_pphp;

    CREATE TABLE #tmp_client_prod_job_num_id
        (
            client_prod_job_num_id VARCHAR(100)
        );

    SET @Sql = 'INSERT INTO #tmp_Client_Prod_Job_Num_Id Select '''
               + REPLACE(
                            @P_Client_Prod_Job_Num_Id ,
                            ',' ,
                            ''' UNION ALL Select '''
                        ) + '''';

    EXEC sp_executesql @Sql;

    CREATE TABLE #tmp_union_id
        (
            union_local_id VARCHAR(20)
        );

    SET @Sql = 'INSERT INTO #tmp_union_id Select '''
               + REPLACE(@P_Union_Local_Id, ',', ''' UNION ALL Select ''')
               + '''';

    EXEC sp_executesql @Sql;
    IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id;
    CREATE TABLE #tmp_client_id
        (
            client_id INT
        );

    SET @Sql = 'INSERT INTO #tmp_client_id Select '
               + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ');

    EXEC sp_executesql @Sql;

    CREATE TABLE #tmp_contract_id
        (
            contract_id INT
        );

    SET @Sql = 'INSERT INTO #tmp_contract_id Select '
               + REPLACE(@P_Contract_Id, ',', ' UNION ALL Select ');

    EXEC sp_executesql @Sql;

    CREATE TABLE #tmp_project_id
        (
            project_id INT
        );

    SET @Sql = 'INSERT INTO #tmp_project_id Select '
               + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ');

    EXEC sp_executesql @Sql;

    SELECT NULL AS contributionReport ,
           --CASE WHEN un.Union_Id = 'SAG-AFTRA' THEN 'SAGPH'
           --     WHEN un.Union_Id = 'AFTRA' THEN 'AFTRHR'
           --     ELSE un.Union_Id
           --END AS [union] ,
		   CASE WHEN cbg.Benefit_Group_Id = 3 THEN 'SAG-EX'
		        WHEN cbg.Benefit_Group_Id = 8 THEN 'AFTRA'
				ELSE un.Union_Id
           END AS [union] ,
           CONVERT(DATE, GETDATE()) AS fileDate ,
           'CAPS' AS payorName ,
           166245 AS payorId ,
           NULL AS payorState ,
           NULL AS totalSignatories ,
           NULL AS totalProjects ,
           NULL AS totalPerformers ,
           NULL AS totalNumberPayments ,
           NULL AS grossAmountPaid ,
           1 AS totalChecks ,
           NULL AS grossSubject ,
           REPLACE(cbg.Signatory_Name,',',' ') AS signatoryName ,
           cbg.Benefit_Grp_Id AS signatoryId ,
           NULL AS signatoryEmployerType ,
           cont_type.Sag_Xml_Contract_Type_Name AS contract ,
           NULL AS subContract ,
           NULL AS contractYear ,
           NULL AS contractRange ,
           proj.Job_Number AS productNumber ,
           NULL AS ISAN ,
           NULL AS EIDR ,
           NULL AS SagId ,
           REPLACE(proj.Proj_Name,',',' ') AS title ,
           NULL AS episodeNumber ,
           NULL AS episodeTitle ,
           NULL AS episodeSeason ,
           NULL AS pilotPresentationStatus ,
           NULL AS tvType ,
           ISNULL(proj.Principal_Photo_Start_Date, pb.Work_Start_Date) AS principalPhotoDate ,
           NULL AS madeFor ,
           NULL AS length ,
           ig.Pay_Date AS PPE ,
           NULL AS sessionDateTV ,
           NULL AS reuseDateTV ,
           NULL AS marketPaid ,
           NULL AS payTVInitialExhibition ,
           NULL AS payTVPaymentTriggerDate ,
           NULL AS sideLetter ,
           NULL AS ADID ,
           NULL AS ISCI ,
           REPLACE(cl.Client_Name,',',' ') AS sponsor ,
           NULL AS sponsorCode ,
           NULL AS product ,
           NULL AS productCode ,
           REPLACE(proj.Proj_Name,',',' ') AS commercialTitle ,
           NULL AS MSC ,
           ISNULL(proj.Principal_Photo_Start_Date, pb.Work_Start_Date) AS sessionDate ,
           NULL AS renegotiatedDate ,
           NULL AS cyclePeriod ,
           NULL AS cyclePeriodUnit ,
           NULL AS cycleBegin ,
           NULL AS cycleEnd ,
           NULL AS firstFixed ,
           NULL AS firstAir ,
           NULL AS mediaCode ,
           NULL AS mediaType ,
           NULL AS comLength ,
           NULL AS liftID ,
           NULL AS liftLength ,
           NULL AS dubDate ,
           NULL AS majorCities ,
           NULL AS units ,
           NULL AS unitsUpgrade ,
           NULL AS upgradeCode ,
           NULL AS filmDate ,
           NULL AS filmCity ,
           NULL AS filmState ,
           NULL AS filmStudio ,
           NULL AS recordDate ,
           NULL AS recordCity ,
           NULL AS recordState ,
           NULL AS recordStudio ,
           NULL AS addendumState ,
           NULL AS locationUK ,
           NULL AS locationIreland ,
           NULL AS locationEurope ,
           NULL AS locationJapan ,
           NULL AS locationAsia ,
           NULL AS locationWorld ,
           NULL AS spanish ,
           NULL AS useType ,
           NULL AS useDetail ,
           NULL AS trackID ,
           NULL AS trackLength ,
           NULL AS classAFrom ,
           NULL AS classATo ,
           NULL AS fromUse ,
           NULL AS toUse ,
           NULL AS classANumber ,
           NULL AS classADate ,
           NULL AS programCode ,
           NULL AS programName ,
           NULL AS networkCode ,
           NULL AS castLift ,
           NULL AS dmaCityCode ,
           NULL AS dmaCity ,
           NULL AS cableCode ,
           NULL AS cableName ,
           NULL AS payrollTaxes ,
           NULL AS handling ,
           NULL AS canadianTax ,
           NULL AS estimateNumber ,
           NULL AS PO ,
           NULL AS AFM1 ,
           NULL AS AFM2 ,
           NULL AS castVersion ,
           NULL AS multiTracking ,
           NULL AS sweetening ,
           NULL AS spots ,
           ps.Ssn AS employeeNumber ,
           ps.Ssn AS ssn ,
           REPLACE(ps.First_Name,',',' ') AS firstname ,
           REPLACE(ps.Middle_Initial,',',' ') AS middleName ,
           REPLACE(ps.Last_Name,',',' ') AS lastName ,
           loc.Fed_Id AS loanOutNumber ,
           loc.Corp_Name AS loanOutName ,
           IIF(sched_occ.Is_Talent = 1, 'Principal', 'Background') AS performerType ,
           NULL AS performerCategory ,
           NULL AS cameraCode ,
           NULL AS useFrom ,
           NULL AS useTo ,
           NULL AS minor ,
           NULL AS stateCode ,
           NULL AS localCode ,
           NULL AS agentCode ,
           NULL AS beneficiaryName ,
           NULL AS beneficiaryID ,
           NULL AS beneficiaryEntityName ,
           NULL AS beneficiaryEntityNumber ,
           inv.Invoice_Num AS invoiceNumber ,
           ig.Pay_Date AS invoiceDate ,
           NULL AS invoiceType ,
           NULL AS creditInvoice ,
           NULL AS invoiceComments ,
           NULL AS apply ,
           NULL AS include ,
           NULL AS hoursWorked ,
           NULL AS daysWorked ,
           NULL AS paymentCode ,
           NULL AS paymentDescription ,
           NULL AS numberTags ,
           '1' AS paymentType ,
           '3' AS activityCode ,
           tcf.Fringe_Quantity AS wages ,
           NULL AS miscAmount ,
           NULL AS percentageOverScale ,
           tcf.Fringe_Quantity AS subjecttoPH ,
           tcf.Fringe_Amount AS pHContrib ,
           tcf.Fringe_Rate AS contribPercent ,
           NULL AS pensionContrib ,
           NULL AS pensionPercent ,
           NULL AS healthContrib ,
           NULL AS healthPercent ,
           NULL AS iacContrib ,
           NULL AS iacPercent ,
           NULL AS amfContrib ,
           NULL AS amfPercent ,
           NULL AS ldPercent ,
           NULL AS ldAmount ,
           ps.Check_Number AS checkNumber
    INTO   #tmp_sag_pphp
    FROM   CapsPay.Pr_Invoice_Group ig
           INNER JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                                                AND inv.Is_Deleted = 0
           INNER JOIN CapsPay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id
                                             AND pb.Is_Deleted = 0
           INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Batch_Id = pb.Batch_Id
                                                        AND tch.Is_Deleted = 0
           INNER JOIN CapsPay.Tc_Fringe tcf ON tcf.Timecard_Header_Id = tch.Timecard_Header_Id
                                               AND tcf.Is_Deleted = 0
           INNER JOIN CapsPay.Fr_Fringe_Line frl ON frl.Fr_Fringe_Line_Id = tcf.Fr_Fringe_Line_Id
		   AND frl.Is_Deleted=0 AND frl.Is_Info_Only=0
           INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                                 AND ps.Is_Deleted = 0
           LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp loc ON loc.Eor_Loan_Out_Corp_Id = ps.Eor_Loan_Out_Corp_Id
                                                         AND loc.Is_Deleted = 0
           INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ ON sched_occ.Schedule_Occupation_Id = tcf.Schedule_Occupation_Id
                                                                  AND sched_occ.Is_Deleted = 0
           INNER JOIN CapsPay.Hg_Schedule sched ON sched.Schedule_Id = sched_occ.Schedule_Id
                                                   AND sched.Is_Deleted = 0
           INNER JOIN CapsPay.Hg_Union_Contract uncont ON uncont.Union_Contract_Id = sched.Union_Contract_Id
                                                          AND uncont.Is_Deleted = 0
           INNER JOIN CapsPay.Hg_Contract cont ON cont.Contract_Id = uncont.Contract_Id
                                                  AND cont.Is_Deleted = 0
                                                  AND (   @P_Contract_Id IS NULL
                                                          OR ( cont.Contract_Id IN (   SELECT *
                                                                                       FROM   #tmp_contract_id
                                                                                   )
                                                             )
                                                      )
           INNER JOIN CapsPay.Ax_Union_Local un ON un.Union_Local_Id = uncont.Union_Local_Id
                                                   AND un.Is_Deleted = 0
           INNER JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id
                                                 AND proj.Is_Deleted = 0
                                                 AND (   @P_Project_Id IS NULL
                                                         OR ( proj.Project_Id IN (   SELECT *
                                                                                     FROM   #tmp_project_id
                                                                                 )
                                                            )
                                                     )
           INNER JOIN CapsPay.Cl_Client cl ON cl.Client_Id = proj.Client_Id
                                              AND cl.Is_Deleted = 0
                                              AND (   @P_Client_Id IS NULL
                                                      OR ( cl.Client_Id IN (   SELECT *
                                                                               FROM   #tmp_client_id
                                                                           )
                                                         )
                                                  )
           LEFT JOIN CapsPay.Cl_Project_Benefit_Grp cbg ON cbg.Project_Id = proj.Project_Id
                                                          AND cbg.Is_Deleted = 0
           LEFT JOIN CapsPay.Cc_Benefit_Group bg ON bg.Benefit_Group_Id = cbg.Benefit_Group_Id
                                                    AND bg.Is_Deleted = 0
           INNER JOIN CapsPay.Sag_Xml_Contract_Type cont_type ON cont_type.Sag_Xml_Contract_Type_Id = cbg.Sag_Xml_Contract_Type_Id
                                                            AND cont_type.Is_Deleted = 0
           INNER JOIN CapsPay.Tc_Timecard_Type tt ON tt.Timecard_Type_Id = tch.Timecard_Type_Id
                                                     AND tt.Is_Deleted = 0
           LEFT JOIN CapsPay.Hg_Union_Contract_Benefit_Group unContBenefit ON uncont.Union_Contract_Id = unContBenefit.Union_Contract_Id
                                                                              AND unContBenefit.Is_Deleted = 0
                                                                              AND unContBenefit.Benefit_Group_Id IN (   SELECT DISTINCT Benefit_Group_Id
                                                                                                                        FROM   CapsPay.Cc_Benefit_Group
                                                                                                                        WHERE  Benefit_Group = 'SAGPPHP'
                                                                                                                               OR Benefit_Group = 'AFTRA'
                                                                                                                                  AND Is_Deleted = 0
                                                                                                                    )
           INNER JOIN CapsPay.Ax_Office ofc ON ofc.Office_Id = ig.Office_Id
                                               AND ofc.Is_Deleted = 0
    WHERE  ig.Is_Deleted = 0
           AND ig.Eor_Id = @P_Eor_Id
           AND (   @P_Office_Id IS NULL
                   OR ofc.Office_Id = @P_Office_Id
               )
           AND (   @P_Client_Id IS NULL
                   OR ( cl.Client_Id IN (   SELECT *
                                            FROM   #tmp_client_id
                                        )
                      )
               )
           AND (   @P_Contract_Id IS NULL
                   OR ( cont.Contract_Id IN (   SELECT *
                                                FROM   #tmp_contract_id
                                            )
                      )
               )
           AND (   @P_Union_Local_Id IS NULL
                   OR ( un.Union_Id IN (   SELECT *
                                           FROM   #tmp_union_id
                                       )
                      )
               )
           AND (   @P_Project_Id IS NULL
                   OR ( proj.Project_Id IN (   SELECT *
                                               FROM   #tmp_project_id
                                           )
                      )
               )
           AND (   @P_Client_Prod_Job_Num_Id IS NULL
                   OR ( proj.Job_Number IN (   SELECT *
                                               FROM   #tmp_client_prod_job_num_id
                                           )
                      )
               )
           AND (   @P_Invoice_From IS NULL
                   OR (   inv.Invoice_Num >= @P_Invoice_From
                          AND inv.Invoice_Num <= @P_Invoice_To
                      )
               )
           AND (   @P_Batch_From IS NULL
                   OR (   tch.Batch_Id >= @P_Batch_From
                          AND tch.Batch_Id <= @P_Batch_To
                      )
               )
           AND (   @P_Invoicedate_From IS NULL
                   OR (   ig.Pay_Date >= @P_Invoicedate_From
                          AND ig.Pay_Date <= @P_Invoicedate_To
                      )
               )
           AND (   @P_Checkdate_From IS NULL
                   OR (   ps.Pay_Date >= @P_Checkdate_From
                          AND ps.Pay_Date <= @P_Checkdate_To
                      )
               )
           AND ig.Is_Sent_To_Accounting = 1
           AND (   cont.Contract_Name LIKE '%SAG%'
                   OR un.Union_Id LIKE '%SAG%'
                   OR un.Description LIKE '%SAG%'
                   OR cont.Contract_Name LIKE '%AFTRA%'
                   OR un.Union_Id LIKE '%AFTRA%'
                   OR un.Description LIKE '%AFTRA%'
               );

    SELECT DISTINCT ig.Invoice_Group_Id
    INTO   #tmp_inv_num
    FROM   CapsPay.tc_timecard_gross tcg
           JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                                                  AND tch.Is_Deleted = 0
           JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                           AND ps.Is_Deleted = 0
           JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                                               AND ig.Is_Deleted = 0
           JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Group_Id = ps.Invoice_Group_Id
                                          AND inv.Is_Deleted = 0
           INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ ON sched_occ.Schedule_Occupation_Id = tcg.Schedule_Occupation_Id
                                                                  AND sched_occ.Is_Deleted = 0
           INNER JOIN CapsPay.Hg_Schedule sched ON sched.Schedule_Id = sched_occ.Schedule_Id
                                                   AND sched.Is_Deleted = 0
           INNER JOIN CapsPay.Hg_Union_Contract uncont ON uncont.Union_Contract_Id = sched.Union_Contract_Id
                                                          AND uncont.Is_Deleted = 0
           JOIN CapsPay.Cl_Project proj ON proj.Project_Id = ig.Project_Id
                                           AND proj.Is_Deleted = 0
           INNER JOIN CapsPay.Hg_Contract cont ON cont.Contract_Id = uncont.Contract_Id
                                                  AND cont.Is_Deleted = 0
                                                  AND (   @P_Contract_Id IS NULL
                                                          OR ( cont.Contract_Id IN (   SELECT *
                                                                                       FROM   #tmp_contract_id
                                                                                   )
                                                             )
                                                      )
           INNER JOIN CapsPay.Ax_Union_Local un ON un.Union_Local_Id = uncont.Union_Local_Id
                                                   AND un.Is_Deleted = 0
    WHERE  tcg.Is_Deleted = 0
           AND (   @P_Office_Id IS NULL
                   OR ig.Office_Id = @P_Office_Id
               )
           AND (   @P_Client_Id IS NULL
                   OR ( ig.Client_Id IN (   SELECT *
                                            FROM   #tmp_client_id
                                        )
                      )
               )
           AND (   @P_Contract_Id IS NULL
                   OR ( cont.Contract_Id IN (   SELECT *
                                                FROM   #tmp_contract_id
                                            )
                      )
               )
           AND (   @P_Union_Local_Id IS NULL
                   OR ( un.Union_Id IN (   SELECT *
                                           FROM   #tmp_union_id
                                       )
                      )
               )
           AND (   @P_Project_Id IS NULL
                   OR ( proj.Project_Id IN (   SELECT *
                                               FROM   #tmp_project_id
                                           )
                      )
               )
           AND (   @P_Client_Prod_Job_Num_Id IS NULL
                   OR ( proj.Job_Number IN (   SELECT *
                                               FROM   #tmp_client_prod_job_num_id
                                           )
                      )
               )
           AND (   @P_Invoice_From IS NULL
                   OR (   inv.Invoice_Num >= @P_Invoice_From
                          AND inv.Invoice_Num <= @P_Invoice_To
                      )
               )
           AND (   @P_Batch_From IS NULL
                   OR (   tch.Batch_Id >= @P_Batch_From
                          AND tch.Batch_Id <= @P_Batch_To
                      )
               )
           AND (   @P_Invoicedate_From IS NULL
                   OR (   ig.Pay_Date >= @P_Invoicedate_From
                          AND ig.Pay_Date <= @P_Invoicedate_To
                      )
               )
           AND (   @P_Checkdate_From IS NULL
                   OR (   ps.Pay_Date >= @P_Checkdate_From
                          AND ps.Pay_Date <= @P_Checkdate_To
                      )
               )
           AND ig.Is_Sent_To_Accounting = 1
           AND (   cont.Contract_Name LIKE '%SAG%'
                   OR cont.Contract_Name LIKE '%AFTRA%'
                   OR un.Union_Id LIKE '%SAG%'
                   OR un.Description LIKE '%SAG%'
                   OR cont.Contract_Name LIKE '%AFTRA%'
                   OR un.Union_Id LIKE '%AFTRA%'
                   OR un.Description LIKE '%AFTRA%'
               );

    SELECT @Grosssubject = SUM(earnings_total)
    FROM   (   SELECT SUM(tcg.G_Gross) AS earnings_total
               FROM   CapsPay.vw_tc_timecard_gross tcg
                      JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                                                             AND tch.Is_Deleted = 0
                      JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                                      AND ps.Is_Deleted = 0
                      JOIN #tmp_inv_num inv ON inv.Invoice_Group_Id = ps.Invoice_Group_Id
               WHERE  tcg.Is_Deleted = 0
               UNION ALL
               SELECT ISNULL(SUM(tcg.Other_Pay_Total_Gross), 0) AS earnings_total
               FROM   CapsPay.vw_Tc_Other_Pay tcg
                      JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                                                             AND tch.Is_Deleted = 0
                      JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                                      AND ps.Is_Deleted = 0
                      JOIN #tmp_inv_num inv ON inv.Invoice_Group_Id = ps.Invoice_Group_Id
               WHERE  tcg.Is_Deleted = 0
           ) AS a;

    SELECT @Grossamountpaid = SUM(ps.Net_Amount)
    FROM   CapsPay.Ps_Pay_Sheet ps
           JOIN #tmp_inv_num inv ON inv.Invoice_Group_Id = ps.Invoice_Group_Id
    WHERE  ps.Is_Deleted = 0;

    SELECT @Totalsignatories = COUNT(DISTINCT signatoryName) ,
           @Totalprojects = COUNT(DISTINCT title) ,
           @Totalperformers = COUNT(DISTINCT employeeNumber) ,
           @Totalnumberpayments = COUNT(DISTINCT checkNumber)
    -- @Grossamountpaid = SUM(phcontrib)
    FROM   #tmp_sag_pphp;

    UPDATE #tmp_sag_pphp
    SET    totalSignatories = @Totalsignatories ,
           totalProjects = @Totalprojects ,
           totalPerformers = @Totalperformers ,
           totalNumberPayments = @Totalnumberpayments ,
           grossSubject = @Grosssubject ,
           grossAmountPaid = @Grossamountpaid 

    IF ( @P_Rptfmt = 'CSV' )
        BEGIN

            DECLARE @Field_Delimiter VARCHAR(2);

            SET @Field_Delimiter = ',';

            CREATE TABLE #columnNames
                (
                    Id INT IDENTITY ,
                    Name VARCHAR(100)
                );

            CREATE TABLE #includecolumnNames
                (
                    Id INT IDENTITY ,
                    Name VARCHAR(100)
                );

            INSERT INTO #columnNames ( Name )
            VALUES ( 'Union' ) ,
                ( 'fileDate' ) ,
                ( 'payorName' ) ,
                ( 'payorId' ) ,
                ( 'totalsignatories' ) ,
                ( 'totalprojects' ) ,
                ( 'totalperformers' ) ,
                ( 'totalNumberPayments' ) ,
                ( 'grossAmountPaid' ) ,
                ( 'totalChecks' ) ,
                ( 'signatoryName' ) ,
                ( 'signatoryId' ) ,
                ( 'contract' ) ,
                ( 'title' ) ,
                ( 'principalPhotoDate' ) ,
                ( 'PPE' ) ,
                ( 'sponsor' ) ,
                ( 'commercialTitle' ) ,
                ( 'sessionDate' ) ,
                ( 'employeeNumber' ) ,
                ( 'ssn' ) ,
                ( 'firstname' ) ,
                ( 'middleName' ) ,
                ( 'lastName' ) ,
                ( 'performerType' ) ,
                ( 'invoiceNumber' ) ,
                ( 'invoiceDate' ) ,
                ( 'paymentType' ) ,
                ( 'activityCode' ) ,
                ( 'wages' ) ,
                ( 'subjecttoPH' ) ,
                ( 'pHContrib' ) ,
                ( 'contribpercent' ) ,
                ( 'checkNumber' );


            DECLARE @i INT = 1;
            DECLARE @j INT = 1;
            DECLARE @colname VARCHAR(100);

            WHILE ( @i <= (   SELECT COUNT(*)
                              FROM   #columnNames
                          )
                  )
                BEGIN
                    SET @colname = (   SELECT Name
                                       FROM   #columnNames
                                       WHERE  Id = @i
                                   );

                    SET @Sql = 'INSERT INTO #includecolumnNames SELECT DISTINCT '''
                               + @colname + ''' FROM #tmp_sag_pphp WHERE ['
                               + @colname + '] IS NOT NULL';
                    EXEC sp_executesql @Sql;
                    SET @i = @i + 1;
                END;

            DECLARE @pql NVARCHAR(MAX) = '';
            DECLARE @rql NVARCHAR(MAX) = '';

            SET @pql = 'Insert Into #tmpExport Select 0,NULL,';

            WHILE ( @j <= (   SELECT COUNT(*)
                              FROM   #includecolumnNames
                          )
                  )
                BEGIN
                    SET @colname = (   SELECT Name
                                       FROM   #includecolumnNames
                                       WHERE  Id = @j
                                   );
                    SET @rql = @rql
                               + CONCAT(
                                           '[' + @colname + ']' ,
                                           @Field_Delimiter
                                       );
                    SET @j = @j + 1;
                END;
            SET @pql = CONCAT(
                                 @pql ,
                                 '''' ,
                                 SUBSTRING(@rql, 1, IIF(LEN(@rql)=0,LEN(@rql),LEN(@rql) - 1)),
                                 ''''
                             );

			SET @pql= REPLACE(REPLACE(@pql,'[',''),']','')
            EXEC sp_executesql @pql;

            SET @rql = REPLACE(@rql, ',', ','','',');

            SET @Sql = CASE WHEN ISNULL(@rql,'')!='' THEN '   INSERT Into #tmpExport SELECT 1,
                                         NULL,
                                         CONCAT(' + @rql
                       + ''''')
                                  FROM #tmp_sag_pphp' ELSE '' END

            EXEC sp_executesql @Sql;


            SELECT output_record AS output_record
            FROM   #tmpExport;
        END;
    ELSE
        SELECT   *
        FROM     #tmp_sag_pphp
        ORDER BY contract ,
                 [union] ,
                 productNumber ,
                 employeeNumber ,
                 invoiceNumber;

    IF OBJECT_ID('tempdb..#tmpExport') IS NOT NULL
        DROP TABLE #tmpExport;

    IF OBJECT_ID('tempdb..#tmp_contract_id') IS NOT NULL
        DROP TABLE #tmp_contract_id;

    IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id;

    IF OBJECT_ID('tempdb..#tmp_inv_num') IS NOT NULL
        DROP TABLE #tmp_inv_num;

    IF OBJECT_ID('tempdb..#columnNames') IS NOT NULL
        DROP TABLE #columnNames;

    IF OBJECT_ID('tempdb..#includecolumnNames') IS NOT NULL
        DROP TABLE #includecolumnNames;

END;
GO