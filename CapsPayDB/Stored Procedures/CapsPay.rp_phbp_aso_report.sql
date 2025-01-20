SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE [CapsPay].[rp_phbp_aso_report] @P_Office_Id          INT,
                                                @P_Client_Id          VARCHAR(Max),
                                                @P_Union_Local_Id     VARCHAR(Max),
                                                @P_Contract_Id        VARCHAR(Max),
                                                @P_Invoice_Num_From   BIGINT,
                                                @P_Invoice_Num_To     BIGINT,
                                                @P_Job_Num            VARCHAR(Max),
                                                @P_Batch_Id_From      BIGINT,
                                                @P_Batch_Id_To        BIGINT,
                                                @P_Invoice_Date_From  DATE,
                                                @P_Invoice_Date_To    DATE,
                                                @P_Check_Date_From    DATE,
                                                @P_Check_Date_To      DATE,
                                                @P_Work_Date_From     DATE,
                                                @P_Work_Date_To       DATE,
                                                @P_Sort_By            VARCHAR(50),
                                                @P_Is_Show_Adjustment SMALLINT,
                                                @P_Is_Print_Params    TINYINT,
                                                @P_Eor_Id             TINYINT,
                                                @P_User_Id            INT
-- User running report
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    DECLARE @Swgv_Username VARCHAR(8000);
    DECLARE @Swgv_Field_Delimiter VARCHAR(8000);
    DECLARE @Swgv_Ptransmissiondate VARCHAR(8000);
    DECLARE @Swgv_Paramstr VARCHAR(8000);
    DECLARE @Swgv_Rownum VARCHAR(8000);
    DECLARE @Sql NVARCHAR(MAX);

    IF ISNULL(CONVERT(VARCHAR, @P_Eor_Id), '') = '57' -- running from CR, not Application					
    BEGIN
        SET @P_Office_Id = NULL;
        SET @P_Client_Id = 'RSAU01';
        SET @P_Union_Local_Id = NULL;
        SET @P_Contract_Id = 'PHBP, PHBP2-PSA-AICP';
        SET @P_Invoice_Num_From = NULL;
        SET @P_Invoice_Num_To = NULL;
        SET @P_Job_Num = NULL;
        SET @P_Batch_Id_From = NULL;
        SET @P_Batch_Id_To = NULL;
        SET @P_Invoice_Date_From = '2014-02-02';
        SET @P_Invoice_Date_To = '2014-02-21';
        SET @P_Check_Date_From = NULL;
        SET @P_Check_Date_To = NULL;
        SET @P_Work_Date_From = NULL;
        SET @P_Work_Date_To = NULL;
        SET @P_Sort_By = 'Client';
        SET @P_Eor_Id = '1';
        SET @P_User_Id =
        (
            SELECT Security_User_Id
            FROM CapsPay.Sys_Security_User
            WHERE User_Id = 'manusd'
                  AND Is_Deleted = 0
        );
    END;

    CREATE TABLE #tmp_client_id
    (
        client_id INT
    );

    SET @Sql = N'INSERT INTO #tmp_client_id Select ' + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ');

    EXEC sp_executesql @Sql;

    /*Read union*/
    CREATE TABLE #tmp_union_id
    (
        union_local_id INT
    );

    SET @Sql = N'INSERT INTO #tmp_union_id Select ' + REPLACE(@P_Union_Local_Id, ',', ' UNION ALL Select ');

    EXEC sp_executesql @Sql;

    /*Read Contract*/
    CREATE TABLE #tmp_contract_id
    (
        contract_id INT
    );

    SET @Sql = N'INSERT INTO #tmp_contract_id Select ' + REPLACE(@P_Contract_Id, ',', ' UNION ALL Select ');

    EXEC sp_executesql @Sql;

    /*Read Contract*/
    CREATE TABLE #tmp_job_num
    (
        job_num VARCHAR(50)
    );

    SET @Sql = N'INSERT INTO #tmp_job_Num Select ' + REPLACE(@P_Job_Num, ',', ' UNION ALL Select ');

    EXEC sp_executesql @Sql;

    --  -----------------------------------
    --  check for valid parameters/set defaults
    --  -----------------------------------
    IF @P_Sort_By IS NULL
        SET @P_Sort_By = 'Client';

    IF @P_Is_Show_Adjustment IS NULL
        SET @P_Is_Show_Adjustment = 1; -- include

    --  -----------------------------------
    --  Parameter/criteria string
    --  -----------------------------------
    SET @Swgv_Paramstr = '';

    IF @P_Eor_Id IS NOT NULL
        SET @Swgv_Paramstr = @Swgv_Paramstr + 'Corp: ' +
                             (
                                 SELECT Corp_Name FROM CapsPay.Aa_Eor WHERE Eor_Id = @P_Eor_Id
                             ) + ';    ';

    IF @P_Office_Id IS NOT NULL
        SET @Swgv_Paramstr = @Swgv_Paramstr + 'Office: ' +
                             (
                                 SELECT Process_Center_Name
                                 FROM CapsPay.Ax_Office
                                 WHERE Office_Id = @P_Office_Id
                             ) + ';    ';

    IF @P_Client_Id IS NOT NULL
    BEGIN
        SET @Swgv_Paramstr = CONCAT(   @Swgv_Paramstr,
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
                                             ) AS Client_name
                             ),
                                       ';    '
                                   );
    END;

    IF @P_Union_Local_Id IS NOT NULL
    BEGIN
        SET @Swgv_Paramstr = CONCAT(   @Swgv_Paramstr,
                                       'Union: ',
                             (
                                 SELECT STUFF(
                                        (
                                            SELECT DISTINCT
                                                   CONCAT(';', ulc.Union_Id)
                                            FROM CapsPay.Ax_Union_Local ulc
                                                JOIN #tmp_union_id tu
                                                    ON tu.union_local_id = ulc.Union_Local_Id
                                            ORDER BY CONCAT(';', ulc.Union_Id)
                                            FOR XML PATH('')
                                        ),
                                        1,
                                        1,
                                        ''
                                             ) AS union_id
                             ),
                                       ';    '
                                   );
    END;

    IF @P_Contract_Id IS NOT NULL
    BEGIN
        SET @Swgv_Paramstr = CONCAT(   @Swgv_Paramstr,
                                       'Contract: ',
                             (
                                 SELECT STUFF(
                                        (
                                            SELECT DISTINCT
                                                   CONCAT(';', hcont.Contract_Name)
                                            FROM CapsPay.Hg_Contract hcont
                                                JOIN #tmp_contract_id tc
                                                    ON tc.contract_id = hcont.Contract_Id
                                            ORDER BY CONCAT(';', hcont.Contract_Name)
                                            FOR XML PATH('')
                                        ),
                                        1,
                                        1,
                                        ''
                                             ) AS union_id
                             ),
                                       ';    '
                                   );
    END;

    IF @P_Invoice_Num_From IS NOT NULL
    BEGIN
        SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Invoice #: ', @P_Invoice_Num_From);

        IF @P_Invoice_Num_To IS NOT NULL
           AND @P_Invoice_Num_To != @P_Invoice_Num_From
            SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ' to ', @P_Invoice_Num_To, ';    ');
        ELSE
            SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ';    ');
    END;

    IF @P_Job_Num IS NOT NULL
    BEGIN
        SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Job #: ', @P_Job_Num, ';    ');
    END;

    IF @P_Batch_Id_From IS NOT NULL
    BEGIN
        SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Batch #: ', @P_Batch_Id_From);

        IF @P_Batch_Id_To IS NOT NULL
           AND @P_Batch_Id_To != @P_Batch_Id_From
            SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ' to ', @P_Batch_Id_To, ';    ');
        ELSE
            SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ';    ');
    END;

    IF @P_Invoice_Date_From IS NOT NULL
    BEGIN
        SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Invoice Date: ', FORMAT(@P_Invoice_Date_From, 'MM/dd/yyyy'));

        IF @P_Invoice_Date_To IS NOT NULL
           AND @P_Invoice_Date_To != @P_Invoice_Date_From
            SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ' to ', FORMAT(@P_Invoice_Date_To, 'MM/dd/yyyy'), ';    ');
        ELSE
            SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ';    ');
    END;

    IF @P_Check_Date_From IS NOT NULL
    BEGIN
        SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Check Date: ', FORMAT(@P_Check_Date_From, 'MM/dd/yyyy'));

        IF @P_Check_Date_To IS NOT NULL
           AND @P_Check_Date_To != @P_Check_Date_From
            SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ' to ', FORMAT(@P_Check_Date_To, 'MM/dd/yyyy'), ';    ');
        ELSE
            SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ';    ');
    END;

    IF @P_Work_Date_From IS NOT NULL
    BEGIN
        SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Work Date: ', FORMAT(@P_Work_Date_From, 'MM/dd/yyyy'));

        IF @P_Work_Date_To IS NOT NULL
           AND @P_Work_Date_To != @P_Work_Date_From
            SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ' to ', FORMAT(@P_Work_Date_To, 'MM/dd/yyyy'), ';    ');
        ELSE
            SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ';    ');
    END;

    IF @P_Sort_By IS NOT NULL
        SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Sort By: ', @P_Sort_By, ';    ');
    ELSE
        SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ';    ');

    IF @P_Is_Show_Adjustment IS NOT NULL
        SET @Swgv_Paramstr = CONCAT(   @Swgv_Paramstr,
                                       'Adjustments: ',
                                       (CASE @P_Is_Show_Adjustment
                                            WHEN 0 THEN
                                                'Exclude'
                                            WHEN 1 THEN
                                                'Include'
                                            WHEN 2 THEN
                                                'Adjustments only'
                                        END
                                       ),
                                       ';    '
                                   );

    -- Drop temporary tables
    ----------------------------------------------------------------------------------------------------
    -- Temp tables
    IF OBJECT_ID('tempdb..#tmpGross') IS NOT NULL
        DROP TABLE #tmpgross;

    IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys;

    IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking;

    IF OBJECT_ID('tempdb..#tmpFringe') IS NOT NULL
        DROP TABLE #tmpfringe;

    IF OBJECT_ID('tempdb..#tFinal') IS NOT NULL
        DROP TABLE #tfinal;

    ----------------------------------------------------------------------------------------------------
    --
    -- 	report resultset
    --
    CREATE TABLE #tfinal
    (
        ccustno VARCHAR(20),   -- Unused in Crystal report
        cempno VARCHAR(20),    -- unused in Crystal report
        cfname VARCHAR(50),
        clname VARCHAR(50),
        empemail VARCHAR(100),
        cminitial VARCHAR(50),
        cssn VARCHAR(15),
        cbirthdate DATE,
        caddr VARCHAR(100),
		caddr2 VARCHAR(100),
        ccity VARCHAR(40),
        cstate VARCHAR(10),
        czip VARCHAR(15),
        ccompany VARCHAR(100),
        cperftype VARCHAR(40),
        cperfdesc VARCHAR(80), -- Unused in Crystal report
        cjobname VARCHAR(100),
        dworkstart DATE,
        dworkend DATE,
        nunits DECIMAL(20, 2),
        ndays INT,
        npaid DECIMAL(20, 2),
        lrelease SMALLINT,     -- Unused in Crystal report
        cf001col VARCHAR(40),  -- Unused in Crystal report
        nf001amt DECIMAL(20, 2),
        cemail VARCHAR(50),    -- Unsed in Crystal report
        is_negative SMALLINT,
                               -- additional columns for AM variables    
        am_creportuser VARCHAR(50),
        am_ccompany VARCHAR(50),
        am_ctitle VARCHAR(50),
        paramstr VARCHAR(MAX),
        invoicenum BIGINT,
        batchid BIGINT
    );

    IF @P_Eor_Id IS NULL
    BEGIN
        SELECT ccustno,
               cempno,
               cfname,
               clname,
               empemail,
			   cminitial,
               cssn,
               cbirthdate,
               caddr,
			   caddr2,
               ccity,
               cstate,
               czip,
               ccompany,
               cperftype,
               cperfdesc,
               cjobname,
               dworkstart,
               dworkend,
               nunits,
               ndays,
               npaid,
               lrelease,
               cf001col,
               nf001amt,
               cemail,
               -- additional columns for AM variables    
               am_creportuser,
               am_ccompany,
               am_ctitle,
               paramstr,
               invoicenum,
               batchid
        FROM #tfinal;

        RETURN;
    END;

    --	
    --	gross
    --
    SELECT idpay_sheet,
           is_negative,
           idscheduleoccupation,
           idEor_employee,
           idClient,
           idProject,
           idContract,
           idUnionLocal,
           cworkstate,
           cperftype,
           cperfdesc,
           work_start_date AS dworkstart,
           work_end_date AS dworkend,
           work_days AS ndays,
           --    DATEDIFF(work_end_date, work_start_date) + 1 as ndays,
           pension_hours AS nunits,
           pay_amounts AS npaid,
           Invoice_Num,
           Batch_Id
    INTO #tmpgross
    FROM
    (
        SELECT ps.Pay_Sheet_Id AS idpay_sheet,
               ISNULL(   (CASE
                              WHEN tcha.Is_Void_Check > tcha.Is_Negative_Adjustment THEN
                                  tcha.Is_Void_Check
                              ELSE
                                  tcha.Is_Negative_Adjustment
                          END
                         ),
                         0
                     ) AS is_negative,
               tcg.Schedule_Occupation_Id AS idscheduleoccupation,
               MAX(tch.Eor_Employee_Id) AS idEor_employee,
               MAX(proj.Client_Id) AS idClient,
               MAX(pb.Project_Id) AS idProject,
               MAX(tcg.Contract_Id) AS idContract,
               MAX(tcg.Union_Local_Id) AS idUnionLocal,
               STUFF(
                        (
                            SELECT DISTINCT
                                   CONCAT(',', tgross.Work_State)
                            FROM CapsPay.Tc_Timecard_Gross tgross
                                INNER JOIN CapsPay.Tc_Timecard_Header tcHeader
                                    ON tgross.Timecard_Header_Id = tcHeader.Timecard_Header_Id
                                       AND tcHeader.Is_Deleted = 0
                            WHERE tcHeader.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                  AND tgross.Is_Deleted = 0
                            ORDER BY CONCAT(',', tgross.Work_State)
                            FOR XML PATH(''), TYPE
                        ).value('.', 'NVARCHAR(MAX)'),
                        1,
                        1,
                        ''
                    ) AS cworkstate,
               MAX(sch_occ.Occ_Code) AS cperftype,
               MAX(sch_occ.[Description]) AS cperfdesc,
               MIN(tcg.Work_Start_Date) AS work_start_date,
               MAX(tcg.Work_End_Date) AS work_end_date,
               CASE
                   WHEN MIN(tch.Timecard_Type_Id) = 5 THEN
                       DATEDIFF(Dd, MAX(tcg.Work_Start_Date), MAX(tcg.Work_End_Date)) + 1
                   ELSE
                       COUNT(DISTINCT tcg.Work_Start_Date)
               END AS work_days,
               SUM(ISNULL(tcg.Sick_Time_Hours, 0)) AS pension_hours,
               SUM(tcg.G_Gross) AS pay_amounts,
               inv.Invoice_Num,
               pb.Batch_Id
        FROM CapsPay.vw_Tc_Timecard_Gross tcg
            INNER JOIN CapsPay.Tc_Timecard_Header tch
                ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tch.Is_Deleted = 0
            LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
                ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcha.Is_Deleted = 0
            INNER JOIN CapsPay.Ps_Pay_Sheet ps
                ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                   AND ps.Is_Deleted = 0
            INNER JOIN CapsPay.Pr_Pay_Type pay_type
                ON tcg.Pay_Type_Id = pay_type.Pay_Type_Id
            INNER JOIN CapsPay.Hg_Schedule_Occupation sch_occ
                ON tcg.Schedule_Occupation_Id = sch_occ.Schedule_Occupation_Id
            INNER JOIN CapsPay.Hg_Schedule sch
                ON sch_occ.Schedule_Id = sch.Schedule_Id
            INNER JOIN CapsPay.Hg_Union_Contract un_con
                ON sch.Union_Contract_Id = un_con.Union_Contract_Id
            INNER JOIN CapsPay.Ax_Union_Local unLocal
                ON un_con.Union_Local_Id = unLocal.Union_Local_Id
            INNER JOIN CapsPay.Hg_Contract cont
                ON un_con.Contract_Id = cont.Contract_Id
            INNER JOIN CapsPay.Pa_Batch pb
                ON tch.Batch_Id = pb.Batch_Id
                   AND pb.Is_Deleted = 0
            INNER JOIN CapsPay.Pr_Invoice inv
                ON pb.Invoice_Id = inv.Invoice_Id
                   AND inv.Is_Deleted = 0
            INNER JOIN CapsPay.Pr_Invoice_Group ig
                ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                   AND ig.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Project proj
                ON pb.Project_Id = proj.Project_Id
            INNER JOIN CapsPay.Cl_Client cl
                ON proj.Client_Id = cl.Client_Id
            INNER JOIN CapsPay.Ax_Office ofc
                ON pb.Office_Id = ofc.Office_Id
        WHERE ig.Eor_Id = @P_Eor_Id
              AND ig.Is_Sent_To_Accounting = 1
              AND ofc.Process_Center_Name = ISNULL(
                                            (
                                                SELECT Process_Center_Name
                                                FROM CapsPay.Ax_Office
                                                WHERE Office_Id = @P_Office_Id
                                            ),
                                            ofc.Process_Center_Name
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
                  @P_Invoice_Num_From IS NULL
                  OR inv.Invoice_Num
              BETWEEN @P_Invoice_Num_From AND @P_Invoice_Num_From
              )
              AND
              (
                  @P_Job_Num IS NULL
                  OR (proj.Job_Number IN
                      (
                          SELECT * FROM #tmp_job_num
                      )
                     )
              )
              AND
              (
                  @P_Batch_Id_From IS NULL
                  OR pb.Batch_Id
              BETWEEN @P_Batch_Id_From AND @P_Batch_Id_To
              )
              AND
              (
                  @P_Invoice_Date_From IS NULL
                  OR ig.Pay_Date
              BETWEEN @P_Invoice_Date_From AND @P_Check_Date_To
              )
              AND
              (
                  @P_Check_Date_From IS NULL
                  OR ps.Pay_Date
              BETWEEN @P_Check_Date_From AND @P_Check_Date_To
              )
              AND
              (
                  @P_Work_Date_From IS NULL
                  OR tcg.Work_Start_Date
              BETWEEN @P_Work_Date_From AND @P_Work_Date_To
              )
              AND
              (
                  @P_Union_Local_Id IS NULL
                  OR (unLocal.Union_Local_Id IN
                      (
                          SELECT * FROM #tmp_union_id
                      )
                     )
              )
              AND
              (
                  @P_Contract_Id IS NULL
                  OR (cont.Contract_Id IN
                      (
                          SELECT * FROM #tmp_contract_id
                      )
                     )
              )
              AND tcg.Is_Pensionable = 1
              AND tcg.Is_Deleted = 0
        GROUP BY ps.Pay_Sheet_Id,
                 ISNULL(   (CASE
                                WHEN tcha.Is_Void_Check > tcha.Is_Negative_Adjustment THEN
                                    tcha.Is_Void_Check
                                ELSE
                                    tcha.Is_Negative_Adjustment
                            END
                           ),
                           0
                       ),
                 tcg.Schedule_Occupation_Id,
                 inv.Invoice_Num,
                 pb.Batch_Id
        -- Expenses
        UNION ALL
        SELECT ps.Pay_Sheet_Id,
               ISNULL(   (CASE
                              WHEN tcha.Is_Void_Check > tcha.Is_Negative_Adjustment THEN
                                  tcha.Is_Void_Check
                              ELSE
                                  tcha.Is_Negative_Adjustment
                          END
                         ),
                         0
                     ) AS is_negative,
               tce.Schedule_Occupation_Id,
               MAX(tch.Eor_Employee_Id) AS idEor_employee,
               MAX(proj.Client_Id) AS idClient,
               MAX(pb.Project_Id) AS idProject,
               MAX(cont.Contract_Id) AS idContract,
               MAX(unLocal.Union_Local_Id) AS idUnionLocal,
               STUFF(
                        (
                            SELECT DISTINCT
                                   CONCAT(',', tgross.Work_State)
                            FROM CapsPay.Tc_Timecard_Gross tgross
                                INNER JOIN CapsPay.Tc_Timecard_Header tcHeader
                                    ON tgross.Timecard_Header_Id = tcHeader.Timecard_Header_Id
                                       AND tcHeader.Is_Deleted = 0
                            WHERE tcHeader.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                  AND tgross.Is_Deleted = 0
                            ORDER BY CONCAT(',', tgross.Work_State)
                            FOR XML PATH(''), TYPE
                        ).value('.', 'NVARCHAR(MAX)'),
                        1,
                        1,
                        ''
                    ) AS cworkstate,
               MAX(sch_occ.Occ_Code) AS cperftype,
               MAX(sch_occ.[Description]) AS cperfdesc,
               MIN(tce.Expense_Date) AS work_start_date,
               MAX(tce.Expense_Date) AS work_end_date,
               CASE
                   WHEN MIN(tch.Timecard_Type_Id) = 5 THEN
                       DATEDIFF(Dd, MAX(tce.Expense_Date), MAX(tce.Expense_Date)) + 1
                   ELSE
                       NULL
               END AS work_days,
               SUM(IIF(tce.Is_Fringeable = 1, IIF(tce.Expense_Quantity = 0, 1.0, tce.Expense_Quantity), 0)) AS pension_hours,
               SUM(tce.Expense_Amount) AS pay_amounts,
               inv.Invoice_Num,
               pb.Batch_Id
        FROM CapsPay.vw_Tc_Expense tce
            INNER JOIN CapsPay.Tc_Timecard_Header tch
                ON tce.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tch.Is_Deleted = 0
            LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
                ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcha.Is_Deleted = 0
            INNER JOIN CapsPay.Ps_Pay_Sheet ps
                ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                   AND ps.Is_Deleted = 0
            INNER JOIN CapsPay.Pr_Pay_Type pay_type
                ON tce.Pay_Type_Id = pay_type.Pay_Type_Id
            INNER JOIN CapsPay.Hg_Schedule_Occupation sch_occ
                ON tce.Schedule_Occupation_Id = sch_occ.Schedule_Occupation_Id
            INNER JOIN CapsPay.Hg_Schedule sch
                ON sch_occ.Schedule_Id = sch.Schedule_Id
            INNER JOIN CapsPay.Hg_Union_Contract un_con
                ON sch.Union_Contract_Id = un_con.Union_Contract_Id
            INNER JOIN CapsPay.Ax_Union_Local unLocal
                ON un_con.Union_Local_Id = unLocal.Union_Local_Id
            INNER JOIN CapsPay.Hg_Contract cont
                ON un_con.Contract_Id = cont.Contract_Id
            INNER JOIN CapsPay.Pa_Batch pb
                ON tch.Batch_Id = pb.Batch_Id
                   AND pb.Is_Deleted = 0
            INNER JOIN CapsPay.Pr_Invoice inv
                ON pb.Invoice_Id = inv.Invoice_Id
                   AND inv.Is_Deleted = 0
            INNER JOIN CapsPay.Pr_Invoice_Group ig
                ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                   AND ig.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Project proj
                ON pb.Project_Id = proj.Project_Id
            INNER JOIN CapsPay.Cl_Client cl
                ON proj.Client_Id = cl.Client_Id
            INNER JOIN CapsPay.Ax_Office ofc
                ON pb.Office_Id = ofc.Office_Id
        WHERE ig.Eor_Id = @P_Eor_Id
              AND ig.Is_Sent_To_Accounting = 1
              AND ofc.Process_Center_Name = ISNULL(
                                            (
                                                SELECT Process_Center_Name
                                                FROM CapsPay.Ax_Office
                                                WHERE Office_Id = @P_Office_Id
                                            ),
                                            ofc.Process_Center_Name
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
                  @P_Invoice_Num_From IS NULL
                  OR inv.Invoice_Num
              BETWEEN @P_Invoice_Num_From AND @P_Invoice_Num_From
              )
              AND
              (
                  @P_Job_Num IS NULL
                  OR (proj.Job_Number IN
                      (
                          SELECT * FROM #tmp_job_num
                      )
                     )
              )
              AND
              (
                  @P_Batch_Id_From IS NULL
                  OR pb.Batch_Id
              BETWEEN @P_Batch_Id_From AND @P_Batch_Id_To
              )
              AND
              (
                  @P_Invoice_Date_From IS NULL
                  OR ig.Pay_Date
              BETWEEN @P_Invoice_Date_From AND @P_Check_Date_To
              )
              AND
              (
                  @P_Check_Date_From IS NULL
                  OR ps.Pay_Date
              BETWEEN @P_Check_Date_From AND @P_Check_Date_To
              )
              AND
              (
                  @P_Work_Date_From IS NULL
                  OR tce.Expense_Date
              BETWEEN @P_Work_Date_From AND @P_Work_Date_To
              )
              AND
              (
                  @P_Union_Local_Id IS NULL
                  OR (unLocal.Union_Local_Id IN
                      (
                          SELECT * FROM #tmp_union_id
                      )
                     )
              )
              AND
              (
                  @P_Contract_Id IS NULL
                  OR (cont.Contract_Id IN
                      (
                          SELECT * FROM #tmp_contract_id
                      )
                     )
              )
              AND tce.Is_Fringeable = 1
              AND tce.Is_Deleted = 0
        GROUP BY ps.Pay_Sheet_Id,
                 ISNULL(   (CASE
                                WHEN tcha.Is_Void_Check > tcha.Is_Negative_Adjustment THEN
                                    tcha.Is_Void_Check
                                ELSE
                                    tcha.Is_Negative_Adjustment
                            END
                           ),
                           0
                       ),
                 tce.Schedule_Occupation_Id,
                 inv.Invoice_Num,
                 pb.Batch_Id
        UNION ALL
        /*OtherPay*/
        SELECT ps.Pay_Sheet_Id,
               ISNULL(   (CASE
                              WHEN tcha.Is_Void_Check > tcha.Is_Negative_Adjustment THEN
                                  tcha.Is_Void_Check
                              ELSE
                                  tcha.Is_Negative_Adjustment
                          END
                         ),
                         0
                     ) AS is_negative,
               tco.Schedule_Occupation_Id,
               MAX(tch.Eor_Employee_Id) AS idEor_employee,
               MAX(proj.Client_Id) AS idClient,
               MAX(pb.Project_Id) AS idProject,
               MAX(cont.Contract_Id) AS idContract,
               MAX(unLocal.Union_Local_Id) AS idUnionLocal,
               STUFF(
                        (
                            SELECT DISTINCT
                                   CONCAT(',', tgross.Work_State)
                            FROM CapsPay.Tc_Timecard_Gross tgross
                                INNER JOIN CapsPay.Tc_Timecard_Header tcHeader
                                    ON tgross.Timecard_Header_Id = tcHeader.Timecard_Header_Id
                                       AND tcHeader.Is_Deleted = 0
                            WHERE tcHeader.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                  AND tgross.Is_Deleted = 0
                            ORDER BY CONCAT(',', tgross.Work_State)
                            FOR XML PATH(''), TYPE
                        ).value('.', 'NVARCHAR(MAX)'),
                        1,
                        1,
                        ''
                    ) AS cworkstate,
               MAX(sch_occ.Occ_Code) AS cperftype,
               MAX(sch_occ.[Description]) AS cperfdesc,
               MIN(tco.Other_Pay_Date) AS work_start_date,
               MAX(tco.Other_Pay_Date) AS work_end_date,
               CASE
                   WHEN MIN(tch.Timecard_Type_Id) = 5 THEN
                       DATEDIFF(Dd, MAX(tco.Other_Pay_Date), MAX(tco.Other_Pay_Date)) + 1
                   ELSE
                       NULL
               END AS work_days,
               SUM(IIF(tco.Is_Fringeable = 1, IIF(tco.Other_Pay_Quantity = 0, 1.0, tco.Other_Pay_Quantity), 0)) AS pension_hours,
               SUM(tco.Other_Pay_Total_Gross) AS pay_amounts,
               inv.Invoice_Num,
               pb.Batch_Id
        FROM CapsPay.vw_Tc_Other_Pay tco
            INNER JOIN CapsPay.Tc_Timecard_Header tch
                ON tco.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tch.Is_Deleted = 0
            LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
                ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcha.Is_Deleted = 0
            INNER JOIN CapsPay.Ps_Pay_Sheet ps
                ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                   AND ps.Is_Deleted = 0
            INNER JOIN CapsPay.Pr_Pay_Type pay_type
                ON tco.Pay_Type_Id = pay_type.Pay_Type_Id
            INNER JOIN CapsPay.Hg_Schedule_Occupation sch_occ
                ON tco.Schedule_Occupation_Id = sch_occ.Schedule_Occupation_Id
            INNER JOIN CapsPay.Hg_Schedule sch
                ON sch_occ.Schedule_Id = sch.Schedule_Id
            INNER JOIN CapsPay.Hg_Union_Contract un_con
                ON sch.Union_Contract_Id = un_con.Union_Contract_Id
            INNER JOIN CapsPay.Ax_Union_Local unLocal
                ON un_con.Union_Local_Id = unLocal.Union_Local_Id
            INNER JOIN CapsPay.Hg_Contract cont
                ON un_con.Contract_Id = cont.Contract_Id
            INNER JOIN CapsPay.Pa_Batch pb
                ON tch.Batch_Id = pb.Batch_Id
                   AND pb.Is_Deleted = 0
            INNER JOIN CapsPay.Pr_Invoice inv
                ON pb.Invoice_Id = inv.Invoice_Id
                   AND inv.Is_Deleted = 0
            INNER JOIN CapsPay.Pr_Invoice_Group ig
                ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                   AND ig.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Project proj
                ON pb.Project_Id = proj.Project_Id
            INNER JOIN CapsPay.Cl_Client cl
                ON proj.Client_Id = cl.Client_Id
            INNER JOIN CapsPay.Ax_Office ofc
                ON pb.Office_Id = ofc.Office_Id
        WHERE ig.Eor_Id = @P_Eor_Id
              AND ig.Is_Sent_To_Accounting = 1
              AND ofc.Process_Center_Name = ISNULL(
                                            (
                                                SELECT Process_Center_Name
                                                FROM CapsPay.Ax_Office
                                                WHERE Office_Id = @P_Office_Id
                                            ),
                                            ofc.Process_Center_Name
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
                  @P_Invoice_Num_From IS NULL
                  OR inv.Invoice_Num
              BETWEEN @P_Invoice_Num_From AND @P_Invoice_Num_From
              )
              AND
              (
                  @P_Job_Num IS NULL
                  OR (proj.Job_Number IN
                      (
                          SELECT * FROM #tmp_job_num
                      )
                     )
              )
              AND
              (
                  @P_Batch_Id_From IS NULL
                  OR pb.Batch_Id
              BETWEEN @P_Batch_Id_From AND @P_Batch_Id_To
              )
              AND
              (
                  @P_Invoice_Date_From IS NULL
                  OR ig.Pay_Date
              BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To
              )
              AND
              (
                  @P_Check_Date_From IS NULL
                  OR ps.Pay_Date
              BETWEEN @P_Check_Date_From AND @P_Check_Date_To
              )
              AND
              (
                  @P_Work_Date_From IS NULL
                  OR tco.Other_Pay_Date
              BETWEEN @P_Work_Date_From AND @P_Work_Date_To
              )
              AND
              (
                  @P_Union_Local_Id IS NULL
                  OR (unLocal.Union_Local_Id IN
                      (
                          SELECT * FROM #tmp_union_id
                      )
                     )
              )
              AND
              (
                  @P_Contract_Id IS NULL
                  OR (cont.Contract_Id IN
                      (
                          SELECT * FROM #tmp_contract_id
                      )
                     )
              )
              AND tco.Is_Fringeable = 1
              AND tco.Is_Deleted = 0
        GROUP BY ps.Pay_Sheet_Id,
                 inv.Invoice_Num,
                 pb.Batch_Id,
                 ISNULL(   (CASE
                                WHEN tcha.Is_Void_Check > tcha.Is_Negative_Adjustment THEN
                                    tcha.Is_Void_Check
                                ELSE
                                    tcha.Is_Negative_Adjustment
                            END
                           ),
                           0
                       ),
                 tco.Schedule_Occupation_Id
    ) AS tx;

    --	pay_sheet keys
    --
    SELECT idpay_sheet,
           idscheduleoccupation
    INTO #tmpkeys
    FROM #tmpgross
    GROUP BY idpay_sheet,
             idscheduleoccupation;
    -- fringes
    --
    CREATE TABLE #tmpfringe
    (
        idpay_sheet BIGINT,
        is_negative SMALLINT,
        idunionlocal BIGINT,
        idscheduleoccupation BIGINT,
        idinvoice_group BIGINT,
        ideor_employee BIGINT,
        union_code VARCHAR(50),
        rate_group VARCHAR(50),
        production_code VARCHAR(50),
        occ_code VARCHAR(50),
        startofweek DATE,
        work_date DATE,
        hourly_pay_rate DECIMAL(16, 4),
        fringe_hours DECIMAL(16, 2),
        fringe_amount DECIMAL(16, 2),
        fring_sub_type VARCHAR(50)
    );

    INSERT INTO #tmpfringe
    (
        idpay_sheet,
        is_negative,
        idunionlocal,
        idscheduleoccupation,
        idinvoice_group,
        ideor_employee,
        union_code,
        rate_group,
        production_code,
        occ_code,
        startofweek,
        work_date,
        hourly_pay_rate,
        fringe_hours,
        fringe_amount,
        fring_sub_type
    )
    SELECT #tmpkeys.idpay_sheet,
           CASE
               WHEN @P_Is_Show_Adjustment >= 1 THEN
                   ISNULL(tcha.Is_Negative_Adjustment, 0)
               ELSE
                   0
           END AS is_negative,
           MAX(unLocal.Union_Local_Id),
           #tmpkeys.idscheduleoccupation,
           MAX(ps.Invoice_Group_Id),
           MAX(ps.Eor_Employee_Id),
           MAX(unContBenefit.Union_Code),
           MAX(unContBenefit.Rate_Group),
           MAX(unContBenefit.Production_Code),
           ISNULL(MAX(hgScheduleOcc.Occ_Code), '') AS occ_code,
           MAX(tch.Start_Of_Week),
           MAX(tcDay.G_Date) AS work_date,
           SUM(tcDay.Hourly_Pay_Rate),
           SUM(ISNULL(tcDay.G_Pension_Hours, 0)) AS fringe_hours,
           SUM(ISNULL(tcf.Fringe_Amount, 0)) AS fringe_amount,
           MAX(frType.Fringe_Sub_Type)
    FROM #tmpkeys
        INNER JOIN CapsPay.Ps_Pay_Sheet ps
            ON #tmpkeys.idpay_sheet = ps.Pay_Sheet_Id
               AND ps.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
            ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcha.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Fringe tcf
            ON tch.Timecard_Header_Id = tcf.Timecard_Header_Id
               AND #tmpkeys.idscheduleoccupation = tcf.Schedule_Occupation_Id
               AND tcf.Is_Deleted = 0
        INNER JOIN CapsPay.Fr_Fringe_Line frLine
            ON tcf.Fr_Fringe_Line_Id = frLine.Fr_Fringe_Line_Id
               AND frLine.Is_Info_Only = 0
        INNER JOIN CapsPay.Fr_Fringe_Type frType
            ON frLine.Fr_Fringe_Type_Id = frType.Fr_Fringe_Type_Id
        INNER JOIN CapsPay.Tc_Timecard_Day tcDay
            ON tcf.Timecard_Day_Id = tcDay.Timecard_Day_Id
               AND tcDay.Is_Deleted = 0
        INNER JOIN CapsPay.Hg_Schedule_Occupation hgScheduleOcc
            ON COALESCE(tcf.Schedule_Occupation_Id, #tmpkeys.idscheduleoccupation) = hgScheduleOcc.Schedule_Occupation_Id
        INNER JOIN CapsPay.Hg_Schedule hgSchedule
            ON hgScheduleOcc.Schedule_Id = hgSchedule.Schedule_Id
        INNER JOIN CapsPay.Hg_Union_Contract un_con
            ON hgSchedule.Union_Contract_Id = un_con.Union_Contract_Id
        INNER JOIN CapsPay.Ax_Union_Local unLocal
            ON un_con.Union_Local_Id = unLocal.Union_Local_Id
        INNER JOIN CapsPay.Hg_Contract cont
            ON un_con.Contract_Id = cont.Contract_Id
        LEFT JOIN CapsPay.Hg_Union_Contract_Benefit_Group unContBenefit
            ON un_con.Union_Contract_Id = unContBenefit.Union_Contract_Id
        LEFT JOIN CapsPay.Cc_Benefit_Group BenefitGroup
            ON unContBenefit.Benefit_Group_Id = BenefitGroup.Benefit_Group_Id
    GROUP BY #tmpkeys.idpay_sheet,
             CASE
                 WHEN @P_Is_Show_Adjustment >= 1 THEN
                     ISNULL(tcha.Is_Negative_Adjustment, 0)
                 ELSE
                     0
             END,
             #tmpkeys.idscheduleoccupation;

    CREATE TABLE #tworking
    (
        idpay_sheet BIGINT,
        is_negative SMALLINT,
        ideor_employee BIGINT,
        empemail VARCHAR(100),
        ideor BIGINT,
        idproject BIGINT,
        idclient BIGINT,
        idinvoice_group BIGINT,
        ccustno VARCHAR(20), -- Unused in Crystal report
        cempno VARCHAR(20),  -- unused in Crystal report
        cfname VARCHAR(50),
        clname VARCHAR(50),
        cminitial VARCHAR(50),
        cssn VARCHAR(15),
        cbirthdate DATE,
        caddr VARCHAR(100),
        ccity VARCHAR(40),
        cstate VARCHAR(40),
        czip VARCHAR(15),
        ccompany VARCHAR(100),
        cjobname VARCHAR(100),
        dcheck VARCHAR(50),
        union_dues DECIMAL(16, 2),
                             -- additional columns for AM variables    
        am_creportuser VARCHAR(50),
        am_ccompany VARCHAR(50),
        am_ctitle VARCHAR(50),
        paramstr VARCHAR(MAX),
    -- INDEX (idPay_sheet, is_negative)
    );

    CREATE INDEX Pindex ON #tworking (idpay_sheet, is_negative);

    INSERT INTO #tworking
    (
        idpay_sheet,
        is_negative,
        ideor_employee,
        empemail,
        ideor,
        idproject,
        idclient,
        idinvoice_group,
        ccustno,
        cempno,
        cfname,
        clname,
        cminitial,
        cssn,
        cbirthdate,
        caddr,
        ccity,
        cstate,
        czip,
        ccompany,
        cjobname,
        dcheck,
        union_dues,
        -- additional columns for AM variables    
        am_creportuser,
        am_ccompany,
        am_ctitle,
        paramstr
    )
    SELECT #tmpkeys.idpay_sheet,
           ISNULL(   (CASE
                          WHEN tcha.Is_Void_Check > tcha.Is_Negative_Adjustment THEN
                              tcha.Is_Void_Check
                          ELSE
                              tcha.Is_Negative_Adjustment
                      END
                     ),
                     0
                 ) AS is_negative,
           MAX(ps.Eor_Employee_Id),
           MAX(emp_m.Email) AS empemail,
           MAX(ig.Eor_Id),
           MAX(proj.Project_Id),
           MAX(cl.Client_Id),
           MAX(ig.Invoice_Group_Id),
           MAX(cl.Am_Customer_Num) AS ccustno,
           MAX(emp.Am_Employee_Num) AS cempno,
           MAX(ps.First_Name) AS cfname,
           MAX(ps.Last_Name) AS clname,
           MAX(ps.Middle_Initial) AS cminitial,
           CASE
               WHEN LEN(ISNULL(MAX(ps.Ssn), '')) > 8 THEN
                   STUFF((STUFF(MAX(ps.Ssn), 4, 0, '-')), 7, 0, '-')
               ELSE
                   MAX(ps.Ssn)
           END AS cssn,
           MAX(emp_m.Birth_Date) AS cbirthdate,
           CONCAT(RTRIM(MAX(emp_addr.Addr_Line_1)), (' ' + MAX(emp_addr.Addr_Line_2))) AS caddr,           MAX(emp_addr.City),
           MAX(emp_addr.[State]),
           MAX(emp_addr.Zip),
           MAX(cl.Client_Name) AS company,
           MAX(proj.Proj_Name) AS cjobname,
           MAX(ps.Pay_Date) AS dcheck,
           CASE
               WHEN UPPER(MIN(ded_class.Description)) = 'UNION DUES' THEN
                   ISNULL(SUM(tc_ded.Amount), 0)
               ELSE
                   0
           END union_dues,
           -- additional columns for AM variables
           CONCAT(ISNULL(MAX(ss_user.First_Name), ''), ' ', ISNULL(MAX(ss_user.Last_Name), '')) AS AM_cReportUser,
           MAX(eor.Corp_Name) AS AM_cCompany,
           'ASO Report' AS AM_cTitle,
           CASE
               WHEN @P_Is_Print_Params = 1 THEN
                   @Swgv_Paramstr
               ELSE
                   ''
           END AS paramStr
    FROM #tmpkeys
        INNER JOIN CapsPay.Ps_Pay_Sheet ps
            ON #tmpkeys.idpay_sheet = ps.Pay_Sheet_Id
               AND ps.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
            ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcha.Is_Deleted = 0
        INNER JOIN CapsPay.Pa_Batch pb
            ON tch.Batch_Id = pb.Batch_Id
               AND pb.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project proj
            ON pb.Project_Id = proj.Project_Id
        INNER JOIN CapsPay.Cl_Client cl
            ON proj.Client_Id = cl.Client_Id
        INNER JOIN CapsPay.Pr_Invoice_Group ig
            ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
               AND ig.Is_Deleted = 0
        INNER JOIN CapsPay.Eo_Eor_Employee_Address emp_addr
            ON ps.Eor_Employee_Address_Res_Id = emp_addr.Eor_Employee_Address_Id
        INNER JOIN CapsPay.Em_Project_Employee proj_emp
            ON tch.Project_Employee_Id = proj_emp.Project_Employee_Id
        INNER JOIN CapsPay.Em_Employee emp
            ON proj_emp.Employee_Id = emp.Employee_Id
               AND cl.Client_Id = emp.Client_Id
        INNER JOIN CapsPay.Aa_Eor eor
            ON ig.Eor_Id = eor.Eor_Id
        LEFT JOIN CapsPay.Sys_Security_User ss_user
            ON ss_user.Security_User_Id = @P_User_Id
        LEFT JOIN CapsPay.Tc_Timecard_Deduction tc_ded
            ON tch.Timecard_Header_Id = tc_ded.Timecard_Header_Id
               AND tc_ded.Is_Not_Taken = 0
               AND tc_ded.Is_Deleted = 0
        LEFT JOIN CapsPay.Pr_Deduction_Type ded_type
            ON tc_ded.Deduction_Type_Id = ded_type.Deduction_Type_Id
        LEFT JOIN CapsPay.Pr_Deduction_Class ded_class
            ON ded_type.Deduction_Class_Id = ded_class.Deduction_Class_Id
        LEFT JOIN CapsPay.Eo_Eor_Employee eor_emp
            ON ps.Eor_Employee_Id = eor_emp.Eor_Employee_Id -- #3784
        LEFT JOIN CapsPay.Eo_Eor_Employee_Master emp_m
            ON emp_m.Eor_Employee_Master_Id = eor_emp.Eor_Employee_Master_Id
               AND emp_m.Is_Deleted = 0
    GROUP BY #tmpkeys.idpay_sheet,
             ISNULL(   (CASE
                            WHEN tcha.Is_Void_Check > tcha.Is_Negative_Adjustment THEN
                                tcha.Is_Void_Check
                            ELSE
                                tcha.Is_Negative_Adjustment
                        END
                       ),
                       0
                   );
    -- ORDER BY NULL
    -- -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.
    INSERT INTO #tfinal
    (
        ccustno,
        cempno,
        cfname,
        clname,
        empemail,
        cminitial,
        cssn,
        cbirthdate,
        caddr,
		caddr2,
        ccity,
        cstate,
        czip,
        ccompany,
        cperftype,
        cperfdesc,
        cjobname,
        dworkstart,
        dworkend,
        nunits,
        ndays,
        npaid,
        lrelease,
        cf001col,
        nf001amt,
        cemail,
        is_negative,
        -- additional columns for AM variables    
        am_creportuser,
        am_ccompany,
        am_ctitle,
        paramstr,
        invoicenum,
        batchid
    )
    SELECT tw.ccustno,
           tw.cempno,
           tw.cfname,
           tw.clname,
           tw.empemail,
           tw.cminitial,
           tw.cssn,
           tw.cbirthdate,
           tw.caddr,
		   '' AS caddr2,
           tw.ccity,
           tw.cstate,
           tw.czip,
           tw.ccompany,
           td.cperftype,
           td.cperfdesc,
           tw.cjobname,
           td.dworkstart,
           td.dworkend,
           td.nunits,
           td.ndays,
           td.npaid,
           NULL AS lrelease,
           tf.fring_sub_type AS cF001col,
           tf.fringe_amount AS nF001amt,
           NULL AS cemail,
           tw.is_negative,
           -- additional columns for AM variables    
           am_creportuser,
           am_ccompany,
           am_ctitle,
           paramstr,
           td.Invoice_Num,
           td.Batch_Id
    FROM #tworking tw
        INNER JOIN #tmpgross td
            ON tw.idpay_sheet = td.idpay_sheet
               AND tw.is_negative = td.is_negative
        LEFT JOIN #tmpfringe tf
            ON td.idpay_sheet = tf.idpay_sheet
               AND td.idscheduleoccupation = tf.idscheduleoccupation
               AND td.is_negative = tf.is_negative;

    --	final, sorted resultset	
    --
    SELECT ccustno,
           cempno,
           cfname,
           clname,
           ISNULL(empemail, '') AS empemail,
           ISNULL(cminitial,'') AS cminitial,
           cssn,
           cbirthdate,
           caddr,
		   caddr2,
           ccity,
           cstate,
           czip,
           ccompany,
           cperftype,
           cperfdesc,
           cjobname,
           dworkstart,
           dworkend,
           nunits,
           ndays,
           npaid,
           ISNULL(lrelease,'') AS lrelease,
           ISNULL(cf001col,'')AS cf001col,
           ISNULL(nf001amt,0) AS nf001amt,
           ISNULL(cemail,'')AS cemail,
           am_creportuser,
           am_ccompany,
           am_ctitle,
           paramstr,
           invoicenum,
           batchid
    FROM #tfinal
    ORDER BY CASE
                 WHEN @P_Sort_By = 'Client' THEN
                     ccompany
                 WHEN @P_Sort_By = 'Employee Name' THEN
                     CONCAT(cfname, clname)
                 WHEN @P_Sort_By = 'SSN' THEN
                     cssn
             END,
             cjobname,
             cssn,
             cstate,
             cperfdesc,
             dworkstart,
             dworkend,
             is_negative DESC;

			  -- Drop Temp tables
      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id;

      IF OBJECT_ID('tempdb..#tmp_union_id') IS NOT NULL
        DROP TABLE #tmp_union_id;

      IF OBJECT_ID('tempdb..#tmp_contract_id') IS NOT NULL
        DROP TABLE #tmp_contract_id;

      IF OBJECT_ID('tempdb..#tmp_job_num') IS NOT NULL
        DROP TABLE #tmp_job_num;

      IF OBJECT_ID('tempdb..#tmpGross') IS NOT NULL
        DROP TABLE #tmpgross;

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys;

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking;

      IF OBJECT_ID('tempdb..#tmpFringe') IS NOT NULL
        DROP TABLE #tmpfringe;

      IF OBJECT_ID('tempdb..#tFinal') IS NOT NULL
        DROP TABLE #tfinal;
----------------------------------------------------------------------------------------------------

----------------------------------------------------------------------------------------------------
END;
