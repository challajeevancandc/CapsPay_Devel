DECLARE @PayYear INT = 2025;
DECLARE @Pchecknumber INT
DECLARE @pssn VARCHAR(10)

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
          --AND ps.Eor_Employee_Id IN (2005445,1440123,1865424,1865424,1865424,1865424,1865424,1865424,1865424,1865424,1865424,1865424,1865424,1865424,1865424,1865424,1865424,1865424,1865424,1865424,1865424,1874388,1874388,1874388,1874388,1874388,1874388,1874388,1874388,1874388,1874388,1874388,1874388,1874388,1874388,1874388,1874388,1874388,1874388,1874388,1874388,1874388,1874388,1436446,2004490,2004490,2007744,1848442,1848442,1848442,1848442,1848442,1848442,1848442,1848442,1848442,1848442,1462885,1164757,1607318,1276347,1979109,1979109,1979109,2007435,613827,1276419,1920231,2008030,1838073,1838073,1838073,1838073,1838073,1838073,1838073,1838073,1838073,1838073,1838073,1838073,1838073,1838073,1838073,1838073,1838073,1838073,1838073,1838073,1838073,1838073,1838073,1838073,1838073,1838073,1795590,1795590,1795590,2005847,1928784,1928784,1928784,1928784,1928784,1928784,1505683,2007196,1885509,1979487,1276863,1419660,1419660,1844312,2008545,1412089,1412089,1412089,1412089,1412089,1412089,1412089,1412089,1412089,1634194,645314,1832839,1489337,1822836,1551994,1292669,1554277,1554277,1554277,1554277,1554277,1554277,1554277,1554277,1554277,1554277,1554277,1554277,1554277,1554277,1554277,1554277,1554277,1554277,1554277,1554277,1554277,1554277,1554277,1554277,1554277,1554277,1554277,1554277,1554277,1844308,651190,651190,651190,651190,651190,1766019,1766019,1766019,1766019,1766019,1766019,1766019,1766019,1766019,1766019,1766019,1766019,1766019,1766019,1766019,1766019,1766019,1766019,1766019,1766019,2008765,930170,930170,930170,930170,930170,930170,930170,930170,930170,1165627,1299342)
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
          AND ISNULL(pb.Batch_Type, '') IN ( 'Adjustment', 'CREW','Extras' )
         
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
           CONVERT(DECIMAL(20,2),0) AS alloc125,
           CONVERT(DECIMAL(20,2),0) AS alloc401kFed
    INTO #alloc
    FROM #proration p
    
    UPDATE a SET a.alloc401k=a.amt401k*a.pct
    FROM #alloc a
            WHERE NOT( a.residentState='PA')

    UPDATE a SET a.alloc401kFed=a.amt401k*a.pct
    FROM #alloc a


    UPDATE a SET a.alloc125=a.amt125 * a.pct
    FROM #alloc a

    ------------------------------------------------------------
    -- 9) APPLY STATE RULES
    ------------------------------------------------------------
    DROP TABLE IF EXISTS #pretax;
    SELECT a.Pay_Sheet_Id,a.isNegativeAdjustment,
           a.Work_State,
           a.alloc401k AS final401k,
           a.alloc125 AS final125,
           a.alloc401kFed AS final401kFed
    INTO #pretax
    FROM #alloc a;
    
    UPDATE #pretax
    SET final401k = ISNULL(final401k, 0)
    WHERE final401k IS NULL;
    UPDATE #pretax
    SET final401kFed = ISNULL(final401kFed, 0)
    WHERE final401kFed IS NULL;
    UPDATE #pretax
    SET final125 = ISNULL(final125, 0)
    WHERE final125 IS NULL;

    DROP TABLE IF EXISTS #pretaxfit;
    SELECT ps.Eor_Employee_Id,
           SUM(final401kFed) AS final401k,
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
             
             
             UPDATE ytd SET isWorkedInCanada=CASE WHEN EXISTS(SELECT 1 FROM #gross isw WHERE isw.Eor_Employee_Id=ytd.Eor_Employee_Id AND isw.work_country='CA') THEN 1 ELSE 0 END
             FROM #ytd_by_emp_state ytd

             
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
        THEN 0 ELSE (ytdemp.[Taxable Wages] - (ISNULL(fa.final401k, 0) + ISNULL(fa.final125, 0))) END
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

  DROP TABLE IF EXISTS #ytd_final
    SELECT eor,
           last4SSN,
           Last_Name,
           First_Name,
           Eor_Employee_Id,
           [Taxable Wages],
           [Fed Taxable],
           [Corrected Fed Taxable],
           [Corrected Fed Taxable]-[Fed Taxable] AS feddiff,
           [Fed Taxable Match?],
           Work_State,
           residentState,
           [State Wages],
           [State Taxable],
           [Corrected State Taxable],
           [Corrected State Taxable]-[State Taxable] AS statediff,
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
           CASE WHEN EXISTS (SELECT 1 FROM #gross g WHERE g.Eor_Employee_Id=ytd.Eor_Employee_Id AND g.isWorkedInPA=1) THEN 1 ELSE 0 END AS isWorkedInPA,
           isWorkedInCanada
           INTO #ytd_final
    FROM #ytd_by_emp_state ytd
    WHERE (
              [Fed Taxable Match?] = 'no match'
              --OR [State Taxable Match?] = 'no match'
          )
          AND ytd.isWorkedInCanada=0
          AND NOT([Corrected Fed Taxable]-[Fed Taxable]>=-0.5
          AND [Corrected Fed Taxable]-[Fed Taxable]<=0.5)
    ORDER BY eor,last4SSN,First_Name,Last_Name
   
    SELECT eor,
           last4SSN,
           Last_Name,
           First_Name,
           Eor_Employee_Id,
           [Taxable Wages],
           [Fed Taxable],
           [Corrected Fed Taxable],
           [Corrected Fed Taxable]-[Fed Taxable] AS feddiff,
           [Fed Taxable Match?],
           Work_State,
           residentState,
           [State Wages],
           [State Taxable],
           [Corrected State Taxable],
           [Corrected State Taxable]-[State Taxable] AS statediff,
           [State Taxable Match?],
           [401k],
           s125,
           Category,
           isPaidInSuppPayType,
           isWorkedInPA,
           isWorkedInCanada
    FROM #ytd_final


    ------------------------------------------------------------
    -- 10) FINAL OUTPUT by check
    ------------------------------------------------------------
     DROP TABLE IF EXISTS #bycheckaggfed
    SELECT 

           t.Pay_Sheet_Id,
           SUM(ISNULL(f.FederalTaxable,0.00)) AS "Fed Taxable"
           INTO #bycheckaggfed

    FROM
    (SELECT DISTINCT Eor_Employee_Id FROM #ytd_final) y
        JOIN (Select DISTINCT Pay_Sheet_Id,isNegativeAdjustment,Eor_Employee_Id FROM #attributes) t
            ON t.Eor_Employee_Id = y.Eor_Employee_Id
        LEFT JOIN #fit f
            ON f.Pay_Sheet_Id = t.Pay_Sheet_Id
            AND f.isNegativeAdjustment = t.isNegativeAdjustment
            GROUP BY t.Pay_Sheet_Id
        
     DROP TABLE IF EXISTS #bycheckagggross
    SELECT 

           t.Pay_Sheet_Id,
           SUM(ISNULL(t.fedwages,0.00)) AS "Taxable Wages"
           INTO #bycheckagggross

    FROM
    (SELECT DISTINCT Eor_Employee_Id FROM #ytd_final) y
        JOIN #attributes t
            ON t.Eor_Employee_Id = y.Eor_Employee_Id
            GROUP BY t.Pay_Sheet_Id
            
     DROP TABLE IF EXISTS #bycheckfit
    SELECT 

           t.Pay_Sheet_Id,
           SUM(ISNULL(t.final401kFed, 0.00)) AS "401k",
           SUM(ISNULL(t.final125, 0.00)) AS "s125"
           INTO #bycheckfit

    FROM
    (SELECT DISTINCT Eor_Employee_Id FROM #ytd_final) y
    JOIN (SELECT DISTINCT Eor_Employee_Id,Pay_Sheet_Id FROM #attributes) AS a ON a.Eor_Employee_Id = y.Eor_Employee_Id
        JOIN #pretax t
            ON t.Pay_Sheet_Id = a.Pay_Sheet_Id
            GROUP BY t.Pay_Sheet_Id
            
    DROP TABLE IF EXISTS #bycheckagg
    SELECT 

           t.Pay_Sheet_Id,

           t.Work_State,
           t.residentState,
           SUM(ISNULL(sw.stateGross,0.00)) AS "State Wages",

           SUM(ISNULL(s.StateTaxable, 0.00)) AS "State Taxable",


           SUM(ISNULL(fa.final401k, 0.00)) AS "401k",
           SUM(ISNULL(fa.final125, 0.00)) AS "s125"
           INTO #bycheckagg

    FROM
    (SELECT DISTINCT Eor_Employee_Id FROM #ytd_final) y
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
           g.[Taxable Wages] AS "Taxable Wages",
           fed.[Fed Taxable] AS "Fed Taxable",
           CASE
               WHEN t.Batch_Type!='Adjustment' AND (bf.[401k] + bf.s125)!=0 and (bf.[401k] + bf.s125) > g.[Taxable Wages] THEN
                   0
               ELSE
                   g.[Taxable Wages] - (bf.[401k] + bf.s125)
           END AS "Corrected Fed Taxable",
           CASE
               WHEN fed.[Fed Taxable] = CASE
                                           WHEN t.Batch_Type!='Adjustment' AND (bf.[401k] + bf.s125)!=0 and (bf.[401k] + bf.s125) > fed.[Fed Taxable] THEN
                                               0
                                           ELSE
                                               fed.[Fed Taxable] - (bf.[401k] + bf.s125)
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
               WHEN t.Batch_Type!='Adjustment' AND (b.[401k] + b.s125)!=0 and (b.[401k] + b.s125) > b.[State Wages] THEN
                   0
               ELSE
                   b.[State Wages] - (b.[401k] + b.s125)
           END AS "Corrected State Taxable",
           CASE
               WHEN b.[State Taxable] = CASE
                                         WHEN t.Batch_Type!='Adjustment' AND (b.[401k] + b.s125)!=0 and (b.[401k] + b.s125) > b.[State Wages] THEN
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
     LEFT JOIN #bycheckagg b ON b.Pay_Sheet_Id = t.Pay_Sheet_Id
     AND b.residentState = t.residentState
     AND b.Work_State = t.Work_State
     LEFT JOIN #bycheckaggfed fed ON fed.Pay_Sheet_Id = t.Pay_Sheet_Id
     JOIN #bycheckagggross g ON g.Pay_Sheet_Id = t.Pay_Sheet_Id
     LEFT JOIN #bycheckfit bf ON bf.Pay_Sheet_Id = t.Pay_Sheet_Id

            UPDATE chk SET chk.[Fed Taxable Match?]=CASE WHEN [Fed Taxable] = [Corrected Fed Taxable] THEN 'match' ELSE 'no match' END
            FROM #bycheck chk


            DROP TABLE IF EXISTS #final_by_check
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
                   [Corrected Fed Taxable]-[Fed Taxable] AS fedDiff,
                   [Fed Taxable Match?],
                   Work_State,
                   residentState,
                   [State Wages],
                   [State Taxable],
                   [Corrected State Taxable],
                   [Corrected State Taxable]-[State Taxable] AS stateDiff,
                   [State Taxable Match?],
                   [401k],
                   s125,
                   Category,
                   isPaidInSuppPayType,
                   Batch_Type,
				   isWorkedInCanada,
                   isZeroNetCheck
                   INTO #final_by_check
            FROM #bycheck
            WHERE ([Fed Taxable Match?]='no match' OR [State Taxable Match?]='no match')
                and check_number IS NOT NULL
                AND Work_State!=''
                AND isWorkedInCanada=0
                
            Order by eor,last4SSN,Last_Name,First_Name,Check_Number
            
            SELECT DISTINCT cl.Client_Name,cl.Am_Customer_Num,
            f.eor,                                                      
                                                              f.last4SSN,
                                                              f.Eor_Employee_Id,
                                                              f.Last_Name,
                                                              f.First_Name,
                                                              f.Pay_Sheet_Id,
                                                              f.Check_Number,
                                                              f.[Taxable Wages],
                                                              f.[Fed Taxable],
                                                              f.[Corrected Fed Taxable],
                                                              f.[Fed Taxable Match?],
                                                              f.fedDiff,
                                                              bf.[401k],
                                                              bf.s125,
                                                              bf.[401k]+bf.s125 AS "[401k]+s125",
                                                              f.Work_State,
                                                              f.residentState,
                                                              f.[State Wages],
                                                              f.[State Taxable],
                                                              f.[Corrected State Taxable],
                                                              f.stateDiff,
                                                              f.[State Taxable Match?],
                                                              f.[401k],
                                                              f.s125,
                                                              f.Category,
                                                              f.isPaidInSuppPayType,
                                                              f.Batch_Type,
                                                              f.isWorkedInCanada,
                                                              CASE WHEN EXISTS(SELECT 1 FROM #gross g WHERE g.Pay_Sheet_Id=f.Pay_Sheet_Id
                                                              AND g.Work_State='PA') THEN 1 ELSE 0 END isWorkedinPA,
                                                              f.isZeroNetCheck
                                                              
            FROM #final_by_check f
            LEFT JOIN #bycheckfit bf ON bf.Pay_Sheet_Id = f.Pay_Sheet_Id
            JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = f.Pay_Sheet_Id
            JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
            JOIN CapsPay.Cl_Client cl ON cl.Client_Id = ig.Client_Id
            WHERE (f.[Fed Taxable Match?]='no match' OR f.[State Taxable Match?]='no match')
       
            ORDER BY f.Last_Name

END
GO

    --insert scripts for fed differences
           ;WITH fedwagefix
            AS(
            SELECT bc.Pay_Sheet_Id,MAX(t.Timecard_Header_Id) AS Timecard_Header_Id, 4529 AS tax_type_id
                        FROM #final_by_check bc
            JOIN #tch t ON t.Pay_Sheet_Id = bc.Pay_Sheet_Id
            WHERE bc.[Fed Taxable Match?]='no match'
            AND NOT(bc.fedDiff>=-0.5 and bc.fedDiff<=0.5)
            GROUP BY bc.Pay_Sheet_Id)
            
			/*INSERT INTO CapsPay.Ps_Eor_Tax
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
            )*/
			
            SELECT DISTINCT t.Timecard_Header_Id AS Timecard_Header_Id,
                t.tax_type_id AS Tax_Type_Id,
                null AS State_W4_Effective_Date,
                1 AS Is_Employee_Tax,
                0 AS Is_Supplemental_Pay,
                0 AS Is_Pending,
                pt.Country Country,
                null AS State,
                0 AS Amount,
                bc.[Corrected Fed Taxable]-bc.[Fed Taxable] AS Amount_Calculated_On,
                bc.[Taxable Wages] AS Taxable_Amount,
                null AS Tax_Rate,
                null AS Geocode,
                ps.Pay_Year_Month AS Pay_Year_Month,
                null AS Orig_Pay_Year_Month,
                ISNULL(pt.Tax_Type,'00-000-0000-FIT-000') AS Tax_Type,
                0 AS Is_Deleted,
                0 AS Update_Count,
                GETDATE() AS Created_On,
                GETDATE() AS Updated_On,
                10347 AS Updated_By,
                NULL AS Timecard_Header_Void_Id,
                0 AS Is_Courtesy_Tax,
                0 AS Is_Tax_Relief
            FROM #final_by_check bc
            JOIN fedwagefix t ON t.Pay_Sheet_Id = bc.Pay_Sheet_Id
            JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id=t.Pay_Sheet_Id AND ps.Is_Deleted=0
            JOIN CapsPay.Pr_Tax_Type pt ON pt.Tax_Type_Id = t.tax_type_id
 
           ;WITH statewagefix
            AS(
            SELECT bc.Pay_Sheet_Id,pt.State,pt.Tax_Type_Id,MAX(t.Timecard_Header_Id) AS Timecard_Header_Id
                        FROM #final_by_check bc
            JOIN #tch t ON t.Pay_Sheet_Id = bc.Pay_Sheet_Id
            LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = t.Timecard_Header_Id AND tcha.Is_Deleted=0
            JOIN CapsPay.Pr_Tax_Type pt ON bc.Work_State=pt.State AND pt.Is_Deleted=0 AND pt.Tax_Type LIKE '%-sit-%'
            AND pt.Tax_Type NOT LIKE '%-SIT-CORP%' and ISNULL(tcha.Is_Negative_Adjustment,0)=0
            WHERE bc.[State Taxable Match?]='no match'
            AND NOT(bc.stateDiff>=-0.5 and bc.stateDiff<=0.5)
            GROUP BY bc.Pay_Sheet_Id,pt.State,pt.Tax_Type_Id,pt.Tax_Type)
            
            --insert scripts for state differences
            
			/*INSERT INTO CapsPay.Ps_Eor_Tax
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
            )*/
			

            SELECT DISTINCT st.Timecard_Header_Id AS Timecard_Header_Id,
                st.Tax_Type_Id AS Tax_Type_Id,
                null AS State_W4_Effective_Date,
                1 AS Is_Employee_Tax,
                0 AS Is_Supplemental_Pay,
                0 AS Is_Pending,
                pt.Country Country,
                pt.State AS State,
                0 AS Amount,
                bc.stateDiff AS Amount_Calculated_On,
                bc.[Taxable Wages] AS Taxable_Amount,
                null AS Tax_Rate,
                null AS Geocode,
                ps.Pay_Year_Month AS Pay_Year_Month,
                null AS Orig_Pay_Year_Month,
                pt.Tax_Type AS Tax_Type,
                0 AS Is_Deleted,
                0 AS Update_Count,
                GETDATE() AS Created_On,
                GETDATE() AS Updated_On,
                10347 AS Updated_By,
                NULL AS Timecard_Header_Void_Id,
                0 AS Is_Courtesy_Tax,
                0 AS Is_Tax_Relief
            FROM #final_by_check bc
            JOIN statewagefix st ON st.Pay_Sheet_Id = bc.Pay_Sheet_Id

      AND bc.Work_State=st.State
            JOIN CapsPay.Pr_Tax_Type pt ON pt.Tax_Type_Id = st.Tax_Type_Id
            JOIN CapsPay.Ps_Pay_Sheet ps ON bc.Pay_Sheet_Id=ps.Pay_Sheet_Id
            WHERE bc.[State Taxable Match?]='no match'
           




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