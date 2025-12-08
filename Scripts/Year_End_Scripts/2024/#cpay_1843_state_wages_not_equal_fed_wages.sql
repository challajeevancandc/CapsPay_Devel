SET TRAN ISOLATION LEVEL READ UNCOMMITTED;
SET NOCOUNT ON;
DECLARE @ssn VARCHAR(20);

DROP TABLE IF EXISTS #ps_eor_tax;
CREATE TABLE #ps_eor_tax
    (
        pay_sheet_id         BIGINT,
        timecard_header_id   BIGINT,
        amount_calculated_on DECIMAL(36, 2),
        tax_type_id          INT,
        tax_type             VARCHAR(1000),
        work_state           VARCHAR(2),
        rownum               INT,
        scenario             TINYINT
    );

DROP TABLE IF EXISTS #hasnoswtstates;
SELECT
     State_Num,
     State_Code,
     State_Name
INTO #hasnoswtstates
FROM
     CapsPay.Pr_Tax_States
WHERE
     State_Num IN (
                      02, 12, 32, 33, 46, 47, 48, 53, 56
                  );

DROP TABLE IF EXISTS #employees;
SELECT
        ps.Ssn,
        ps.First_Name,
        ps.Last_Name,
        ps.Eor_Employee_Id,
        emp.Employee_Type_Id,
        ps.Check_Number,
        ps.Pay_Date,
        ps.Pay_Sheet_Id,
        addr.State                    AS res_state,
        addr.Country,
        ps.Invoice_Group_Id,
        ig.Eor_Id,
        0                             AS stateFedWageMatch,
        0                             AS fedWageMatch,
        CONVERT(VARCHAR(MAX), NULL)   AS work_states,
        CONVERT(VARCHAR(MAX), NULL)   AS batch,
        0                             AS isfedwithholded,
        CONVERT(DECIMAL(36, 2), 0.00) AS taxable_wages,
        CONVERT(DECIMAL(36, 2), 0.00) AS fed_wages,
        CONVERT(DECIMAL(36, 2), 0.00) AS state_wages,
        CONVERT(DECIMAL(36, 2), 0.00) AS wages401k,
        CONVERT(DECIMAL(36, 2), 0.00) AS s125_wages
INTO    #employees
FROM
        CapsPay.Ps_Pay_Sheet            ps
    JOIN
        CapsPay.Pr_Invoice_Group        ig
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
               AND ig.Is_Deleted = 0
    JOIN
        CapsPay.Eo_Eor_Employee_Address addr
            ON addr.Eor_Employee_Address_Id = ps.Eor_Employee_Address_Res_Id
    JOIN
        CapsPay.Eo_Eor_Employee         emp
            ON emp.Eor_Employee_Id = ps.Eor_Employee_Id
               AND emp.Is_Deleted = 0
WHERE
        ps.Is_Deleted = 0
        AND emp.Employee_Type_Id != 2
        AND YEAR(ps.Pay_Date) = 2025
        AND ps.Check_Number IS NOT NULL
        AND ig.Is_Sent_To_Accounting = 1
        AND
            (
                @ssn IS NULL
                OR ps.Ssn = @ssn
            );
CREATE INDEX ixemp
    ON #employees (Check_Number, Ssn, Pay_Sheet_Id);

DROP TABLE IF EXISTS #tch;
SELECT
        tch.Timecard_Header_Id,
        emp.Check_Number,
        emp.Ssn,
        emp.Pay_Sheet_Id
INTO    #tch
FROM
        #employees                 emp
    JOIN
        CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id = emp.Pay_Sheet_Id
               AND tch.Is_Deleted = 0;

CREATE INDEX ixtch
    ON #tch (Timecard_Header_Id, Check_Number, Pay_Sheet_Id);

DROP TABLE IF EXISTS #gross;
CREATE TABLE #gross
    (
        timecard_header_id       BIGINT,
        pay_sheet_id             BIGINT,
        work_state               VARCHAR(20),
        res_state                VARCHAR(20),
        gross                    DECIMAL(36, 2),
        state_tax_wages          DECIMAL(36, 2) NOT NULL
            DEFAULT ((0.00)),
        gross_wage_percent       DECIMAL(9, 6)  NOT NULL
            DEFAULT ((0.00)),
        amount_401k              DECIMAL(36, 2) NOT NULL
            DEFAULT ((0.00)),
        s125                     DECIMAL(36, 2) NOT NULL
            DEFAULT ((0.00)),
        check_number             BIGINT,
        is_non_taxable_state     BIT,
        is_foreign_resident      BIT,
        is_foreign_work_location BIT
    );

DROP TABLE IF EXISTS #gross_details;
CREATE TABLE #gross_details
    (
        timecard_header_id       BIGINT,
        pay_sheet_id             BIGINT,
        work_state               VARCHAR(20),
        res_state                VARCHAR(20),
        gross                    DECIMAL(36, 2),
        check_number             BIGINT,
        is_non_taxable_state     BIT,
        is_foreign_resident      BIT,
        is_foreign_work_location BIT
    );

DROP TABLE IF EXISTS #gross_aggregated;
CREATE TABLE #gross_aggregated
    (
        timecard_header_id   BIGINT,
        pay_sheet_id         BIGINT,
        work_state           VARCHAR(20),
        res_state            VARCHAR(20),
        gross                DECIMAL(36, 2),
        check_number         BIGINT,
        is_non_taxable_state BIT
    );



INSERT INTO #gross_details
    (
        timecard_header_id,
        pay_sheet_id,
        work_state,
        res_state,
        gross,
        check_number,
        is_non_taxable_state,
        is_foreign_resident,
        is_foreign_work_location
    )
            SELECT
                    t.Timecard_Header_Id,
                    t.Pay_Sheet_Id,
                    tcg.Work_State,
                    addr.State,
                    tcg.G_Gross AS gross,
                    t.Check_Number,
                    CASE
                        WHEN nontaxstate.State_Code IS NOT NULL
                            THEN
                            1
                        ELSE
                            0
                    END,
                    CASE
                        WHEN addr.Country != 'US'
                            THEN
                            1
                        ELSE
                            0
                    END,
                    CASE
                        WHEN projloc.Country != 'US'
                            THEN
                            1
                        ELSE
                            0
                    END
            FROM
                    #tch                            t
                JOIN
                    CapsPay.Tc_Timecard_Gross       tcg
                        ON tcg.Timecard_Header_Id = t.Timecard_Header_Id
                           AND tcg.Is_Deleted = 0
                JOIN
                    CapsPay.Ps_Pay_Sheet            ps
                        ON ps.Pay_Sheet_Id = t.Pay_Sheet_Id
                           AND ps.Is_Deleted = 0
                JOIN
                    CapsPay.Eo_Eor_Employee_Address addr
                        ON addr.Eor_Employee_Address_Id = ps.Eor_Employee_Address_Res_Id
                LEFT JOIN
                    #hasnoswtstates                 nontaxstate
                        ON nontaxstate.State_Code = tcg.Work_State
                JOIN
                    CapsPay.Cl_Project_Location     projloc
                        ON projloc.Project_Location_Id = tcg.Project_Location_Id
                           AND projloc.Is_Deleted = 0
            WHERE
                    tcg.Is_Taxable = 1;

