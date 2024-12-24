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


UPDATE emp SET emp.stateFedWageMatch=1
FROM #employees emp
WHERE ISNULL(emp.fed_wages,0.00)=ISNULL(emp.state_wages,0.00)
AND stateFedWageMatch=0


/*
--oustanding notmatching checks
	SELECT count(*)
	FROM #employees
	WHERE stateFedWageMatch=0


*/

DROP TABLE IF EXISTS #ps_eor_tax
CREATE TABLE #ps_eor_tax
(pay_sheet_id BIGINT,
timecard_header_id BIGINT,
amount_calculated_on DECIMAL(36,2),
tax_type_id INT,
tax_type VARCHAR(1000),
work_state VARCHAR(2))




/*
--fedwages zero and state wages not equals to zero

	SELECT count(*)
	FROM #employees
	WHERE stateFedWageMatch=0
	AND fed_wages=0 AND state_wages!=0

*/
;WITH fedzerostatenotzero
AS(	SELECT *
	FROM #employees
	WHERE stateFedWageMatch=0
	AND fed_wages=0 AND state_wages!=0),

	fedzstnzmatch
	AS(

	SELECT emp.*,g.timecard_header_id,g.gross,g.work_state
	FROM fedzerostatenotzero fedzstatenz
	JOIN #employees emp ON emp.Pay_Sheet_Id = fedzstatenz.Pay_Sheet_Id
	JOIN #gross g ON g.pay_sheet_id = emp.Pay_Sheet_Id
	WHERE NOT EXISTS(SELECT 1
	FROM #statewages sw
	JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = sw.Pay_Sheet_Id AND tch.Is_Deleted=0
	JOIN CapsPay.Ps_Eor_Tax tax ON tax.Timecard_Header_Id = tch.Timecard_Header_Id AND tax.Is_Deleted=0
	WHERE g.pay_sheet_id=sw.Pay_Sheet_Id AND tax.Tax_Type LIKE '%-SIT-%'
	and g.timecard_header_id=tax.Timecard_Header_Id)
	AND emp.state_wages=g.gross*-1)
	
	INSERT #ps_eor_tax
	    (
	        pay_sheet_id,
	        timecard_header_id,
	        amount_calculated_on,
	        tax_type_id,
	        tax_type,
			work_state
	    )
	SELECT fs.Pay_Sheet_Id,fs.timecard_header_id,fs.gross,pt.Tax_Type_Id,pt.Tax_Type,fs.work_state
	--pt.Tax_Type_Id,fs.gross,pt.Tax_Type,fs.timecard_header_id,fs.Pay_Sheet_Id
	FROM fedzstnzmatch fs
	JOIN CapsPay.Pr_Tax_Type pt ON fs.work_state=pt.State
	AND pt.Tax_Type LIKE '%-SIT-%' AND pt.Symmetry_Id>0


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

SELECT DISTINCT tax.Timecard_Header_Id,
	        tax.Tax_Type_Id,
	        NULL AS State_W4_Effective_Date,
	        1 AS Is_Employee_Tax,
	        0 AS Is_Supplemental_Pay,
	        0 AS Is_Pending,
	        'US' AS Country,
	        tax.work_state State,
	        0 AS Amount,
	        tax.amount_calculated_on Amount_Calculated_On,
	        0 AS Taxable_Amount,
	        0 AS Tax_Rate,
	        NULL AS Geocode,
	        ps.Pay_Year_Month AS Pay_Year_Month,
	        ps.Pay_Year_Month AS Orig_Pay_Year_Month,
	        tax.tax_type AS Tax_Type,
	        0 AS Is_Deleted,
	        0 AS Update_Count,
	        GETDATE() AS Created_On,
	        GETDATE() AS Updated_On,
	        10347 AS Updated_By,
	        NULL AS Timecard_Header_Void_Id,
	        0 AS Is_Courtesy_Tax,
	        0 AS Is_Tax_Relief
