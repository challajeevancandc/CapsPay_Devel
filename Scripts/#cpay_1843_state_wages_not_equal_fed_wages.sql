DECLARE @ssn VARCHAR(20)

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
        ps.Employee_Type_Id,
        ps.Check_Number,
        ps.Pay_Date,
        ps.Pay_Sheet_Id,
        addr.State AS res_state,
        addr.Country,
        ps.Invoice_Group_Id,
        ig.Eor_Id,
        0 AS stateFedWageMatch,
        CONVERT(DECIMAL(36,2),0.00) AS fed_wages,
        CONVERT(DECIMAL(36,2),0.00) AS state_wages,
        CONVERT(DECIMAL(36,2),0.00) AS wages401k,
        CONVERT(DECIMAL(36,2),0.00) AS s125_wages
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
WHERE
        ps.Is_Deleted = 0
        AND ps.Employee_Type_Id != 2
        AND YEAR(ps.Pay_Date) = 2024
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
                        ON projloc.Location_Id = tch.Project_Location_Id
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



DROP TABLE IF EXISTS #fedwages;
SELECT
        tch.Ssn,
        tch.Check_Number,
        tax.Tax_Type_Id,
        SUM(tax.Amount_Calculated_On) AS fedwages,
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

CREATE INDEX ixfed
    ON #fedwages (Check_Number, Ssn, Pay_Sheet_Id);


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

    DROP TABLE IF EXISTS #grossbycheck
    SELECT
               e.Eor_Employee_Id,
               g.pay_sheet_id,
               e.Check_Number,
               SUM(gross) AS g
               INTO #grossbycheck
       FROM
               #gross     g
           JOIN
               #employees e
                   ON e.Pay_Sheet_Id = g.pay_sheet_id
       GROUP BY
               e.Eor_Employee_Id,
               g.pay_sheet_id,
               g.pay_sheet_id,
               e.Check_Number


               DROP TABLE IF EXISTS #fedbycheck

               SELECT
               e.Eor_Employee_Id,
               f.Pay_Sheet_Id,
               e.Check_Number,
               SUM(fedwages) AS f
               INTO #fedbycheck
       FROM
               #fedwages  f
           JOIN
               #employees e
                   ON e.Pay_Sheet_Id = f.Pay_Sheet_Id
       GROUP BY
               e.Eor_Employee_Id,
               f.Pay_Sheet_Id,
               e.Check_Number

               DROP TABLE IF EXISTS #statebycheck
        SELECT
               e.Eor_Employee_Id,
               s.Pay_Sheet_Id,
               e.Check_Number,
               CASE WHEN s.State IN ('PA','NJ') THEN 1 ELSE 0 END isstatenotreduce401k,
               SUM(stagewages) AS s
               INTO #statebycheck
       FROM
               #statewages s
           JOIN
               #employees  e
                   ON e.Pay_Sheet_Id = s.Pay_Sheet_Id
       GROUP BY
               e.Eor_Employee_Id,
               s.Pay_Sheet_Id,
               e.Check_Number,
               CASE WHEN s.State IN ('PA','NJ') THEN 1 ELSE 0 END

               DROP TABLE IF EXISTS #401kbycheck
                SELECT
               e.Eor_Employee_Id,
               fs.pay_sheet_id,
               e.Check_Number,
               SUM(fs.amount) AS fs
               INTO #401kbycheck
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
               e.Check_Number

               DROP TABLE IF EXISTS #s125bycheck
 SELECT
               e.Eor_Employee_Id,
               fs.pay_sheet_id,
               e.Check_Number,
               SUM(fs.amount) AS fs125
               INTO #s125bycheck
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
               e.Check_Number


               DROP TABLE IF EXISTS #reducedstatewages
SELECT os.Eor_Employee_Id,
          os.Pay_Sheet_Id,
          os.Check_Number,
          SUM(CASE WHEN os.isstatenotreduce401k=1 AND ISNULL(o4.fs,0.00)!=0.00 THEN os.s ELSE os.s-ISNULL(o4.fs,0.00) END) AS s
          INTO #reducedstatewages