INSERT INTO #gross_details
    (
        timecard_header_id,
        pay_sheet_id,
        work_state,
        res_state,
        gross,
        check_number,
        is_non_taxable_state,
        is_foreign_resident,
        is_foreign_work_location
    )
            SELECT
                    t.Timecard_Header_Id,
                    t.Pay_Sheet_Id,
                    tcg.Work_State,
                    addr.State,
                    tcg.Expense_Amount AS gross,
                    t.Check_Number,
                    CASE
                        WHEN nontaxstate.State_Code IS NOT NULL
                            THEN
                            1
                        ELSE
                            0
                    END,
                    CASE
                        WHEN addr.Country != 'US'
                            THEN
                            1
                        ELSE
                            0
                    END,
                    CASE
                        WHEN projloc.Country != 'US'
                            THEN
                            1
                        ELSE
                            0
                    END
            FROM
                    #tch                            t
                JOIN
                    CapsPay.Tc_Expense              tcg
                        ON tcg.Timecard_Header_Id = t.Timecard_Header_Id
                           AND tcg.Is_Deleted = 0
                JOIN
                    CapsPay.Ps_Pay_Sheet            ps
                        ON ps.Pay_Sheet_Id = t.Pay_Sheet_Id
                           AND ps.Is_Deleted = 0
                JOIN
                    CapsPay.Eo_Eor_Employee_Address addr
                        ON addr.Eor_Employee_Address_Id = ps.Eor_Employee_Address_Res_Id
                LEFT JOIN
                    #hasnoswtstates                 nontaxstate
                        ON nontaxstate.State_Code = tcg.Work_State
                JOIN
                    CapsPay.Cl_Project_Location     projloc
                        ON projloc.Project_Location_Id = tcg.Project_Location_Id
                           AND projloc.Is_Deleted = 0
            WHERE
                    tcg.Is_Taxable = 1;

INSERT INTO #gross_details
    (
        timecard_header_id,
        pay_sheet_id,
        work_state,
        res_state,
        gross,
        check_number,
        is_non_taxable_state,
        is_foreign_resident,
        is_foreign_work_location
    )
            SELECT
                    t.Timecard_Header_Id,
                    t.Pay_Sheet_Id,
                    tcg.Work_State,
                    addr.State,
                    tcg.Other_Pay_Total_Gross AS gross,
                    t.Check_Number,
                    CASE
                        WHEN nontaxstate.State_Code IS NOT NULL
                            THEN
                            1
                        ELSE
                            0
                    END,
                    CASE
                        WHEN addr.Country != 'US'
                            THEN
                            1
                        ELSE
                            0
                    END,
                    CASE
                        WHEN projloc.Country != 'US'
                            THEN
                            1
                        ELSE
                            0
                    END
            FROM
                    #tch                            t
                JOIN
                    CapsPay.Tc_Other_Pay            tcg
                        ON tcg.Timecard_Header_Id = t.Timecard_Header_Id
                           AND tcg.Is_Deleted = 0
                JOIN
                    CapsPay.Ps_Pay_Sheet            ps
                        ON ps.Pay_Sheet_Id = t.Pay_Sheet_Id
                           AND ps.Is_Deleted = 0
                JOIN
                    CapsPay.Eo_Eor_Employee_Address addr
                        ON addr.Eor_Employee_Address_Id = ps.Eor_Employee_Address_Res_Id
                LEFT JOIN
                    #hasnoswtstates                 nontaxstate
                        ON nontaxstate.State_Code = tcg.Work_State
                JOIN
                    CapsPay.Tc_Timecard_Header      tch
                        ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                           AND tch.Is_Deleted = 0
                JOIN
                    CapsPay.Cl_Project_Location     projloc
                        ON projloc.Project_Location_Id = tch.Project_Location_Id
                           AND projloc.Is_Deleted = 0
            WHERE
                    tcg.Is_Taxable = 1;

CREATE INDEX ixgross
    ON #gross_details (timecard_header_id, pay_sheet_id)
    INCLUDE (gross);
CREATE INDEX ixgrossstate
    ON #gross_details (timecard_header_id, pay_sheet_id, work_state)
    INCLUDE (gross);

INSERT INTO #gross
    (
        timecard_header_id,
        pay_sheet_id,
        work_state,
        res_state,
        gross,
        check_number,
        is_non_taxable_state,
        is_foreign_resident,
        is_foreign_work_location
    )
            SELECT
                timecard_header_id,
                pay_sheet_id,
                work_state,
                res_state,
                SUM(gross)              AS gross,
                check_number,
                is_non_taxable_state,
                is_foreign_resident,
                is_foreign_work_location
            FROM
                #gross_details
            GROUP BY
                timecard_header_id,
                pay_sheet_id,
                work_state,
                check_number,
                res_state,
                is_non_taxable_state,
                is_foreign_resident,
                is_foreign_work_location;

CREATE INDEX ixgross
    ON #gross (timecard_header_id, pay_sheet_id)
    INCLUDE (gross);
CREATE INDEX ixgrossstate
    ON #gross (timecard_header_id, pay_sheet_id, work_state)
    INCLUDE (gross);

INSERT INTO #gross_aggregated
    (
        timecard_header_id,
        pay_sheet_id,
        work_state,
        res_state,
        gross,
        check_number,
        is_non_taxable_state
    )
            SELECT
                timecard_header_id,
                pay_sheet_id,
                CASE
                    WHEN is_foreign_work_location = 1
                        THEN
                        res_state
                    ELSE
                        work_state
                END                 AS work_state,
                res_state,
                SUM(gross)          AS gross,
                check_number,
                is_non_taxable_state
            FROM
                #gross
            GROUP BY
                timecard_header_id,
                pay_sheet_id,
                CASE
                    WHEN is_foreign_work_location = 1
                        THEN
                        res_state
                    ELSE
                        work_state
                END,
                res_state,
                gross,
                check_number,
                is_non_taxable_state;

CREATE INDEX ixgross
    ON #gross_aggregated (timecard_header_id, pay_sheet_id)
    INCLUDE (gross);
CREATE INDEX ixgrossstate
    ON #gross_aggregated (timecard_header_id, pay_sheet_id, work_state)
    INCLUDE (gross);

DROP TABLE IF EXISTS #gross_aggregated_by_timecard;
CREATE TABLE #gross_aggregated_by_timecard
    (
        timecard_header_id BIGINT,
        pay_sheet_id       BIGINT,
        gross              DECIMAL(36, 2),
        check_number       BIGINT
    );

INSERT INTO #gross_aggregated_by_timecard
    (
        timecard_header_id,
        pay_sheet_id,
        gross,
        check_number
    )
            SELECT
                timecard_header_id,
                pay_sheet_id,
                SUM(gross)        AS timecardGross,
                check_number
            FROM
                #gross_aggregated
            GROUP BY
                timecard_header_id,
                pay_sheet_id,
                check_number;

DROP TABLE IF EXISTS #fedwages;
SELECT
        tch.Ssn,
        tch.Check_Number,
        tax.Tax_Type_Id,
        SUM(tax.Amount_Calculated_On) AS fedwages,
        SUM(tax.Amount)               AS fedwth,
        tch.Pay_Sheet_Id
INTO    #fedwages
FROM
        #tch               tch
    JOIN
        CapsPay.Ps_Eor_Tax tax
            ON tax.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tax.Is_Deleted = 0
WHERE
        tax.Tax_Type_Id = 4529
GROUP BY
        tch.Check_Number,
        tax.Tax_Type_Id,
        tch.Ssn,
        tch.Pay_Sheet_Id;

