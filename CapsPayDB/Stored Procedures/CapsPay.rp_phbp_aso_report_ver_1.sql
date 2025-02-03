SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE [CapsPay].[rp_phbp_aso_report_ver_1]
    @P_Office_Id          INT,
    @P_Client_Id          VARCHAR(MAX),
    @P_Union_Local_Id     VARCHAR(MAX),
    @P_Contract_Id        VARCHAR(MAX),
    @P_Invoice_Num_From   BIGINT,
    @P_Invoice_Num_To     BIGINT,
    @P_Job_Num            VARCHAR(MAX),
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
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

        IF (
               ISNULL(@P_Invoice_Num_From, '') = ''
               AND ISNULL(@P_Client_Id, '') = ''
               AND ISNULL(@P_Batch_Id_From, '') = ''
               AND ISNULL(@P_Invoice_Date_From, '') = ''
               AND ISNULL(@P_Check_Date_From, '') = ''
           )
            BEGIN

                THROW 50000, 'Atleast one parameter should mandatory', 1;

            END;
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
                SET @P_Invoice_Date_From = '2025-01-01';
                SET @P_Invoice_Date_To = '2025-02-21';
                SET @P_Check_Date_From = NULL;
                SET @P_Check_Date_To = NULL;
                SET @P_Work_Date_From = NULL;
                SET @P_Work_Date_To = NULL;
                SET @P_Sort_By = 'Client';
                SET @P_Eor_Id = '1';
                SET @P_User_Id =
                    (
                        SELECT
                            Security_User_Id
                        FROM
                            CapsPay.Sys_Security_User
                        WHERE
                            User_Id = 'manusd'
                            AND Is_Deleted = 0
                    );
            END;
        CREATE TABLE #tmp_client_id
            (
                client_id INT
            );

        SET @Sql = N'INSERT INTO #tmp_client_id Select ' + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ');

        EXEC sp_executesql
            @Sql;

        CREATE TABLE #tmp_union_id
            (
                union_local_id INT
            );

        SET @Sql = N'INSERT INTO #tmp_union_id Select ' + REPLACE(@P_Union_Local_Id, ',', ' UNION ALL Select ');

        EXEC sp_executesql
            @Sql;

        /*Read Contract*/
        CREATE TABLE #tmp_contract_id
            (
                contract_id INT
            );

        SET @Sql = N'INSERT INTO #tmp_contract_id Select ' + REPLACE(@P_Contract_Id, ',', ' UNION ALL Select ');

        EXEC sp_executesql
            @Sql;

        /*Read Contract*/
        CREATE TABLE #tmp_job_num
            (
                job_num VARCHAR(50)
            );

        SET @Sql = N'INSERT INTO #tmp_job_Num Select ' + REPLACE(@P_Job_Num, ',', ' UNION ALL Select ');

        EXEC sp_executesql
            @Sql;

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
                                         SELECT
                                             Corp_Name
                                         FROM
                                             CapsPay.Aa_Eor
                                         WHERE
                                             Eor_Id = @P_Eor_Id
                                     ) + ';    ';

        IF @P_Office_Id IS NOT NULL
            SET @Swgv_Paramstr = @Swgv_Paramstr + 'Office: ' +
                                     (
                                         SELECT
                                             Process_Center_Name
                                         FROM
                                             CapsPay.Ax_Office
                                         WHERE
                                             Office_Id = @P_Office_Id
                                     ) + ';    ';

        IF @P_Client_Id IS NOT NULL
            BEGIN
                SET @Swgv_Paramstr = CONCAT(   @Swgv_Paramstr, 'Client: ',
                                         (
                                             SELECT
                                                 STUFF(
                                                     (
                                                         SELECT  DISTINCT
                                                                 CONCAT(';', icl.Am_Customer_Num)
                                                         FROM
                                                                 CapsPay.Cl_Client icl
                                                             JOIN
                                                                 #tmp_client_id    tc
                                                                     ON tc.client_id = icl.Client_Id
                                                         ORDER BY
                                                                 CONCAT(';', icl.Am_Customer_Num)
                                                         FOR XML PATH('')
                                                     ), 1, 1, ''
                                                      ) AS Client_name
                                         ),    ';    '
                                           );
            END;

        IF @P_Union_Local_Id IS NOT NULL
            BEGIN
                SET @Swgv_Paramstr = CONCAT(   @Swgv_Paramstr, 'Union: ',
                                         (
                                             SELECT
                                                 STUFF(
                                                     (
                                                         SELECT  DISTINCT
                                                                 CONCAT(';', ulc.Union_Id)
                                                         FROM
                                                                 CapsPay.Ax_Union_Local ulc
                                                             JOIN
                                                                 #tmp_union_id          tu
                                                                     ON tu.union_local_id = ulc.Union_Local_Id
                                                         ORDER BY
                                                                 CONCAT(';', ulc.Union_Id)
                                                         FOR XML PATH('')
                                                     ), 1, 1, ''
                                                      ) AS union_id
                                         ),    ';    '
                                           );
            END;

        IF @P_Contract_Id IS NOT NULL
            BEGIN
                SET @Swgv_Paramstr = CONCAT(   @Swgv_Paramstr, 'Contract: ',
                                         (
                                             SELECT
                                                 STUFF(
                                                     (
                                                         SELECT  DISTINCT
                                                                 CONCAT(';', hcont.Contract_Name)
                                                         FROM
                                                                 CapsPay.Hg_Contract hcont
                                                             JOIN
                                                                 #tmp_contract_id    tc
                                                                     ON tc.contract_id = hcont.Contract_Id
                                                         ORDER BY
                                                                 CONCAT(';', hcont.Contract_Name)
                                                         FOR XML PATH('')
                                                     ), 1, 1, ''
                                                      ) AS union_id
                                         ),    ';    '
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
                SET @Swgv_Paramstr
                    = CONCAT(@Swgv_Paramstr, 'Invoice Date: ', FORMAT(@P_Invoice_Date_From, 'MM/dd/yyyy'));

                IF @P_Invoice_Date_To IS NOT NULL
                   AND @P_Invoice_Date_To != @P_Invoice_Date_From
                    SET @Swgv_Paramstr
                        = CONCAT(@Swgv_Paramstr, ' to ', FORMAT(@P_Invoice_Date_To, 'MM/dd/yyyy'), ';    ');
                ELSE
                    SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ';    ');
            END;

        IF @P_Check_Date_From IS NOT NULL
            BEGIN
                SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Check Date: ', FORMAT(@P_Check_Date_From, 'MM/dd/yyyy'));

                IF @P_Check_Date_To IS NOT NULL
                   AND @P_Check_Date_To != @P_Check_Date_From
                    SET @Swgv_Paramstr
                        = CONCAT(@Swgv_Paramstr, ' to ', FORMAT(@P_Check_Date_To, 'MM/dd/yyyy'), ';    ');
                ELSE
                    SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ';    ');
            END;

        IF @P_Work_Date_From IS NOT NULL
            BEGIN
                SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Work Date: ', FORMAT(@P_Work_Date_From, 'MM/dd/yyyy'));

                IF @P_Work_Date_To IS NOT NULL
                   AND @P_Work_Date_To != @P_Work_Date_From
                    SET @Swgv_Paramstr
                        = CONCAT(@Swgv_Paramstr, ' to ', FORMAT(@P_Work_Date_To, 'MM/dd/yyyy'), ';    ');
                ELSE
                    SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ';    ');
            END;

        IF @P_Sort_By IS NOT NULL
            SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Sort By: ', @P_Sort_By, ';    ');
        ELSE
            SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ';    ');

        IF @P_Is_Show_Adjustment IS NOT NULL
            SET @Swgv_Paramstr = CONCAT(   @Swgv_Paramstr, 'Adjustments: ', (CASE @P_Is_Show_Adjustment
                                                                                 WHEN 0
                                                                                     THEN
                                                                                     'Exclude'
                                                                                 WHEN 1
                                                                                     THEN
                                                                                     'Include'
                                                                                 WHEN 2
                                                                                     THEN
                                                                                     'Adjustments only'
                                                                             END
                                                                            ), ';    '
                                       );



        CREATE TABLE #tfinal
            (
                ccustno        VARCHAR(20),
                cempno         VARCHAR(20),
                cfname         VARCHAR(50),
                clname         VARCHAR(50),
                empemail       VARCHAR(100),
                cminitial      VARCHAR(50),
                cssn           VARCHAR(15),
                cbirthdate     DATE,
                caddr          VARCHAR(100),
                ccity          VARCHAR(40),
                cstate         VARCHAR(10),
                czip           VARCHAR(15),
                ccompany       VARCHAR(100),
                cworkstate     VARCHAR(40),
                cperftype      VARCHAR(40),
                cperfdesc      VARCHAR(80),
                cjobname       VARCHAR(100),
                workstartdate  DATE,
                workenddate    DATE,
                nunits         DECIMAL(20, 2),
                ndays          INT,
                npaid          DECIMAL(20, 2),
                lrelease       SMALLINT,
                cf001col       VARCHAR(40),
                nf001amt       DECIMAL(20, 2),
                cemail         VARCHAR(50),
                checkdate      VARCHAR(50),
                is_negative    SMALLINT,
                union_dues     DECIMAL(16, 2),
                -- additional columns for AM variables    
                am_creportuser VARCHAR(50),
                am_ccompany    VARCHAR(50),
                am_ctitle      VARCHAR(50),
                paramstr       VARCHAR(MAX),
                fringe_rate    DECIMAL(20, 2)
            );

        SELECT  DISTINCT
                ps.Pay_Sheet_Id,
                tch.Timecard_Header_Id,
                cl.Client_Id,
                cl.Client_Name,
                proj.Project_Id,
                proj.Proj_Name,
                ps.Ssn,
                ps.Last_Name,
                ps.First_Name,
                ps.Middle_Initial,
                ps.Pay_Date,
                ps.Eor_Employee_Address_Res_Id,
                ps.Eor_Employee_Id,
                ISNULL(   (CASE
                               WHEN tcha.Is_Void_Check > tcha.Is_Negative_Adjustment
                                   THEN
                                   tcha.Is_Void_Check
                               ELSE
                                   tcha.Is_Negative_Adjustment
                           END
                          ), 0
                      ) AS is_negative
        INTO
                #data_headers
        FROM
                CapsPay.Ps_Pay_Sheet                  ps
            INNER JOIN
                CapsPay.Tc_Timecard_Header            tch
                    ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                       AND tch.Is_Deleted = 0
            LEFT JOIN
                CapsPay.Tc_Timecard_Header_Adjustment tcha
                    ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND tcha.Is_Deleted = 0
            INNER JOIN
                CapsPay.Pa_Batch                      pb
                    ON tch.Batch_Id = pb.Batch_Id
                       AND pb.Is_Deleted = 0
            INNER JOIN
                CapsPay.Pr_Invoice                    inv
                    ON pb.Invoice_Id = inv.Invoice_Id
                       AND inv.Is_Deleted = 0
            INNER JOIN
                CapsPay.Pr_Invoice_Group              ig
                    ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                       AND ig.Is_Deleted = 0
            INNER JOIN
                CapsPay.Cl_Project                    proj
                    ON pb.Project_Id = proj.Project_Id
            INNER JOIN
                CapsPay.Cl_Client                     cl
                    ON proj.Client_Id = cl.Client_Id
            INNER JOIN
                CapsPay.Ax_Office                     ofc
                    ON pb.Office_Id = ofc.Office_Id
        WHERE
                ig.Eor_Id = @P_Eor_Id
                AND ig.Is_Sent_To_Accounting = 1
                AND ofc.Process_Center_Name = ISNULL(
                                                  (
                                                      SELECT
                                                          Process_Center_Name
                                                      FROM
                                                          CapsPay.Ax_Office
                                                      WHERE
                                                          Office_Id = @P_Office_Id
                                                  ), ofc.Process_Center_Name
                                                    )
                AND
                    (
                        @P_Client_Id IS NULL
                        OR (cl.Client_Id IN
                                (
                                    SELECT
                                        *
                                    FROM
                                        #tmp_client_id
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
                                    SELECT
                                        *
                                    FROM
                                        #tmp_job_num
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
                AND ps.Is_Deleted = 0;

        CREATE TABLE #tmpgross_final
            (
                timecard_header_id     BIGINT,
                pay_sheet_id           BIGINT,
                schedule_occupation_id INT,
                eor_employee_id        BIGINT,
                client_id              BIGINT,
                project_id             BIGINT,
                is_negative            BIT,
                work_state             VARCHAR(20),
                work_start_date        DATE,
                work_end_date          DATE,
                days                   INT,
                hours                  DECIMAL(20, 2),
                wages                  DECIMAL(20, 2)
            );

        CREATE TABLE #tmp_gross
            (
                timecard_header_id     BIGINT,
                pay_sheet_id           BIGINT,
                schedule_occupation_id INT,
                eor_employee_id        BIGINT,
                client_id              BIGINT,
                project_id             BIGINT,
                is_negative            BIT,
                work_state             VARCHAR(20),
                work_start_date        DATE,
                work_end_date          DATE,
                timecard_type_id       INT,
                actual_work_hours      DECIMAL(20, 2),
                hours                  DECIMAL(20, 2),
                wages                  DECIMAL(20, 2)
            );

        CREATE TABLE #tmp_exp
            (
                timecard_header_id     BIGINT,
                pay_sheet_id           BIGINT,
                schedule_occupation_id INT,
                eor_employee_id        BIGINT,
                client_id              BIGINT,
                project_id             BIGINT,
                is_negative            BIT,
                work_state             VARCHAR(20),
                work_start_date        DATE,
                work_end_date          DATE,
                timecard_type_id       INT,
                hours                  DECIMAL(20, 2),
                wages                  DECIMAL(20, 2)
            );

        CREATE TABLE #tmp_ot
            (
                timecard_header_id     BIGINT,
                pay_sheet_id           BIGINT,
                schedule_occupation_id INT,
                eor_employee_id        BIGINT,
                client_id              BIGINT,
                project_id             BIGINT,
                is_negative            BIT,
                work_state             VARCHAR(20),
                work_start_date        DATE,
                work_end_date          DATE,
                timecard_type_id       INT,
                hours                  DECIMAL(20, 2),
                wages                  DECIMAL(20, 2)
            );


        INSERT INTO #tmp_gross
            (
                timecard_header_id,
                pay_sheet_id,
                schedule_occupation_id,
                eor_employee_id,
                client_id,
                project_id,
                is_negative,
                work_state,
                work_start_date,
                work_end_date,
                timecard_type_id,
                actual_work_hours,
                hours,
                wages
            )
                    SELECT
                            dh.Timecard_Header_Id,
                            dh.Pay_Sheet_Id,
                            sch_occ.Schedule_Occupation_Id,
                            dh.Eor_Employee_Id,
                            dh.Client_Id,
                            dh.Project_Id,
                            ISNULL(   (CASE
                                           WHEN tcha.Is_Void_Check > tcha.Is_Negative_Adjustment
                                               THEN
                                               tcha.Is_Void_Check
                                           ELSE
                                               tcha.Is_Negative_Adjustment
                                       END
                                      ), 0
                                  ) AS is_negative,
                            STUFF(
                                     (
                                         SELECT  DISTINCT
                                                 CONCAT(',', tgross.Work_State)
                                         FROM
                                                 CapsPay.Tc_Timecard_Gross  tgross
                                             INNER JOIN
                                                 CapsPay.Tc_Timecard_Header tcHeader
                                                     ON tgross.Timecard_Header_Id = tcHeader.Timecard_Header_Id
                                                        AND tcHeader.Is_Deleted = 0
                                         WHERE
                                                 tcHeader.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                                 AND tgross.Is_Deleted = 0
                                         ORDER BY
                                                 CONCAT(',', tgross.Work_State)
                                         FOR XML PATH(''), TYPE
                                     ).value('.', 'NVARCHAR(MAX)'), 1, 1, ''
                                 ),
                            tcg.Work_Start_Date,
                            tcg.Work_End_Date,
                            tch.Timecard_Type_Id,
                            tcg.Actual_Work_Hours,
                            tcg.G_Pension_Hours,
                            tcg.G_Gross
                    FROM
                            #data_headers                         dh
                        JOIN
                            CapsPay.vw_Tc_Timecard_Gross          tcg
                                ON tcg.Timecard_Header_Id = dh.Timecard_Header_Id
                                   AND tcg.Is_Deleted = 0
                        INNER JOIN
                            CapsPay.Tc_Timecard_Header            tch
                                ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                   AND tch.Is_Deleted = 0
                        LEFT JOIN
                            CapsPay.Tc_Timecard_Header_Adjustment tcha
                                ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                                   AND tcha.Is_Deleted = 0
                        INNER JOIN
                            CapsPay.Ps_Pay_Sheet                  ps
                                ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                   AND ps.Is_Deleted = 0
                        INNER JOIN
                            CapsPay.Hg_Schedule_Occupation        sch_occ
                                ON tcg.Schedule_Occupation_Id = sch_occ.Schedule_Occupation_Id
                        INNER JOIN
                            CapsPay.Hg_Schedule                   sch
                                ON sch_occ.Schedule_Id = sch.Schedule_Id
                        INNER JOIN
                            CapsPay.Hg_Union_Contract             un_con
                                ON sch.Union_Contract_Id = un_con.Union_Contract_Id
                        INNER JOIN
                            CapsPay.Ax_Union_Local                unLocal
                                ON un_con.Union_Local_Id = unLocal.Union_Local_Id
                        INNER JOIN
                            CapsPay.Hg_Contract                   cont
                                ON un_con.Contract_Id = cont.Contract_Id
                        INNER JOIN
                            CapsPay.Pa_Batch                      pb
                                ON tch.Batch_Id = pb.Batch_Id
                                   AND pb.Is_Deleted = 0
                        INNER JOIN
                            CapsPay.Pr_Invoice                    inv
                                ON pb.Invoice_Id = inv.Invoice_Id
                                   AND inv.Is_Deleted = 0
                        INNER JOIN
                            CapsPay.Pr_Invoice_Group              ig
                                ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                                   AND ig.Is_Deleted = 0
                        INNER JOIN
                            CapsPay.Cl_Project                    proj
                                ON pb.Project_Id = proj.Project_Id
                        INNER JOIN
                            CapsPay.Cl_Client                     cl
                                ON proj.Client_Id = cl.Client_Id
                        INNER JOIN
                            CapsPay.Ax_Office                     ofc
                                ON pb.Office_Id = ofc.Office_Id
                    WHERE
                            ig.Eor_Id = @P_Eor_Id
                            AND ig.Is_Sent_To_Accounting = 1
                            AND ofc.Process_Center_Name = ISNULL(
                                                              (
                                                                  SELECT
                                                                      Process_Center_Name
                                                                  FROM
                                                                      CapsPay.Ax_Office
                                                                  WHERE
                                                                      Office_Id = @P_Office_Id
                                                              ), ofc.Process_Center_Name
                                                                )
                            AND
                                (
                                    @P_Client_Id IS NULL
                                    OR (cl.Client_Id IN
                                            (
                                                SELECT
                                                    *
                                                FROM
                                                    #tmp_client_id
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
                                                SELECT
                                                    *
                                                FROM
                                                    #tmp_job_num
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
                                                SELECT
                                                    *
                                                FROM
                                                    #tmp_union_id
                                            )
                                       )
                                )
                            AND
                                (
                                    @P_Contract_Id IS NULL
                                    OR (cont.Contract_Id IN
                                            (
                                                SELECT
                                                    *
                                                FROM
                                                    #tmp_contract_id
                                            )
                                       )
                                )
                            AND tcg.Is_Pensionable = 1;


        INSERT INTO #tmp_exp
            (
                timecard_header_id,
                pay_sheet_id,
                schedule_occupation_id,
                eor_employee_id,
                client_id,
                project_id,
                is_negative,
                work_state,
                work_start_date,
                work_end_date,
                timecard_type_id,
                hours,
                wages
            )
                    SELECT
                            dh.Timecard_Header_Id,
                            dh.Pay_Sheet_Id,
                            sch_occ.Schedule_Occupation_Id,
                            dh.Eor_Employee_Id,
                            dh.Client_Id,
                            dh.Project_Id,
                            ISNULL(   (CASE
                                           WHEN tcha.Is_Void_Check > tcha.Is_Negative_Adjustment
                                               THEN
                                               tcha.Is_Void_Check
                                           ELSE
                                               tcha.Is_Negative_Adjustment
                                       END
                                      ), 0
                                  ) AS is_negative,
                            STUFF(
                                     (
                                         SELECT  DISTINCT
                                                 CONCAT(',', tgross.Work_State)
                                         FROM
                                                 CapsPay.Tc_Timecard_Gross  tgross
                                             INNER JOIN
                                                 CapsPay.Tc_Timecard_Header tcHeader
                                                     ON tgross.Timecard_Header_Id = tcHeader.Timecard_Header_Id
                                                        AND tcHeader.Is_Deleted = 0
                                         WHERE
                                                 tcHeader.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                                 AND tgross.Is_Deleted = 0
                                         ORDER BY
                                                 CONCAT(',', tgross.Work_State)
                                         FOR XML PATH(''), TYPE
                                     ).value('.', 'NVARCHAR(MAX)'), 1, 1, ''
                                 )  AS cworkstate,
                            tce.Expense_Date,
                            tce.Expense_Date,
                            tch.Timecard_Type_Id,
                            IIF(tce.Is_Fringeable = 1, IIF(tce.Expense_Quantity = 0, 1.0, tce.Expense_Quantity), 0),
                            tce.Expense_Amount
                    FROM
                            #data_headers                         dh
                        JOIN
                            CapsPay.vw_Tc_Expense                 tce
                                ON tce.Timecard_Header_Id = dh.Timecard_Header_Id
                                   AND tce.Is_Deleted = 0
                        INNER JOIN
                            CapsPay.Tc_Timecard_Header            tch
                                ON tce.Timecard_Header_Id = tch.Timecard_Header_Id
                                   AND tch.Is_Deleted = 0
                        LEFT JOIN
                            CapsPay.Tc_Timecard_Header_Adjustment tcha
                                ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                                   AND tcha.Is_Deleted = 0
                        INNER JOIN
                            CapsPay.Ps_Pay_Sheet                  ps
                                ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                   AND ps.Is_Deleted = 0
                        INNER JOIN
                            CapsPay.Hg_Schedule_Occupation        sch_occ
                                ON tce.Schedule_Occupation_Id = sch_occ.Schedule_Occupation_Id
                        INNER JOIN
                            CapsPay.Hg_Schedule                   sch
                                ON sch_occ.Schedule_Id = sch.Schedule_Id
                        INNER JOIN
                            CapsPay.Hg_Union_Contract             un_con
                                ON sch.Union_Contract_Id = un_con.Union_Contract_Id
                        INNER JOIN
                            CapsPay.Ax_Union_Local                unLocal
                                ON un_con.Union_Local_Id = unLocal.Union_Local_Id
                        INNER JOIN
                            CapsPay.Hg_Contract                   cont
                                ON un_con.Contract_Id = cont.Contract_Id
                        INNER JOIN
                            CapsPay.Pa_Batch                      pb
                                ON tch.Batch_Id = pb.Batch_Id
                                   AND pb.Is_Deleted = 0
                        INNER JOIN
                            CapsPay.Pr_Invoice                    inv
                                ON pb.Invoice_Id = inv.Invoice_Id
                                   AND inv.Is_Deleted = 0
                        INNER JOIN
                            CapsPay.Pr_Invoice_Group              ig
                                ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                                   AND ig.Is_Deleted = 0
                        INNER JOIN
                            CapsPay.Cl_Project                    proj
                                ON pb.Project_Id = proj.Project_Id
                        INNER JOIN
                            CapsPay.Cl_Client                     cl
                                ON proj.Client_Id = cl.Client_Id
                        INNER JOIN
                            CapsPay.Ax_Office                     ofc
                                ON pb.Office_Id = ofc.Office_Id
                    WHERE
                            ig.Eor_Id = @P_Eor_Id
                            AND ig.Is_Sent_To_Accounting = 1
                            AND ofc.Process_Center_Name = ISNULL(
                                                              (
                                                                  SELECT
                                                                      Process_Center_Name
                                                                  FROM
                                                                      CapsPay.Ax_Office
                                                                  WHERE
                                                                      Office_Id = @P_Office_Id
                                                              ), ofc.Process_Center_Name
                                                                )
                            AND
                                (
                                    @P_Client_Id IS NULL
                                    OR (cl.Client_Id IN
                                            (
                                                SELECT
                                                    *
                                                FROM
                                                    #tmp_client_id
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
                                                SELECT
                                                    *
                                                FROM
                                                    #tmp_job_num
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
                                                SELECT
                                                    *
                                                FROM
                                                    #tmp_union_id
                                            )
                                       )
                                )
                            AND
                                (
                                    @P_Contract_Id IS NULL
                                    OR (cont.Contract_Id IN
                                            (
                                                SELECT
                                                    *
                                                FROM
                                                    #tmp_contract_id
                                            )
                                       )
                                )
                            AND tce.Is_Fringeable = 1;


        INSERT INTO #tmp_ot
            (
                timecard_header_id,
                pay_sheet_id,
                schedule_occupation_id,
                eor_employee_id,
                client_id,
                project_id,
                is_negative,
                work_state,
                work_start_date,
                work_end_date,
                timecard_type_id,
                hours,
                wages
            )
                    SELECT
                            dh.Timecard_Header_Id,
                            dh.Pay_Sheet_Id,
                            sch_occ.Schedule_Occupation_Id,
                            dh.Eor_Employee_Id,
                            dh.Client_Id,
                            dh.Project_Id,
                            ISNULL(   (CASE
                                           WHEN tcha.Is_Void_Check > tcha.Is_Negative_Adjustment
                                               THEN
                                               tcha.Is_Void_Check
                                           ELSE
                                               tcha.Is_Negative_Adjustment
                                       END
                                      ), 0
                                  ) AS is_negative,
                            STUFF(
                                     (
                                         SELECT  DISTINCT
                                                 CONCAT(',', tgross.Work_State)
                                         FROM
                                                 CapsPay.Tc_Timecard_Gross  tgross
                                             INNER JOIN
                                                 CapsPay.Tc_Timecard_Header tcHeader
                                                     ON tgross.Timecard_Header_Id = tcHeader.Timecard_Header_Id
                                                        AND tcHeader.Is_Deleted = 0
                                         WHERE
                                                 tcHeader.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                                 AND tgross.Is_Deleted = 0
                                         ORDER BY
                                                 CONCAT(',', tgross.Work_State)
                                         FOR XML PATH(''), TYPE
                                     ).value('.', 'NVARCHAR(MAX)'), 1, 1, ''
                                 )  AS cworkstate,
                            tco.Other_Pay_Date,
                            tco.Other_Pay_Date,
                            tch.Timecard_Type_Id,
                            IIF(tco.Is_Fringeable = 1, IIF(tco.Other_Pay_Quantity = 0, 1.0, tco.Other_Pay_Quantity), 0),
                            tco.Other_Pay_Total_Gross
                    FROM
                            #data_headers                         dh
                        JOIN
                            CapsPay.vw_Tc_Other_Pay               tco
                                ON dh.Timecard_Header_Id = tco.Timecard_Header_Id
                                   AND tco.Is_Deleted = 0
                        INNER JOIN
                            CapsPay.Tc_Timecard_Header            tch
                                ON tco.Timecard_Header_Id = tch.Timecard_Header_Id
                                   AND tch.Is_Deleted = 0
                        LEFT JOIN
                            CapsPay.Tc_Timecard_Header_Adjustment tcha
                                ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                                   AND tcha.Is_Deleted = 0
                        INNER JOIN
                            CapsPay.Ps_Pay_Sheet                  ps
                                ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                   AND ps.Is_Deleted = 0
                        INNER JOIN
                            CapsPay.Hg_Schedule_Occupation        sch_occ
                                ON tco.Schedule_Occupation_Id = sch_occ.Schedule_Occupation_Id
                        INNER JOIN
                            CapsPay.Hg_Schedule                   sch
                                ON sch_occ.Schedule_Id = sch.Schedule_Id
                        INNER JOIN
                            CapsPay.Hg_Union_Contract             un_con
                                ON sch.Union_Contract_Id = un_con.Union_Contract_Id
                        INNER JOIN
                            CapsPay.Ax_Union_Local                unLocal
                                ON un_con.Union_Local_Id = unLocal.Union_Local_Id
                        INNER JOIN
                            CapsPay.Hg_Contract                   cont
                                ON un_con.Contract_Id = cont.Contract_Id
                        INNER JOIN
                            CapsPay.Pa_Batch                      pb
                                ON tch.Batch_Id = pb.Batch_Id
                                   AND pb.Is_Deleted = 0
                        INNER JOIN
                            CapsPay.Pr_Invoice                    inv
                                ON pb.Invoice_Id = inv.Invoice_Id
                                   AND inv.Is_Deleted = 0
                        INNER JOIN
                            CapsPay.Pr_Invoice_Group              ig
                                ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                                   AND ig.Is_Deleted = 0
                        INNER JOIN
                            CapsPay.Cl_Project                    proj
                                ON pb.Project_Id = proj.Project_Id
                        INNER JOIN
                            CapsPay.Cl_Client                     cl
                                ON proj.Client_Id = cl.Client_Id
                        INNER JOIN
                            CapsPay.Ax_Office                     ofc
                                ON pb.Office_Id = ofc.Office_Id
                    WHERE
                            ig.Eor_Id = @P_Eor_Id
                            AND ig.Is_Sent_To_Accounting = 1
                            AND ofc.Process_Center_Name = ISNULL(
                                                              (
                                                                  SELECT
                                                                      Process_Center_Name
                                                                  FROM
                                                                      CapsPay.Ax_Office
                                                                  WHERE
                                                                      Office_Id = @P_Office_Id
                                                              ), ofc.Process_Center_Name
                                                                )
                            AND
                                (
                                    @P_Client_Id IS NULL
                                    OR (cl.Client_Id IN
                                            (
                                                SELECT
                                                    *
                                                FROM
                                                    #tmp_client_id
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
                                                SELECT
                                                    *
                                                FROM
                                                    #tmp_job_num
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
                                                SELECT
                                                    *
                                                FROM
                                                    #tmp_union_id
                                            )
                                       )
                                )
                            AND
                                (
                                    @P_Contract_Id IS NULL
                                    OR (cont.Contract_Id IN
                                            (
                                                SELECT
                                                    *
                                                FROM
                                                    #tmp_contract_id
                                            )
                                       )
                                )
                            AND tco.Is_Fringeable = 1;

        INSERT INTO #tmpgross_final
            (
                timecard_header_id,
                pay_sheet_id,
                schedule_occupation_id,
                eor_employee_id,
                client_id,
                project_id,
                is_negative,
                work_state,
                work_start_date,
                work_end_date,
                days,
                hours,
                wages
            )
                    SELECT
                        timecard_header_id,
                        pay_sheet_id,
                        schedule_occupation_id,
                        eor_employee_id,
                        client_id,
                        project_id,
                        is_negative,
                        work_state,
                        MIN(work_start_date) work_start_date,
                        MAX(work_end_date)   work_end_date,
                        CASE
                            WHEN MIN(timecard_type_id) = 5
                                THEN
                                DATEDIFF(Dd, MAX(work_start_date), MAX(work_end_date)) + 1
                            ELSE
                        (COUNT(DISTINCT (CASE
                                             WHEN ISNULL(actual_work_hours, 0) != 0
                                                 THEN
                                                 work_start_date
                                             ELSE
                                                 NULL
                                         END
                                        )
                              )
                        )
                        END                  AS days,
                        SUM(hours)           Hours,
                        SUM(wages)           wages
                    FROM
                        #tmp_gross
                    GROUP BY
                        timecard_header_id,
                        pay_sheet_id,
                        schedule_occupation_id,
                        eor_employee_id,
                        client_id,
                        project_id,
                        is_negative,
                        work_state;

        INSERT INTO #tmpgross_final
            (
                timecard_header_id,
                pay_sheet_id,
                schedule_occupation_id,
                eor_employee_id,
                client_id,
                project_id,
                is_negative,
                work_state,
                work_start_date,
                work_end_date,
                days,
                hours,
                wages
            )
                    SELECT
                        timecard_header_id,
                        pay_sheet_id,
                        schedule_occupation_id,
                        eor_employee_id,
                        client_id,
                        project_id,
                        is_negative,
                        work_state,
                        MIN(work_start_date) work_start_date,
                        MAX(work_end_date)   work_end_date,
                        CASE
                            WHEN MIN(timecard_type_id) = 5
                                THEN
                                DATEDIFF(Dd, MAX(work_start_date), MAX(work_end_date)) + 1
                            ELSE
                                NULL
                        END                  AS days,
                        SUM(hours)           Hours,
                        SUM(wages)           wages
                    FROM
                        #tmp_exp
                    GROUP BY
                        timecard_header_id,
                        pay_sheet_id,
                        schedule_occupation_id,
                        eor_employee_id,
                        client_id,
                        project_id,
                        is_negative,
                        work_state;

        INSERT INTO #tmpgross_final
            (
                timecard_header_id,
                pay_sheet_id,
                schedule_occupation_id,
                eor_employee_id,
                client_id,
                project_id,
                is_negative,
                work_state,
                work_start_date,
                work_end_date,
                days,
                hours,
                wages
            )
                    SELECT
                        timecard_header_id,
                        pay_sheet_id,
                        schedule_occupation_id,
                        eor_employee_id,
                        client_id,
                        project_id,
                        is_negative,
                        work_state,
                        MIN(work_start_date) work_start_date,
                        MAX(work_end_date)   work_end_date,
                        CASE
                            WHEN MIN(timecard_type_id) = 5
                                THEN
                                DATEDIFF(Dd, MAX(work_start_date), MAX(work_end_date)) + 1
                            ELSE
                                NULL
                        END                  AS days,
                        SUM(hours)           Hours,
                        SUM(wages)           wages
                    FROM
                        #tmp_ot
                    GROUP BY
                        timecard_header_id,
                        pay_sheet_id,
                        schedule_occupation_id,
                        eor_employee_id,
                        client_id,
                        project_id,
                        is_negative,
                        work_state;


        SELECT
            'finalfross',
            *
        FROM
            #tmpgross_final
        WHERE
            pay_sheet_id = 13516390;

        SELECT
            pay_sheet_id,
            schedule_occupation_id
        INTO
            #tmpkeys
        FROM
            #tmpgross_final
        GROUP BY
            pay_sheet_id,
            schedule_occupation_id;

        CREATE TABLE #tmpfringe
            (
                pay_sheet_id           BIGINT,
                is_negative            SMALLINT,
                union_local_id         BIGINT,
                schedule_occupation_id BIGINT,
                invoice_group_id       BIGINT,
                eor_employee_id        BIGINT,
                union_code             VARCHAR(50),
                rate_group             VARCHAR(50),
                production_code        VARCHAR(50),
                occ_code               VARCHAR(50),
                decription             VARCHAR(200),
                startofweek            DATE,
                work_date              DATE,
                hourly_pay_rate        DECIMAL(16, 4),
                fringe_hours           DECIMAL(16, 2),
                fringe_amount          DECIMAL(16, 2),
                fring_sub_type         VARCHAR(50),
                fringe_rate            DECIMAL(16, 6)
            );


        SELECT
                #tmpkeys.pay_sheet_id,
                CASE
                    WHEN @P_Is_Show_Adjustment >= 1
                        THEN
                        ISNULL(tcha.Is_Negative_Adjustment, 0)
                    ELSE
                        0
                END                                   AS is_negative,
                unLocal.Union_Local_Id,
                #tmpkeys.schedule_occupation_id,
                ps.Invoice_Group_Id,
                ps.Eor_Employee_Id,
                unContBenefit.Union_Code,
                unContBenefit.Rate_Group,
                unContBenefit.Production_Code,
                ISNULL(hgScheduleOcc.Occ_Code, '')    AS occ_code,
                ISNULL(hgScheduleOcc.Description, '') AS decription,
                tch.Start_Of_Week,
                tcDay.G_Date                          AS work_date,
                tcDay.Hourly_Pay_Rate,
                ISNULL(tcDay.G_Pension_Hours, 0)      AS fringe_hours,
                ISNULL(tcf.Fringe_Amount, 0)          AS fringe_amount,
                frType.Fringe_Sub_Type,
                tcf.Fringe_Rate
        INTO
                #tmpfringe_details
        FROM
                #tmpkeys
            INNER JOIN
                CapsPay.Ps_Pay_Sheet                    ps
                    ON #tmpkeys.pay_sheet_id = ps.Pay_Sheet_Id
                       AND ps.Is_Deleted = 0
            INNER JOIN
                CapsPay.Tc_Timecard_Header              tch
                    ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                       AND tch.Is_Deleted = 0
            LEFT JOIN
                CapsPay.Tc_Timecard_Header_Adjustment   tcha
                    ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND tcha.Is_Deleted = 0
            INNER JOIN
                CapsPay.Tc_Fringe                       tcf
                    ON tch.Timecard_Header_Id = tcf.Timecard_Header_Id
                       AND #tmpkeys.schedule_occupation_id = tcf.Schedule_Occupation_Id
                       AND tcf.Is_Deleted = 0
            INNER JOIN
                CapsPay.Fr_Fringe_Line                  frLine
                    ON tcf.Fr_Fringe_Line_Id = frLine.Fr_Fringe_Line_Id
                       AND frLine.Is_Info_Only = 0
            INNER JOIN
                CapsPay.Fr_Fringe_Type                  frType
                    ON frLine.Fr_Fringe_Type_Id = frType.Fr_Fringe_Type_Id
            INNER JOIN
                CapsPay.Tc_Timecard_Day                 tcDay
                    ON tcf.Timecard_Day_Id = tcDay.Timecard_Day_Id
                       AND tcDay.Is_Deleted = 0
            INNER JOIN
                CapsPay.Hg_Schedule_Occupation          hgScheduleOcc
                    ON COALESCE(tcf.Schedule_Occupation_Id, #tmpkeys.schedule_occupation_id) = hgScheduleOcc.Schedule_Occupation_Id
            INNER JOIN
                CapsPay.Hg_Schedule                     hgSchedule
                    ON hgScheduleOcc.Schedule_Id = hgSchedule.Schedule_Id
            INNER JOIN
                CapsPay.Hg_Union_Contract               un_con
                    ON hgSchedule.Union_Contract_Id = un_con.Union_Contract_Id
            INNER JOIN
                CapsPay.Ax_Union_Local                  unLocal
                    ON un_con.Union_Local_Id = unLocal.Union_Local_Id
            INNER JOIN
                CapsPay.Hg_Contract                     cont
                    ON un_con.Contract_Id = cont.Contract_Id
            LEFT JOIN
                CapsPay.Hg_Union_Contract_Benefit_Group unContBenefit
                    ON un_con.Union_Contract_Id = unContBenefit.Union_Contract_Id
            LEFT JOIN
                CapsPay.Cc_Benefit_Group                BenefitGroup
                    ON unContBenefit.Benefit_Group_Id = BenefitGroup.Benefit_Group_Id;



        INSERT INTO #tmpfringe
            (
                pay_sheet_id,
                is_negative,
                union_local_id,
                schedule_occupation_id,
                invoice_group_id,
                eor_employee_id,
                union_code,
                rate_group,
                production_code,
                occ_code,
                decription,
                startofweek,
                work_date,
                hourly_pay_rate,
                fringe_hours,
                fringe_amount,
                fring_sub_type,
                fringe_rate
            )
                    SELECT
                        pay_sheet_id,
                        is_negative,
                        Union_Local_Id,
                        schedule_occupation_id,
                        Invoice_Group_Id,
                        Eor_Employee_Id,
                        Union_Code,
                        Rate_Group,
                        Production_Code,
                        occ_code,
                        decription,
                        Start_Of_Week,
                        work_date,
                        Hourly_Pay_Rate,
                        SUM(fringe_hours)     fringe_hours,
                        SUM(fringe_amount)    AS fringe_amount,
                        Fringe_Sub_Type,
                        Fringe_Rate
                    FROM
                        #tmpfringe_details
                    GROUP BY
                        pay_sheet_id,
                        is_negative,
                        Union_Local_Id,
                        schedule_occupation_id,
                        Invoice_Group_Id,
                        Eor_Employee_Id,
                        Union_Code,
                        Rate_Group,
                        Production_Code,
                        occ_code,
                        decription,
                        Start_Of_Week,
                        work_date,
                        Hourly_Pay_Rate,
                        Fringe_Sub_Type,
                        Fringe_Rate;



        CREATE TABLE #tworking
            (
                pay_sheet_id     BIGINT,
                is_negative      SMALLINT,
                eor_employee_id  BIGINT,
                empemail         VARCHAR(100),
                eor_id           BIGINT,
                project_id       BIGINT,
                client_id        BIGINT,
                invoice_group_id BIGINT,
                ccustno          VARCHAR(20),
                cempno           VARCHAR(20),
                cfname           VARCHAR(50),
                clname           VARCHAR(50),
                cminitial        VARCHAR(50),
                cssn             VARCHAR(15),
                cbirthdate       DATE,
                caddr            VARCHAR(100),
                ccity            VARCHAR(40),
                cstate           VARCHAR(40),
                czip             VARCHAR(15),
                ccompany         VARCHAR(100),
                cjobname         VARCHAR(100),
                checkdate        VARCHAR(50),
                union_dues       DECIMAL(16, 2),
                am_creportuser   VARCHAR(50),
                am_ccompany      VARCHAR(50),
                am_ctitle        VARCHAR(50),
                paramstr         VARCHAR(MAX),
            );

        CREATE INDEX Pindex
            ON #tworking (pay_sheet_id, is_negative);

        INSERT INTO #tworking
            (
                pay_sheet_id,
                is_negative,
                eor_employee_id,
                empemail,
                eor_id,
                project_id,
                client_id,
                invoice_group_id,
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
                checkdate,
                union_dues,
                am_creportuser,
                am_ccompany,
                am_ctitle,
                paramstr
            )
                    SELECT
                            dh.Pay_Sheet_Id,
                            dh.is_negative,
                            dh.Eor_Employee_Id,
                            emp_m.Email                                                                AS empemail,
                            ig.Eor_Id,
                            proj.Project_Id,
                            cl.Client_Id,
                            ig.Invoice_Group_Id,
                            cl.Am_Customer_Num                                                         AS ccustno,
                            emp.Am_Employee_Num                                                        AS cempno,
                            dh.First_Name                                                              AS cfname,
                            dh.Last_Name                                                               AS clname,
                            dh.Middle_Initial                                                          AS cminitial,
                            CASE
                                WHEN LEN(ISNULL(dh.Ssn, '')) > 8
                                    THEN
                                    STUFF((STUFF(dh.Ssn, 4, 0, '-')), 7, 0, '-')
                                ELSE
                                    dh.Ssn
                            END                                                                        AS cssn,
                            emp_m.Birth_Date                                                           AS cbirthdate,
                            CONCAT(RTRIM(emp_addr.Addr_Line_1), (' ' + emp_addr.Addr_Line_2))          AS caddr,
                            emp_addr.City,
                            emp_addr.[State],
                            emp_addr.Zip,
                            cl.Client_Name                                                             AS company,
                            proj.Proj_Name                                                             AS cjobname,
                            dh.Pay_Date                                                                AS dcheck,
                            CASE
                                WHEN UPPER(ded_class.Description) = 'UNION DUES'
                                    THEN
                                    tc_ded.Amount
                                ELSE
                                    0
                            END                                                                        union_dues,
                            CONCAT(ISNULL(ss_user.First_Name, ''), ' ', ISNULL(ss_user.Last_Name, '')) AS AM_cReportUser,
                            eor.Corp_Name                                                              AS AM_cCompany,
                            'ASO Report'                                                               AS AM_cTitle,
                            CASE
                                WHEN @P_Is_Print_Params = 1
                                    THEN
                                    @Swgv_Paramstr
                                ELSE
                                    ''
                            END                                                                        AS paramStr
                    FROM
                            #data_headers                         dh
                        INNER JOIN
                            CapsPay.Ps_Pay_Sheet                  ps
                                ON dh.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                   AND ps.Is_Deleted = 0
                        INNER JOIN
                            CapsPay.Tc_Timecard_Header            tch
                                ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                   AND tch.Is_Deleted = 0
                        LEFT JOIN
                            CapsPay.Tc_Timecard_Header_Adjustment tcha
                                ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                                   AND tcha.Is_Deleted = 0
                        INNER JOIN
                            CapsPay.Pa_Batch                      pb
                                ON tch.Batch_Id = pb.Batch_Id
                                   AND pb.Is_Deleted = 0
                        INNER JOIN
                            CapsPay.Cl_Project                    proj
                                ON pb.Project_Id = proj.Project_Id
                        INNER JOIN
                            CapsPay.Cl_Client                     cl
                                ON proj.Client_Id = cl.Client_Id
                        INNER JOIN
                            CapsPay.Pr_Invoice_Group              ig
                                ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
                                   AND ig.Is_Deleted = 0
                        INNER JOIN
                            CapsPay.Eo_Eor_Employee_Address       emp_addr
                                ON ps.Eor_Employee_Address_Res_Id = emp_addr.Eor_Employee_Address_Id
                        INNER JOIN
                            CapsPay.Em_Project_Employee           proj_emp
                                ON tch.Project_Employee_Id = proj_emp.Project_Employee_Id
                        INNER JOIN
                            CapsPay.Em_Employee                   emp
                                ON proj_emp.Employee_Id = emp.Employee_Id
                                   AND cl.Client_Id = emp.Client_Id
                        INNER JOIN
                            CapsPay.Aa_Eor                        eor
                                ON ig.Eor_Id = eor.Eor_Id
                        LEFT JOIN
                            CapsPay.Sys_Security_User             ss_user
                                ON ss_user.Security_User_Id = @P_User_Id
                        LEFT JOIN
                            CapsPay.Tc_Timecard_Deduction         tc_ded
                                ON tch.Timecard_Header_Id = tc_ded.Timecard_Header_Id
                                   AND tc_ded.Is_Not_Taken = 0
                                   AND tc_ded.Is_Deleted = 0
                        LEFT JOIN
                            CapsPay.Pr_Deduction_Type             ded_type
                                ON tc_ded.Deduction_Type_Id = ded_type.Deduction_Type_Id
                        LEFT JOIN
                            CapsPay.Pr_Deduction_Class            ded_class
                                ON ded_type.Deduction_Class_Id = ded_class.Deduction_Class_Id
                        LEFT JOIN
                            CapsPay.Eo_Eor_Employee               eor_emp
                                ON ps.Eor_Employee_Id = eor_emp.Eor_Employee_Id -- #3784
                        LEFT JOIN
                            CapsPay.Eo_Eor_Employee_Master        emp_m
                                ON emp_m.Eor_Employee_Master_Id = eor_emp.Eor_Employee_Master_Id
                                   AND emp_m.Is_Deleted = 0;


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
                ccity,
                cstate,
                czip,
                ccompany,
                cworkstate,
                cperftype,
                cperfdesc,
                cjobname,
                workstartdate,
                workenddate,
                nunits,
                ndays,
                npaid,
                lrelease,
                cf001col,
                nf001amt,
                cemail,
                checkdate,
                is_negative,
                union_dues,
                am_creportuser,
                am_ccompany,
                am_ctitle,
                paramstr,
                fringe_rate
            )
                    SELECT
                            tw.ccustno,
                            tw.cempno,
                            tw.cfname,
                            tw.clname,
                            tw.empemail,
                            tw.cminitial,
                            tw.cssn,
                            tw.cbirthdate,
                            tw.caddr,
                            tw.ccity,
                            tw.cstate,
                            tw.czip,
                            tw.ccompany,
                            td.work_state,
                            tf.occ_code,
                            tf.decription,
                            tw.cjobname,
                            td.work_start_date,
                            td.work_end_date,
                            td.hours,
                            td.days,
                            td.wages,
                            NULL                              AS lrelease,
                            tf.fring_sub_type                 AS cF001col,
                            tf.fringe_amount                  AS nF001amt,
                            NULL                              AS cemail,
                            CAST(tw.checkdate AS VARCHAR(50)) AS dcheck,
                            tw.is_negative,
                            tw.union_dues,
                            am_creportuser,
                            am_ccompany,
                            am_ctitle,
                            paramstr,
                            tf.fringe_rate
                    FROM
                            #tworking       tw
                        INNER JOIN
                            #tmpgross_final td
                                ON tw.pay_sheet_id = td.pay_sheet_id
                                   AND tw.is_negative = td.is_negative
                        LEFT JOIN
                            #tmpfringe      tf
                                ON td.pay_sheet_id = tf.pay_sheet_id
                                   AND td.schedule_occupation_id = tf.schedule_occupation_id
                                   AND td.is_negative = tf.is_negative;

        --	final, sorted resultset	
        --
        SELECT
            ccustno,
            cempno,
            cfname,
            clname,
            ISNULL(empemail, '')   AS empemail,
            ISNULL(cminitial, '')  AS cminitial,
            cssn,
            cbirthdate,
            caddr,
            ccity,
            cstate,
            czip,
            ccompany,
            cworkstate,
            ISNULL(cperftype, '')  AS cperftype,
            ISNULL(cperfdesc, '')  AS cperfdesc,
            cjobname,
            workstartdate,
            workenddate,
            nunits,
            ndays,
            npaid,
            lrelease,
            ISNULL(cf001col, '')   AS cf001col,
            ISNULL(nf001amt, 0)    AS nf001amt,
            ISNULL(cemail, '')     AS cemail,
            checkdate,
            union_dues,
            am_creportuser,
            am_ccompany,
            am_ctitle,
            paramstr,
            ISNULL(fringe_rate, 0) AS fringe_rate
        FROM
            #tfinal
        ORDER BY
            CASE
                WHEN @P_Sort_By = 'Client'
                    THEN
                    ccompany
                WHEN @P_Sort_By = 'Employee Name'
                    THEN
                    CONCAT(cfname, clname)
                WHEN @P_Sort_By = 'SSN'
                    THEN
                    cssn
            END,
            cjobname,
            cssn,
            cstate,
            cperfdesc,
            workstartdate,
            workenddate,
            is_negative DESC;
        ----drop tables
        DROP TABLE IF EXISTS #tmp_client_id;
        DROP TABLE IF EXISTS #tmp_union_id;
        DROP TABLE IF EXISTS #tmp_contract_id;
        DROP TABLE IF EXISTS #tmp_job_num;
        DROP TABLE IF EXISTS #tmp_gross;
        DROP TABLE IF EXISTS #data_headers;
        DROP TABLE IF EXISTS #tmp_exp;
        DROP TABLE IF EXISTS #tmp_ot;
        DROP TABLE IF EXISTS #tmpgross_final;
        DROP TABLE IF EXISTS #tmpfringe_details;
        DROP TABLE IF EXISTS #tmpfringe;
        DROP TABLE IF EXISTS #tmpkeys;
        DROP TABLE IF EXISTS #tfinal;
        DROP TABLE IF EXISTS #tworking;

    END;