FROM #statebycheck os
LEFT JOIN #401kbycheck o4 ON o4.pay_sheet_id = os.Pay_Sheet_Id
GROUP BY os.Eor_Employee_Id,
          os.Pay_Sheet_Id,
          os.Check_Number

          DROP TABLE IF EXISTS #statebycheck2
          SELECT Eor_Employee_Id,Pay_Sheet_Id,Check_Number,SUM(s) AS statewages
          INTO #statebycheck2
          FROM #statebycheck
          GROUP BY Eor_Employee_Id,Pay_Sheet_Id,Check_Number

UPDATE emp SET emp.fed_wages=ISNULL(fed.f,0.00)
FROM #employees emp
JOIN #fedbycheck fed ON emp.Pay_Sheet_Id=fed.Pay_Sheet_Id

UPDATE emp SET emp.state_wages=ISNULL(fed.statewages,0.00)
FROM #employees emp
JOIN #statebycheck2 fed ON emp.Pay_Sheet_Id=fed.Pay_Sheet_Id

UPDATE emp SET emp.wages401k=ISNULL(fed.fs,0.00)
FROM #employees emp
JOIN #401kbycheck fed ON emp.Pay_Sheet_Id=fed.Pay_Sheet_Id

UPDATE emp SET emp.s125_wages=ISNULL(fed.fs125,0.00)
FROM #employees emp
JOIN #s125bycheck fed ON emp.Pay_Sheet_Id=fed.Pay_Sheet_Id
          
--stateFedWageMatch
UPDATE emp SET emp.stateFedWageMatch=1
FROM #employees emp
JOIN #fedbycheck fed ON emp.Pay_Sheet_Id=fed.Pay_Sheet_Id
JOIN #statebycheck2 statewage ON statewage.Pay_Sheet_Id = fed.Pay_Sheet_Id
WHERE ISNULL(fed.f,0.00)=ISNULL(statewage.statewages,0.00)




/*
DROP TABLE IF EXISTS #results;



SELECT
        emp.Ssn,
        emp.Last_Name,
        emp.First_Name,
        emp.Eor_Employee_Id,
        emp.Eor_Id,
        emp.res_state,
        g.Check_Number,
        g.pay_sheet_id,
        g.g                       AS gross,
        f.f                       AS fedwage,
        s.s                       AS statewage,
        ISNULL(fs.fs, 0.00)       AS "401k",
        ISNULL(fs125.fs125, 0.00) AS "s125"
INTO    #results
FROM
        #employees   emp
    JOIN
        #grossbycheck g
            ON g.pay_sheet_id = emp.Pay_Sheet_Id
    LEFT JOIN
        #statebycheck s
            ON s.Eor_Employee_Id = g.Eor_Employee_Id
               AND s.Pay_Sheet_Id = g.pay_sheet_id
    LEFT JOIN
        #fedbycheck   f
            ON f.Eor_Employee_Id = g.Eor_Employee_Id
               AND f.Pay_Sheet_Id = g.pay_sheet_id
    LEFT JOIN
        #401kbycheck  fs
            ON fs.Eor_Employee_Id = g.Eor_Employee_Id
               AND fs.pay_sheet_id = g.pay_sheet_id
    LEFT JOIN
        #s125bycheck  fs125
            ON fs125.Eor_Employee_Id = g.Eor_Employee_Id
               AND fs125.pay_sheet_id = g.pay_sheet_id
WHERE emp.stateFedWageMatch=0 and
        ISNULL(f.f,0.00) - ISNULL(s.s,0.00) != 0;
        
        DROP TABLE IF EXISTS #results_copy
    SELECT *
    INTO #results_copy
    FROM #results

    SELECT *
    FROM #results
*/