DROP TABLE IF EXISTS #fedwagesbytimecard;
SELECT
        tch.Ssn,
        tch.Check_Number,
        tax.Tax_Type_Id,
        tax.Timecard_Header_Id,
        SUM(tax.Amount_Calculated_On) AS fedwages,
        SUM(tax.Amount)               AS fedwth,
        tch.Pay_Sheet_Id
INTO    #fedwagesbytimecard
FROM
        #tch               tch
    JOIN
        CapsPay.Ps_Eor_Tax tax
            ON tax.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tax.Is_Deleted = 0
WHERE
        tax.Tax_Type_Id = 4529
GROUP BY
        tch.Check_Number,
        tax.Tax_Type_Id,
        tch.Ssn,
        tch.Pay_Sheet_Id,
        tax.Timecard_Header_Id;

CREATE INDEX ixfed
    ON #fedwages (Check_Number, Ssn, Pay_Sheet_Id);

DROP TABLE IF EXISTS #statewagesbytimecard;
SELECT
        tch.Check_Number,
        tch.Ssn,
        tax.State,
        tax.Timecard_Header_Id,
        SUM(tax.Amount_Calculated_On) AS stagewages,
        tch.Pay_Sheet_Id
INTO    #statewagesbytimecard
FROM
        #tch               tch
    JOIN
        CapsPay.Ps_Eor_Tax tax
            ON tax.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tax.Is_Deleted = 0
WHERE
        tax.Tax_Type LIKE '%-SIT-%'
        AND tax.Tax_Type NOT LIKE '%-SIT-CORP%'
GROUP BY
        tch.Check_Number,
        tch.Ssn,
        tch.Pay_Sheet_Id,
        tax.Timecard_Header_Id,
        tax.State;

DROP TABLE IF EXISTS #statewages;
SELECT
        tch.Check_Number,
        tch.Ssn,
        tax.State,
        SUM(tax.Amount_Calculated_On) AS stagewages,
        tch.Pay_Sheet_Id
INTO    #statewages
FROM
        #tch               tch
    JOIN
        CapsPay.Ps_Eor_Tax tax
            ON tax.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tax.Is_Deleted = 0
WHERE
        tax.Tax_Type LIKE '%-SIT-%'
        AND tax.Tax_Type NOT LIKE '%-SIT-CORP%'
GROUP BY
        tch.Check_Number,
        tch.Ssn,
        tch.Pay_Sheet_Id,
        tax.State;

CREATE INDEX ixstate
    ON #statewages (Check_Number, Ssn, Pay_Sheet_Id, State);

DROP TABLE IF EXISTS #401ks125;
CREATE TABLE #401ks125
    (
        timecard_header_id BIGINT,
        pay_sheet_id       BIGINT,
        amount             DECIMAL(36, 2),
        is_401k            BIT,
        is_s125            BIT
    );

INSERT INTO #401ks125
    (
        timecard_header_id,
        pay_sheet_id,
        amount,
        is_401k,
        is_s125
    )
            SELECT
                    t.Timecard_Header_Id,
                    t.Pay_Sheet_Id,
                    SUM(ISNULL(ded.Amount, 0)) amount,
                    1,
                    0
            FROM
                    #tch                          t
                INNER JOIN
                    CapsPay.Tc_Timecard_Deduction ded
                        ON t.Timecard_Header_Id = ded.Timecard_Header_Id
                           AND ded.Is_Deleted = 0
                INNER JOIN
                    CapsPay.Pr_Deduction_Type     dt
                        ON ded.Deduction_Type_Id = dt.Deduction_Type_Id
                           AND dt.Is_Deleted = 0
                           AND dt.Description LIKE '%401%'
                           AND dt.Description NOT LIKE '%LOAN%'
                INNER JOIN
                    CapsPay.Pr_Deduction_Class    dcla
                        ON dt.Deduction_Class_Id = dcla.Deduction_Class_Id
                           AND dcla.Is_Deleted = 0
                           AND ISNULL(dcla.Symmetry_Tax_Id, 0) > 0
            GROUP BY
                    t.Timecard_Header_Id,
                    t.Pay_Sheet_Id;

INSERT INTO #401ks125
    (
        timecard_header_id,
        pay_sheet_id,
        amount,
        is_401k,
        is_s125
    )
            SELECT
                    t.Timecard_Header_Id,
                    t.Pay_Sheet_Id,
                    SUM(ISNULL(ded.Amount, 0)) amount,
                    0,
                    1
            FROM
                    #tch                          t
                INNER JOIN
                    CapsPay.Tc_Timecard_Deduction ded
                        ON t.Timecard_Header_Id = ded.Timecard_Header_Id
                           AND ded.Is_Deleted = 0
                INNER JOIN
                    CapsPay.Pr_Deduction_Type     dt
                        ON ded.Deduction_Type_Id = dt.Deduction_Type_Id
                           AND dt.Is_Deleted = 0
                           AND dt.Description NOT LIKE '%401%'
                           AND dt.Description NOT LIKE '%LOAN%'
                INNER JOIN
                    CapsPay.Pr_Deduction_Class    dcla
                        ON dt.Deduction_Class_Id = dcla.Deduction_Class_Id
                           AND dcla.Is_Deleted = 0
                           AND ISNULL(dcla.Symmetry_Tax_Id, 0) > 0
            GROUP BY
                    t.Timecard_Header_Id,
                    t.Pay_Sheet_Id;

CREATE INDEX ixstate
    ON #401ks125 (timecard_header_id, pay_sheet_id);

DROP TABLE IF EXISTS #grossbycheck;
SELECT
        e.Eor_Employee_Id,
        g.pay_sheet_id,
        e.Check_Number,
        SUM(gross) AS g
INTO    #grossbycheck
FROM
        #gross     g
    JOIN
        #employees e
            ON e.Pay_Sheet_Id = g.pay_sheet_id
GROUP BY
        e.Eor_Employee_Id,
        g.pay_sheet_id,
        g.pay_sheet_id,
        e.Check_Number;

DROP TABLE IF EXISTS #onlypaidinforeignworklocations;
SELECT DISTINCT
       pay_sheet_id
INTO   #onlypaidinforeignworklocations
FROM
       #gross
GROUP BY
       pay_sheet_id
HAVING
       SUM(IIF(is_foreign_work_location = 0, 1, 0)) = 0;

DROP TABLE IF EXISTS #fedbycheck;

SELECT
        e.Eor_Employee_Id,
        f.Pay_Sheet_Id,
        e.Check_Number,
        SUM(fedwages) AS f
INTO    #fedbycheck
FROM
        #fedwages  f
    JOIN
        #employees e
            ON e.Pay_Sheet_Id = f.Pay_Sheet_Id
GROUP BY
        e.Eor_Employee_Id,
        f.Pay_Sheet_Id,
        e.Check_Number;

DROP TABLE IF EXISTS #statebycheck;
SELECT
        e.Eor_Employee_Id,
        s.Pay_Sheet_Id,
        e.Check_Number,
        CASE
            WHEN s.State IN (
                                'PA', 'NJ'
                            )
                THEN
                1
            ELSE
                0
        END             isstatenotreduce401k,
        SUM(stagewages) AS s
INTO    #statebycheck
FROM
        #statewages s
    JOIN
        #employees  e
            ON e.Pay_Sheet_Id = s.Pay_Sheet_Id
GROUP BY
        e.Eor_Employee_Id,
        s.Pay_Sheet_Id,
        e.Check_Number,
        CASE
            WHEN s.State IN (
                                'PA', 'NJ'
                            )
                THEN
                1
            ELSE
                0
        END;

