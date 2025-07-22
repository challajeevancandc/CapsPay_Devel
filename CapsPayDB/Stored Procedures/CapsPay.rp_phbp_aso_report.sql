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
-- User running report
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

                THROW 50000, 'Invoice number/Client/Batch/Invoice date/Checkdate parameters not selected,Atleast one parameter should select', 1;

            END;

        DECLARE @Swgv_Username VARCHAR(8000);
        DECLARE @Swgv_Field_Delimiter VARCHAR(8000);
        DECLARE @Swgv_Ptransmissiondate VARCHAR(8000);
        DECLARE @Swgv_Paramstr VARCHAR(8000);
        DECLARE @Swgv_Rownum VARCHAR(8000);
        DECLARE @Sql NVARCHAR(MAX);

        DROP TABLE IF EXISTS #tmp_client_id;
        CREATE TABLE #tmp_client_id
            (
                client_id INT
            );

        SET @Sql = N'INSERT INTO #tmp_client_id Select ' + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ');

        EXEC sp_executesql
            @Sql;

        DROP TABLE IF EXISTS #tmp_union_id;

        CREATE TABLE #tmp_union_id
            (
                union_local_id INT
            );

        SET @Sql = N'INSERT INTO #tmp_union_id Select ' + REPLACE(@P_Union_Local_Id, ',', ' UNION ALL Select ');

        EXEC sp_executesql
            @Sql;

        DROP TABLE IF EXISTS #tmp_contract_id;

        CREATE TABLE #tmp_contract_id
            (
                contract_id INT
            );

        SET @Sql = N'INSERT INTO #tmp_contract_id Select ' + REPLACE(@P_Contract_Id, ',', ' UNION ALL Select ');

        EXEC sp_executesql
            @Sql;


        DROP TABLE IF EXISTS #tmp_job_num;

        CREATE TABLE #tmp_job_num
            (
                job_num VARCHAR(50)
            );

        SET @Sql = N'INSERT INTO #tmp_job_Num Select ' + REPLACE(@P_Job_Num, ',', ' UNION ALL Select ');

        EXEC sp_executesql
            @Sql;

        IF @P_Sort_By IS NULL
            SET @P_Sort_By = 'Client';

        IF @P_Is_Show_Adjustment IS NULL
            SET @P_Is_Show_Adjustment = 1;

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

        DROP TABLE IF EXISTS #tfinal;
        CREATE TABLE #tfinal
            (
                cfname         VARCHAR(50),
                clname         VARCHAR(50),
                empemail       VARCHAR(100),
                cminitial      VARCHAR(50),
                cssn           VARCHAR(15),
                cbirthdate     DATE,
                caddr1         VARCHAR(100),
                caddr2         VARCHAR(100),
                ccity          VARCHAR(40),
                cstate         VARCHAR(10),
                czip           VARCHAR(15),
                ccompany       VARCHAR(100),
                cperftype      VARCHAR(40),
                cperfdesc      VARCHAR(80),
                cjobname       VARCHAR(100),
                workdays       VARCHAR(255),
                dworkstart     DATE,
                dworkend       DATE,
                nunits         DECIMAL(20, 2),
                ndays          INT,
                npaid          DECIMAL(20, 2),
                cf001col       VARCHAR(40),
                nf001amt       DECIMAL(20, 2),
                is_negative    SMALLINT,
                am_creportuser VARCHAR(50),
                am_ccompany    VARCHAR(50),
                am_ctitle      VARCHAR(50),
                paramstr       VARCHAR(MAX),
                fringe_rate    DECIMAL(16, 6),
                invoice_num    BIGINT,
                batch_id       BIGINT
            );


        DROP TABLE IF EXISTS #tfinal2;
        CREATE TABLE #tfinal2
            (
                cfname         VARCHAR(50),
                clname         VARCHAR(50),
                empemail       VARCHAR(100),
                cminitial      VARCHAR(50),
                cssn           VARCHAR(15),
                cbirthdate     DATE,
                caddr1         VARCHAR(100),
                caddr2         VARCHAR(100),
                ccity          VARCHAR(40),
                cstate         VARCHAR(10),
                czip           VARCHAR(15),
                ccompany       VARCHAR(100),
                cperftype      VARCHAR(40),
                cperfdesc      VARCHAR(80),
                cjobname       VARCHAR(100),
                workdays       VARCHAR(255),
                nunits         DECIMAL(20, 2),
                ndays          INT,
                npaid          DECIMAL(20, 2),
                cf001col       VARCHAR(40),
                nf001amt       DECIMAL(20, 2),
                is_negative    SMALLINT,
                am_creportuser VARCHAR(50),
                am_ccompany    VARCHAR(50),
                am_ctitle      VARCHAR(50),
                paramstr       VARCHAR(MAX),
                fringe_rate    DECIMAL(16, 6),
                invoice_num    BIGINT,
                batch_id       BIGINT
            );

        IF @P_Eor_Id IS NULL
            BEGIN
                SELECT
                    cfname,
                    clname,
                    empemail,
                    cssn,
                    cbirthdate,
                    caddr1,
                    caddr2,
                    ccity,
                    cstate,
                    czip,
                    ccompany,
                    cperftype,
                    cperfdesc,
                    cjobname,
                    workdays,
                    nunits,
                    ndays,
                    npaid,
                    cf001col,
                    nf001amt,
                    is_negative,
                    am_creportuser,
                    am_ccompany,
                    am_ctitle,
                    paramstr,
                    fringe_rate,
                    invoice_num,
                    batch_id
                FROM
                    #tfinal2;

                RETURN;
            END;

        DROP TABLE IF EXISTS #data_headers;
        CREATE TABLE #data_headers
            (
                pay_sheet_id                BIGINT,
                timecard_header_id          BIGINT,
                client_id                   INT,
                client_name                 VARCHAR(100),
                project_id                  INT,
                proj_name                   VARCHAR(45),
                ssn                         VARCHAR(10),
                last_name                   VARCHAR(50),
                first_name                  VARCHAR(50),
                middle_initial              VARCHAR(2),
                eor_employee_address_res_id BIGINT,
                eor_employee_id             INT,
                is_negative                 BIT,
                batch_id                    BIGINT,
                timecard_Type_id            TINYINT,
                invoice_num                 BIGINT,
                corp_name                   VARCHAR(50)
            );

        INSERT INTO #data_headers
            (
                pay_sheet_id,
                timecard_header_id,
                client_id,
                client_name,
                project_id,
                proj_name,
                ssn,
                last_name,
                first_name,
                middle_initial,
                eor_employee_address_res_id,
                eor_employee_id,
                is_negative,
                batch_id,
                timecard_Type_id,
                invoice_num,
                corp_name
            )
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
                                  ) AS is_negative,
                            pb.Batch_Id,
                            tch.Timecard_Type_Id,
                            inv.Invoice_Num,
                            eor.Corp_Name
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
                                   AND proj.Is_Deleted = 0
                        INNER JOIN
                            CapsPay.Cl_Client                     cl
                                ON proj.Client_Id = cl.Client_Id
                                   AND cl.Is_Deleted = 0
                        INNER JOIN
                            CapsPay.Aa_Eor                        eor
                                ON cl.Eor_Id = eor.Eor_Id
                                   AND eor.Is_Deleted = 0
                        INNER JOIN
                            CapsPay.Ax_Office                     ofc
                                ON pb.Office_Id = ofc.Office_Id
                                   AND ofc.Is_Deleted = 0
                    WHERE
                            ig.Eor_Id = @P_Eor_Id
                            AND ig.Is_Sent_To_Accounting = 1
                            AND
                                (
                                    @P_Office_Id IS NULL
                                    OR ofc.Office_Id = @P_Office_Id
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



        DROP TABLE IF EXISTS #tmpgross_final;
        CREATE TABLE #tmpgross_final
            (
                timecard_header_id     BIGINT,
                timecard_day_id        BIGINT,
                pay_sheet_id           BIGINT,
                schedule_occupation_id INT,
                eor_employee_id        INT,
                client_id              INT,
                project_id             INT,
                corp_name              VARCHAR(50),
                batch_id               BIGINT,
                invoice_num            BIGINT,
                is_negative            BIT,
                work_start_date        DATE,
                work_end_date          DATE,
                workddays              INT,
                hoursworked            DECIMAL(9, 2),
                wages                  DECIMAL(20, 6)
            );

        DROP TABLE IF EXISTS #tmpgross;
        CREATE TABLE #tmpgross
            (
                timecard_header_id     BIGINT,
                timecard_day_id        BIGINT,
                timecard_type_id       INT,
                pay_sheet_id           BIGINT,
                schedule_occupation_id INT,
                eor_employee_id        INT,
                client_id              INT,
                project_id             INT,
                corp_name              VARCHAR(50),
                batch_id               BIGINT,
                invoice_num            BIGINT,
                is_negative            BIT,
                work_start_date        DATE,
                work_end_date          DATE,
                actual_work_hours      DECIMAL(9, 2),
                workdays               INT,
                hoursworked            DECIMAL(9, 2),
                wages                  DECIMAL(20, 6),
            );



        INSERT INTO #tmpgross
            (
                timecard_header_id,
                timecard_day_id,
                timecard_type_id,
                pay_sheet_id,
                schedule_occupation_id,
                eor_employee_id,
                client_id,
                project_id,
                corp_name,
                batch_id,
                invoice_num,
                is_negative,
                work_start_date,
                work_end_date,
                actual_work_hours,
                workdays,
                hoursworked,
                wages
            )
                    SELECT  DISTINCT
                            dh.timecard_header_id,
                            tcg.Timecard_Day_Id,
                            dh.timecard_Type_id,
                            dh.pay_sheet_id,
                            sch_occ.Schedule_Occupation_Id,
                            dh.eor_employee_id,
                            dh.client_id,
                            dh.project_id,
                            dh.corp_name,
                            dh.batch_id,
                            dh.invoice_num,
                            dh.is_negative,
                            tcg.Work_Start_Date,
                            tcg.Work_End_Date,
                            tcg.Actual_Work_Hours,
                            0                   AS workdays,
                            -- tcg.G_Pension_Hours AS hoursworked,
                            tcg.Sick_Time_Hours AS hoursworked,
                            tcg.G_Gross         AS wages
                    FROM
                            #data_headers                  dh
                        JOIN
                            CapsPay.vw_Tc_Timecard_Gross   tcg
                                ON tcg.Timecard_Header_Id = dh.timecard_header_id
                                   AND tcg.Is_Deleted = 0
                        INNER JOIN
                            CapsPay.Hg_Schedule_Occupation sch_occ
                                ON tcg.Schedule_Occupation_Id = sch_occ.Schedule_Occupation_Id
                        INNER JOIN
                            CapsPay.Hg_Schedule            sch
                                ON sch_occ.Schedule_Id = sch.Schedule_Id
                        INNER JOIN
                            CapsPay.Hg_Union_Contract      un_con
                                ON sch.Union_Contract_Id = un_con.Union_Contract_Id
                        INNER JOIN
                            CapsPay.Ax_Union_Local         unLocal
                                ON un_con.Union_Local_Id = unLocal.Union_Local_Id
                        INNER JOIN
                            CapsPay.Hg_Contract            cont
                                ON un_con.Contract_Id = cont.Contract_Id
                    WHERE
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
        DROP TABLE IF EXISTS #days_gr;
        CREATE TABLE #days_gr
            (
                timecard_header_id     BIGINT,
                pay_sheet_id           BIGINT,
                schedule_occupation_id BIGINT,
                workdays               INT
            );

        INSERT INTO #days_gr
            (
                timecard_header_id,
                pay_sheet_id,
                schedule_occupation_id,
                workdays
            )
                    SELECT
                        timecard_header_id,
                        pay_sheet_id,
                        schedule_occupation_id,
                        CASE
                            WHEN (timecard_type_id) = 5
                                THEN
                                DATEDIFF(DAY, MAX(work_start_date), MAX(work_end_date)) + 1
                            ELSE
                                COUNT(DISTINCT CASE
                                                   WHEN ISNULL(actual_work_hours, 0) != 0
                                                       THEN
                                                       work_start_date
                                                   ELSE
                                                       NULL
                                               END
                                     )
                        END AS workdays
                    FROM
                        #tmpgross
                    GROUP BY
                        timecard_header_id,
                        pay_sheet_id,
                        timecard_type_id,
                        schedule_occupation_id;


        UPDATE
                tg
        SET
                tg.workdays = ad.workdays
        FROM
                #tmpgross tg
            JOIN
                #days_gr  ad
                    ON tg.timecard_header_id = ad.timecard_header_id
                       AND tg.pay_sheet_id = ad.pay_sheet_id
                       AND tg.schedule_occupation_id = ad.schedule_occupation_id
                       AND EXISTS
                               (
                                   SELECT
                                       1
                                   FROM
                                       #days_gr
                                   WHERE
                                       workdays IS NOT NULL
                               );

        INSERT INTO #tmpgross
            (
                timecard_header_id,
                timecard_day_id,
                timecard_type_id,
                pay_sheet_id,
                schedule_occupation_id,
                eor_employee_id,
                client_id,
                project_id,
                corp_name,
                batch_id,
                invoice_num,
                is_negative,
                work_start_date,
                work_end_date,
                actual_work_hours,
                workdays,
                hoursworked,
                wages
            )
                    SELECT  DISTINCT
                            dh.timecard_header_id,
                            tcd.Timecard_Day_Id,
                            dh.timecard_Type_id,
                            dh.pay_sheet_id,
                            sch_occ.Schedule_Occupation_Id,
                            dh.eor_employee_id,
                            dh.client_id,
                            dh.project_id,
                            dh.corp_name,
                            dh.batch_id,
                            dh.invoice_num,
                            dh.is_negative,
                            tce.Expense_Date,
                            tce.Expense_Date,
                            0                                                                                       AS actual_work_hours,
                            0                                                                                       AS work_days,
                            IIF(tce.Is_Fringeable = 1, IIF(tce.Expense_Quantity = 0, 1.0, tce.Expense_Quantity), 0) AS hoursworked,
                            tce.Expense_Amount                                                                      AS wages
                    FROM
                            #data_headers                  dh
                        JOIN
                            CapsPay.vw_Tc_Expense          tce
                                ON tce.Timecard_Header_Id = dh.timecard_header_id
                                   AND tce.Is_Deleted = 0
                        JOIN
                            CapsPay.Tc_Timecard_Day        tcd
                                ON dh.timecard_header_id = tcd.Timecard_Header_Id
                                   AND tcd.Is_Deleted = 0
                        INNER JOIN
                            CapsPay.Hg_Schedule_Occupation sch_occ
                                ON tce.Schedule_Occupation_Id = sch_occ.Schedule_Occupation_Id
                        INNER JOIN
                            CapsPay.Hg_Schedule            sch
                                ON sch_occ.Schedule_Id = sch.Schedule_Id
                        INNER JOIN
                            CapsPay.Hg_Union_Contract      un_con
                                ON sch.Union_Contract_Id = un_con.Union_Contract_Id
                        INNER JOIN
                            CapsPay.Ax_Union_Local         unLocal
                                ON un_con.Union_Local_Id = unLocal.Union_Local_Id
                        INNER JOIN
                            CapsPay.Hg_Contract            cont
                                ON un_con.Contract_Id = cont.Contract_Id
                    WHERE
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


        DROP TABLE IF EXISTS #days_ex;

        CREATE TABLE #days_ex
            (
                timecard_header_id     BIGINT,
                pay_sheet_id           BIGINT,
                schedule_occupation_id BIGINT,
                workdays               INT
            );

        INSERT INTO #days_ex
            (
                timecard_header_id,
                pay_sheet_id,
                schedule_occupation_id,
                workdays
            )
                    SELECT
                        timecard_header_id,
                        pay_sheet_id,
                        schedule_occupation_id,
                        CASE
                            WHEN MIN(timecard_type_id) = 5
                                THEN
                                DATEDIFF(Dd, MAX(work_start_date), MAX(work_end_date)) + 1
                            ELSE
                                NULL
                        END AS workdays
                    FROM
                        #tmpgross
                    GROUP BY
                        timecard_header_id,
                        pay_sheet_id,
                        schedule_occupation_id;



        UPDATE
                tg
        SET
                tg.workdays = CASE
                                  WHEN ad.workdays IS NOT NULL
                                      THEN
                                      ad.workdays
                                  ELSE
                                      0
                              END
        FROM
                #tmpgross tg
            JOIN
                #days_ex  ad
                    ON tg.timecard_header_id = ad.timecard_header_id
                       AND tg.pay_sheet_id = ad.pay_sheet_id
                       AND tg.schedule_occupation_id = ad.schedule_occupation_id
                       AND EXISTS
                               (
                                   SELECT
                                       1
                                   FROM
                                       #days_ex
                                   WHERE
                                       workdays IS NOT NULL
                               );



        INSERT INTO #tmpgross
            (
                timecard_header_id,
                timecard_day_id,
                timecard_type_id,
                pay_sheet_id,
                schedule_occupation_id,
                eor_employee_id,
                client_id,
                project_id,
                corp_name,
                batch_id,
                invoice_num,
                is_negative,
                work_start_date,
                work_end_date,
                actual_work_hours,
                workdays,
                hoursworked,
                wages
            )
                    SELECT  DISTINCT
                            dh.timecard_header_id,
                            tcd.Timecard_Day_Id,
                            dh.timecard_Type_id,
                            dh.pay_sheet_id,
                            sch_occ.Schedule_Occupation_Id,
                            dh.eor_employee_id,
                            dh.client_id,
                            dh.project_id,
                            dh.corp_name,
                            dh.batch_id,
                            dh.invoice_num,
                            is_negative,
                            tco.Other_Pay_Date,
                            tco.Other_Pay_Date,
                            0                                                                                           AS Actual_Work_Hours,
                            0                                                                                           AS workdays,
                            IIF(tco.Is_Fringeable = 1, IIF(tco.Other_Pay_Quantity = 0, 1.0, tco.Other_Pay_Quantity), 0) AS hoursworked,
                            tco.Other_Pay_Total_Gross                                                                   AS wages
                    FROM
                            #data_headers                  dh
                        JOIN
                            CapsPay.vw_Tc_Other_Pay        tco
                                ON dh.timecard_header_id = tco.Timecard_Header_Id
                                   AND tco.Is_Deleted = 0
                        JOIN
                            CapsPay.Tc_Timecard_Day        tcd
                                ON dh.timecard_header_id = tcd.Timecard_Header_Id
                                   AND tcd.Is_Deleted = 0
                        INNER JOIN
                            CapsPay.Hg_Schedule_Occupation sch_occ
                                ON tco.Schedule_Occupation_Id = sch_occ.Schedule_Occupation_Id
                        INNER JOIN
                            CapsPay.Hg_Schedule            sch
                                ON sch_occ.Schedule_Id = sch.Schedule_Id
                        INNER JOIN
                            CapsPay.Hg_Union_Contract      un_con
                                ON sch.Union_Contract_Id = un_con.Union_Contract_Id
                        INNER JOIN
                            CapsPay.Ax_Union_Local         unLocal
                                ON un_con.Union_Local_Id = unLocal.Union_Local_Id
                        INNER JOIN
                            CapsPay.Hg_Contract            cont
                                ON un_con.Contract_Id = cont.Contract_Id
                    WHERE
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

        DROP TABLE IF EXISTS #days_ot;

        CREATE TABLE #days_ot
            (
                timecard_header_id     BIGINT,
                pay_sheet_id           BIGINT,
                schedule_occupation_id BIGINT,
                workdays               INT
            );

        INSERT INTO #days_ot
            (
                timecard_header_id,
                pay_sheet_id,
                schedule_occupation_id,
                workdays
            )
                    SELECT
                        timecard_header_id,
                        pay_sheet_id,
                        schedule_occupation_id,
                        CASE
                            WHEN MIN(timecard_type_id) = 5
                                THEN
                                DATEDIFF(Dd, MAX(work_start_date), MAX(work_end_date)) + 1
                            ELSE
                                NULL
                        END AS workdays
                    FROM
                        #tmpgross
                    GROUP BY
                        timecard_header_id,
                        pay_sheet_id,
                        schedule_occupation_id;


        UPDATE
                tg
        SET
                tg.workdays = CASE
                                  WHEN ad.workdays IS NOT NULL
                                      THEN
                                      ad.workdays
                                  ELSE
                                      0
                              END
        FROM
                #tmpgross tg
            JOIN
                #days_ot  ad
                    ON tg.timecard_header_id = ad.timecard_header_id
                       AND tg.pay_sheet_id = ad.pay_sheet_id
                       AND tg.schedule_occupation_id = ad.schedule_occupation_id
                       AND EXISTS
                               (
                                   SELECT
                                       1
                                   FROM
                                       #days_ot
                                   WHERE
                                       workdays IS NOT NULL
                               );


        INSERT INTO #tmpgross_final
            (
                timecard_header_id,
                timecard_day_id,
                pay_sheet_id,
                schedule_occupation_id,
                eor_employee_id,
                client_id,
                project_id,
                corp_name,
                batch_id,
                invoice_num,
                is_negative,
                work_start_date,
                work_end_date,
                workddays,
                hoursworked,
                wages
            )
                    SELECT DISTINCT
                           timecard_header_id,
                           timecard_day_id,
                           pay_sheet_id,
                           schedule_occupation_id,
                           eor_employee_id,
                           client_id,
                           project_id,
                           corp_name,
                           batch_id,
                           invoice_num,
                           is_negative,
                           (work_start_date) work_start_date,
                           (work_end_date)   work_end_date,
                           COUNT(workdays)   AS workdays,
                           SUM(hoursworked)  AS hoursworked,
                           SUM(wages)        AS wages
                    FROM
                           #tmpgross
                    GROUP BY
                           timecard_header_id,
                           timecard_day_id,
                           pay_sheet_id,
                           schedule_occupation_id,
                           eor_employee_id,
                           client_id,
                           project_id,
                           corp_name,
                           is_negative,
                           batch_id,
                           invoice_num,
                           work_start_date,
                           work_end_date;



        DROP TABLE IF EXISTS #tmpkeys;
        SELECT DISTINCT
               pay_sheet_id,
               timecard_header_id,
               timecard_day_id,
               schedule_occupation_id
        INTO
               #tmpkeys
        FROM
               #tmpgross_final;

        DROP TABLE IF EXISTS #tmpfringe;

        CREATE TABLE #tmpfringe
            (
                pay_sheet_id           BIGINT,
                schedule_occupation_id INT,
                is_negative            BIT,
                fringe_hours           DECIMAL(16, 2),
                fringe_amount          DECIMAL(16, 2),
                fring_sub_type         VARCHAR(50),
                fringe_rate            DECIMAL(16, 6),
                occ_code               VARCHAR(50),
                occ_description        VARCHAR(255),
                Timecard_Day_Id        BIGINT
            );
        DROP TABLE IF EXISTS #tmpfringe_details;

        CREATE TABLE #tmpfringe_details
            (
                pay_sheet_id           BIGINT,
                schedule_occupation_id BIGINT,
                is_negative            SMALLINT,
                fringe_hours           DECIMAL(9, 2),
                fringe_amount          DECIMAL(13, 2),
                fring_sub_type         VARCHAR(50),
                fringe_rate            DECIMAL(16, 6),
                timecard_day_id        BIGINT
            );



        INSERT INTO #tmpfringe_details
            (
                pay_sheet_id,
                schedule_occupation_id,
                is_negative,
                fringe_hours,
                fringe_amount,
                fring_sub_type,
                fringe_rate,
                timecard_day_id
            )
                    SELECT  DISTINCT
                            tmpkys.pay_sheet_id,
                            tmpkys.schedule_occupation_id,
                            CASE
                                WHEN @P_Is_Show_Adjustment >= 1
                                    THEN
                                    ISNULL(tcha.Is_Negative_Adjustment, 0)
                                ELSE
                                    0
                            END                   AS is_negative,
                            tcDay.G_Pension_Hours AS fringe_hours,
                            tcf.Fringe_Amount     AS fringe_amount,
                            frType.Fringe_Sub_Type,
                            tcf.Fringe_Rate,
                            tcDay.Timecard_Day_Id
                    FROM
                            #tmpkeys                              tmpkys
                        INNER JOIN
                            CapsPay.Ps_Pay_Sheet                  ps
                                ON tmpkys.pay_sheet_id = ps.Pay_Sheet_Id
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
                            CapsPay.Tc_Fringe                     tcf
                                ON tmpkys.timecard_header_id = tcf.Timecard_Header_Id
                                   AND tmpkys.schedule_occupation_id = tcf.Schedule_Occupation_Id
                                   AND tcf.Is_Deleted = 0
                        INNER JOIN
                            CapsPay.Fr_Fringe_Line                frLine
                                ON tcf.Fr_Fringe_Line_Id = frLine.Fr_Fringe_Line_Id
                                   AND frLine.Is_Info_Only = 0
                        INNER JOIN
                            CapsPay.Fr_Fringe_Type                frType
                                ON frLine.Fr_Fringe_Type_Id = frType.Fr_Fringe_Type_Id
                        INNER JOIN
                            CapsPay.Tc_Timecard_Day               tcDay
                                ON tcf.Timecard_Day_Id = tcDay.Timecard_Day_Id
                                   AND tcDay.Is_Deleted = 0
                        INNER JOIN
                            CapsPay.Hg_Schedule_Occupation        hgScheduleOcc
                                ON COALESCE(tmpkys.schedule_occupation_id, tcf.Schedule_Occupation_Id) = hgScheduleOcc.Schedule_Occupation_Id;





        INSERT INTO #tmpfringe
            (
                pay_sheet_id,
                schedule_occupation_id,
                is_negative,
                fringe_hours,
                fringe_amount,
                fring_sub_type,
                fringe_rate,
                Timecard_Day_Id
            )
                    SELECT DISTINCT
                           pay_sheet_id,
                           schedule_occupation_id,
                           is_negative,
                           SUM(ISNULL(fringe_hours, 0))  fringe_hours,
                           SUM(ISNULL(fringe_amount, 0)) fringe_amount,
                           fring_sub_type                AS fring_sub_type,
                           fringe_rate                   AS fringe_rate,
                           timecard_day_id
                    FROM
                           #tmpfringe_details
                    GROUP BY
                           pay_sheet_id,
                           schedule_occupation_id,
                           is_negative,
                           timecard_day_id,
                           fring_sub_type,
                           fringe_rate;


        DROP TABLE IF EXISTS #tworking;
        CREATE TABLE #tworking
            (
                pay_sheet_id           BIGINT,
                Schedule_Occupation_Id BIGINT,
                is_negative            BIT,
                empemail               VARCHAR(100),
                project_id             BIGINT,
                client_id              BIGINT,
                cfname                 VARCHAR(50),
                clname                 VARCHAR(50),
                cminitial              VARCHAR(50),
                cssn                   VARCHAR(15),
                cbirthdate             DATE,
                caddr1                 VARCHAR(100),
                caddr2                 VARCHAR(100),
                ccity                  VARCHAR(40),
                cstate                 VARCHAR(40),
                czip                   VARCHAR(15),
                ccompany               VARCHAR(100),
                cjobname               VARCHAR(100),
                am_creportuser         VARCHAR(50),
                am_ccompany            VARCHAR(50),
                am_ctitle              VARCHAR(50),
                paramstr               VARCHAR(MAX),
                batch_id               BIGINT,
                invoice_num            BIGINT,
                occ_code               VARCHAR(50),
                occ_description        VARCHAR(255),
            );

        CREATE INDEX Pindex
            ON #tworking (pay_sheet_id, is_negative);

        INSERT INTO #tworking
            (
                pay_sheet_id,
                Schedule_Occupation_Id,
                is_negative,
                empemail,
                project_id,
                client_id,
                cfname,
                clname,
                cminitial,
                cssn,
                cbirthdate,
                caddr1,
                caddr2,
                ccity,
                cstate,
                czip,
                ccompany,
                cjobname,
                am_creportuser,
                am_ccompany,
                am_ctitle,
                paramstr,
                batch_id,
                invoice_num,
                occ_code,
                occ_description
            )
                    SELECT  DISTINCT
                            tmpkys.pay_sheet_id,
                            hgScheduleOcc.Schedule_Occupation_Id,
                            dh.is_negative,
                            emp_m.Email                                                                AS empemail,
                            dh.project_id,
                            dh.client_id,
                            dh.first_name                                                              AS cfname,
                            dh.last_name                                                               AS clname,
                            dh.middle_initial                                                          AS cminitial,
                            CASE
                                WHEN LEN(ISNULL(dh.ssn, '')) > 8
                                    THEN
                                    STUFF((STUFF(dh.ssn, 4, 0, '-')), 7, 0, '-')
                                ELSE
                            (dh.ssn)
                            END                                                                        AS cssn,
                            emp_m.Birth_Date                                                           AS cbirthdate,
                            emp_addr.Addr_Line_1                                                       AS caddr1,
                            emp_addr.Addr_Line_2                                                       AS caddr2,
                            emp_addr.City,
                            emp_addr.[State],
                            emp_addr.Zip,
                            dh.client_name                                                             AS company,
                            dh.proj_name                                                               AS cjobname,
                            CONCAT(ISNULL(ss_user.First_Name, ''), ' ', ISNULL(ss_user.Last_Name, '')) AS AM_cReportUser,
                            dh.corp_name                                                               AS AM_cCompany,
                            'ASO Report'                                                               AS AM_cTitle,
                            CASE
                                WHEN @P_Is_Print_Params = 1
                                    THEN
                                    @Swgv_Paramstr
                                ELSE
                                    ''
                            END                                                                        AS paramStr,
                            dh.batch_id,
                            dh.invoice_num,
                            hgScheduleOcc.Occ_Code,
                            hgScheduleOcc.Description
                    FROM
                            #tmpkeys                        tmpkys
                        INNER JOIN
                            #data_headers                   dh
                                ON dh.pay_sheet_id = tmpkys.pay_sheet_id
                                   AND dh.timecard_header_id = tmpkys.timecard_header_id
                        INNER JOIN
                            CapsPay.Eo_Eor_Employee_Address emp_addr
                                ON dh.eor_employee_address_res_id = emp_addr.Eor_Employee_Address_Id
                                   AND emp_addr.Is_Deleted = 0
                        INNER JOIN
                            CapsPay.Hg_Schedule_Occupation  hgScheduleOcc
                                ON tmpkys.schedule_occupation_id = hgScheduleOcc.Schedule_Occupation_Id
                                   AND hgScheduleOcc.Is_Deleted = 0
                        LEFT JOIN
                            CapsPay.Sys_Security_User       ss_user
                                ON ss_user.Security_User_Id = @P_User_Id
                                   AND ss_user.Is_Deleted = 0
                        LEFT JOIN
                            CapsPay.Eo_Eor_Employee         eor_emp
                                ON dh.eor_employee_id = eor_emp.Eor_Employee_Id
                                   AND eor_emp.Is_Deleted = 0
                        LEFT JOIN
                            CapsPay.Eo_Eor_Employee_Master  emp_m
                                ON emp_m.Eor_Employee_Master_Id = eor_emp.Eor_Employee_Master_Id
                                   AND emp_m.Is_Deleted = 0;




        INSERT INTO #tfinal2
            (
                cfname,
                clname,
                empemail,
                cminitial,
                cssn,
                cbirthdate,
                caddr1,
                caddr2,
                ccity,
                cstate,
                czip,
                ccompany,
                cperftype,
                cperfdesc,
                cjobname,
                workdays,
                nunits,
                ndays,
                npaid,
                -- cf001col,
                nf001amt,
                is_negative,
                am_creportuser,
                am_ccompany,
                am_ctitle,
                paramstr,
                fringe_rate,
                batch_id,
                invoice_num
            )
                    SELECT  DISTINCT
                            tw.cfname,
                            tw.clname,
                            tw.empemail,
                            tw.cminitial,
                            tw.cssn,
                            tw.cbirthdate,
                            tw.caddr1,
                            tw.caddr2,
                            tw.ccity,
                            tw.cstate,
                            tw.czip,
                            tw.ccompany,
                            tw.occ_code,
                            tw.occ_description,
                            tw.cjobname,
                            CONCAT(MIN(td.work_start_date), '-', MAX(td.work_end_date)) AS workdays,
                            SUM(td.hoursworked)                                         hrs,
                            COUNT(td.workddays)                                         cnt,
                            SUM(td.wages)                                               wages,
                            --  tf.fring_sub_type                  AS cF001col,
                            tf.fringe_amount                                            AS nF001amt,
                            tw.is_negative,
                            am_creportuser,
                            am_ccompany,
                            am_ctitle,
                            paramstr,
                            tf.fringe_rate,
                            td.batch_id,
                            td.invoice_num
                    FROM
                            #tworking       tw
                        INNER JOIN
                            #tmpgross_final td
                                ON tw.pay_sheet_id = td.pay_sheet_id
                                   AND tw.Schedule_Occupation_Id = td.schedule_occupation_id
                                   AND tw.is_negative = td.is_negative
                        INNER JOIN
                            #tmpfringe      tf
                                ON td.pay_sheet_id = tf.pay_sheet_id
                                   AND td.schedule_occupation_id = tf.schedule_occupation_id
                                   AND td.timecard_day_id = tf.Timecard_Day_Id
                                   AND td.is_negative = tf.is_negative
                    GROUP BY
                            tw.cfname,
                            tw.clname,
                            tw.empemail,
                            tw.cminitial,
                            tw.cssn,
                            tw.cbirthdate,
                            tw.caddr1,
                            tw.caddr2,
                            tw.ccity,
                            tw.cstate,
                            tw.czip,
                            tw.ccompany,
                            tw.occ_code,
                            tw.occ_description,
                            tw.cjobname,
                            -- tf.fring_sub_type                  ,
                            tf.fringe_amount,
                            tw.is_negative,
                            am_creportuser,
                            am_ccompany,
                            am_ctitle,
                            paramstr,
                            tf.fringe_rate,
                            td.batch_id,
                            td.invoice_num;




        --  ------	final, sorted resultset	
        SELECT
            cfname,
            clname,
            ISNULL(empemail, '') AS empemail,
            cminitial,
            cssn,
            cbirthdate,
            caddr1,
            caddr2,
            ccity,
            cstate,
            czip,
            ccompany,
            cperftype,
            cperfdesc,
            cjobname,
            workdays,
            nunits,
            ndays,
            npaid,
            --  ncf001col,
            nf001amt,
            am_creportuser,
            am_ccompany,
            am_ctitle,
            paramstr,
            fringe_rate,
            batch_id,
            invoice_num
        FROM
            #tfinal2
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
            is_negative DESC;

  ----------------------------------------------------------------------------------------------------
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
    END;