/*
--match these two
    SELECT *,IIF(fed_wages=(state_wages-wages401k-s125_wages),'Yes','NO') AS matchesafterpretaxwages
    FROM #employees
    WHERE stateFedWageMatch=0
    --AND Eor_Id=1
    AND state_wages=0
    AND IIF(fed_wages=(state_wages-wages401k-s125_wages),'Yes','NO')='NO'



    SELECT *,IIF(fed_wages=(state_wages-wages401k-s125_wages),'Yes','NO') AS matchesafterpretaxwages
    FROM #employees
    WHERE stateFedWageMatch=0
    --AND Eor_Id=1
    
    AND IIF(fed_wages=(state_wages-wages401k-s125_wages),'Yes','NO')='Yes'

    */
    

     
    
/*
DECLARE @check_number BIGINT;
SET @check_number=500876258;

SELECT 'gross',*
FROM #gross g
WHERE g.check_number=@check_number

SELECT 'state',*
FROM #statewages g
WHERE g.check_number=@check_number

SELECT 'fed',*
FROM #fedwages g
WHERE g.check_number=@check_number
*/
/*
DROP TABLE IF EXISTS #onlyingrossnontaxable;
SELECT
        g.pay_sheet_id,
        g.work_state,
        g.check_number,
        emp.res_state,
        SUM(g.gross) AS gross
INTO    #onlyingrossnontaxable
FROM
        #gross          g
    JOIN
        #hasnoswtstates hs
            ON g.work_state = hs.State_Code
    JOIN
        #employees      emp
            ON emp.Pay_Sheet_Id = g.pay_sheet_id
WHERE
        NOT EXISTS
    (
        SELECT
            1
        FROM
            #statewages sw
        WHERE
            g.pay_sheet_id = sw.Pay_Sheet_Id
            AND sw.State = g.work_state
    )
        AND NOT EXISTS
    (
        SELECT
            1
        FROM
            #results r
        WHERE
            r.pay_sheet_id = g.pay_sheet_id
    )
GROUP BY
        g.pay_sheet_id,
        g.work_state,
        g.check_number,
        emp.res_state;



DROP TABLE IF EXISTS #onlyworkedinnontaxablestates;
SELECT
     pay_sheet_id
INTO #onlyworkedinnontaxablestates
FROM
     #onlyingrossnontaxable
GROUP BY
     pay_sheet_id
HAVING
     COUNT(DISTINCT work_state) = 1;

/*delete only worked in non taxable states*/
DELETE FROM
#onlyingrossnontaxable
WHERE
    pay_sheet_id IN
        (
            SELECT
                pay_sheet_id
            FROM
                #onlyworkedinnontaxablestates
        );
WITH ostp
AS (   SELECT
               o.pay_sheet_id,
               SUM(o.gross)                  AS gross,
               SUM(ISNULL(sw.stagewages, 0)) AS statewages
       FROM
               #onlyingrossnontaxable o
           LEFT JOIN
               #statewages            sw
                   ON sw.Pay_Sheet_Id = o.pay_sheet_id
                      AND o.work_state = sw.State
       GROUP BY
               o.pay_sheet_id)
INSERT INTO #results
    (
        Ssn,
        Last_Name,
        First_Name,
        Eor_Employee_Id,
        Eor_Id,
        res_state,
        Check_Number,
        pay_sheet_id,
        gross,
        fedwage,
        statewage,
        [401k],
        s125
    )
            SELECT  DISTINCT
                    emp.Ssn,
                    emp.Last_Name,
                    emp.First_Name,
                    emp.Eor_Employee_Id,
                    emp.Eor_Id,
                    emp.res_state,
                    emp.Check_Number,
                    emp.Pay_Sheet_Id,
                    os.gross                  AS gross,
                    fed.fedwages              AS fedwage,
                    os.statewages             AS statewage,
                    ISNULL(fks.amount, 0.00)  AS "401k",
                    ISNULL(s125.amount, 0.00) AS "s125"
            FROM
                    #employees emp
                JOIN
                    ostp       os
                        ON os.pay_sheet_id = emp.Pay_Sheet_Id
                LEFT JOIN
                    #fedwages  fed
                        ON fed.Pay_Sheet_Id = os.pay_sheet_id
                LEFT JOIN
                    #401ks125  fks
                        ON fks.pay_sheet_id = os.pay_sheet_id
                           AND fks.is_401k = 1
                LEFT JOIN
                    #401ks125  s125
                        ON s125.pay_sheet_id = os.pay_sheet_id
                           AND fks.is_s125 = 1
            WHERE
                    NOT EXISTS
                (
                    SELECT
                        1
                    FROM
                        #results r
                    WHERE
                        r.pay_sheet_id = os.pay_sheet_id
                );