DROP TABLE IF EXISTS #401kbycheck;
SELECT
        e.Eor_Employee_Id,
        fs.pay_sheet_id,
        e.Check_Number,
        SUM(fs.amount) AS fs
INTO    #401kbycheck
FROM
        #401ks125  fs
    JOIN
        #employees e
            ON e.Pay_Sheet_Id = fs.pay_sheet_id
WHERE
        fs.is_401k = 1
GROUP BY
        e.Eor_Employee_Id,
        fs.pay_sheet_id,
        e.Check_Number;

DROP TABLE IF EXISTS #s125bycheck;
SELECT
        e.Eor_Employee_Id,
        fs.pay_sheet_id,
        e.Check_Number,
        SUM(fs.amount) AS fs125
INTO    #s125bycheck
FROM
        #401ks125  fs
    JOIN
        #employees e
            ON e.Pay_Sheet_Id = fs.pay_sheet_id
WHERE
        fs.is_s125 = 1
GROUP BY
        e.Eor_Employee_Id,
        fs.pay_sheet_id,
        e.Check_Number;


DROP TABLE IF EXISTS #reducedstatewages;
SELECT
        os.Eor_Employee_Id,
        os.Pay_Sheet_Id,
        os.Check_Number,
        SUM(   CASE
                   WHEN os.isstatenotreduce401k = 1
                        AND ISNULL(o4.fs, 0.00) != 0.00
                       THEN
                       os.s
                   ELSE
                       os.s - ISNULL(o4.fs, 0.00)
               END
           ) AS s
INTO    #reducedstatewages
FROM
        #statebycheck os
    LEFT JOIN
        #401kbycheck  o4
            ON o4.pay_sheet_id = os.Pay_Sheet_Id
GROUP BY
        os.Eor_Employee_Id,
        os.Pay_Sheet_Id,
        os.Check_Number;

DROP TABLE IF EXISTS #statebycheck2;
SELECT
     Eor_Employee_Id,
     Pay_Sheet_Id,
     Check_Number,
     SUM(s) AS statewages
INTO #statebycheck2
FROM
     #statebycheck
GROUP BY
     Eor_Employee_Id,
     Pay_Sheet_Id,
     Check_Number;

UPDATE
        g
SET
        g.state_tax_wages = s.stagewages
FROM
        #gross                g
    JOIN
        #statewagesbytimecard s
            ON s.Pay_Sheet_Id = g.pay_sheet_id
               AND g.timecard_header_id = s.Timecard_Header_Id
               AND g.work_state = s.State;

UPDATE
        g
SET
        g.gross_wage_percent = ISNULL(ROUND(g.gross / NULLIF(gt.gross, 0), 2), 0)
FROM
        #gross                        g
    JOIN
        #gross_aggregated_by_timecard gt
            ON g.timecard_header_id = gt.timecard_header_id;

UPDATE
        g
SET
        g.amount_401k = ROUND(g.gross_wage_percent * w4s.amount, 2)
FROM
        #gross    g
    JOIN
        #401ks125 w4s
            ON g.timecard_header_id = w4s.timecard_header_id
WHERE
        w4s.is_401k = 1
        AND ISNULL(is_foreign_work_location, 0) = 0
        AND g.work_state NOT IN (
                                    'PA', 'NJ'
                                );


UPDATE
        g
SET
        g.s125 = ROUND(g.gross_wage_percent * w4s.amount, 2)
FROM
        #gross    g
    JOIN
        #401ks125 w4s
            ON g.timecard_header_id = w4s.timecard_header_id
WHERE
        w4s.is_s125 = 1
        AND ISNULL(is_foreign_work_location, 0) = 0;

DROP TABLE IF EXISTS #gross_work_states;
SELECT
     pay_sheet_id,
     work_state
INTO #gross_work_states
FROM
     #gross
ORDER BY
     pay_sheet_id,
     work_state;

DROP TABLE IF EXISTS #gross_work_states_by_pay_sheet;
SELECT
     pay_sheet_id,
     STUFF(
         (
             SELECT DISTINCT
                    CONCAT(', ', work_state)
             FROM
                    #gross ig
             WHERE
                    ig.pay_sheet_id = g.pay_sheet_id
             FOR XML PATH('')
         ), 1, 1, ''
          ) AS work_states
INTO #gross_work_states_by_pay_sheet
FROM
     #gross g;

DROP TABLE IF EXISTS #batches;
SELECT
     Pay_Sheet_Id,
     STUFF(
         (
             SELECT DISTINCT
                    CONCAT(', ', ig.Batch_Id)
             FROM
                    CapsPay.Tc_Timecard_Header ig
             WHERE
                    ig.Pay_Sheet_Id = g.Pay_Sheet_Id
             FOR XML PATH('')
         ), 1, 1, ''
          ) AS batch
INTO #batches
FROM
     #employees g;

UPDATE
        emp
SET
        emp.taxable_wages = ISNULL(fed.g, 0.00)
FROM
        #employees    emp
    JOIN
        #grossbycheck fed
            ON emp.Pay_Sheet_Id = fed.pay_sheet_id;

UPDATE
        emp
SET
        emp.fed_wages = ISNULL(fed.f, 0.00)
FROM
        #employees  emp
    JOIN
        #fedbycheck fed
            ON emp.Pay_Sheet_Id = fed.Pay_Sheet_Id;

UPDATE
        emp
SET
        emp.state_wages = ISNULL(fed.statewages, 0.00)
FROM
        #employees     emp
    JOIN
        #statebycheck2 fed
            ON emp.Pay_Sheet_Id = fed.Pay_Sheet_Id;

UPDATE
        emp
SET
        emp.wages401k = ISNULL(fed.fs, 0.00)
FROM
        #employees   emp
    JOIN
        #401kbycheck fed
            ON emp.Pay_Sheet_Id = fed.pay_sheet_id;

UPDATE
        emp
SET
        emp.s125_wages = ISNULL(fed.fs125, 0.00)
FROM
        #employees   emp
    JOIN
        #s125bycheck fed
            ON emp.Pay_Sheet_Id = fed.pay_sheet_id;

UPDATE
        emp
SET
        emp.work_states = g.work_states
FROM
        #employees                      emp
    JOIN
        #gross_work_states_by_pay_sheet g
            ON g.pay_sheet_id = emp.Pay_Sheet_Id;

UPDATE
        emp
SET
        emp.batch = g.batch
FROM
        #employees emp
    JOIN
        #batches   g
            ON g.Pay_Sheet_Id = emp.Pay_Sheet_Id;

UPDATE
        emp
SET
        emp.isfedwithholded = CASE
                                  WHEN g.fedwth != 0
                                      THEN
                                      1
                                  ELSE
                                      0
                              END
FROM
        #employees emp
    JOIN
        #fedwages  g
            ON g.Pay_Sheet_Id = emp.Pay_Sheet_Id;


UPDATE
    emp
SET
    emp.fedWageMatch = 1
FROM
    #employees emp
WHERE
    emp.fedWageMatch = 0
    AND emp.taxable_wages = 0
    AND emp.fed_wages = 0
    AND emp.isfedwithholded = 0;

UPDATE
    emp
SET
    emp.fedWageMatch = 1
FROM
    #employees emp
WHERE
    ISNULL(emp.taxable_wages, 0.00)
    - IIF(emp.work_states LIKE '%PA%' OR emp.work_states LIKE '%NJ%', 0.00, ISNULL(wages401k, 0.00))
    - ISNULL(s125_wages, 0.00) = ISNULL(emp.fed_wages, 0.00)
    AND fedWageMatch = 0;

