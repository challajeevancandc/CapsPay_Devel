DECLARE @ssn VARCHAR(10);
/*
rp_state_wages_not_equal_to_federal_wages.sql
State Wages Not Equal to Federal Wages
*/
BEGIN

    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;



    DECLARE @tc_taxable_wages TABLE
        (
            eor_employee_id                 INT,
            pay_sheet_id                    BIGINT,
            work_state                      VARCHAR(2),
            work_country                    VARCHAR(25),
            tc_taxable_wages                DECIMAL(38, 6),
            paysheet_taxable_wages          DECIMAL(18, 2),
            paysheet_percentage_wages       DECIMAL(12, 8),
            federal_liability_taxable_wages DECIMAL(16, 2),
            state_liability_taxable_wages   DECIMAL(16, 2)
        );

    DECLARE @pretax_calculations TABLE
        (
            eor_employee_id                 INT,
            pay_sheet_id                    BIGINT,
            work_state                      VARCHAR(2),
            work_country                    VARCHAR(25),
            tc_taxable_wages                DECIMAL(38, 6),
            paysheet_taxable_wages          DECIMAL(18, 2),
            paysheet_percentage_wages       DECIMAL(12, 8),
            federal_liability_taxable_wages DECIMAL(16, 2),
            state_liability_taxable_wages   DECIMAL(16, 2),
            k401_amount                     DECIMAL(38, 2),
            s125_amount                     DECIMAL(38, 2),
            k401_allocation                 DECIMAL(38, 6),
            s125_allocation                 DECIMAL(38, 6)
        );

    DECLARE @prorated_pretax TABLE
        (
            Eor_Employee_Id        INT,
            pay_sheet_id           BIGINT,
            work_state             VARCHAR(2),
            work_country           VARCHAR(25),
            timecard_taxable_wages DECIMAL(38, 6),
            k401_allocation        DECIMAL(38, 6),
            s125_allocation        DECIMAL(38, 6)
        );

    DECLARE @tempstate TABLE
        (
            corp_code       VARCHAR(8),
            last_name       VARCHAR(50),
            first_name      VARCHAR(50),
            ssn             VARCHAR(10),
            employee_type   VARCHAR(5),
            citizen_status  VARCHAR(2),
            eor_employee_Id INT,
            pay_sheet_id    BIGINT,
            state_amount    DECIMAL(38, 2)
        );

    DECLARE @tempfed TABLE
        (
            Eor_Employee_id INT,
            pay_sheet_id    BIGINT,
            fed_amount      DECIMAL(38, 2)
        );


    DECLARE @temp401k TABLE
        (
            Eor_Employee_id INT,
            pay_sheet_id    BIGINT,
            amount          DECIMAL(38, 2)
        );

    DECLARE @401kagg TABLE
        (
            Eor_Employee_Id INT,
            pay_sheet_id    BIGINT,
            amount          DECIMAL(38, 2)
        );


    DECLARE @s125agg TABLE
        (
            Eor_Employee_Id INT,
            pay_sheet_id    BIGINT,
            amount          DECIMAL(38, 2)
        );
    DECLARE @s125 TABLE
        (
            Eor_Employee_Id INT,
            Pay_Sheet_Id    BIGINT,
            amount          DECIMAL(38, 2)
        );

    DECLARE @ee_res_list TABLE
        (
            Corp_Code       VARCHAR(8),
            last_name       VARCHAR(50),
            first_name      VARCHAR(50),
            masked_ssn      VARCHAR(11),
            ssn             VARCHAR(10),
            Employee_Type   VARCHAR(5),
            Citizen_Status  VARCHAR(2),
            eor_employee_id INT,
            state           VARCHAR(2),
            country         VARCHAR(2)
        );

    DECLARE @canada_taxable_wages TABLE
        (
            eor_employee_id        INT,
            pay_sheet_id           BIGINT,
            country                VARCHAR(25),
            canadian_taxable_wages DECIMAL(38, 6)
        );


    DECLARE @tfinal TABLE
        (
            Eor_Employee_Id                       INT,
            pay_sheet_id                          BIGINT,
            EOR                                   VARCHAR(8),
            Last_Name                             VARCHAR(50),
            First_Name                            VARCHAR(50),
            masked_SSN                            VARCHAR(11),
            ssn                                   VARCHAR(10),
            resident_state                        VARCHAR(2),
            resident_country                      VARCHAR(2),
            Employee_Type                         VARCHAR(5),
            Citizen_Status                        VARCHAR(2),
            State_Wages                           DECIMAL(38, 2),
            Fed_Wages                             DECIMAL(38, 2),
            k401                                  DECIMAL(38, 2),
            S125                                  DECIMAL(38, 2),
            Fed_Wages_401K_S125                   DECIMAL(38, 2),
            State_Wages_minus_Fed_Wages_401K_S125 DECIMAL(38, 2),
            Canadian_Taxable_Wages                DECIMAL(38, 6),
            work_state                            CHAR(15),
            work_country                          CHAR(25),
            timecard_taxable_wages                DECIMAL(18, 2),
            k401_allocation                       DECIMAL(18, 2),
            s125_allocation                       DECIMAL(18, 2),
            Is_Timecard_Data                      SMALLINT,
            Work_State_Count                      INT
        );

    DECLARE @tdetails TABLE
        (
            eor_employee_id                       INT,
            pay_sheet_id                          BIGINT,
            State_Wages                           DECIMAL(38, 2),
            Fed_Wages                             DECIMAL(38, 2),
            k401                                  DECIMAL(38, 2),
            s125                                  DECIMAL(8, 2),
            Fed_Wages_401K_S125                   DECIMAL(38, 2),
            State_Wages_minus_Fed_Wages_401K_S125 DECIMAL(38, 2),
            Canadian_Taxable_Wages                DECIMAL(38, 6),
            work_state_count                      INT
        );

    DECLARE @tlist TABLE
        (
            eor_employee_id INT
        );

    INSERT INTO @tempstate
        (
            corp_code,
            last_name,
            first_name,
            ssn,
            employee_type,
            citizen_status,
            eor_employee_Id,
            pay_sheet_id,
            state_amount
        )
                SELECT
                        Aa_Eor.Corp_Code,
                        mast.Last_Name,
                        mast.First_Name,
                        mast.SSN,
                        empType.Employee_Type,
                        mast.Citizen_Status,
                        ps.Eor_Employee_Id,
                        ps.Pay_Sheet_Id,
                        SUM(pstax.Amount_Calculated_On) AS state_amount
                FROM
                        CapsPay.Pr_Invoice_Group       prgroup
                    INNER JOIN
                        CapsPay.Ps_Pay_Sheet           ps
                            ON prgroup.Invoice_Group_Id = ps.Invoice_Group_Id
                               AND ps.Is_Deleted = 0
                               AND
                                   (
                                       ps.Ssn = @ssn
                                       OR @ssn IS NULL
                                   )
                               AND prgroup.Is_Deleted = 0
                               AND prgroup.Is_Error = 0
                               AND prgroup.Is_Sent_To_Accounting = 1
                    INNER JOIN
                        CapsPay.Tc_Timecard_Header     tched
                            ON ps.Pay_Sheet_Id = tched.Pay_Sheet_Id
                               AND tched.Is_Deleted = 0
                    INNER JOIN
                        CapsPay.Ps_Eor_Tax             pstax
                            ON tched.Timecard_Header_Id = pstax.Timecard_Header_Id
                               AND pstax.Is_Deleted = 0
                    INNER JOIN
                        CapsPay.Eo_Eor_Employee        eor
                            ON ps.Eor_Employee_Id = eor.Eor_Employee_Id
                    INNER JOIN
                        CapsPay.Pr_Tax_Type            ptype
                            ON pstax.Tax_Type_Id = ptype.Tax_Type_Id
                    INNER JOIN
                        CapsPay.Aa_Eor
                            ON prgroup.Eor_Id = Aa_Eor.Eor_Id
                    INNER JOIN
                        CapsPay.Eo_Eor_Employee_Master mast
                            ON eor.Eor_Employee_Master_Id = mast.Eor_Employee_Master_Id
                    INNER JOIN
                        CapsPay.Aa_Employee_Type       empType
                            ON eor.Employee_Type_Id = empType.Employee_Type_Id
                WHERE
                        YEAR(prgroup.Pay_Date) = DATEPART(YYYY, DATEADD(WEEK, -2, GETDATE()))
                        AND ptype.Tax_Type LIKE '%-SIT-%'
                        AND
                            (
                                ps.Ssn = @ssn
                                OR @ssn IS NULL
                            )
                GROUP BY
                        Aa_Eor.Corp_Code,
                        mast.Last_Name,
                        mast.First_Name,
                        mast.SSN,
                        empType.Employee_Type,
                        mast.Citizen_Status,
                        ps.Pay_Sheet_Id,
                        ps.Eor_Employee_Id;

    INSERT INTO @tempfed
        (
            Eor_Employee_id,
            pay_sheet_id,
            fed_amount
        )
                SELECT
                        ps.Eor_Employee_Id,
                        ps.Pay_Sheet_Id,
                        SUM(pstax.Amount_Calculated_On) fed_amount
                FROM
                        CapsPay.Pr_Invoice_Group       prgroup
                    INNER JOIN
                        CapsPay.Ps_Pay_Sheet           ps
                            ON prgroup.Invoice_Group_Id = ps.Invoice_Group_Id
                               AND ps.Is_Deleted = 0
                               AND
                                   (
                                       ps.Ssn = @ssn
                                       OR @ssn IS NULL
                                   )
                               AND prgroup.Is_Deleted = 0
                               AND prgroup.Is_Error = 0
                               AND prgroup.Is_Sent_To_Accounting = 1
                    INNER JOIN
                        CapsPay.Tc_Timecard_Header     tched
                            ON ps.Pay_Sheet_Id = tched.Pay_Sheet_Id
                               AND tched.Is_Deleted = 0
                    INNER JOIN
                        CapsPay.Ps_Eor_Tax             pstax
                            ON tched.Timecard_Header_Id = pstax.Timecard_Header_Id
                               AND pstax.Is_Deleted = 0
                    INNER JOIN
                        CapsPay.Eo_Eor_Employee        eor
                            ON ps.Eor_Employee_Id = eor.Eor_Employee_Id
                    INNER JOIN
                        CapsPay.Pr_Tax_Type            ptype
                            ON pstax.Tax_Type_Id = ptype.Tax_Type_Id
                    INNER JOIN
                        CapsPay.Aa_Eor
                            ON prgroup.Eor_Id = Aa_Eor.Eor_Id
                    INNER JOIN
                        CapsPay.Eo_Eor_Employee_Master mast
                            ON eor.Eor_Employee_Master_Id = mast.Eor_Employee_Master_Id
                    INNER JOIN
                        CapsPay.Aa_Employee_Type       empType
                            ON eor.Employee_Type_Id = empType.Employee_Type_Id
                WHERE
                        YEAR(prgroup.Pay_Date) = DATEPART(YYYY, DATEADD(WEEK, -2, GETDATE()))
                        AND ptype.Tax_Type LIKE '%-FIT-%'
                        AND
                            (
                                ps.Ssn = @ssn
                                OR @ssn IS NULL
                            )
                GROUP BY
                        ps.Eor_Employee_Id,
                        ps.Pay_Sheet_Id;

    --CREATE NONCLUSTERED INDEX [IX_employee_id]
    --ON @tempfed ([Eor_Employee_id],[fed_amount])
    INSERT INTO @temp401k
        (
            Eor_Employee_id,
            pay_sheet_id,
            amount
        )
                SELECT
                    Eor_Employee_Id,
                    Pay_Sheet_Id,
                    SUM(ISNULL(Amount, 0)) amount
                FROM
                    (
                        SELECT
                                Aa_Eor.Eor_Id,
                                ps.Eor_Employee_Id,
                                ps.Invoice_Group_Id,
                                ps.Pay_Sheet_Id,
                                ded.*
                        FROM
                                CapsPay.Pr_Invoice_Group       prgroup
                            INNER JOIN
                                CapsPay.Ps_Pay_Sheet           ps
                                    ON prgroup.Invoice_Group_Id = ps.Invoice_Group_Id
                                       AND ps.Is_Deleted = 0
                                       AND
                                           (
                                               ps.Ssn = @ssn
                                               OR @ssn IS NULL
                                           )
                                       AND prgroup.Is_Deleted = 0
                                       AND prgroup.Is_Error = 0
                                       AND prgroup.Is_Sent_To_Accounting = 1
                            INNER JOIN
                                CapsPay.Tc_Timecard_Header     tched
                                    ON ps.Pay_Sheet_Id = tched.Pay_Sheet_Id
                                       AND tched.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Tc_Timecard_Deduction  ded
                                    ON tched.Timecard_Header_Id = ded.Timecard_Header_Id
                                       AND ded.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Pr_Deduction_Type      dt
                                    ON ded.Deduction_Type_Id = dt.Deduction_Type_Id
                                       AND dt.Is_Deleted = 0
                                       AND dt.Description LIKE '%401%'
                                       AND dt.Description NOT LIKE '%LOAN%'
                            INNER JOIN
                                CapsPay.Eo_Eor_Employee        eor
                                    ON ps.Eor_Employee_Id = eor.Eor_Employee_Id
                            INNER JOIN
                                CapsPay.Aa_Eor
                                    ON prgroup.Eor_Id = Aa_Eor.Eor_Id
                            INNER JOIN
                                CapsPay.Eo_Eor_Employee_Master mast
                                    ON eor.Eor_Employee_Master_Id = mast.Eor_Employee_Master_Id
                            INNER JOIN
                                CapsPay.Aa_Employee_Type       empType
                                    ON eor.Employee_Type_Id = empType.Employee_Type_Id
                        WHERE
                                YEAR(prgroup.Pay_Date) = DATEPART(YYYY, DATEADD(WEEK, -2, GETDATE()))
                                AND
                                    (
                                        ps.Ssn = @ssn
                                        OR @ssn IS NULL
                                    )
                    ) details
                GROUP BY
                    Eor_Employee_Id,
                    Pay_Sheet_Id;

    INSERT INTO @s125
        (
            Eor_Employee_Id,
            Pay_Sheet_Id,
            amount
        )
                SELECT
                        ps.Eor_Employee_Id,
                        ps.Pay_Sheet_Id,
                        SUM(ISNULL(ded.Amount, 0)) amount
                FROM
                        CapsPay.Pr_Invoice_Group       prgroup
                    INNER JOIN
                        CapsPay.Ps_Pay_Sheet           ps
                            ON prgroup.Invoice_Group_Id = ps.Invoice_Group_Id
                               AND ps.Is_Deleted = 0
                               AND
                                   (
                                       ps.Ssn = @ssn
                                       OR @ssn IS NULL
                                   )
                               AND prgroup.Is_Deleted = 0
                               AND prgroup.Is_Error = 0
                               AND prgroup.Is_Sent_To_Accounting = 1
                    INNER JOIN
                        CapsPay.Tc_Timecard_Header     tched
                            ON ps.Pay_Sheet_Id = tched.Pay_Sheet_Id
                               AND tched.Is_Deleted = 0
                    INNER JOIN
                        CapsPay.Tc_Timecard_Deduction  ded
                            ON tched.Timecard_Header_Id = ded.Timecard_Header_Id
                               AND ded.Is_Deleted = 0
                    INNER JOIN
                        CapsPay.Pr_Deduction_Type      dt
                            ON ded.Deduction_Type_Id = dt.Deduction_Type_Id
                               AND dt.Is_Deleted = 0
                               AND dt.Description NOT LIKE '%401%'
                               AND dt.Description NOT LIKE '%LOAN%'
                    INNER JOIN
                        CapsPay.Pr_Deduction_Class     dcla
                            ON dt.Deduction_Class_Id = dcla.Deduction_Class_Id
                               AND dcla.Is_Deleted = 0
                               AND ISNULL(dcla.Symmetry_Tax_Id, 0) > 0
                    INNER JOIN
                        CapsPay.Eo_Eor_Employee        eor
                            ON ps.Eor_Employee_Id = eor.Eor_Employee_Id
                    INNER JOIN
                        CapsPay.Aa_Eor
                            ON prgroup.Eor_Id = Aa_Eor.Eor_Id
                    INNER JOIN
                        CapsPay.Eo_Eor_Employee_Master mast
                            ON eor.Eor_Employee_Master_Id = mast.Eor_Employee_Master_Id
                    INNER JOIN
                        CapsPay.Aa_Employee_Type       empType
                            ON eor.Employee_Type_Id = empType.Employee_Type_Id
                WHERE
                        YEAR(prgroup.Pay_Date) = DATEPART(YYYY, DATEADD(WEEK, -2, GETDATE()))
                        AND
                            (
                                ps.Ssn = @ssn
                                OR @ssn IS NULL
                            )
                GROUP BY
                        ps.Eor_Employee_Id,
                        ps.Pay_Sheet_Id;


    INSERT INTO @ee_res_list
        (
            Corp_Code,
            last_name,
            first_name,
            masked_ssn,
            ssn,
            Employee_Type,
            Citizen_Status,
            eor_employee_id,
            state,
            country
        )
                SELECT  DISTINCT
                        Aa_Eor.Corp_Code,
                        eem.Last_Name,
                        eem.First_Name,
                        CONCAT('xxx-xx-', SUBSTRING(eem.SSN, 6, 4)) AS masked_ssn,
                        eem.SSN,
                        et.Employee_Type,
                        eem.Citizen_Status,
                        ee_list.eor_employee_Id,
                        ea.State,
                        ea.Country
                FROM
                        (
                            SELECT
                                eor_employee_Id
                            FROM
                                @tempstate
                            UNION ALL
                            SELECT
                                Eor_Employee_id
                            FROM
                                @tempfed
                            GROUP BY
                                Eor_Employee_id
                        )                               ee_list
                    JOIN
                        CapsPay.Eo_Eor_Employee_Address ea
                            ON ee_list.eor_employee_Id = ea.Eor_Employee_Id
                               AND ea.Is_Deleted = 0
                               AND ea.Addr_Type = 'P'
                               AND ea.Is_Latest = 1
                    JOIN
                        CapsPay.Eo_Eor_Employee         ee
                            ON ea.Eor_Employee_Id = ee.Eor_Employee_Id
                               AND ee.Is_Deleted = 0
                    JOIN
                        CapsPay.Eo_Eor_Employee_Master  eem
                            ON ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id
                               AND eem.Is_Deleted = 0
                    JOIN
                        CapsPay.Aa_Eor
                            ON ee.Eor_Id = Aa_Eor.Eor_Id
                               AND Aa_Eor.Is_Deleted = 0
                    JOIN
                        CapsPay.Aa_Employee_Type        et
                            ON ee.Employee_Type_Id = et.Employee_Type_Id
                               AND et.Is_Deleted = 0
                               AND
                                   (
                                       @ssn IS NULL
                                       OR eem.SSN = @ssn
                                   );


    /* timecard taxable wages */

    INSERT INTO @tc_taxable_wages
        (
            eor_employee_id,
            pay_sheet_id,
            work_state,
            work_country,
            tc_taxable_wages,
            paysheet_taxable_wages,
            paysheet_percentage_wages,
            federal_liability_taxable_wages,
            state_liability_taxable_wages
        )
                SELECT
                    Eor_Employee_Id,
                    Pay_Sheet_Id,
                    work_state,
                    work_country,
                    SUM(G_Gross)               AS tc_taxable_wages,
                    CONVERT(DECIMAL(18, 2), 0) AS paysheet_taxable_wages,
                    CONVERT(DECIMAL(12, 8), 0) AS paysheet_percentage_wages,
                    CONVERT(DECIMAL(16, 2), 0) AS federal_liability_taxable_wages,
                    CONVERT(DECIMAL(16, 2), 0) AS state_liability_taxable_wages
                FROM
                    (
                        SELECT
                                ig.Pay_Date,
                                ba.Batch_Id,
                                cli.Client_Parent_Id,
                                cli.Client_Id,
                                cli.Am_Customer_Num          AS [Customer @],
                                cli.Client_Name,
                                ct.Client_Type,
                                ul.Union_Id,
                                tch.Rate_Units,
                                tcg.Work_Start_Date,
                                tcg.Work_End_Date,
                                tcg.G_Hours,
                                CASE
                                    WHEN tcg.Work_Start_Date != tcg.Work_End_Date
                                         AND tcg.G_Hours = 1
                                         AND
                                             (
                                                 pt.Is_Regular_Pay = 1
                                                 OR pt.Is_Overtime_Pay = 1
                                             )
                                        THEN
                                (DATEDIFF(d, tcg.Work_Start_Date, tcg.Work_End_Date) + 1) * 8
                                    WHEN tcg.Work_Start_Date = tcg.Work_End_Date
                                         AND tch.Rate_Units = 'W'
                                         AND tcg.G_Hours = 1
                                         AND (pt.Is_Regular_Pay = 1)
                                        THEN
                                        8
                                    WHEN tcg.Work_Start_Date = tcg.Work_End_Date
                                         AND tch.Rate_Units = 'D'
                                         AND tcg.G_Hours = 1
                                         AND (pt.Is_Regular_Pay = 1)
                                        THEN
                                        8
                                    ELSE
                                        tcg.G_Hours
                                END                          AS hours_worked,
                                tcg.Actual_Work_Hours,
                                tcg.is_worked_hours,
                                tcg.G_Gross,
                                pt.Pay_Type,
                                pt.Description,
                                pt.Is_Regular_Pay,
                                tcg.Is_Taxable,
                                pt.Is_Overtime_Pay,
                                pt.Is_Vacation,
                                ps.Last_Name,
                                ps.Ssn,
                                tch.Eor_Employee_Id,
                                ISNULL(sloc.[Loc_State], '') AS work_state,
                                ISNULL(sloc.Country, '')     AS work_country,
                                ps.Pay_Sheet_Id,
                                'tc_timecard_gross'          AS source
                        FROM
                                CapsPay.Pr_Invoice_Group   ig (NOLOCK)
                            JOIN
                                CapsPay.Pr_Invoice         inv (NOLOCK)
                                    ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
                                       AND ig.Is_Deleted = 0
                                       AND inv.Is_Deleted = 0
                                       AND ig.Is_Sent_To_Accounting = 1
                                       AND YEAR(ig.Pay_Date) = DATEPART(YYYY, DATEADD(WEEK, -2, GETDATE()))
                            JOIN
                                CapsPay.Ps_Pay_Sheet       ps (NOLOCK)
                                    ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                                       AND ps.Is_Deleted = 0
                                       AND
                                           (
                                               ps.Ssn = @ssn
                                               OR @ssn IS NULL
                                           )
                            JOIN
                                CapsPay.Tc_Timecard_Header tch (NOLOCK)
                                    ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                       AND tch.Is_Deleted = 0
                            JOIN
                                CapsPay.Tc_Timecard_Gross  tcg (NOLOCK)
                                    ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                       AND tcg.Is_Deleted = 0
                                       AND tcg.Is_Taxable = 1
                            JOIN
                                CapsPay.Pr_Pay_Type        pt (NOLOCK)
                                    ON tcg.Pay_Type_Id = pt.Pay_Type_Id
                                       AND pt.Is_Deleted = 0
                            JOIN
                                CapsPay.Ax_Union_Local     ul (NOLOCK)
                                    ON tcg.Union_Local_Id = ul.Union_Local_Id
                                       AND ul.Is_Deleted = 0
                            JOIN
                                CapsPay.Pa_Batch           ba (NOLOCK)
                                    ON tch.Batch_Id = ba.Batch_Id
                                       AND ba.Is_Deleted = 0
                            JOIN
                                CapsPay.Cl_Project         proj (NOLOCK)
                                    ON ba.Project_Id = proj.Project_Id
                                       AND proj.Is_Deleted = 0
                            JOIN
                                CapsPay.Cl_Client          cli (NOLOCK)
                                    ON proj.Client_Id = cli.Client_Id
                                       AND cli.Is_Deleted = 0
                            JOIN
                                CapsPay.Cl_Client_Type     ct (NOLOCK)
                                    ON cli.Client_Type_Id = ct.Client_Type_Id
                            JOIN
                                CapsPay.Su_Location        sloc (NOLOCK)
                                    ON tcg.Location_Id = sloc.Location_Id
                                       AND sloc.Is_Deleted = 0
                        UNION ALL
                        SELECT
                                ig.Pay_Date,
                                ba.Batch_Id,
                                cli.Client_Parent_Id,
                                cli.Client_Id,
                                cli.Am_Customer_Num          AS [Customer @],
                                cli.Client_Name,
                                ct.Client_Type,
                                ul.Union_Id,
                                tch.Rate_Units,
                                tce.Expense_Date,
                                tce.Expense_Date,
                                tce.Expense_Quantity,
                                0                            AS hours_worked,
                                0                            AS Actual_Work_Hours,
                                0                            AS is_worked_hours,
                                tce.Expense_Amount,
                                pt.Pay_Type,
                                pt.Description,
                                pt.Is_Regular_Pay,
                                tce.Is_Taxable,
                                pt.Is_Overtime_Pay,
                                pt.Is_Vacation,
                                ps.Last_Name,
                                ps.Ssn,
                                tch.Eor_Employee_Id,
                                ISNULL(sloc.[Loc_State], '') AS work_state,
                                ISNULL(sloc.Country, '')     AS work_country,
                                ps.Pay_Sheet_Id,
                                'tc_expense'                 AS source
                        FROM
                                CapsPay.Pr_Invoice_Group       ig (NOLOCK)
                            JOIN
                                CapsPay.Pr_Invoice             inv (NOLOCK)
                                    ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
                                       AND ig.Is_Deleted = 0
                                       AND inv.Is_Deleted = 0
                                       AND ig.Is_Sent_To_Accounting = 1
                                       AND YEAR(ig.Pay_Date) = DATEPART(YYYY, DATEADD(WEEK, -2, GETDATE()))
                            JOIN
                                CapsPay.Ps_Pay_Sheet           ps (NOLOCK)
                                    ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                                       AND ps.Is_Deleted = 0
                                       AND
                                           (
                                               ps.Ssn = @ssn
                                               OR @ssn IS NULL
                                           )
                            JOIN
                                CapsPay.Tc_Timecard_Header     tch (NOLOCK)
                                    ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                       AND tch.Is_Deleted = 0
                            JOIN
                                CapsPay.Tc_Expense             tce (NOLOCK)
                                    ON tce.Timecard_Header_Id = tch.Timecard_Header_Id
                                       AND tce.Is_Deleted = 0
                                       AND tce.Is_Taxable = 1
                            JOIN
                                CapsPay.Pr_Pay_Type            pt (NOLOCK)
                                    ON tce.Pay_Type_Id = pt.Pay_Type_Id
                                       AND pt.Is_Deleted = 0
                            JOIN
                                CapsPay.Hg_Schedule_Occupation hsco (NOLOCK)
                                    ON tce.Schedule_Occupation_Id = hsco.Schedule_Occupation_Id
                                       AND hsco.Is_Deleted = 0
                            JOIN
                                CapsPay.Hg_Schedule            sch (NOLOCK)
                                    ON hsco.Schedule_Id = sch.Schedule_Id
                                       AND sch.Is_Deleted = 0
                            JOIN
                                CapsPay.Hg_Union_Contract      ucon (NOLOCK)
                                    ON sch.Union_Contract_Id = ucon.Union_Contract_Id
                                       AND ucon.Is_Deleted = 0
                            JOIN
                                CapsPay.Ax_Union_Local         ul (NOLOCK)
                                    ON ucon.Union_Local_Id = ul.Union_Local_Id
                                       AND ul.Is_Deleted = 0
                            JOIN
                                CapsPay.Pa_Batch               ba (NOLOCK)
                                    ON tch.Batch_Id = ba.Batch_Id
                                       AND ba.Is_Deleted = 0
                            JOIN
                                CapsPay.Cl_Project             proj (NOLOCK)
                                    ON ba.Project_Id = proj.Project_Id
                                       AND proj.Is_Deleted = 0
                            JOIN
                                CapsPay.Cl_Client              cli (NOLOCK)
                                    ON proj.Client_Id = cli.Client_Id
                                       AND cli.Is_Deleted = 0
                            JOIN
                                CapsPay.Cl_Client_Type         ct (NOLOCK)
                                    ON cli.Client_Type_Id = ct.Client_Type_Id
                            JOIN
                                CapsPay.Su_Location            sloc (NOLOCK)
                                    ON tce.Location_Id = sloc.Location_Id
                                       AND sloc.Is_Deleted = 0
                        WHERE
                                (
                                    ps.Ssn = @ssn
                                    OR @ssn IS NULL
                                )
                        UNION ALL
                        SELECT
                                ig.Pay_Date,
                                ba.Batch_Id,
                                cli.Client_Parent_Id,
                                cli.Client_Id,
                                cli.Am_Customer_Num          AS [Customer @],
                                cli.Client_Name,
                                ct.Client_Type,
                                ul.Union_Id,
                                tch.Rate_Units,
                                tco.Other_Pay_Date,
                                tco.Other_Pay_Date,
                                tco.Other_Pay_Quantity,
                                tco.Other_Pay_Quantity       AS hours_worked,
                                0                            AS Actual_Work_Hours,
                                0                            AS is_worked_hours,
                                tco.Other_Pay_Total_Gross,
                                pt.Pay_Type,
                                pt.Description,
                                pt.Is_Regular_Pay,
                                tco.Is_Taxable,
                                pt.Is_Overtime_Pay,
                                pt.Is_Vacation,
                                ps.Last_Name,
                                ps.Ssn,
                                tch.Eor_Employee_Id,
                                ISNULL(sloc.[Loc_State], '') AS work_state,
                                ISNULL(sloc.Country, '')     AS work_country,
                                ps.Pay_Sheet_Id,
                                'tc_other_pay'               AS source
                        FROM
                                CapsPay.Pr_Invoice_Group       ig (NOLOCK)
                            JOIN
                                CapsPay.Pr_Invoice             inv (NOLOCK)
                                    ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
                                       AND ig.Is_Deleted = 0
                                       AND inv.Is_Deleted = 0
                                       AND ig.Is_Sent_To_Accounting = 1
                                       AND YEAR(ig.Pay_Date) = DATEPART(YYYY, DATEADD(WEEK, -2, GETDATE()))
                            JOIN
                                CapsPay.Ps_Pay_Sheet           ps (NOLOCK)
                                    ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                                       AND ps.Is_Deleted = 0
                                       AND
                                           (
                                               ps.Ssn = @ssn
                                               OR @ssn IS NULL
                                           )
                            JOIN
                                CapsPay.Tc_Timecard_Header     tch (NOLOCK)
                                    ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                       AND tch.Is_Deleted = 0
                            JOIN
                                CapsPay.Tc_Other_Pay           tco (NOLOCK)
                                    ON tco.Timecard_Header_Id = tch.Timecard_Header_Id
                                       AND tco.Is_Deleted = 0
                                       AND tco.Is_Taxable = 1
                            JOIN
                                CapsPay.Pr_Pay_Type            pt (NOLOCK)
                                    ON tco.Pay_Type_Id = pt.Pay_Type_Id
                                       AND pt.Is_Deleted = 0
                            JOIN
                                CapsPay.Hg_Schedule_Occupation hsco (NOLOCK)
                                    ON tco.Schedule_Occupation_Id = hsco.Schedule_Occupation_Id
                                       AND hsco.Is_Deleted = 0
                            JOIN
                                CapsPay.Hg_Schedule            sch (NOLOCK)
                                    ON hsco.Schedule_Id = sch.Schedule_Id
                                       AND sch.Is_Deleted = 0
                            JOIN
                                CapsPay.Hg_Union_Contract      ucon (NOLOCK)
                                    ON sch.Union_Contract_Id = ucon.Union_Contract_Id
                                       AND ucon.Is_Deleted = 0
                            JOIN
                                CapsPay.Ax_Union_Local         ul (NOLOCK)
                                    ON ucon.Union_Local_Id = ul.Union_Local_Id
                                       AND ul.Is_Deleted = 0
                            JOIN
                                CapsPay.Pa_Batch               ba (NOLOCK)
                                    ON tch.Batch_Id = ba.Batch_Id
                                       AND ba.Is_Deleted = 0
                            JOIN
                                CapsPay.Cl_Project             proj (NOLOCK)
                                    ON ba.Project_Id = proj.Project_Id
                                       AND proj.Is_Deleted = 0
                            JOIN
                                CapsPay.Cl_Client              cli (NOLOCK)
                                    ON proj.Client_Id = cli.Client_Id
                                       AND cli.Is_Deleted = 0
                            JOIN
                                CapsPay.Cl_Client_Type         ct (NOLOCK)
                                    ON cli.Client_Type_Id = ct.Client_Type_Id
                            JOIN
                                CapsPay.Su_Location            sloc (NOLOCK)
                                    ON tch.Location_Id = sloc.Location_Id
                                       AND sloc.Is_Deleted = 0
                        WHERE
                                (
                                    ps.Ssn = @ssn
                                    OR @ssn IS NULL
                                )
                    ) details
                GROUP BY
                    Eor_Employee_Id,
                    Pay_Sheet_Id,
                    work_state,
                    work_country;

    UPDATE
            w
    SET
            w.paysheet_taxable_wages = agg.paysheet_taxable_wages
    FROM
            @tc_taxable_wages w
        JOIN
            (
                SELECT
                    pay_sheet_id,
                    SUM(ISNULL(tc_taxable_wages, 0)) paysheet_taxable_wages
                FROM
                    @tc_taxable_wages w
                GROUP BY
                    pay_sheet_id
            )                 agg
                ON w.pay_sheet_id = agg.pay_sheet_id;

    UPDATE
        w
    SET
        paysheet_percentage_wages = CASE
                                        WHEN paysheet_taxable_wages = 0
                                            THEN
                                            0
                                        ELSE
                                            tc_taxable_wages / paysheet_taxable_wages
                                    END
    FROM
        @tc_taxable_wages w;


    /* canada / canadian taxable wages */
    INSERT INTO @canada_taxable_wages
        (
            eor_employee_id,
            pay_sheet_id,
            country,
            canadian_taxable_wages
        )
                SELECT
                    Eor_Employee_Id,
                    details.Pay_Sheet_Id,
                    Country,
                    SUM(G_Gross) AS canadian_taxable_wages
                FROM
                    (
                        SELECT
                                ig.Pay_Date,
                                ba.Batch_Id,
                                cli.Client_Parent_Id,
                                cli.Client_Id,
                                cli.Am_Customer_Num AS [Customer @],
                                cli.Client_Name,
                                ct.Client_Type,
                                ul.Union_Id,
                                tch.Rate_Units,
                                tcg.Work_Start_Date,
                                tcg.Work_End_Date,
                                tcg.G_Hours,
                                CASE
                                    WHEN tcg.Work_Start_Date != tcg.Work_End_Date
                                         AND tcg.G_Hours = 1
                                         AND
                                             (
                                                 pt.Is_Regular_Pay = 1
                                                 OR pt.Is_Overtime_Pay = 1
                                             )
                                        THEN
                                (DATEDIFF(d, tcg.Work_Start_Date, tcg.Work_End_Date) + 1) * 8
                                    WHEN tcg.Work_Start_Date = tcg.Work_End_Date
                                         AND tch.Rate_Units = 'W'
                                         AND tcg.G_Hours = 1
                                         AND (pt.Is_Regular_Pay = 1)
                                        THEN
                                        8
                                    WHEN tcg.Work_Start_Date = tcg.Work_End_Date
                                         AND tch.Rate_Units = 'D'
                                         AND tcg.G_Hours = 1
                                         AND (pt.Is_Regular_Pay = 1)
                                        THEN
                                        8
                                    ELSE
                                        tcg.G_Hours
                                END                 AS hours_worked,
                                tcg.Actual_Work_Hours,
                                tcg.is_worked_hours,
                                tcg.G_Gross,
                                pt.Pay_Type,
                                pt.Description,
                                pt.Is_Regular_Pay,
                                tcg.Is_Taxable,
                                pt.Is_Overtime_Pay,
                                pt.Is_Vacation,
                                ps.Last_Name,
                                ps.Ssn,
                                tch.Eor_Employee_Id,
                                ps.Pay_Sheet_Id,
                                sloc.Country,
                                'tc_timecard_gross' AS source
                        FROM
                                CapsPay.Pr_Invoice_Group   ig (NOLOCK)
                            JOIN
                                CapsPay.Pr_Invoice         inv (NOLOCK)
                                    ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
                                       AND ig.Is_Deleted = 0
                                       AND inv.Is_Deleted = 0
                                       AND ig.Is_Sent_To_Accounting = 1
                                       AND YEAR(ig.Pay_Date) = DATEPART(YYYY, DATEADD(WEEK, -2, GETDATE()))
                            JOIN
                                CapsPay.Ps_Pay_Sheet       ps (NOLOCK)
                                    ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                                       AND ps.Is_Deleted = 0
                                       AND
                                           (
                                               ps.Ssn = @ssn
                                               OR @ssn IS NULL
                                           )
                            JOIN
                                CapsPay.Tc_Timecard_Header tch (NOLOCK)
                                    ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                       AND tch.Is_Deleted = 0
                            JOIN
                                CapsPay.Tc_Timecard_Gross  tcg (NOLOCK)
                                    ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                       AND tcg.Is_Deleted = 0
                                       AND tcg.Is_Taxable = 1
                            JOIN
                                CapsPay.Pr_Pay_Type        pt (NOLOCK)
                                    ON tcg.Pay_Type_Id = pt.Pay_Type_Id
                                       AND pt.Is_Deleted = 0
                            JOIN
                                CapsPay.Ax_Union_Local     ul (NOLOCK)
                                    ON tcg.Union_Local_Id = ul.Union_Local_Id
                                       AND ul.Is_Deleted = 0
                            JOIN
                                CapsPay.Pa_Batch           ba (NOLOCK)
                                    ON tch.Batch_Id = ba.Batch_Id
                                       AND ba.Is_Deleted = 0
                            JOIN
                                CapsPay.Cl_Project         proj (NOLOCK)
                                    ON ba.Project_Id = proj.Project_Id
                                       AND proj.Is_Deleted = 0
                            JOIN
                                CapsPay.Cl_Client          cli (NOLOCK)
                                    ON proj.Client_Id = cli.Client_Id
                                       AND cli.Is_Deleted = 0
                            JOIN
                                CapsPay.Cl_Client_Type     ct (NOLOCK)
                                    ON cli.Client_Type_Id = ct.Client_Type_Id
                            JOIN
                                CapsPay.Su_Location        sloc (NOLOCK)
                                    ON tcg.Location_Id = sloc.Location_Id
                                       AND sloc.Is_Deleted = 0
                                       AND sloc.Country = 'CA'
                        UNION ALL
                        SELECT
                                ig.Pay_Date,
                                ba.Batch_Id,
                                cli.Client_Parent_Id,
                                cli.Client_Id,
                                cli.Am_Customer_Num AS [Customer @],
                                cli.Client_Name,
                                ct.Client_Type,
                                ul.Union_Id,
                                tch.Rate_Units,
                                tce.Expense_Date,
                                tce.Expense_Date,
                                tce.Expense_Quantity,
                                0                   AS hours_worked,
                                0                   AS Actual_Work_Hours,
                                0                   AS is_worked_hours,
                                tce.Expense_Amount,
                                pt.Pay_Type,
                                pt.Description,
                                pt.Is_Regular_Pay,
                                tce.Is_Taxable,
                                pt.Is_Overtime_Pay,
                                pt.Is_Vacation,
                                ps.Last_Name,
                                ps.Ssn,
                                tch.Eor_Employee_Id,
                                ps.Pay_Sheet_Id,
                                sloc.Country,
                                'tc_expense'        AS source
                        FROM
                                CapsPay.Pr_Invoice_Group       ig (NOLOCK)
                            JOIN
                                CapsPay.Pr_Invoice             inv (NOLOCK)
                                    ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
                                       AND ig.Is_Deleted = 0
                                       AND inv.Is_Deleted = 0
                                       AND ig.Is_Sent_To_Accounting = 1
                                       AND YEAR(ig.Pay_Date) = DATEPART(YYYY, DATEADD(WEEK, -2, GETDATE()))
                            JOIN
                                CapsPay.Ps_Pay_Sheet           ps (NOLOCK)
                                    ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                                       AND ps.Is_Deleted = 0
                                       AND
                                           (
                                               ps.Ssn = @ssn
                                               OR @ssn IS NULL
                                           )
                            JOIN
                                CapsPay.Tc_Timecard_Header     tch (NOLOCK)
                                    ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                       AND tch.Is_Deleted = 0
                            JOIN
                                CapsPay.Tc_Expense             tce (NOLOCK)
                                    ON tce.Timecard_Header_Id = tch.Timecard_Header_Id
                                       AND tce.Is_Deleted = 0
                                       AND tce.Is_Taxable = 1
                            JOIN
                                CapsPay.Pr_Pay_Type            pt (NOLOCK)
                                    ON tce.Pay_Type_Id = pt.Pay_Type_Id
                                       AND pt.Is_Deleted = 0
                            JOIN
                                CapsPay.Hg_Schedule_Occupation hsco (NOLOCK)
                                    ON tce.Schedule_Occupation_Id = hsco.Schedule_Occupation_Id
                                       AND hsco.Is_Deleted = 0
                            JOIN
                                CapsPay.Hg_Schedule            sch (NOLOCK)
                                    ON hsco.Schedule_Id = sch.Schedule_Id
                                       AND sch.Is_Deleted = 0
                            JOIN
                                CapsPay.Hg_Union_Contract      ucon (NOLOCK)
                                    ON sch.Union_Contract_Id = ucon.Union_Contract_Id
                                       AND ucon.Is_Deleted = 0
                            JOIN
                                CapsPay.Ax_Union_Local         ul (NOLOCK)
                                    ON ucon.Union_Local_Id = ul.Union_Local_Id
                                       AND ul.Is_Deleted = 0
                            JOIN
                                CapsPay.Pa_Batch               ba (NOLOCK)
                                    ON tch.Batch_Id = ba.Batch_Id
                                       AND ba.Is_Deleted = 0
                            JOIN
                                CapsPay.Cl_Project             proj (NOLOCK)
                                    ON ba.Project_Id = proj.Project_Id
                                       AND proj.Is_Deleted = 0
                            JOIN
                                CapsPay.Cl_Client              cli (NOLOCK)
                                    ON proj.Client_Id = cli.Client_Id
                                       AND cli.Is_Deleted = 0
                            JOIN
                                CapsPay.Cl_Client_Type         ct (NOLOCK)
                                    ON cli.Client_Type_Id = ct.Client_Type_Id
                            JOIN
                                CapsPay.Su_Location            sloc (NOLOCK)
                                    ON tce.Location_Id = sloc.Location_Id
                                       AND sloc.Is_Deleted = 0
                                       AND sloc.Country = 'CA'
                        UNION ALL
                        SELECT
                                ig.Pay_Date,
                                ba.Batch_Id,
                                cli.Client_Parent_Id,
                                cli.Client_Id,
                                cli.Am_Customer_Num    AS [Customer @],
                                cli.Client_Name,
                                ct.Client_Type,
                                ul.Union_Id,
                                tch.Rate_Units,
                                tco.Other_Pay_Date,
                                tco.Other_Pay_Date,
                                tco.Other_Pay_Quantity,
                                tco.Other_Pay_Quantity AS hours_worked,
                                0                      AS Actual_Work_Hours,
                                0                      AS is_worked_hours,
                                tco.Other_Pay_Total_Gross,
                                pt.Pay_Type,
                                pt.Description,
                                pt.Is_Regular_Pay,
                                tco.Is_Taxable,
                                pt.Is_Overtime_Pay,
                                pt.Is_Vacation,
                                ps.Last_Name,
                                ps.Ssn,
                                tch.Eor_Employee_Id,
                                ps.Pay_Sheet_Id,
                                sloc.Country,
                                'tc_other_pay'         AS source
                        FROM
                                CapsPay.Pr_Invoice_Group       ig (NOLOCK)
                            JOIN
                                CapsPay.Pr_Invoice             inv (NOLOCK)
                                    ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
                                       AND ig.Is_Deleted = 0
                                       AND inv.Is_Deleted = 0
                                       AND ig.Is_Sent_To_Accounting = 1
                                       AND YEAR(ig.Pay_Date) = DATEPART(YYYY, DATEADD(WEEK, -2, GETDATE()))
                            JOIN
                                CapsPay.Ps_Pay_Sheet           ps (NOLOCK)
                                    ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                                       AND ps.Is_Deleted = 0
                                       AND
                                           (
                                               ps.Ssn = @ssn
                                               OR @ssn IS NULL
                                           )
                            JOIN
                                CapsPay.Tc_Timecard_Header     tch (NOLOCK)
                                    ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                       AND tch.Is_Deleted = 0
                            JOIN
                                CapsPay.Tc_Other_Pay           tco (NOLOCK)
                                    ON tco.Timecard_Header_Id = tch.Timecard_Header_Id
                                       AND tco.Is_Deleted = 0
                                       AND tco.Is_Taxable = 1
                            JOIN
                                CapsPay.Pr_Pay_Type            pt (NOLOCK)
                                    ON tco.Pay_Type_Id = pt.Pay_Type_Id
                                       AND pt.Is_Deleted = 0
                            JOIN
                                CapsPay.Hg_Schedule_Occupation hsco (NOLOCK)
                                    ON tco.Schedule_Occupation_Id = hsco.Schedule_Occupation_Id
                                       AND hsco.Is_Deleted = 0
                            JOIN
                                CapsPay.Hg_Schedule            sch (NOLOCK)
                                    ON hsco.Schedule_Id = sch.Schedule_Id
                                       AND sch.Is_Deleted = 0
                            JOIN
                                CapsPay.Hg_Union_Contract      ucon (NOLOCK)
                                    ON sch.Union_Contract_Id = ucon.Union_Contract_Id
                                       AND ucon.Is_Deleted = 0
                            JOIN
                                CapsPay.Ax_Union_Local         ul (NOLOCK)
                                    ON ucon.Union_Local_Id = ul.Union_Local_Id
                                       AND ul.Is_Deleted = 0
                            JOIN
                                CapsPay.Pa_Batch               ba (NOLOCK)
                                    ON tch.Batch_Id = ba.Batch_Id
                                       AND ba.Is_Deleted = 0
                            JOIN
                                CapsPay.Cl_Project             proj (NOLOCK)
                                    ON ba.Project_Id = proj.Project_Id
                                       AND proj.Is_Deleted = 0
                            JOIN
                                CapsPay.Cl_Client              cli (NOLOCK)
                                    ON proj.Client_Id = cli.Client_Id
                                       AND cli.Is_Deleted = 0
                            JOIN
                                CapsPay.Cl_Client_Type         ct (NOLOCK)
                                    ON cli.Client_Type_Id = ct.Client_Type_Id
                            JOIN
                                CapsPay.Su_Location            sloc (NOLOCK)
                                    ON tch.Location_Id = sloc.Location_Id
                                       AND sloc.Is_Deleted = 0
                                       AND sloc.Country = 'CA'
                    ) details
                GROUP BY
                    Eor_Employee_Id,
                    details.Pay_Sheet_Id,
                    Country;

    INSERT INTO @pretax_calculations
        (
            eor_employee_id,
            pay_sheet_id,
            work_state,
            work_country,
            tc_taxable_wages,
            paysheet_taxable_wages,
            paysheet_percentage_wages,
            federal_liability_taxable_wages,
            state_liability_taxable_wages,
            k401_amount,
            s125_amount,
            k401_allocation,
            s125_allocation
        )
                SELECT
                        wage.*,
                        ISNULL(k.amount, 0) AS [k401_amount],
                        ISNULL(s.amount, 0) AS [s125_amount],
                        CASE
                            WHEN wage.tc_taxable_wages = 0
                                THEN
                                0
                            ELSE
                                ROUND((ISNULL(k.amount, 0) * wage.paysheet_percentage_wages), 2)
                        END                 AS [k401_allocation],
                        CASE
                            WHEN wage.tc_taxable_wages = 0
                                THEN
                                0
                            ELSE
                                ROUND((ISNULL(s.amount, 0) * wage.paysheet_percentage_wages), 2)
                        END                 AS [s125_allocation]
                FROM
                        @tc_taxable_wages wage
                    LEFT JOIN
                        @temp401k         k
                            ON wage.pay_sheet_id = k.pay_sheet_id
                    LEFT JOIN
                        @s125             s
                            ON wage.pay_sheet_id = s.Pay_Sheet_Id;



    DELETE FROM
    @pretax_calculations
    WHERE
        [k401_amount] = 0
        AND [s125_amount] = 0
        AND [k401_allocation] = 0
        AND [s125_allocation] = 0;

    INSERT INTO @prorated_pretax
        (
            Eor_Employee_Id,
            pay_sheet_id,
            work_state,
            work_country,
            timecard_taxable_wages,
            k401_allocation,
            s125_allocation
        )
                SELECT
                    eor_employee_id,
                    pay_sheet_id,
                    work_state,
                    work_country,
                    SUM(ISNULL(tc_taxable_wages, 0))  AS timecard_taxable_wages,
                    SUM(ISNULL([k401_allocation], 0)) AS [k401_allocation],
                    SUM(ISNULL([s125_allocation], 0)) AS [s125_allocation]
                FROM
                    @pretax_calculations
                GROUP BY
                    eor_employee_id,
                    pay_sheet_id,
                    work_state,
                    work_country;

    INSERT INTO @401kagg
        (
            Eor_Employee_Id,
            pay_sheet_id,
            amount
        )
                SELECT
                    Eor_Employee_id,
                    pay_sheet_id,
                    SUM(amount) amount
                FROM
                    @temp401k
                GROUP BY
                    Eor_Employee_id,
                    pay_sheet_id;

    INSERT INTO @s125agg
        (
            Eor_Employee_Id,
            pay_sheet_id,
            amount
        )
                SELECT
                    Eor_Employee_Id,
                    Pay_Sheet_Id,
                    SUM(amount) amount
                FROM
                    @s125
                GROUP BY
                    Eor_Employee_Id,
                    Pay_Sheet_Id;



    /* canada / canadian taxable wages */
    INSERT INTO @tfinal
        (
            Eor_Employee_Id,
            pay_sheet_id,
            EOR,
            Last_Name,
            First_Name,
            masked_SSN,
            ssn,
            resident_state,
            resident_country,
            Employee_Type,
            Citizen_Status,
            State_Wages,
            Fed_Wages,
            k401,
            S125,
            Fed_Wages_401K_S125,
            State_Wages_minus_Fed_Wages_401K_S125,
            Canadian_Taxable_Wages,
            work_state,
            work_country,
            timecard_taxable_wages,
            k401_allocation,
            s125_allocation,
            Is_Timecard_Data,
            Work_State_Count
        )
                SELECT
                    *
                FROM
                    (
                        SELECT  DISTINCT
                                tempstate.eor_employee_Id,
                                tempstate.pay_sheet_id,
                                tempstate.corp_code                                                                 AS 'EOR',
                                tempstate.last_name                                                                 AS 'Last Name',
                                tempstate.first_name                                                                AS 'First Name',
                                CONCAT('xxx-xx-', SUBSTRING(ee_res_list.ssn, 6, 4))                                 AS 'masked_SSN',
                                ee_res_list.ssn,
                                ee_res_list.state                                                                   AS resident_state,
                                ee_res_list.country                                                                 AS resident_country,
                                tempstate.employee_type                                                             AS 'Employee Type',
                                tempstate.citizen_status                                                            AS 'Citizen Status',
                                state_amount                                                                        AS 'State Wages',
                                tempfed.fed_amount                                                                  AS 'Fed Wages',
                                ISNULL(kag.amount, 0)                                                               AS 'k401',
                                ISNULL(sag.amount, 0)                                                               AS 'S125',
                                tempfed.fed_amount + ISNULL(kag.amount, 0) + ISNULL(sag.amount, 0)                  AS [Fed Wages + k401 + S125],
                                state_amount - (tempfed.fed_amount + ISNULL(kag.amount, 0) + ISNULL(sag.amount, 0)) AS [State Wages - (Fed Wages + k401 + S125)],
                                ISNULL(canada_taxable_wages.canadian_taxable_wages, 0)                              AS [Canadian_Taxable_Wages],
                                CONVERT(CHAR(15), SPACE(1))                                                         AS work_state,
                                CONVERT(CHAR(25), SPACE(1))                                                         AS work_country,
                                CONVERT(DECIMAL(18, 2), 0)                                                          AS [timecard_taxable_wages],
                                CONVERT(DECIMAL(18, 2), 0)                                                          AS [k401_allocation],
                                CONVERT(DECIMAL(18, 2), 0)                                                          AS s125_allocation,
                                CONVERT(SMALLINT, 0)                                                                AS Is_Timecard_Data,
                                CONVERT(INT, 0)                                                                     AS Work_State_Count
                        FROM
                                @tempstate            tempstate
                            INNER JOIN
                                @tempfed              tempfed
                                    ON tempstate.eor_employee_Id = tempfed.Eor_Employee_id
                                       AND tempfed.pay_sheet_id = tempstate.pay_sheet_id
                            LEFT JOIN
                                @ee_res_list          ee_res_list
                                    ON tempstate.eor_employee_Id = ee_res_list.eor_employee_id
                            LEFT JOIN
                                @401kagg              kag
                                    ON tempstate.eor_employee_Id = kag.Eor_Employee_Id
                                       AND kag.pay_sheet_id = tempstate.pay_sheet_id
                            LEFT JOIN
                                @s125agg              sag
                                    ON tempstate.eor_employee_Id = sag.Eor_Employee_Id
                                       AND sag.pay_sheet_id = tempstate.pay_sheet_id
                            LEFT JOIN
                                @canada_taxable_wages canada_taxable_wages
                                    ON tempstate.eor_employee_Id = canada_taxable_wages.eor_employee_id
                                       AND canada_taxable_wages.pay_sheet_id = tempstate.pay_sheet_id
                        WHERE
                                state_amount != fed_amount
                                AND RTRIM(LTRIM(LEN(ee_res_list.ssn))) = 9
                                AND LEFT(ee_res_list.ssn, 3) != '000'
                                AND LEFT(ee_res_list.ssn, 3) != '666'
                                AND SUBSTRING(ee_res_list.ssn, 4, 2) != '00'
                                AND RIGHT(ee_res_list.ssn, 4) != '0000'
                                AND ee_res_list.ssn NOT LIKE '9%'
                    ) agg
                ORDER BY
                    EOR,
                    [Last Name],
                    [First Name];

    INSERT INTO @tlist
        (
            eor_employee_id
        )
                SELECT DISTINCT
                       Eor_Employee_Id
                FROM
                       @tfinal
                WHERE
                       Is_Timecard_Data = 0;

    INSERT INTO @tfinal
        (
            Eor_Employee_Id,
            pay_sheet_id,
            work_state,
            work_country,
            [k401_allocation],
            [s125_allocation],
            [k401],
            [S125],
            Canadian_Taxable_Wages,
            timecard_taxable_wages,
            EOR,
            [Last_Name],
            [First_Name],
            masked_SSN,
            resident_state,
            resident_country,
            [Employee_Type],
            [Citizen_Status],
            Is_Timecard_Data
        )
                SELECT
                        tax.Eor_Employee_Id,
                        tax.pay_sheet_id,
                        work_state,
                        work_country,
                        [k401_allocation],
                        s125_allocation,
                        0,
                        0,
                        0,
                        timecard_taxable_wages,
                        r.Corp_Code,
                        r.last_name,
                        r.first_name,
                        r.masked_ssn,
                        r.state,
                        r.country,
                        r.Employee_Type,
                        r.Citizen_Status,
                        1
                FROM
                        @prorated_pretax tax
                    JOIN
                        @ee_res_list     r
                            ON tax.Eor_Employee_Id = r.eor_employee_id
                    JOIN
                        @tlist           s
                            ON tax.Eor_Employee_Id = s.eor_employee_id;

    INSERT INTO @tdetails
        (
            eor_employee_id,
            pay_sheet_id,
            State_Wages,
            Fed_Wages,
            k401,
            s125,
            Fed_Wages_401K_S125,
            State_Wages_minus_Fed_Wages_401K_S125,
            Canadian_Taxable_Wages,
            work_state_count
        )
                SELECT
                    Eor_Employee_Id,
                    t.pay_sheet_id,
                    [State_Wages],
                    [Fed_Wages],
                    [k401],
                    [S125],
                    [t].[Fed_Wages_401K_S125],
                    t.[State_Wages_minus_Fed_Wages_401K_S125],
                    t.[Canadian_Taxable_Wages],
                    CONVERT(INT, 0) AS work_state_count
                FROM
                    @tfinal t
                WHERE
                    Is_Timecard_Data = 0;

    UPDATE
            t
    SET
            t.[State_Wages] = d.[State_Wages],
            t.[Fed_Wages] = d.[Fed_Wages],
            t.[k401] = d.[k401],
            t.[S125] = d.[s125],
            t.[Fed_Wages_401K_S125] = d.[Fed_Wages_401K_S125],
            t.[State_Wages_minus_Fed_Wages_401K_S125] = d.[State_Wages_minus_Fed_Wages_401K_S125],
            t.[Canadian_Taxable_Wages] = d.[Canadian_Taxable_Wages]
    FROM
            @tfinal   t
        JOIN
            @tdetails d
                ON t.Eor_Employee_Id = d.eor_employee_id
                   AND d.pay_sheet_id = t.pay_sheet_id
                   AND t.Is_Timecard_Data = 1;


    UPDATE
            t
    SET
            Work_State_Count = list.work_state_count
    FROM
            @tfinal t
        JOIN
            (
                SELECT
                    Eor_Employee_Id,
                    pay_sheet_id,
                    COUNT(*) AS work_state_count
                FROM
                    @tfinal
                GROUP BY
                    Eor_Employee_Id,
                    pay_sheet_id
            )       list
                ON t.Eor_Employee_Id = list.Eor_Employee_Id
                   AND list.pay_sheet_id = t.pay_sheet_id;


    -- SELECT * from @tfinal where work_state not in ('NJ', 'PA') and ([k401] + [s125])!=0 order by [EOR], [Last Name], [First Name], masked_SSN, work_state

    SELECT
            ps.Check_Number,
            t.*
    FROM
            @tfinal              t
        JOIN
            CapsPay.Ps_Pay_Sheet ps
                ON ps.Pay_Sheet_Id = t.pay_sheet_id
    WHERE
            t.ssn IS NOT NULL
    ORDER BY
            [EOR],
            [Last_Name],
            [First_Name],
            masked_SSN,
            work_state;
    --			 select * from @tc_taxable_wages where Eor_Employee_Id = 1817383
    --select * from @tdetails where Eor_Employee_Id = 1817383
    -- select * from @tfinal where Eor_Employee_Id = 1817383
    -- select * from @tempstate where Eor_Employee_Id = 1817383

    UPDATE
            tc
    SET
            federal_liability_taxable_wages = agg.amount_calculated_on
    FROM
            @tc_taxable_wages tc
        JOIN
            (
                SELECT
                        ps.Pay_Sheet_Id,
                        SUM(Amount_Calculated_On) amount_calculated_on,
                        SUM(Taxable_Amount)       taxable_amount,
                        Tax_Type
                FROM
                        CapsPay.Ps_Pay_Sheet       ps (NOLOCK)
                    JOIN
                        CapsPay.Tc_Timecard_Header tch (NOLOCK)
                            ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                               AND ps.Is_Deleted = 0
                               AND tch.Is_Deleted = 0
                               AND
                                   (
                                       ps.Ssn = @ssn
                                       OR @ssn IS NULL
                                   )
                    JOIN
                        CapsPay.Ps_Eor_Tax         tax (NOLOCK)
                            ON tch.Timecard_Header_Id = tax.Timecard_Header_Id
                               AND tax.Is_Deleted = 0
                               AND tax.Is_Employee_Tax = 1
                               AND tax.Tax_Type LIKE '%-FIT-%'
                GROUP BY
                        ps.Pay_Sheet_Id,
                        Tax_Type
            )                 agg
                ON tc.pay_sheet_id = agg.Pay_Sheet_Id;

    UPDATE
            tc
    SET
            state_liability_taxable_wages = agg.amount_calculated_on
    FROM
            @tc_taxable_wages tc
        JOIN
            (
                SELECT
                        ps.Pay_Sheet_Id,
                        SUM(Amount_Calculated_On) amount_calculated_on,
                        SUM(Taxable_Amount)       taxable_amount,
                        Tax_Type
                FROM
                        CapsPay.Ps_Pay_Sheet       ps (NOLOCK)
                    JOIN
                        CapsPay.Tc_Timecard_Header tch (NOLOCK)
                            ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                               AND ps.Is_Deleted = 0
                               AND tch.Is_Deleted = 0
                               AND
                                   (
                                       ps.Ssn = @ssn
                                       OR @ssn IS NULL
                                   )
                    JOIN
                        CapsPay.Ps_Eor_Tax         tax (NOLOCK)
                            ON tch.Timecard_Header_Id = tax.Timecard_Header_Id
                               AND tax.Is_Deleted = 0
                               AND tax.Is_Employee_Tax = 1
                               AND tax.Tax_Type LIKE '%-SIT-%'
                GROUP BY
                        ps.Pay_Sheet_Id,
                        Tax_Type
            )                 agg
                ON tc.pay_sheet_id = agg.Pay_Sheet_Id;