/*oregon res state contains non-res work states wages, exclude this list from difference*/
DELETE FROM
#results
WHERE
    pay_sheet_id IN
        (
            SELECT
                r.pay_sheet_id
            FROM
                #results r
            WHERE
                r.res_state = 'OR'
                AND r.fedwage * 2 = r.statewage
        );




DROP TABLE IF EXISTS #singleworkstate;

SELECT
     g.pay_sheet_id
INTO #singleworkstate
FROM
     #gross g
WHERE
     EXISTS
    (
        SELECT
            1
        FROM
            #results r
        WHERE
            r.pay_sheet_id = g.pay_sheet_id
    )
GROUP BY
     g.pay_sheet_id
HAVING
     COUNT(DISTINCT g.work_state) = 1;

DELETE FROM
#results
WHERE
    pay_sheet_id IN
        (
            SELECT
                    g.pay_sheet_id
            FROM
                    #singleworkstate sw
                JOIN
                    #gross           g
                        ON g.pay_sheet_id = sw.pay_sheet_id
                JOIN
                    #hasnoswtstates  hsw
                        ON g.work_state = hsw.State_Code
        );


SELECT
    *
FROM
    #results;



/*

        SELECT DISTINCT dcla.Description AS deduction_class, dt.Description, '401k' deduction_type
        FROM CapsPay.Pr_Deduction_Type dt 
             INNER JOIN CapsPay.Pr_Deduction_Class dcla ON dt.Deduction_Class_Id = dcla.Deduction_Class_Id
                                                    AND dcla.is_deleted = 0
            WHERE dt.Is_deleted = 0
                                                    and dt.Description like '%401%'
                                                    AND dt.description NOT LIKE '%LOAN%'


        SELECT DISTINCT dcla.Description AS deduction_class, dt.Description, 'S125'
        FROM CapsPay.Pr_Deduction_Type dt 
             INNER JOIN CapsPay.Pr_Deduction_Class dcla ON dt.Deduction_Class_Id = dcla.Deduction_Class_Id
                                                    AND dcla.is_deleted = 0
                                                    AND ISNULL(dcla.symmetry_tax_id, 0) > 0
            WHERE dt.Is_deleted = 0
                                                    and dt.Description not like '%401%'
                                                    AND dt.description NOT LIKE '%LOAN%'

*/


/*
/*no state wages*/
SELECT 'no state wages' AS category,
g.timecard_header_id,
       g.pay_sheet_id,
       ISNULL(IIF(g.work_state='',NULL,g.work_state),g.res_state) AS work_state,
       g.res_state,
       g.check_number,
       g.is_non_taxable_state,g.is_foreign_resident,g.is_foreign_work_location,
       g.gross,s.Check_Number,s.stagewages
FROM #gross g
LEFT JOIN #statewages s ON s.Pay_Sheet_Id = g.pay_sheet_id
AND ISNULL(IIF(g.work_state='' OR g.is_foreign_work_location=1,NULL,g.work_state),g.res_state)=s.State
WHERE s.stagewages IS NULL

*/