--stateFedWageMatch
UPDATE
        emp
SET
        emp.stateFedWageMatch = 1
FROM
        #employees     emp
    JOIN
        #fedbycheck    fed
            ON emp.Pay_Sheet_Id = fed.Pay_Sheet_Id
    JOIN
        #statebycheck2 statewage
            ON statewage.Pay_Sheet_Id = fed.Pay_Sheet_Id
WHERE
        ISNULL(fed.f, 0.00) = ISNULL(statewage.statewages, 0.00)
        AND emp.stateFedWageMatch = 0;

UPDATE
    emp
SET
    emp.stateFedWageMatch = 1
FROM
    #employees emp
WHERE
    ISNULL(emp.fed_wages, 0.00) = ISNULL(emp.state_wages, 0.00)
    AND emp.stateFedWageMatch = 0;


UPDATE
    emp
SET
    emp.stateFedWageMatch = 1
FROM
    #employees emp
WHERE
    ISNULL(emp.fed_wages, 0.00) = (ISNULL(emp.state_wages, 0.00) - ISNULL(emp.wages401k, 0.00))
    AND stateFedWageMatch = 0
    AND EXISTS
    (
        SELECT
            1
        FROM
            #gross_work_states gs
        WHERE
            gs.pay_sheet_id = emp.Pay_Sheet_Id
            AND gs.work_state IN (
                                     'PA', 'NJ'
                                 )
    );


UPDATE
    emp
SET
    emp.stateFedWageMatch = 1
FROM
    #employees emp
WHERE
    stateFedWageMatch = 0
    AND res_state = 'OR'
    AND state_wages = fed_wages * 2;


;WITH paandnjstatewages
AS (   SELECT
           emp.Pay_Sheet_Id
       FROM
           #employees emp
       WHERE
           emp.stateFedWageMatch = 0
           AND NOT EXISTS
           (
               SELECT
                   1
               FROM
                   #gross g
               WHERE
                   g.is_foreign_work_location = 1
                   AND g.pay_sheet_id = emp.Pay_Sheet_Id
           )
           AND EXISTS
           (
               SELECT
                   1
               FROM
                   #gross ig
               WHERE
                   ig.pay_sheet_id = emp.Pay_Sheet_Id
                   AND ig.work_state IN (
                                            'NJ', 'PA'
                                        )
           )),
      paandnjcalculatedstatewages
AS (   SELECT  DISTINCT
               g.pay_sheet_id,
               g.timecard_header_id,
               g.work_state,
               (g.gross - ROUND((g.gross / gt.gross), 2) * ISNULL(   (CASE
                                                                          WHEN g.work_state NOT IN (
                                                                                                       'PA', 'NJ'
                                                                                                   )
                                                                               AND wg401s.is_401k = 1
                                                                              THEN
                                                                              wg401s.amount
                                                                          ELSE
                                                                              0
                                                                      END
                                                                     ), 0
                                                                 ) - ROUND((g.gross / gt.gross), 2)
                * ISNULL(   (CASE
                                 WHEN s125.is_s125 = 1
                                     THEN
                                     s125.amount
                                 ELSE
                                     0
                             END
                            ), 0
                        )
               ) - ISNULL(s.stagewages, 0) AS amount_calculated_on
       FROM
               paandnjstatewages             e
           JOIN
               #gross                        g
                   ON g.pay_sheet_id = e.Pay_Sheet_Id
           JOIN
               #gross_aggregated_by_timecard gt
                   ON gt.timecard_header_id = g.timecard_header_id
           LEFT JOIN
               #statewagesbytimecard         s
                   ON s.Pay_Sheet_Id = g.pay_sheet_id
                      AND g.work_state = s.State
                      AND s.Timecard_Header_Id = g.timecard_header_id
           LEFT JOIN
               #401ks125                     wg401s
                   ON wg401s.pay_sheet_id = g.pay_sheet_id
                      AND wg401s.timecard_header_id = g.timecard_header_id
                      AND wg401s.is_401k = 1
           LEFT JOIN
               #401ks125                     s125
                   ON s125.pay_sheet_id = g.pay_sheet_id
                      AND s125.timecard_header_id = g.timecard_header_id
                      AND s125.is_s125 = 1)
UPDATE
    emp
SET
    emp.stateFedWageMatch = 1
FROM
    #employees emp
WHERE
    EXISTS
    (
        SELECT
                1
        FROM
                paandnjcalculatedstatewages panj
            JOIN
                paandnjstatewages           panjsw
                    ON panjsw.Pay_Sheet_Id = panj.pay_sheet_id
        WHERE
                emp.Pay_Sheet_Id = panj.pay_sheet_id
        GROUP BY
                panj.pay_sheet_id
        HAVING
                SUM(panj.amount_calculated_on) = 0.00
    );

UPDATE
    emp
SET
    emp.stateFedWageMatch = 1
FROM
    #employees emp
WHERE
    ISNULL(emp.fed_wages, 0.00) = (ISNULL(emp.state_wages, 0.00) - ISNULL(emp.wages401k, 0.00))
    AND stateFedWageMatch = 0
    AND EXISTS
    (
        SELECT
            1
        FROM
            #gross_work_states gs
        WHERE
            gs.pay_sheet_id = emp.Pay_Sheet_Id
            AND gs.work_state IN (
                                     'PA', 'NJ'
                                 )
    );

UPDATE
        emp
SET
        emp.stateFedWageMatch = 1
FROM
        #employees                      emp
    JOIN
        #onlypaidinforeignworklocations og
            ON og.pay_sheet_id = emp.Pay_Sheet_Id
WHERE
        emp.stateFedWageMatch = 0;

;WITH calcstatewages
AS (   SELECT
           g.pay_sheet_id,
           IIF(g.is_foreign_work_location = 1, g.res_state, g.work_state) AS state,
           SUM(g.gross)                                                   AS gross,
           SUM(g.state_tax_wages)                                         AS state_tax_wages,
           SUM(g.gross) - SUM(g.amount_401k) - SUM(g.s125)                AS derived_state_tax_wages
       FROM
           #gross g
       GROUP BY
           g.pay_sheet_id,
           IIF(g.is_foreign_work_location = 1, g.res_state, g.work_state))
UPDATE
        emp
SET
        emp.stateFedWageMatch = 1
FROM
        #employees     emp
    JOIN
        calcstatewages calc
            ON calc.pay_sheet_id = emp.Pay_Sheet_Id
WHERE
        emp.stateFedWageMatch = 0
        AND calc.state_tax_wages = calc.derived_state_tax_wages;

INSERT #ps_eor_tax
    (
        pay_sheet_id,
        timecard_header_id,
        amount_calculated_on,
        tax_type_id,
        tax_type,
        work_state,
        scenario
    )
       SELECT
               emp.Pay_Sheet_Id,
               MAX(tch.Timecard_Header_Id) AS Timecard_Header_Id,
               -1 * emp.fed_wages          AS fed_wages_difference,
               4529,
               '00-000-0000-FIT-000',
               ' '                         AS work_state,
               0
       FROM
               #employees                 emp
           JOIN
               CapsPay.Tc_Timecard_Header tch
                   ON tch.Pay_Sheet_Id = emp.Pay_Sheet_Id
                      AND tch.Is_Deleted = 0
       WHERE
               emp.fedWageMatch = 0
               AND emp.taxable_wages = 0
               AND emp.fed_wages != 0
               AND emp.isfedwithholded = 0
       GROUP BY
               emp.Pay_Sheet_Id,
               emp.fed_wages;