FROM #ps_eor_tax tax
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tax.pay_sheet_id and ps.Is_Deleted=0
JOIN #employees emp ON tax.pay_sheet_id=emp.Pay_Sheet_Id AND emp.stateFedWageMatch=0
	
	UPDATE emp SET emp.stateFedWageMatch=1
	FROM #ps_eor_tax tax
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tax.pay_sheet_id and ps.Is_Deleted=0
JOIN #employees emp ON tax.pay_sheet_id=emp.Pay_Sheet_Id AND emp.stateFedWageMatch=0

/*
--match these two
	SELECT *--,IIF(fed_wages=(state_wages-wages401k-s125_wages),'Yes','NO') AS matchesafterpretaxwages
	FROM #employees
	WHERE stateFedWageMatch=0


	AND IIF(fed_wages=(state_wages-wages401k-s125_wages),'Yes','NO')='Yes'

*/

	;WITH reducedstatewages
	AS(	SELECT *
	FROM #employees
	WHERE stateFedWageMatch=0
	AND IIF(fed_wages=(state_wages-wages401k-s125_wages),'Yes','NO')='Yes'),
	singlestatereducedstatewages
	AS(
	SELECT reswg.Pay_Sheet_Id
	FROM reducedstatewages reswg
	JOIN #statewages sw ON sw.Pay_Sheet_Id = reswg.Pay_Sheet_Id
	GROUP BY reswg.Pay_Sheet_Id
	HAVING COUNT(DISTINCT sw.State)=1),
	statewagereducedbypaysheetid
	AS(
	SELECT emp.Pay_Sheet_Id,emp.state_wages,emp.state_wages-ISNULL(emp.wages401k,0.00)-ISNULL(emp.s125_wages,0.00) AS amount_calculated_on
	FROM singlestatereducedstatewages swrswg
	JOIN #employees emp ON emp.Pay_Sheet_Id = swrswg.Pay_Sheet_Id)

	INSERT INTO #ps_eor_tax
	    (
	        pay_sheet_id,
	        timecard_header_id,
	        amount_calculated_on,
	        tax_type_id,
	        tax_type,
	        work_state
	    )

	SELECT DISTINCT g.pay_sheet_id,g.timecard_header_id,swgp.amount_calculated_on,pt.Tax_Type_Id,pt.Tax_Type,g.work_state	
	FROM #gross g
	JOIN statewagereducedbypaysheetid swgp ON swgp.Pay_Sheet_Id = g.pay_sheet_id
	JOIN #statewages sw ON sw.Pay_Sheet_Id = g.pay_sheet_id
	JOIN CapsPay.Pr_Tax_Type pt ON pt.State = sw.State AND pt.Tax_Type LIKE '%-SIT-%'
	WHERE g.work_state=sw.State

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

SELECT DISTINCT tax.Timecard_Header_Id,
	        tax.Tax_Type_Id,
	        NULL AS State_W4_Effective_Date,
	        1 AS Is_Employee_Tax,
	        0 AS Is_Supplemental_Pay,
	        0 AS Is_Pending,
	        'US' AS Country,
	        tax.work_state State,
	        0 AS Amount,
	        tax.amount_calculated_on Amount_Calculated_On,
	        0 AS Taxable_Amount,
	        0 AS Tax_Rate,
	        NULL AS Geocode,
	        ps.Pay_Year_Month AS Pay_Year_Month,
	        ps.Pay_Year_Month AS Orig_Pay_Year_Month,
	        tax.tax_type AS Tax_Type,
	        0 AS Is_Deleted,
	        0 AS Update_Count,
	        GETDATE() AS Created_On,
	        GETDATE() AS Updated_On,
	        10347 AS Updated_By,
	        NULL AS Timecard_Header_Void_Id,
	        0 AS Is_Courtesy_Tax,
	        0 AS Is_Tax_Relief
FROM #ps_eor_tax tax
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tax.pay_sheet_id and ps.Is_Deleted=0
JOIN #employees emp ON tax.pay_sheet_id=emp.Pay_Sheet_Id AND emp.stateFedWageMatch=0
	
	UPDATE emp SET emp.stateFedWageMatch=1
	FROM #ps_eor_tax tax
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tax.pay_sheet_id and ps.Is_Deleted=0
JOIN #employees emp ON tax.pay_sheet_id=emp.Pay_Sheet_Id AND emp.stateFedWageMatch=0




/*
SELECT *
FROM #employees
WHERE stateFedWageMatch=0 AND Eor_Id=1
AND wages401k=0 AND s125_wages=0 AND state_wages=0

*/




;WITH scenariothree
as
(SELECT *
FROM #employees
WHERE stateFedWageMatch=0 AND Eor_Id=1
AND wages401k=0 AND s125_wages=0 AND state_wages=0)
INSERT INTO #ps_eor_tax
    (
        pay_sheet_id,
        timecard_header_id,
        amount_calculated_on,
        tax_type_id,
        tax_type,
        work_state
    )
SELECT DISTINCT g.pay_sheet_id,g.timecard_header_id,g.gross AS amount_calculated_on,pt.Tax_Type_Id,pt.Tax_Type,g.work_state
FROM #gross g
JOIN scenariothree s3 ON g.pay_sheet_id=s3.pay_sheet_id
JOIN CapsPay.Pr_Tax_Type pt ON g.work_state=pt.State AND pt.Tax_Type LIKE '%-SIT-%'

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

SELECT DISTINCT tax.Timecard_Header_Id,
	        tax.Tax_Type_Id,
	        NULL AS State_W4_Effective_Date,
	        1 AS Is_Employee_Tax,
	        0 AS Is_Supplemental_Pay,
	        0 AS Is_Pending,
	        'US' AS Country,
	        tax.work_state State,
	        0 AS Amount,
	        tax.amount_calculated_on Amount_Calculated_On,
	        0 AS Taxable_Amount,
	        0 AS Tax_Rate,
	        NULL AS Geocode,
	        ps.Pay_Year_Month AS Pay_Year_Month,
	        ps.Pay_Year_Month AS Orig_Pay_Year_Month,
	        tax.tax_type AS Tax_Type,
	        0 AS Is_Deleted,
	        0 AS Update_Count,
	        GETDATE() AS Created_On,
	        GETDATE() AS Updated_On,
	        10347 AS Updated_By,
	        NULL AS Timecard_Header_Void_Id,
	        0 AS Is_Courtesy_Tax,
	        0 AS Is_Tax_Relief
FROM #ps_eor_tax tax
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tax.pay_sheet_id and ps.Is_Deleted=0
JOIN #employees emp ON tax.pay_sheet_id=emp.Pay_Sheet_Id AND emp.stateFedWageMatch=0
	
	UPDATE emp SET emp.stateFedWageMatch=1
	FROM #ps_eor_tax tax
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tax.pay_sheet_id and ps.Is_Deleted=0
JOIN #employees emp ON tax.pay_sheet_id=emp.Pay_Sheet_Id AND emp.stateFedWageMatch=0



	/*
	SELECT *,IIF(fed_wages=(state_wages-wages401k-s125_wages),'Yes','NO') AS matchesafterpretaxwages
	FROM #employees
	WHERE stateFedWageMatch=0
	AND Eor_Id=1
	
	AND IIF(fed_wages=(state_wages-wages401k-s125_wages),'Yes','NO')='Yes'
	*/


	 
	
/*
DECLARE @check_number BIGINT;
SET @check_number=607654912;

SELECT 'gross',*
FROM #gross g
WHERE g.check_number=@check_number

SELECT 'state',*
FROM #statewages g
WHERE g.check_number=@check_number

SELECT 'fed',*
FROM #fedwages g
WHERE g.check_number=@check_number

SELECT tax.*
FROM CapsPay.Ps_Pay_Sheet ps
JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted=0
JOIN CapsPay.Ps_Eor_Tax tax ON tax.Timecard_Header_Id = tch.Timecard_Header_Id AND tax.Is_Deleted=0
WHERE ps.Check_Number=@check_number AND tax.Tax_Type LIKE '%-sit-%'

SELECT tax.Is_Supplemental_Pay,tax.*
FROM CapsPay.Ps_Pay_Sheet ps
JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted=0
JOIN CapsPay.Tc_Timecard_Gross tax ON tax.Timecard_Header_Id = tch.Timecard_Header_Id AND tax.Is_Deleted=0
WHERE ps.Check_Number=@check_number  AND tax.Is_Taxable=1
*/