/*
DECLARE @pay_sheet_id BIGINT=13160275
SELECT TOP 10 * FROM #gross
WHERE Pay_Sheet_Id=@pay_sheet_id
SELECT TOP 10 * FROM #fedwages
WHERE Pay_Sheet_Id=@pay_sheet_id
SELECT TOP 10 * FROM #statewages
WHERE Pay_Sheet_Id=@pay_sheet_id

SELECT TOP 10 * FROM #401ks125
WHERE Pay_Sheet_Id=@pay_sheet_id

SELECT * FROM #gross_aggregated
WHERE pay_sheet_id=@pay_sheet_id

SELECT g.timecard_header_id,
       g.pay_sheet_id,
       g.work_state,s.Check_Number,
       g.gross,s.stagewages,f.fedwages
FROM #gross g
LEFT JOIN #fedwages f ON f.Pay_Sheet_Id = g.pay_sheet_id
LEFT JOIN #statewages s ON s.Pay_Sheet_Id = g.pay_sheet_id
AND s.State=g.work_state
WHERE g.pay_sheet_id=@pay_sheet_id


*/

/*

DROP TABLE IF EXISTS #nofedstate
SELECT DISTINCT emp.*,fed.fedwages,st.stagewages
INTO #nofedstate
FROM #employees emp
LEFT JOIN #fedwages fed ON fed.Check_Number = emp.Check_Number
AND fed.Ssn = emp.Ssn
LEFT JOIN #statewages st ON st.Check_Number = emp.Check_Number
AND st.Ssn = emp.Ssn
WHERE fed.Tax_Type_Id IS NULL AND st.stagewages IS NULL


DROP TABLE IF EXISTS #nofedstatechecks
SELECT nost.Check_Number,nost.Ssn,nost.Pay_Sheet_Id
INTO #nofedstatechecks
FROM #nofedstate nost
WHERE EXISTS(SELECT 1
FROM #gross g
WHERE nost.Pay_Sheet_Id=g.pay_sheet_id
AND g.gross!=0)

GROUP BY nost.Check_Number,nost.Ssn,nost.Pay_Sheet_Id




DROP TABLE IF EXISTS #onlyfed
SELECT DISTINCT emp.*,fed.fedwages,st.stagewages
INTO #onlyfed
FROM #employees emp
LEFT JOIN #fedwages fed ON fed.Check_Number = emp.Check_Number
AND fed.Ssn = emp.Ssn
LEFT JOIN #statewages st ON st.Check_Number = emp.Check_Number
AND st.Ssn = emp.Ssn
WHERE fed.Tax_Type_Id IS NOT NULL AND st.stagewages IS NULL


DROP TABLE IF EXISTS #onlystate
SELECT DISTINCT emp.*,fed.fedwages,st.stagewages
INTO #onlystate
FROM #employees emp
LEFT JOIN #fedwages fed ON fed.Check_Number = emp.Check_Number
AND fed.Ssn = emp.Ssn
LEFT JOIN #statewages st ON st.Check_Number = emp.Check_Number
AND st.Ssn = emp.Ssn
WHERE ISNULL(fed.Tax_Type_Id,0)=0 AND ISNULL(st.stagewages,0)!=0

DROP TABLE IF EXISTS #fedmore
SELECT DISTINCT emp.*,fed.fedwages,st.stagewages
INTO #fedmore
FROM #employees emp
LEFT JOIN #fedwages fed ON fed.Check_Number = emp.Check_Number
AND fed.Ssn = emp.Ssn
LEFT JOIN #statewages st ON st.Check_Number = emp.Check_Number
AND st.Ssn = emp.Ssn
WHERE ISNULL(fed.Tax_Type_Id,0)!=0 AND  ISNULL(st.stagewages,0)!=0
AND ISNULL(fed.Tax_Type_Id,0)> ISNULL(st.stagewages,0)


DROP TABLE IF EXISTS #statemore
SELECT DISTINCT emp.*,fed.fedwages,st.stagewages
INTO #statemore
FROM #employees emp
LEFT JOIN #fedwages fed ON fed.Check_Number = emp.Check_Number
AND fed.Ssn = emp.Ssn
LEFT JOIN #statewages st ON st.Check_Number = emp.Check_Number
AND st.Ssn = emp.Ssn
WHERE ISNULL(fed.Tax_Type_Id,0)!=0 AND  ISNULL(st.stagewages,0)!=0
AND ISNULL(fed.Tax_Type_Id,0)< ISNULL(st.stagewages,0)*/
*/