INSERT #ps_eor_tax
    (
        pay_sheet_id,
        timecard_header_id,
        amount_calculated_on,
        tax_type_id,
        tax_type,
        work_state,
        scenario
    )
       SELECT  DISTINCT
               emp.Pay_Sheet_Id,
               tch.Timecard_Header_Id,
               ISNULL(emp.taxable_wages, 0.00)
               - IIF(emp.work_states LIKE '%PA%' OR emp.work_states LIKE '%NJ%', 0.00, ISNULL(wages401k, 0.00))
               - ISNULL(s125_wages, 0.00) - emp.fed_wages AS fed_wages_difference,
               4529,
               '00-000-0000-FIT-000',
               ' '                                        AS work_state,
               0
       FROM
               #employees                 emp
           JOIN
               CapsPay.Tc_Timecard_Header tch
                   ON tch.Pay_Sheet_Id = emp.Pay_Sheet_Id
                      AND tch.Is_Deleted = 0
       WHERE
               fedWageMatch = 0
               AND emp.taxable_wages != 0
               AND NOT (emp.s125_wages < 0);
WITH fedzerostatenotzero
AS (   SELECT
           *
       FROM
           #employees
       WHERE
           stateFedWageMatch = 0
           AND fed_wages = 0
           AND state_wages != 0),
     scenario1
AS (   SELECT
               emp.*,
               g.timecard_header_id,
               g.gross,
               g.work_state
       FROM
               fedzerostatenotzero fedzstatenz
           JOIN
               #employees          emp
                   ON emp.Pay_Sheet_Id = fedzstatenz.Pay_Sheet_Id
           JOIN
               #gross              g
                   ON g.pay_sheet_id = emp.Pay_Sheet_Id
       WHERE
               NOT EXISTS
           (
               SELECT
                       1
               FROM
                       #statewages                sw
                   JOIN
                       CapsPay.Tc_Timecard_Header tch
                           ON tch.Pay_Sheet_Id = sw.Pay_Sheet_Id
                              AND tch.Is_Deleted = 0
                   JOIN
                       CapsPay.Ps_Eor_Tax         tax
                           ON tax.Timecard_Header_Id = tch.Timecard_Header_Id
                              AND tax.Is_Deleted = 0
               WHERE
                       g.pay_sheet_id = sw.Pay_Sheet_Id
                       AND tax.Tax_Type LIKE '%-SIT-%'
                       AND g.timecard_header_id = tax.Timecard_Header_Id
           )
               AND emp.state_wages = g.gross * -1)
INSERT #ps_eor_tax
    (
        pay_sheet_id,
        timecard_header_id,
        amount_calculated_on,
        tax_type_id,
        tax_type,
        work_state,
        scenario
    )
       SELECT
               fs.Pay_Sheet_Id,
               fs.timecard_header_id,
               fs.gross,
               pt.Tax_Type_Id,
               pt.Tax_Type,
               fs.work_state,
               1
       FROM
               scenario1           fs
           JOIN
               CapsPay.Pr_Tax_Type pt
                   ON fs.work_state = pt.State
                      AND pt.Tax_Type LIKE '%-SIT-%'
                      AND pt.Symmetry_Id > 0
                      AND pt.Tax_Type NOT LIKE '%-SIT-CORP%';

/*
--match these two
    SELECT *--,IIF(fed_wages=(state_wages-wages401k-s125_wages),'Yes','NO') AS matchesafterpretaxwages
    FROM #employees
    WHERE stateFedWageMatch=0


    AND IIF(fed_wages=(state_wages-wages401k-s125_wages),'Yes','NO')='Yes'

*/

;
WITH reducedstatewages
AS (   SELECT
           *
       FROM
           #employees emp
       WHERE
           emp.stateFedWageMatch = 0
           AND IIF(emp.fed_wages = (emp.state_wages - emp.wages401k - emp.s125_wages), 'Yes', 'NO') = 'Yes'
           AND NOT EXISTS
           (
               SELECT
                   1
               FROM
                   #gross_work_states gs
               WHERE
                   gs.pay_sheet_id = emp.Pay_Sheet_Id
                   AND gs.work_state IN (
                                            'pa', 'NJ'
                                        )
           )),
     singlestatereducedstatewages
AS (   SELECT
               reswg.Pay_Sheet_Id
       FROM
               reducedstatewages reswg
           JOIN
               #statewages       sw
                   ON sw.Pay_Sheet_Id = reswg.Pay_Sheet_Id
       GROUP BY
               reswg.Pay_Sheet_Id
       HAVING
               COUNT(DISTINCT sw.State) = 1),
     scenario2
AS (   SELECT
               emp.Pay_Sheet_Id,
               emp.state_wages,
               emp.state_wages - ISNULL(emp.wages401k, 0.00) - ISNULL(emp.s125_wages, 0.00) AS amount_calculated_on
       FROM
               singlestatereducedstatewages swrswg
           JOIN
               #employees                   emp
                   ON emp.Pay_Sheet_Id = swrswg.Pay_Sheet_Id)
INSERT INTO #ps_eor_tax
    (
        pay_sheet_id,
        timecard_header_id,
        amount_calculated_on,
        tax_type_id,
        tax_type,
        work_state,
        scenario
    )
            SELECT  DISTINCT
                    g.pay_sheet_id,
                    g.timecard_header_id,
                    swgp.amount_calculated_on,
                    pt.Tax_Type_Id,
                    pt.Tax_Type,
                    g.work_state,
                    2
            FROM
                    #gross              g
                JOIN
                    scenario2           swgp
                        ON swgp.Pay_Sheet_Id = g.pay_sheet_id
                JOIN
                    #statewages         sw
                        ON sw.Pay_Sheet_Id = g.pay_sheet_id
                JOIN
                    CapsPay.Pr_Tax_Type pt
                        ON pt.State = sw.State
                           AND pt.Tax_Type LIKE '%-SIT-%'
                           AND pt.Symmetry_Id > 0
            WHERE
                    g.work_state = sw.State;

;WITH scenario3
AS (   SELECT
           *
       FROM
           #employees
       WHERE
           stateFedWageMatch = 0
           AND wages401k = 0
           AND s125_wages = 0
           AND state_wages = 0)
INSERT INTO #ps_eor_tax
    (
        pay_sheet_id,
        timecard_header_id,
        amount_calculated_on,
        tax_type_id,
        tax_type,
        work_state,
        scenario
    )
            SELECT  DISTINCT
                    g.pay_sheet_id,
                    g.timecard_header_id,
                    g.gross AS amount_calculated_on,
                    pt.Tax_Type_Id,
                    pt.Tax_Type,
                    g.work_state,
                    3
            FROM
                    #gross              g
                JOIN
                    scenario3           s3
                        ON g.pay_sheet_id = s3.Pay_Sheet_Id
                JOIN
                    CapsPay.Pr_Tax_Type pt
                        ON g.work_state = pt.State
                           AND pt.Tax_Type LIKE '%-SIT-%'
                           AND pt.Symmetry_Id > 0;

