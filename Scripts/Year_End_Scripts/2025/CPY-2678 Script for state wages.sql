DECLARE @PayYear INT = 2025;
DECLARE @Pchecknumber INT --= 501271844;
DECLARE @pssn VARCHAR(10) /*= (SELECT TOP 1 empm.SSN
                           FROM CapsPay.Eo_Eor_Employee_Master empm
                           JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Master_Id = empm.Eor_Employee_Master_Id AND emp.Is_Deleted=0
                           WHERE empm.Is_Deleted=0 AND emp.Eor_Employee_Id=2050511)*/
                           --AS

BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    ------------------------------------------------------------
    -- 1) BASE DATA (NON-PA RESIDENTS, NON-ADJUSTMENTS)
    ------------------------------------------------------------

    DROP TABLE IF EXISTS #tch;
    SELECT DISTINCT
           ig.Invoice_Group_Id,
           ps.Check_Number,
           ps.Pay_Sheet_Id,
           empadd.Eor_Employee_Id,
           tch.Timecard_Header_Id,
           --RIGHT(ps.Ssn,4) AS Ssn,
           empm.SSN,
           empm.Last_Name,
           empm.First_Name,
           ps.Pay_Date,
           ig.Eor_Id,
		   empadd.State AS residentState,
           tch.Project_Location_Id,
           CASE WHEN ps.Net_Amount=0 THEN 1 ELSE 0 END AS isZeroNetCheck,
           pb.Batch_Type
    INTO #tch
    FROM CapsPay.Pr_Invoice_Group ig
        JOIN CapsPay.Ps_Pay_Sheet ps
            ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
               AND ps.Is_Deleted = 0
        JOIN CapsPay.Eo_Eor_Employee_Address empadd
            ON empadd.Eor_Employee_Id = ps.Eor_Employee_Id
               AND empadd.Is_Deleted = 0
               AND empadd.Is_Latest = 1
               AND empadd.Addr_Type='P'
        JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        JOIN CapsPay.Pa_Batch pb
            ON pb.Batch_Id = tch.Batch_Id
               AND pb.Is_Deleted = 0
        JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = ps.Eor_Employee_Id AND emp.Is_Deleted=0
        JOIN CapsPay.Eo_Eor_Employee_Master empm ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id AND empm.Is_Deleted=0
    WHERE YEAR(ig.Pay_Date) = @PayYear
          --AND ps.Eor_Employee_Id=1978916
          AND
          (
              ps.Ssn = @pssn
              OR @pssn IS NULL
          )
          AND ig.Is_Sent_To_Accounting = 1
          AND
          (
              @Pchecknumber IS NULL
              OR ps.Check_Number = @Pchecknumber
          )
          AND empadd.Country = 'US'
          AND ps.Employee_Type_Id <> 2
          AND ISNULL(pb.Batch_Type, '') IN ( 'Adjustment', 'CREW' )
         -- AND ps.Check_Number IS NOT NULL;
         AND ps.Pay_Sheet_Id NOT IN (13631508)

    DROP TABLE IF EXISTS #gross;

    SELECT a.Invoice_Group_Id,
           a.Check_Number,
           a.Pay_Sheet_Id,
           a.Eor_Employee_Id,
           a.Timecard_Header_Id,
           a.Work_State AS Work_State,
           a.gross,
           a.Ssn AS last4SSN,
           a.Last_Name,
           a.First_Name,
           a.Pay_Date,
           0 AS workStateCategory,
           a.Eor_Id,
           a.work_country,
               a.residentState,
               a.isPaidInSuppPayType,
               a.isWorkedInPA,
               a.Batch_Type,
               a.isNegativeAdjustment
    INTO #gross
    FROM
    (
        /* TIME CARD GROSS */
        SELECT tch.Invoice_Group_Id,
               tch.Check_Number,
               tch.Pay_Sheet_Id,
               tch.Eor_Employee_Id,
               tch.Timecard_Header_Id,
               CASE WHEN ISNULL(projloc.Country,'')!='US' THEN tch.residentState ELSE tcg.Work_State END AS Work_State,
               tcg.G_Gross AS gross,
               tch.Ssn,
               tch.Last_Name,
               tch.First_Name,
               tch.Pay_Date,
               tch.Eor_Id,
               projloc.Country AS work_country,
               tch.residentState,
               CASE WHEN pt.Is_Supplemental_Pay=1 THEN 1 ELSE 0 END AS isPaidInSuppPayType,
               CASE WHEN ISNULL(tcg.Work_State,'')='PA' THEN 1 ELSE 0 END AS isWorkedInPA,
               tch.Batch_Type,
               ISNULL(tcha.Is_Negative_Adjustment,0) AS isNegativeAdjustment
        FROM #tch tch
        JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id AND tcd.Is_Deleted=0
            JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
            AND tcg.Timecard_Header_Id=tcd.Timecard_Header_Id
                --ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcg.Is_Deleted = 0
                   AND tcg.Is_Taxable = 1
            JOIN CapsPay.Cl_Project_Location projloc ON projloc.Project_Location_Id = tcg.Project_Location_Id AND projloc.Is_Deleted=0
            JOIN CapsPay.Pr_Pay_Type pt ON pt.Pay_Type_Id = tcg.Pay_Type_Id AND pt.Is_Deleted=0
            LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id AND tcha.Is_Deleted=0
        --ORDER BY tch.Timecard_Header_Id
        --AND tcg.Work_State <> 'PA'
        UNION ALL
        /* EXPENSE */
        SELECT tch.Invoice_Group_Id,
               tch.Check_Number,
               tch.Pay_Sheet_Id,
               tch.Eor_Employee_Id,
               tch.Timecard_Header_Id,
               CASE WHEN ISNULL(projloc.Country,'')!='US' THEN tch.residentState ELSE ISNULL(tcg.Work_State,projloc.State) END AS Work_State,
               tcg.Expense_Amount AS gross,
               tch.Ssn,
               tch.Last_Name,
               tch.First_Name,
               tch.Pay_Date,
               tch.Eor_Id,
               projloc.Country AS work_country,
               tch.residentState,
               CASE WHEN pt.Is_Supplemental_Pay=1 THEN 1 ELSE 0 END AS isPaidInSuppPayType,
               CASE WHEN ISNULL(tcg.Work_State,'')='PA' THEN 1 ELSE 0 END AS isWorkedInPA,
               tch.Batch_Type,
               ISNULL(tcha.Is_Negative_Adjustment,0) AS isNegativeAdjustment
        FROM #tch tch
            JOIN CapsPay.Tc_Expense tcg
                ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcg.Is_Deleted = 0
                   AND tcg.Is_Taxable = 1
            JOIN CapsPay.Cl_Project_Location projloc ON projloc.Project_Location_Id = tcg.Project_Location_Id AND projloc.Is_Deleted=0
            JOIN CapsPay.Pr_Pay_Type pt ON pt.Pay_Type_Id = tcg.Pay_Type_Id AND pt.Is_Deleted=0
            LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id AND tcha.Is_Deleted=0
        --AND tcg.Work_State <> 'PA'
        UNION ALL
        /* OTHER PAY */
        SELECT tch.Invoice_Group_Id,
               tch.Check_Number,
               tch.Pay_Sheet_Id,
               tch.Eor_Employee_Id,
               tch.Timecard_Header_Id,
               CASE WHEN ISNULL(projloc.Country,'')!='US' THEN tch.residentState ELSE tcg.Work_State END AS Work_State,
               tcg.Other_Pay_Total_Gross AS gross,
               tch.Ssn,
               tch.Last_Name,
               tch.First_Name,
               tch.Pay_Date,
               tch.Eor_Id,
               projloc.Country AS work_country,
               tch.residentState,
               CASE WHEN pt.Is_Supplemental_Pay=1 THEN 1 ELSE 0 END AS isPaidInSuppPayType,
               CASE WHEN ISNULL(tcg.Work_State,'')='PA' THEN 1 ELSE 0 END AS isWorkedInPA,
               tch.Batch_Type,
               ISNULL(tcha.Is_Negative_Adjustment,0) AS isNegativeAdjustment
        FROM #tch tch
            JOIN CapsPay.Tc_Other_Pay tcg
                ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcg.Is_Deleted = 0
                   AND tcg.Is_Taxable = 1
            JOIN CapsPay.Cl_Project_Location projloc ON projloc.Project_Location_Id = tch.Project_Location_Id AND projloc.Is_Deleted=0
            JOIN CapsPay.Pr_Pay_Type pt ON pt.Pay_Type_Id = tcg.Pay_Type_Id AND pt.Is_Deleted=0
            LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id AND tcha.Is_Deleted=0
    --AND tcg.Work_State <> 'PA'
    ) a;

    ------------------------------------------------------------
    -- 2) SINGLE VS MULTI STATE
    ------------------------------------------------------------
    UPDATE t
    SET workStateCategory = CASE
                                WHEN c.cnt > 1 THEN
                                    2
                                ELSE
                                    1
                            END
    FROM #gross t
        JOIN
        (
            SELECT Pay_Sheet_Id,
                   COUNT(DISTINCT Work_State) cnt
            FROM #gross
            GROUP BY Pay_Sheet_Id
        ) c
            ON c.Pay_Sheet_Id = t.Pay_Sheet_Id;

    ------------------------------------------------------------
    -- 4) STATE TAXABLE (SIT)
    ------------------------------------------------------------
    DROP TABLE IF EXISTS #sit;
    SELECT t.Pay_Sheet_Id,
           pt.State AS State,ISNULL(tcha.Is_Negative_Adjustment,0) AS isNegativeAdjustment,
           SUM(tax.Amount_Calculated_On) AS StateTaxable
    INTO #sit
    FROM #tch t
        JOIN CapsPay.Ps_Eor_Tax tax
            ON tax.Timecard_Header_Id = t.Timecard_Header_Id
               AND tax.Is_Deleted = 0
        JOIN CapsPay.Pr_Tax_Type pt
            ON pt.Tax_Type_Id = tax.Tax_Type_Id
               AND pt.Is_Deleted = 0
        LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = t.Timecard_Header_Id AND tcha.Is_Deleted=0
    WHERE pt.Tax_Type LIKE '%-SIT-%'
          AND pt.Tax_Type NOT LIKE '%-SIT-CORP%'
    GROUP BY t.Pay_Sheet_Id,
             pt.State,
             ISNULL(tcha.Is_Negative_Adjustment,0)

    ------------------------------------------------------------
    -- 5) FEDERAL TAXABLE (FIT)
    ------------------------------------------------------------
    DROP TABLE IF EXISTS #fit;
    SELECT t.Pay_Sheet_Id,ISNULL(tcha.Is_Negative_Adjustment,0) AS isNegativeAdjustment,
           t.Eor_Employee_Id,
           SUM(tax.Amount_Calculated_On) AS FederalTaxable
    INTO #fit
    FROM #tch t
        JOIN CapsPay.Ps_Eor_Tax tax
            ON tax.Timecard_Header_Id = t.Timecard_Header_Id
               AND tax.Is_Deleted = 0
        JOIN CapsPay.Pr_Tax_Type pt
            ON pt.Tax_Type_Id = tax.Tax_Type_Id
        LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = t.Timecard_Header_Id AND tcha.Is_Deleted=0
    WHERE pt.Tax_Type LIKE '%-FIT-%'
    GROUP BY t.Pay_Sheet_Id,
             t.Eor_Employee_Id,
             ISNULL(tcha.Is_Negative_Adjustment,0) 

    DROP TABLE IF EXISTS #fit_by_employee;
    SELECT Eor_Employee_Id,
           SUM(FederalTaxable) AS FederalTaxable
    INTO #fit_by_employee
    FROM #fit
    GROUP BY Eor_Employee_Id;



    ------------------------------------------------------------
    -- 6) PRE-TAX DEDUCTIONS (ORIGINAL GUARDS PRESERVED)
    ------------------------------------------------------------
    DROP TABLE IF EXISTS #pretaxdetails;

    SELECT t.Timecard_Header_Id,
           t.Pay_Sheet_Id,
           t.Eor_Employee_Id,
           SUM(   CASE
                      WHEN dt.Description LIKE '%401%' THEN
                          ded.Amount
                      ELSE
                          0
                  END
              ) AS amt401k,
           SUM(   CASE
                      WHEN dt.Description NOT LIKE '%401%' THEN
                          ded.Amount
                      ELSE
                          0
                  END
              ) AS amt125,
              ISNULL(tcha.Is_Negative_Adjustment,0) AS isNegativeAdjustment
    INTO #pretaxdetails
    FROM #tch t
        JOIN CapsPay.Tc_Timecard_Deduction ded
            ON ded.Timecard_Header_Id = t.Timecard_Header_Id
               AND ded.Is_Deleted = 0
        JOIN CapsPay.Pr_Deduction_Type dt
            ON dt.Deduction_Type_Id = ded.Deduction_Type_Id
               AND dt.Description NOT LIKE '%ROTH%'
               AND dt.Description NOT LIKE '%LOAN%'
        JOIN CapsPay.Pr_Deduction_Class dcla
            ON dt.Deduction_Class_Id = dcla.Deduction_Class_Id
               AND dcla.Is_Deleted = 0
        LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = t.Timecard_Header_Id AND tcha.Is_Deleted=0
    WHERE ISNULL(ded.Is_Not_Taken, 0) = 0
          AND ISNULL(dcla.Symmetry_Tax_Id, 0) > 0
    GROUP BY t.Timecard_Header_Id,
             t.Pay_Sheet_Id,
             t.Eor_Employee_Id,
             ISNULL(tcha.Is_Negative_Adjustment,0)

    ------------------------------------------------------------
    -- 7) STATE WAGES + PRORATION
    ------------------------------------------------------------
    DROP TABLE IF EXISTS #stateWages;
    SELECT Pay_Sheet_Id,isNegativeAdjustment,
           Work_State,residentState,
           SUM(gross) AS stateGross
    INTO #stateWages
    FROM #gross
    GROUP BY Pay_Sheet_Id,isNegativeAdjustment,
             Work_State,
             residentState

    DROP TABLE IF EXISTS #totalWages;
    SELECT Pay_Sheet_Id,isNegativeAdjustment,
           SUM(stateGross) AS totalGross
    INTO #totalWages
    FROM #stateWages
    GROUP BY Pay_Sheet_Id,isNegativeAdjustment

    DROP TABLE IF EXISTS #proration;
    SELECT s.Pay_Sheet_Id,s.isNegativeAdjustment,
           s.Work_State,s.residentState,
           ISNULL(CAST(s.stateGross AS DECIMAL(20, 2)) / NULLIF(CAST(t.totalGross AS DECIMAL(20, 2)), 0), 1) AS pct,
           CONVERT(DECIMAL(20,2),0) AS amt401k,
           CONVERT(DECIMAL(20,2),0) AS amt125,
           CONVERT(DECIMAL(20,2),0) AS alloc401k,
           CONVERT(DECIMAL(20,2),0) AS alloc125
    INTO #proration
    FROM #stateWages s
        JOIN #totalWages t
            ON t.Pay_Sheet_Id = s.Pay_Sheet_Id
            AND t.isNegativeAdjustment = s.isNegativeAdjustment

    ------------------------------------------------------------
    -- 8) PRORATED PRE-TAX
    ------------------------------------------------------------
    DROP TABLE IF EXISTS #presummary
     SELECT Pay_Sheet_Id,isNegativeAdjustment,
                   SUM(amt401k) amt401k,
                   SUM(amt125) amt125
                   INTO #presummary
            FROM #pretaxdetails
            GROUP BY Pay_Sheet_Id,
                     Eor_Employee_Id,isNegativeAdjustment

                     UPDATE p SET p.amt401k=ps.amt401k,p.amt125=ps.amt125
                     FROM #proration p
                     JOIN #presummary ps ON ps.Pay_Sheet_Id = p.Pay_Sheet_Id
                     AND ps.isNegativeAdjustment = p.isNegativeAdjustment
                     
                     
    DROP TABLE IF EXISTS #alloc;
    SELECT p.Pay_Sheet_Id,p.isNegativeAdjustment,
           p.Work_State,p.residentState,
           p.pct,
           p.amt401k,
           p.amt125,
           CONVERT(DECIMAL(20,2),0) AS alloc401k,
           CONVERT(DECIMAL(20,2),0) AS alloc125
    INTO #alloc
    FROM #proration p

    UPDATE a SET a.alloc401k=a.amt401k*a.pct
    FROM #alloc a
            WHERE NOT(a.Work_State='PA' OR a.residentState='PA')

    UPDATE a SET a.alloc125=a.amt125 * a.pct
    FROM #alloc a

    ------------------------------------------------------------
    -- 9) APPLY STATE RULES
    ------------------------------------------------------------
    DROP TABLE IF EXISTS #pretax;
    SELECT a.Pay_Sheet_Id,a.isNegativeAdjustment,
           a.Work_State,
           a.alloc401k AS final401k,
           a.alloc125 AS final125
    INTO #pretax
    FROM #alloc a;

    UPDATE #pretax
    SET final401k = ISNULL(final401k, 0)
    WHERE final401k IS NULL;
    UPDATE #pretax
    SET final125 = ISNULL(final125, 0)
    WHERE final125 IS NULL;

    DROP TABLE IF EXISTS #pretaxfit;
    SELECT ps.Eor_Employee_Id,
           SUM(final401k) AS final401k,
           SUM(final125) AS final125
    INTO #pretaxfit
    FROM #pretax p
    JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = p.Pay_Sheet_Id
    GROUP BY ps.Eor_Employee_Id;

    DROP TABLE IF EXISTS #attributes;
    SELECT CASE
               WHEN t.Eor_Id = 1 THEN
                   'CAPS'
               ELSE
                   'PAI'
           END AS eor,
           t.Check_Number,
           t.Pay_Sheet_Id,
           t.last4SSN,
           t.Last_Name,
           t.First_Name,
           t.Work_State,
           t.workStateCategory,
           t.Eor_Employee_Id,
           t.residentState,
           t.Batch_Type,
           t.isNegativeAdjustment,
           SUM(t.gross) AS fedwages
    INTO #attributes
    FROM #gross t
    GROUP BY CASE
                 WHEN t.Eor_Id = 1 THEN
                     'CAPS'
                 ELSE
                     'PAI'
             END,
             t.Check_Number,
             t.Pay_Sheet_Id,
             t.last4SSN,
             t.Last_Name,
             t.First_Name,
             t.Work_State,
             t.workStateCategory,
             t.Eor_Employee_Id,
             t.residentState,
             t.Batch_Type,
             t.isNegativeAdjustment
          
    DROP TABLE IF EXISTS #ytd_by_emp_state;
    SELECT t.eor eor,
           t.last4SSN,
           t.Last_Name,
           t.First_Name,
           t.Eor_Employee_Id,
           t.Work_State,
           t.residentState,
           SUM(t.fedwages) AS "Taxable Wages",
           CONVERT(DECIMAL(20,2), 0.00) AS "Fed Taxable",
           CONVERT(DECIMAL(20,2), 0.00) AS "Corrected Fed Taxable",
           'no match' AS "Fed Taxable Match?",
           SUM(sw.stateGross) AS "State Wages",
           SUM(ISNULL(s.StateTaxable, 0.00)) AS "State Taxable",
           CASE
               WHEN SUM((ISNULL(fa.final401k, 0.00) + ISNULL(fa.final125, 0.00))) > SUM(sw.stateGross) THEN
                   0.00
               ELSE
                   SUM(sw.stateGross) - SUM(ISNULL(fa.final401k, 0.00) + ISNULL(fa.final125, 0.00))
           END AS "Corrected State Taxable",
           'no match' AS "State Taxable Match?",
           SUM(ISNULL(fa.final401k, 0.00)) AS "401k",
           SUM(ISNULL(fa.final125, 0.00)) AS "s125",
           1 AS workStateCategory,
           0 isWorkedInCanada
    INTO #ytd_by_emp_state
    FROM #attributes t
        JOIN (SELECT Pay_Sheet_Id,Work_State,isNegativeAdjustment,SUM(stateGross) AS stateGross
        FROM #stateWages
        GROUP BY Pay_Sheet_Id,Work_State,isNegativeAdjustment) sw
            ON sw.Pay_Sheet_Id = t.Pay_Sheet_Id
               AND sw.Work_State = t.Work_State
               AND sw.isNegativeAdjustment = t.isNegativeAdjustment
        LEFT JOIN #sit s
            ON s.Pay_Sheet_Id = t.Pay_Sheet_Id
               AND s.State = t.Work_State
               AND s.isNegativeAdjustment = t.isNegativeAdjustment
        LEFT JOIN #pretax fa
            ON fa.Pay_Sheet_Id = t.Pay_Sheet_Id
               AND fa.Work_State = t.Work_State
               AND fa.isNegativeAdjustment = t.isNegativeAdjustment
    GROUP BY t.eor,
             t.last4SSN,
             t.Last_Name,
             t.First_Name,
             t.Eor_Employee_Id,
             t.Work_State,
             t.residentState
             
             
             UPDATE ytd SET isWorkedInCanada=CASE WHEN EXISTS(SELECT 1 FROM #gross isw WHERE isw.Pay_Sheet_Id=sw.Pay_Sheet_Id AND isw.work_country='CA') THEN 1 ELSE 0 END
             FROM #ytd_by_emp_state ytd
             JOIN #gross sw ON sw.Work_State = ytd.Work_State
             AND sw.Eor_Employee_Id=ytd.Eor_Employee_Id


    DROP TABLE IF EXISTS #ytd_emp_taxable;
    SELECT ytdemp.Eor_Employee_Id,
           SUM(ytdemp.[Taxable Wages]) AS [Taxable Wages]
    INTO #ytd_emp_taxable
    FROM #ytd_by_emp_state ytdemp
    GROUP BY ytdemp.Eor_Employee_Id;

    UPDATE ytd
    SET ytd.[Fed Taxable] = f.FederalTaxable
    FROM #ytd_by_emp_state ytd
        JOIN #fit_by_employee f
            ON ytd.Eor_Employee_Id = f.Eor_Employee_Id;
           
    UPDATE ytd
    SET ytd.[Taxable Wages] = ytdemp.[Taxable Wages],
        ytd.[Corrected Fed Taxable] = CASE WHEN (ISNULL(fa.final401k, 0) + ISNULL(fa.final125, 0))>ytdemp.[Taxable Wages]
        THEN 0 ELSE FLOOR(ytdemp.[Taxable Wages] - (ISNULL(fa.final401k, 0) + ISNULL(fa.final125, 0))) END
    FROM #ytd_by_emp_state ytd
        JOIN #ytd_emp_taxable ytdemp
            ON ytdemp.Eor_Employee_Id = ytd.Eor_Employee_Id
        LEFT JOIN #pretaxfit fa
            ON fa.Eor_Employee_Id = ytd.Eor_Employee_Id;


    UPDATE ytd SET ytd.[state taxable]=st.StateTaxable
    FROM #ytd_by_emp_state ytd
    JOIN (SELECT t.Eor_Employee_Id,sit.State,SUM(sit.StateTaxable) AS StateTaxable
    FROM (SELECT DISTINCT Eor_Employee_Id,Pay_Sheet_Id FROM #tch) t 
    JOIN #sit sit ON sit.Pay_Sheet_Id = t.Pay_Sheet_Id
    GROUP BY t.Eor_Employee_Id,sit.State) AS st ON st.Eor_Employee_Id=ytd.Eor_Employee_Id
    AND st.State=ytd.work_state
    AND ytd.[state taxable]!=st.StateTaxable


    UPDATE ytd
    SET ytd.[Fed Taxable Match?] = CASE
                                       WHEN ytd.[Fed Taxable] = ytd.[Corrected Fed Taxable] THEN
                                           'match'
                                       ELSE
                                           'no match'
                                   END,
        ytd.[State Taxable Match?] = CASE
                                         WHEN ytd.[State Wages] - (ytd.[401k] + ytd.s125) = ytd.[State Taxable] THEN
                                             'match'
                                         ELSE
                                             'no match'
                                     END
    FROM #ytd_by_emp_state ytd;

    
        UPDATE t
    SET workStateCategory = CASE
                                WHEN c.cnt > 1 THEN
                                    2
                                ELSE
                                    1
                            END
    FROM #ytd_by_emp_state t
        JOIN
        (
            SELECT Eor_Employee_Id,
                   COUNT(DISTINCT Work_State) cnt
            FROM #gross
            GROUP BY Eor_Employee_Id
        ) c
            ON c.Eor_Employee_Id = t.Eor_Employee_Id;

    UPDATE ytd
    SET ytd.workStateCategory = 2
    FROM #ytd_by_emp_state ytd
    WHERE EXISTS
    (
        SELECT 1
        FROM #gross g
        WHERE ytd.Eor_Employee_Id = g.Eor_Employee_Id
              AND g.workStateCategory = 2
    );

    ------------------------------------------------------------
    -- 10) FINAL OUTPUT by employee and state
    ------------------------------------------------------------    

  
    SELECT eor,
           last4SSN,
           Last_Name,
           First_Name,
           Eor_Employee_Id,
           [Taxable Wages],
           [Fed Taxable],
           [Corrected Fed Taxable],
           [Fed Taxable Match?],
           Work_State,
           residentState,
           [State Wages],
           [State Taxable],
           [Corrected State Taxable],
           [State Taxable Match?],
           [401k],
           s125,
           CASE
               WHEN workStateCategory = 1 THEN
                   'Single'
               WHEN workStateCategory = 2 THEN
                   'Multiple'
           END AS Category,
           CASE WHEN EXISTS (SELECT 1 FROM #gross g WHERE g.Eor_Employee_Id=ytd.Eor_Employee_Id AND g.isPaidInSuppPayType=1) THEN 1 ELSE 0 END AS isPaidInSuppPayType,
           CASE WHEN EXISTS (SELECT 1 FROM #gross g WHERE g.Eor_Employee_Id=ytd.Eor_Employee_Id AND g.isWorkedInPA=1) THEN 1 ELSE 0 END AS isWorkedInPA
    FROM #ytd_by_emp_state ytd
    WHERE (
              [Fed Taxable Match?] = 'no match'
              OR [State Taxable Match?] = 'no match'
          )
    AND NOT(residentState='PA' OR CASE WHEN EXISTS (SELECT 1 FROM #gross g WHERE g.Eor_Employee_Id=ytd.Eor_Employee_Id AND g.isWorkedInPA=1) THEN 1 ELSE 0 END=1)
    ORDER BY eor,last4SSN,First_Name,Last_Name

    
    /*
 SELECT eor,
           last4SSN,
           Last_Name,
           First_Name,
           Eor_Employee_Id,
           [Taxable Wages],
           [Fed Taxable],
           [Corrected Fed Taxable],
           [Fed Taxable Match?],
           Work_State,
           residentState,
           [State Wages],
           [State Taxable],
           [Corrected State Taxable],
           [State Taxable Match?],
           [401k],
           s125,
           CASE
               WHEN workStateCategory = 1 THEN
                   'Single'
               WHEN workStateCategory = 2 THEN
                   'Multiple'
           END AS Category,
           CASE WHEN EXISTS (SELECT 1 FROM #gross g WHERE g.Eor_Employee_Id=ytd.Eor_Employee_Id AND g.isPaidInSuppPayType=1) THEN 1 ELSE 0 END AS isPaidInSuppPayType,
           CASE WHEN EXISTS (SELECT 1 FROM #gross g WHERE g.Eor_Employee_Id=ytd.Eor_Employee_Id AND g.isWorkedInPA=1) THEN 1 ELSE 0 END AS isWorkedInPA
    FROM #ytd_by_emp_state ytd
    WHERE (
              [Fed Taxable Match?] = 'no match'
              OR [State Taxable Match?] = 'no match'
          )
    AND (residentState='PA' OR CASE WHEN EXISTS (SELECT 1 FROM #gross g WHERE g.Eor_Employee_Id=ytd.Eor_Employee_Id AND g.isWorkedInPA=1) THEN 1 ELSE 0 END=1)
    ORDER BY eor,last4SSN,First_Name,Last_Name
    
    */

    ------------------------------------------------------------
    -- 10) FINAL OUTPUT by check
    ------------------------------------------------------------
    DROP TABLE IF EXISTS #bycheckagg
    SELECT 

           t.Pay_Sheet_Id,

           SUM(ISNULL(t.fedwages,0.00)) AS "Taxable Wages",
           SUM(ISNULL(f.FederalTaxable,0.00)) AS "Fed Taxable",

           t.Work_State,
           t.residentState,
           SUM(ISNULL(sw.stateGross,0.00)) AS "State Wages",

           SUM(ISNULL(s.StateTaxable, 0.00)) AS "State Taxable",


           SUM(ISNULL(fa.final401k, 0.00)) AS "401k",
           SUM(ISNULL(fa.final125, 0.00)) AS "s125"
           INTO #bycheckagg

    FROM
    (SELECT DISTINCT Eor_Employee_Id FROM #ytd_by_emp_state WHERE (
              [Fed Taxable Match?] = 'no match'
              OR [State Taxable Match?] = 'no match'
          )) y
        JOIN #attributes t
            ON t.Eor_Employee_Id = y.Eor_Employee_Id
        JOIN #stateWages sw
            ON sw.Pay_Sheet_Id = t.Pay_Sheet_Id
               AND sw.Work_State = t.Work_State
               AND sw.isNegativeAdjustment = t.isNegativeAdjustment
        LEFT JOIN #sit s
            ON s.Pay_Sheet_Id = t.Pay_Sheet_Id
               AND s.State = t.Work_State
               and s.isNegativeAdjustment=t.isNegativeAdjustment
        LEFT JOIN #pretax fa
            ON fa.Pay_Sheet_Id = t.Pay_Sheet_Id
               AND fa.Work_State = t.Work_State
               AND fa.isNegativeAdjustment = t.isNegativeAdjustment
        LEFT JOIN #fit f
            ON f.Pay_Sheet_Id = t.Pay_Sheet_Id
            AND f.isNegativeAdjustment = t.isNegativeAdjustment
            GROUP BY t.Pay_Sheet_Id,
            t.Work_State,t.residentState



    DROP TABLE IF EXISTS #bycheck
    CREATE TABLE [#bycheck]
(
[eor] VARCHAR(20),
[Check_Number] BIGINT,
[Pay_Sheet_Id] BIGINT NOT NULL,
[last4SSN] VARCHAR(10),
[Eor_Employee_Id] INT,
[Last_Name] VARCHAR(100),
[First_Name] VARCHAR(100),
[Taxable Wages] DECIMAL(20,2),
[Fed Taxable] DECIMAL(20,2),
[Corrected Fed Taxable] DECIMAL(20,2),
[Fed Taxable Match?] VARCHAR(20),
[Work_State] VARCHAR(20),
[residentState] VARCHAR(20),
[State Wages] DECIMAL(20,2),
[State Taxable] DECIMAL(20,2),
[Corrected State Taxable] DECIMAL(20,2),
[State Taxable Match?] VARCHAR(20),
[401k] DECIMAL(20,2),
[s125] DECIMAL(20,2),
[Category] VARCHAR(20),
[isWorkedInCanada] INT,
[isPaidInSuppPayType] INT,
[isZeroNetCheck] INT,
[isWorkedInPA] INT,
[Batch_Type] VARCHAR(20)
)

INSERT INTO #bycheck
(
    eor,
    Check_Number,
    Pay_Sheet_Id,
    last4SSN,
    Eor_Employee_Id,
    Last_Name,
    First_Name,
    [Taxable Wages],
    [Fed Taxable],
    [Corrected Fed Taxable],
    [Fed Taxable Match?],
    Work_State,
    residentState,
    [State Wages],
    [State Taxable],
    [Corrected State Taxable],
    [State Taxable Match?],
    [401k],
    s125,
    Category,
    isWorkedInCanada,
    isPaidInSuppPayType,
    isZeroNetCheck,
    isWorkedInPA,
    Batch_Type
)
    SELECT DISTINCT
           t.eor eor,
           t.Check_Number,
           t.Pay_Sheet_Id,
           t.last4SSN,
           t.Eor_Employee_Id,
           t.Last_Name,
           t.First_Name,
           b.[Taxable Wages] AS "Taxable Wages",
           b.[Fed Taxable] AS "Fed Taxable",
           CASE
               WHEN (b.[401k] + b.s125) > b.[Taxable Wages] THEN
                   0
               ELSE
                   b.[Taxable Wages] - (b.[401k] + b.s125)
           END AS "Corrected Fed Taxable",
           CASE
               WHEN b.[Fed Taxable] = CASE
                                           WHEN (b.[401k] + b.s125) > b.[Fed Taxable] THEN
                                               0
                                           ELSE
                                               b.[Fed Taxable] - (b.[401k] + b.s125)
                                       END THEN
                   'match'
               ELSE
                   'no match'
           END AS "Fed Taxable Match?",
           t.Work_State,
           t.residentState,
           b.[State Wages] AS "State Wages",

           b.[State Taxable] AS "State Taxable",
           CASE
               WHEN (b.[401k] + b.s125) > b.[State Wages] THEN
                   0
               ELSE
                   b.[State Wages] - (b.[401k] + b.s125)
           END AS "Corrected State Taxable",
           CASE
               WHEN b.[State Taxable] = CASE
                                         WHEN (b.[401k] + b.s125) > b.[State Wages] THEN
                                             0
                                         ELSE
                                             b.[State Wages] - (b.[401k] + b.s125)
                                     END THEN
                   'match'
               ELSE
                   'no match'
           END AS "State Taxable Match?",
          b.[401k] AS "401k",
           b.s125 AS "s125",
           CASE
               WHEN t.workStateCategory = 1 THEN
                   'Single'
               WHEN t.workStateCategory = 2 THEN
                   'Multiple'
           END AS Category,
           CASE WHEN EXISTS(SELECT 1 FROM #gross isw WHERE isw.Pay_Sheet_Id=t.Pay_Sheet_Id AND isw.work_country='CA') THEN 1 ELSE 0 END AS isWorkedInCanada,
           CASE WHEN EXISTS (SELECT 1 FROM #gross g WHERE g.Pay_Sheet_Id=t.Pay_Sheet_Id AND g.isPaidInSuppPayType=1) THEN 1 ELSE 0 END AS isPaidInSuppPayType,
           CASE WHEN EXISTS(SELECT 1 FROM #tch tch WHERE tch.Pay_Sheet_Id=t.Pay_Sheet_Id AND tch.isZeroNetCheck=1) THEN 1 ELSE 0 END AS isZeroNetCheck,
           CASE WHEN EXISTS(SELECT 1 FROM #gross pasw WHERE pasw.Pay_Sheet_Id=t.Pay_Sheet_Id AND pasw.isWorkedInPA=1) THEN 1 ELSE 0 END AS isWorkedInPA,
           t.Batch_Type
           --INTO #bycheck

    FROM
     #attributes t
     JOIN #bycheckagg b ON b.Pay_Sheet_Id = t.Pay_Sheet_Id
     AND b.residentState = t.residentState
     AND b.Work_State = t.Work_State

       
          
            /*
            INSERT #bycheck
            (
                eor,
                Check_Number,
                Pay_Sheet_Id,
                last4SSN,
                Eor_Employee_Id,
                Last_Name,
                First_Name,
                [Taxable Wages],
                [Fed Taxable],
                [Corrected Fed Taxable],
                [Fed Taxable Match?],
                Work_State,
                residentState,
                [State Wages],
                [State Taxable],
                [Corrected State Taxable],
                [State Taxable Match?],
                [401k],
                s125,
                Category,
                isWorkedInCanada,
                isPaidInSuppPayType,
                isZeroNetCheck,
                isWorkedInPA,
                Batch_Type
            )
            SELECT DISTINCT
           t.eor eor,
           t.Check_Number,
           t.Pay_Sheet_Id,
           t.last4SSN,
           t.Eor_Employee_Id,
           t.Last_Name,
           t.First_Name,
           ISNULL(t.fedwages,0.00) AS "Taxable Wages",
           ISNULL(f.FederalTaxable,0.00) AS "Fed Taxable",
           CASE
               WHEN (ISNULL(fa.final401k, 0.00) + ISNULL(fa.final125, 0.00)) > t.fedwages THEN
                   0
               ELSE
                   t.fedwages - (ISNULL(fa.final401k, 0.00) + ISNULL(fa.final125, 0.00))
           END AS "Corrected Fed Taxable",
           CASE
               WHEN f.FederalTaxable = CASE
                                           WHEN (ISNULL(fa.final401k, 0.00) + ISNULL(fa.final125, 0.00)) > t.fedwages THEN
                                               0
                                           ELSE
                                               t.fedwages - (ISNULL(fa.final401k, 0.00) + ISNULL(fa.final125, 0.00))
                                       END THEN
                   'match'
               ELSE
                   'no match'
           END AS "Fed Taxable Match?",
           '' AS Work_State,
           t.residentState,
           0 AS "State Wages",

           ISNULL(s.StateTaxable, 0.00) AS "State Taxable",
           CASE
               WHEN (ISNULL(fa.final401k, 0.00) + ISNULL(fa.final125, 0.00)) > 0 THEN
                   0
               ELSE
                   0 - (ISNULL(fa.final401k, 0.00) + ISNULL(fa.final125, 0.00))
           END AS "Corrected State Taxable",
           CASE
               WHEN s.StateTaxable = CASE
                                         WHEN (ISNULL(fa.final401k, 0.00) + ISNULL(fa.final125, 0.00)) > 0 THEN
                                             0
                                         ELSE
                                             0 - (ISNULL(fa.final401k, 0.00) + ISNULL(fa.final125, 0.00))
                                     END THEN
                   'match'
               ELSE
                   'no match'
           END AS "State Taxable Match?",
           ISNULL(fa.final401k, 0.00) AS "401k",
           ISNULL(fa.final125, 0.00) AS "s125",
           CASE
               WHEN t.workStateCategory = 1 THEN
                   'Single'
               WHEN t.workStateCategory = 2 THEN
                   'Multiple'
           END AS Category,
           CASE WHEN EXISTS(SELECT 1 FROM #gross isw WHERE isw.Pay_Sheet_Id=t.Pay_Sheet_Id AND isw.work_country='CA') THEN 1 ELSE 0 END AS isWorkedInCanada,
           CASE WHEN EXISTS (SELECT 1 FROM #gross g WHERE g.Pay_Sheet_Id=t.Pay_Sheet_Id AND g.isPaidInSuppPayType=1) THEN 1 ELSE 0 END AS isPaidInSuppPayType,
           CASE WHEN EXISTS(SELECT 1 FROM #tch tch WHERE tch.Pay_Sheet_Id=t.Pay_Sheet_Id AND tch.isZeroNetCheck=1) THEN 1 ELSE 0 END AS isZeroNetCheck,
           CASE WHEN EXISTS(SELECT 1 FROM #gross pasw WHERE pasw.Pay_Sheet_Id=t.Pay_Sheet_Id AND pasw.isWorkedInPA=1) THEN 1 ELSE 0 END AS isWorkedInPA,
           t.Batch_Type
           --INTO #bycheck
    FROM
    (SELECT DISTINCT Eor_Employee_Id FROM #ytd_by_emp_state WHERE (
              [Fed Taxable Match?] = 'no match'
              OR [State Taxable Match?] = 'no match'
          )) y
        JOIN #attributes t
            ON t.Eor_Employee_Id = y.Eor_Employee_Id
        JOIN #sit s
            ON s.Pay_Sheet_Id = t.Pay_Sheet_Id
               AND s.State != t.Work_State
               AND s.State=t.residentState
        LEFT JOIN #pretax fa
            ON fa.Pay_Sheet_Id = t.Pay_Sheet_Id
               AND fa.Work_State = t.Work_State
        LEFT JOIN #fit f
            ON f.Pay_Sheet_Id = t.Pay_Sheet_Id
            */

            UPDATE chk SET chk.[Taxable Wages]=tw.[Taxable Wages], 
            
            chk.[Corrected Fed Taxable]= CASE WHEN (CASE WHEN chk.residentState='PA' OR chk.Work_State='PA' THEN tw.s125 ELSE tw.[401k]+tw.s125 END)>tw.[Taxable Wages] THEN 0
            ELSE tw.[Taxable Wages]-(CASE WHEN chk.residentState='PA' OR chk.Work_State='PA' THEN tw.s125 ELSE tw.[401k]+tw.s125 END) END
            FROM #bycheck chk
            JOIN (SELECT ichk.Pay_Sheet_Id,SUM(ichk.[Taxable Wages]) AS [Taxable Wages],SUM([ichk].[401k]) AS [401k],SUM(ichk.s125) AS s125
            FROM #bycheck ichk
            GROUP BY ichk.Pay_Sheet_Id) AS tw ON tw.Pay_Sheet_Id = chk.Pay_Sheet_Id

            UPDATE chk SET chk.[Fed Taxable Match?]=CASE WHEN [Fed Taxable] = [Corrected Fed Taxable] THEN 'match' ELSE 'no match' END
            FROM #bycheck chk
            
            
            SELECT eor,
                   Check_Number,
                   Pay_Sheet_Id,
                   last4SSN,
                   Eor_Employee_Id,
                   Last_Name,
                   First_Name,
                   [Taxable Wages],
                   [Fed Taxable],
                   [Corrected Fed Taxable],
                   [Fed Taxable Match?],
                   Work_State,
                   residentState,
                   [State Wages],
                   [State Taxable],
                   [Corrected State Taxable],
                   [State Taxable Match?],
                   [401k],
                   s125,
                   Category,
                   isPaidInSuppPayType,
                   Batch_Type
            FROM #bycheck
            WHERE ([Fed Taxable Match?]='no match' OR [State Taxable Match?]='no match')
                and check_number IS NOT NULL
                and isZeroNetCheck=0
                AND NOT (residentState='PA' OR Work_State='PA')
                AND Work_State!=''
            Order by eor,last4SSN,Last_Name,First_Name,Check_Number            
END
GO

/*
            --insert scripts for fed differences
            ;WITH fedwagefix
            AS(
            SELECT bc.Pay_Sheet_Id,MAX(t.Timecard_Header_Id) AS Timecard_Header_Id
                        FROM #bycheck bc
            JOIN #tch t ON t.Pay_Sheet_Id = bc.Pay_Sheet_Id
            WHERE bc.[Fed Taxable Match?]='no match'
            GROUP BY bc.Pay_Sheet_Id)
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
            SELECT DISTINCT t.Timecard_Header_Id AS Timecard_Header_Id,
                tax.Tax_Type_Id AS Tax_Type_Id,
                tax.State_W4_Effective_Date AS State_W4_Effective_Date,
                tax.Is_Employee_Tax AS Is_Employee_Tax,
                tax.Is_Supplemental_Pay AS Is_Supplemental_Pay,
                0 AS Is_Pending,
                tax.Country Country,
                tax.State AS State,
                0 AS Amount,
                bc.[Corrected Fed Taxable]-bc.[Fed Taxable] AS Amount_Calculated_On,
                tax.Taxable_Amount AS Taxable_Amount,
                tax.Tax_Rate AS Tax_Rate,
                tax.Geocode AS Geocode,
                tax.Pay_Year_Month AS Pay_Year_Month,
                tax.Orig_Pay_Year_Month AS Orig_Pay_Year_Month,
                tax.Tax_Type AS Tax_Type,
                0 AS Is_Deleted,
                0 AS Update_Count,
                GETDATE() AS Created_On,
                GETDATE() AS Updated_On,
                10347 AS Updated_By,
                NULL AS Timecard_Header_Void_Id,
                0 AS Is_Courtesy_Tax,
                0 AS Is_Tax_Relief
            FROM #bycheck bc
            JOIN fedwagefix t ON t.Pay_Sheet_Id = bc.Pay_Sheet_Id
            JOIN CapsPay.Ps_Eor_Tax tax ON tax.Timecard_Header_Id = t.Timecard_Header_Id AND tax.Is_Deleted=0
            AND tax.Tax_Type_Id=4529
            WHERE bc.[Fed Taxable Match?]='no match'



            ;WITH statewagefix
            AS(
            SELECT bc.Pay_Sheet_Id,pt.State,pt.Tax_Type_Id,pt.Tax_Type,MAX(t.Timecard_Header_Id) AS Timecard_Header_Id
                        FROM #bycheck bc
            JOIN #tch t ON t.Pay_Sheet_Id = bc.Pay_Sheet_Id
            JOIN CapsPay.Pr_Tax_Type pt ON bc.Work_State=pt.State AND pt.Is_Deleted=0 AND pt.Tax_Type LIKE '%-sit-%'
            AND pt.Tax_Type NOT LIKE '%-SIT-CORP%'
            WHERE bc.[State Taxable Match?]='no match'
            GROUP BY bc.Pay_Sheet_Id,pt.State,pt.Tax_Type_Id,pt.Tax_Type)

            --insert scripts for state differences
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
            SELECT DISTINCT t.Timecard_Header_Id AS Timecard_Header_Id,
                tax.Tax_Type_Id AS Tax_Type_Id,
                tax.State_W4_Effective_Date AS State_W4_Effective_Date,
                tax.Is_Employee_Tax AS Is_Employee_Tax,
                tax.Is_Supplemental_Pay AS Is_Supplemental_Pay,
                0 AS Is_Pending,
                tax.Country Country,
                tax.State AS State,
                0 AS Amount,
                bc.[Corrected State Taxable]-bc.[State Taxable] AS Amount_Calculated_On,
                tax.Taxable_Amount AS Taxable_Amount,
                tax.Tax_Rate AS Tax_Rate,
                tax.Geocode AS Geocode,
                tax.Pay_Year_Month AS Pay_Year_Month,
                tax.Orig_Pay_Year_Month AS Orig_Pay_Year_Month,
                tax.Tax_Type AS Tax_Type,
                0 AS Is_Deleted,
                0 AS Update_Count,
                GETDATE() AS Created_On,
                GETDATE() AS Updated_On,
                10347 AS Updated_By,
                NULL AS Timecard_Header_Void_Id,
                0 AS Is_Courtesy_Tax,
                0 AS Is_Tax_Relief
            FROM #bycheck bc
            JOIN statewagefix t ON t.Pay_Sheet_Id = bc.Pay_Sheet_Id
            JOIN CapsPay.Ps_Eor_Tax tax ON tax.Timecard_Header_Id = t.Timecard_Header_Id AND tax.Is_Deleted=0
            AND tax.Tax_Type_Id = t.Tax_Type_Id
            WHERE bc.[State Taxable Match?]='no match'

*/


/*
--test query 1 to compare fed wages(taxable gross) by employee
SELECT yp.eor,
       yp.last4SSN,
       yp.Last_Name,
       yp.First_Name,
       yp.Eor_Employee_Id,
       yp.[Taxable Wages],
       yp.[Fed Taxable],
       yp.[Corrected Fed Taxable],
       yp.[Fed Taxable Match?],
       yp.Work_State,
       yp.residentState,
       yp.[State Wages],
       yp.[State Taxable],
       yp.[Corrected State Taxable],
       yp.[State Taxable Match?],
       yp.[401k],
       yp.s125,
       yp.isWorkedInCanada,a.fedwages
FROM #ytd_by_emp_state yp
JOIN (SELECT Eor_Employee_Id,SUM(fedwages) AS fedwages
FROM #attributes
GROUP BY Eor_Employee_Id) AS a ON a.Eor_Employee_Id = yp.Eor_Employee_Id
WHERE yp.[Taxable Wages]!=a.fedwages


--test query 2 to compare fed wages(taxable gross) by state
SELECT yp.eor,
       yp.last4SSN,
       yp.Last_Name,
       yp.First_Name,
       yp.Eor_Employee_Id,
       yp.[Taxable Wages],
       yp.[Fed Taxable],
       yp.[Corrected Fed Taxable],
       yp.[Fed Taxable Match?],
       yp.Work_State,
       yp.residentState,
       yp.[State Wages],
       yp.[State Taxable],
       yp.[Corrected State Taxable],
       yp.[State Taxable Match?],
       yp.[401k],
       yp.s125,
       yp.isWorkedInCanada,a.stateGross
FROM #ytd_by_emp_state yp
JOIN (SELECT t.Eor_Employee_Id,sw.Work_State,SUM(sw.stateGross) AS stateGross
FROM #stateWages sw
JOIN (SELECT DISTINCT Eor_Employee_Id,Pay_Sheet_Id FROM #tch) t ON t.Pay_Sheet_Id = sw.Pay_Sheet_Id
WHERE t.Eor_Employee_Id=2005019
GROUP BY t.Eor_Employee_Id,sw.Work_State) AS a ON a.Eor_Employee_Id = yp.Eor_Employee_Id
AND a.Work_State = yp.Work_State
WHERE yp.[State Wages]!=a.stateGross

--test query 3 to compare fit wages by employee
SELECT yp.eor,
       yp.last4SSN,
       yp.Last_Name,
       yp.First_Name,
       yp.Eor_Employee_Id,
       yp.[Taxable Wages],
       yp.[Fed Taxable],
       yp.[Corrected Fed Taxable],
       yp.[Fed Taxable Match?],
       yp.Work_State,
       yp.residentState,
       yp.[State Wages],
       yp.[State Taxable],
       yp.[Corrected State Taxable],
       yp.[State Taxable Match?],
       yp.[401k],
       yp.s125,
       yp.isWorkedInCanada,fit.FederalTaxable
FROM #ytd_by_emp_state yp
JOIN (SELECT Eor_Employee_Id,SUM(FederalTaxable) AS FederalTaxable FROM #fit
GROUP BY Eor_Employee_Id) AS fit ON fit.Eor_Employee_Id = yp.Eor_Employee_Id
WHERE yp.[Fed Taxable]!=fit.FederalTaxable

--test query 4 to compare sit wages by employee, state
SELECT yp.eor,
       yp.last4SSN,
       yp.Last_Name,
       yp.First_Name,
       yp.Eor_Employee_Id,
       yp.[Taxable Wages],
       yp.[Fed Taxable],
       yp.[Corrected Fed Taxable],
       yp.[Fed Taxable Match?],
       yp.Work_State,
       yp.residentState,
       yp.[State Wages],
       yp.[State Taxable],
       yp.[Corrected State Taxable],
       yp.[State Taxable Match?],
       yp.[401k],
       yp.s125,
       yp.isWorkedInCanada,fit.StateTaxable
FROM #ytd_by_emp_state yp
JOIN (SELECT Eor_Employee_Id,s.State, SUM(s.StateTaxable) AS StateTaxable FROM #sit s
JOIN (SELECT DISTINCT Eor_Employee_Id,Pay_Sheet_Id FROM #tch) t ON t.Pay_Sheet_Id = s.Pay_Sheet_Id
GROUP BY Eor_Employee_Id,s.State) AS fit ON fit.Eor_Employee_Id = yp.Eor_Employee_Id
AND fit.State=yp.Work_State
WHERE yp.[State Taxable]!=fit.StateTaxable


-------------------------------------------------------------------------------
--test query 4 to compare fed wages(taxable gross) by employee and check number
SELECT yp.eor,
       yp.Check_Number,
       yp.Pay_Sheet_Id,
       yp.last4SSN,
       yp.Eor_Employee_Id,
       yp.Last_Name,
       yp.First_Name,
       yp.[Taxable Wages],
       yp.[Fed Taxable],
       yp.[Corrected Fed Taxable],
       yp.[Fed Taxable Match?],
       yp.Work_State,
       yp.residentState,
       yp.[State Wages],
       yp.[State Taxable],
       yp.[Corrected State Taxable],
       yp.[State Taxable Match?],
       yp.[401k],
       yp.s125,
       yp.Category,a.fedwages
FROM #bycheck yp
JOIN (SELECT Eor_Employee_Id,Pay_Sheet_Id,SUM(fedwages) AS fedwages
FROM #attributes
GROUP BY Eor_Employee_Id,Pay_Sheet_Id) AS a ON a.Eor_Employee_Id = yp.Eor_Employee_Id
AND a.Pay_Sheet_Id = yp.Pay_Sheet_Id
WHERE yp.[Taxable Wages]!=a.fedwages


--test query 5 to compare fed wages(taxable gross) by state and check number
SELECT yp.eor,
       yp.Check_Number,
       yp.Pay_Sheet_Id,
       yp.last4SSN,
       yp.Eor_Employee_Id,
       yp.Last_Name,
       yp.First_Name,
       yp.[Taxable Wages],
       yp.[Fed Taxable],
       yp.[Corrected Fed Taxable],
       yp.[Fed Taxable Match?],
       yp.Work_State,
       yp.residentState,
       yp.[State Wages],
       yp.[State Taxable],
       yp.[Corrected State Taxable],
       yp.[State Taxable Match?],
       yp.[401k],
       yp.s125,
       yp.Category,a.stateGross
FROM #bycheck yp
JOIN (SELECT t.Eor_Employee_Id,sw.Pay_Sheet_Id,sw.Work_State,SUM(sw.stateGross) AS stateGross
FROM #stateWages sw
JOIN (SELECT DISTINCT Eor_Employee_Id,Pay_Sheet_Id FROM #tch) t ON t.Pay_Sheet_Id = sw.Pay_Sheet_Id
WHERE t.Eor_Employee_Id=2005019
GROUP BY t.Eor_Employee_Id,sw.Work_State,sw.Pay_Sheet_Id) AS a ON a.Eor_Employee_Id = yp.Eor_Employee_Id
AND a.Work_State = yp.Work_State
AND a.Pay_Sheet_Id=yp.Pay_Sheet_Id
WHERE yp.[State Wages]!=a.stateGross

--test query 6 to compare fit wages by employee and check number
SELECT yp.eor,
       yp.last4SSN,
       yp.Last_Name,
       yp.First_Name,
       yp.Eor_Employee_Id,
       yp.[Taxable Wages],
       yp.[Fed Taxable],
       yp.[Corrected Fed Taxable],
       yp.[Fed Taxable Match?],
       yp.Work_State,
       yp.residentState,
       yp.[State Wages],
       yp.[State Taxable],
       yp.[Corrected State Taxable],
       yp.[State Taxable Match?],
       yp.[401k],
       yp.s125,
       yp.Category,
       yp.isPaidInSuppPayType,fit.FederalTaxable
FROM #bycheck yp
JOIN (SELECT Eor_Employee_Id,Pay_Sheet_Id,SUM(FederalTaxable) AS FederalTaxable FROM #fit
GROUP BY Eor_Employee_Id,Pay_Sheet_Id) AS fit ON fit.Eor_Employee_Id = yp.Eor_Employee_Id
AND fit.Pay_Sheet_Id = yp.Pay_Sheet_Id
WHERE yp.[Fed Taxable]!=fit.FederalTaxable


--test query 8 to compare sit wages by employee, state and check number
SELECT yp.eor,
       yp.last4SSN,
       yp.Last_Name,
       yp.First_Name,
       yp.Eor_Employee_Id,
       yp.[Taxable Wages],
       yp.[Fed Taxable],
       yp.[Corrected Fed Taxable],
       yp.[Fed Taxable Match?],
       yp.Work_State,
       yp.residentState,
       yp.[State Wages],
       yp.[State Taxable],
       yp.[Corrected State Taxable],
       yp.[State Taxable Match?],
       yp.[401k],
       yp.s125,
       yp.Category,
       yp.isPaidInSuppPayType,fit.StateTaxable
FROM #bycheck yp
JOIN (SELECT s.Pay_Sheet_Id,s.State, SUM(s.StateTaxable) AS StateTaxable FROM #sit s
GROUP BY s.Pay_Sheet_Id,s.State) AS fit ON fit.Pay_Sheet_Id = yp.Pay_Sheet_Id
AND fit.State=yp.Work_State
WHERE yp.[State Taxable]!=fit.StateTaxable
*/