/*
select distinct *
from (
select eor.Corp_Code, ig.invoice_group_id, tch.batch_id, inv.invoice_num, cli.Am_Customer_Num, cli.Client_Name, proj.Proj_Name, ps.check_number, ps.pay_date, ps.Last_Name, ps.First_Name,substring(ps.ssn, 6, 4) as last_4_ssn, paysheet_taxable_wages as timecard_taxable_wages, federal_liability_taxable_wages as fit_wages, state_liability_taxable_wages as sit_wages, federal_liability_taxable_wages / case when paysheet_taxable_wages=0 then null else paysheet_taxable_wages end as fit_wage_to_timecard_taxable_wage_muliple from @tc_taxable_wages w
join capspay.ps_pay_sheet ps (nolock)
on w.Pay_Sheet_Id = ps.Pay_Sheet_Id
and ps.is_deleted = 0
join capspay.pr_invoice_group ig (nolock)
on ps.Invoice_Group_Id = ig.Invoice_Group_Id
and ig.is_deleted = 0
join capspay.aa_eor eor (nolock)
on ig.eor_id = eor.eor_id
join capspay.tc_timecard_header tch (nolock)
on ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
and tch.is_deleted = 0
join capspay.pr_invoice inv (nolock)
on ig.Invoice_Group_Id = inv.Invoice_Group_Id
and ig.is_deleted= 0
join capspay.cl_client cli (nolock)
on ig.Client_Id = cli.Client_Id
join capspay.Cl_Project proj (nolock)
on  ig.Project_Id = proj.Project_Id
) list
where fit_wage_to_timecard_taxable_wage_muliple >= 1.4
order by list.Pay_Date, list.Batch_Id, list.Check_Number
*/
END;


GO