;WITH scenario4
AS (   SELECT  DISTINCT
               g.pay_sheet_id,
               g.timecard_header_id,
               IIF(g.is_foreign_work_location = 1, g.res_state, g.work_state) AS work_state,
               (g.gross - ROUND((g.gross / gt.gross), 2) * ISNULL(   (CASE
                                                                          WHEN g.work_state NOT IN (
                                                                                                       'PA', 'NJ'
                                                                                                   )
                                                                               AND wg401s.is_401k = 1
                                                                              THEN
                                                                              wg401s.amount
                                                                          ELSE
                                                                              0
                                                                      END
                                                                     ), 0
                                                                 ) - ROUND((g.gross / gt.gross), 2)
                * ISNULL(   (CASE
                                 WHEN s125.is_s125 = 1
                                     THEN
                                     s125.amount
                                 ELSE
                                     0
                             END
                            ), 0
                        )
               ) - ISNULL(s.stagewages, 0)                                    AS amount_calculated_on
       FROM
               #employees                    e
           JOIN
               #gross                        g
                   ON g.pay_sheet_id = e.Pay_Sheet_Id
           JOIN
               #gross_aggregated_by_timecard gt
                   ON gt.timecard_header_id = g.timecard_header_id
           LEFT JOIN
               #statewagesbytimecard         s
                   ON s.Pay_Sheet_Id = g.pay_sheet_id
                      AND g.work_state = s.State
                      AND s.Timecard_Header_Id = g.timecard_header_id
           LEFT JOIN
               #401ks125                     wg401s
                   ON wg401s.pay_sheet_id = g.pay_sheet_id
                      AND wg401s.timecard_header_id = g.timecard_header_id
                      AND wg401s.is_401k = 1
           LEFT JOIN
               #401ks125                     s125
                   ON s125.pay_sheet_id = g.pay_sheet_id
                      AND s125.timecard_header_id = g.timecard_header_id
                      AND s125.is_s125 = 1
       WHERE
               e.stateFedWageMatch = 0
               AND e.fed_wages != e.state_wages)
INSERT INTO #ps_eor_tax
    (
        pay_sheet_id,
        timecard_header_id,
        amount_calculated_on,
        tax_type_id,
        tax_type,
        work_state,
        scenario
    )
            SELECT  DISTINCT
                    s3.pay_sheet_id,
                    s3.timecard_header_id,
                    s3.amount_calculated_on AS amount_calculated_on,
                    pt.Tax_Type_Id,
                    pt.Tax_Type,
                    s3.work_state,
                    4
            FROM
                    scenario4           s3
                JOIN
                    CapsPay.Pr_Tax_Type pt
                        ON s3.work_state = pt.State
                           AND pt.Tax_Type LIKE '%-SIT-%'
                           AND pt.Symmetry_Id > 0;

;WITH scenario5
AS (   SELECT DISTINCT
              emp.Pay_Sheet_Id,
              emp.fed_wages - emp.state_wages AS amountcalculatedon
       FROM
              #employees emp
       WHERE
              emp.stateFedWageMatch = 0
              AND emp.fed_wages - emp.state_wages <= 0.5
              AND emp.fed_wages - emp.state_wages >= -0.5),
      scenario5results
AS (   SELECT
               g.pay_sheet_id,
               MAX(g.timecard_header_id) AS timecard_header_id,
               MAX(g.work_state)         AS work_state,
               sc.amountcalculatedon
       FROM
               #employees e
           JOIN
               scenario5  sc
                   ON sc.Pay_Sheet_Id = e.Pay_Sheet_Id
           JOIN
               #gross     g
                   ON g.pay_sheet_id = e.Pay_Sheet_Id
       WHERE
               e.stateFedWageMatch = 0
               AND NOT EXISTS
           (
               SELECT
                   1
               FROM
                   #ps_eor_tax tax
               WHERE
                   g.timecard_header_id = tax.timecard_header_id
                   AND tax.work_state = g.work_state
           )
       GROUP BY
               g.pay_sheet_id,
               sc.amountcalculatedon)
INSERT INTO #ps_eor_tax
    (
        pay_sheet_id,
        timecard_header_id,
        amount_calculated_on,
        tax_type_id,
        tax_type,
        work_state,
        scenario
    )
            SELECT  DISTINCT
                    s3.pay_sheet_id,
                    s3.timecard_header_id,
                    s3.amountcalculatedon AS amount_calculated_on,
                    pt.Tax_Type_Id,
                    pt.Tax_Type,
                    s3.work_state,
                    5
            FROM
                    scenario5results    s3
                JOIN
                    CapsPay.Pr_Tax_Type pt
                        ON s3.work_state = pt.State
                           AND pt.Tax_Type LIKE '%-SIT-%'
                           AND pt.Symmetry_Id > 0;

;WITH scenario6
AS (   SELECT DISTINCT
              emp.Pay_Sheet_Id
       FROM
              #employees emp
       WHERE
              emp.stateFedWageMatch = 0
              AND EXISTS
           (
               SELECT
                   1
               FROM
                   #gross g
               WHERE
                   g.pay_sheet_id = emp.Pay_Sheet_Id
                   AND g.is_foreign_work_location = 1
           )),
      scenario6gross
AS (   SELECT
               g.pay_sheet_id,
               g.timecard_header_id,
               SUM(g.gross) AS gross,
               g.res_state
       FROM
               scenario6 six
           JOIN
               #gross    g
                   ON g.pay_sheet_id = six.Pay_Sheet_Id
       WHERE
               g.is_foreign_work_location = 1
       GROUP BY
               g.pay_sheet_id,
               g.timecard_header_id,
               g.res_state),
      scenario6pretaxded
AS (   SELECT
               pretax.timecard_header_id,
               SUM(pretax.amount) AS amount,
               pretax.is_401k,
               pretax.is_s125
       FROM
               scenario6 six
           JOIN
               #401ks125 pretax
                   ON pretax.pay_sheet_id = six.Pay_Sheet_Id
       GROUP BY
               pretax.timecard_header_id,
               pretax.is_401k,
               pretax.is_s125),
      scenario6results
AS (   SELECT
               sixg.pay_sheet_id,
               sixg.timecard_header_id AS timecard_header_id,
               sixg.res_state          AS work_state,
               sixg.gross - ROUND((sixg.gross / gt.gross), 2) * (CASE
                                                                     WHEN sixp.is_401k = 1
                                                                         THEN
               (CASE
                    WHEN sixg.res_state IN (
                                               'PA', 'NJ'
                                           )
                        THEN
                        0
                    ELSE
                        sixp.amount
                END
               )
                                                                     ELSE
                                                                         0
                                                                 END
                                                                ) - ROUND((sixg.gross / gt.gross), 2)
               * (CASE
                      WHEN sixp.is_s125 = 1
                          THEN
                          sixp.amount
                      ELSE
                          0
                  END
                 )                     AS amountcalculatedon
       FROM
               scenario6                     six
           JOIN
               scenario6gross                sixg
                   ON sixg.pay_sheet_id = six.Pay_Sheet_Id
           JOIN
               #gross_aggregated_by_timecard gt
                   ON gt.timecard_header_id = sixg.timecard_header_id
           LEFT JOIN
               scenario6pretaxded            sixp
                   ON sixp.timecard_header_id = sixg.timecard_header_id)
INSERT INTO #ps_eor_tax
    (
        pay_sheet_id,
        timecard_header_id,
        amount_calculated_on,
        tax_type_id,
        tax_type,
        work_state,
        scenario
    )
            SELECT  DISTINCT
                    s3.pay_sheet_id,
                    s3.timecard_header_id,
                    s3.amountcalculatedon AS amount_calculated_on,
                    pt.Tax_Type_Id,
                    pt.Tax_Type,
                    s3.work_state,
                    5
            FROM
                    scenario6results    s3
                JOIN
                    CapsPay.Pr_Tax_Type pt
                        ON s3.work_state = pt.State
                           AND pt.Tax_Type LIKE '%-SIT-%'
                           AND pt.Symmetry_Id > 0;

;WITH scenario7
AS (   SELECT  DISTINCT
               e.Pay_Sheet_Id              AS pay_sheet_id,
               s.Timecard_Header_Id        AS timecard_header_id,
               s.State                     AS work_state,
               (ISNULL(g.gross, 0.00)
                - ROUND(IIF(ISNULL(g.gross, 0.00) = 0, 0, (ISNULL(g.gross, 0.00)) / ISNULL(gt.gross, 0.00)), 2)
                * ISNULL(   (CASE
                                 WHEN ISNULL(g.work_state, s.State) NOT IN (
                                                                               'PA', 'NJ'
                                                                           )
                                      AND wg401s.is_401k = 1
                                     THEN
                                     wg401s.amount
                                 ELSE
                                     0
                             END
                            ), 0
                        ) - ROUND(IIF(ISNULL(g.gross, 0.00) = 0, 0, (ISNULL(g.gross, 0.00)) / ISNULL(gt.gross, 0.00)), 2)
                * ISNULL(   (CASE
                                 WHEN s125.is_s125 = 1
                                     THEN
                                     s125.amount
                                 ELSE
                                     0
                             END
                            ), 0
                        )
               ) - ISNULL(s.stagewages, 0) AS amount_calculated_on
       FROM
               #employees                    e
           JOIN
               #statewagesbytimecard         s
                   ON s.Pay_Sheet_Id = e.Pay_Sheet_Id
           LEFT JOIN
               #gross                        g
                   ON g.pay_sheet_id = e.Pay_Sheet_Id
                      AND g.work_state = s.State
                      AND s.Timecard_Header_Id = g.timecard_header_id
           LEFT JOIN
               #gross_aggregated_by_timecard gt
                   ON gt.timecard_header_id = g.timecard_header_id
           LEFT JOIN
               #401ks125                     wg401s
                   ON wg401s.pay_sheet_id = g.pay_sheet_id
                      AND wg401s.timecard_header_id = g.timecard_header_id
                      AND wg401s.is_401k = 1
           LEFT JOIN
               #401ks125                     s125
                   ON s125.pay_sheet_id = g.pay_sheet_id
                      AND s125.timecard_header_id = g.timecard_header_id
                      AND s125.is_s125 = 1
       WHERE
               e.stateFedWageMatch = 0
               AND e.fed_wages != e.state_wages)
INSERT INTO #ps_eor_tax
    (
        pay_sheet_id,
        timecard_header_id,
        amount_calculated_on,
        tax_type_id,
        tax_type,
        work_state,
        scenario
    )
            SELECT  DISTINCT
                    s3.pay_sheet_id,
                    s3.timecard_header_id,
                    s3.amount_calculated_on AS amount_calculated_on,
                    pt.Tax_Type_Id,
                    pt.Tax_Type,
                    s3.work_state,
                    4
            FROM
                    scenario7           s3
                JOIN
                    CapsPay.Pr_Tax_Type pt
                        ON s3.work_state = pt.State
                           AND pt.Tax_Type LIKE '%-SIT-%'
                           AND pt.Symmetry_Id > 0;

DELETE FROM
#ps_eor_tax
WHERE
    amount_calculated_on = 0.00;
WITH rownum
AS (   SELECT
           tax.pay_sheet_id,
           tax.timecard_header_id,
           tax.amount_calculated_on,
           tax.tax_type_id,
           tax.tax_type,
           tax.work_state,
           ROW_NUMBER() OVER (PARTITION BY
                                  pay_sheet_id,
                                  timecard_header_id,
                                  tax_type_id,
                                  work_state
                              ORDER BY
                                  tax.amount_calculated_on
                             ) AS rownum
       FROM
           #ps_eor_tax tax)
UPDATE
        tax
SET
        tax.rownum = rownum.rownum
FROM
        #ps_eor_tax tax
    JOIN
        rownum
            ON rownum.pay_sheet_id = tax.pay_sheet_id
               AND rownum.tax_type_id = tax.tax_type_id
               AND rownum.timecard_header_id = tax.timecard_header_id
               AND rownum.work_state = tax.work_state;



/*
INSERT INTO CapsPay.Ps_Eor_Tax
    (
        Timecard_Header_Id,
        Tax_Type_Id,
        State_W4_Effective_Date,
        Is_Employee_Tax,
        Is_Supplemental_Pay,
        Is_Pending,
        Country,
        State,
        Amount,
        Amount_Calculated_On,
        Taxable_Amount,
        Tax_Rate,
        Geocode,
        Pay_Year_Month,
        Orig_Pay_Year_Month,
        Tax_Type,
        Is_Deleted,
        Update_Count,
        Created_On,
        Updated_On,
        Updated_By,
        Timecard_Header_Void_Id,
        Is_Courtesy_Tax,
        Is_Tax_Relief
    )
	*/
SELECT
        MAX(tax.timecard_header_id) AS Timecard_Header_Id,
        tax.tax_type_id,
        NULL                        AS State_W4_Effective_Date,
        1                           AS Is_Employee_Tax,
        0                           AS Is_Supplemental_Pay,
        0                           AS Is_Pending,
        'US'                        AS Country,
        tax.work_state              State,
        0                           AS Amount,
        tax.amount_calculated_on    Amount_Calculated_On,
        0                           AS Taxable_Amount,
        0                           AS Tax_Rate,
        NULL                        AS Geocode,
        ps.Pay_Year_Month           AS Pay_Year_Month,
        ps.Pay_Year_Month           AS Orig_Pay_Year_Month,
        tax.tax_type                AS Tax_Type,
        0                           AS Is_Deleted,
        0                           AS Update_Count,
        GETDATE()                   AS Created_On,
        GETDATE()                   AS Updated_On,
        10347                       AS Updated_By,
        NULL                        AS Timecard_Header_Void_Id,
        0                           AS Is_Courtesy_Tax,
        0                           AS Is_Tax_Relief
FROM
        #ps_eor_tax          tax
    JOIN
        CapsPay.Ps_Pay_Sheet ps
            ON ps.Pay_Sheet_Id = tax.pay_sheet_id
               AND ps.Is_Deleted = 0
    JOIN
        #employees           emp
            ON tax.pay_sheet_id = emp.Pay_Sheet_Id
               AND
                   (
                       emp.fedWageMatch = 0
                       OR emp.stateFedWageMatch = 0
                   )
WHERE
        tax.rownum = 1
        AND tax.amount_calculated_on != 0
GROUP BY
        tax.tax_type_id,
        tax.work_state,
        tax.amount_calculated_on,
        ps.Pay_Year_Month,
        ps.Pay_Year_Month,
        tax.tax_type,
        ps.Pay_Sheet_Id;


SELECT
    *,
    fed_wages - state_wages AS diff,
    CASE
        WHEN EXISTS
                 (
                     SELECT
                         1
                     FROM
                         #gross g
                     WHERE
                         g.pay_sheet_id = e.pay_sheet_id
                         AND g.is_foreign_work_location = 1
                 )
            THEN
            1
        ELSE
            0
    END                     AS is_paid_in_foreign_work_location
FROM
    #employees e
WHERE
    (
        e.fedWageMatch = 0
        OR e.stateFedWageMatch = 0
    )
ORDER BY
    e.Pay_Sheet_Id;




